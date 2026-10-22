IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_posting_fuel_exp_tripclosing') AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_posting_fuel_exp_tripclosing;
END
GO

CREATE PROCEDURE lgt_sp_posting_fuel_exp_tripclosing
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
    DECLARE @Message VARCHAR(500) = 'Fuel posting completed successfully';

    BEGIN
        DECLARE
            @TripNo VARCHAR(100),
            @VehicleRowId INT,
            @VehicleNo VARCHAR(100),
            @VehicleLedger INT,
            @DebitLedger INT,
            @CreditLedger INT,
            @TotalAmount FLOAT,
            @VmasterRowId INT,
            @DebitDetailRowId INT,
            @CreditDetailRowId INT,
            @ReferenceRowId INT,
            @JournalVoucherType INT,
            @DebitRowId INT,
            @CreditRowId INT,
            @NewReference INT,
            @VchStatus INT,
            @SeriesId VARCHAR(100),
            @VchDocType INT,
            @_f_obj_id INT,
            @VchRemarks VARCHAR(500),
            @VchDate DATETIME,
            @DebitTotal FLOAT,
            @CreditTotal FLOAT,
            @FuelRowId INT,
            @FuelAmount FLOAT,
            @FuelPayMode INT,
            @FuelPayModeText VARCHAR(100),
            @FuelBankLedger INT,
            @PetrolPumpId INT,
            @CreditParty INT,
            @CreditNarration VARCHAR(500),
            @LhsNo VARCHAR(100),
            @CreditRefId VARCHAR(250);

        SELECT TOP 1
            @TripNo = ISNULL(t.trip_id, CAST(t.row_id AS VARCHAR(100))),
            @VehicleRowId = TRY_CAST(t.vehicle_no AS INT)
        FROM tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @nRowId;

        IF ISNULL(@TripNo, '') = ''
        BEGIN
            SET @Message = 'Trip not found for fuel posting';
            THROW 50001, @Message, 1;
        END;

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

        IF ISNULL(@VehicleLedger, 0) = 0
        BEGIN
            SET @Message = 'Vehicle ledger is not mapped in vehicle master';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @VehicleLedger)
        BEGIN
            SET @Message = 'Vehicle ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @DebitLedger = TRY_CAST(ISNULL(def_value, '0') AS INT)
        FROM TBL_APP_CONFIG_VAR WITH (NOLOCK)
        WHERE UPPER(var_name) = 'LGT_FUEL_DEBIT_LEDGER';

        IF ISNULL(@DebitLedger, 0) = 0
        BEGIN
            SET @Message = 'Fuel expense debit ledger app variable LGT_FUEL_DEBIT_LEDGER is not configured';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @DebitLedger)
        BEGIN
            SET @Message = 'Fuel expense debit ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        SELECT @TotalAmount = ISNULL(SUM(ISNULL(total_amount, 0)), 0)
        FROM tbl_fuel_details WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;

        IF ISNULL(@TotalAmount, 0) = 0
        BEGIN
            SELECT
                @Status AS Status,
                'No fuel amount found. Posting skipped.' AS Message,
                0 AS VmasterRowId,
                ISNULL(@TotalAmount, 0) AS TotalAmount;
            RETURN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM tbl_fuel_details fd WITH (NOLOCK)
            WHERE fd.trip_id2trip_head = @nRowId
              AND ISNULL(fd.IsExcluded, 0) = 0
              AND ISNULL(fd.total_amount, 0) > 0
              AND ISNULL(fd.payment_method2app_elm, 0) = 0
        )
        BEGIN
            SET @Message = 'Payment mode is missing in fuel details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM tbl_fuel_details fd WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
                ON pm.row_id = fd.payment_method2app_elm
            WHERE fd.trip_id2trip_head = @nRowId
              AND ISNULL(fd.IsExcluded, 0) = 0
              AND ISNULL(fd.total_amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) NOT IN ('CASH', 'CREDIT')
              AND ISNULL(fd.ledger, 0) = 0
        )
        BEGIN
            SET @Message = 'Selected bank ledger is missing in fuel details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM tbl_fuel_details fd WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
                ON pm.row_id = fd.payment_method2app_elm
            LEFT JOIN TBL_LEDGERS l WITH (NOLOCK)
                ON l.row_id = fd.ledger
            WHERE fd.trip_id2trip_head = @nRowId
              AND ISNULL(fd.IsExcluded, 0) = 0
              AND ISNULL(fd.total_amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) NOT IN ('CASH', 'CREDIT')
              AND ISNULL(fd.ledger, 0) <> 0
              AND l.row_id IS NULL
        )
        BEGIN
            SET @Message = 'Selected bank ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM tbl_fuel_details fd WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
                ON pm.row_id = fd.payment_method2app_elm
            WHERE fd.trip_id2trip_head = @nRowId
              AND ISNULL(fd.IsExcluded, 0) = 0
              AND ISNULL(fd.total_amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT'
              AND ISNULL(fd.vendor2bus_cust, 0) = 0
        )
        BEGIN
            SET @Message = 'Fuel vendor is missing for credit fuel details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM tbl_fuel_details fd WITH (NOLOCK)
            INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
                ON pm.row_id = fd.payment_method2app_elm
            LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK)
                ON bc.row_id = fd.vendor2bus_cust
            LEFT JOIN TBL_LEDGERS l WITH (NOLOCK)
                ON l.row_id = bc.bus_cust_ledger2ledgers
            WHERE fd.trip_id2trip_head = @nRowId
              AND ISNULL(fd.IsExcluded, 0) = 0
              AND ISNULL(fd.total_amount, 0) > 0
              AND UPPER(ISNULL(pm.elm_ref, pm.name)) = 'CREDIT'
              AND l.row_id IS NULL
        )
        BEGIN
            SET @Message = 'Fuel vendor ledger is not mapped or does not exist in ledger master';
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
        SET @NewReference = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE', 'NEWREFERENCE');
        SET @VchStatus = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS', 'ACTIVE');

        IF ISNULL(@DebitRowId, 0) = 0 OR ISNULL(@CreditRowId, 0) = 0
        BEGIN
            SET @Message = 'Debit/Credit app list row id not found';
            THROW 50001, @Message, 1;
        END;

        IF ISNULL(@NewReference, 0) = 0
        BEGIN
            SET @Message = 'New reference app list row id not found';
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
        WHERE UPPER(elm_ref) IN ('FUEL', 'TRIP');

        SELECT @VchDate = ISNULL(MAX(fuel_date), GETDATE())
        FROM tbl_fuel_details WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;

        SET @VchRemarks = 'Fuel Expense Posting Trip No: ' + ISNULL(@TripNo, '')
                        + ' Vehicle No: ' + ISNULL(@VehicleNo, '');

        DELETE FROM [TBL_REFERENCE ]
        WHERE ref_vch_no2voucherdetail IN
        (
            SELECT vd.row_id
            FROM TBL_VOUCHER_DETAIL vd
            INNER JOIN TBL_VMASTER vm ON vm.row_id = vd.voucherdetail2vmaster
            WHERE vm._f_row_id = @nRowId
              AND vm._f_obj_id = @_f_obj_id
              AND vm.vmaster2vouchertype = @JournalVoucherType
              AND vm.doc_num = @TripNo
        );

        DELETE vd
        FROM TBL_VOUCHER_DETAIL vd
        INNER JOIN TBL_VMASTER vm ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm._f_row_id = @nRowId
          AND vm._f_obj_id = @_f_obj_id
          AND vm.vmaster2vouchertype = @JournalVoucherType
          AND vm.doc_num = @TripNo;

        DELETE FROM TBL_VMASTER
        WHERE _f_row_id = @nRowId
          AND _f_obj_id = @_f_obj_id
          AND vmaster2vouchertype = @JournalVoucherType
          AND doc_num = @TripNo;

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
            @VmasterRowId, @VchDate, @VchRemarks, GETDATE(), @TripNo,
            @JournalVoucherType, @nLoginBranch, @LoginDeptID,
            @nLoginAccount, @nLoginUser, @finYearID,
            @VchStatus, @SeriesId, @VchDocType,
            0, @nRowId, @_f_obj_id, 0
        );

        EXEC lgt_sp_CreateRowID 1, 134, @DebitDetailRowId OUTPUT;

        INSERT INTO TBL_VOUCHER_DETAIL
        (
            row_id, amount, voucherdetail2vmaster,
            voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
        VALUES
        (
            @DebitDetailRowId, @TotalAmount, @VmasterRowId,
            @DebitLedger, @DebitRowId, 'Fuel Expense Debit - App Variable Ledger'
        );

        DECLARE fuel_credit_cursor CURSOR LOCAL FAST_FORWARD FOR
            WITH FuelRows AS
            (
                SELECT
                    fd.row_id,
                    ISNULL(fd.total_amount, 0) AS FuelAmount,
                    ISNULL(fd.payment_method2app_elm, 0) AS PayMode,
                    UPPER(ISNULL(pm.elm_ref, pm.name)) AS PayModeText,
                    ISNULL(fd.ledger, 0) AS BankLedger,
                    ISNULL(fd.vendor2bus_cust, 0) AS PetrolPumpId,
                    ISNULL(lhs.lhs_no, @TripNo) AS LhsNo
                FROM tbl_fuel_details fd WITH (NOLOCK)
                INNER JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
                    ON pm.row_id = fd.payment_method2app_elm
                LEFT JOIN TBL_LHS_HEAD lhs WITH (NOLOCK)
                    ON lhs.row_id = fd.lhs_id2lhs_head
                WHERE fd.trip_id2trip_head = @nRowId
                  AND ISNULL(fd.IsExcluded, 0) = 0
                  AND ISNULL(fd.total_amount, 0) > 0
            )
            SELECT
                MIN(row_id) AS FuelRowId,
                SUM(FuelAmount) AS FuelAmount,
                MIN(PayMode) AS PayMode,
                0 AS BankLedger,
                0 AS PetrolPumpId,
                @TripNo AS LhsNo
            FROM FuelRows
            WHERE PayModeText = 'CASH'
            GROUP BY PayModeText

            UNION ALL

            SELECT
                MIN(row_id) AS FuelRowId,
                SUM(FuelAmount) AS FuelAmount,
                MIN(PayMode) AS PayMode,
                BankLedger,
                0 AS PetrolPumpId,
                @TripNo AS LhsNo
            FROM FuelRows
            WHERE PayModeText NOT IN ('CASH', 'CREDIT')
            GROUP BY BankLedger

            UNION ALL

            SELECT
                row_id AS FuelRowId,
                FuelAmount,
                PayMode,
                0 AS BankLedger,
                PetrolPumpId,
                LhsNo
            FROM FuelRows
            WHERE PayModeText = 'CREDIT';

        OPEN fuel_credit_cursor;
        FETCH NEXT FROM fuel_credit_cursor INTO @FuelRowId, @FuelAmount, @FuelPayMode, @FuelBankLedger, @PetrolPumpId, @LhsNo;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT TOP 1
                @FuelPayModeText = UPPER(ISNULL(elm_ref, name))
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE row_id = @FuelPayMode;

            IF ISNULL(@FuelPayModeText, '') = ''
            BEGIN
                CLOSE fuel_credit_cursor;
                DEALLOCATE fuel_credit_cursor;
                SET @Message = 'Payment mode is missing in fuel row id ' + CAST(@FuelRowId AS VARCHAR(20));
                THROW 50001, @Message, 1;
            END;

            SET @CreditParty = NULL;

            IF @FuelPayModeText = 'CASH'
            BEGIN
                SET @CreditLedger = ISNULL(@VehicleLedger, 0);
                SET @CreditNarration = 'Fuel Expense Credit - Vehicle Ledger';
            END
            ELSE IF @FuelPayModeText = 'CREDIT'
            BEGIN
                SELECT TOP 1
                    @CreditLedger = ISNULL(bus_cust_ledger2ledgers, 0)
                FROM TBL_BUS_CUST WITH (NOLOCK)
                WHERE row_id = @PetrolPumpId;

                SET @CreditParty = @PetrolPumpId;
                SET @CreditNarration = 'Fuel Expense Credit - Fuel Vendor';
            END
            ELSE
            BEGIN
                SET @CreditLedger = ISNULL(@FuelBankLedger, 0);
                SET @CreditNarration = 'Fuel Expense Credit - Bank Ledger';
            END;

            IF ISNULL(@CreditLedger, 0) = 0
            BEGIN
                CLOSE fuel_credit_cursor;
                DEALLOCATE fuel_credit_cursor;
                SET @Message = 'Credit ledger is missing for fuel row id ' + CAST(@FuelRowId AS VARCHAR(20));
                THROW 50001, @Message, 1;
            END;

            IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @CreditLedger)
            BEGIN
                CLOSE fuel_credit_cursor;
                DEALLOCATE fuel_credit_cursor;
                SET @Message = 'Credit ledger does not exist in ledger master for fuel row id ' + CAST(@FuelRowId AS VARCHAR(20));
                THROW 50001, @Message, 1;
            END;

            EXEC lgt_sp_CreateRowID 1, 134, @CreditDetailRowId OUTPUT;

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @CreditDetailRowId, @FuelAmount, @VmasterRowId,
                @CreditLedger, @CreditRowId, @CreditNarration
            );

            IF @FuelPayModeText = 'CREDIT'
            BEGIN
                SET @CreditRefId = ISNULL(@LhsNo, @TripNo) + '/' + ISNULL(@VehicleNo, '');

                EXEC lgt_sp_CreateRowID 1, 136, @ReferenceRowId OUTPUT;

                INSERT INTO [TBL_REFERENCE ]
                (
                    row_id, referenceid, amount, ref_vch_no2voucherdetail,
                    ref_branch2branch, ref_type2app_elm, amt_type2app_elm,
                    referencedate, party2Buscust, parent_ref2Reference,
                    Total_Received_Amount, Ref_FromDocument
                )
                VALUES
                (
                    @ReferenceRowId, @CreditRefId, @FuelAmount, @CreditDetailRowId,
                    @nLoginBranch, @NewReference, @CreditRowId,
                    @VchDate, @CreditParty, NULL,
                    0, 'FUEL'
                );
            END;

            FETCH NEXT FROM fuel_credit_cursor INTO @FuelRowId, @FuelAmount, @FuelPayMode, @FuelBankLedger, @PetrolPumpId, @LhsNo;
        END;

        CLOSE fuel_credit_cursor;
        DEALLOCATE fuel_credit_cursor;

        SELECT
            @DebitTotal = SUM(CASE WHEN vch_amt_type2app_elm = @DebitRowId THEN ISNULL(amount, 0) ELSE 0 END),
            @CreditTotal = SUM(CASE WHEN vch_amt_type2app_elm = @CreditRowId THEN ISNULL(amount, 0) ELSE 0 END)
        FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster = @VmasterRowId;

        IF ROUND(ISNULL(@DebitTotal, 0), 2) <> ROUND(ISNULL(@CreditTotal, 0), 2)
        BEGIN
            SET @Message = 'Fuel posting debit amount and credit amount mismatch';
            THROW 50001, @Message, 1;
        END;

        SELECT
            @Status AS Status,
            @Message AS Message,
            @VmasterRowId AS VmasterRowId,
            @TotalAmount AS TotalAmount,
            @DebitLedger AS FuelExpenseLedger;
    END;
END;
GO
