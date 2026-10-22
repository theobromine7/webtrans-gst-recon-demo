IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_account_posting_grn' 
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_account_posting_grn;
GO 

CREATE PROCEDURE lgt_sp_account_posting_grn
    @Tyre_row_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

      
        DECLARE 
            @amount FLOAT = 0,
            @Igst FLOAT = 0,
            @Cgst FLOAT = 0,
            @Sgst FLOAT = 0,
            @Ugst FLOAT = 0,
            @Tds  FLOAT = 0,
            @tripdate DATETIME,
            @GRNID NVARCHAR(100),
            @branch INT,
            @user INT,
            @cust INT,
            @custname NVARCHAR(500),
            @date DATETIME,
            @year INT,

            @crledger INT,
            @drledger INT,
            @branchledger INT,
            @PayModeType INT,
            @BankLedger INT,
            @BranchRowId INT,
			@Tcs float,
			@Totaldiscount float,
            @vmaster_row_id VARCHAR(20),
            @voucher_detail_row_id INT,
            @refrow_id INT,
            @seriesId VARCHAR(20),
            @branchID NVARCHAR(10),
            @remark NVARCHAR(MAX),

            @acc INT = 268435457,
            @dept INT = 268435502;

        SELECT  
            @amount = ISNULL(total_amount,0),
            @Igst = ISNULL(total_igst,0),
            @Cgst = ISNULL(total_cgst,0),
            @Sgst = ISNULL(total_sgst,0),
            @Ugst = ISNULL(total_ugst,0),
			@Tds=isnull(total_tds,0),
			@Tcs=isnull(total_tcs,0),
			@Totaldiscount=isnull(total_discount,0),
			
            @tripdate = grn_date,
            @GRNID = grn_no,
            @branch = createdBranch,
            @user = createdBy,
            @cust = stock2bus_cust,
            @date = createdDate,
            @PayModeType = ISNULL(payment_mode2app_elm ,0),
            @BankLedger = chq_bank2ledgers,
            @BranchRowId = createdBranch
        FROM TBL_GRN_HEAD
        WHERE row_id = @Tyre_row_id;

        IF @amount <= 0
            THROW 51001, 'Invalid GRN Amount.', 1;

       
        SELECT @branchledger = ISNULL(branches2ledgers,0)
        FROM TBL_BRANCH
        WHERE row_id = @BranchRowId;

        
        IF @PayModeType = 268435632   -- CASH
            SET @crledger = @branchledger;
        ELSE IF @PayModeType = 268435634 -- CREDIT
            SELECT @crledger = bus_cust_ledger2ledgers FROM tbl_bus_cust WHERE row_id = @cust;
        ELSE
            SET @crledger = @BankLedger;

       
        SELECT @year = ROW_ID
        FROM TBL_FIN_YEAR
        WHERE CAST(GETDATE() AS DATE) BETWEEN year1 AND year2;

        SELECT @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;
        SELECT @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;

     
        EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;

        EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC
            'vmaster2branch', @branch, '133',
            '12', '10', '10', @branchID,
            @seriesId OUTPUT;

        SET @remark = 'GRN NO.- ' + isnull(@GRNID ,'GRN')+ ', VENDOR : ' + isnull(@custname,'');

        INSERT INTO TBL_VMASTER (
            ROW_ID, CREATE_DATE, VCH_REMARKS, DOC_NUM,
            VCH_DATE, VCH_BELONGS2FIN_YEAR,
            VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,
            VMASTER2BUSDEPT, VMASTER2BRANCH,
            VMASTER2VOUCHERTYPE,
            _F_ROW_ID, _F_OBJ_ID,
            SERIES_ID
        )
        VALUES (
            @vmaster_row_id, @date, @remark, @GRNID,
            @date, @year,
            @user, @acc,
            @dept, @branch,
            268435461,
            @Tyre_row_id, 431,
            @seriesId
        );

        
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id,
            @amount,
            @crledger,
            @vmaster_row_id,
            268435634
        );

     
        EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;

        INSERT INTO [TBL_REFERENCE ](
            row_id, amount, referenceid, referencedate,
            ref_vch_no2voucherdetail, ref_branch2branch,
            ref_type2app_elm, amt_type2app_elm, party2Buscust
        )
        VALUES (
            @refrow_id, @amount, @GRNID, @date,
            @voucher_detail_row_id, @branch,
            268435682, 268435634, @cust
        );

        
        DECLARE @LedgerId INT, @LedgerAmount FLOAT;

        DECLARE debit_cursor CURSOR FOR  
        SELECT   
            CM.category2ledger,
            SUM(ISNULL(GD.net_Amount,0))
        FROM TBL_GRN_DETAIL GD  
        INNER JOIN tbl_item_purchase IP ON GD.stock_det2item_master = IP.row_id  
        INNER JOIN tbl_category_master CM ON IP.ITEM_CATEGORY_ID = CM.row_id  
        WHERE GD.stock_det2stock_head = @Tyre_row_id  
        GROUP BY CM.category2ledger;

        OPEN debit_cursor;
        FETCH NEXT FROM debit_cursor INTO @LedgerId, @LedgerAmount;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

            INSERT INTO tbl_voucher_detail (
                row_id, amount, VOUCHERDETAIL2LEDGERS,
                VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
            )
            VALUES (
                @voucher_detail_row_id,
                @LedgerAmount-(@Igst +@Cgst +@Sgst+@Ugst+@Tds),
                @LedgerId,
                @vmaster_row_id,
                268435687
            );

            FETCH NEXT FROM debit_cursor INTO @LedgerId, @LedgerAmount;
        END

        CLOSE debit_cursor;
        DEALLOCATE debit_cursor;

       
        DECLARE @TaxTable TABLE (TaxAmount FLOAT, TaxCode VARCHAR(10));

        INSERT INTO @TaxTable VALUES
        (@Igst, '@IGS'),
        (@Cgst, '@CGS'),
        (@Sgst, '@SGS'),
        (@Ugst, '@UGS'),
		(@Tds,'@TDS');

        DECLARE @TaxAmount FLOAT, @TaxCode VARCHAR(10), @TaxLedger INT;

        DECLARE tax_cursor CURSOR FOR
        SELECT TaxAmount, TaxCode FROM @TaxTable WHERE TaxAmount > 0;

        OPEN tax_cursor;
        FETCH NEXT FROM tax_cursor INTO @TaxAmount, @TaxCode;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @TaxLedger = chrg_expenses2ledger
            FROM TBL_CHRG_HEAD
            WHERE chrg_code = @TaxCode;
			
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

            INSERT INTO tbl_voucher_detail (
                row_id, amount, VOUCHERDETAIL2LEDGERS,
                VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
            )
            VALUES (
                @voucher_detail_row_id,
                @TaxAmount,
                @TaxLedger,
                @vmaster_row_id,
                268435687
            );

            FETCH NEXT FROM tax_cursor INTO @TaxAmount, @TaxCode;
        END

        CLOSE tax_cursor;
        DEALLOCATE tax_cursor;
		if(@Tcs <>0)
		begin
		declare @tcsledger int=0
		select @tcsledger= isnull(def_value,0) from tbl_app_config_var where var_name ='TCS CHARGES'
			 IF @tcsledger <= 0
			  BEGIN
            THROW 51001, 'TCS CHARGES App variable not exist for tcs Charge ', 1;
			end
			set @tcsledger=CAST(@tcsledger as int)
			IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WHERE row_id = CAST(@tcsledger AS INT))
            BEGIN
          THROW 51001, 'TCS CHARGES Ledger not available', 1;
            END


            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

            INSERT INTO tbl_voucher_detail (
                row_id, amount, VOUCHERDETAIL2LEDGERS,
                VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
            )
            VALUES (
                @voucher_detail_row_id,
                @Tcs,
                @tcsledger,
                @vmaster_row_id,
                268435634
            );
		end
	if(@Totaldiscount <>0)
		begin
		declare @disledger int=0
		select @disledger= isnull(def_value,0) from tbl_app_config_var where var_name ='DISCOUNT CHARGES'
			 IF @disledger <= 0
			 BEGIN
            THROW 51001, 'DISCOUNT CHARGES App variable not exist for DISCOUNT Charge ', 1;
			END
			set @disledger=CAST(@disledger as int)
			IF NOT EXISTS (SELECT 1 FROM TBL_LEDGERS WHERE row_id = CAST(@disledger AS INT))
            BEGIN
          THROW 51001, 'DISCOUNT CHARGES Ledger not available', 1;
            END


            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

            INSERT INTO tbl_voucher_detail (
                row_id, amount, VOUCHERDETAIL2LEDGERS,
                VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
            )
            VALUES (
                @voucher_detail_row_id,
                @Totaldiscount,
                @disledger,
                @vmaster_row_id,
                268435687
            );
		end
		
COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO