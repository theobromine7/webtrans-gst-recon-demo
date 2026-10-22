IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_advance_posting_trip_closing_without_doc')
      AND type = 'P'
)
BEGIN
   DROP PROCEDURE lgt_sp_advance_posting_trip_closing_without_doc;
END
GO

CREATE PROCEDURE lgt_sp_advance_posting_trip_closing_without_doc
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
    DECLARE @Message VARCHAR(500) = 'Advance without document posting completed successfully';

    BEGIN
        DECLARE
            @TripNo VARCHAR(100),
            @DocNum VARCHAR(150),
            @VehicleRowId INT,
            @VehicleNo VARCHAR(100),
            @DebitLedger INT,
            @CreditLedger INT,
            @BranchCashLedger INT,
            @AmountForPost FLOAT,
            @VmasterRowId INT,
            @DebitDetailRowId INT,
            @CreditDetailRowId INT,
            @ReferenceRowId INT,
            @VoucherType INT,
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
            @AdvRowId INT,
            @AdvAmount FLOAT,
            @AdvPayMode INT,
            @AdvPayModeText VARCHAR(100),
            @AdvBankLedger INT,
            @CreditNarration VARCHAR(500);

        SELECT TOP 1
            @TripNo = ISNULL(t.trip_id, CAST(t.row_id AS VARCHAR(100))),
            @VehicleRowId = TRY_CAST(t.vehicle_no AS INT),
            @VchDate = ISNULL(t.close_date, GETDATE())
        FROM tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @nRowId;

        IF ISNULL(@TripNo, '') = ''
        BEGIN
            SET @Message = 'Trip not found for advance without document posting';
            THROW 50001, @Message, 1;
        END;

        SET @DocNum = @TripNo + '-ADV-WITHOUT-DOC';

        SELECT @VoucherType = row_id
        FROM TBL_VOUCHERTYPE WITH (NOLOCK)
        WHERE UPPER(vt_name) = 'PAYMENT';

        IF ISNULL(@VoucherType, 0) = 0
        BEGIN
            SET @Message = 'Payment voucher type not found';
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

        SELECT @AmountForPost = ISNULL(SUM(ISNULL(amount, 0)), 0)
        FROM tbl_lhs_advance WITH (NOLOCK)
        WHERE triprow_id = @nRowId
          AND ISNULL(lhs_advance2lhs_head, 0) IN (-1, 0)
          AND ISNULL(isexcluded, 0) <> 1;

        IF ISNULL(@AmountForPost, 0) = 0
        BEGIN
            SELECT
                @Status AS Status,
                'No advance without document amount found. Posting skipped.' AS Message,
                0 AS VmasterRowId,
                ISNULL(@AmountForPost, 0) AS AmountForPost;
            RETURN;
        END;

        IF ISNULL(@VehicleRowId, 0) = 0
        BEGIN
            SET @Message = 'Vehicle is not mapped in trip';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @VehicleNo = vm.rto_no,
            @DebitLedger = ISNULL(vm.veh2ledger, 0)
        FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)
        WHERE vm.row_id = @VehicleRowId;

        IF ISNULL(@DebitLedger, 0) = 0
        BEGIN
            SET @Message = 'Vehicle ledger is not mapped in vehicle master';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @DebitLedger)
        BEGIN
            SET @Message = 'Vehicle ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @BranchCashLedger = ISNULL(branches2ledgers, 0)
        FROM tbl_branch WITH (NOLOCK)
        WHERE row_id = @nLoginBranch;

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

        SELECT TOP 1 @VchDocType = row_id
        FROM TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE UPPER(elm_ref) IN ('ADVANCE', 'TRIP_ADVANCE', 'TRIP');

        SET @VchRemarks = 'Advance Without Document Posting Trip No: ' + ISNULL(@TripNo, '')
                        + ' Vehicle No: ' + ISNULL(@VehicleNo, '');

        DELETE FROM [TBL_REFERENCE ]
        WHERE ref_vch_no2voucherdetail IN
        (
            SELECT vd.row_id
            FROM TBL_VOUCHER_DETAIL vd WITH (NOLOCK)
            INNER JOIN TBL_VMASTER vm WITH (NOLOCK)
                ON vm.row_id = vd.voucherdetail2vmaster
            WHERE vm._f_row_id = @nRowId
              AND vm._f_obj_id = @_f_obj_id
              AND vm.vmaster2vouchertype = @VoucherType
              AND vm.doc_num = @DocNum
        );

        DELETE vd
        FROM TBL_VOUCHER_DETAIL vd
        INNER JOIN TBL_VMASTER vm
            ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm._f_row_id = @nRowId
          AND vm._f_obj_id = @_f_obj_id
          AND vm.vmaster2vouchertype = @VoucherType
          AND vm.doc_num = @DocNum;

        DELETE FROM TBL_VMASTER
        WHERE _f_row_id = @nRowId
          AND _f_obj_id = @_f_obj_id
          AND vmaster2vouchertype = @VoucherType
          AND doc_num = @DocNum;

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
            @VmasterRowId, @VchDate, @VchRemarks, GETDATE(), @DocNum,
            @VoucherType, @nLoginBranch, @LoginDeptID,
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
            @DebitDetailRowId, @AmountForPost, @VmasterRowId,
            @DebitLedger, @DebitRowId, 'Advance Without Document Debit - Vehicle Ledger'
        );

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
            @ReferenceRowId, @TripNo, @AmountForPost, @DebitDetailRowId,
            @nLoginBranch, @NewReference, @DebitRowId,
            @VchDate, NULL, NULL,
            0, 'TRIP_ADVANCE_WITHOUT_DOC'
        );

        DECLARE adv_credit_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT
                la.row_id,
                ISNULL(la.amount, 0) AS Amount,
                ISNULL(la.pay_mode2app_list_elm, 0) AS PayMode,
                ISNULL(la.bank_name2ledger, 0) AS BankLedger
            FROM tbl_lhs_advance la WITH (NOLOCK)
            WHERE la.triprow_id = @nRowId
              AND ISNULL(la.lhs_advance2lhs_head, 0) IN (-1, 0)
              AND ISNULL(la.isexcluded, 0) <> 1
              AND ISNULL(la.amount, 0) <> 0;

        OPEN adv_credit_cursor;
        FETCH NEXT FROM adv_credit_cursor INTO @AdvRowId, @AdvAmount, @AdvPayMode, @AdvBankLedger;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT TOP 1
                @AdvPayModeText = UPPER(ISNULL(elm_ref, name))
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE row_id = @AdvPayMode;

            IF ISNULL(@AdvPayModeText, '') = ''
            BEGIN
                CLOSE adv_credit_cursor;
                DEALLOCATE adv_credit_cursor;
                SET @Message = 'Payment mode is required in advance row id ' + CAST(@AdvRowId AS VARCHAR(20));
                THROW 50001, @Message, 1;
            END;

            IF @AdvPayModeText = 'CASH'
            BEGIN
                SET @CreditLedger = ISNULL(@BranchCashLedger, 0);
                SET @CreditNarration = 'Advance Without Document Credit - Branch Cash Ledger';

                IF ISNULL(@CreditLedger, 0) = 0
                BEGIN
                    CLOSE adv_credit_cursor;
                    DEALLOCATE adv_credit_cursor;
                    SET @Message = 'Login branch cash ledger is not mapped for advance row id ' + CAST(@AdvRowId AS VARCHAR(20));
                    THROW 50001, @Message, 1;
                END;
            END
            ELSE
            BEGIN
                SET @CreditLedger = ISNULL(@AdvBankLedger, 0);
                SET @CreditNarration = 'Advance Without Document Credit - Bank Ledger';

                IF ISNULL(@CreditLedger, 0) = 0
                BEGIN
                    CLOSE adv_credit_cursor;
                    DEALLOCATE adv_credit_cursor;
                    SET @Message = 'Bank ledger is required for advance row id ' + CAST(@AdvRowId AS VARCHAR(20));
                    THROW 50001, @Message, 1;
                END;
            END;

            IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @CreditLedger)
            BEGIN
                CLOSE adv_credit_cursor;
                DEALLOCATE adv_credit_cursor;
                SET @Message = 'Credit ledger does not exist in ledger master for advance row id ' + CAST(@AdvRowId AS VARCHAR(20));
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
                @CreditDetailRowId, @AdvAmount, @VmasterRowId,
                @CreditLedger, @CreditRowId, @CreditNarration
            );

            FETCH NEXT FROM adv_credit_cursor INTO @AdvRowId, @AdvAmount, @AdvPayMode, @AdvBankLedger;
        END;

        CLOSE adv_credit_cursor;
        DEALLOCATE adv_credit_cursor;

        SELECT
            @DebitTotal = SUM(CASE WHEN vch_amt_type2app_elm = @DebitRowId THEN ISNULL(amount, 0) ELSE 0 END),
            @CreditTotal = SUM(CASE WHEN vch_amt_type2app_elm = @CreditRowId THEN ISNULL(amount, 0) ELSE 0 END)
        FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster = @VmasterRowId;

        IF ROUND(ISNULL(@DebitTotal, 0), 2) <> ROUND(ISNULL(@CreditTotal, 0), 2)
        BEGIN
            SET @Message = 'Advance without document posting debit amount and credit amount mismatch';
            THROW 50001, @Message, 1;
        END;

        SELECT
            @Status AS Status,
            @Message AS Message,
            @VmasterRowId AS VmasterRowId,
            @AmountForPost AS AmountForPost,
            @DebitLedger AS VehicleLedger,
            @ReferenceRowId AS ReferenceRowId;
    END;
END;
GO
