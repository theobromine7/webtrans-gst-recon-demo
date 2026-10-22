IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED' 
      AND type = 'P'
)
DROP PROCEDURE LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED;
GO
-- LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED 268437845
CREATE PROCEDURE LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED
    @stock_row_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
		         declare @approvestatus int = dbo.rwf_fn_getAppListElmRowId('APPROVAL_STATUS','VCH_APPROVAL_L2');

        DECLARE 
            @homeCurrency INT,  @TripCurrency INT, @exchangeamount FLOAT = 0,
            @tripdate DATETIME,
            @TripNo VARCHAR(100),
            @invNo VARCHAR(100),
			 @cheqdate DATETIME,
            @cheqNo VARCHAR(100),
            @amount FLOAT = 0,
            @discount FLOAT = 0,
            @branch INT,
            @GRNID NVARCHAR(100),
            @user INT,
            @cust INT,
            @custname NVARCHAR(1000),
            @date DATETIME,
            @year INT,
			@TotalTaxAmount float,
            @crledger INT,
            @drledger INT,
			@TaxAmount float ,
            @PayModeType INT,
            @BankLedger INT,
            @branchledgeroAC INT,
            @BranchRowId INT,

            @vmaster_row_id VARCHAR(20),
            @voucher_detail_row_id_cr INT,
            @voucher_detail_row_id_dr INT,
            @refrow_id INT,
            @seriesId VARCHAR(20),
            @branchID NVARCHAR(10),
            @remark NVARCHAR(MAX),
            @acc INT,
            @dept INT,
            @discountledger INT 
		   ,@LoginUserID int 
			,@customerledger int,
			 @tds FLOAT = 0,
            @Igst FLOAT = 0,
            @Ugst FLOAT = 0,
            @Cgst FLOAT = 0,
            @Sgst FLOAT = 0;



     
        SELECT  
            @amount = ISNULL(grand_amount,0),
            @discount = ISNULL(total_discount,0),
			@tds= ISNULL(total_tds,0),
            @Igst= ISNULL(total_igst,0),
			@Ugst= ISNULL(total_ugst,0),
			@Cgst= ISNULL(total_cgst,0),
			@Sgst= ISNULL(total_sgst,0),

            @acc = ISNULL(createdAccount,0),
            @dept = ISNULL(createdDept,0),

			
            @TripCurrency = ISNULL(currency2cur,0),
            @tripdate = grn_date,
            @TripNo = grn_no,
			@invNo=ISNULL(bill_no,grn_no),
			@TotalTaxAmount=isnull(total_tcs,0),
            @branch = stock2createdbranch,
            @GRNID = grn_no,
            @user = ISNULL(updatedBy,createdBy),
            @cust = stock2bus_cust,
            @date = bill_date,
            @PayModeType = ISNULL(payment_mode2app_elm,0),
            @BranchRowId = createdBranch,
            @BankLedger = chq_bank2ledgers
			,@cheqdate=chq_dt 
			,@cheqNo=trans_no
        FROM TBL_GRN_HEAD
        WHERE row_id = @stock_row_id;
		--select @TotalTaxAmount=isnull(tcs,0) from TBL_GRN_DETAIL where stock_det2stock_head=@stock_row_id
        IF @amount <= 0
            THROW 51001, 'Invalid GRN Amount.', 1;

       
            SET @exchangeamount = 1;
        

      
        SELECT @crledger = bus_cust_ledger2ledgers FROM tbl_bus_cust   WHERE row_id = @cust;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)
            THROW 51003, 'Supplier Ledger not linked.', 1;

      
        SELECT @branchledgeroAC = ISNULL(branches2ledgers,0)
        FROM TBL_BRANCH 
        WHERE row_id = @BranchRowId;

        IF @branchledgeroAC = 0
            THROW 51004, 'Branch ledger not linked.', 1;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @branchledgeroAC)
            THROW 51005, 'Branch ledger not found.', 1;

			select @customerledger=isnull(bus_cust_ledger2ledgers,0) from TBL_BUS_CUST where row_id=@cust
			if(@PayModeType = 268435634 and @customerledger =0)
			begin         
			THROW 51005, 'Vendor Ledger Not link.', 1;
        end
       IF  (@PayModeType = 268435634 and 
	   NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @customerledger))
            THROW 51005, 'Vendor Ledger  not found.', 1;
        IF @PayModeType = 268435632  -- CASH
            SET @drledger = @branchledgeroAC;
			 ELSE IF @PayModeType = 268435634
            SET @drledger = @customerledger;
        ELSE
            SET @drledger = @BankLedger;

        --IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)
        --    THROW 51006, 'Debit ledger not available.', 1;

     
        SET @year = (
            SELECT TOP 1 ROW_ID
            FROM TBL_FIN_YEAR
            WHERE CAST(GETDATE() AS DATE)
                  BETWEEN CAST(year1 AS DATE)
                  AND CAST(year2 AS DATE)
        );

        SELECT @custname = cust_name 
        FROM tbl_bus_cust 
        WHERE row_id = @cust;

        SELECT @branchID = branch_id 
        FROM TBL_BRANCH 
        WHERE row_id = @branch;
		-- Decide Credit Ledger based on Payment Mode

IF @PayModeType = 268435632   -- CASH
BEGIN
   
    SET @crledger =  @branchledgeroAC;
END
ELSE IF @PayModeType = 268435634   
BEGIN
    -- Credit = Vendor Ledger
    SELECT @crledger = bus_cust_ledger2ledgers
    FROM tbl_bus_cust 
    WHERE row_id = @cust;
END
ELSE
BEGIN
    -- Default = Bank Ledger
    SET @crledger = @BankLedger;
END

-- Validation
IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)
    THROW 51008, 'Credit ledger not available.', 1;
		DELETE FROM [TBL_REFERENCE ]
WHERE ref_vch_no2voucherdetail IN
(
    SELECT vd.row_id
    FROM TBL_VOUCHER_DETAIL vd
    INNER JOIN TBL_VMASTER vm 
        ON vd.voucherdetail2vmaster = vm.row_id
    WHERE vm._f_row_id = @stock_row_id
      AND vm._f_obj_id = 431
      AND vm.vmaster2vouchertype = 268435461
)


DELETE vd
FROM TBL_VOUCHER_DETAIL vd
INNER JOIN TBL_VMASTER vm
    ON vd.voucherdetail2vmaster = vm.row_id
WHERE vm._f_row_id = @stock_row_id
  AND vm._f_obj_id = 431
  AND vm.vmaster2vouchertype = 268435461

   SET @remark = 'GRN NO.- ' + @GRNID 
                    + ', VENDOR NAME : ' + @custname;
  IF EXISTS ( SELECT 1  FROM TBL_VMASTER WHERE _f_row_id = @stock_row_id  AND _f_obj_id = 431 
   AND vmaster2vouchertype = 268435461 
   )       
begin
SELECT @vmaster_row_id = row_id
FROM TBL_VMASTER
WHERE _f_row_id = @stock_row_id
  AND _f_obj_id = 431
  AND vmaster2vouchertype = 268435461 ;
   UPDATE TBL_VMASTER
    SET 
        vch_date = @date,
        vch_remarks = @remark,
        create_date = GETDATE(),
        doc_num = @GRNID,
        vmaster2branch = @branch,
       
        is_edit = 0
    WHERE row_id = @vmaster_row_id
end
      else
	  begin
        EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;

        EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC
            'vmaster2branch', @branch, '133',
            '12', '10', '10', @branchID,
            @seriesId OUTPUT;

       

        INSERT INTO TBL_VMASTER (
            ROW_ID, CREATE_DATE, VCH_REMARKS, DOC_NUM,
            VCH_DATE, VCH_BELONGS2FIN_YEAR,
            VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,
            VMASTER2BUSDEPT, VMASTER2BRANCH,
            VMASTER2VOUCHERTYPE, _F_ROW_ID, _F_OBJ_ID,
            SERIES_ID,chqno,chqdate,vmaster_Approval2user,Vmaster_Approval2app_elm,Approval_dt

        )
        VALUES (
            @vmaster_row_id, @date, @remark, @GRNID,
            @date, @year,
            @user, @acc,
            @dept, @branch,
            268435461, @stock_row_id, 431,
            @seriesId,@cheqNo,@cheqdate
			,@LoginUserID,@approvestatus,GETDATE()
        );

   end
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_cr OUTPUT;

        --INSERT INTO tbl_voucher_detail (  row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM, exchange_rate, actual_amount
        --)
        --VALUES (
        --    @voucher_detail_row_id_cr,
        --    @amount * @exchangeamount,
        --    @crledger,
        --    @vmaster_row_id,
        --    268435634,
        --    @exchangeamount,
        --    @amount
        --);
		INSERT INTO tbl_voucher_detail (  row_id, amount, VOUCHERDETAIL2LEDGERS,
		VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM  
        )  
        VALUES (  
            @voucher_detail_row_id_cr,  
          
            (@amount) * @exchangeamount,  

            @crledger,  
            @vmaster_row_id,  
            268435634
            

        ); 
        EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;            
            
            INSERT INTO [TBL_REFERENCE ](            
                row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail,            
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm  ,party2Buscust ,ledger2referance       
            )            
            VALUES (            
                @refrow_id, @amount, @invNo, @date, @voucher_detail_row_id_cr,           
                @branch, 268435682, 268435634    ,@cust   ,@crledger     
            );  
			if(@discount > 0)
			begin

			set @discountledger=0;
			select @discountledger =ISNULL(DEF_VALUE,0)
			 from TBL_APP_CONFIG_VAR where var_name='LGT_DISCOUNT_LEDGER';
			 if(@discountledger=0)
			 begin
			    THROW 51005, 'LGT_DISCOUNT_LEDGER app var  not found.', 1;

			 end
			 if not exists  (
			 select 1 from TBL_LEDGERS where row_id=@discountledger
			 )
			 begin
			 	THROW 51005, 'LGT_DISCOUNT_LEDGER value not present in ledger master.', 1;

			 end
			 EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_cr OUTPUT;

        INSERT INTO tbl_voucher_detail (  row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER,
		VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id_cr,
            @discount * @exchangeamount,
            @discountledger,
            @vmaster_row_id,
            268435634
        );
		end
   
      
		DECLARE @LedgerId INT, @LedgerAmount FLOAT;

DECLARE debit_cursor CURSOR FOR

SELECT 
    CM.category2ledger,
    SUM(ISNULL(GD.amount,0)) + SUM(ISNULL(GD.discount,0)) AS LedgerAmount
FROM TBL_GRN_DETAIL GD
INNER JOIN tbl_item_purchase IP 
    ON GD.stock_det2item_master = IP.row_id
INNER JOIN tbl_category_master CM 
    ON IP.ITEM_CATEGORY_ID = CM.row_id
WHERE GD.stock_det2stock_head = @stock_row_id
GROUP BY CM.category2ledger;

OPEN debit_cursor;

FETCH NEXT FROM debit_cursor INTO @LedgerId, @LedgerAmount;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @LedgerId)
        THROW 51007, 'Item category ledger not found.', 1;

    EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;

    INSERT INTO tbl_voucher_detail (
        row_id, amount, VOUCHERDETAIL2LEDGERS,
        VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
    )
    VALUES (
        @voucher_detail_row_id_dr,
        @LedgerAmount * @exchangeamount,
        @LedgerId,
        @vmaster_row_id,
        268435687
    );

    FETCH NEXT FROM debit_cursor INTO @LedgerId, @LedgerAmount;
END;

CLOSE debit_cursor;
DEALLOCATE debit_cursor;

   -- chrges posting start

   DECLARE @ChargeLedgerId INT, 
        @ChargeAmount FLOAT;

DECLARE charge_cursor CURSOR FOR

SELECT 
    CH.chrg_expenses2ledger,
    SUM(ISNULL(GC.amount, 0)) AS ChargeAmount
FROM TBL_GRN_CHARGES GC
INNER JOIN TBL_CHRG_HEAD CH 
    ON GC.grn_chrg_hd2chrg_hd = CH.row_id
WHERE 
    GC.grn_chrg_det2grn_head = @stock_row_id
GROUP BY 
    CH.chrg_expenses2ledger
HAVING 
    SUM(ISNULL(GC.amount, 0)) > 0; 

OPEN charge_cursor;

FETCH NEXT FROM charge_cursor INTO @ChargeLedgerId, @ChargeAmount;

WHILE @@FETCH_STATUS = 0
BEGIN
  
    IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @ChargeLedgerId)
        THROW 51008, 'Charge ledger not found.', 1;

  
    EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;

   
    INSERT INTO tbl_voucher_detail (
        row_id, amount, VOUCHERDETAIL2LEDGERS,
        VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
    )
    VALUES (
        @voucher_detail_row_id_dr,
        @ChargeAmount * @exchangeamount,
        @ChargeLedgerId,
        @vmaster_row_id,
        268435687
    );

    FETCH NEXT FROM charge_cursor INTO @ChargeLedgerId, @ChargeAmount;
END;

CLOSE charge_cursor;
DEALLOCATE charge_cursor;


--tax posting

if(@TotalTaxAmount <> 0)
begin
declare @TaxLedger int;
select @TaxLedger=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_TAX_LEDGER_VAL'
if(@TaxLedger=0 or @TaxLedger is null) THROW 51008, 'Tax Ledger not Availlable Configure Into LGT_TAX_LEDGER_VAL App Varaible .', 1;

 
 IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @TaxLedger)
        THROW 51008, 'Tax Ledger not found.', 1;
 EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;

   
    INSERT INTO tbl_voucher_detail (
        row_id, amount, VOUCHERDETAIL2LEDGERS,
        VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM
       
    )
    VALUES (
        @voucher_detail_row_id_dr,
        @TotalTaxAmount * @exchangeamount,
        @TaxLedger,
        @vmaster_row_id,
        268435687
    );
end



-- =========================================================
-- GST / TDS POSTING
-- GST  -> DEBIT
-- TDS  -> CREDIT
-- =========================================================

DECLARE @GSTTDSLedgerId INT,
        @GSTTDSAmount FLOAT,
        @GSTTDSCode VARCHAR(20),
        @GSTTDSAmountType INT;

DECLARE GST_TDS_CURSOR CURSOR LOCAL FAST_FORWARD FOR
SELECT 
    CH.chrg_expenses2ledger,
    X.TaxAmount,
    X.ChrgCode,
    X.AmountType
FROM
(
    SELECT @Igst AS TaxAmount, '@IGS' AS ChrgCode, 268435687 AS AmountType
    WHERE ISNULL(@Igst, 0) <> 0

    UNION ALL

    SELECT @Ugst, '@UGS', 268435687
    WHERE ISNULL(@Ugst, 0) <> 0

    UNION ALL

    SELECT @Cgst, '@CGS', 268435687
    WHERE ISNULL(@Cgst, 0) <> 0

    UNION ALL

    SELECT @Sgst, '@SGS', 268435687
    WHERE ISNULL(@Sgst, 0) <> 0

    UNION ALL

    SELECT @tds, '@TDS', 268435634
    WHERE ISNULL(@tds, 0) <> 0
) X
INNER JOIN TBL_CHRG_HEAD CH
    ON CH.chrg_code = X.ChrgCode;


OPEN GST_TDS_CURSOR;

FETCH NEXT FROM GST_TDS_CURSOR
INTO @GSTTDSLedgerId, @GSTTDSAmount, @GSTTDSCode, @GSTTDSAmountType;


WHILE @@FETCH_STATUS = 0
BEGIN

    -- Ledger must be configured
    IF ISNULL(@GSTTDSLedgerId, 0) = 0
    BEGIN
        THROW 51009,
              'GST/TDS ledger is not configured for charge code.',
              1;
    END;


    -- Ledger must exist
    IF NOT EXISTS
    (
        SELECT 1
        FROM TBL_LEDGERS
        WHERE row_id = @GSTTDSLedgerId
    )
    BEGIN
        THROW 51010,
              'GST/TDS ledger not found in ledger master.',
              1;
    END;


    -- Create voucher detail RowId
    EXEC dbo.sp_CreateRowID
         1,
         134,
         @voucher_detail_row_id_dr OUTPUT;


    -- GST = DEBIT
    -- TDS = CREDIT
    INSERT INTO tbl_voucher_detail
    (
        row_id,
        amount,
        VOUCHERDETAIL2LEDGERS,
        VOUCHERDETAIL2VMASTER,
        VCH_AMT_TYPE2APP_ELM
    )
    VALUES
    (
        @voucher_detail_row_id_dr,
        @GSTTDSAmount * @exchangeamount,
        @GSTTDSLedgerId,
        @vmaster_row_id,
        @GSTTDSAmountType
    );


    FETCH NEXT FROM GST_TDS_CURSOR
    INTO @GSTTDSLedgerId, @GSTTDSAmount, @GSTTDSCode, @GSTTDSAmountType;

END;


CLOSE GST_TDS_CURSOR;
DEALLOCATE GST_TDS_CURSOR;







        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000),
                @ErrorSeverity INT,
                @ErrorState INT;

        SELECT 
            @ErrorMessage = ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO