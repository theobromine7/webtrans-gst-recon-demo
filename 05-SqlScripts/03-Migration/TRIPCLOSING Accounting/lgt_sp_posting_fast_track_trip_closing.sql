IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_posting_fast_track_trip_closing')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_posting_fast_track_trip_closing;
END
GO

CREATE PROCEDURE lgt_sp_posting_fast_track_trip_closing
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
    DECLARE @Message VARCHAR(500) = 'Fast track posting completed successfully';

    BEGIN
        DECLARE
            @TripNo VARCHAR(100),
            @FastTrackDocNo VARCHAR(150),
            @VehicleRowId INT,
            @VehicleNo VARCHAR(100),
            @DebitLedger INT,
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
            @CreditLedger INT,
            @CreditAmount FLOAT,
            @CreditPayModeText VARCHAR(100),
            @CreditParty INT,
            @CreditNarration VARCHAR(500),
            @CreditRefId VARCHAR(250);

        SELECT TOP 1
            @TripNo = ISNULL(t.trip_id, CAST(t.row_id AS VARCHAR(100))),
            @VehicleRowId = TRY_CAST(t.vehicle_no AS INT)
        FROM tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @nRowId;

        IF ISNULL(@TripNo, '') = ''
        BEGIN
            SET @Message = 'Trip not found for fast track posting';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @VehicleNo = vm.rto_no
        FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)
        WHERE vm.row_id = @VehicleRowId;

        SET @FastTrackDocNo = @TripNo + '-FASTTRACK';

        SELECT TOP 1
            @DebitLedger = TRY_CAST(ISNULL(def_value, '0') AS INT)
        FROM TBL_APP_CONFIG_VAR WITH (NOLOCK)
        WHERE UPPER(var_name) = 'LGT_DEBIT_VEH_FASTTRACK';

        IF ISNULL(@DebitLedger, 0) = 0
        BEGIN
            SET @Message = 'Fastag debit ledger app variable LGT_DEBIT_VEH_FASTTRACK is not configured';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @DebitLedger)
        BEGIN
            SET @Message = 'Fastag debit ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        IF OBJECT_ID('tempdb..#FastagRows') IS NOT NULL
            DROP TABLE #FastagRows;

        SELECT
            tt.row_id AS FastagRowId,
            ISNULL(tt.amount, 0) AS Amount,
            ISNULL(tt.payment_mode2app_elm, 0) AS PayMode,
            UPPER(ISNULL(pm.elm_ref, pm.name)) AS PayModeText,
            ISNULL(tt.bankledger2ledger, 0) AS BankLedger,
            ISNULL(vm.veh2ledger, 0) AS VehicleLedger,
            ISNULL(vm.veh_vendor2account, 0) AS VendorPartyId,
            ISNULL(bc.bus_cust_ledger2ledgers, 0) AS VendorLedger,
            ISNULL(vm.rto_no, @VehicleNo) AS VehicleNo
        INTO #FastagRows
        FROM tbl_toll_tax_detail tt WITH (NOLOCK)
        LEFT JOIN TBL_APP_LIST_ELM pm WITH (NOLOCK)
            ON pm.row_id = tt.payment_mode2app_elm
        LEFT JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK)
            ON vm.row_id = ISNULL(NULLIF(tt.vehicle2vehicle_master, 0), @VehicleRowId)
        LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK)
            ON bc.row_id = vm.veh_vendor2account
        WHERE (tt.trip_id2trip_head = @nRowId OR tt.trip2trip = @nRowId)
          AND ISNULL(tt.IsExcluded, 0) = 0
          AND ISNULL(tt.amount, 0) > 0;

        SELECT @TotalAmount = ISNULL(SUM(Amount), 0)
        FROM #FastagRows;

        IF ISNULL(@TotalAmount, 0) = 0
        BEGIN
            SELECT
                @Status AS Status,
                'No fast track amount found. Posting skipped.' AS Message,
                0 AS VmasterRowId,
                ISNULL(@TotalAmount, 0) AS TotalAmount;
            RETURN;
        END;

        IF EXISTS (SELECT 1 FROM #FastagRows WHERE ISNULL(PayMode, 0) = 0 OR ISNULL(PayModeText, '') = '')
        BEGIN
            SET @Message = 'Payment mode is missing in fast track details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS (SELECT 1 FROM #FastagRows WHERE PayModeText = 'CASH' AND ISNULL(VehicleLedger, 0) = 0)
        BEGIN
            SET @Message = 'Vehicle ledger is missing for cash fast track details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS (SELECT 1 FROM #FastagRows WHERE PayModeText NOT IN ('CASH', 'CREDIT') AND ISNULL(BankLedger, 0) = 0)
        BEGIN
            SET @Message = 'Selected bank ledger is missing in fast track details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS (SELECT 1 FROM #FastagRows WHERE PayModeText = 'CREDIT' AND ISNULL(VendorPartyId, 0) = 0)
        BEGIN
            SET @Message = 'Fuel vendor is missing for credit fast track details';
            THROW 50001, @Message, 1;
        END;

        IF EXISTS (SELECT 1 FROM #FastagRows WHERE PayModeText = 'CREDIT' AND ISNULL(VendorLedger, 0) = 0)
        BEGIN
            SET @Message = 'Fuel vendor ledger is not mapped for credit fast track details';
            THROW 50001, @Message, 1;
        END;

        SELECT @JournalVoucherType = row_id
        FROM TBL_VOUCHERTYPE WITH (NOLOCK)
        WHERE UPPER(vt_name) = 'JOURNAL';

        SET @DebitRowId = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE', 'DEBIT');
        SET @CreditRowId = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CREDIT');
        SET @NewReference = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE', 'NEWREFERENCE');
        SET @VchStatus = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS', 'ACTIVE');

        IF ISNULL(@JournalVoucherType, 0) = 0
        BEGIN
            SET @Message = 'Journal voucher type not found';
            THROW 50001, @Message, 1;
        END;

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

        SELECT TOP 1 @VchDocType = row_id
        FROM TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE UPPER(elm_ref) IN ('FASTTRACK', 'FASTAG', 'TOLL', 'TRIP');

        SELECT @VchDate = ISNULL(MAX(fastag_date), GETDATE())
        FROM tbl_toll_tax_detail WITH (NOLOCK)
        WHERE (trip_id2trip_head = @nRowId OR trip2trip = @nRowId)
          AND ISNULL(IsExcluded, 0) = 0;

        SET @VchRemarks = 'Fast Track Posting Trip No: ' + ISNULL(@TripNo, '')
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
              AND vm.doc_num = @FastTrackDocNo
        );

        DELETE vd
        FROM TBL_VOUCHER_DETAIL vd
        INNER JOIN TBL_VMASTER vm ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm._f_row_id = @nRowId
          AND vm._f_obj_id = @_f_obj_id
          AND vm.vmaster2vouchertype = @JournalVoucherType
          AND vm.doc_num = @FastTrackDocNo;

        DELETE FROM TBL_VMASTER
        WHERE _f_row_id = @nRowId
          AND _f_obj_id = @_f_obj_id
          AND vmaster2vouchertype = @JournalVoucherType
          AND doc_num = @FastTrackDocNo;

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
            @VmasterRowId, @VchDate, @VchRemarks, GETDATE(), @FastTrackDocNo,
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
            @DebitLedger, @DebitRowId, 'Fast Track Debit - App Variable Ledger'
        );

        DECLARE fastag_credit_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT VehicleLedger AS CreditLedger, SUM(Amount) AS CreditAmount, 'CASH' AS PayModeText, 0 AS CreditParty
            FROM #FastagRows
            WHERE PayModeText = 'CASH'
            GROUP BY VehicleLedger

            UNION ALL

            SELECT BankLedger AS CreditLedger, SUM(Amount) AS CreditAmount, 'BANK' AS PayModeText, 0 AS CreditParty
            FROM #FastagRows
            WHERE PayModeText NOT IN ('CASH', 'CREDIT')
            GROUP BY BankLedger

            UNION ALL

            SELECT VendorLedger AS CreditLedger, SUM(Amount) AS CreditAmount, 'CREDIT' AS PayModeText, VendorPartyId AS CreditParty
            FROM #FastagRows
            WHERE PayModeText = 'CREDIT'
            GROUP BY VendorLedger, VendorPartyId;

        OPEN fastag_credit_cursor;
        FETCH NEXT FROM fastag_credit_cursor INTO @CreditLedger, @CreditAmount, @CreditPayModeText, @CreditParty;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF ISNULL(@CreditLedger, 0) = 0
            BEGIN
                CLOSE fastag_credit_cursor;
                DEALLOCATE fastag_credit_cursor;
                SET @Message = 'Credit ledger is missing for fast track posting';
                THROW 50001, @Message, 1;
            END;

            IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @CreditLedger)
            BEGIN
                CLOSE fastag_credit_cursor;
                DEALLOCATE fastag_credit_cursor;
                SET @Message = 'Credit ledger does not exist in ledger master for fast track posting';
                THROW 50001, @Message, 1;
            END;

            SET @CreditNarration =
                CASE
                    WHEN @CreditPayModeText = 'CASH' THEN 'Fast Track Credit - Vehicle Ledger'
                    WHEN @CreditPayModeText = 'CREDIT' THEN 'Fast Track Credit - Fuel Vendor'
                    ELSE 'Fast Track Credit - Bank Ledger'
                END;

            EXEC lgt_sp_CreateRowID 1, 134, @CreditDetailRowId OUTPUT;

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @CreditDetailRowId, @CreditAmount, @VmasterRowId,
                @CreditLedger, @CreditRowId, @CreditNarration
            );

            IF @CreditPayModeText = 'CREDIT'
            BEGIN
                SET @CreditRefId = ISNULL(@TripNo, '') + '/' + ISNULL(@VehicleNo, '') + '/FASTAG';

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
                    @ReferenceRowId, @CreditRefId, @CreditAmount, @CreditDetailRowId,
                    @nLoginBranch, @NewReference, @CreditRowId,
                    @VchDate, @CreditParty, NULL,
                    0, 'FASTAG'
                );
            END;

            FETCH NEXT FROM fastag_credit_cursor INTO @CreditLedger, @CreditAmount, @CreditPayModeText, @CreditParty;
        END;

        CLOSE fastag_credit_cursor;
        DEALLOCATE fastag_credit_cursor;

        SELECT
            @DebitTotal = SUM(CASE WHEN vch_amt_type2app_elm = @DebitRowId THEN ISNULL(amount, 0) ELSE 0 END),
            @CreditTotal = SUM(CASE WHEN vch_amt_type2app_elm = @CreditRowId THEN ISNULL(amount, 0) ELSE 0 END)
        FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster = @VmasterRowId;

        IF ROUND(ISNULL(@DebitTotal, 0), 2) <> ROUND(ISNULL(@CreditTotal, 0), 2)
        BEGIN
            SET @Message = 'Fast track posting debit amount and credit amount mismatch';
            THROW 50001, @Message, 1;
        END;

        SELECT
            @Status AS Status,
            @Message AS Message,
            @VmasterRowId AS VmasterRowId,
            @TotalAmount AS TotalAmount,
            @DebitLedger AS FastagLedger;
    END
END;
GO