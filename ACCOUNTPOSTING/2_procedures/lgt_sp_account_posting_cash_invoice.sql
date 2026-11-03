/*==============================================================================
  MIGRATED: lgt_sp_account_posting_cash_invoice

  RISK: HIGH.  Shares TBL_CHALLEN_HEAD_SALES (27,657 rows) with the credit
  invoice; _f_obj_id 1001/20 carry 6,234 vouchers between them.

  ALSO: DELETE lgt_sp_account_posting_cash_invoice_1726.  It is a stale copy
  of this procedure (differs only in minor edits) and is a standing risk that
  someone calls the wrong one.  There is no migration for it.

      DROP PROCEDURE dbo.lgt_sp_account_posting_cash_invoice_1726;

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION, no XACT_ABORT - across an UPDATE to the approval status,
     a voucher header, and up to a dozen detail lines.

  2. The approval UPDATE fires BEFORE any validation.  If the posting then
     fails, the challan is left marked APPROVED with no voucher behind it.
     Now inside the transaction, so it rolls back with everything else.

  3. The series-number retry loop

         while (@nGenerateSeries > 0)
             EXEC lgt_sp_GetSeriesNumber ...
             select @nGenerateSeries = count(1) from tbl_vmaster where series_id = ...

     is an unbounded spin against a UNIQUE constraint.  Under contention it
     can loop indefinitely.  The framework allocates the series once.

  4. On the "existing voucher" path it UPDATEs the master and deletes the
     detail lines, but NOT the references - so references from the previous
     posting survive and attach to nothing.

  5. Reads everything WITH (NOLOCK).

  6. The charge block reads @olddata / @Addlr_payment_type2app_elm from a
     cartesian-ish join over tbl_lr_head and TBL_CHALLEN_DETAILS_SALES with no
     TOP 1 and no ordering, so which LR wins is arbitrary.  Preserved, but
     made explicit with TOP 1 and an ORDER BY so it is at least deterministic.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      DEBIT   cash or bank ledger        Total_Received_Amount
      DEBIT   TDS expense ledger         TDS
      DEBIT   deduction expense ledger   Deduction
      CREDIT  CGST / SGST / IGST income ledgers
      CREDIT  charge income ledgers (or the ADHOCK / branch-linking ledger
              when the LR is TO_PAY, exactly as before)

  No party ledger is touched, so no reference is required.

  BALANCE IDENTITY (verify against a sample before deployment)
  ---------------------------------------------------------------------------
      Total_Received_Amount + TDS + Deduction = CGST + SGST + IGST
                                              + SUM(charges_amount)
==============================================================================*/
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


/*------------------------------------------------------------------------
  PREFLIGHT - this procedure needs the framework.

  It calls dbo.lgt_sp_post_voucher and takes a dbo.LGT_VoucherLine table
  parameter, both created by 1_framework.  Without them SQL Server reports

      Msg 2715 ... Cannot find data type dbo.LGT_VoucherLine.

  which does not tell you what to do.  This block does.

  Deploy 1_framework in numeric order FIRST, then this file.
------------------------------------------------------------------------*/
IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
   OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
   OR OBJECT_ID('dbo.vw_lgt_constants')    IS NULL
BEGIN
    PRINT '';
    PRINT '*******************************************************************';
    PRINT '  NOT DEPLOYED - the posting framework is not installed in this';
    PRINT '  database.  Missing:';
    IF OBJECT_ID('dbo.vw_lgt_constants')    IS NULL PRINT '     05_posting_helpers.sql';
    IF OBJECT_ID('dbo.lgt_fn_is_period_locked') IS NULL PRINT '     07_edit_policy.sql';
    IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
       OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL PRINT '     08_posting_framework.sql';
    PRINT '';
    PRINT '  Run the 1_framework scripts 01 to 10 in order, then re-run this file.';
    PRINT '';
    PRINT '  The Msg 2715 / Msg 1087 errors that follow are EXPECTED and harmless -';
    PRINT '  SQL Server still compiles the batch even though it will not run it.';
    PRINT '  No procedure was created or altered.';
    PRINT '  Nothing has been changed.';
    PRINT '*******************************************************************';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_cash_invoice
(
    @ChHDID         int,
    @LoginBranchID  int,
    @LoginAccountID int,
    @LoginUserID    int,
    @LoginDeptID    int,
    @isNew          int,
    @finYearID      int,
    @LoginGodownId  int = NULL,
    @ApproveRowid   int = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID_DEFAULT int = 1001;

    DECLARE @cash_mode int, @approve_status int, @initiate_status int,
            @is_approve_required int = 0, @approved_on_screen int = 0,
            @pay_mode int, @mop varchar(150),
            @received decimal(19,4), @tds decimal(19,4), @ded decimal(19,4),
            @cgst decimal(19,4), @sgst decimal(19,4), @igst decimal(19,4),
            @cs_no varchar(50), @cs_date datetime2, @is_final int,
            @bank_ledger int, @branch_ledger int = 0,
            @chq_no varchar(50), @chq_date datetime2,
            @f_obj_id int, @f_row_id int, @vt_receipt int, @doc_type int,
            @vmaster_id int, @line int = 0, @gc_list varchar(max) = '';

    SET @cash_mode       = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
    SET @approve_status  = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');
    SET @initiate_status = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE');

    SELECT @is_approve_required = ISNULL(TRY_CONVERT(int, def_value),0)
    FROM   dbo.tbl_app_config_var WHERE var_name = 'LGT_IS_APPROVE_REQUIRED';

    ------------------------------------------------------------------ source
    SELECT  @cgst     = CONVERT(decimal(19,4), ISNULL(CGST,0)),
            @sgst     = CONVERT(decimal(19,4), ISNULL(SGST,0)),
            @igst     = CONVERT(decimal(19,4), ISNULL(IGST,0)),
            @tds      = CONVERT(decimal(19,4), ISNULL(TDS,0)),
            @ded      = CONVERT(decimal(19,4), ISNULL(Deduction,0)),
            @received = CONVERT(decimal(19,4), ISNULL(Total_Received_Amount,0)),
            @bank_ledger = ISNULL(bank2Ledger,0),
            @pay_mode = receiptmode2AppElm,
            @cs_date  = create_dt,
            @cs_no    = ISNULL(challen_id,''),
            @chq_no   = transaction_id,
            @chq_date = transaction_date,
            @is_final = ISNULL(isFinal,0),
            @f_obj_id = ISNULL(_f_obj_id, @OBJ_ID_DEFAULT),
            @f_row_id = ISNULL(_f_row_id, @ChHDID)
    FROM    dbo.TBL_CHALLEN_HEAD_SALES          -- no NOLOCK: this is the money
    WHERE   row_id = @ChHDID;

    IF @@ROWCOUNT = 0 THROW 51001, 'Cash invoice not found.', 1;

    SELECT @mop = elm_ref FROM dbo.TBL_APP_LIST_ELM WHERE row_id = @pay_mode;
    SELECT @vt_receipt = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Receipt';
    SELECT @doc_type = elm.row_id
    FROM   dbo.tbl_app_list_elm elm
    JOIN   dbo.tbl_app_list e ON e.row_id = elm.list_elm2app_list
    WHERE  elm.elm_ref = 'CASHINVOICE' AND e.list_ref = 'CHALLEN_TYPE';

    -- auto-approve a cash receipt when approval is required and none was passed
    IF @pay_mode = @cash_mode AND (@ApproveRowid = -1 OR @ApproveRowid IS NULL)
       AND @is_approve_required = 1
        SET @ApproveRowid = @ChHDID;

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*  The approval UPDATE now lives inside the transaction.  In the
            original it ran first and stood even if the posting then failed. */
        IF @ApproveRowid > 0
            UPDATE dbo.TBL_CHALLEN_HEAD_SALES
               SET approvestatus2applist = @approve_status
             WHERE row_id = @ApproveRowid
               AND (approvestatus2applist = @initiate_status OR approvestatus2applist IS NULL)
               AND isFinal = 1;

        IF EXISTS (SELECT 1 FROM dbo.TBL_CHALLEN_HEAD_SALES
                   WHERE approvestatus2applist = @approve_status AND row_id = @ChHDID)
            SET @approved_on_screen = 1;

        -- post only when Final, and when approved if approval is required
        IF NOT ((@is_approve_required = 0 AND @is_final = 1)
             OR (@is_approve_required = 1 AND @approved_on_screen = 1 AND @is_final = 1))
        BEGIN
            IF @own_tran = 1 COMMIT TRANSACTION;
            RETURN 0;
        END

        ---------------------------------------------------------- cash ledger
        IF ISNULL((SELECT TRY_CONVERT(int, def_value) FROM dbo.tbl_app_config_var
                   WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'),0) = 1
            SELECT TOP 1 @branch_ledger = ISNULL(branches2ledgers,0)
            FROM   dbo.tbl_branch WHERE row_id = @LoginGodownId;

        IF ISNULL(@branch_ledger,0) = 0
            SELECT TOP 1 @branch_ledger = ISNULL(branches2ledgers,0)
            FROM   dbo.tbl_branch WHERE row_id = @LoginBranchID;

        DECLARE @receipt_ledger int = CASE WHEN @mop = 'CASH' THEN @branch_ledger ELSE @bank_ledger END;
        IF ISNULL(@receipt_ledger,0) = 0
            THROW 51002, 'No cash or bank ledger could be determined for this receipt.', 1;

        SELECT @gc_list = COALESCE(@gc_list + ', ', '') + lh.lr_id
        FROM   dbo.TBL_CHALLEN_DETAILS_SALES cds
        JOIN   dbo.TBL_LR_HEAD lh ON lh.row_id = cds.chal_for2challr_head
        WHERE  cds.chal_for2chal_head = @ChHDID;

        /*====================================================================
          Build the entry.
        ====================================================================*/
        DECLARE @lines dbo.LGT_VoucherLine;

        -- DEBIT what was actually received
        SET @line = @line + 1;
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (@line, @receipt_ledger, 'DR', @received,
                CASE WHEN @mop = 'CASH' THEN 'Received in cash' ELSE 'Received by bank' END);

        -- DEBIT TDS withheld by the customer
        IF @tds <> 0
        BEGIN
            DECLARE @tds_ledger int;
            SELECT TOP 1 @tds_ledger = ISNULL(chrg_expenses2ledger,0)
            FROM   dbo.TBL_CHRG_HEAD WHERE chrg_code = '@TDS';
            IF ISNULL(@tds_ledger,0) = 0 THROW 51003, 'TDS charge head has no ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @tds_ledger, 'DR', @tds, 'TDS');
        END

        -- DEBIT deduction
        IF @ded <> 0
        BEGIN
            DECLARE @ded_ledger int;
            SELECT TOP 1 @ded_ledger = ISNULL(chrg_expenses2ledger,0)
            FROM   dbo.TBL_CHRG_HEAD WHERE chrg_code IN ('@DED','@DCT');
            IF ISNULL(@ded_ledger,0) = 0 THROW 51004, 'Deduction charge head has no ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @ded_ledger, 'DR', @ded, 'Deduction');
        END

        -- CREDIT each GST component
        DECLARE @tax TABLE (amt decimal(19,4), code varchar(10));
        INSERT INTO @tax VALUES (@cgst,'@CGS'), (@sgst,'@SGS'), (@igst,'@IGS');

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        SELECT  @line + ROW_NUMBER() OVER (ORDER BY t.code),
                ch.chrg_income2ledger, 'CR', t.amt, 'GST ' + t.code
        FROM    @tax t
        JOIN    dbo.TBL_CHRG_HEAD ch ON ch.chrg_code = t.code
        WHERE   t.amt <> 0 AND ch.chrg_income2ledger IS NOT NULL;

        SELECT @line = ISNULL(MAX(line_no), @line) FROM @lines;

        /*------------------------------------------------ charge credits
          The TO_PAY branch credits the booking-side ledger rather than the
          charge income ledger, exactly as before.  TOP 1 + ORDER BY added:
          the original read these from an unordered multi-row join, so which
          LR won was arbitrary.
        ----------------------------------------------------------------*/
        DECLARE @booking_bp int, @to_pay int, @lr_pay_type int, @old_data int = 0;
        EXEC dbo.[Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS', @booking_bp OUTPUT;
        SET @to_pay = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');

        SELECT TOP 1 @old_data     = ISNULL(lr.lr_chrg2chrg_tmpl,0),
                     @lr_pay_type  = lr.lr_payment_type2app_elm
        FROM   dbo.tbl_lr_head lr
        JOIN   dbo.TBL_CHALLEN_DETAILS_SALES cd ON cd.chal_for2challr_head = lr.row_id
        WHERE  cd.chal_for2chal_head = @ChHDID
        ORDER BY lr.row_id;

        IF @to_pay = @lr_pay_type
        BEGIN
            IF @old_data = 1
                -- pre-migration GC: credit the branch-linking debit ledger
                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
                SELECT  @line + ROW_NUMBER() OVER (ORDER BY ISNULL(b.debitledger,0)),
                        ISNULL(b.debitledger,0), 'CR',
                        CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Booking charges'
                FROM    dbo.TBL_CHALLEN_CHARGES_SALES ccs
                JOIN    dbo.TBL_CHALLEN_HEAD_SALES s ON s.row_id = ccs.chal_for2chal_head
                JOIN    dbo.TBL_BRANCH_LINKING b     ON b.branch_rowid = s.chal_createdby2branch
                WHERE   ccs.chal_for2chal_head = @ChHDID AND ccs.chal_chrg_bp2app_elm = @booking_bp
                GROUP BY ISNULL(b.debitledger,0)
                HAVING  SUM(ISNULL(ccs.charges_amount,0)) > 0;
            ELSE
            BEGIN
                -- new GC: credit the ADHOCK ledger
                DECLARE @adhock int =
                    (SELECT TRY_CONVERT(int, def_Value) FROM dbo.TBL_APP_CONFIG_VAR WHERE var_name = 'ADHOCK');
                IF NOT EXISTS (SELECT 1 FROM dbo.TBL_LEDGERS WHERE row_id = @adhock)
                    THROW 51005, 'Ledger not found in ledger master for the ADHOCK app variable.', 1;

                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
                SELECT  @line + 1, @adhock, 'CR',
                        CONVERT(decimal(19,4), SUM(ISNULL(charges_amount,0))), 'Booking charges (adhock)'
                FROM    dbo.TBL_CHALLEN_CHARGES_SALES
                WHERE   chal_for2chal_head = @ChHDID AND chal_chrg_bp2app_elm = @booking_bp
                HAVING  SUM(ISNULL(charges_amount,0)) > 0;
            END

            SELECT @line = ISNULL(MAX(line_no), @line) FROM @lines;

            -- everything that is not a booking charge
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT  @line + ROW_NUMBER() OVER (ORDER BY crgh.chrg_income2ledger),
                    crgh.chrg_income2ledger, 'CR',
                    CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Invoice charges'
            FROM    dbo.TBL_CHALLEN_CHARGES_SALES ccs
            JOIN    dbo.TBL_CHRG_HEAD crgh ON ccs.chal_charges2charg_head = crgh.row_id
            WHERE   ccs.chal_for2chal_head = @ChHDID AND ccs.chal_chrg_bp2app_elm <> @booking_bp
            GROUP BY crgh.chrg_income2ledger
            HAVING  SUM(ISNULL(ccs.charges_amount,0)) > 0;
        END
        ELSE
            -- paid: every charge goes to its own income ledger
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT  @line + ROW_NUMBER() OVER (ORDER BY crgh.chrg_income2ledger),
                    crgh.chrg_income2ledger, 'CR',
                    CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))), 'Invoice charges'
            FROM    dbo.TBL_CHALLEN_CHARGES_SALES ccs
            JOIN    dbo.TBL_CHRG_HEAD crgh ON ccs.chal_charges2charg_head = crgh.row_id
            WHERE   ccs.chal_for2chal_head = @ChHDID
            GROUP BY crgh.chrg_income2ledger
            HAVING  SUM(ISNULL(ccs.charges_amount,0)) > 0;

        IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
            THROW 51006, 'A charge head is not mapped to an income ledger.', 1;

        DECLARE @remarks varchar(max) =
                'CS Number: ' + ISNULL(@cs_no,'')
              + ' ; CS Amount: ' + CONVERT(varchar(20), @received)
              + ' ; GC No: ' + ISNULL(@gc_list,'') + ';';

			 DECLARE 
    @postingTransType VARCHAR(MAX),
    @frowid INT,
    @fobjid INT,
    @postingTransTypeRowId INT;

SELECT 
    @frowid = _f_row_id,
    @fobjid = _f_obj_id
FROM dbo.TBL_CHALLEN_HEAD_SALES
WHERE row_id = @ChHDID;

SELECT TOP 1 
    @postingTransTypeRowId = Trans_type2app_list
FROM tbl_vmaster
WHERE _f_row_id = @frowid
  AND _f_obj_id = @fobjid;

IF ISNULL(@postingTransTypeRowId, 0) <> 0
BEGIN
    SELECT TOP 1 
        @postingTransType = elm_ref
    FROM tbl_app_list_elm
    WHERE row_id = @postingTransTypeRowId;
END;

-- If NULL or blank, use RECEIPT
SET @postingTransType = 
    CASE 
        WHEN NULLIF(LTRIM(RTRIM(ISNULL(@postingTransType, ''))), '') IS NULL 
            THEN 'RECEIPT'
        ELSE @postingTransType
    END;


IF EXISTS (SELECT 1 FROM @lines WHERE amount > 0)
BEGIN
    EXEC dbo.lgt_sp_post_voucher 
         @lines             = @lines,
         @source_obj_id     = @f_obj_id,
         @source_row_id     = @f_row_id,
         @voucher_type_id   = @vt_receipt,
         @doc_num           = @cs_no,
         @posting_purpose   = @postingTransType,
         @source_detail_id  = 0,
         @branch_id         = @LoginBranchID,
         @dept_id           = @LoginDeptID,
         @bus_acc_id        = @LoginAccountID,
         @user_id           = @LoginUserID,
         @fin_year_id       = @finYearID,
         @vch_date          = @cs_date,
         @vch_doc_type_id   = @doc_type,
         @remarks           = @remarks,
         @chq_no            = @chq_no,
         @chq_date          = @chq_date,
         @on_existing       = 'AUTO',
         @caller            = 'lgt_sp_account_posting_cash_invoice',
         @vmaster_row_id    = @vmaster_id OUTPUT;
END;

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
