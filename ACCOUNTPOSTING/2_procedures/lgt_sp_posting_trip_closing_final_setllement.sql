/*==============================================================================
  MIGRATED: lgt_sp_posting_trip_closing_final_setllement

  (The name is misspelled in the database - "setllement".  Kept exactly as it
  is, because callers will use that spelling.)

  Part of the trip-closing suite created 2026-08-27.  Nothing calls it yet.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION - its closing balance check runs after the rows are
     committed.

  2. *** A ZERO BALANCE IS TREATED AS AN ERROR ***

         IF ROUND(@PostingAmount,2) = 0
             THROW 50001, 'Final settlement balance amount is zero. Posting not required.', 1;

     A trip whose advances exactly match its expenses is the CORRECT outcome,
     not a failure.  Throwing means the caller - most likely a trip-closing
     screen or a batch that closes many trips - gets an exception on a
     perfectly good trip, and anything wrapping several trips in one
     transaction would roll all of them back.
     Now returns cleanly with 'Posting not required', like its three siblings
     do for a zero total.

  3. Money as FLOAT throughout, including @BalanceAmount which is a signed
     difference - the worst place for float drift, because the SIGN decides
     whether this is a Receipt or a Payment.  A balance of 0.0000001 from
     float error would post a voucher in the wrong direction.  Now
     decimal(19,4), and the zero test uses a tolerance.

  4. 19 uses of NOLOCK on the advance, expense, fuel and fastag sources - the
     four numbers the settlement is computed from.

  5. Two detail row ids are allocated up front with lgt_sp_CreateRowID before
     either branch runs, so a THROW between them silently burns ids.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      balance = advances - (cash expenses + cash fuel + cash fastag)

      balance > 0  -> Receipt   DEBIT  driver ledger    + NEW reference
                                CREDIT vehicle ledger
      balance < 0  -> Payment   DEBIT  vehicle ledger
                                CREDIT driver ledger    + NEW reference
      balance = 0  -> nothing to post

  Note the reference sits on the DEBIT line when positive and the CREDIT line
  when negative; that asymmetry is in the original and is preserved.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_trip_closing_final_setllement
(
    @nRowId        int,
    @nLoginBranch  int,
    @nLoginAccount int,
    @nLoginUser    int,
    @LoginDeptID   int,
    @finYearID     int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Status int = 1,
            @Message varchar(500) = 'Trip final settlement posting completed successfully';

    DECLARE @TripNo varchar(100), @VehicleRowId int, @VehicleNo varchar(100),
            @DriverRowId int, @DriverLedger int, @VehicleLedger int,
            @VchDate datetime2, @DocNum varchar(150), @Remarks varchar(500),
            @obj_id int, @vt int, @vt_name varchar(20), @new_ref int, @VchDocType int,
            @CashPayMode int, @CashPayMode2 int,
            @AdvanceLhs decimal(19,4), @AdvanceTs decimal(19,4), @AdvanceNonDoc decimal(19,4),
            @AdvanceAmt decimal(19,4), @ExpenseAmt decimal(19,4),
            @FuelExp decimal(19,4), @FastTagAmt decimal(19,4),
            @Balance decimal(19,4), @PostingAmount decimal(19,4),
            @VmasterRowId int;

    ------------------------------------------------------------------ source
    SELECT TOP 1 @TripNo = ISNULL(t.trip_id, CONVERT(varchar(100), t.row_id)),
                 @VehicleRowId = TRY_CONVERT(int, t.vehicle_no),
                 @VchDate = ISNULL(t.close_date, SYSDATETIME()),
                 @DriverRowId = t.driver2employee
    FROM   dbo.tbl_trip t WHERE t.row_id = @nRowId;

    IF ISNULL(@TripNo,'') = ''
        THROW 50001, 'Trip not found for final settlement posting', 1;

    SELECT TOP 1 @VehicleNo = vm.rto_no, @VehicleLedger = ISNULL(vm.veh2ledger,0)
    FROM   dbo.TBL_VEHICLE_MASTER vm WHERE vm.row_id = @VehicleRowId;
    IF dbo.lgt_fn_ledger_exists(@VehicleLedger) = 0
        THROW 50001, 'Vehicle ledger is not mapped or does not exist', 1;

    IF ISNULL(@DriverRowId,0) = 0
        THROW 50001, 'Driver is not mapped in trip', 1;

    SELECT TOP 1 @DriverLedger = ISNULL(emp2ledger,0)
    FROM   dbo.tbl_employee_master WHERE row_id = @DriverRowId;
    IF dbo.lgt_fn_ledger_exists(@DriverLedger) = 0
        THROW 50001, 'Driver ledger is not mapped or does not exist', 1;

    SET @CashPayMode  = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
    SET @CashPayMode2 = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','CASH');

    /*--------------------------------------------------------- the balance
      advances, less what was spent in cash on the trip.                    */
    SELECT @AdvanceLhs = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(la.amount,0))),0)
    FROM   dbo.tbl_lhs_advance la
    JOIN   dbo.tbl_lhs_head lh ON lh.row_id = la.lhs_advance2lhs_head
    JOIN   dbo.tbl_trip tp     ON tp.row_id = lh.lhs_head2trip
    WHERE  tp.row_id = @nRowId;

    SELECT @AdvanceTs = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(tc.amount,0))),0)
    FROM   dbo.TBL_TEMPOSHEET_HEAD tm
    JOIN   dbo.tbl_trip tp ON tm.ts_head2trip = tp.row_id
    JOIN   dbo.TBL_TS_PURCHASE_CHARGES tc ON tc.ts_purchase_chrg2ts_head = tm.row_id
    JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = tc.ts_purchase_chrg2chrg_head
    WHERE  tp.row_id = @nRowId AND ch.chrg_code = '@ADV';

    /*  Advances raised against the trip directly, with no LHS behind them.
        The original reads these from tbl_lhs_advance where the LHS link is
        absent (-1 or 0) - there is no separate "without document" table.     */
    SELECT @AdvanceNonDoc = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(ad.amount,0))),0)
    FROM   dbo.tbl_lhs_advance ad
    WHERE  ad.triprow_id = @nRowId
      AND  ISNULL(ad.lhs_advance2lhs_head,0) IN (-1,0);

    SET @AdvanceAmt = @AdvanceLhs + @AdvanceTs + @AdvanceNonDoc;

    SELECT @ExpenseAmt = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(te.amount,0))),0)
    FROM   dbo.TBL_TRIP_EXPENSE_DETAILS te
    WHERE  te.trip_id2trip_head = @nRowId AND ISNULL(te.IsExcluded,0) = 0
      AND  ISNULL(te.payment_mode2app_elm,0) IN (@CashPayMode, @CashPayMode2);

    SELECT @FuelExp = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(fd.total_amount,0))),0)
    FROM   dbo.tbl_fuel_details fd
    WHERE  fd.trip_id2trip_head = @nRowId AND ISNULL(fd.IsExcluded,0) = 0
      AND  ISNULL(fd.payment_method2app_elm,0) IN (@CashPayMode, @CashPayMode2);

    SELECT @FastTagAmt = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(ft.amount,0))),0)
    FROM   dbo.tbl_toll_tax_detail ft
    WHERE  ft.trip_id2trip_head = @nRowId AND ISNULL(ft.IsExcluded,0) = 0
      AND  ISNULL(ft.payment_mode2app_elm,0) IN (@CashPayMode, @CashPayMode2);

    SET @Balance       = @AdvanceAmt - (@ExpenseAmt + @FuelExp + @FastTagAmt);
    SET @PostingAmount = ABS(@Balance);

    /*  A settled trip is a SUCCESS, not an error.  The original threw here. */
    IF @PostingAmount <= 0.005
    BEGIN
        SELECT Status = @Status,
               Message = 'Final settlement balance amount is zero. Posting not required.',
               VmasterRowId = 0, AdvanceAmount = @AdvanceAmt, FastTagAmount = @FastTagAmt,
               ExpenseAmount = @ExpenseAmt, FuelAmount = @FuelExp, BalanceAmount = @Balance,
               SettlementType = 'Final Settlement', VoucherTypeName = NULL;
        RETURN;
    END

    ------------------------------------------------------------------ voucher
    SET @vt_name = CASE WHEN @Balance > 0 THEN 'Receipt' ELSE 'Payment' END;
    SET @vt = dbo.lgt_fn_voucher_type(@vt_name);
    IF @vt = 0
    BEGIN
        DECLARE @m varchar(200) = @vt_name + ' voucher type not found';
        THROW 50001, @m, 1;
    END

    SELECT TOP 1 @obj_id = tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
    IF ISNULL(@obj_id,0) = 0 THROW 50001, 'Trip object id not found in tbl_nms', 1;

    SELECT @new_ref = ref_new FROM dbo.vw_lgt_constants;

    SELECT TOP 1 @VchDocType = row_id
    FROM   dbo.TBL_APP_LIST_ELM
    WHERE  UPPER(elm_ref) IN ('TRIP_SETTLEMENT','SETTLEMENT','TRIP')
    ORDER BY CASE UPPER(elm_ref) WHEN 'TRIP_SETTLEMENT' THEN 1
                                 WHEN 'SETTLEMENT' THEN 2 ELSE 3 END, row_id;

    SET @DocNum  = @TripNo + '-FINAL-SETTLEMENT';
    SET @Remarks = LEFT('Trip Final Settlement Trip No: ' + ISNULL(@TripNo,'')
                      + ' Vehicle No: ' + ISNULL(@VehicleNo,'')
                      + ' Balance Amount: ' + CONVERT(varchar(50), @Balance), 500);

    DECLARE @lines dbo.LGT_VoucherLine;
    DECLARE @ref_id varchar(250) = @TripNo + '/' + ISNULL(@VehicleNo,'');

    IF @Balance > 0
        -- driver owes the company: receive from the driver
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                            reference_id, reference_date, reference_type, ref_from_doc)
        VALUES (1, @DriverLedger,  'DR', @PostingAmount, 'Final Settlement Debit - Driver Account',
                @ref_id, @VchDate, @new_ref, 'TRIP_FINAL_SETTLEMENT'),
               (2, @VehicleLedger, 'CR', @PostingAmount, 'Final Settlement Credit - Vehicle Account',
                NULL, NULL, NULL, NULL);
    ELSE
        -- company owes the driver: pay the driver
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                            reference_id, reference_date, reference_type, ref_from_doc)
        VALUES (1, @VehicleLedger, 'DR', @PostingAmount, 'Final Settlement Debit - Vehicle Account',
                NULL, NULL, NULL, NULL),
               (2, @DriverLedger,  'CR', @PostingAmount, 'Final Settlement Credit - Driver Account',
                @ref_id, @VchDate, @new_ref, 'TRIP_FINAL_SETTLEMENT');

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @obj_id,
         @source_row_id    = @nRowId,
         @voucher_type_id  = @vt,
         @doc_num          = @DocNum,
         @posting_purpose  = 'TRIP_FINAL_SETTLEMENT',
         @source_detail_id = 0,
         @branch_id        = @nLoginBranch,
         @dept_id          = @LoginDeptID,
         @bus_acc_id       = @nLoginAccount,
         @user_id          = @nLoginUser,
         @fin_year_id      = @finYearID,
         @vch_date         = @VchDate,
         @vch_doc_type_id  = @VchDocType,
         @remarks          = @Remarks,
         @on_existing      = 'AUTO',
         @caller           = 'lgt_sp_posting_trip_closing_final_setllement',
         @vmaster_row_id   = @VmasterRowId OUTPUT;
    END;

    SELECT Status = @Status, Message = @Message,
           VmasterRowId = @VmasterRowId, AdvanceAmount = @AdvanceAmt,
           FastTagAmount = @FastTagAmt, ExpenseAmount = @ExpenseAmt,
           FuelAmount = @FuelExp, BalanceAmount = @Balance,
           SettlementType = 'Final Settlement', VoucherTypeName = @vt_name;
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
