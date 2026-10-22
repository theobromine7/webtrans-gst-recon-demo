IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_branch_Import_Operation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_branch_Import_Operation;
END
GO
        
CREATE PROCEDURE lgt_sp_branch_Import_Operation
    @jsonData NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
            
    -- Declare variables
    DECLARE @intFlag INT, @totcnt INT, @SuccessMsg VARCHAR(500), @insertStatus INT, @Reason VARCHAR(MAX);
    DECLARE @vBranchID NVARCHAR(100), @BRANCH_ROW_ID INT;
    DECLARE @vBranchName NVARCHAR(500);
    DECLARE @vBranchType NVARCHAR(100), @nBranchType_Id INT = NULL;
    DECLARE @vControllingBranch NVARCHAR(100), @nControllingBranch_Id INT = NULL;
    DECLARE @vRegion NVARCHAR(100), @nRegion_Id INT = NULL;
    DECLARE @vPrimaryAddress NVARCHAR(MAX), @nPrimaryAddress_Id INT = NULL;
    DECLARE @vBusAccount NVARCHAR(MAX), @nBusAccount_Id INT = NULL;
    -- @nBusinessDept_Id will now hold the row_id from TBL_BUS_DEPT
    DECLARE @vBusinessDept NVARCHAR(MAX), @nBusinessDept_Id INT = NULL; 
    DECLARE @vLinkLedger NVARCHAR(MAX), @nLinkLedger_Id INT = NULL;
    DECLARE @vEmailId NVARCHAR(MAX);
    DECLARE @vBookingPhoneNo NVARCHAR(MAX);
    DECLARE @vDeliveryPhoneNo NVARCHAR(MAX);
    DECLARE @vPIN NVARCHAR(MAX);
    DECLARE @vArea NVARCHAR(100), @nArea_Id INT = NULL;
    DECLARE @vCity NVARCHAR(100), @nCity_Id INT = NULL;
    DECLARE @vDistrict NVARCHAR(100), @nDistrict_Id INT = NULL;
    DECLARE @vState NVARCHAR(100), @nState_Id INT = NULL;
    DECLARE @nCountry_Id INT;
    DECLARE @b_status_id int;


    -- Get the default country ID (Assuming TBL_COUNTRY is populated)
    SELECT TOP 1 @nCountry_Id = row_id FROM TBL_COUNTRY;    

    -- Temporary table to hold imported JSON data
    DECLARE @InsertTemp TABLE (
        Import_Id INT IDENTITY(1,1),
        BranchID NVARCHAR(100) COLLATE DATABASE_DEFAULT,
        BranchName NVARCHAR(100) COLLATE DATABASE_DEFAULT,
        BranchType NVARCHAR(100),
        ControllingBranch NVARCHAR(100) COLLATE DATABASE_DEFAULT,
        Region NVARCHAR(100),
        PrimaryAddress NVARCHAR(MAX),  
        BusAccount NVARCHAR(100),
        BusinessDept NVARCHAR(100),    
        LinkLedger NVARCHAR(100),
        EmailId NVARCHAR(100),
        BookingPhoneNo NVARCHAR(100),
        DeliveryPhoneNo NVARCHAR(100),         
        PIN NVARCHAR(10),
        AREA NVARCHAR(100),
        CITY NVARCHAR(100),
        DIST NVARCHAR(100),
        [STATE] NVARCHAR(100)            
    );

    -- Table to report the final status of each import row
    DECLARE @ImportResult TABLE (
        Import_Id INT,
        BranchID NVARCHAR(100),
        BranchName NVARCHAR(100),
        Status VARCHAR(10), -- 'Success' or 'Failed'
        Reason VARCHAR(MAX)
    );
    
    -- 1. Parse JSON data into the temporary table. (No change here)
    INSERT INTO @InsertTemp (
        BranchID, BranchName, BranchType, ControllingBranch,
        Region, PrimaryAddress, BusAccount, BusinessDept,
        LinkLedger, EmailId, BookingPhoneNo, DeliveryPhoneNo,
        PIN, AREA, CITY, DIST, [STATE]  
    )
    SELECT
        J."Branch ID", J."Branch Name ", J.BranchType, J."Controlling Branch",
        J.Region, J.[ADDRESS], J."Bus Account", J."Business Dept",        
        J."Link Ledger", J."Email Id", J."Booking Phone No.", J."Delivery Phone No.",
        J.PIN, J.AREA, J.CITY, J.DIST, J.[STATE]
    FROM OPENJSON(@jsonData)
    WITH (
        "Branch ID" NVARCHAR(100) '$."Branch ID"',
        "Branch Name " NVARCHAR(100) '$."Branch Name "',
         BranchType NVARCHAR(100) '$.Type',
        "Controlling Branch" NVARCHAR(100) '$."Controlling Branch"',
        Region NVARCHAR(100) '$.Region',
        [ADDRESS] NVARCHAR(MAX) '$.ADDRESS',        
        PIN NVARCHAR(10) '$.PIN',              
        AREA NVARCHAR(100) '$.AREA',          
        CITY NVARCHAR(100) '$.CITY',          
        DIST NVARCHAR(100) '$.DIST',          
        [STATE] NVARCHAR(100) '$.STATE',        
        "Bus Account" NVARCHAR(100) '$."Bus Account"',
        "Business Dept" NVARCHAR(100) '$."Business Dept"',  
        "Link Ledger" NVARCHAR(100) '$."Link Ledger"',
        "Email Id" NVARCHAR(100) '$."Email Id"',
        "Booking Phone No." NVARCHAR(100) '$."Booking Phone No."',
        "Delivery Phone No." NVARCHAR(100) '$."Delivery Phone No."'
    ) J;      
    
    -- 2. Cursor declaration and processing (No change here)
    DECLARE data_cursor CURSOR LOCAL FAST_FORWARD FOR 
        SELECT
            t.Import_Id, t.BranchID, t.BranchName, t.BranchType, t.ControllingBranch, t.Region, t.PrimaryAddress,  
            t.BusAccount, t.BusinessDept, t.LinkLedger, t.EmailId, t.BookingPhoneNo, t.DeliveryPhoneNo,
            t.PIN, t.AREA, t.CITY, t.DIST, t.[STATE]
        FROM @InsertTemp t;
        
    OPEN data_cursor;

    FETCH NEXT FROM data_cursor INTO
        @intFlag, @vBranchID, @vBranchName, @vBranchType, @vControllingBranch, @vRegion, @vPrimaryAddress,
        @vBusAccount, @vBusinessDept, @vLinkLedger, @vEmailId, @vBookingPhoneNo, @vDeliveryPhoneNo,
        @vPIN, @vArea, @vCity, @vDistrict, @vState;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Reset variables for each row
        SET @insertStatus = 1;
        SET @Reason = '';
        SET @nBranchType_Id = NULL;
        SET @nControllingBranch_Id = NULL;
        SET @nRegion_Id = NULL;
        SET @nPrimaryAddress_Id = NULL;
        SET @nBusAccount_Id = NULL;
        SET @nBusinessDept_Id = NULL;
        SET @nLinkLedger_Id = NULL;
        SET @nArea_Id = NULL;
        SET @nCity_Id = NULL;
        SET @nDistrict_Id = NULL;
        SET @nState_Id = NULL;
        
        -------------------------------------------------------------
        -- VALIDATION & ID LOOKUP START (Updated with specific return values)
        -------------------------------------------------------------

        -- Branch ID Existence Check (Updated Reason)
        IF (ISNULL(@vBranchID, '') <> '')
        BEGIN
            IF EXISTS (SELECT 1 FROM TBL_BRANCH WHERE branch_id = @vBranchID)
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Branch ID "' + @vBranchID + '" Already Exists...!';
                SET @insertStatus = 0;
            END
        END
        ELSE
        BEGIN
            IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
            SET @Reason = @Reason + 'Branch ID Cannot be NULL or Empty...!';
            SET @insertStatus = 0;
        END

        -- Branch Name Existence Check (Updated Reason)
        IF (ISNULL(@vBranchName, '') <> '')
        BEGIN
            IF EXISTS (SELECT 1 FROM TBL_BRANCH WHERE branch_name = @vBranchName)
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Branch Name "' + @vBranchName + '" Already Exists...!';
                SET @insertStatus = 0;
            END
        END
        ELSE
        BEGIN
            IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
            SET @Reason = @Reason + 'Branch Name Cannot be NULL or Empty...!';
            SET @insertStatus = 0;
        END

        -- Branch Type Lookup (Updated Reason)
        IF (ISNULL(@vBranchType, '') <> '')
        BEGIN
            SELECT @nBranchType_Id = row_id FROM TBL_APP_LIST_ELM WHERE [NAME] = @vBranchType
            
            IF @nBranchType_Id IS NULL
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Branch Type "' + @vBranchType + '" not Exists...!';
                SET @insertStatus = 0;
            END
        END
        ELSE
        BEGIN
            IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
            SET @Reason = @Reason + 'Branch Type is Missing...!';
            SET @insertStatus = 0;
        END

        -- Controlling Branch Lookup (Updated Reason)
        IF (ISNULL(@vControllingBranch, '') <> '')
        BEGIN
            SELECT @nControllingBranch_Id = row_id FROM tbL_branch WHERE branch_name = @vControllingBranch
            
            IF @nControllingBranch_Id IS NULL
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Controlling Branch "' + @vControllingBranch + '" not Exists...!';
                SET @insertStatus = 0;
            END
        END
        
        -- Business Account Lookup (Updated Reason)
        IF (ISNULL(@vBusAccount, '') <> '')
        BEGIN
            SELECT @nBusAccount_Id = row_id FROM TBL_BUS_ACC WHERE [name] = @vBusAccount
            
            IF @nBusAccount_Id IS NULL
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Business Account "' + @vBusAccount + '" not Exists...!';
                SET @insertStatus = 0;
            END
        END
        
        -- Link Ledger Lookup (Updated Reason)
        IF (ISNULL(@vLinkLedger, '') <> '')
        BEGIN
            SELECT @nLinkLedger_Id = row_id FROM TBL_LEDGERS WHERE sub_name = @vLinkLedger
            
            IF @nLinkLedger_Id IS NULL
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Link Ledger "' + @vLinkLedger + '" not Exists...!';
                SET @insertStatus = 0;
            END
        END

        -- *** Business Department Lookup for M2M (row_id_102) - NEW/MODIFIED LOGIC ***
        IF (ISNULL(@vBusinessDept, '') <> '')
        BEGIN
            -- Lookup row_id from TBL_BUS_DEPT
            SELECT @nBusinessDept_Id = row_id FROM TBL_BUS_DEPT WHERE [name] = @vBusinessDept
            
            IF @nBusinessDept_Id IS NULL
            BEGIN
                IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
                SET @Reason = @Reason + 'Business Department "' + @vBusinessDept + '" not Exites...!';
                SET @insertStatus = 0;
            END
        END
        ELSE
        BEGIN
            IF LEN(ISNULL(@Reason, '')) > 0 SET @Reason = @Reason + ', ';
            SET @Reason = @Reason + 'Business Department is Missing for mapping...!';
            SET @insertStatus = 0;
        END

        -- Region Upsert (No change here)
        IF (ISNULL(@vRegion, '') <> '')
        BEGIN
            SELECT @nRegion_Id = row_id FROM TBL_REGION WHERE regionname = @vRegion;
            IF @nRegion_Id IS NULL
            BEGIN
                SET @nRegion_Id = NEXT VALUE FOR seq_REGION;
                INSERT INTO TBL_REGION (row_id, regionname) VALUES (@nRegion_Id, @vRegion);
            END
        END      
            
        -- State Upsert (No change here)
        IF (ISNULL(@vState, '') <> '') AND @nCountry_Id IS NOT NULL
        BEGIN
            SELECT @nState_Id = row_id FROM TBL_STATE WHERE state_name = @vState;
            IF @nState_Id IS NULL
            BEGIN
                SET @nState_Id = NEXT VALUE FOR seq_state;
                INSERT INTO TBL_STATE (row_id, state_name, state2country) VALUES (@nState_Id, @vState, @nCountry_Id);
            END
        END
            
        -- District Upsert (No change here)
        IF (ISNULL(@vDistrict, '') <> '') AND @nState_Id IS NOT NULL
        BEGIN
            SELECT @nDistrict_Id = row_id FROM TBL_DISTRICT WHERE district_name = @vDistrict AND district2state = @nState_Id;
            IF @nDistrict_Id IS NULL
            BEGIN
                SET @nDistrict_Id = NEXT VALUE FOR seq_DISTRICT;
                INSERT INTO TBL_DISTRICT (row_id, district_name, district2state) VALUES (@nDistrict_Id, @vDistrict, @nState_Id);
            END
        END  
            
        -- City Upsert (No change here)
        IF (ISNULL(@vCity, '') <> '') AND @nDistrict_Id IS NOT NULL AND @nRegion_Id IS NOT NULL
        BEGIN
            SELECT @nCity_Id = row_id FROM TBL_CITY WHERE city_name = @vCity AND city2district = @nDistrict_Id;
            IF @nCity_Id IS NULL
            BEGIN
                SET @nCity_Id = NEXT VALUE FOR seq_city;
                INSERT INTO TBL_CITY (row_id, city_name, city2district, city2region) VALUES (@nCity_Id, @vCity, @nDistrict_Id, @nRegion_Id);
            END
        END  

        -- Area Upsert (No change here)
        IF (ISNULL(@vArea, '') <> '') AND @nCity_Id IS NOT NULL AND @nDistrict_Id IS NOT NULL
        BEGIN
            SELECT @nArea_Id = row_id FROM TBL_AREA WHERE [name] = @vArea;
            IF @nArea_Id IS NULL
            BEGIN
                SET @nArea_Id = NEXT VALUE FOR seq_area;
                INSERT INTO TBL_AREA (row_id, [name], pincode, area_belongs2district, area_belongs2city, createdate)
                VALUES (@nArea_Id, @vArea, @vPIN, @nDistrict_Id, @nCity_Id, GETDATE())
            END
        END      
    
        -- Primary Address Upsert (No change here)
        IF (ISNULL(@vPrimaryAddress, '') <> '') AND @nState_Id IS NOT NULL AND @nArea_Id IS NOT NULL
        BEGIN
            SELECT @nPrimaryAddress_Id = row_id FROM TBL_ADDRESS WHERE line1 = @vPrimaryAddress;
            IF @nPrimaryAddress_Id IS NULL
            BEGIN
                SET @nPrimaryAddress_Id = NEXT VALUE FOR seq_ADDRESS;
                INSERT INTO TBL_ADDRESS (row_id, line1, pincode, address2state, address2country, address2area, address2district, createdate)
                VALUES (@nPrimaryAddress_Id, @vPrimaryAddress, @vPIN, @nState_Id, @nCountry_Id, @nArea_Id, @nDistrict_Id, GETDATE())
            END
        END
        
        -------------------------------------------------------------
        -- FINAL INSERT / REPORTING (Updated with M2M Insert)
        -------------------------------------------------------------
		select @b_status_id = row_id from TBL_APP_LIST_ELM where elm_ref = 'ACTIVE'

        IF @insertStatus = 1
        BEGIN
            -- 1. Get the next row_id for the branch
            SET @BRANCH_ROW_ID = NEXT VALUE FOR dbo.seq_BRANCH;
            
            -- 2. Insert into main branch table
            INSERT INTO tbL_branch (
                row_id, branch_id, branch_name, branch_type2app_elm, rep_branch2branch, branch_region2region, branch_status2app_elm, br_primary_add2address,  
                branch2bus_acc, branches2ledgers, email_id, booking_phone_no, delivery_phone_no, createdate
            )
            VALUES (
                @BRANCH_ROW_ID, @vBranchID, @vBranchName, @nBranchType_Id, @nControllingBranch_Id, @nRegion_Id,@b_status_id, @nPrimaryAddress_Id,           
                @nBusAccount_Id, @nLinkLedger_Id, @vEmailId, @vBookingPhoneNo, @vDeliveryPhoneNo, GETDATE()
            );

         
            IF @nBusinessDept_Id IS NOT NULL  and @BRANCH_ROW_ID IS NOT NULL 
            BEGIN
                INSERT INTO TBL_M2M_M2M_BRNCH2DEPT (row_id_12, row_id_102)
                VALUES (@BRANCH_ROW_ID, @nBusinessDept_Id);
            END

            INSERT INTO @ImportResult (Import_Id, BranchID, BranchName, Status, Reason)
            VALUES (@intFlag, @vBranchID, @vBranchName, 'Success', 'Imported Successfully');
        END
        ELSE
        BEGIN
            INSERT INTO @ImportResult (Import_Id, BranchID, BranchName, Status, Reason)
            VALUES (@intFlag, @vBranchID, @vBranchName, 'Failed', @Reason);
        END
        
        -- FETCH NEXT to advance the cursor (No change here)
        FETCH NEXT FROM data_cursor INTO
            @intFlag, @vBranchID, @vBranchName, @vBranchType, @vControllingBranch, @vRegion, @vPrimaryAddress,
            @vBusAccount, @vBusinessDept, @vLinkLedger, @vEmailId, @vBookingPhoneNo, @vDeliveryPhoneNo,
            @vPIN, @vArea, @vCity, @vDistrict, @vState;

    END -- WHILE @@FETCH_STATUS = 0
    
    -- Clean up cursor (No change here)
    CLOSE data_cursor;
    DEALLOCATE data_cursor;

    -------------------------------------------------------------
    -- FINAL REPORT (Only Failed Records)
    -------------------------------------------------------------
    SELECT
        Reason,	
        BranchID,
        BranchName
    FROM @ImportResult
    WHERE Status = 'Failed' 
    ORDER BY Import_Id;

END;
GO