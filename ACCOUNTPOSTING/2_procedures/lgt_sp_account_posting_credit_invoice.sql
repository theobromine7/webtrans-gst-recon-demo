/*==============================================================================
  MIGRATED: lgt_sp_account_posting_credit_invoice

  RISK: HIGH.  TBL_CHALLEN_HEAD_SALES holds 27,657 rows and _f_obj_id 1001/20
  carry 6,234 vouchers.  Test this one hard before deployment.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** INFINITE LOOP ***  In the charge loop the counter increment

         set @nchrgIndex = @nchrgIndex + 1;

     sits INSIDE  if(@chrgAmtvd > 0).  A charge head that resolves to zero or
     a negative amount means the counter never advances - the WHILE spins
     forever, allocating a fresh tbl_rowids offset on every pass and burning
     the id sequence until the connection is killed.
     lgt_sp_account_posting_cash_invoice has the increment in the correct
     place; the two copies diverged.  Now set-based - no counter to get wrong.

  2. NO TRANSACTION and no XACT_ABORT, across ~10 inserts plus several
     UPDATEs to tbl_lr_head / TBL_LR_CHARGES / TBL_CHALLEN_CHARGES_SALES.

  3. Deletes the previous voucher only when a reference row happens to exist
     for @CSNumber, so a prior posting with no reference is left behind and
     duplicated.

  4. "cast(@PartyName as varchar(20))" truncates the party name in the remark.

  5. Discount is DEBITED with no offsetting credit, so it unbalances the
     voucher on its own unless grand_Total already absorbs it.

  6. The commented-out reference block for the discount line suggests the
     reference behaviour here was never settled.

  NON-POSTING SIDE EFFECTS - PRESERVED VERBATIM
  ---------------------------------------------------------------------------
  The procedure also maintains lr_chrg_challan2challen, is_used_after_closed
  and chal_for2challr_charges, and deletes disallowed charge rows.  That work
  is NOT accounting, but other screens depend on it, so it is kept exactly as
  it was - and now runs inside the same transaction as the posting.

  BALANCE IDENTITY (verify against a sample before deployment)
  ---------------------------------------------------------------------------
      grand_Total + Discount = CGST + SGST + IGST + SUM(charges_amount)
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_credit_invoice
(
    @ChHDID         int,
    @LoginBranchID  int,
    @LoginAccountID int,
    @LoginUserID    int,
    @LoginDeptID    int,
    @isNew          int,
    @finYearID      int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 1001;

    DECLARE @NEW_REF int, @grand_total decimal(19,4), @discount decimal(19,4),
            @cgst decimal(19,4), @sgst decimal(19,4), @igst decimal(19,4),
            @cs_no varchar(50), @cs_date datetime2, @is_final int,
            @cust_id int, @party_name varchar(200), @cust_ledger int,
            @vt_sales int, @doc_type int, @is_post int = 0,
            @vmaster_id int, @line int = 0, @transport_mode int,
            @gst_cgst float, @gst_sgst float, @gst_igst float, @gst_ugst float,
            @gc_no varchar(max) = '', @series_id varchar(150);

    EXEC dbo.[Usp_Getapp_list_elm] 'NEWREFERENCE', 'REFERNCE_TYPE', @NEW_REF OUTPUT;

    SELECT @vt_sales = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Sales';
    SELECT @doc_type = row_id FROM dbo.TBL_APP_LIST_ELM WHERE elm_ref = 'CREDITINVOICE';

    ------------------------------------------------------------------ source
    SELECT  @cgst        = CONVERT(decimal(19,4), ISNULL(CGST,0)),
            @sgst        = CONVERT(decimal(19,4), ISNULL(SGST,0)),
            @igst        = CONVERT(decimal(19,4), ISNULL(IGST,0)),
            @discount    = CONVERT(decimal(19,4), ISNULL(Discount,0)),
            @grand_total = CONVERT(decimal(19,4), ISNULL(grand_Total,0)),
            @cs_date     = create_dt,
            @cs_no       = ISNULL(challen_id,''),
            @is_final    = ISNULL(isFinal,0),
            @cust_id     = chal_for2bus_cust,
            @transport_mode = transport_mode2app_elm
    FROM    dbo.TBL_CHALLEN_HEAD_SALES        -- no NOLOCK: this is the money
    WHERE   row_id = @ChHDID;

    IF @@ROWCOUNT = 0 THROW 51001, 'Credit invoice not found.', 1;
    IF @is_final <> 1 RETURN 0;               -- nothing happens until Final

    SELECT TOP 1 @party_name = cust_name FROM dbo.TBL_BUS_CUST WHERE row_id = @cust_id;

    -- Retained from the working business procedure.  These rates are used by
    -- the credit-invoice workflow outside the accounting line calculation.
    SELECT TOP 1 @gst_cgst = cgst_reg, @gst_sgst = sgst_reg,
                 @gst_igst = igst_reg, @gst_ugst = ugst_reg
    FROM dbo.TBL_GST_TAX_DTLS
    WHERE gst_mode = @transport_mode;

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*=============================================================
          NON-POSTING SIDE EFFECTS - unchanged, now transactional.
        =============================================================*/
        UPDATE lc
           SET lc.lr_chrg_challan2challen = @ChHDID
        FROM   dbo.tbl_lr_head lh
        JOIN   dbo.TBL_CHALLEN_CHARGES_SALES cs ON cs.chal_for2challr_head = lh.row_id
        JOIN   dbo.TBL_LR_CHARGES lc            ON lc.lr_chrg_item2lr_head = lh.row_id
        WHERE  lc.lr_chrg_hd2chrg_hd = cs.chal_charges2charg_head
          AND  ISNULL(cs.is_allow,0) = 1
          AND  cs.chal_for2chal_head = @ChHDID;

        UPDATE lh SET lh.is_used_after_closed = 1
        FROM   dbo.tbl_lr_head lh
        WHERE  EXISTS (SELECT 1
                       FROM   dbo.TBL_CHALLEN_CHARGES_SALES cs
                       JOIN   dbo.TBL_LR_CHARGES lc ON lc.lr_chrg_item2lr_head = lh.row_id
                       WHERE  lc.lr_chrg_hd2chrg_hd = cs.chal_charges2charg_head
                         AND  ISNULL(cs.is_allow,0) = 1
                         AND  cs.chal_for2chal_head = @ChHDID
                         AND  cs.chal_for2challr_head = lh.row_id);

        UPDATE lh SET lh.is_used_after_closed = 1
        FROM   dbo.tbl_lr_head lh
        JOIN   dbo.TBL_CHALLEN_DETAILS_SALES cds ON cds.chal_for2challr_head = lh.row_id
        WHERE  cds.chal_for2chal_head = @ChHDID;

        DELETE FROM dbo.TBL_CHALLEN_CHARGES_SALES
        WHERE  chal_for2chal_head = @ChHDID AND is_allow = 0;

        UPDATE cs
           SET cs.chal_for2challr_charges = lc.row_id
        FROM   dbo.TBL_CHALLEN_CHARGES_SALES cs
        JOIN   dbo.TBL_LR_CHARGES lc
          ON   cs.chal_charges2charg_head = lc.lr_chrg_hd2chrg_hd
         AND   cs.chal_for2chal_head      = lc.lr_chrg_challan2challen
         AND   ISNULL(cs.charges_amount,0) = ISNULL(lc.amount,0)
        WHERE  ISNULL(cs.is_allow,0) = 1
          AND  cs.chal_for2chal_head = @ChHDID;

        /*=============================================================
          POSTING - only when the app variable allows it.
        =============================================================*/
        SELECT @is_post = ISNULL(TRY_CONVERT(int, def_value),0)
        FROM   dbo.TBL_APP_CONFIG_VAR WHERE var_name = 'creditbillsaleposting';

        IF @is_post = 1
        BEGIN
            SELECT @gc_no = COALESCE(@gc_no + ', ', '') + lh.lr_id
            FROM dbo.TBL_CHALLEN_DETAILS_SALES cds
            JOIN dbo.TBL_LR_HEAD lh ON lh.row_id = cds.chal_for2challr_head
            WHERE cds.chal_for2chal_head = @ChHDID;

            DECLARE @series table (InvoiceNumber varchar(50));
            INSERT INTO @series(InvoiceNumber)
            EXEC dbo.lgt_sp_GetCashSeriesNumber @LoginBranchID;
            SELECT TOP (1) @series_id = InvoiceNumber FROM @series;

            SELECT TOP 1 @cust_ledger = bus_cust_ledger2ledgers
            FROM   dbo.TBL_BUS_CUST WHERE row_id = @cust_id;

            IF @cust_ledger IS NULL OR @cust_ledger < 0
                THROW 51002, 'Debtor ledger not available.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.TBL_LEDGERS WHERE row_id = @cust_ledger)
                THROW 51003, 'Debtor ledger not available in ledger master.', 1;

            DECLARE @lines dbo.LGT_VoucherLine;

            -- DEBIT the customer for the invoice value
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                                reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (@line, @cust_ledger, 'DR', @grand_total, 'Credit invoice',
                    @cs_no, @cs_date, @NEW_REF, @cust_id, 'CR');

            -- DEBIT discount given
            IF @discount <> 0
            BEGIN
                DECLARE @disc_ledger int;
                SELECT TOP 1 @disc_ledger = ISNULL(chrg_expenses2ledger,0)
                FROM   dbo.TBL_CHRG_HEAD WHERE chrg_code = '@DSC';
                IF ISNULL(@disc_ledger,0) = 0 THROW 51004, 'Discount charge head has no ledger.', 1;

                SET @line = @line + 1;
                INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
                VALUES (@line, @disc_ledger, 'DR', @discount, 'Discount');
            END

            -- CREDIT each tax that is present
            DECLARE @tax TABLE (amt decimal(19,4), code varchar(10));
            INSERT INTO @tax VALUES (@cgst,'@CGS'), (@sgst,'@SGS'), (@igst,'@IGS');

            IF EXISTS
            (
                SELECT 1
                FROM @tax t
                LEFT JOIN dbo.TBL_CHRG_HEAD ch
                  ON ch.chrg_code = t.code
                 AND ISNULL(ch.chrg_income2ledger,0) > 0
                WHERE t.amt <> 0 AND ch.row_id IS NULL
            )
                THROW 51006, 'GST charge head is not mapped to an income ledger.', 1;

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT  @line + ROW_NUMBER() OVER (ORDER BY t.code),
                    ch.chrg_income2ledger, 'CR', t.amt, 'GST ' + t.code
            FROM    @tax t
            JOIN    dbo.TBL_CHRG_HEAD ch ON ch.chrg_code = t.code
            WHERE   t.amt <> 0 AND ch.chrg_income2ledger IS NOT NULL;

            SELECT @line = ISNULL(MAX(line_no), @line) FROM @lines;

            /*  CREDIT each income ledger for its charges.

                Set-based.  The original looped with the counter increment
                trapped inside "if amount > 0" - a zero-value charge head hung
                the procedure forever.                                        */
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT  @line + ROW_NUMBER() OVER (ORDER BY crgh.chrg_income2ledger),
                    crgh.chrg_income2ledger, 'CR',
                    CONVERT(decimal(19,4), SUM(ISNULL(ccs.charges_amount,0))),
                    'Invoice charges'
            FROM    dbo.TBL_CHALLEN_CHARGES_SALES ccs
            JOIN    dbo.TBL_CHRG_HEAD crgh ON ccs.chal_charges2charg_head = crgh.row_id
            WHERE   ccs.chal_for2chal_head = @ChHDID
            GROUP BY crgh.chrg_income2ledger
            HAVING  SUM(ISNULL(ccs.charges_amount,0)) > 0;

            IF EXISTS (SELECT 1 FROM @lines WHERE ledger_id IS NULL)
                THROW 51005, 'A charge head is not mapped to an income ledger.', 1;

            DECLARE @remarks varchar(max) =
                    'CR Number: ' + ISNULL(@cs_no,'') + ' ; PartyName : ' + ISNULL(@party_name,'');
                    -- the original truncated the name to varchar(20)

            IF EXISTS (SELECT 1 FROM @lines)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
                 @source_obj_id    = @OBJ_ID,
                 @source_row_id    = @ChHDID,
                 @voucher_type_id  = @vt_sales,
                 @doc_num          = @cs_no,
                 @posting_purpose  = 'SALES',
                 @source_detail_id = 0,
                 @branch_id        = @LoginBranchID,
                 @dept_id          = @LoginDeptID,
                 @bus_acc_id       = @LoginAccountID,
                 @user_id          = @LoginUserID,
                 @vch_date         = @cs_date,
                 @vch_doc_type_id  = @doc_type,
                 @remarks          = @remarks,
                 @series_id        = @series_id,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_credit_invoice',
                 @vmaster_row_id   = @vmaster_id OUTPUT;

                UPDATE dbo.TBL_VMASTER SET APIEntry = 0 WHERE row_id = @vmaster_id;
            END;
        END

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
