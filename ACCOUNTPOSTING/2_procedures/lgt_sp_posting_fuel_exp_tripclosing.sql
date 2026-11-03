/*==============================================================================
  MIGRATED: lgt_sp_posting_fuel_exp_tripclosing        (fuel)

  Part of the trip-closing suite created 2026-08-27.  Nothing calls it yet.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION - its closing balance check runs after everything is
     already committed.

  2. *** doc_num IS THE BARE TRIP NUMBER ***
     The other three suffix it (-EXP, -FASTTRACK, -FINAL-SETTLEMENT); this one
     writes doc_num = @TripNo with no suffix.  Its delete-before-repost then
     matches on (trip, obj, Journal, doc_num = @TripNo), which is the same
     shape any other Journal voucher on that trip would have.  Under the old
     scheme that was a live collision risk; the posting purpose now keys the
     voucher properly, so the doc_num is cosmetic.  Left as-is to preserve
     what reports expect.

  3. 28 uses of NOLOCK, including on tbl_fuel_details.

  4. Money as FLOAT.

  5. A cursor whose CTE already does the grouping - the loop then re-reads the
     payment mode per row with another lookup.  Pure set work.

  6. The CREDIT branch groups CASH and BANK rows but leaves vendor rows
     UNGROUPED (one line per fuel row), so a trip with several credit fills
     from one pump produces several vendor lines each with its own reference.
     That is deliberate - each fill references its own LHS - and is preserved.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      DEBIT   ledger from app var LGT_FUEL_DEBIT_LEDGER    total
      CREDIT  CASH   -> vehicle ledger        (grouped)
              other  -> the row's bank ledger (grouped)
              CREDIT -> petrol pump ledger    (one line per fill)
                        + NEW reference, party = pump, ref = LHS no / vehicle

  Balances by construction: both sides sum the same fuel rows.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_fuel_exp_tripclosing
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

    DECLARE @Status int = 1, @Message varchar(500) = 'Fuel posting completed successfully';

    DECLARE @TripNo varchar(100), @VehicleRowId int, @VehicleNo varchar(100),
            @VehicleLedger int, @DebitLedger int, @TotalAmount decimal(19,4),
            @obj_id int, @vt_journal int, @new_ref int, @VchDocType int,
            @VchDate datetime2, @Remarks varchar(500), @VmasterRowId int;

    ------------------------------------------------------------------ source
    SELECT TOP 1 @TripNo = ISNULL(t.trip_id, CONVERT(varchar(100), t.row_id)),
                 @VehicleRowId = TRY_CONVERT(int, t.vehicle_no)
    FROM   dbo.tbl_trip t WHERE t.row_id = @nRowId;

    IF ISNULL(@TripNo,'') = ''
        THROW 50001, 'Trip not found for fuel posting', 1;

    SELECT TOP 1 @VehicleNo = vm.rto_no, @VehicleLedger = ISNULL(vm.veh2ledger,0)
    FROM   dbo.TBL_VEHICLE_MASTER vm WHERE vm.row_id = @VehicleRowId;

    SET @DebitLedger = dbo.lgt_fn_app_var_int('LGT_FUEL_DEBIT_LEDGER');
    IF @DebitLedger = 0
        THROW 50001, 'Fuel debit ledger app variable LGT_FUEL_DEBIT_LEDGER is not configured', 1;
    IF dbo.lgt_fn_ledger_exists(@DebitLedger) = 0
        THROW 50001, 'Fuel debit ledger does not exist in ledger master', 1;

    SELECT TOP 1 @obj_id = tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
    IF ISNULL(@obj_id,0) = 0 THROW 50001, 'Trip object id not found in tbl_nms', 1;

    SET @vt_journal = dbo.lgt_fn_voucher_type('Journal');
    IF @vt_journal = 0 THROW 50001, 'Journal voucher type not found', 1;

    SELECT @new_ref = ref_new FROM dbo.vw_lgt_constants;

    SELECT TOP 1 @VchDocType = row_id
    FROM   dbo.TBL_APP_LIST_ELM
    WHERE  UPPER(elm_ref) IN ('FUEL','TRIP')
    ORDER BY CASE UPPER(elm_ref) WHEN 'FUEL' THEN 1 ELSE 2 END, row_id;

    SELECT @VchDate = ISNULL(MAX(fuel_date), SYSDATETIME())
    FROM   dbo.tbl_fuel_details
    WHERE  trip_id2trip_head = @nRowId AND ISNULL(IsExcluded,0) = 0;

    ------------------------------------------------------------- fuel rows
    DECLARE @fuel TABLE (
        fuel_row_id int, amount decimal(19,4), pay_mode_text varchar(100),
        bank_ledger int, pump_id int, pump_ledger int, lhs_no varchar(100));

    INSERT INTO @fuel (fuel_row_id, amount, pay_mode_text, bank_ledger, pump_id, pump_ledger, lhs_no)
    SELECT fd.row_id,
           CONVERT(decimal(19,4), ISNULL(fd.total_amount,0)),
           UPPER(ISNULL(pm.elm_ref, pm.name)),
           ISNULL(fd.ledger,0),
           ISNULL(fd.vendor2bus_cust,0),
           ISNULL(bc.bus_cust_ledger2ledgers,0),
           ISNULL(lhs.lhs_no, @TripNo)
    FROM   dbo.tbl_fuel_details fd
    JOIN   dbo.TBL_APP_LIST_ELM pm  ON pm.row_id  = fd.payment_method2app_elm
    LEFT   JOIN dbo.TBL_LHS_HEAD lhs ON lhs.row_id = fd.lhs_id2lhs_head
    LEFT   JOIN dbo.TBL_BUS_CUST bc  ON bc.row_id  = fd.vendor2bus_cust
    WHERE  fd.trip_id2trip_head = @nRowId
      AND  ISNULL(fd.IsExcluded,0) = 0
      AND  ISNULL(fd.total_amount,0) > 0;

    SELECT @TotalAmount = ISNULL(SUM(amount),0) FROM @fuel;

    IF @TotalAmount = 0
    BEGIN
        SELECT Status = @Status, Message = 'No fuel amount found. Posting skipped.',
               VmasterRowId = 0, TotalAmount = 0;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM @fuel WHERE ISNULL(pay_mode_text,'') = '')
        THROW 50001, 'Payment mode is missing in fuel details', 1;
    IF EXISTS (SELECT 1 FROM @fuel WHERE pay_mode_text = 'CASH' AND @VehicleLedger = 0)
        THROW 50001, 'Vehicle ledger is missing for cash fuel rows', 1;
    IF EXISTS (SELECT 1 FROM @fuel WHERE pay_mode_text NOT IN ('CASH','CREDIT') AND bank_ledger = 0)
        THROW 50001, 'Bank ledger is missing for fuel rows', 1;
    IF EXISTS (SELECT 1 FROM @fuel WHERE pay_mode_text = 'CREDIT' AND pump_ledger = 0)
        THROW 50001, 'Petrol pump ledger is not mapped for credit fuel rows', 1;

    SET @Remarks = 'Fuel Expense Posting Trip No: ' + ISNULL(@TripNo,'')
                 + ' Vehicle No: ' + ISNULL(@VehicleNo,'');

    /*======================================================================
      Build the entry.
    ======================================================================*/
    DECLARE @lines dbo.LGT_VoucherLine;

    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    VALUES (1, @DebitLedger, 'DR', @TotalAmount, 'Fuel Expense Debit - App Variable Ledger');

    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                        reference_id, reference_date, reference_type, party_id, ref_from_doc)
    SELECT 1 + ROW_NUMBER() OVER (ORDER BY g.sort_key, g.ledger_id),
           g.ledger_id, 'CR', g.amt, g.narration,
           g.ref_id, @VchDate, g.ref_type, NULLIF(g.party_id,0), g.from_doc
    FROM (
        -- cash: one grouped line to the vehicle ledger
        SELECT sort_key = 1, ledger_id = @VehicleLedger, amt = SUM(amount), party_id = 0,
               narration = 'Fuel Expense Credit - Vehicle Ledger',
               ref_id = CONVERT(varchar(250),NULL), ref_type = CONVERT(int,NULL),
               from_doc = CONVERT(varchar(200),NULL)
        FROM @fuel WHERE pay_mode_text = 'CASH'
        HAVING SUM(amount) > 0
        UNION ALL
        -- bank: one grouped line per bank ledger
        SELECT 2, bank_ledger, SUM(amount), 0,
               'Fuel Expense Credit - Bank Ledger', NULL, NULL, NULL
        FROM @fuel WHERE pay_mode_text NOT IN ('CASH','CREDIT') GROUP BY bank_ledger
        UNION ALL
        -- credit: one line PER FILL, each with its own LHS reference
        SELECT 3, pump_ledger, amount, pump_id,
               'Fuel Expense Credit - Fuel Vendor',
               ISNULL(lhs_no, @TripNo) + '/' + ISNULL(@VehicleNo,''), @new_ref, 'FUEL'
        FROM @fuel WHERE pay_mode_text = 'CREDIT'
    ) g
    WHERE g.amt > 0;

    IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
        THROW 50001, 'Credit ledger is missing for fuel posting', 1;

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @obj_id,
         @source_row_id    = @nRowId,
         @voucher_type_id  = @vt_journal,
         @doc_num          = @TripNo,        -- unsuffixed, as the original
         @posting_purpose  = 'TRIP_FUEL',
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
         @caller           = 'lgt_sp_posting_fuel_exp_tripclosing',
         @vmaster_row_id   = @VmasterRowId OUTPUT;
    END;

    SELECT Status = @Status, Message = @Message,
           VmasterRowId = @VmasterRowId, TotalAmount = @TotalAmount,
           FuelLedger = @DebitLedger;
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
