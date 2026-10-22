if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_generate_doc_SeriesNumber') and type = 'P')
begin
   drop procedure lgt_sp_generate_doc_SeriesNumber;
end

go 
/*

 DECLARE @Series VARCHAR (30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457, @TripCategory = 0, @ComponentName = 'LAR', @GeneratedSeriesNumber = @Series OUTPUT;
SELECT @Series;

DECLARE @Series1 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'LHS', @GeneratedSeriesNumber = @Series1 OUTPUT;
SELECT @Series1;


DECLARE @Series2 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'LR', @GeneratedSeriesNumber = @Series2 OUTPUT;
SELECT @Series2;


DECLARE @Series3 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'INDENT', @GeneratedSeriesNumber = @Series3 OUTPUT;
SELECT @Series3;

DECLARE @Series4 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'TRIP', @GeneratedSeriesNumber = @Series4 OUTPUT;
SELECT @Series4;

DECLARE @Series5 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PO', @GeneratedSeriesNumber = @Series5 OUTPUT;
SELECT @Series5;

DECLARE @Series6 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'GRN', @GeneratedSeriesNumber = @Series6 OUTPUT;
SELECT @Series6;

DECLARE @Series7 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BILL_FWD', @GeneratedSeriesNumber = @Series7 OUTPUT;
SELECT @Series7;

DECLARE @Series8 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODFWD', @GeneratedSeriesNumber = @Series8 OUTPUT;
SELECT @Series8;

DECLARE @Series9 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODSUB', @GeneratedSeriesNumber = @Series9 OUTPUT;
SELECT @Series9;

DECLARE @Series10 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'TYRE', @GeneratedSeriesNumber = @Series10 OUTPUT;
SELECT @Series10;

DECLARE @Series11 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'STOCKTRANSFER', @GeneratedSeriesNumber = @Series11 OUTPUT;
SELECT @Series11;

DECLARE @Series12 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BATTERY', @GeneratedSeriesNumber = @Series12 OUTPUT;
SELECT @Series12;


DECLARE @Series13 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'OTCINWARD', @GeneratedSeriesNumber = @Series13 OUTPUT;
SELECT @Series13;

DECLARE @Series14 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODENTRY', @GeneratedSeriesNumber = @Series14 OUTPUT;
SELECT @Series14;

DECLARE @Series15 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BILLFWD', @GeneratedSeriesNumber = @Series15 OUTPUT;
SELECT @Series15;

DECLARE @Series16 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'ADDITIONALCHARGES', @GeneratedSeriesNumber = @Series16 OUTPUT;
SELECT @Series16;


DECLARE @Series17 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'MATHADI', @GeneratedSeriesNumber = @Series17 OUTPUT;
SELECT @Series17;

DECLARE @Series18 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'REPAIRRECEIVE', @GeneratedSeriesNumber = @Series18 OUTPUT;
SELECT @Series18;

DECLARE @Series11 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'FIRSTMILE', @GeneratedSeriesNumber = @Series11 OUTPUT;
SELECT @Series11;
 */


CREATE PROCEDURE lgt_sp_generate_doc_SeriesNumber  
    @DepartmentRowId INT = NULL,  
    @BranchRowId INT = NULL,
	@State INT = NULL,
	@TripCategory INT = NULL,
    @ComponentName VARCHAR(20),  
    @GeneratedSeriesNumber VARCHAR(30) OUTPUT  
AS  
BEGIN  
    SET NOCOUNT ON;

    DECLARE @Today DATE = GETDATE();  
    DECLARE @StartYear VARCHAR(2);  
    DECLARE @EndYear VARCHAR(2);  
    DECLARE @FinancialYear VARCHAR(4);  
    DECLARE @NextSequence INT;  
    DECLARE @Code VARCHAR(10) = '';  
    
    -- Variables for Dynamic logic
    DECLARE @SchemeType INT; -- 0=Company, 1=Dept, 2=Branch
    DECLARE @TargetTable VARCHAR(100);
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @ParamDefinition NVARCHAR(500);

    -- IDs for filtering
    DECLARE @FilterDeptId INT = NULL;  
    DECLARE @FilterBranchId INT = NULL;
    DECLARE @FilterCompanyId INT = NULL;
	DECLARE @FilterStateId INT = NULL;
	DECLARE @FilterTripId INT = NULL;

    BEGIN TRY  
        -- 1. Determine Scheme Type from Configuration
        SELECT @SchemeType = CAST(def_value AS INT) 
        FROM tbl_app_config_var 
        WHERE var_name = 'LGT_NUM_SCHEME_'+@ComponentName ;

		PRINT 'SchemeType'; PRINT 'LGT_NUM_SCHEME_'+@ComponentName;  PRINT  @SchemeType;
			 
        -- 2. Determine Prefix Code and Filter IDs based on Config
        IF @SchemeType = 0 -- Company
        BEGIN
            SELECT @Code = Company_id FROM TBL_BUS_ACC;
            SET @FilterCompanyId =   (SELECT TOP 1 row_id FROM TBL_BUS_ACC);

			PRINT 'Company'; PRINT  @Code; PRINT @FilterCompanyId;
        END
        ELSE IF @SchemeType = 1 -- Department
        BEGIN
            SELECT @Code = dept_id FROM tbl_bus_dept WHERE row_id = @DepartmentRowId;
            SET @FilterDeptId = @DepartmentRowId;

			PRINT 'Department'; PRINT  @Code; PRINT @FilterDeptId;
        END
        ELSE IF @SchemeType = 2 -- Branch
        BEGIN
            SELECT @Code = branch_id FROM tbl_branch WHERE row_id = @BranchRowId;
            SET @FilterBranchId = @BranchRowId;

			PRINT 'Branch'; PRINT  @Code PRINT @FilterBranchId;
        END
		ELSE IF @SchemeType = 3 -- State
        BEGIN
            SELECT @Code = STATE_ALFA_CODE FROM tbl_state WHERE row_id = @State;
            SET @FilterStateId = @State;

			PRINT 'State'; PRINT  @Code PRINT @FilterStateId;
        END
		ELSE IF @SchemeType = 4 -- trip catagory 
        BEGIN
            SELECT @Code = prefix FROM tbl_trip_category WHERE row_id = @TripCategory;
            SET @FilterTripId = @TripCategory;

			PRINT 'trip catagory '; PRINT  @Code PRINT @FilterTripId;
        END

        IF @Code IS NULL SET @Code = '';
		PRINT 'IS NULL CHECK'; PRINT @Code;

        -- 3. Identify Target Table
        SET @TargetTable =  ('TBL_NUM_SCHEME_'+ @ComponentName);
		PRINT @TargetTable+ ' TARGATED TBL ';

        -- 4. Calculate Financial Year
        IF MONTH(@Today) >= 4  
        BEGIN  
            SET @StartYear = RIGHT(YEAR(@Today), 2);  
            SET @EndYear = RIGHT(YEAR(@Today) + 1, 2);  
        END  
        ELSE  
        BEGIN  
            SET @StartYear = RIGHT(YEAR(@Today) - 1, 2);  
            SET @EndYear = RIGHT(YEAR(@Today), 2);  
        END  
        SET @FinancialYear = @StartYear + @EndYear;  
			print @StartYear;
		print @FinancialYear;
        -- 5. Dynamic SQL for Atomic Update/Insert
        SET @ParamDefinition = N'@NextSeq INT OUTPUT, @CompName VARCHAR(20), @FY VARCHAR(10), @DId INT, @BId INT, @CId INT, @SId INT, @TId INT, @Cde VARCHAR(10)';

        SET @SQL = N'
            BEGIN TRANSACTION;
            IF EXISTS (SELECT 1 FROM ' + QUOTENAME(@TargetTable) + N' WITH (UPDLOCK, HOLDLOCK) 
                       WHERE ComponentName = @CompName 
                       AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                       AND (dept2dept = @DId OR @DId IS NULL)
                       AND (branch2branch = @BId OR @BId IS NULL)
                       AND (Company = @CId OR @CId IS NULL)
                       AND (State2State = @SId OR @SId IS NULL)  
					   AND (Trip2Trip = @TId OR @TId IS NULL))

            BEGIN
                UPDATE ' + QUOTENAME(@TargetTable) + N' 
                SET LastSequence = LastSequence + 1 
                WHERE ComponentName = @CompName 
                AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                AND (dept2dept = @DId OR @DId IS NULL)
                AND (branch2branch = @BId OR @BId IS NULL)
                AND (Company = @CId OR @CId IS NULL)
				AND (State2State = @SId OR @SId IS NULL)
				AND (Trip2Trip = @TId OR @TId IS NULL);

                SELECT @NextSeq = LastSequence FROM ' + QUOTENAME(@TargetTable) + N'
                WHERE ComponentName = @CompName 
                AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                AND (dept2dept = @DId OR @DId IS NULL)
                AND (branch2branch = @BId OR @BId IS NULL)
                AND (Company = @CId OR @CId IS NULL)
				AND (State2State = @SId OR @SId IS NULL)
				AND (Trip2Trip = @TId OR @TId IS NULL);
            END
            ELSE
            BEGIN
                INSERT INTO ' + QUOTENAME(@TargetTable) + N' (dept2dept, branch2branch, Company, State2State,Trip2Trip, ComponentName, DepartmentCode, FinancialYear, LastSequence)
                VALUES (@DId, @BId, @CId, @SId, @TId, @CompName, @Cde, @FY, 1);
                SET @NextSeq = 1;
            END
            COMMIT TRANSACTION;';

			
        EXEC sp_executesql @SQL, @ParamDefinition, 
             @NextSeq = @NextSequence OUTPUT, @CompName = @ComponentName, @FY = @FinancialYear, 
             @DId = @FilterDeptId, @BId = @FilterBranchId, @CId = @FilterCompanyId,@SId = @FilterStateId, @TId= @TripCategory,  @Cde = @Code;

			 PRINT 'SQL'; PRINT  @SQL;
			PRINT 'PARAM DEF'; PRINT @ParamDefinition;

        -- 6. Formatting Output
        IF (UPPER(@ComponentName) = 'INDENT')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'LR')  
            SET @GeneratedSeriesNumber = @Code + @StartYear + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
        ELSE IF (UPPER(@ComponentName) = 'LHS')  
            SET @GeneratedSeriesNumber = 'L' + @Code + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'LAR')  
            SET @GeneratedSeriesNumber = @Code + 'AR' + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'RFQ')  
            SET @GeneratedSeriesNumber = @Code + 'RFQ' + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'TRIP')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'TRIPCLOSING')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'PO')  
            SET @GeneratedSeriesNumber = 'PO'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6); 
		ELSE IF (UPPER(@ComponentName) = 'GRN')  
            SET @GeneratedSeriesNumber = 'GRN'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'BILL_FWD')  
            SET @GeneratedSeriesNumber = 'BILL_FWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
       ELSE IF (UPPER(@ComponentName) = 'JOBCARD')  
            SET @GeneratedSeriesNumber = 'JC'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6); 
		ELSE IF (UPPER(@ComponentName) = 'REQUISITION')  
            SET @GeneratedSeriesNumber = 'REQ'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'AssetAllocation')  
            SET @GeneratedSeriesNumber = 'AS'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODFWD')  
            SET @GeneratedSeriesNumber = 'PODFWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
        ELSE IF (UPPER(@ComponentName) = 'AssetRepair')  
            SET @GeneratedSeriesNumber = 'ASR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
	     ELSE IF (UPPER(@ComponentName) = 'AssetTransfer')  
            SET @GeneratedSeriesNumber = 'ATR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODSUB')  
            SET @GeneratedSeriesNumber = 'PODSUB'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
		ELSE IF (UPPER(@ComponentName) = 'TYRE')  
            SET @GeneratedSeriesNumber = 'TYR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
		ELSE IF (UPPER(@ComponentName) = 'STOCKTRANSFER')  
            SET @GeneratedSeriesNumber = 'ST'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'AssetRepairReceive')  
            SET @GeneratedSeriesNumber = 'ARR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
       	ELSE IF (UPPER(@ComponentName) = 'BATTERY')  
            SET @GeneratedSeriesNumber = 'BTR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'OTCINWARD')  
            SET @GeneratedSeriesNumber = 'OTCI'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODENTRY')  
            SET @GeneratedSeriesNumber = 'PODENT'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'BILLFWD')  
            SET @GeneratedSeriesNumber = 'BILLFWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'ADDITIONALCHARGES')  
            SET @GeneratedSeriesNumber = 'AC'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'MATHADI') 
			SET @GeneratedSeriesNumber = 'MTH' + @Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'REPAIRRECEIVE') 
			SET @GeneratedSeriesNumber = 'RPRCV' + @Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'FIRSTMILE')  
            SET @GeneratedSeriesNumber = 'FM'+@Code + @StartYear+ RIGHT('0000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'TRIPEXPENSE')    
            SET @GeneratedSeriesNumber = 'ED'+@Code + @StartYear+ RIGHT('0000' + CAST(@NextSequence AS VARCHAR), 6);  
    
	   -- Add other formats as needed...

    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
        THROW;  
    END CATCH  
END