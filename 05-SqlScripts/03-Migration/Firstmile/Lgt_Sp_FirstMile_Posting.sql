IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'Lgt_Sp_FirstMile_Posting' 
      AND type = 'P'
)
DROP PROCEDURE Lgt_Sp_FirstMile_Posting;
GO

CREATE PROCEDURE Lgt_Sp_FirstMile_Posting
    @Firstmile_row_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

      
        DECLARE 
            @amount FLOAT = 0,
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
            @branchledgeroAC INT,
            @PayModeType INT,
            @BankLedger INT,
            @BranchRowId INT,

            @vmaster_row_id VARCHAR(20),
            @voucher_detail_row_id INT,
            @refrow_id INT,
            @seriesId VARCHAR(20),
            @branchID NVARCHAR(10),
            @remark NVARCHAR(MAX),
            @voucher_trnas_type INT,
            @TaxLedger INT,

            @acc INT = 268435457,
            @dept INT = 268435502;

       
        SELECT  
            
           -- @amount = ISNULL(grand_total,0),
           
            
            @GRNID = firstmile_no,
            @user = ISNULL(ts_create2user,-1),
            @cust = vendor2bus_Cust,
            @date = tdate
            
        FROM TBL_FIRSTMILE_HEAD
        WHERE row_id = @Firstmile_row_id;
		select @amount=  isnull(amount,0) from TBL_FIRSTMILE_CHARGES where ts_purchase_chrg2ts_head=@Firstmile_row_id;

        IF @amount < 0
            THROW 51001, 'Invalid  Amount.', 1;

        ------------------------------------------------------------
        -- GET VENDOR LEDGER (CR)
        ------------------------------------------------------------
        SELECT @crledger = bus_cust_ledger2ledgers
        FROM tbl_bus_cust
        WHERE row_id = @cust;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)
            THROW 51004, 'Vendor ledger not linked.', 1;

        ------------------------------------------------------------
        -- GET DEBIT LEDGER
        ------------------------------------------------------------
		select @amount=  isnull(amount,0) from TBL_FIRSTMILE_CHARGES where ts_purchase_chrg2ts_head=@Firstmile_row_id;
       declare @FreightLedger int;

	   select @FreightLedger= isnull(chrg_expenses2ledger,0) from TBL_CHRG_HEAD where chrg_code='@FRT'

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @FreightLedger)
            THROW 51007, 'Debit ledger not available.', 1;


        SELECT @year = ROW_ID
        FROM TBL_FIN_YEAR
        WHERE CAST(GETDATE() AS DATE)
        BETWEEN CAST(year1 AS DATE) AND CAST(year2 AS DATE);

        SELECT @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;
        SELECT @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;

        ------------------------------------------------------------
        -- CREATE VMASTER
        ------------------------------------------------------------
        --EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;
IF EXISTS (
    SELECT 1 
    FROM tbl_vmaster 
    WHERE _f_row_id = @Firstmile_row_id 
      AND _f_obj_id = 431
)
BEGIN
    SELECT @vmaster_row_id = row_id
    FROM tbl_vmaster
    WHERE _f_row_id = @Firstmile_row_id 
      AND _f_obj_id = 431
END
ELSE
BEGIN
    EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;
END
        EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC
            'vmaster2branch', @branch, '133',
            '12', '10', '10', @branchID,
            @seriesId OUTPUT;

        SET @remark = 'FirstMile NO.- ' + @GRNID 
                    + ', VENDOR NAME : ' + @custname;
IF  not EXISTS (
    SELECT 1 
    FROM tbl_vmaster 
    WHERE _f_row_id = @Firstmile_row_id 
      AND _f_obj_id = 431
)
BEGIN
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
            @Firstmile_row_id, 431,
            @seriesId
        );
		end
		delete from  [TBL_REFERENCE ] where referenceid=@GRNID
		delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id
        ------------------------------------------------------------
        -- CREDIT VENDOR (FULL AMOUNT)
        ------------------------------------------------------------
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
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
                row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail,            
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm  ,party2Buscust          
            )            
            VALUES (            
                @refrow_id, @amount, @GRNID, @date, @voucher_detail_row_id,           
                @branch, 268435682, 268435634    ,@cust        
            );  
        ------------------------------------------------------------
        -- DEBIT freight (NET AMOUNT)
        ------------------------------------------------------------
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id,
            @amount ,
            @FreightLedger,
            @vmaster_row_id,
            268435687
        );

       

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO