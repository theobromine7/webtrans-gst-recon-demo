/*==============================================================================
  MIGRATED: lgt_sp_account_posting_additional_charges

  RISK: NONE.  tbl_additional_charge_head holds 0 rows and _f_obj_id = 100 has
  produced 0 vouchers.  Never used, so nothing can regress.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** CHARGE-CODE MISMATCH - MUNSHIYANA AND BILTY ARE DOUBLE COUNTED ***

     The header sums use codes WITHOUT the '@' prefix:
         @MunshiyanaAmount = SUM(CASE WHEN chh.chrg_code = 'MUN'   ...)
         @BiltyAmount      = SUM(CASE WHEN chh.chrg_code = 'BILTY' ...)

     but the main debit cursor excludes them WITH the prefix:
         AND chh.chrg_code not IN ('@MUN','@BILTY')

     So when the real code is 'MUN', the cursor does NOT exclude it - the
     amount is debited inside the main Purchase voucher AND posted again as
     its own Journal voucher.  When the code is '@MUN', the sums are 0 and no
     Journal is raised at all.  The two halves cannot both be right.

     Resolved here by matching on both spellings consistently, in one place.
     CONFIRM WITH YOUR TEAM which spelling TBL_CHRG_HEAD actually uses before
     the first live document.

  2. Four vouchers were posted with the SAME (_f_obj_id, _f_row_id) and only
     the voucher type to tell them apart - and three of them are Journal, so
     TDS, Munshiyana and Bilty were mutually indistinguishable.  Under the new
     key they carry purposes ADDL_CHARGE / TDS / MUNSHIYANA / BILTY.

  3. Inline row-id allocation (tbl_rowids + POWER(2,28)) repeated 10 times.
  4. GETDATE() used for vch_date instead of the document date.
  5. @total_amount <= 0 validation is commented out in the original.

  BALANCE IDENTITY (verify before first use)
  ---------------------------------------------------------------------------
      Purchase voucher:  charge_amount = SUM(detail amounts excluding
                                             munshiyana and bilty)
  If that does not hold, the framework rejects the posting with the exact
  difference rather than writing a broken voucher.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_additional_charges
(
    @nAdditionalChargeHeadRowId int,
    @nLoginBranchRowId          int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NEW_REF     int = 268435682,
            @AGAINST_REF int = 268435683,
            @OBJ_ID      int = 100;

    DECLARE @doc_no varchar(50), @doc_date datetime2, @branch_id int, @user_id int,
            @total decimal(19,4), @vendor_id int, @vendor_ledger int,
            @bus_acc int, @dept int, @tds decimal(19,4),
            @mun decimal(19,4), @bilty decimal(19,4),
            @vt_purchase int, @vt_journal int, @vmaster_id int, @remarks varchar(max);

    SELECT @vt_purchase = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Purchase';
    SELECT @vt_journal  = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Journal';

    ------------------------------------------------------------------ source
    SELECT  @doc_no    = doc_no,
            @doc_date  = doc_date,
            @branch_id = branch2branch,
            @user_id   = TRY_CONVERT(int, create_user),
            @total     = CONVERT(decimal(19,4), ISNULL(charge_amount,0)),
            @vendor_id = vendor2bus_cust,
            @bus_acc   = busacc2bus_acc,
            @dept      = dept2bus_dept,
            @tds       = CONVERT(decimal(19,4), ISNULL(tds_amount,0))
    FROM    dbo.tbl_additional_charge_head
    WHERE   row_id = @nAdditionalChargeHeadRowId;

    IF @@ROWCOUNT = 0     THROW 51001, 'Additional charge document not found.', 1;
    IF @bus_acc  IS NULL  THROW 51002, 'Business account must not be null.', 1;
    IF @dept     IS NULL  THROW 51003, 'Department must not be null.', 1;
    IF @doc_date IS NULL  THROW 51004, 'Document date is missing.', 1;

    /*  Munshiyana / Bilty, matched on BOTH spellings.  See header note 1.   */
    SELECT  @mun   = CONVERT(decimal(19,4), ISNULL(SUM(CASE WHEN chh.chrg_code IN ('MUN','@MUN')     THEN ISNULL(d.amount,0) ELSE 0 END),0)),
            @bilty = CONVERT(decimal(19,4), ISNULL(SUM(CASE WHEN chh.chrg_code IN ('BILTY','@BILTY') THEN ISNULL(d.amount,0) ELSE 0 END),0))
    FROM    dbo.tbl_additional_charge_detail d
    JOIN    dbo.TBL_CHRG_HEAD chh ON chh.row_id = d.charge_head2chrg_head
    WHERE   d.parent2additional_charge_head = @nAdditionalChargeHeadRowId;

    SELECT @vendor_ledger = bus_cust_ledger2ledgers
    FROM   dbo.tbl_bus_cust WHERE row_id = @vendor_id;

    IF @vendor_ledger IS NULL
        THROW 51005, 'Vendor is not mapped to a ledger.', 1;

    SET @remarks = 'Additional Charge No: ' + ISNULL(@doc_no,'');

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*============================== 1. main charge voucher (Purchase) ===*/
        IF @total <> 0
        BEGIN
            DECLARE @lm dbo.LGT_VoucherLine;

            INSERT INTO @lm (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'CR', @total, 'Additional charge - vendor',
                    @doc_no, @doc_date, @NEW_REF, @vendor_id, 'ADDITIONAL CHARGE');

            -- one debit per expense ledger, munshiyana and bilty excluded
            INSERT INTO @lm (line_no, ledger_id, dr_cr, amount, narration)
            SELECT  1 + ROW_NUMBER() OVER (ORDER BY chh.chrg_expenses2ledger),
                    chh.chrg_expenses2ledger, 'DR',
                    CONVERT(decimal(19,4), SUM(ISNULL(d.amount,0))),
                    'Additional charge'
            FROM    dbo.tbl_additional_charge_detail d
            JOIN    dbo.TBL_CHRG_HEAD chh ON chh.row_id = d.charge_head2chrg_head
            WHERE   d.parent2additional_charge_head = @nAdditionalChargeHeadRowId
              AND   chh.chrg_code NOT IN ('MUN','@MUN','BILTY','@BILTY')
            GROUP BY chh.chrg_expenses2ledger
            HAVING  SUM(ISNULL(d.amount,0)) <> 0;

            IF EXISTS (SELECT 1 FROM @lm WHERE ledger_id IS NULL)
                THROW 51006, 'A charge head is not mapped to an expense ledger.', 1;

            IF EXISTS (SELECT 1 FROM @lm)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lm, @source_obj_id = @OBJ_ID, @source_row_id = @nAdditionalChargeHeadRowId,
                 @voucher_type_id = @vt_purchase, @doc_num = @doc_no,
                 @posting_purpose = 'ADDL_CHARGE', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @vch_date = @doc_date, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_additional_charges',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*============================================ 2. TDS (Journal) ======*/
        IF @tds <> 0
        BEGIN
            DECLARE @tds_ledger int;
            SELECT TOP 1 @tds_ledger = ISNULL(tm.tds_nature2ledger,0)
            FROM   dbo.TBL_BUS_CUST bc
            JOIN   dbo.TBL_TDS_MASTER tds ON tds.row_id = bc.tds2tds_mastr
            JOIN   dbo.TBL_TDS_NATURE tm  ON tm.row_id  = tds.tds_master2tds_nature
            WHERE  bc.row_id = @vendor_id;

            IF ISNULL(@tds_ledger,0) = 0 THROW 51007, 'No ledger linked to the vendor TDS nature.', 1;

            DECLARE @lt dbo.LGT_VoucherLine;
            INSERT INTO @lt (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @tds, 'TDS', @doc_no, @doc_date, @AGAINST_REF, @vendor_id, 'ADDITIONAL CHARGE'),
                   (2, @tds_ledger,    'CR', @tds, 'TDS', NULL, NULL, NULL, NULL, NULL);

            SET @remarks = 'Additional Charge TDS - ' + ISNULL(@doc_no,'');
            IF EXISTS (SELECT 1 FROM @lt)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lt, @source_obj_id = @OBJ_ID, @source_row_id = @nAdditionalChargeHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @doc_no,
                 @posting_purpose = 'TDS', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @vch_date = @doc_date, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_additional_charges',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*===================================== 3. Munshiyana (Journal) ======*/
        IF @mun <> 0
        BEGIN
            DECLARE @mun_ledger int;
            SELECT TOP 1 @mun_ledger = chrg_expenses2ledger
            FROM   dbo.TBL_CHRG_HEAD WHERE chrg_code IN ('MUN','@MUN');
            IF @mun_ledger IS NULL THROW 51008, 'Munshiyana ledger missing.', 1;

            DECLARE @lu dbo.LGT_VoucherLine;
            INSERT INTO @lu (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @mun, 'Munshiyana', @doc_no, @doc_date, @AGAINST_REF, @vendor_id, 'ADDITIONAL CHARGE'),
                   (2, @mun_ledger,    'CR', @mun, 'Munshiyana', NULL, NULL, NULL, NULL, NULL);

            SET @remarks = 'Additional Charge MUNSHIYANA - ' + ISNULL(@doc_no,'');
            IF EXISTS (SELECT 1 FROM @lu)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lu, @source_obj_id = @OBJ_ID, @source_row_id = @nAdditionalChargeHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @doc_no,
                 @posting_purpose = 'MUNSHIYANA', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @vch_date = @doc_date, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_additional_charges',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;
        END

        /*========================================== 4. Bilty (Journal) ======*/
        IF @bilty <> 0
        BEGIN
            DECLARE @bilty_ledger int;
            SELECT TOP 1 @bilty_ledger = chrg_expenses2ledger
            FROM   dbo.TBL_CHRG_HEAD WHERE chrg_code IN ('BILTY','@BILTY');
            IF @bilty_ledger IS NULL THROW 51009, 'Bilty ledger missing.', 1;

            DECLARE @lb dbo.LGT_VoucherLine;
            INSERT INTO @lb (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @vendor_ledger, 'DR', @bilty, 'Bilty', @doc_no, @doc_date, @AGAINST_REF, @vendor_id, 'ADDITIONAL CHARGE'),
                   (2, @bilty_ledger,  'CR', @bilty, 'Bilty', NULL, NULL, NULL, NULL, NULL);

            SET @remarks = 'Additional Charge BILTY - ' + ISNULL(@doc_no,'');
            IF EXISTS (SELECT 1 FROM @lb)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lb, @source_obj_id = @OBJ_ID, @source_row_id = @nAdditionalChargeHeadRowId,
                 @voucher_type_id = @vt_journal, @doc_num = @doc_no,
                 @posting_purpose = 'BILTY', @source_detail_id = 0,
                 @branch_id = @branch_id, @dept_id = @dept, @bus_acc_id = @bus_acc,
                 @user_id = @user_id, @vch_date = @doc_date, @remarks = @remarks,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_additional_charges',
                 @vmaster_row_id = @vmaster_id OUTPUT;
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
