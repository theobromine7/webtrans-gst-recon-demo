/*==============================================================================
  MIGRATED: lgt_sp_posting_exp_trip_closing        (trip expenses)

  Part of the trip-closing suite created 2026-08-27.  Nothing calls it yet.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION, so its own closing balance check fires only after every
     row is already committed - an error to the caller AND a broken voucher
     left in the ledger.

  2. TWO cursors where two set operations would do: one over the expense rows
     for the debits, one over the grouped payment modes for the credits.

  3. 30 uses of NOLOCK, the highest of the four, including on
     TBL_TRIP_EXPENSE_DETAILS - the amounts being posted.

  4. Money as FLOAT.

  5. The debit cursor takes ISNULL(ch.chrg_expenses2ledger, 0) and never
     checks it, so a charge head with no expense ledger posts a debit to
     ledger 0.  The credit side IS checked.  Now both are.

  6. @VchDocType chosen by TOP 1 over several elm_refs with no ORDER BY.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      DEBIT   one line per expense row, to its charge expense ledger
      CREDIT  grouped by payment mode:
                CASH    -> branch cash ledger
                CREDIT  -> vehicle ledger
                other   -> the row's bank ledger

  No references: this touches expense, cash, bank and vehicle ledgers, never
  a party ledger, so nothing here needs settling.

  Balances by construction: both sides sum the same expense rows.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_exp_trip_closing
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

    DECLARE @Status int = 1, @Message varchar(500) = 'Trip expense posting completed successfully';

    DECLARE @TripNo varchar(100), @VehicleRowId int, @VehicleNo varchar(100),
            @DocNo varchar(150), @VehicleLedger int, @CashLedger int,
            @obj_id int, @vt_journal int, @VchDocType int,
            @VchDate datetime2, @Remarks varchar(500),
            @TotalAmount decimal(19,4), @VmasterRowId int,
            @InvalidExpenseRowId int, @PaymentModeText varchar(100);

    ------------------------------------------------------------------ source
    SELECT TOP 1 @TripNo = ISNULL(t.trip_id, CONVERT(varchar(100), t.row_id)),
                 @VehicleRowId = TRY_CONVERT(int, t.vehicle_no)
    FROM   dbo.tbl_trip t WHERE t.row_id = @nRowId;

    IF ISNULL(@TripNo,'') = ''
        THROW 50001, 'Trip not found for trip expense posting', 1;

    SET @DocNo = @TripNo + '-EXP';

    SELECT TOP 1 @VehicleNo = vm.rto_no, @VehicleLedger = ISNULL(vm.veh2ledger,0)
    FROM   dbo.TBL_VEHICLE_MASTER vm WHERE vm.row_id = @VehicleRowId;

    IF dbo.lgt_fn_ledger_exists(@VehicleLedger) = 0
        THROW 50001, 'Vehicle linking ledger does not exist in ledger master', 1;

    SET @CashLedger = dbo.lgt_fn_branch_ledger(@nLoginBranch);
    IF dbo.lgt_fn_ledger_exists(@CashLedger) = 0
        THROW 50001, 'Branch cash ledger is not mapped', 1;

    SELECT TOP 1
        @InvalidExpenseRowId = ted.row_id,
        @PaymentModeText = pm.name
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS ted
    LEFT JOIN dbo.TBL_APP_LIST_ELM pm ON pm.row_id = ted.payment_mode2app_elm
    WHERE ted.trip_id2trip_head = @nRowId
      AND ISNULL(ted.IsExcluded, 0) = 0
      AND ISNULL(ted.amount, 0) > 0
      AND pm.row_id IS NULL;

    IF @InvalidExpenseRowId IS NOT NULL
        THROW 50001, 'Payment mode is missing or invalid for a trip expense row', 1;

    SELECT TOP 1
        @InvalidExpenseRowId = ted.row_id,
        @PaymentModeText = pm.name
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS ted
    JOIN dbo.TBL_APP_LIST_ELM pm ON pm.row_id = ted.payment_mode2app_elm
    WHERE ted.trip_id2trip_head = @nRowId
      AND ISNULL(ted.IsExcluded, 0) = 0
      AND ISNULL(ted.amount, 0) > 0
      AND UPPER(ISNULL(pm.elm_ref, pm.name)) NOT IN ('CASH', 'CASH1', 'CREDIT')
      AND ISNULL(ted.bankledger2ledger, 0) = 0;

    IF @InvalidExpenseRowId IS NOT NULL
    BEGIN
        SET @Message = CONCAT('Bank ledger is missing for trip expense row ', @InvalidExpenseRowId,
                              ' (payment mode ', ISNULL(@PaymentModeText, 'unknown'), ')');
        THROW 50001, @Message, 1;
    END;

    SELECT TOP 1 @obj_id = tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
    IF ISNULL(@obj_id,0) = 0 THROW 50001, 'Trip object id not found in tbl_nms', 1;

    SET @vt_journal = dbo.lgt_fn_voucher_type('Journal');
    IF @vt_journal = 0 THROW 50001, 'Journal voucher type not found', 1;

    SELECT TOP 1 @VchDocType = row_id
    FROM   dbo.TBL_APP_LIST_ELM
    WHERE  UPPER(elm_ref) IN ('TRIP_EXPENSE','EXPENSE','TRIP')
    ORDER BY CASE UPPER(elm_ref) WHEN 'TRIP_EXPENSE' THEN 1 WHEN 'EXPENSE' THEN 2 ELSE 3 END, row_id;

    SELECT @VchDate = ISNULL(MAX(transaction_date), SYSDATETIME())
    FROM   dbo.TBL_TRIP_EXPENSE_DETAILS
    WHERE  trip_id2trip_head = @nRowId AND ISNULL(IsExcluded,0) = 0;

    SELECT @TotalAmount = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(amount,0))),0)
    FROM   dbo.TBL_TRIP_EXPENSE_DETAILS
    WHERE  trip_id2trip_head = @nRowId AND ISNULL(IsExcluded,0) = 0 AND ISNULL(amount,0) > 0;

    IF @TotalAmount = 0
    BEGIN
        SELECT Status = @Status, Message = 'No trip expense found. Posting skipped.',
               VmasterRowId = 0, TotalAmount = 0;
        RETURN;
    END

    SET @Remarks = 'Trip Expense Posting Trip No: ' + ISNULL(@TripNo,'')
                 + ' Vehicle No: ' + ISNULL(@VehicleNo,'');

    /*======================================================================
      Build the entry.  Both cursors replaced with set operations.
    ======================================================================*/
    DECLARE @lines dbo.LGT_VoucherLine;

    -- DEBIT: one line per expense row, to its charge expense ledger
    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    SELECT ROW_NUMBER() OVER (ORDER BY ted.row_id),
           ISNULL(ch.chrg_expenses2ledger,0), 'DR',
           CONVERT(decimal(19,4), ISNULL(ted.amount,0)),
           LEFT('Trip Expense Debit - ' + ISNULL(ch.title, ISNULL(ch.chrg_code,'Expense'))
                + ' ' + ISNULL(ted.description,''), 500)
    FROM   dbo.TBL_TRIP_EXPENSE_DETAILS ted
    JOIN   dbo.TBL_CHRG_HEAD ch ON ch.row_id = ted.charge2charge_head
    WHERE  ted.trip_id2trip_head = @nRowId
      AND  ISNULL(ted.IsExcluded,0) = 0
      AND  ISNULL(ted.amount,0) > 0;

    -- the original never validated this side
    IF EXISTS (SELECT 1 FROM @lines WHERE dr_cr = 'DR' AND ISNULL(ledger_id,0) = 0)
        THROW 50001, 'A trip expense charge head is not mapped to an expense ledger', 1;

    DECLARE @n int = (SELECT ISNULL(MAX(line_no),0) FROM @lines);

    -- CREDIT: grouped by how it was paid
    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    SELECT @n + ROW_NUMBER() OVER (ORDER BY g.ledger_id), g.ledger_id, 'CR', g.amt, g.narration
    FROM (
        SELECT ledger_id = CASE
                                WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN @CashLedger
                                WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN @VehicleLedger
                                ELSE ISNULL(ted.bankledger2ledger,0) END,
               narration = CASE
                                WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN 'Trip Expense Credit - Branch Cash Ledger'
                                WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN 'Trip Expense Credit - Vehicle Ledger'
                                ELSE 'Trip Expense Credit - Bank Ledger' END,
               amt = SUM(CONVERT(decimal(19,4), ISNULL(ted.amount,0)))
        FROM   dbo.TBL_TRIP_EXPENSE_DETAILS ted
        JOIN   dbo.TBL_APP_LIST_ELM pm ON pm.row_id = ted.payment_mode2app_elm
        WHERE  ted.trip_id2trip_head = @nRowId
          AND  ISNULL(ted.IsExcluded,0) = 0
          AND  ISNULL(ted.amount,0) > 0
        GROUP BY CASE
                      WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN @CashLedger
                      WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN @VehicleLedger
                      ELSE ISNULL(ted.bankledger2ledger,0) END,
                 CASE
                      WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN 'Trip Expense Credit - Branch Cash Ledger'
                      WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN 'Trip Expense Credit - Vehicle Ledger'
                      ELSE 'Trip Expense Credit - Bank Ledger' END
    ) g
    WHERE g.amt > 0;
    IF EXISTS (SELECT 1 FROM @lines WHERE dr_cr = 'CR' AND ISNULL(ledger_id,0) = 0)
        THROW 50001, 'Credit ledger is missing for trip expense posting', 1;

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @obj_id,
         @source_row_id    = @nRowId,
         @voucher_type_id  = @vt_journal,
         @doc_num          = @DocNo,
         @posting_purpose  = 'TRIP_EXPENSE',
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
         @caller           = 'lgt_sp_posting_exp_trip_closing',
         @vmaster_row_id   = @VmasterRowId OUTPUT;
    END;

    SELECT Status = @Status, Message = @Message,
           VmasterRowId = @VmasterRowId, TotalAmount = @TotalAmount;
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
