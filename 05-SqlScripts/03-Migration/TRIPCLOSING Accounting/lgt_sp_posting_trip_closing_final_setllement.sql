IF EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_posting_trip_closing_final_setllement')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_posting_trip_closing_final_setllement;
END
GO

CREATE PROCEDURE lgt_sp_posting_trip_closing_final_setllement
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
    DECLARE @Message VARCHAR(500) = 'Trip final settlement posting completed successfully';

    BEGIN 

        DECLARE
            @TripNo VARCHAR(100),
            @DocNum VARCHAR(150),
            @VehicleRowId INT,
            @VehicleNo VARCHAR(100),
            @DriverRowId INT,
            @PayMode INT,
            @PayModeText VARCHAR(100),
            @BankLinkLedger INT,
            @nDriverLedger INT,
            @nCashBankLedger INT,
            @IsNowSettle INT,
            @VehicleLedger INT,
            @AdvanceAmtLhs FLOAT,
            @AdvanceAmtTemposheet FLOAT,
            @AdvanceAmt FLOAT,
            @ExpenseAmt FLOAT,
            @FuelExp FLOAT,
            @FastTagAmt FLOAT,
            @BalanceAmount FLOAT,
            @nonDocumentAdvance FLOAT,
            @PostingAmount FLOAT,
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
            @CashPayMode INT,
            @VoucherTypeName VARCHAR(50);

        SELECT TOP 1
            @TripNo = ISNULL(t.trip_id, CAST(t.row_id AS VARCHAR(100))),
            @VehicleRowId = TRY_CAST(t.vehicle_no AS INT),
            @DriverRowId = t.driver2employee,
            @PayMode = t.paymode2applist,
            @BankLinkLedger = t.bankledger2ledger,
            @IsNowSettle = ISNULL(t.is_now_settle, 0),
            @VchDate = ISNULL(t.close_date, GETDATE())
        FROM tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @nRowId;

        IF ISNULL(@TripNo, '') = ''
        BEGIN
            SET @Message = 'Trip not found for final settlement posting';
            THROW 50001, @Message, 1;
        END;

        IF ISNULL(@VehicleRowId, 0) = 0
        BEGIN
            SET @Message = 'Vehicle is not mapped in trip';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @VehicleNo = vm.rto_no,
            @VehicleLedger = vm.veh2ledger
        FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)
        WHERE vm.row_id = @VehicleRowId;

        IF ISNULL(@VehicleLedger, 0) = 0
        BEGIN
            SET @Message = 'Vehicle ledger is not mapped in vehicle master';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @VehicleLedger)
        BEGIN
            SET @Message = 'Vehicle linking ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;

        IF ISNULL(@DriverRowId, 0) = 0
        BEGIN
            SET @Message = 'Driver is not mapped in trip';
            THROW 50001, @Message, 1;
        END;

        SELECT TOP 1
            @nDriverLedger = ISNULL(emp2ledger, 0)
        FROM tbl_employee_master WITH (NOLOCK)
        WHERE row_id = @DriverRowId;

        IF ISNULL(@nDriverLedger, 0) = 0
        BEGIN
            SET @Message = 'Driver ledger is not mapped in employee master';
            THROW 50001, @Message, 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WITH (NOLOCK) WHERE row_id = @nDriverLedger)
        BEGIN
            SET @Message = 'Driver ledger does not exist in ledger master';
            THROW 50001, @Message, 1;
        END;
		declare @CashPayMode2 int;
        SELECT @CashPayMode = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CASH');
        SELECT @CashPayMode2 = dbo.rwf_fn_getAppListElmRowId('PAYMENT_MODE', 'CASH');

		set @CashPayMode2=268435632;
        IF ISNULL(@CashPayMode, 0) = 0
        BEGIN
            SET @Message = 'CASH payment mode not found in app list';
            THROW 50001, @Message, 1;
        END;
        SELECT @AdvanceAmtLhs = ISNULL(SUM(ISNULL(ad.amount, 0)), 0)
        FROM tbl_lhs_advance ad WITH (NOLOCK)
        INNER JOIN tbl_lhs_head lh WITH (NOLOCK)
            ON ad.lhs_advance2lhs_head = lh.row_id
        INNER JOIN tbl_trip tp WITH (NOLOCK)
            ON tp.row_id = lh.lhs_head2trip
        WHERE tp.row_id = @nRowId;


		
		 SELECT @nonDocumentAdvance = ISNULL(SUM(ISNULL(ad.amount, 0)), 0)
        FROM tbl_lhs_advance ad WITH (NOLOCK)
        
        WHERE ad.triprow_id = @nRowId and  isnull(ad.lhs_advance2lhs_head,0) in (-1,0) ;


        SELECT @AdvanceAmtTemposheet = ISNULL(SUM(ISNULL(tc.amount, 0)), 0)
        FROM TBL_TEMPOSHEET_HEAD tm WITH (NOLOCK)
        INNER JOIN tbl_trip tp WITH (NOLOCK)
            ON tm.ts_head2trip = tp.row_id
        INNER JOIN TBL_TS_PURCHASE_CHARGES tc WITH (NOLOCK)
            ON tc.ts_purchase_chrg2ts_head = tm.row_id
        INNER JOIN TBL_CHRG_HEAD ch WITH (NOLOCK)
            ON ch.row_id = tc.ts_purchase_chrg2chrg_head
        WHERE tp.row_id = @nRowId
          AND ch.chrg_code = '@ADV';

        SET @AdvanceAmt = ISNULL(@AdvanceAmtLhs, 0) + ISNULL(@AdvanceAmtTemposheet, 0) + ISNULL(@nonDocumentAdvance,0);

        SELECT @ExpenseAmt = ISNULL(SUM(ISNULL(te.amount, 0)), 0)
        FROM TBL_TRIP_EXPENSE_DETAILS te WITH (NOLOCK)
        WHERE te.trip_id2trip_head = @nRowId
          AND ISNULL(te.IsExcluded, 0) = 0
          AND ISNULL(te.payment_mode2app_elm, 0) in ( @CashPayMode,@CashPayMode2);

        SELECT @FuelExp = ISNULL(SUM(ISNULL(fd.total_amount, 0)), 0)
        FROM tbl_fuel_details fd WITH (NOLOCK)
        WHERE fd.trip_id2trip_head = @nRowId
          AND ISNULL(fd.IsExcluded, 0) = 0
		   AND ISNULL(fd.payment_method2app_elm, 0) in ( @CashPayMode,@CashPayMode2);

        SELECT @FastTagAmt = ISNULL(SUM(ISNULL(ft.amount, 0)), 0)
        FROM tbl_toll_tax_detail ft WITH (NOLOCK)
        WHERE ft.trip_id2trip_head = @nRowId
          AND ISNULL(ft.IsExcluded, 0) = 0
		 AND ISNULL(ft.payment_mode2app_elm, 0) in ( @CashPayMode,@CashPayMode2);


        SET @BalanceAmount = ISNULL(@AdvanceAmt, 0) - (ISNULL(@ExpenseAmt, 0) + ISNULL(@FuelExp,0) + ISNULL(@FastTagAmt,0));

        SET @PostingAmount = ABS(ISNULL(@BalanceAmount, 0));

        IF ROUND(ISNULL(@PostingAmount, 0), 2) = 0
        BEGIN
            SET @Message = 'Final settlement balance amount is zero. Posting not required.';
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

        IF @BalanceAmount > 0
            SET @VoucherTypeName = 'RECEIPT';
        ELSE IF @BalanceAmount < 0
            SET @VoucherTypeName = 'PAYMENT';

        SELECT @VoucherType = row_id
        FROM TBL_VOUCHERTYPE WITH (NOLOCK)
        WHERE UPPER(vt_name) = @VoucherTypeName;

        IF ISNULL(@VoucherType, 0) = 0
        BEGIN
            SET @Message = @VoucherTypeName + ' voucher type not found';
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
        WHERE UPPER(elm_ref) IN ('TRIP_SETTLEMENT', 'TRIP', 'SETTLEMENT');

        SET @DocNum = @TripNo + '-FINAL-SETTLEMENT';

        SET @VchRemarks = 'Trip Final Settlement Trip No: ' + ISNULL(@TripNo, '')
                        + ' Vehicle No: ' + ISNULL(@VehicleNo, '')
                        + ' Balance Amount: ' + CAST(@BalanceAmount AS VARCHAR(50));

        DELETE FROM [TBL_REFERENCE ]
        WHERE ref_vch_no2voucherdetail IN
        (
            SELECT vd.row_id
            FROM TBL_VOUCHER_DETAIL vd
            INNER JOIN TBL_VMASTER vm
                ON vm.row_id = vd.voucherdetail2vmaster
            WHERE vm._f_row_id = @nRowId
              AND vm._f_obj_id = @_f_obj_id
              AND vm.doc_num = @DocNum
        );

        DELETE vd
        FROM TBL_VOUCHER_DETAIL vd
        INNER JOIN TBL_VMASTER vm
            ON vm.row_id = vd.voucherdetail2vmaster
        WHERE vm._f_row_id = @nRowId
          AND vm._f_obj_id = @_f_obj_id
          AND vm.doc_num = @DocNum;

        DELETE FROM TBL_VMASTER
        WHERE _f_row_id = @nRowId
          AND _f_obj_id = @_f_obj_id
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
        EXEC lgt_sp_CreateRowID 1, 134, @CreditDetailRowId OUTPUT;

        IF @BalanceAmount > 0
        BEGIN
            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @DebitDetailRowId, @PostingAmount, @VmasterRowId,
                @nDriverLedger, @DebitRowId, 'Final Settlement Debit - Driver Account'
            );

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @CreditDetailRowId, @PostingAmount, @VmasterRowId,
                @VehicleLedger, @CreditRowId, 'Final Settlement Credit - Vehicle Account'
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
                @ReferenceRowId, @TripNo + '/' + ISNULL(@VehicleNo, ''), @PostingAmount, @DebitDetailRowId,
                @nLoginBranch, @NewReference, @DebitRowId,
                @VchDate, NULL, NULL,
                0, 'TRIP_FINAL_SETTLEMENT'
            );
        END
        ELSE IF @BalanceAmount < 0
        BEGIN
            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @DebitDetailRowId, @PostingAmount, @VmasterRowId,
                @VehicleLedger, @DebitRowId, 'Final Settlement Debit - Vehicle Account'
            );

            INSERT INTO TBL_VOUCHER_DETAIL
            (
                row_id, amount, voucherdetail2vmaster,
                voucherdetail2ledgers, vch_amt_type2app_elm, narration
            )
            VALUES
            (
                @CreditDetailRowId, @PostingAmount, @VmasterRowId,
                @nDriverLedger, @CreditRowId, 'Final Settlement Credit - Driver Account'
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
                @ReferenceRowId, @TripNo + '/' + ISNULL(@VehicleNo, ''), @PostingAmount, @CreditDetailRowId,
                @nLoginBranch, @NewReference, @CreditRowId,
                @VchDate, NULL, NULL,
                0, 'TRIP_FINAL_SETTLEMENT'
            );
        END;
        DECLARE @DebitTotal FLOAT, @CreditTotal FLOAT;

        SELECT
            @DebitTotal = SUM(CASE WHEN vch_amt_type2app_elm = @DebitRowId THEN ISNULL(amount, 0) ELSE 0 END),
            @CreditTotal = SUM(CASE WHEN vch_amt_type2app_elm = @CreditRowId THEN ISNULL(amount, 0) ELSE 0 END)
        FROM TBL_VOUCHER_DETAIL
        WHERE voucherdetail2vmaster = @VmasterRowId;

        IF ROUND(ISNULL(@DebitTotal, 0), 2) <> ROUND(ISNULL(@CreditTotal, 0), 2)
        BEGIN
            SET @Message = 'Trip final settlement debit amount and credit amount mismatch';
            THROW 50001, @Message, 1;
        END;

       

        SELECT
            @Status AS Status,
            @Message AS Message,
            @VmasterRowId AS VmasterRowId,
            @AdvanceAmt AS AdvanceAmount,
            @FastTagAmt AS FastTagAmount,
            @ExpenseAmt AS ExpenseAmount,
            @FuelExp AS FuelAmount,
            @BalanceAmount AS BalanceAmount,
            'Final Settlement' AS SettlementType,
            @VoucherTypeName AS VoucherTypeName;
    END ;
    END ;
GO

