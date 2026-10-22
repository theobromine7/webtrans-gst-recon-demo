IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_account_posting_tyre' 
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_account_posting_tyre;
GO

CREATE PROCEDURE lgt_sp_account_posting_tyre
    @Tyre_row_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

       
        DECLARE 
            @amount FLOAT = 0,
            @homeCurrency INT,
            @TripCurrency INT,
            @exchangeamount FLOAT = 1,
            @tripdate DATETIME,
            @TripNo VARCHAR(100),

            @branch INT,
            @GRNID NVARCHAR(100),
            @user INT,
            @cust INT,
            @custname NVARCHAR(1000),
            @date DATETIME,
            @year INT,

            @crledger INT,
            @drledger INT,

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

            @voucher_trnas_type INT,
            @vch_doc_type INT,

            @acc INT = 268435457,
            @dept INT = 268435502;

        
        SELECT  
            @amount = ISNULL(grand_total,0),
            @TripCurrency = ISNULL(currency2app_list,0),
            @tripdate = invoice_date,
            @TripNo = tyre_inv_number,
            @branch = createdby_branch,
            @GRNID = tyre_inv_number,
            @user = ISNULL(create_user,modify_user),
            @cust = vendor,
            @date = create_date,
            @PayModeType = ISNULL(payment_mode2app_elm,0),
            @BankLedger = tyre2ledgers,
            @BranchRowId = createdby_branch
        FROM TBL_Tyre_Inventory_Head
        WHERE row_id = @Tyre_row_id;
		SELECT * FROM TBL_Tyre_Inventory_Head
        IF @amount <= 0
            THROW 51001, 'Invalid Tyre Amount.', 1;

        IF @TripCurrency IS NULL OR @tripdate IS NULL
            THROW 51002, 'Currency or Tyre Date not found.', 1;

  
        SELECT @homeCurrency = ISNULL(def_value,0)
        FROM TBL_APP_CONFIG_VAR
        WHERE var_name = 'LGT_HOME_CURRENCY';

   
        

       
        SELECT @voucher_trnas_type = row_id
        FROM tbl_app_list_elm
        WHERE elm_ref = 'GRN_PURCHASE_AUTHORISED'
          AND list_elm2app_list = (
                SELECT row_id 
                FROM tbl_app_list 
                WHERE list_ref = 'TRANS_ADV_TYPE'
          );

       --cr 
        SELECT @crledger = bus_cust_ledger2ledgers
        FROM tbl_bus_cust
        WHERE row_id = @cust;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)
            THROW 51004, 'Vendor ledger not linked.', 1;

    
        SELECT @branchledgeroAC = ISNULL(branches2ledgers,0)
        FROM TBL_BRANCH
        WHERE row_id = @BranchRowId;

        IF @branchledgeroAC = 0
            THROW 51005, 'Branch ledger not linked.', 1;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @branchledgeroAC)
            THROW 51006, 'Branch ledger not available.', 1;

    --dr 
        IF @PayModeType = 268435632   -- CASH
            SET @drledger = @branchledgeroAC;
        ELSE
            SET @drledger = @BankLedger;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)
            THROW 51007, 'Debit ledger not available.', 1;

        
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

      
        EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;

        EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC
            'vmaster2branch', @branch, '133',
            '12', '10', '10', @branchID,
            @seriesId OUTPUT;

        SET @remark = 'TYRE NO.- ' + @GRNID 
                    + ', VENDOR NAME : ' + @custname;

        INSERT INTO TBL_VMASTER (
            ROW_ID, CREATE_DATE, VCH_REMARKS, DOC_NUM,
            VCH_DATE, VCH_BELONGS2FIN_YEAR,
            VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,
            VMASTER2BUSDEPT, VMASTER2BRANCH,
            VMASTER2VOUCHERTYPE,
            VCH_STATUS2APP_ELM,
            _F_ROW_ID, _F_OBJ_ID,
            SERIES_ID,
            Trans_type2app_list
        )
        VALUES (
            @vmaster_row_id, @date, @remark, @GRNID,
            @date, @year,
            @user, @acc,
            @dept, @branch,
            268435461,
            268435547,
            @Tyre_row_id, 431,
            @seriesId,
            @voucher_trnas_type
        );

      
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_cr OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id_cr,
            @amount * @exchangeamount,
            @crledger,
            @vmaster_row_id,
            268435634
        );

       EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;            
            
            INSERT INTO [TBL_REFERENCE ](            
                row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail,            
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm  ,party2Buscust          
            )            
            VALUES (            
                @refrow_id, @amount, @GRNID, @date, @voucher_detail_row_id_cr,           
                @branch, 268435682, 268435634    ,@cust        
            );  
   
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id_dr,
            @amount * @exchangeamount,
            @drledger,
            @vmaster_row_id,
            268435687
        );

     
       -- EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;

        --INSERT INTO [TBL_REFERENCE ](
        --    row_id, amount, referenceid, referencedate,
        --    ref_vch_no2voucherdetail,
        --    ref_branch2branch,
        --    ref_type2app_elm,
        --    amt_type2app_elm
        --)
        --VALUES (
        --    @refrow_id, @amount, @GRNID, @date,
        --    @voucher_detail_row_id_cr,
        --    @branch,
        --    268435682,
        --    268435634
        --);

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