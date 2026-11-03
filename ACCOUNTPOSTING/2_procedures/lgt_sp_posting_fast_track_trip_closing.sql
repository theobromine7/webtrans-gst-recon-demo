/*==============================================================================
  MIGRATED: lgt_sp_posting_fast_track_trip_closing        (FASTag / toll)

  Part of the trip-closing suite created 2026-08-27.  NOTHING CALLS IT YET -
  no caller exists in the database, so this is being migrated before it goes
  live rather than after.

  These four procedures are noticeably better written than the original 13:
  they validate ledgers, name their errors, and check the balance.  The one
  thing they are all missing is the transaction, which unfortunately defeats
  the balance check they do perform.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** THE BALANCE CHECK CANNOT DO ITS JOB ***
     It ends with

         IF ROUND(@DebitTotal,2) <> ROUND(@CreditTotal,2)
             THROW 50001, 'Fast track posting debit amount and credit amount mismatch', 1;

     but there is NO TRANSACTION.  By the time it throws, the master, the
     debit line and every credit line are already committed.  The caller sees
     an error AND the ledger keeps the unbalanced voucher.  That is precisely
     how the 95 unbalanced vouchers in production came to exist.

  2. Money is FLOAT throughout (@TotalAmount, @CreditAmount).

  3. 13 uses of NOLOCK, including on tbl_toll_tax_detail - the amounts being
     posted.  A dirty read here posts a number that was never committed.

  4. A cursor over three UNIONed groups that is a plain set operation.

  5. #FastagRows is created but never dropped.

  6. @VchDocType comes from
         WHERE UPPER(elm_ref) IN ('FASTTRACK','FASTAG','TOLL','TRIP')
     with TOP 1 and no ORDER BY, so which element wins is arbitrary and can
     change between runs.  Made deterministic with an explicit preference.

  7. @_f_obj_id is read from tbl_nms but never validated (the sibling
     procedure lgt_sp_posting_trip_closing_final_setllement does validate it).

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      DEBIT   ledger from app var LGT_DEBIT_VEH_FASTTRACK   total
      CREDIT  grouped by payment mode:
                CASH    -> vehicle ledger
                CREDIT  -> fuel vendor ledger  + NEW reference, party = vendor
                other   -> the row's bank ledger

  Balances by construction: both sides derive from the same #FastagRows total.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_fast_track_trip_closing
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

    DECLARE @Status int = 1, @Message varchar(500) = 'Fast track posting completed successfully';

    DECLARE @TripNo varchar(100), @VehicleRowId int, @VehicleNo varchar(100),
            @DocNo varchar(150), @DebitLedger int, @TotalAmount decimal(19,4),
            @obj_id int, @vt_journal int, @new_ref int, @VchDocType int,
            @VchDate datetime2, @Remarks varchar(500), @VmasterRowId int;

    ------------------------------------------------------------------ source
    SELECT TOP 1 @TripNo = ISNULL(t.trip_id, CONVERT(varchar(100), t.row_id)),
                 @VehicleRowId = TRY_CONVERT(int, t.vehicle_no)
    FROM   dbo.tbl_trip t WHERE t.row_id = @nRowId;      -- no NOLOCK

    IF ISNULL(@TripNo,'') = ''
        THROW 50001, 'Trip not found for fast track posting', 1;

    SELECT TOP 1 @VehicleNo = vm.rto_no
    FROM   dbo.TBL_VEHICLE_MASTER vm WHERE vm.row_id = @VehicleRowId;

    SET @DocNo = @TripNo + '-FASTTRACK';

    SET @DebitLedger = dbo.lgt_fn_app_var_int('LGT_DEBIT_VEH_FASTTRACK');
    IF @DebitLedger = 0
        THROW 50001, 'Fastag debit ledger app variable LGT_DEBIT_VEH_FASTTRACK is not configured', 1;
    IF dbo.lgt_fn_ledger_exists(@DebitLedger) = 0
        THROW 50001, 'Fastag debit ledger does not exist in ledger master', 1;

    SELECT TOP 1 @obj_id = tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
    IF ISNULL(@obj_id,0) = 0
        THROW 50001, 'Trip object id not found in tbl_nms', 1;     -- the original never checked

    SET @vt_journal = dbo.lgt_fn_voucher_type('Journal');
    IF @vt_journal = 0 THROW 50001, 'Journal voucher type not found', 1;

    SELECT @new_ref = ref_new FROM dbo.vw_lgt_constants;

    /*  Deterministic document type.  The original took TOP 1 of four possible
        elm_refs with no ordering, so the answer could differ run to run.     */
    SELECT TOP 1 @VchDocType = row_id
    FROM   dbo.TBL_APP_LIST_ELM
    WHERE  UPPER(elm_ref) IN ('FASTTRACK','FASTAG','TOLL','TRIP')
    ORDER BY CASE UPPER(elm_ref) WHEN 'FASTTRACK' THEN 1 WHEN 'FASTAG' THEN 2
                                 WHEN 'TOLL' THEN 3 ELSE 4 END, row_id;

    ---------------------------------------------------------- the fastag rows
    DECLARE @rows TABLE (
        amount decimal(19,4), pay_mode_text varchar(100),
        bank_ledger int, vehicle_ledger int, vendor_party int, vendor_ledger int);

    INSERT INTO @rows (amount, pay_mode_text, bank_ledger, vehicle_ledger, vendor_party, vendor_ledger)
    SELECT CONVERT(decimal(19,4), ISNULL(tt.amount,0)),
           UPPER(ISNULL(pm.elm_ref, pm.name)),
           ISNULL(tt.bankledger2ledger,0), ISNULL(vm.veh2ledger,0),
           ISNULL(vm.veh_vendor2account,0), ISNULL(bc.bus_cust_ledger2ledgers,0)
    FROM   dbo.tbl_toll_tax_detail tt
    LEFT   JOIN dbo.TBL_APP_LIST_ELM   pm ON pm.row_id = tt.payment_mode2app_elm
    LEFT   JOIN dbo.TBL_VEHICLE_MASTER vm ON vm.row_id = ISNULL(NULLIF(tt.vehicle2vehicle_master,0), @VehicleRowId)
    LEFT   JOIN dbo.TBL_BUS_CUST       bc ON bc.row_id = vm.veh_vendor2account
    WHERE (tt.trip_id2trip_head = @nRowId OR tt.trip2trip = @nRowId)
      AND  ISNULL(tt.IsExcluded,0) = 0
      AND  ISNULL(tt.amount,0) > 0;

    SELECT @TotalAmount = ISNULL(SUM(amount),0) FROM @rows;

    IF @TotalAmount = 0
    BEGIN
        SELECT Status = @Status, Message = 'No fast track amount found. Posting skipped.',
               VmasterRowId = 0, TotalAmount = 0;
        RETURN;
    END

    -------------------------------------------------------------- validations
    IF EXISTS (SELECT 1 FROM @rows WHERE ISNULL(pay_mode_text,'') = '')
        THROW 50001, 'Payment mode is missing in fast track details', 1;
    IF EXISTS (SELECT 1 FROM @rows WHERE pay_mode_text = 'CASH' AND vehicle_ledger = 0)
        THROW 50001, 'Vehicle ledger is missing for cash fast track details', 1;
    IF EXISTS (SELECT 1 FROM @rows WHERE pay_mode_text NOT IN ('CASH','CREDIT') AND bank_ledger = 0)
        THROW 50001, 'Selected bank ledger is missing in fast track details', 1;
    IF EXISTS (SELECT 1 FROM @rows WHERE pay_mode_text = 'CREDIT' AND vendor_party = 0)
        THROW 50001, 'Fuel vendor is missing for credit fast track details', 1;
    IF EXISTS (SELECT 1 FROM @rows WHERE pay_mode_text = 'CREDIT' AND vendor_ledger = 0)
        THROW 50001, 'Fuel vendor ledger is not mapped for credit fast track details', 1;

    SELECT @VchDate = ISNULL(MAX(fastag_date), SYSDATETIME())
    FROM   dbo.tbl_toll_tax_detail
    WHERE (trip_id2trip_head = @nRowId OR trip2trip = @nRowId) AND ISNULL(IsExcluded,0) = 0;

    SET @Remarks = 'Fast Track Posting Trip No: ' + ISNULL(@TripNo,'')
                 + ' Vehicle No: ' + ISNULL(@VehicleNo,'');

    /*======================================================================
      Build the entry.  Set-based - the original used a cursor over three
      UNIONed groups.
    ======================================================================*/
    DECLARE @lines dbo.LGT_VoucherLine;

    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    VALUES (1, @DebitLedger, 'DR', @TotalAmount, 'Fast Track Debit - App Variable Ledger');

    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                        reference_id, reference_date, reference_type, party_id, ref_from_doc)
    SELECT 1 + ROW_NUMBER() OVER (ORDER BY g.ledger_id, g.party_id),
           g.ledger_id, 'CR', g.amt, g.narration,
           g.ref_id, @VchDate, g.ref_type, NULLIF(g.party_id,0), g.from_doc
    FROM (
        SELECT ledger_id = vehicle_ledger, amt = SUM(amount), party_id = 0,
               narration = 'Fast Track Credit - Vehicle Ledger',
               ref_id = CONVERT(varchar(250),NULL), ref_type = CONVERT(int,NULL),
               from_doc = CONVERT(varchar(200),NULL)
        FROM @rows WHERE pay_mode_text = 'CASH' GROUP BY vehicle_ledger
        UNION ALL
        SELECT bank_ledger, SUM(amount), 0,
               'Fast Track Credit - Bank Ledger', NULL, NULL, NULL
        FROM @rows WHERE pay_mode_text NOT IN ('CASH','CREDIT') GROUP BY bank_ledger
        UNION ALL
        SELECT vendor_ledger, SUM(amount), vendor_party,
               'Fast Track Credit - Fuel Vendor',
               ISNULL(@TripNo,'') + '/' + ISNULL(@VehicleNo,'') + '/FASTAG', @new_ref, 'FASTAG'
        FROM @rows WHERE pay_mode_text = 'CREDIT' GROUP BY vendor_ledger, vendor_party
    ) g
    WHERE g.amt > 0;

    IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
        THROW 50001, 'Credit ledger is missing for fast track posting', 1;

    /*  The framework validates the balance BEFORE committing, so a mismatch
        now leaves nothing behind instead of an error plus a broken voucher. */
    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @obj_id,
         @source_row_id    = @nRowId,
         @voucher_type_id  = @vt_journal,
         @doc_num          = @DocNo,
         @posting_purpose  = 'TRIP_FASTTRACK',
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
         @caller           = 'lgt_sp_posting_fast_track_trip_closing',
         @vmaster_row_id   = @VmasterRowId OUTPUT;
    END;

    -- result set preserved: this is the procedure's API contract
    SELECT Status       = @Status,
           Message      = @Message,
           VmasterRowId = @VmasterRowId,
           TotalAmount  = @TotalAmount,
           FastagLedger = @DebitLedger;
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
