IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_posting_exp_trip_closing') AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_posting_exp_trip_closing;
END
GO

CREATE PROCEDURE lgt_sp_posting_exp_trip_closing
(
    @nRowId INT,
    @nLoginBranch INT,
    @nLoginAccount INT,
    @nLoginUser INT,
    @LoginDeptID INT,
    @finYearID INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Status INT = 1;
    DECLARE @Message VARCHAR(500) = 'Trip expense posting completed successfully';

    BEGIN
        DECLARE
            @TripNo VARCHAR(100),
            @ExpenseDocNo VARCHAR(150),
            @VehicleRowId INT,
            @VehicleNo VARCHAR(100),
            @VehicleLedger INT,
            @CashLedger INT,
            @TotalAmount FLOAT,
            @VmasterRowId INT,
            @VdetailRowId INT,
            @JournalVoucherType INT,
            @DebitRowId INT,
            @CreditRowId INT,
            @VchStatus INT,
            @SeriesId VARCHAR(100),
            @VchDocType INT,
            @_f_obj_id INT,
            @VchRemarks VARCHAR(500),
            @VchDate DATETIME,
            @DebitTotal FLOAT,
            @CreditTotal FLOAT,
            @ExpenseRowId INT,
            @ExpenseAmount FLOAT,
            @DebitLedger INT,
            @ChargeName VARCHAR(250),
            @Description VARCHAR(500),
            @CreditLedger INT,
            @CreditAmount FLOAT,
            @CreditNarration VARCHAR(500);

        SELECT @TotalAmount = ISNULL(SUM(ISNULL(amount, 0)), 0)
        FROM TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;

        SELECT TOP 1
            @TripNo = ISNULL(t.trip_id, CAST(t.row_id AS VARCHAR(100))),
            @VehicleRowId = TRY_CAST(t.vehicle_no AS INT)
        FROM tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @nRowId;

        IF ISNULL(@TripNo, '') = ''
        BEGIN
            SET @Message = 'Trip not found for expense posting';
            THROW 50001, @Message, 1;
        END;

        SET @ExpenseDocNo = @TripNo + '-EXP';

        IF ISNULL(@VehicleRowId, 0) = 0
        BEGIN
            SET @Message = 'Vehicle is not mapped in trip';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @VehicleNo = vm.rto_no,
            @VehicleLedger = ISNULL(vm.veh2ledger, 0)
        FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)
        WHERE vm.row_id = @VehicleRowId;

        IF ISNULL(@VehicleLedger, 0) = 0 AND ISNULL(@TotalAmount, 0) <> 0
        BEGIN
            SET @Message = 'Vehicle ledger is not mapped in vehicle master';
            THROW 50001, @Message, 1;
        END;

        IF ISNULL(@VehicleLedger, 0) <> 0
           AND NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @VehicleLedger)
        BEGIN
            SET @Message = 'Vehicle linking ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1 @CashLedger = ISNULL(branches2ledgers, 0)
        FROM tbl_branch WITH (NOLOCK)
        WHERE row_id = @nLoginBranch;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND ISNULL(ted.charge2charge_head, 0) = 0
        )
        BEGIN
            SET @Message = 'Charge head is missing in trip expense details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            LEFT JOIN TBL_CHRG_HEAD ch WITH (NOLOCK) ON ch.row_id = ted.charge2charge_head
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND ISNULL(ch.chrg_expenses2ledger, 0) = 0
        )
        BEGIN
            SET @Message = 'Expense ledger is not mapped in charge head';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_CHRG_HEAD ch WITH (NOLOCK) ON ch.row_id = ted.charge2charge_head
            LEFT JOIN TBL_LEDGERS l WITH (NOLOCK) ON l.row_id = ch.chrg_expenses2ledger
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND ISNULL(ch.chrg_expenses2ledger, 0) <> 0
              AND l.row_id IS NULL
        )
        BEGIN
            SET @Message = 'Charge head expense ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND ISNULL(ted.payment_mode2app_elm, 0) = 0
        )
        BEGIN
            SET @Message = 'Payment mode is missing in trip expense details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK) ON pm.row_id = ted.payment_mode2app_elm
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1')
              AND ISNULL(@CashLedger, 0) = 0
        )
        BEGIN
            SET @Message = 'Login branch cash ledger is not mapped';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK) ON pm.row_id = ted.payment_mode2app_elm
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT'
              AND ISNULL(@VehicleLedger, 0) = 0
        )
        BEGIN
            SET @Message = 'Vehicle ledger is missing for credit trip expense';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK) ON pm.row_id = ted.payment_mode2app_elm
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) NOT IN ('CASH', 'CASH1', 'CREDIT')
              AND ISNULL(ted.bankledger2ledger, 0) = 0
        )
        BEGIN
            SET @Message = 'Selected bank ledger is missing in trip expense details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK) ON pm.row_id = ted.payment_mode2app_elm
            LEFT JOIN TBL_LEDGERS l WITH (NOLOCK) ON l.row_id = ted.bankledger2ledger
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) NOT IN ('CASH', 'CASH1', 'CREDIT')
              AND ISNULL(ted.bankledger2ledger, 0) <> 0
              AND l.row_id IS NULL
        )
        BEGIN
            SET @Message = 'Selected bank ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        SELECT @JournalVoucherType = row_id
        FROM TBL_VOUCHERTYPE WITH (NOLOCK)
        WHERE UPPER(vt_name) = 'JOURNAL';

        IF ISNULL(@JournalVoucherType, 0) = 0
        BEGIN
            SET @Message = 'Journal voucher type not found';
            THROW 50001, @Message, 1;
        END;

        SET @DebitRowId = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE', 'DEBIT');
        SET @CreditRowId = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CREDIT');
        SET @VchStatus = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS', 'ACTIVE');

        IF ISNULL(@DebitRowId, 0) = 0 OR ISNULL(@CreditRowId, 0) = 0
        BEGIN
            SET @Message = 'Debit/Credit app list row id not found';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1 @_f_obj_id = tbl_id
        FROM tbl_nms WITH (NOLOCK)
        WHERE LOWER(name) IN ('tbl_trip', 'trip');

        IF ISNULL(@_f_obj_id, 0) = 0
        BEGIN
            SET @Message = 'Trip object id not found in tbl_nms';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1 @VchDocType = row_id
        FROM TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE UPPER(elm_ref) IN ('EXPENSE', 'TRIP_EXPENSE', 'TRIP');

        SELECT @VchDate = ISNULL(MAX(transaction_date), GETDATE())
        FROM TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;

        SET @VchRemarks = 'Trip Expense Posting Trip No: ' + ISNULL(@TripNo, '')
                        + ' Vehicle No: ' + ISNULL(@VehicleNo, '');

        DELETE vd
        FROM TBL_VOUCHER_DETAIL vd
        INNER JOIN TBL_VMASTER vm ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm._f_row_id = @nRowId
          AND vm._f_obj_id = @_f_obj_id
          AND vm.vmaster2vouchertype = @JournalVoucherType
          AND vm.doc_num = @ExpenseDocNo;

        DELETE FROM TBL_VMASTER
        WHERE _f_row_id = @nRowId
          AND _f_obj_id = @_f_obj_id
          AND vmaster2vouchertype = @JournalVoucherType
          AND doc_num = @ExpenseDocNo;

        IF ISNULL(@TotalAmount, 0) = 0
        BEGIN
            SELECT @Status AS Status, 'No trip expense amount found. Posting skipped.' AS Message,
                   0 AS VmasterRowId, ISNULL(@TotalAmount, 0) AS TotalAmount;
            RETURN;
        END;

        EXEC lgt_sp_CreateRowID 1, 133, @VmasterRowId OUTPUT;
        EXEC lgt_sp_GetSeriesNumber @nLoginBranch, @SeriesId OUTPUT;

        INSERT INTO TBL_VMASTER
        (
            row_id, vch_date, vch_remarks, create_date, doc_num,
            vmaster2vouchertype, vmaster2branch, vmaster2busdept,
            vch_createdfor2bus_acc, vch_createdby2user, vch_belongs2fin_year,
            vch_status2app_elm, series_id, vch_doc_type2app_elm,
            is_edit, _f_row_id, _f_obj_id, APIEntry
        )
        VALUES
        (
            @VmasterRowId, @VchDate, @VchRemarks, GETDATE(), @ExpenseDocNo,
            @JournalVoucherType, @nLoginBranch, @LoginDeptID,
            @nLoginAccount, @nLoginUser, @finYearID,
            @VchStatus, @SeriesId, @VchDocType,
            0, @nRowId, @_f_obj_id, 0
        );

        DECLARE expense_debit_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT ted.row_id, ISNULL(ted.amount, 0), ISNULL(ch.chrg_expenses2ledger, 0),
                   ISNULL(ch.title, ISNULL(ch.chrg_code, 'Expense')), ISNULL(ted.description, '')
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_CHRG_HEAD ch WITH (NOLOCK) ON ch.row_id = ted.charge2charge_head
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
            ORDER BY ted.row_id;

        OPEN expense_debit_cursor;
        FETCH NEXT FROM expense_debit_cursor INTO @ExpenseRowId, @ExpenseAmount, @DebitLedger, @ChargeName, @Description;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC lgt_sp_CreateRowID 1, 134, @VdetailRowId OUTPUT;

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @VdetailRowId, @ExpenseAmount, @VmasterRowId,
                @DebitLedger, @DebitRowId,
                'Trip Expense Debit - ' + ISNULL(@ChargeName, '') + ' ' + ISNULL(@Description, '')
            );

            FETCH NEXT FROM expense_debit_cursor INTO @ExpenseRowId, @ExpenseAmount, @DebitLedger, @ChargeName, @Description;
        END;

        CLOSE expense_debit_cursor;
        DEALLOCATE expense_debit_cursor;

        DECLARE expense_credit_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT
                CASE
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN @CashLedger
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN @VehicleLedger
                    ELSE ISNULL(ted.bankledger2ledger, 0)
                END AS CreditLedger,
                SUM(ISNULL(ted.amount, 0)) AS CreditAmount,
                CASE
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN 'Trip Expense Credit - Branch Cash Ledger'
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN 'Trip Expense Credit - Vehicle Ledger'
                    ELSE 'Trip Expense Credit - Bank Ledger'
                END AS CreditNarration
            FROM TBL_TRIP_EXPENSE_DETAILS ted WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK) ON pm.row_id = ted.payment_mode2app_elm
            WHERE ted.trip_id2trip_head = @nRowId
              AND ISNULL(ted.IsExcluded, 0) = 0
              AND ISNULL(ted.amount, 0) > 0
            GROUP BY
                CASE
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN @CashLedger
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN @VehicleLedger
                    ELSE ISNULL(ted.bankledger2ledger, 0)
                END,
                CASE
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) IN ('CASH', 'CASH1') THEN 'Trip Expense Credit - Branch Cash Ledger'
                    WHEN UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT' THEN 'Trip Expense Credit - Vehicle Ledger'
                    ELSE 'Trip Expense Credit - Bank Ledger'
                END;

        OPEN expense_credit_cursor;
        FETCH NEXT FROM expense_credit_cursor INTO @CreditLedger, @CreditAmount, @CreditNarration;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF ISNULL(@CreditLedger, 0) = 0
            BEGIN
                CLOSE expense_credit_cursor;
                DEALLOCATE expense_credit_cursor;
                SET @Message = 'Credit ledger is missing for trip expense posting';
                THROW 50001, @Message, 1;
            END;

            IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @CreditLedger)
            BEGIN
                CLOSE expense_credit_cursor;
                DEALLOCATE expense_credit_cursor;
                SET @Message = 'Credit ledger does not exist in ledger master for trip expense posting';
                THROW 50001, @Message, 1;
            END;

            EXEC lgt_sp_CreateRowID 1, 134, @VdetailRowId OUTPUT;

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @VdetailRowId, @CreditAmount, @VmasterRowId,
                @CreditLedger, @CreditRowId, @CreditNarration
            );

            FETCH NEXT FROM expense_credit_cursor INTO @CreditLedger, @CreditAmount, @CreditNarration;
        END;

        CLOSE expense_credit_cursor;
        DEALLOCATE expense_credit_cursor;

        SELECT
            @DebitTotal = SUM(CASE WHEN vch_amt_type2app_elm = @DebitRowId THEN ISNULL(amount, 0) ELSE 0 END),
            @CreditTotal = SUM(CASE WHEN vch_amt_type2app_elm = @CreditRowId THEN ISNULL(amount, 0) ELSE 0 END)
        FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster = @VmasterRowId;

        IF ROUND(ISNULL(@DebitTotal, 0), 2) <> ROUND(ISNULL(@CreditTotal, 0), 2)
        BEGIN
            SET @Message = 'Trip expense posting debit amount and credit amount mismatch';
            THROW 50001, @Message, 1;
        END;

        SELECT @Status AS Status, @Message AS Message,
               @VmasterRowId AS VmasterRowId, @TotalAmount AS TotalAmount;
    END;
END;
GO
