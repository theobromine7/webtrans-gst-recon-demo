IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'LGT_SP_TYRE_POSTING_AUTHORISED' 
      AND type = 'P'
)
DROP PROCEDURE LGT_SP_TYRE_POSTING_AUTHORISED;
GO

CREATE PROCEDURE LGT_SP_TYRE_POSTING_AUTHORISED
    @Tyre_row_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        ------------------------------------------------------------
        -- DECLARE VARIABLES
        ------------------------------------------------------------
        DECLARE 
            @amount FLOAT = 0,
            @Igst FLOAT = 0,
            @Cgst FLOAT = 0,
            @Sgst FLOAT = 0,
            @Ugst FLOAT = 0,
            @Tds  FLOAT = 0,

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

        ------------------------------------------------------------
        -- GET TYRE DATA
        ------------------------------------------------------------
        SELECT  
            @Igst = ISNULL(igst,0),
            @Cgst = ISNULL(cgst,0),
            @Sgst = ISNULL(sgst,0),
            @Ugst = ISNULL(ugst,0),
            @Tds  = 0,
            @amount = ISNULL(grand_total,0),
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

        IF @amount <= 0
            THROW 51001, 'Invalid Tyre Amount.', 1;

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
        SELECT @branchledgeroAC = ISNULL(branches2ledgers,0)
        FROM TBL_BRANCH
        WHERE row_id = @BranchRowId;

        IF @PayModeType = 268435632
            SET @drledger = @branchledgeroAC;
        ELSE
            SET @drledger = @BankLedger;

        IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)
            THROW 51007, 'Debit ledger not available.', 1;

        ------------------------------------------------------------
        -- FIN YEAR
        ------------------------------------------------------------
        SELECT @year = ROW_ID
        FROM TBL_FIN_YEAR
        WHERE CAST(GETDATE() AS DATE)
        BETWEEN CAST(year1 AS DATE) AND CAST(year2 AS DATE);

        SELECT @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;
        SELECT @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;

        ------------------------------------------------------------
        -- CREATE VMASTER
        ------------------------------------------------------------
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
        -- DEBIT PURCHASE (NET AMOUNT)
        ------------------------------------------------------------
        EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

        INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
        )
        VALUES (
            @voucher_detail_row_id,
            @amount - (@Igst + @Cgst + @Sgst + @Ugst + @Tds),
            @drledger,
            @vmaster_row_id,
            268435687
        );

        ------------------------------------------------------------
        -- TAX POSTING
        ------------------------------------------------------------
        DECLARE @TaxTable TABLE (TaxAmount FLOAT, TaxCode VARCHAR(10));

        INSERT INTO @TaxTable VALUES
        (@Igst, '@IGS'),
        (@Cgst, '@CGS'),
        (@Sgst, '@SGS'),
        (@Ugst, '@UGS'),
        (@Tds,  '@TDS');

        DECLARE @TaxAmount FLOAT, @TaxCode VARCHAR(10);

        DECLARE TaxCursor CURSOR FOR
        SELECT TaxAmount, TaxCode FROM @TaxTable WHERE TaxAmount > 0;

        OPEN TaxCursor;
        FETCH NEXT FROM TaxCursor INTO @TaxAmount, @TaxCode;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @TaxLedger = chrg_expenses2ledger
            FROM TBL_CHRG_HEAD
            WHERE chrg_code = @TaxCode;

            IF @TaxLedger IS NULL
                THROW 51020, 'Charge ledger not mapped.', 1;

            IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @TaxLedger)
                THROW 51021, 'Tax ledger not found.', 1;

            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id OUTPUT;

            INSERT INTO tbl_voucher_detail (
            row_id, amount, VOUCHERDETAIL2LEDGERS,
            VOUCHERDETAIL2VMASTER,
            VCH_AMT_TYPE2APP_ELM
        )
            VALUES (
                @voucher_detail_row_id,
                @TaxAmount,
                @TaxLedger,
                @vmaster_row_id,
                268435687
            );

            FETCH NEXT FROM TaxCursor INTO @TaxAmount, @TaxCode;
        END

        CLOSE TaxCursor;
        DEALLOCATE TaxCursor;

        ------------------------------------------------------------
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO