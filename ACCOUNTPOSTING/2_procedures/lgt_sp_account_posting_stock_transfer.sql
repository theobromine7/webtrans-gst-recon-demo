/*==============================================================================
  MIGRATED: lgt_sp_account_posting_stock_transfer

  RISK: LOW.  TBL_TRANSFER_HEAD holds 66 rows.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. It deletes the previous voucher with three unqualified DELETEs keyed on
     doc_num + _f_obj_id + _f_row_id, OUTSIDE any check that the delete
     matched what it expected.  Combined with no XACT_ABORT, a failure part
     way leaves the document with its old voucher gone and no new one.

  2. It posts TWO vouchers - a Purchase for freight and a Payment for advance
     - from one procedure with a single transaction spanning both, but no
     purpose marker.  Under the new key both are legitimate; they are now
     told apart by STOCK_TRANSFER_FREIGHT and STOCK_TRANSFER_ADVANCE.

  3. The Payment voucher credits the branch ledger and debits the vendor, but
     writes its reference as "against" (268435683) while the Purchase writes
     "new" (268435682).  Preserved as-is - that is correct behaviour, an
     advance offsets an existing balance.

  4. Financial year resolved with GETDATE() instead of transdate.

  5. @FreightLedger / @AdvanceLedger come from MAX(ch.chrg_income2ledger)
     with no check that a row was found; a missing @FRT or @ADV charge head
     silently yields NULL and posts to a NULL ledger.  Now validated.

  BOTH VOUCHERS POST OR NEITHER DOES.  The two framework calls are wrapped in
  one explicit transaction; lgt_sp_post_voucher detects the outer transaction
  and joins it rather than opening its own.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_stock_transfer
(
    @nRowId int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NEW_REF     int = 268435682,
            @AGAINST_REF int = 268435683,
            @BUS_ACC     int = 268435457,
            @BUS_DEPT    int = 268435502,
            @OBJ_ID      int = 431;

    DECLARE @st_no varchar(100), @branch_id int, @user_id int, @vendor_id int,
            @vendor_name varchar(500), @trans_date datetime2,
            @freight decimal(19,4), @advance decimal(19,4),
            @freight_ledger int, @advance_ledger int,
            @cust_ledger int, @branch_ledger int,
            @vt_purchase int, @vt_payment int, @vmaster_id int;

    ------------------------------------------------------------------ source
    SELECT  @st_no      = transferno,
            @branch_id  = trans_from_1br2branch,
            @user_id    = trans_create2user,
            @vendor_id  = trans_vendors2bus_cust,
            @trans_date = transdate
    FROM    dbo.TBL_TRANSFER_HEAD
    WHERE   row_id = @nRowId;

    IF @@ROWCOUNT = 0     THROW 51001, 'Stock transfer not found.', 1;
    IF @trans_date IS NULL THROW 51002, 'Transfer date is missing.', 1;

    SELECT @freight = CONVERT(decimal(19,4), ISNULL(SUM(tc.amount),0)),
           @freight_ledger = MAX(ch.chrg_income2ledger)
    FROM   dbo.TBL_TRANSFER_CHARGES tc
    JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = tc.trans_chrg_hd2chrg_hd
    WHERE  ch.chrg_code = '@FRT' AND tc.trans_chrg_det2trans_head = @nRowId;

    SELECT @advance = CONVERT(decimal(19,4), ISNULL(SUM(tc.amount),0)),
           @advance_ledger = MAX(ch.chrg_income2ledger)
    FROM   dbo.TBL_TRANSFER_CHARGES tc
    JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = tc.trans_chrg_hd2chrg_hd
    WHERE  ch.chrg_code = '@ADV' AND tc.trans_chrg_det2trans_head = @nRowId;

    SELECT @branch_ledger = ISNULL(branches2ledgers,0) FROM dbo.TBL_BRANCH   WHERE row_id = @branch_id;
    SELECT @cust_ledger   = ISNULL(bus_cust_ledger2ledgers,0), @vendor_name = cust_name
    FROM   dbo.tbl_bus_cust WHERE row_id = @vendor_id;

    SELECT @vt_purchase = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Purchase';
    SELECT @vt_payment  = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Payment';

    IF @cust_ledger = 0   THROW 51003, 'Vendor is not linked to a ledger.', 1;
    IF @branch_ledger = 0 THROW 51004, 'Branch is not linked to a ledger.', 1;

    DECLARE @remarks varchar(max) =
            'Stock Transfer NO.- ' + ISNULL(@st_no,'ST') + ', VENDOR : ' + ISNULL(@vendor_name,'');

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*================================================ 1. freight (Purchase) */
        IF @freight > 0
        BEGIN
            IF ISNULL(@freight_ledger,0) = 0
                THROW 51005, 'Charge head @FRT has no income ledger mapped.', 1;

            DECLARE @lf dbo.LGT_VoucherLine;
            INSERT INTO @lf (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @cust_ledger,    'CR', @freight, 'Stock transfer freight - vendor',
                    @st_no, @trans_date, @NEW_REF, @vendor_id, 'STOCK TRANSFER'),
                   (2, @freight_ledger, 'DR', @freight, 'Stock transfer freight', NULL, NULL, NULL, NULL, NULL);

            IF EXISTS (SELECT 1 FROM @lf)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines            = @lf,
                 @source_obj_id    = @OBJ_ID,
                 @source_row_id    = @nRowId,
                 @voucher_type_id  = @vt_purchase,
                 @doc_num          = @st_no,
                 @posting_purpose  = 'STOCK_TRANSFER_FREIGHT',
                 @source_detail_id = 0,
                 @branch_id        = @branch_id,
                 @dept_id          = @BUS_DEPT,
                 @bus_acc_id       = @BUS_ACC,
                 @user_id          = @user_id,
                 @vch_date         = @trans_date,
                 @remarks          = @remarks,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_stock_transfer',
                 @vmaster_row_id   = @vmaster_id OUTPUT;
            END;
        END

        /*================================================ 2. advance (Payment) */
        IF @advance > 0
        BEGIN
            DECLARE @la dbo.LGT_VoucherLine;
            INSERT INTO @la (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @branch_ledger, 'CR', @advance, 'Stock transfer advance - branch',
                    NULL, NULL, NULL, NULL, NULL),
                   (2, @cust_ledger,   'DR', @advance, 'Stock transfer advance - vendor',
                    @st_no, @trans_date, @AGAINST_REF, @vendor_id, 'STOCK TRANSFER');

            IF EXISTS (SELECT 1 FROM @la)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines            = @la,
                 @source_obj_id    = @OBJ_ID,
                 @source_row_id    = @nRowId,
                 @voucher_type_id  = @vt_payment,
                 @doc_num          = @st_no,
                 @posting_purpose  = 'STOCK_TRANSFER_ADVANCE',
                 @source_detail_id = 0,
                 @branch_id        = @branch_id,
                 @dept_id          = @BUS_DEPT,
                 @bus_acc_id       = @BUS_ACC,
                 @user_id          = @user_id,
                 @vch_date         = @trans_date,
                 @remarks          = @remarks,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_stock_transfer',
                 @vmaster_row_id   = @vmaster_id OUTPUT;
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
