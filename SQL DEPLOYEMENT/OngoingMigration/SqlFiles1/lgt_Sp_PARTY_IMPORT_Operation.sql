IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Sp_PARTY_IMPORT_Operation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Sp_PARTY_IMPORT_Operation;
END;
GO
       
CREATE PROCEDURE [dbo].[lgt_Sp_PARTY_IMPORT_Operation]
(
    @jsonData NVARCHAR(MAX) = NULL -- Only keeping the @jsonData parameter
)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Variable Declarations 
    DECLARE @intFlag INT, @totcnt INT, @SuccessMsg VARCHAR(500), @insertStatus INT, @Reason VARCHAR(MAX);
    DECLARE @vCustomer_Type NVARCHAR(100), @nCustomer_Type_Id INT;
    DECLARE @vCustomer_Name NVARCHAR(500), @nCustomer_Id INT;
    DECLARE @vCustomer_Code NVARCHAR(100), @vEmail_Id NVARCHAR(100);
    DECLARE @vPhone NVARCHAR(100), @vPincode NVARCHAR(100);
    DECLARE @vDepartment NVARCHAR(100), @nDept_Id INT;
    DECLARE @vAddress NVARCHAR(MAX), @nAddress_Id INT;
    DECLARE @vArea NVARCHAR(100), @nArea_Id INT, @vRegion NVARCHAR(100), @nRegion_Id INT;
    DECLARE @vCity NVARCHAR(100), @nCity_Id INT;
    DECLARE @vDistrict NVARCHAR(100), @nDistrict_Id INT;
    DECLARE @vState NVARCHAR(100), @nState_Id INT, @nCountry_Id INT, @nCustbelongsbranch_Id INT, @nPartybelongscustomer_Id INT;
    DECLARE @vALLOW_CR NVARCHAR(100), @vIS_CONTRACT NVARCHAR(100);
    DECLARE @vPAN NVARCHAR(100);
    DECLARE @vLEDGER NVARCHAR(100), @nLEDGER_Id INT, @nNo AS INT, @nledgers2maingroup INT;
    DECLARE @vCR_PERIOD NVARCHAR(100), @vCR_AMT NVARCHAR(100), @vGST_NO NVARCHAR(100), @vGST_APPLICABLE NVARCHAR(100), @nBranch_Id INT;

    -- Derived/Defaulted Parameters
    DECLARE @nCreatedBusAccId INT = (SELECT TOP 1 row_id FROM TBL_BUS_ACC);
        
    SELECT TOP 1 @nCountry_Id = row_id FROM TBL_COUNTRY;
        
    IF OBJECT_ID('tempdb..#TBL_DATA') IS NOT NULL
    BEGIN
        DROP TABLE #TBL_DATA;
    END
        
    CREATE TABLE #TBL_DATA
    (
        [Customer_Type] NVARCHAR(100),
        [Customer_Name] NVARCHAR(500),
        [Customer_Code] NVARCHAR(100),
        [Email_Id] NVARCHAR(100),
        [Phone] NVARCHAR(100),
        [Department] NVARCHAR(100),
        [Address] NVARCHAR(MAX),
        [Pincode] NVARCHAR(100),
        [Region] NVARCHAR(100),
        [Area] NVARCHAR(100),
        [City] NVARCHAR(100),
        [District] NVARCHAR(100),
        [State] NVARCHAR(100),
        [iscreditallow] NVARCHAR(100),
        [iscontract] NVARCHAR(100),
        [PAN] NVARCHAR(100),
        [Ledger] NVARCHAR(100),
        [credit_period] NVARCHAR(100),
        [credit_amount] NVARCHAR(100),
        [GST_No] NVARCHAR(100),
        [GST_applicable] NVARCHAR(100),            
        [Reason] NVARCHAR(MAX)
    );
        
    BEGIN TRANSACTION
    BEGIN TRY
        
        IF @jsonData IS NOT NULL AND ISJSON(@jsonData) > 0
        BEGIN
                     
            INSERT INTO #TBL_DATA (
                [Customer_Type], [Customer_Name], [Customer_Code], [Email_Id], [Phone], [Department], [Address], 
                [Pincode], [Region], [Area], [City], [District], [State], [iscreditallow], [iscontract], 
                [PAN], [Ledger], [credit_period], [credit_amount], [GST_No], [GST_applicable]          
            )
            SELECT
                Customer_Type, Customer_Name, Customer_Code, Email_Id, Phone, Department, [Address], 
                Pincode, Region, Area, City, District, [State], iscreditallow, iscontract, 
                PAN, [Ledger], credit_period, credit_amount, GST_No, GST_applicable          
            FROM OPENJSON(@jsonData, '$.INSERT') 
            WITH (
                Customer_Type NVARCHAR(100) '$.CUST_TYPE',
                Customer_Name NVARCHAR(500) '$.CUST_NAME',
                Customer_Code NVARCHAR(100) '$.CUST_CODE',
                Email_Id NVARCHAR(100) '$.EMAIL',
                Phone NVARCHAR(100) '$.PHONE',
                Department NVARCHAR(100) '$.DEPT',
                Address NVARCHAR(MAX) '$.ADDRESS',
                Pincode NVARCHAR(100) '$.PIN',
                Region NVARCHAR(100) '$.REGION',
                Area NVARCHAR(100) '$.AREA',
                City NVARCHAR(100) '$.CITY',
                District NVARCHAR(100) '$.DIST',
                State NVARCHAR(100) '$.STATE',
                iscreditallow NVARCHAR(100) '$.ALLOW_CR',
                iscontract NVARCHAR(100) '$.IS_CONTRACT',
                PAN NVARCHAR(100) '$.PAN',
                Ledger NVARCHAR(100) '$.LEDGER',
                credit_period NVARCHAR(100) '$.CR_PERIOD',
                credit_amount NVARCHAR(100) '$.CR_AMT',
                GST_No NVARCHAR(100) '$.GST_NO',
                GST_applicable NVARCHAR(100) '$.GST_APPLICABLE'             
            ) AS JsonData;
        
            -- Cursor Definition
            DECLARE data_cursor CURSOR FOR
            SELECT
                [Customer_Type], [Customer_Name], [Customer_Code], [Email_Id], [Phone], [Department], [Address], [Pincode], [Region], [Area], [City], [District], [State],
                [iscreditallow], [iscontract], [PAN], [Ledger], [credit_period], [credit_amount], [GST_No], [GST_applicable]          
            FROM #TBL_DATA;
        
            OPEN data_cursor;
            FETCH NEXT FROM data_cursor INTO
                @vCustomer_Type, @vCustomer_Name, @vCustomer_Code, @vEmail_Id, @vPhone, @vDepartment, @vAddress, @vPincode, @vRegion, @vArea, @vCity, @vDistrict, @vState,
                @vALLOW_CR, @vIS_CONTRACT, @vPAN, @vLEDGER, @vCR_PERIOD, @vCR_AMT, @vGST_NO, @vGST_APPLICABLE;
        
            WHILE @@FETCH_STATUS = 0
            BEGIN
                SET @insertStatus = 1;
                SET @Reason = '';     
                
                -- Reset IDs for each record
                SELECT @nCustomer_Type_Id = NULL, @nDept_Id = NULL, @nState_Id = NULL, @nRegion_Id = NULL, @nDistrict_Id = NULL, @nCity_Id = NULL, @nArea_Id = NULL, @nAddress_Id = NULL, @nLEDGER_Id = NULL;

                -- Validation Logic
                IF (ISNULL(@vCustomer_Type, '') = '') 
                BEGIN 
                    SET @Reason = 'Customer Type Is Required...!'; 
                    SET @insertStatus = 0; 
                END
                ELSE 
                BEGIN
                    IF EXISTS (SELECT * FROM tbl_app_list_elm WHERE name = @vCustomer_Type AND list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'ACCOUNT_TYPES'))
                        SELECT TOP 1 @nCustomer_Type_Id = row_id FROM tbl_app_list_elm WHERE name = @vCustomer_Type AND list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'ACCOUNT_TYPES');
                    ELSE 
                    BEGIN 
                        SET @Reason = 'Invalid Customer Type...!'; 
                        SET @insertStatus = 0; 
                    END
                END
                IF (ISNULL(@vCustomer_Name, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Customer Name Is Required...!'; ELSE SET @Reason = 'Customer Name Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vCustomer_Code, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Customer Code Is Required...!'; ELSE SET @Reason = 'Customer Code Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vDepartment, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Department Is Required...!'; ELSE SET @Reason = 'Department Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vAddress, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Address Is Required...!'; ELSE SET @Reason = 'Address Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vPincode, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Pin Code Is Required...!'; ELSE SET @Reason = 'Pin Code Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vRegion, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Region Is Required...!'; ELSE SET @Reason = 'Region Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vArea, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Area Is Required...!'; ELSE SET @Reason = 'Area Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vCity, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>City Is Required...!'; ELSE SET @Reason = 'City Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vDistrict, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>District Is Required...!'; ELSE SET @Reason = 'District Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vState, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>State Is Required...!'; ELSE SET @Reason = 'State Is Required...!'; SET @insertStatus = 0; END
                IF (ISNULL(@vALLOW_CR, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Allow Credit Is Required...!'; ELSE SET @Reason = 'Allow Credit Is Required...!'; SET @insertStatus = 0; END
                ELSE BEGIN BEGIN TRY SELECT @nNo = CAST(@vALLOW_CR AS INT); END TRY BEGIN CATCH IF (LEN(@Reason) > 1) SET @Reason += '<br/>Allow Credit Is Not In Form 0 or 1...!'; ELSE SET @Reason = 'Allow Credit Is Not In Form 0 or 1...!'; SET @insertStatus = 0; END CATCH; END
                IF (ISNULL(@vIS_CONTRACT, '') = '') BEGIN IF (LEN(@Reason) > 1) SET @Reason += '<br/>Is Contract Is Required...!'; ELSE SET @Reason = 'Is Contract Is Required...!'; SET @insertStatus = 0; END
                ELSE BEGIN BEGIN TRY SELECT @nNo = CAST(@vIS_CONTRACT AS INT); END TRY BEGIN CATCH IF (LEN(@Reason) > 1) SET @Reason += '<br/>Is Contract Is Not In Form 0 or 1...!'; ELSE SET @Reason = 'Is Contract Is Not In Form 0 or 1...!'; SET @insertStatus = 0; END CATCH; END
        
                SELECT @nledgers2maingroup = row_id FROM TBL_MAINGROUP
                WHERE groupname = CASE WHEN @vCustomer_Type IN ('Corporate Customer', 'Walk-In Enq.', 'Other Customer') THEN 'Sundry Debtors' WHEN @vCustomer_Type IN ('Vehicle Vendor', 'Octroi Agent', 'Franchise Agent', 'Other Vendor') THEN 'Sundry Creditors' END;
        
                IF (@insertStatus = 0)
                BEGIN
                    -- **SKIP/FAILURE LOGIC:** Validation failed, so we update the temp table and skip the insertion block.
                    UPDATE #TBL_DATA SET Reason = @Reason WHERE [Customer_Code] = @vCustomer_Code;
                END
                ELSE
                BEGIN
                    -- **INSERTION/PRE-INSERTION CHECKS (Executed ONLY if @insertStatus = 1)**
                    
                    -- Check 1: Customer Code Already Exist
                    IF EXISTS (SELECT 1 FROM TBL_BUS_CUST WHERE user_Def_id = @vCustomer_Code)
                    BEGIN
                        SET @Reason = 'Customer Code Already Exist...!';
                        SET @insertStatus = 0;
                    END
                    
                    -- Check 2: GST_NO (billing_party_gst_no) Check
                    IF @insertStatus = 1 AND ISNULL(@vGST_NO, '') <> '' AND EXISTS (SELECT 1 FROM TBL_BUS_CUST WHERE billing_party_gst_no = @vGST_NO)
                    BEGIN
                        IF (LEN(@Reason) > 1) SET @Reason += '<br/>GST Number Already Exists...!'; ELSE SET @Reason = 'GST Number Already Exists...!'; 
                        SET @insertStatus = 0;
                    END

                    -- Check 3: PAN Check
                    IF @insertStatus = 1 AND ISNULL(@vPAN, '') <> '' AND EXISTS (SELECT 1 FROM TBL_BUS_CUST WHERE pan = @vPAN)
                    BEGIN
                        IF (LEN(@Reason) > 1) SET @Reason += '<br/>PAN Number Already Exists...!'; ELSE SET @Reason = 'PAN Number Already Exists...!';
                        SET @insertStatus = 0;
                    END
                    
                    -- Final check before insertion
                    IF (@insertStatus = 0)
                    BEGIN
                        -- **SKIP/FAILURE LOGIC (for Pre-Insertion Checks):** Update the temp table and skip the core insertion logic below.
                        UPDATE #TBL_DATA SET Reason = @Reason WHERE [Customer_Code] = @vCustomer_Code;
                    END
                    ELSE
                    BEGIN
                        -- **CORE INSERTION LOGIC (Executed ONLY if all checks pass)**
                        
                        -- TBL_BUS_DEPT
                        IF NOT EXISTS (SELECT * FROM TBL_BUS_DEPT WHERE name = @vDepartment) 
                        BEGIN 
                            SET @nDept_Id = NEXT VALUE FOR seq_tbl_bus_dept; 
                            INSERT INTO TBL_BUS_DEPT (row_id, name, note, dept_id, belongs2bus_ac) 
                            VALUES (@nDept_Id, @vDepartment, 'Inserted By Party Import', CAST(LEFT(@vDepartment, 5) AS VARCHAR(5)) + RIGHT(CAST(@nDept_Id AS VARCHAR(10)), 5), (SELECT TOP 1 row_id FROM TBL_BUS_ACC)); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT @nDept_Id = row_id FROM TBL_BUS_DEPT WHERE name = @vDepartment; 
                        END
                        
                        -- TBL_STATE
                        IF NOT EXISTS (SELECT * FROM TBL_STATE WHERE state_name = REPLACE(@vState, 'AND', '&')) 
                        BEGIN 
                            SET @nState_Id = NEXT VALUE FOR dbo.seq_TBL_STATE; 
                            INSERT INTO TBL_STATE (row_id, state_name, state2country, lst_lable_name, lst_length, state_code) 
                            VALUES (@nState_Id, @vState, @nCountry_Id, 'Inserted By Party Import', 10, NULL); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT @nState_Id = row_id FROM TBL_STATE WHERE state_name = @vState; 
                        END
                        
                        -- TBL_REGION
                        IF NOT EXISTS (SELECT * FROM TBL_REGION WHERE regionname = @vRegion) 
                        BEGIN 
                            SET @nRegion_Id = NEXT VALUE FOR dbo.seq_TBL_REGION; 
                            INSERT INTO TBL_REGION (row_id, regionname, note) 
                            VALUES (@nRegion_Id, @vRegion, 'Inserted By Party Import'); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT @nRegion_Id = row_id FROM TBL_REGION WHERE regionname = @vRegion; 
                        END
                        
                        -- TBL_DISTRICT
                        IF NOT EXISTS (SELECT * FROM TBL_DISTRICT WHERE district_name = @vDistrict) 
                        BEGIN 
                            SET @nDistrict_Id = NEXT VALUE FOR dbo.seq_TBL_DISTRICT; 
                            INSERT INTO TBL_DISTRICT (row_id, district_name, reserv1, reserv2, reserv3, reserv4, district2state) 
                            VALUES (@nDistrict_Id, @vDistrict, NULL, NULL, NULL, NULL, @nState_Id); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT TOP 1 @nDistrict_Id = row_id FROM TBL_DISTRICT WHERE district_name = @vDistrict; 
                        END
                        
                        -- TBL_CITY
                        IF NOT EXISTS (SELECT * FROM TBL_CITY WHERE city_name = @vCity) 
                        BEGIN 
                            SET @nCity_Id = NEXT VALUE FOR dbo.seq_TBL_CITY; 
                            INSERT INTO tbl_city (row_id, city_name, reserv1, reserv2, reserv3, city2district, city2region) 
                            VALUES (@nCity_Id, @vCity, NULL, NULL, NULL, @nDistrict_Id, @nRegion_Id); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT TOP 1 @nCity_Id = row_id FROM TBL_CITY WHERE city_name = @vCity; 
                        END
                        
                        -- TBL_AREA
                        IF NOT EXISTS (SELECT * FROM TBL_AREA WHERE name = @vArea) 
                        BEGIN 
                            SET @nArea_Id = NEXT VALUE FOR dbo.seq_TBL_AREA; 
                            INSERT INTO TBL_AREA (row_id, name, pincode, note, reserv1, reserv2, area_belongs2district, area_belongs2city, createdate, updatedate, category) 
                            VALUES (@nArea_Id, @vArea, @vPincode, 'Inserted By Party Import', NULL, NULL, @nDistrict_Id, @nCity_Id, GETDATE(), NULL, NULL); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT TOP 1 @nArea_Id = row_id FROM TBL_AREA WHERE name = @vArea; 
                        END
                        
                        -- TBL_ADDRESS
                        IF NOT EXISTS (SELECT * FROM TBL_ADDRESS WHERE line1 = @vAddress) 
                        BEGIN 
                            SET @nAddress_Id = NEXT VALUE FOR dbo.seq_address; 
                            INSERT INTO TBL_ADDRESS (row_id, line1, line2, pincode, address2state, address2country, address2area, address2district, createdate, updatedate, active, address2region,gst_cust_wise) 
                            VALUES (@nAddress_Id, @vAddress, NULL, @vPincode, @nState_Id, @nCountry_Id, @nArea_Id, @nDistrict_Id, GETDATE(), NULL, 268435547, @nRegion_Id,@vGST_NO); 
                        END 
                        ELSE 
                        BEGIN 
                            SELECT TOP 1 @nAddress_Id = row_id FROM TBL_ADDRESS WHERE line1 = @vAddress; 
                        END

                        -- TBL_LEDGERS
                        IF (@vALLOW_CR = '1') 
                        BEGIN 
                            SET @nLEDGER_Id = NEXT VALUE FOR dbo.seq_TBL_LEDGERS; 
                            INSERT INTO TBL_LEDGERS (row_id, sub_name, sub_openbal, billwisebalance, ledgers2maingroup, groupname, obj_status2app_elm, ledger2bus_acc, cost_center_appl) 
                            VALUES (@nLEDGER_Id, CASE WHEN @vLEDGER = '' THEN @vCustomer_Name ELSE @vLEDGER END, 0, 0, @nledgers2maingroup, (SELECT TOP 1 row_id FROM TBL_MAINGROUP WHERE row_id = @nledgers2maingroup), (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ACTIVE'), @nCreatedBusAccId, 0); 
                        END
        
                        SET @nCustomer_Id = NEXT VALUE FOR dbo.seq_bus_cust
                        INSERT INTO tbl_bus_cust (row_id, cust_name, user_Def_id, phone_nos, email_id, bc2primary_addr, bc_billing2address, bc_type2app_elm, bc_status2app_elm, cust_belongs2bus_ac, stax_app_to2app_elm, pan, iscreditallowed, credit_period, credit_amount, billing_party_gst_no, bus_cust_ledger2ledgers, is_contract, createDate)
                        VALUES (@nCustomer_Id, @vCustomer_Name, @vCustomer_Code, @vPhone, @vEmail_Id, @nAddress_Id, @nAddress_Id, @nCustomer_Type_Id, (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ACTIVE' AND list_elm2app_list = (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'OBJECT_STATUS')), @nCreatedBusAccId, (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref = 'BILLING_PARTY' AND list_elm2app_list = (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'TAX_PAYING_PARTY')), @vPAN, @vALLOW_CR, @vCR_PERIOD, @vCR_AMT, @vGST_NO, @nLEDGER_Id, @vIS_CONTRACT, GETDATE());
        
                        DECLARE @nBusCustDeptId INT = 0;
                        SET @nBusCustDeptId = NEXT VALUE FOR seq_bus_cust_dept;

                        INSERT INTO tbl_bus_cust_dept (row_id, party2bus_cust, dept2bus_dept) VALUES (@nBusCustDeptId, @nCustomer_Id, @nDept_Id);
                        UPDATE tbl_address SET address2bus_cust = @nCustomer_Id,gst_cust_wise = @vGST_NO WHERE row_id = @nAddress_Id;
                        UPDATE #TBL_DATA SET Reason = 'Imported Successfully...!' WHERE [Customer_Code] = @vCustomer_Code;
                    END
                END

                FETCH NEXT FROM data_cursor INTO
                    @vCustomer_Type, @vCustomer_Name, @vCustomer_Code, @vEmail_Id, @vPhone, @vDepartment, @vAddress, @vPincode, @vRegion, @vArea, @vCity, @vDistrict, @vState,
                    @vALLOW_CR, @vIS_CONTRACT, @vPAN, @vLEDGER, @vCR_PERIOD, @vCR_AMT, @vGST_NO, @vGST_APPLICABLE;
            END
        
            CLOSE data_cursor;
            DEALLOCATE data_cursor;
        
            SELECT @totcnt = COUNT(*) FROM #TBL_DATA;
            IF (@totcnt > 0)
            BEGIN
                -- This SELECT statement returns the unsuccessful records to the C# code
                SELECT
                    [Reason]
                    , [Customer_Name]
                    , [Customer_Code] 
                FROM #TBL_DATA
                WHERE [Reason] <> 'Imported Successfully...!';
            END;
        END;
    END TRY
    BEGIN CATCH
        -- Check if any transaction is active, and if so, roll it back
        IF XACT_STATE() <> 0 
            ROLLBACK TRANSACTION;
        
        -- Capture error details
        DECLARE @ErrorMessage NVARCHAR(4000), @ErrorSeverity INT, @ErrorState INT, @Errornumber1 INT, @ErrorSP VARCHAR(50), @Errorline INT, @loguserid NVARCHAR(120);
        SELECT
            @ErrorMessage = ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState = ERROR_STATE(),
            @Errornumber1 = ERROR_NUMBER(),
            @ErrorSP = ERROR_PROCEDURE(),
            @Errorline = ERROR_LINE(),
            @loguserid = 11;
            
        --- The original fix remains: using positional INSERT without explicit column names.
        INSERT INTO TBL_ErrorMessage 
        SELECT @Errornumber1, @ErrorSeverity, @ErrorState, @ErrorSP, @ErrorMessage, @Errorline, GETDATE(), @loguserid, '', 46, 'POSTING_OTHER_CHARGES', 'POSTING';
        
        THROW; 
    END CATCH;
        
    -- Commit transaction if everything succeeded
    IF @@TRANCOUNT > 0
        COMMIT TRANSACTION;
END;
GO