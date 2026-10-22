IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_account_posting_stock_transfer' 
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_account_posting_stock_transfer;
GO 

CREATE PROCEDURE lgt_sp_account_posting_stock_transfer
    @nRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE 
            @STNo NVARCHAR(100),
            @branch INT,
            @user INT,
            @cust INT,
            @custname NVARCHAR(500),
            @date DATETIME,
            @year INT,
            @Freight FLOAT = 0,
            @Advance FLOAT = 0,
            @FreightLedger INT,
            @AdvanceLedger INT,
            @custLedger INT,
            @branchledger INT,
            @BranchRowId INT,
            @vmaster_purchase_id VARCHAR(20),
            @vmaster_payment_id VARCHAR(20),
            @voucher_detail_row_id INT,
            @refrow_id INT,
            @seriesId VARCHAR(20),
            @branchID NVARCHAR(10),
            @remark NVARCHAR(MAX),
            @vouchertypePurchase INT,
            @vouchertypePayment INT,
            @acc INT = 268435457,
            @dept INT = 268435502;

        -- 1. Fetch Header Details
        SELECT  
            @STNo = transferno,
            @branch = trans_from_1br2branch,
            @user = trans_create2user,
            @cust = trans_vendors2bus_cust,
            @date = transdate,
            @BranchRowId = trans_from_1br2branch
        FROM TBL_TRANSFER_HEAD
        WHERE row_id = @nRowId;

        -- 2. Fetch Freight and Advance amounts safely (Using standard Code cleanups)
        SELECT @Freight = ISNULL(SUM(tc.amount), 0), @FreightLedger = MAX(ch.chrg_income2ledger)  
        FROM TBL_TRANSFER_CHARGES tc
        INNER JOIN TBL_CHRG_HEAD ch ON ch.row_id = tc.trans_chrg_hd2chrg_hd
        WHERE ch.chrg_code = '@FRT' AND tc.trans_chrg_det2trans_head = @nRowId;

        SELECT @Advance = ISNULL(SUM(tc.amount), 0), @AdvanceLedger = MAX(ch.chrg_income2ledger)  
        FROM TBL_TRANSFER_CHARGES tc
        INNER JOIN TBL_CHRG_HEAD ch ON ch.row_id = tc.trans_chrg_hd2chrg_hd
        WHERE ch.chrg_code = '@ADV' AND tc.trans_chrg_det2trans_head = @nRowId;

        -- 3. Fetch Ledgers & Master Details
        SELECT @branchledger = ISNULL(branches2ledgers, 0), @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;
        SELECT @custLedger = ISNULL(bus_cust_ledger2ledgers, 0), @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;
        
        SELECT @vouchertypePurchase = row_id FROM TBL_VOUCHERTYPE WHERE vt_name = 'Purchase';
        SELECT @vouchertypePayment = row_id FROM TBL_VOUCHERTYPE WHERE vt_name = 'Payment';

        SELECT @year = ROW_ID FROM TBL_FIN_YEAR WHERE CAST(GETDATE() AS DATE) BETWEEN year1 AND year2;

        SET @remark = 'Stock Transfer NO.- ' + ISNULL(@STNo ,'ST') + ', VENDOR : ' + ISNULL(@custname,'');


		
		

		delete from [TBL_REFERENCE ]  where ref_vch_no2voucherdetail in
		(select row_id from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (
		select row_id from TBL_VMASTER where doc_num=@STNo and _f_obj_id=431 and _f_row_id=@nRowId))

		delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (
		select row_id from TBL_VMASTER where doc_num=@STNo and _f_obj_id=431 and _f_row_id=@nRowId)

		delete from TBL_VMASTER where doc_num=@STNo and _f_obj_id=431 and _f_row_id=@nRowId

        ---------------------------------------------------------------------------------
        -- POSTING 1: PURCHASE VOUCHER (For Freight Amount)
        ---------------------------------------------------------------------------------
        IF @Freight > 0
        BEGIN
            EXEC dbo.sp_CreateRowID 1, 133, @vmaster_purchase_id OUTPUT;
            EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch', @branch, '133', '12', '10', '10', @branchID, @seriesId OUTPUT;

            -- Insert Master Record for Purchase
            INSERT INTO TBL_VMASTER (
                ROW_ID, CREATE_DATE, VCH_REMARKS, DOC_NUM, VCH_DATE, VCH_BELONGS2FIN_YEAR,
                VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC, VMASTER2BUSDEPT, VMASTER2BRANCH,
                VMASTER2VOUCHERTYPE, _F_ROW_ID, _F_OBJ_ID, SERIES_ID
            )
            VALUES (
                @vmaster_purchase_id, @date, @remark, @STNo, @date, @year,
                @user, @acc, @dept, @branch, @vouchertypePurchase, @nRowId, 431, @seriesId
            );

            -- Detail 1: CREDIT Customer Ledger
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;
            INSERT INTO tbl_voucher_detail (row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM)
            VALUES (@voucher_detail_row_id, @Freight, @custLedger, @vmaster_purchase_id, 268435634); -- 268435634 = CR

            -- Reference for Customer (New Reference)
            EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;
            INSERT INTO [TBL_REFERENCE ] (row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail, ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust)
            VALUES (@refrow_id, @Freight, @STNo, @date, @voucher_detail_row_id, @branch, 268435682, 268435634, @cust); -- 268435682 = New Ref

            -- Detail 2: DEBIT Freight Ledger
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;
            INSERT INTO tbl_voucher_detail (row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM)
            VALUES (@voucher_detail_row_id, @Freight, @FreightLedger, @vmaster_purchase_id, 268435687); -- 268435687 = DR
        END

        ---------------------------------------------------------------------------------
        -- POSTING 2: PAYMENT VOUCHER (For Advance/Addition Amount)
        ---------------------------------------------------------------------------------
        IF @Advance > 0
        BEGIN
            EXEC dbo.sp_CreateRowID 1, 133, @vmaster_payment_id OUTPUT;
            EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch', @branch, '133', '12', '10', '10', @branchID, @seriesId OUTPUT;

            -- Insert Master Record for Payment
            INSERT INTO TBL_VMASTER (
                ROW_ID, CREATE_DATE, VCH_REMARKS, DOC_NUM, VCH_DATE, VCH_BELONGS2FIN_YEAR,
                VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC, VMASTER2BUSDEPT, VMASTER2BRANCH,
                VMASTER2VOUCHERTYPE, _F_ROW_ID, _F_OBJ_ID, SERIES_ID
            )
            VALUES (
                @vmaster_payment_id, @date, @remark, @STNo, @date, @year,
                @user, @acc, @dept, @branch, @vouchertypePayment, @nRowId, 431, @seriesId
            );

            -- Detail 1: CREDIT Branch Ledger
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;
            INSERT INTO tbl_voucher_detail (row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM)
            VALUES (@voucher_detail_row_id, @Advance, @branchledger, @vmaster_payment_id, 268435634); -- CR

            -- Detail 2: DEBIT Vendor (Customer) Ledger
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;
            INSERT INTO tbl_voucher_detail (row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM)
            VALUES (@voucher_detail_row_id, @Advance, @custLedger, @vmaster_payment_id, 268435687); 
			-- DR

            -- Reference against Vendor (Against Reference)
            EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;
            INSERT INTO [TBL_REFERENCE ] (row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail, ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust)
            VALUES (@refrow_id, @Advance, @STNo, @date, @voucher_detail_row_id, @branch, 268435683, 268435687, @cust);
			-- 268435683 = Against Ref, 268435687 = DR
        END
        
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO