/* WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - 05 the CN page's functions and SPs, copied verbatim from WEBTRANS_SWAYAMBHUUAT (2026-10-27 19:09),
   where they are tested: legacy-model cancel SP, fixed e-way resolve, manual-CN post-save fix with
   duplicate check, legacy tbl_num_sch LR numbering, GST party search, Open-tab paging. None of these
   exist on production yet. Insert_LR_SP is not touched. Each object keeps its QUOTED_IDENTIFIER / ANSI_NULLS. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.jwf_fn_getAppListElm_Name') is not null drop function dbo.[jwf_fn_getAppListElm_Name];
go
create function jwf_fn_getAppListElm_Name(
   @nfk_value int
)
returns varchar(50)
as
begin
   return (select name from tbl_app_list_elm where row_id = @nfk_value);
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_CRUD_OPERATION_CANCEL_DELETE') is not null drop function dbo.[lgt_sp_CRUD_OPERATION_CANCEL_DELETE];
go
-- Legacy-client version of lgt_sp_CRUD_OPERATION_CANCEL_DELETE.
-- For old JWF client DBs whose LHS/LAR tables use the GDM model (TBL_LAR_DETAILS -> gdm, no
-- lar_details2lhs_head / lar_details2lR_head), e.g. WEBTRANS_A3UAT and WEBTRANS_SWAYAMBHUUAT.
-- The main script does not compile there. This one keeps the same parameters and the same
-- CANCELCN / CANCELINDENT / INITIATE_LHS behaviour; the NG-only LHS cancel and LAR delete
-- operations return status 0 with a message instead. Run lgt_sp_CRUD_OPERATION_CANCEL_DELETE_columns.sql first.
-- Keep CANCELCN / CANCELINDENT in step with lgt_sp_CRUD_OPERATION_CANCEL_DELETE.sql.
CREATE   PROCEDURE lgt_sp_CRUD_OPERATION_CANCEL_DELETE
 @sOpr varchar(100),
 @sDoc int = null,
 @sLoginUser int= null  ,
 @sRemark varchar(max)= null
AS
BEGIN

 SET NOCOUNT ON;
 SET DATEFORMAT dmy;
BEGIN TRANSACTION
BEGIN TRY

 IF(@sOpr in ('CANCEL_LHS','CANCEL_LHS_FREE_LR','DELETE_LAR_ENTRY'))
 BEGIN
   select 0 status, 'This operation is not available for this database (legacy LHS/LAR model)' ReturnMSg;
 END

   IF(@sOpr='INITIATE_LHS')
   BEGIN
     update t
            set   t.lhs_status2app_elm= (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='INITIATED')
          FROM TBL_LHS_HEAD  T   where t.row_id = @sDoc
      SELECT 'LHS Initiated successfully...' ReturnMSg;
   END

   if(@sOpr='CANCELINDENT')
   begin
  -- no indent module on some legacy client DBs (e.g. SWAYAMBHU)
  if object_id('TBL_INDENT_HEAD') is null
    select 0 status, 'Indent is not available for this database' ReturnMSg;
  else
  update Indh set Indh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('CANCELLED')) , indh.Cancel_Remark = @sRemark
  from TBL_INDENT_HEAD Indh
  where Indh.row_id = @sDoc;
   end

    if(@sOpr='CANCELCN')
   begin
  -- Only a CN still in BOOKING can be cancelled; the caller gets status 0 + a reason otherwise.
  UPDATE lrh
  SET lrh.lr_ops_status2app_elm = (SELECT row_id FROM TBL_APP_LIST_ELM WHERE list_elm2app_list=268435461 and elm_ref = 'CANCELLED'), lrh.Cancel_Remark = @sRemark
  FROM TBL_LR_HEAD lrh
  WHERE lrh.row_id = @sDoc
  and lrh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref in ('BOOKING'));

  if @@ROWCOUNT = 1
    select 1 status, 'CN cancelled successfully' ReturnMSg;
  else
    select 0 status, 'Only a CN in Booking status can be cancelled' ReturnMSg;
   end

 END TRY
 BEGIN CATCH
 PRINT ERROR_MESSAGE();
 rollback transaction ;
 DECLARE @ErrorMessage NVARCHAR(4000),@ErrorSeverity INT, @ErrorState INT, @Errornumber1 INT,@ErrorSP varchar(50),@Errorline int,@loguserid nvarchar(120);

 SELECT @ErrorMessage = ERROR_MESSAGE(),@ErrorSeverity = ERROR_SEVERITY(),@ErrorState = ERROR_STATE(),@Errornumber1 =  ERROR_NUMBER() ,@ErrorSP=ERROR_PROCEDURE(),@Errorline=ERROR_LINE(),@loguserid=11;
 INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',121,'GDMLHS','GDMLHS';
 SELECT @ErrorMessage ReturnMSg;
END CATCH
IF @@TRANCOUNT > 0
COMMIT TRANSACTION;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_generate_doc_SeriesNumber') is not null drop function dbo.[lgt_sp_generate_doc_SeriesNumber];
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
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetAreaDetailsByPincode') is not null drop function dbo.[lgt_sp_GetAreaDetailsByPincode];
go
-- lgt_sp_GetAreaDetailsByPincode '248001'
CREATE procedure lgt_sp_GetAreaDetailsByPincode
    @Pincode VARCHAR(10)
as
begin
    select top 1
        area.row_id      as AreaCode,
        area.name       as AreaName,
        city.row_id      as CityCode,
        city.city_name       as CityName,
        district.row_id  as DistrictCode,
        district.district_name   as DistrictName,
        state.row_id     as StateCode,
        state.state_name      as StateName,
        country.row_id  as CountryCode,
        country.country_name   as CountryName
    from TBL_AREA area
    inner join TBL_CITY city on area.area_belongs2city = city.row_id
    inner join TBL_DISTRICT district on city.city2district = district.row_id
    inner join TBL_STATE state on district.district2state = state.row_id
    inner join TBL_COUNTRY country on state.state2country = country.row_id
    where area.pincode = @Pincode
End
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getBranchStateRowId') is not null drop function dbo.[lgt_sp_getBranchStateRowId];
go
CREATE PROCEDURE lgt_sp_getBranchStateRowId
    @nLoginBranchRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 
        u.id AS StateId
    FROM TBL_BRANCH b
    JOIN TBL_ADDRESS a ON b.br_primary_add2address = a.row_id
    JOIN TBL_STATE s ON a.address2state = s.row_id
    JOIN TBL_STATEWISEUSERDATA u ON s.row_id = u.STATEROW_ID
    WHERE b.row_id = @nLoginBranchRowId;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetEwayBillData') is not null drop function dbo.[lgt_sp_GetEwayBillData];
go
CREATE PROCEDURE lgt_sp_GetEwayBillData
    @json NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

---------------------------------------------------------
---- Step 1: Extract Ewaybill header info
----------------------------------------------------------
DECLARE 
    @ewbNo NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.ewbNo'),
    @ewayBillDate DATETIME = TRY_CAST(JSON_VALUE(@json, '$.Ewaybill.ewayBillDate') AS DATETIME),
    @docNo NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.docNo'),
    @docDate DATE = TRY_CAST(JSON_VALUE(@json, '$.Ewaybill.docDate') AS DATE),
    @vehicleType NVARCHAR(10) = JSON_VALUE(@json, '$.Ewaybill.vehicleType'),
    @transporterId NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.transporterId'),
    @transporterName NVARCHAR(200) = JSON_VALUE(@json, '$.Ewaybill.transporterName'),
	@Status NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.status'),
	@InvoicValue float = JSON_VALUE(@json, '$.Ewaybill.totInvValue'),
	@ValidUptoRaw NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.validUpto');


----------------------------------------------------------
---- Step 2: Create temp table for From/To records
----------------------------------------------------------
IF OBJECT_ID('tempdb..#EwayParties') IS NOT NULL DROP TABLE #EwayParties;

CREATE TABLE #EwayParties (
    PartyType NVARCHAR(10),         -- 'From' 
    GSTIN NVARCHAR(20),
    TradeName NVARCHAR(200),
    Addr1 NVARCHAR(200),
    Addr2 NVARCHAR(200),
    Place NVARCHAR(100),
    Pincode NVARCHAR(10),
    StateCode NVARCHAR(10)
);

-- Insert "FROM" record
INSERT INTO #EwayParties (PartyType, GSTIN, TradeName, Addr1, Addr2, Place, Pincode, StateCode)
SELECT 
    'FROM',
    JSON_VALUE(@json, '$.Ewaybill.fromGstin'),
    JSON_VALUE(@json, '$.Ewaybill.fromTrdName'),
    JSON_VALUE(@json, '$.Ewaybill.fromAddr1'),
    JSON_VALUE(@json, '$.Ewaybill.fromAddr2'),
    JSON_VALUE(@json, '$.Ewaybill.fromPlace'),
    JSON_VALUE(@json, '$.Ewaybill.fromPincode'),
    JSON_VALUE(@json, '$.Ewaybill.fromStateCode');

-- Insert "TO" record
INSERT INTO #EwayParties (PartyType, GSTIN, TradeName, Addr1, Addr2, Place, Pincode, StateCode)
SELECT 
    'TO',
    JSON_VALUE(@json, '$.Ewaybill.toGstin'),
    JSON_VALUE(@json, '$.Ewaybill.toTrdName'),
    JSON_VALUE(@json, '$.Ewaybill.toAddr1'),
    JSON_VALUE(@json, '$.Ewaybill.toAddr2'),
    JSON_VALUE(@json, '$.Ewaybill.toPlace'),
    JSON_VALUE(@json, '$.Ewaybill.toPincode'),
    JSON_VALUE(@json, '$.Ewaybill.toStateCode');

PRINT '✅ Parties parsed successfully';



----------------------------------------------------------
---- Step 3: Extract item list
----------------------------------------------------------
IF OBJECT_ID('tempdb..#EwayItem') IS NOT NULL DROP TABLE #EwayItem;
CREATE TABLE #EwayItem (
    itemNo INT,
    productId BIGINT,
    productDesc NVARCHAR(500),
    hsnCode NVARCHAR(50),
    quantity DECIMAL(18,2),
    qtyUnit NVARCHAR(20),
    cgstRate DECIMAL(10,3),
    sgstRate DECIMAL(10,3),
    igstRate DECIMAL(10,3),
    taxableAmount DECIMAL(18,2)
);

INSERT INTO #EwayItem (itemNo, productId, productDesc, hsnCode, quantity, qtyUnit, cgstRate, sgstRate, igstRate, taxableAmount)
SELECT 
    TRY_CAST(JSON_VALUE(value, '$.itemNo') AS INT),
    TRY_CAST(JSON_VALUE(value, '$.productId') AS BIGINT),
    JSON_VALUE(value, '$.productDesc'),
    JSON_VALUE(value, '$.hsnCode'),
    TRY_CAST(JSON_VALUE(value, '$.quantity') AS DECIMAL(18,2)),
    JSON_VALUE(value, '$.qtyUnit'),
    TRY_CAST(JSON_VALUE(value, '$.cgstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.sgstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.igstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.taxableAmount') AS DECIMAL(18,2))
FROM OPENJSON(@json, '$.Ewaybill.itemList');

PRINT '✅ Item list parsed successfully';


----------------------------------------------------------
---- Step 4: Extract vehicle list
----------------------------------------------------------
IF OBJECT_ID('tempdb..#VehicleList') IS NOT NULL DROP TABLE #VehicleList;
CREATE TABLE #VehicleList (
    updMode NVARCHAR(50),
    vehicleNo NVARCHAR(50),
    fromPlace NVARCHAR(100),
    fromState NVARCHAR(10),
    tripshtNo NVARCHAR(50),
    userGSTINTransin NVARCHAR(100),
    enteredDate DATETIME,
    transMode NVARCHAR(10),
    transDocNo NVARCHAR(50),
    transDocDate NVARCHAR(50)
);

INSERT INTO #VehicleList
SELECT 
    JSON_VALUE(value, '$.updMode'),
    JSON_VALUE(value, '$.vehicleNo'),
    JSON_VALUE(value, '$.fromPlace'),
    JSON_VALUE(value, '$.fromState'),
    JSON_VALUE(value, '$.tripshtNo'),
    JSON_VALUE(value, '$.userGSTINTransin'),
    TRY_CAST(JSON_VALUE(value, '$.enteredDate') AS DATETIME),
    JSON_VALUE(value, '$.transMode'),
    JSON_VALUE(value, '$.transDocNo'),
    JSON_VALUE(value, '$.transDocDate')
FROM OPENJSON(@json, '$.Ewaybill.VehiclListDetails');

PRINT '✅ Vehicle list parsed successfully';


----------------------------------------------------------
---- Step 5: Display Results 
print '2';
----------------------------------------------------------
--SELECT 'Header' AS Section, @ewbNo AS EWB_No, @docNo AS Doc_No, @transporterName AS Transporter;
--SELECT * FROM #EwayParties;
--SELECT * FROM #EwayItem;
--SELECT * FROM #VehicleList;
----------------------------------------------------------
 
-- Check if exists in tbl IF NOT THEN INSERT
	print '3'
DECLARE 

-- Consignor Data --
@Consignor_GstIn NVarchar(50) = (SELECT top 1 GSTIN FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Name NVarchar(50) = (SELECT top 1 TradeName FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Address1 NVarchar (MAX) = (SELECT top 1 Addr1 FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Address2 NVarchar (MAX) = (SELECT top 1 Addr2 FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_District NVarchar (MAX) = (SELECT top 1 Place FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_StateCode NVarchar (MAX) = (SELECT top 1 StateCode FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_PinCode NVarchar (MAX) = (SELECT top 1 Pincode FROM #EwayParties WHERE PartyType = 'FROM'),


-- Consignee Data --
@Consignee_GstIn NVarchar(50) = (Select top 1 GSTIN from #EwayParties Where PartyType = 'TO'),
@Consignee_Name NVarchar(50)  = (SELECT top 1 TradeName FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_Address1 NVarchar (MAX) = (SELECT top 1 Addr1 FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_Address2 NVarchar (MAX) = (SELECT top 1 Addr2 FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_District NVarchar (MAX) = (SELECT top 1 Place FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_PinCode NVarchar (MAX) = (SELECT top 1 Pincode FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_StateCode NVarchar (MAX) = (SELECT top 1 StateCode FROM #EwayParties  Where PartyType = 'TO')

print'5'

DECLARE @ValidUpto DATETIME = NULL;

IF ISDATE(@ValidUptoRaw) = 1
BEGIN
    SET @ValidUpto = CONVERT(DATETIME, @ValidUptoRaw, 103);
END
ELSE
BEGIN
    SET @ValidUpto = NULL;
END

IF @ValidUpto IS NOT NULL AND @ewbNo IS NOT NULL
BEGIN
    UPDATE TBL_LR_DETAILS
    SET eway_bill_validupto = @ValidUpto
    WHERE LTRIM(RTRIM(eway_bill_no)) = LTRIM(RTRIM(@ewbNo))
          AND (eway_bill_validupto IS NULL 
               OR eway_bill_validupto <> @ValidUpto);
END

 	declare @ExistConsignor INT = 0 ,  @RowIdConsignor INT = 0;
	
--  Search by GSTIN first
SELECT @ExistConsignor = COUNT(*)
FROM TBL_BUS_CUST
WHERE LTRIM(RTRIM(billing_party_gst_no)) = LTRIM(RTRIM(@Consignor_GstIn));
PRINT 'ExistConsignor Count = ' + CAST(@ExistConsignor AS NVARCHAR(10));

DECLARE @StateRowId BIGINT, @DistrictRowId BIGINT, @AreaRowId BIGINT, @CountryRowId BIGINT, @CityRowId BigInt,
@AreaName NVARCHAR(200);

Declare @Consignor_FullAddress NVarchar(MAX);
SET @Consignor_FullAddress = Concat(Isnull(@Consignor_Address1, ''),
Case When @Consignor_Address2 is not null and @Consignor_Address2 <> '' 
Then ', ' + @Consignor_Address2 Else '' End);
PRINT 'Full Address: ' + ISNULL(@Consignor_FullAddress, 'NULL');

-- ================== AREA LOOKUP ==================
SELECT TOP 1 @AreaRowId = row_id,
@AreaName = name
FROM TBL_AREA 
WHERE LTRIM(RTRIM(name)) = LTRIM(RTRIM(@Consignor_District));
	  PRINT 'AreaRowId (Before Insert) = ' + ISNULL(CAST(@AreaRowId AS NVARCHAR(20)), 'NULL');

-- If Area not found, Insert New Area
IF @AreaRowId IS NULL OR @AreaRowId = 0
BEGIN
    SET @AreaRowId = NEXT VALUE FOR seq_TBL_area;
	PRINT 'Debug: Before inserting into TBL_AREA';
    INSERT INTO TBL_AREA (row_id, name, pincode, createdate) 
    VALUES (@AreaRowId, LTRIM(RTRIM(@Consignor_District)), @Consignor_PinCode, GETDATE());

    -- Fetch the name again after insert
    SET @AreaName = LTRIM(RTRIM(@Consignor_District));
END

 -- Ensure we really have valid area id even after insert
IF @AreaRowId IS NULL OR @AreaRowId = 0
BEGIN
    SELECT TOP 1 
        @AreaRowId = row_id,
        @AreaName = name
    FROM TBL_AREA 
    WHERE REPLACE(REPLACE(LTRIM(RTRIM(name)), ' ', ''), ',', '') =  REPLACE(REPLACE(LTRIM(RTRIM(@Consignor_District)), ' ', ''), ',', '');
END

-- ================== CONSIGNOR EXIST CHECK ==================
IF @ExistConsignor > 0
BEGIN
PRINT 'GSTIN already exists. Fetching existing Consignor RowId...';
   --  GSTIN Found → Get row_id
    SELECT TOP 1 @RowIdConsignor = row_id
    FROM TBL_BUS_CUST
    WHERE LTRIM(RTRIM(billing_party_gst_no)) = LTRIM(RTRIM(@Consignor_GstIn));
	 PRINT 'Existing Consignor RowId = ' + CAST(@RowIdConsignor AS NVARCHAR(20));
END
ELSE
BEGIN
    PRINT 'GSTIN not found. Creating new Consignor...';
	--First get Country row id (Default India)
	SELECT TOP 1 @CountryRowId = row_id FROM TBL_COUNTRY WHERE country_name = 'India';
IF @CountryRowId IS NULL
BEGIN
    SET @CountryRowId = NEXT VALUE FOR seq_country;
    INSERT INTO TBL_COUNTRY (row_id, country_name)
    VALUES (@CountryRowId, 'India');
	PRINT 'Inserted new Country with RowId = ' + CAST(@CountryRowId AS NVARCHAR(20));
END

	--  Find State by state_code
SELECT TOP 1 @StateRowId = row_id
FROM TBL_STATE
WHERE state_code = @Consignor_StateCode;

--  If state not found, insert using state_code (Name can be NULL or code)
IF @StateRowId IS NULL
BEGIN
    SET @StateRowId = NEXT VALUE FOR seq_state;
	PRINT 'Debug: Before inserting into TBL_STATE';
    INSERT INTO TBL_STATE (row_id, state_code, state_name, state2country)
    VALUES (@StateRowId, @Consignor_StateCode, @Consignor_StateCode, @CountryRowId);
	PRINT 'Inserted new State with RowId = ' + CAST(@StateRowId AS NVARCHAR(20));
END

--  District
SELECT TOP 1 @DistrictRowId = row_id FROM TBL_DISTRICT WHERE LTRIM(RTRIM(district_name)) = LTRIM(RTRIM(@Consignor_District));
IF @DistrictRowId IS NULL
BEGIN
    SET @DistrictRowId = NEXT VALUE FOR seq_TBL_District;
	PRINT 'Debug: Before inserting into TBL_DISTRICT';
    INSERT INTO TBL_DISTRICT (row_id, district_name,district2state) VALUES (@DistrictRowId, @Consignor_District,@StateRowId);
	PRINT 'Inserted new District with RowId = ' + CAST(@DistrictRowId AS NVARCHAR(20));
END

--City lookup using the same name as district (since JSON does not send city separately)
SELECT TOP 1 @CityRowId = row_id FROM TBL_CITY WHERE LTRIM(RTRIM(city_name)) = LTRIM(RTRIM(@Consignor_District));
IF @CityRowId IS NULL
BEGIN
    SET @CityRowId = NEXT VALUE FOR seq_TBL_CITY;
	PRINT 'Debug: Before inserting into TBL_CITY';
    INSERT INTO TBL_CITY (row_id, city_name, city2district,pincode)
    VALUES (@CityRowId, @Consignor_District, @DistrictRowId, @Consignor_PinCode);
	PRINT 'Inserted new City with RowId = ' + CAST(@CityRowId AS NVARCHAR(20));
END

    -- Now create Consignor
    DECLARE @NewConsignorRowId INT;
    SELECT @NewConsignorRowId = NEXT VALUE FOR seq_bus_cust;
	 PRINT 'Creating new Consignor RowId = ' + CAST(@NewConsignorRowId AS NVARCHAR(20));

	-- Insert into tbl_address (Check if exists)

DECLARE @AddressRowId BIGINT;
SELECT TOP 1 @AddressRowId = row_id
FROM tbl_address
WHERE 
    LTRIM(RTRIM(line1)) = LTRIM(RTRIM(@Consignor_Address1))
    AND ISNULL(LTRIM(RTRIM(line2)), '') = ISNULL(LTRIM(RTRIM(@Consignor_Address2)), '')
    AND pincode = @Consignor_PinCode
    AND address2state = @StateRowId
    AND address2district = @DistrictRowId
    AND address2area = @AreaRowId
    AND address2country = @CountryRowId
	And party2bus_cust = @NewConsignorRowId;

	PRINT 'AddressRowId (Before Insert) = ' + ISNULL(CAST(@AddressRowId AS NVARCHAR(20)), 'NULL');

	-- Not Found, Insert New Address 

	IF @AddressRowId IS NULL
    BEGIN
        SET @AddressRowId = NEXT VALUE FOR seq_address;  
        PRINT 'Debug: Inserting new Address';
        INSERT INTO TBL_ADDRESS
        (
            row_id, line1, line2, pincode, address2state, address2country,
            address2district, address2area, party2bus_cust
        )
        VALUES
        (
            @AddressRowId, @Consignor_Address1, @Consignor_Address2,
            @Consignor_PinCode, @StateRowId, @CountryRowId,
            @DistrictRowId, @AreaRowId, @NewConsignorRowId
        );
		PRINT 'Inserted new Address with RowId = ' + CAST(@AddressRowId AS NVARCHAR(20));
    END

	-- Assign correct Consignor ID
    SET @RowIdConsignor = @NewConsignorRowId;
	PRINT 'Debug: Before inserting into TBL_BUS_CUST';

	INSERT INTO TBL_BUS_CUST
    (
        row_id, cust_name, bc2primary_addr, [createdate ], billing_party_gst_no,bc_status2app_elm,bc_type2app_elm
    )
    VALUES
    (
        @NewConsignorRowId, @Consignor_Name, @AddressRowId,GETDATE(),@Consignor_GstIn,268435547,268435516
    );
	 PRINT 'Inserted new Consignor (' + @Consignor_Name + ') with RowId = ' + CAST(@NewConsignorRowId AS NVARCHAR(20));
	End;

PRINT 'DEBUG - @Consignor_FullAddress = ' + ISNULL(@Consignor_FullAddress, 'NULL');


-- For the Active Drop Down Starts --
DECLARE @StatusCode NVARCHAR(50) = @Status,  
        @StatusRowId INT = NULL;

SELECT TOP 1 @StatusRowId = row_id
FROM TBL_APP_LIST_ELM
WHERE elm_ref = @StatusCode
   OR name = @StatusCode;
   
IF @StatusRowId IS NULL
BEGIN
    SELECT @StatusRowId = row_id
    FROM TBL_APP_LIST_ELM
    WHERE name = 'Active'; 
END
 
	-- FINAL CONSIGNOR MAPPING FOR CN PAGE -- 
DECLARE @ConsignorCode INT;
IF @ExistConsignor > 0
    SET @ConsignorCode = @RowIdConsignor;   -- existing
ELSE
    SET @ConsignorCode = @NewConsignorRowId; -- inserted

IF @ConsignorCode IS NULL
    SET @ConsignorCode = 0;
	PRINT 'Final ConsignorCode = ' + CAST(@ConsignorCode AS NVARCHAR(20));

	DECLARE @ConsignorNameText NVARCHAR(200) = '';

SELECT TOP 1 @ConsignorNameText = cust_name
FROM TBL_BUS_CUST
WHERE row_id = @ConsignorCode;
PRINT 'Consignor Name Text = ' + ISNULL(@ConsignorNameText, 'NULL');
	-- CONSIGNOR data processing endq


	--  CONSIGNEE data processing start 
	DECLARE @ExistConsignee INT = 0, @RowIdConsignee INT = 0

	PRINT 'DEBUG @Consignee_GstIn = ' + ISNULL(@Consignee_GstIn, 'NULL');

-- Search Consignee by GSTIN
SELECT @ExistConsignee = COUNT(*)
FROM TBL_BUS_CUST
WHERE billing_party_gst_no = @Consignee_GstIn;
PRINT 'ExistConsignee Count = ' + CAST(@ExistConsignee AS NVARCHAR(10));

 DECLARE 
    @StateRowIdConsignee BIGINT,
    @DistrictRowIdConsignee BIGINT,
    @AreaRowIdConsignee BIGINT,
    @CountryRowIdConsignee BIGINT,
    @CityRowIdConsignee BIGINT;

	  DECLARE @Consignee_FullAddress NVARCHAR(MAX);
    SET @Consignee_FullAddress = CONCAT(
    ISNULL(@Consignee_Address1, ''),
    CASE WHEN @Consignee_Address2 IS NOT NULL AND @Consignee_Address2 <> '' THEN ', ' + @Consignee_Address2 ELSE '' END
     );
	 PRINT 'Full Address: ' + ISNULL(@Consignee_FullAddress, 'NULL');

	--  Area -- 
SELECT TOP 1 @AreaRowIdConsignee = row_id
FROM TBL_AREA
WHERE LTRIM(RTRIM(name)) = LTRIM(RTRIM(@Consignee_District));
PRINT 'AreaRowId (Before Insert) = ' + ISNULL(CAST(@AreaRowIdConsignee AS NVARCHAR(20)), 'NULL');

IF @AreaRowIdConsignee IS NULL
BEGIN
    PRINT 'DEBUG: Consignee Address Length Check';
    SELECT LEN(@Consignee_District) AS [Length], @Consignee_District AS [Value];

    SET @AreaRowIdConsignee = NEXT VALUE FOR seq_TBL_area;
	 PRINT 'DEBUG: Before inserting into TBL_AREA (Consignee)';
    INSERT INTO TBL_AREA (row_id, name, pincode, createdate)
    VALUES (@AreaRowIdConsignee, @Consignee_District, @Consignee_PinCode, GETDATE());
END;


IF @ExistConsignee > 0
BEGIN
PRINT 'GSTIN already exists. Fetching existing Consignee RowId...';
    -- GSTIN Found → Get Row_ID
    SELECT TOP 1 @RowIdConsignee = row_id
    FROM TBL_BUS_CUST
    WHERE billing_party_gst_no = @Consignee_GstIn;
	 PRINT 'Existing Consignee RowId = ' + CAST(@RowIdConsignee AS NVARCHAR(20));
END
Else
BEGIN
   --  GSTIN not found → Insert new Consignee
PRINT 'GSTIN not found. Creating new Consignee...';

 --First get Country row id (Default India)
	SELECT TOP 1 @CountryRowIdConsignee = row_id FROM TBL_COUNTRY WHERE country_name = 'India';
IF @CountryRowIdConsignee IS NULL
BEGIN
    SET @CountryRowIdConsignee = NEXT VALUE FOR seq_country;
    INSERT INTO TBL_COUNTRY (row_id, country_name) VALUES (@CountryRowIdConsignee, 'India');
END;

--  Find State by state_code
SELECT TOP 1 @StateRowIdConsignee = row_id
FROM TBL_STATE
WHERE state_code = @Consignee_StateCode;

--  If state not found, insert using state_code (Name can be NULL or code)
IF @StateRowIdConsignee IS NULL
BEGIN
    SET @StateRowIdConsignee = NEXT VALUE FOR seq_state;
	PRINT 'DEBUG: Before inserting into TBL_STATE (Consignee)';
    INSERT INTO TBL_STATE (row_id, state_code, state_name, state2country)
    VALUES (@StateRowIdConsignee, @Consignee_StateCode, @Consignee_StateCode, @CountryRowIdConsignee);
END;

--  District
SELECT TOP 1 @DistrictRowIdConsignee = row_id
FROM TBL_DISTRICT
WHERE LTRIM(RTRIM(district_name)) = LTRIM(RTRIM(@Consignee_District));

IF @DistrictRowIdConsignee IS NULL
BEGIN
    SET @DistrictRowIdConsignee = NEXT VALUE FOR seq_TBL_District;
	PRINT 'DEBUG: Before inserting into TBL_DISTRICT (Consignee)';
    INSERT INTO TBL_DISTRICT (row_id, district_name, district2state)
    VALUES (@DistrictRowIdConsignee, @Consignee_District, @StateRowIdConsignee);
END;

--City lookup using the same name as district (since JSON does not send city separately)
SELECT TOP 1 @CityRowIdConsignee = row_id
FROM TBL_CITY
WHERE LTRIM(RTRIM(city_name)) = LTRIM(RTRIM(@Consignee_District));

IF @CityRowIdConsignee IS NULL
BEGIN
    SET @CityRowIdConsignee = NEXT VALUE FOR seq_TBL_CITY;
	PRINT 'DEBUG: Before inserting into TBL_CITY (Consignee)';
    INSERT INTO TBL_CITY (row_id, city_name, city2district, pincode)
    VALUES (@CityRowIdConsignee, @Consignee_District, @DistrictRowIdConsignee, @Consignee_PinCode);
END;

DECLARE @NewConsigneeRowId INT;
SELECT @NewConsigneeRowId = NEXT VALUE FOR seq_bus_cust;
PRINT 'Creating new Consignee RowId = ' + CAST(@NewConsigneeRowId AS NVARCHAR(20));

 -- Insert into tbl_address (Check if exists)
DECLARE @AddressRowIdConsignee BIGINT;
SELECT TOP 1 @AddressRowIdConsignee = row_id
FROM tbl_address
WHERE LTRIM(RTRIM(line1)) = LTRIM(RTRIM(@Consignee_Address1))
  AND ISNULL(LTRIM(RTRIM(line2)), '') = ISNULL(LTRIM(RTRIM(@Consignee_Address2)), '')
  AND pincode = @Consignee_PinCode
  AND address2state = @StateRowIdConsignee
  AND address2district = @DistrictRowIdConsignee
  AND address2area = @AreaRowIdConsignee
  And party2bus_cust = @NewConsigneeRowId
  AND address2country = @CountryRowIdConsignee;
  PRINT 'AddressRowId (Before Insert) = ' + ISNULL(CAST(@AddressRowIdConsignee AS NVARCHAR(20)), 'NULL');
	-- Not Found, Insert New Address

	IF @AddressRowIdConsignee IS NULL
BEGIN
    SET @AddressRowIdConsignee = NEXT VALUE FOR seq_address;
	 PRINT 'DEBUG: Before inserting into TBL_ADDRESS (Consignee)';
    INSERT INTO TBL_ADDRESS
      (row_id, line1, line2, pincode, address2state, address2country, address2district, address2area,party2bus_cust)
    VALUES
      (@AddressRowIdConsignee, @Consignee_Address1, @Consignee_Address2, @Consignee_PinCode,
       @StateRowIdConsignee, @CountryRowIdConsignee, @DistrictRowIdConsignee, @AreaRowIdConsignee,@NewConsigneeRowId);
	   PRINT 'Inserted new Address with RowId = ' + CAST(@AddressRowIdConsignee AS NVARCHAR(20));
END;

SET @RowIdConsignee = @NewConsigneeRowId;

-- Insert into TBL_BUS_CUST
PRINT 'DEBUG: Before inserting into TBL_BUS_CUST (Consignee)';
INSERT INTO TBL_BUS_CUST (row_id, cust_name, bc2primary_addr, [createdate ], billing_party_gst_no, bc_type2app_elm,bc_status2app_elm)
VALUES (@NewConsigneeRowId, @Consignee_Name, @AddressRowIdConsignee, GETDATE(), @Consignee_GstIn,268435516,268435547);
PRINT 'Inserted new Consignee (' + @Consignee_Name + ') with RowId = ' + CAST(@NewConsigneeRowId AS NVARCHAR(20));

End;
	-- FINAL CONSIGNEE MAPPING FOR CN PAGE

DECLARE @ConsigneeCode INT;

IF @ExistConsignee > 0
    SET @ConsigneeCode = @RowIdConsignee;
ELSE
    SET @ConsigneeCode = @NewConsigneeRowId;

  IF @ConsigneeCode IS NULL
    SET @ConsigneeCode = 0;

	--  Fetch Consignee Name for UI Combo-box binding
DECLARE @ConsigneeNameText NVARCHAR(200) = '';

SELECT TOP 1 @ConsigneeNameText = cust_name
FROM TBL_BUS_CUST
WHERE row_id = @ConsigneeCode;

DECLARE @FromLocation BIGINT = 0,
        @FromLocationText NVARCHAR(500) = '',
        @ToLocation BIGINT = 0,
        @ToLocationText NVARCHAR(500) = '';

		-- Map Area for Consignor (FROM Location) --
IF @AreaRowId IS NOT NULL AND @AreaRowId > 0
BEGIN
    SET @FromLocation = @AreaRowId;
	SET @FromLocationText = ISNULL(@AreaName, '');
    --SELECT TOP 1 @FromLocationText = name
    --FROM TBL_AREA
    --WHERE row_id = @AreaRowId;
END
ELSE
BEGIN
    SET @FromLocation = 0;
    SET @FromLocationText = '';
END
--  Map Area for Consignee (TO Location)
IF @AreaRowIdConsignee IS NOT NULL AND @AreaRowIdConsignee > 0
BEGIN
    SET @ToLocation = @AreaRowIdConsignee;

    SELECT TOP 1 @ToLocationText = name
    FROM TBL_AREA
    WHERE row_id = @AreaRowIdConsignee;
END
    
	-- CONSIGNEE data processing end -- 
	  --Create detail temp table (drop if exists)--
IF OBJECT_ID('tempdb..#ConsignmentDetail') IS NOT NULL DROP TABLE #ConsignmentDetail;

CREATE TABLE #ConsignmentDetail (
    RowId BIGINT IDENTITY(1,1) PRIMARY KEY,
    PartDsc NVARCHAR(500),
    PartQty DECIMAL(18,2),
    Invoice_No NVARCHAR(500) NULL,
    Invoice_Value DECIMAL(18,2) NULL --,
	--PackingType_Code NVARCHAR(500),
	--PackingType_Text NVARCHAR(500)
);

-- convert invoice docNo to INT if possible
DECLARE @InvoiceNo NVARCHAR(50) = @docNo;
DECLARE @InvoiceValue DECIMAL(18,2) = TRY_CAST(@InvoicValue AS DECIMAL(18,2));

-- Insert items from #EwayItem into #ConsignmentDetail
INSERT INTO #ConsignmentDetail (PartDsc, PartQty, Invoice_No, Invoice_Value )--,PackingType_Code,PackingType_Text)
SELECT
    productDesc AS ItemDescription,
    ISNULL(quantity, 0) AS Pieces,
    @InvoiceNo AS InvoiceNo,
    ISNULL(taxableAmount, 0) AS InvoiceAmount --,
	--@PackingType_Code as PackingType_Code ,
	--@PackingType_Text as PackingType_Text
FROM #EwayItem;


SELECT 
	@ewbNo as eway_bill_no,
    ISNULL(@ConsignorCode, 0) AS Consignor_Code,
    ISNULL(@ConsignorNameText, '') AS Consignor_Text,
	Isnull(@Consignor_GstIn, '') As ConsignorGstNo,
    ISNULL(@FromLocation, 0) AS CollectionArea_Code,        
    ISNULL(@FromLocationText, '') AS CollectionArea_Text, 
    @Consignor_FullAddress AS Consignor_Address,
    @Consignee_FullAddress AS Consignee_Address,
    ISNULL(@ConsigneeCode, 0) AS Consignee_Code,
    ISNULL(@ConsigneeNameText, '') AS Consignee_Text,
	Isnull(@Consignee_GstIn, '') As ConsigneeGstNo,
    ISNULL(@ToLocation, 0) AS DeliveryArea_Code,            
    ISNULL(@ToLocationText, '') AS DeliveryArea_Text;


-- optional debug line
PRINT 'CN Details data';

SELECT
    RowId,
	@ewbNo as eway_bill_no,
	@ValidUpto as eway_bill_validupto,
    ISNULL(PartDsc, '') AS item_desc,
    ISNULL(PartQty, 0) AS pieces,
    ISNULL(Invoice_No, 0) AS invoice_no,
   CAST(ISNULL(Invoice_Value, 0) AS FLOAT) AS invoice_amt,
   '268435560' as PackingType_Code,
   'Boxes' as PackingType_Text
FROM #ConsignmentDetail;

PRINT 'Detail lines prepared';

END;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getLrEntityGraph') is not null drop function dbo.[lgt_sp_getLrEntityGraph];
go
-- lgt_sp_getLrEntityGraph 2093936785
CREATE procedure [dbo].[lgt_sp_getLrEntityGraph](                                
 @nEntityRowId int = null                              
)                                
as                                
begin try            
        
     declare @sEntityId varchar(100) = null,                                
 @nLoginBranchRowId int = null,                                
 @nLoginBusAccRowId int = null,                                
 @sLoginUserId varchar(50) = 'RCPL'          
                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                
                                 
 declare @lIsLrEntryEditable bit = 0, @IsSuperUser bit = 0, @lIsLrOpsStatusBooking bit = 0;                                 
 declare @nLrPrintedCount int = 0, @lIsDoublePrintPrevented bit = 0,  @lIsLrEntryPrintable bit = 0;                                 
 declare @nBookingStatusRowId int = (select row_id from tbl_app_list_elm with(nolock) where elm_ref = 'BOOKING');                                
 declare @nBookingProcessRowId int = (                                
   select b.row_id                                
   from tbl_app_list_elm b with(nolock), tbl_app_list a  with(nolock)                               
   where b.list_elm2app_list = a.row_id                                
   and   a.list_ref = 'LR_BUSINESS_PROCESS'                                
   and   b.elm_ref = 'BOOKING_BP'                                
  );                                   
                                 
 declare @dChallanAmount float = null, @IsChallanPrepared bit = 0, @IsGdmPrepared bit = 0;                                
                                 
 declare @IsWalkinConsignor bit = 0, @IsWalkinConsignee bit = 0, @sWalkinConsignor varchar(100) = null, @sWalkinConsignee varchar(100) = null;                                
 declare @sWalkinConsignorPincode varchar(6) = '', @sWalkinConsigneePincode varchar(6) = '';                                
                               
 declare @sPrintUrl varchar(100)='';                              
 select @sPrintUrl= def_value from [dbo].[TBL_APP_CONFIG_VAR] with(nolock) where var_name ='JWF_LR_PRINT_URL'                              
                               
 set @nEntityRowId = isNull(@nEntityRowId, 0);                                
 set @sEntityId = isNull(@sEntityId, '');                                
                                 
 --/* Check values of both parameters before continue */                                
 --if (@nEntityRowId < 1) and (len(@sEntityId) < 4) goto Normal_Or_Error_Exit;                                 
 --if (@nEntityRowId < 1) and (len(@sEntityId) > 4) select @nEntityRowId = row_id from tbl_lr_head where lr_id = @sEntityId;                              
                                 
 --/* Either header row id sent by caller or got it proper from LR id, then control will fall down to normal execution */                                
 --  if @nEntityRowId < 1 goto Normal_Or_Error_Exit;                                
                                 
  if (@nLoginBusAccRowId is null)                                
   select top 1 @nLoginBusAccRowId = row_id from tbl_bus_acc with(nolock) order by row_id;                                
                                
/* Pradeeep 28/02/2018 If GC Entry has cancelled status it is read only any way */                                    
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_ops_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'CANCELLED' , 'DELIVERED' )                            
 ) begin                                    
  set @lIsLrEntryEditable = 0;                                   
 -- goto Fetch_LR_Entry;                
 end
 else begin  set @lIsLrEntryEditable = 1; end
 print '@IsChallanPrepared';
 print @IsChallanPrepared;
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_billing_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'BILL_CLOSED' )                            
 ) begin                                    
  set @IsChallanPrepared = 1;                                   
  goto Fetch_LR_Entry;                
 end; 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                            
 /* Get GC editable parameter values (ChallanAmount, IsChallanPrepared, IsGdmPrepared, IsSuperUser) */                                
 select @dChallanAmount = sum(c.total_amount)                                
 from tbl_lr_head a with(nolock), tbl_lr_charges b with(nolock), tbl_challen_head c  with(nolock)                               
 where b.lr_chrg_item2lr_head = a.row_id                                
 and   isnull(b.lr_chrg_challan2challen,0) = c.row_id                                
 and   a.row_id = @nEntityRowId;                                
                                
 set @dChallanAmount = isNull(@dChallanAmount, -1);                                 
                                
 select @IsChallanPrepared = case                                 
  when (@dChallanAmount < 0) then 0                                
  else 1                                
 end;                                 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                             
 select @IsGdmPrepared = COUNT(*)                                
 from tbl_lr_head a with(nolock) join  tbl_lhs_det c  with(nolock)                               
 on   c.row_id2lr_head = a.row_id                                
 where   a.row_id = @nEntityRowId;                                
                                
 --/* Value of access class must be found and should be 0 - else (a) found with 1 and (b) not found = means not super user */                                
 --select @IsSuperUser = (                                
 -- select cast(b.def_value as int)                                
 -- from tbl_app_config_var a with(nolock), tbl_config_var_access_cls b with(nolock), tbl_access_class c  with(nolock)                               
 -- where b.shared_var2app_cfg_var = a.row_id                                
 -- and   b.shared2access_cls = c.row_id                                
 -- and   c.row_id = (select user2access_cls from tbl_user where upper(login_id) = upper(@sLoginUserId))                                
 -- and   upper(a.var_name) = 'LOCK_EDIT_AFTER_PRINT'                                
 -- );                                 
 --set @IsSuperUser = isNull(@IsSuperUser, 1);                                   
                                 
 --select @IsSuperUser = case                                
 -- when @IsSuperUser = 0 then 1                                
 -- when @IsSuperUser = 1 then 0                                
 --end;                                  
       print 'challan amount  ' + cast(@dChallanAmount as varchar)                          
 /* Codition 01 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 if (@dChallanAmount > 0) goto Fetch_LR_Entry;                                 
                                 
 /* Codition 02 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 --select @lIsLrEntryEditable = (                                
 -- select                                 
 --  case                                 
 --   when @dChallanAmount > 0 then 0                                
 --   when @dChallanAmount <= 0 then 1                                
 --  end                                
 --);                                  
 --if (@lIsLrEntryEditable < 1) 
 goto Fetch_LR_Entry;                                
                                 
                           
                                
 /* Codition 04 - Decision reached eiather of Gdm and challan prepared and not super user LR not editable */                                
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser < 1) begin                                
 -- set @lIsLrEntryEditable = 0;                                
 -- goto Fetch_LR_Entry;                                
 --end;                                
   /* Codition 03 - Decision reached as Gdm and challan both not prepared LR editable (for any user) */                                
 --if ( (@IsGdmPrepared < 1) and (@IsChallanPrepared < 1) ) begin                                
 --if ((@IsChallanPrepared < 1) ) begin                                
 -- set @lIsLrEntryEditable = 1;                                
 -- goto Fetch_LR_Entry;                                
 --end;               
                               
 /* Codition 05 - Decision reached eiather of Gdm and challan prepared and super user LR editable */              
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser > 0) set @lIsLrEntryEditable = 1;                                  
                                  
Fetch_LR_Entry:                                
                                
 set @nLrPrintedCount = (                    
  select max(a.no_of_print)                                
  from tbl_print_status a with(nolock), tbl_lr_head b   with(nolock)                              
  where a._f_row_id = b.row_id                                
  and   b.row_id = @nEntityRowId                                
  and   a._f_obj_id = 20                                
 );                                 
                                
 select @lIsDoublePrintPrevented = (select cast(def_value as bit) from tbl_app_config_var with(nolock) where upper(var_name) = 'PREVENTDOUBLEPRINT');                                
 if (@lIsDoublePrintPrevented > 0) and (@nLrPrintedCount > 0)                                 
  set @lIsLrEntryPrintable = 0                                
 else                                  
  set @lIsLrEntryPrintable = 1;                                   
                                
 select @sWalkinConsignor = walkinconsignor, @sWalkinConsignorPincode = consignor_pincode,                                
  @sWalkinConsignee = walkinconsignee, @sWalkinConsigneePincode = consignee_pincode                                
 from tbl_walkin_party  with(nolock)                               
 where walkinparty2lr_head = @nEntityRowId;                                
                                
 if @@ROWCOUNT > 0 begin                               
  if len(ltrim(rtrim(@sWalkinConsignor))) > 0 set @IsWalkinConsignor = 1;                                
  if len(ltrim(rtrim(@sWalkinConsignee))) > 0 set @IsWalkinConsignee = 1;                                
 end;                                
                               
 --set @lIsLrEntryEditable = 1;                                  
                               
if exists ( select 1    from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                             
   where a.lr_billing_status2app_elm = b.row_id                              
   and   a.row_id = @nEntityRowId                              
   and   b.elm_ref in( 'READY_FOR_BILLING' ,'APPROVED')                             
 )                        
  begin                              
  set @lIsLrEntryEditable = 0;                                    
 end;                         
                          
 /* Get LR header */                                
 select a.row_id,a.consignor_gst_no,a.consignee_gst_no,a.iscnManual ,a.lr_id,a.reference_no, a.creation_dt,a.lr_head2fleet_lhs_head,a.entry_date,
 1 as IsLrEntryEditable, --@lIsLrEntryEditable
 @lIsLrEntryPrintable as IsLrEntryPrintable,                                
 1 as IsChallanPrepared, -- @IsChallanPrepared
  @IsGdmPrepared as IsGdmPrepared, 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT&param=LR_NO-'+a.lr_id) as  LrPrintUrl,  --+'&user=rcpl' 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT_Export&param=LR_NO-'+a.lr_id) as LrExportPrintUrl,
 -- ('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=NEBARCODE_STIKER_PRINT&param=lr_id-'+a.lr_id) as LrLabelPrintUrl,
  cast(2 as tinyint) as ContractExecuteStage, a.quatation_no,                                
  a.createdDate, a.grand_total, a.lr_stationary_id, a.cust_lr_id, a.invoice_value, a.invoice_no,                                 
  a.lr_total_qty, a.lr_total_weight, a.esugamno, a.remarks, a.foc,a.ConsigneeMobileNo,a.gender,a.firstName,a.lastName,a.mobileNo,
  a.emailAddr,a.fromAddr,a.fromlandmark,a.toAddr,a.tolandmark,a.tomobile_no,a.declaration,a.packingSlip,a.gst_amt,
  a.booking_category,a.receiver_name,a.EwayBill_Response,a.IsFreightUpToBranch,a.IsLTTL,a.IsPrintWtoutChrg,a.App_Booking,
  a.ReturnGCRowId,a.local_tempo_no,a.TempoCellNo,a.chequeNo,a.PolicyNo,
  a.cheque_dt,a.TransactionID,a.TDSPercentage,a.OtherChargeDesc,a.PolicyValidupToDate,
  a.reference_no, a.challan_no, a.challan_date,a.consignor_name,a.consignee_name,a.Directory,a.ConsignorMobileNo,                               
    a.lr_franchise2bus_cust as FranchiseAgent_Code,a.billing_party_gst_no  ,                           
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,                                
  a.is_cod, a.cod_amount, a.reporting_date, cast(isnull(a.cc_attach,0) as bit) as cc_attach, a.is_pod_created, a.isviewedinloadingsheet, a.ser_tax,                                 
  a.pvtremarks, a.specail_instruction, a.innerqty, null as airdet, cast(isnull(a.self,0) as bit) as self,a.is_freegc,is_reverse_gc,is_ewayno_exempted,eway_bill_no,  
  a.lr_freightupto2branch as FreightUpToBranch_Code,
  (select top 1 branch_name from TBL_BRANCH with (nolock) where row_id = a.lr_freightupto2branch) as FreightUpToBranch_Text,
  a.lr_head2challan as ChallanId_Code,                                
   (select top 1 challen_id from tbl_challen_head with(nolock) where row_id = a.lr_head2challan) as ChallanId_Text,
   a.lr_bank2ledger as BankName_Code,
   (Select top 1 sub_name from TBL_LEDGERS with (nolock) where row_id = a.lr_bank2ledger) as BankName_Text,
  a.lr_create2user as UserCreated_Code,                                 
   (select top 1 login_id from tbl_user with(nolock) where row_id = a.lr_create2user) as UserCreated_Text,                                
  a.lr_coll_typ2coll_typ as CollectionType_Code,                                 
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_typ2coll_typ) as CollectionType_Text,                                
  a.lr_cor2bc_cust as Consignor_Code,                                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as Consignor_Text,                                
  @IsWalkinConsignor as IsWalkinConsignor, @sWalkinConsignor as WalkinConsignor, @sWalkinConsignorPincode as WalkinConsignorPincode,                                
  @IsWalkinConsignee as IsWalkinConsignee, @sWalkinConsignee as WalkinConsignee, @sWalkinConsigneePincode as WalkinConsigneePincode,                                  
  a.lr_con2bc_cust as Consignee_Code,                                
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as Consignee_Text,                                
  a.lr_billingparty2bc_cust as BillingParty_Code,                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,                                
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as ConsignorGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as ConsigneeGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                                   
  a.lr_frm2branch as FromBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_frm2branch) as FromBranch_Text,                                
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch, tbl_address address                                
   where branch.row_id = a.lr_frm2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as FromBranchStateRowId,                                 
  a.lr_to2branch as ToBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_to2branch) as ToBranch_Text,                          
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch with(nolock), tbl_address address  with(nolock)                               
   where branch.row_id = a.lr_to2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as ToBranchStateRowId,                                    
  a.lr_del_area2area as DeliveryArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_del_area2area) as DeliveryArea_Text,                                
  a.lr_colled_at2area as CollectionArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_colled_at2area)  as CollectionArea_Text,                                
  a.lr_created_at2branch as CreatedByBranch_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,                                
  a.lr_chrg2chrg_tmpl as ChargeTmpl_Code,                                
  (select top 1 tml_id from tbl_chrg_tmpl_def with(nolock) where row_id = a.lr_created_at2branch) as ChargeTmpl_text,
  a.lr_risk_type2app_elm as RiskType_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.lr_risk_type2app_elm) as RiskType_Text,
  a.GSTNoStatus2app_elm as GSTNoStatus_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.GSTNoStatus2app_elm) as GSTNoStatus_Text,
  a.lr_city2city as City_Code,
  (Select top 1 city_name from tbl_city with (nolock) where row_id = a.lr_city2city) as City_Text,
  a.lr_taxed2tax_tmpl as TaxTmpl_Code,                                
   (select top 1 tml_id from tbl_taxes_tmpl_def with(nolock) where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,                                
  a.lr_vehicle_type2app_elm as VehicleType_Code,                                
   (select top 1 type_id from tbl_vehicle_type  with(nolock) where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,            a.lr_del_typ2app_elm as DeliveryType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_del_typ2app_elm) as DeliveryType_Text,                                
  a.lr_ops_status2app_elm as OperationalStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_ops_status2app_elm) as OperationalStatus_Text,                                
  a.lr_type2app_elm as LrType_Code,                             
   dbo.jwf_fn_getAppListElm_Name(a.lr_type2app_elm) as LrType_Text,                                 
  a.lr_current_br2site as CurrentBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_current_br2site) as CurrentBranch_Text,                                
  a.lr_payment_type2app_elm as PaymentType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payment_type2app_elm) as PaymentType_Text, 
   a.lr_payment_mode2app_elm as ModeOfPayment_Code,
   (select top 1 name from TBL_APP_LIST_ELM with(nolock) where row_id = a.lr_payment_mode2app_elm) as ModeOfPayment_Text,
  a.lr_created_for2account as CreatedForAccount_Code,                                
   (select top 1 name from tbl_bus_acc  with(nolock) where row_id = a.lr_created_for2account) as CreatedForAccount_Text,                                 
  a.lr_route2route_master as Route_Code,                                
   (select top 1 route_name from tbl_route_master with(nolock) where row_id = a.lr_route2route_master) as Route_Text,                                
  a.lr_billing_status2app_elm as BillingStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_billing_status2app_elm) as BillingStatus_Text,                                
  a.lr_created2bus_dept as CreatedForBusDept_Code,                                
   (select top 1 name from tbl_bus_dept with(nolock) where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,                                
  a.lr_coll_status2app_elm as CollectionStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_status2app_elm) as CollectionStatus_Text,                                
  a.lr_coll_addr2adderss as CollectionAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text, 
      (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_coll_addr2adderss) AS CollectionAddress_Text,
  a.lr_del_addr2address as DeliveryAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_del_addr2address ) as DeliveryAddress_Text,    
   (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_del_addr2address) AS DeliveryAddress_Text,
  a.lr_state2app_elm as LrState_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_state2app_elm) as LrState_Text,                                
  a.billing_station2branch as BillingStationBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.billing_station2branch) as BillingStationBranch_Text,                                
  a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,            
  a.insurance_by2app_elm as InsuranceBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insurance_by2app_elm) as InsuranceBy_Text,                                
  a.insured_by2app_elm as InsuranceCompany_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insured_by2app_elm) as InsuranceCompany_Text,                                
  a.lr_cntct2contact as Contact_Code,                                
   (select top 1 salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id = a.lr_cntct2contact) as Contact_Text,                                
  a.lr_vehicle2vehicle as VehicleNo_Code, parking_id,                                  
   (select top 1 rto_no from tbl_vehicle_master with(nolock) where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,                                
  a.lr_payable2app_elm as PayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payable2app_elm) as PayableBy_Text,              
  a.lr_gdn2branch as GowdownBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_gdn2branch) as GowdownBranch_Text,                                
  a.lr_cc_type2app_elm as CCType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_cc_type2app_elm) as CCType_Text,                                
  a.lr_tocity as ToCity_Code,                                
   (select top 1 city_name from tbl_city with(nolock) where row_id = a.lr_tocity) as ToCity_Text,                             
  a.lr_reciptmode2app_elm as ReceiptMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_reciptmode2app_elm) as ReceiptMode_Text,                                
  a.lr_transmode2app_elm as TransportMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_transmode2app_elm) as TransportMode_Text,                                
  cast(a.specail_instruction as int) as ModificationReason_Code,                                 
   (                                
    select y.reason                                
    from tbl_reason_details x with(nolock), tbl_reason_master y with(nolock), tbl_document_types z  with(nolock)                               
    where x.reason_det2reasonhead = y.row_id                                
    and   x.reason_det2doctype = z.row_id                                
    and   x.row_id = cast(a.specail_instruction as int)                                 
    and   upper(z.doc_type) = 'LR'                                
   ) as ModificationReason_Text,                                
  a.lr_delat_addres                                
  , a.shipment_number                                
  --, a.parent2lr_head as ParentId_Code                              
  --,'' as ParentId_Text                              
                              
  , a.indentid2Indent_Head --as IndentId_Code                              
  ,cast(null as varchar(100)) as IndentNo /* indent removed for this client */                               
     ,a.pod_station as pod_station_Code, (select top 1 branch_name from tbl_branch where row_id = a.pod_station) as pod_station_Text
   ,a.location2location as Location_Code                                
  ,  (select top 1 c.[location] from tbl_location c with(nolock) where c.row_id  =a.location2location) as Location_Text                               
                                
   ,a.business_unit2business_unit as BusinessUnit_Code                                
  ,  (select top 1 c.[business_unit] from tbl_business_unit c with(nolock) where c.row_id  =a.business_unit2business_unit) as BusinessUnit_Text                                  
  ,a.cargo_ready_date                              
  , a.transporter2bus_cust as Transporter_Code,                                    
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.transporter2bus_cust) as Transporter_Text                               
                              
   ,a.tarrif_type2App_elm as TarrifType_Code                                 
   ,dbo.jwf_fn_getAppListElm_Name(a.tarrif_type2App_elm) as TarrifType_Text                                
                              
     ,a.movement_type2App_elm as MovementType_Code,                                     
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                               
   ,a.expected_collection_date                                
    , a.customer2bus_cust as Customer_Code                                  
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.customer2bus_cust) as Customer_Text                              
    , a.threepl2bus_cust as ThreePL_Code                                
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.threepl2bus_cust) as ThreePL_Text                              
  , a.[route], a.distance                              
  ,(@sPrintUrl+'/LRPrint/FrmLrStationary.aspx?ID='+ a.lr_id + '&user='+@sLoginUserId) as PrintUrl                              
    ,isnull(is_express,0) as is_express ,isnull(is_express_transporter,0) as is_express_transporter                          
 ,(select  (fname +' '+ mname + ' ' + Lname)  from tbl_contact with(nolock)  where row_id = a.buyer2contact) as Buyer_Text                              
  , a.buyer2contact as Buyer_Code                                
  ,a.revised_schedule_date                            
  ,a.other_charge_remark                      
  ,a.TotalActual_CBM                        
  ,isnull(a.is_autolr,0) is_autolr                   
  ,cast(null as datetime) as ActualCollectionDate /* indent removed for this client */                
  ,cast(null as datetime) as ActualDeliveryDate, /* indent removed for this client */
  a.driver_name,
  a.driver_contact,
  a.createdBy,a.updatedBy,cast(null as varchar(100)) as Indent_id,
  a.inward_id2inward_head
                  
 from tbl_lr_head a  with(nolock) /* indent removed for this client */                           
 where a.row_id = @nEntityRowId ;                                 
                                
 /* Get LR charges */                                                          
 WITH FilteredCharges AS (

    -- ?? ACTUAL LR CHARGES (latest edited only)
    SELECT
        row_id,
        lr_chrg_item2lr_head,
        amount,
        paid_dt,
        ChargeCode,
        ChargeHead_Code,
        ChargeHead_Text,
        ChargeBusinessProcess_Code,
        ChargeBusinessProcess_Text,
        BusinessProcessOwner_Code,
        BusinessProcessOwner_Text,
        createdate,
        updatedate
    FROM (
        SELECT                                 
            lr_charges.row_id, 
            lr_charges.lr_chrg_item2lr_head,                                
            lr_charges.amount, 
            lr_charges.paid_dt,                                

            RIGHT(ch.chrg_code,3) AS ChargeCode,                                    
            lr_charges.lr_chrg_hd2chrg_hd AS ChargeHead_Code,                                
            ch.title AS ChargeHead_Text,   

            '268435565' AS ChargeBusinessProcess_Code,     
            'Booking'   AS ChargeBusinessProcess_Text,   

            lr_charges.lr_chrg_bp_owner2branch AS BusinessProcessOwner_Code,                                   
            br.branch_name AS BusinessProcessOwner_Text,                                

            lr_charges.createdate,                                
            lr_charges.updatedate,    

            ROW_NUMBER() OVER (
                PARTITION BY lr_charges.lr_chrg_hd2chrg_hd
                ORDER BY lr_charges.updatedate DESC, lr_charges.createdate DESC
            ) AS rn

        FROM tbl_lr_charges lr_charges
        JOIN tbl_chrg_head ch WITH (NOLOCK)
            ON ch.row_id = lr_charges.lr_chrg_hd2chrg_hd
        LEFT JOIN tbl_branch br WITH (NOLOCK)
            ON br.row_id = lr_charges.lr_chrg_bp_owner2branch

        WHERE ch.title NOT IN ('S tax', 'CGST', 'SGST', 'IGST', 'UGST')
          AND lr_charges.lr_chrg_item2lr_head = @nEntityRowId                                
          AND lr_charges.lr_chrg_bp2app_elm = @nBookingProcessRowId    
    ) x
    WHERE rn = 1
  
   
 
 union all                                
  select cast((row_number() over(order by b.chrg_tmpl_det2chrg_head asc)) as int) * -1 as row_id, @nEntityRowId lr_chrg_item2lr_head,                     
   null as amount, null as paid_dt,                                
   right(c.chrg_code,3) as ChargeCode,                                
   b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,                                
   ---1 as ChargeBusinessProcess_Code,   
   --null as ChargeBusinessProcess_Text,   
    '268435565' as ChargeBusinessProcess_Code,  'Booking' as ChargeBusinessProcess_Text,   
   -1 as BusinessProcessOwner_Code,   null as BusinessProcessOwner_Text,                                
   null as createdate, null as updatedate
  from tbl_chrg_tmpl_def a with(nolock), tbl_chrg_tmpl_det b with(nolock), tbl_chrg_head c with(nolock), tbl_bus_acc d  with(nolock)                               
  where c.title not in ('S tax')
  and	b.chrg_tmpl_det2chrg_tmpl_def = a.row_id                                
  and   b.chrg_tmpl_det2chrg_head = c.row_id                                
  and   a.row_id = d.lr_charges2chrg_tmpl                                
  and d.row_id = @nLoginBusAccRowId
      and not exists (
        select 1 
        from tbl_lr_charges lrc with(nolock)
        join tbl_chrg_head ch with(nolock) on ch.row_id = lrc.lr_chrg_hd2chrg_hd
        where lrc.lr_chrg_item2lr_head = @nEntityRowId
          and lrc.lr_chrg_bp2app_elm = @nBookingProcessRowId
          and (b.chrg_tmpl_det2chrg_head = lrc.lr_chrg_hd2chrg_hd)
  )
	),  OrderedCharges AS (
    SELECT 
        *,
        CASE 
            WHEN ChargeHead_Text = 'FREIGHT' THEN 1
            WHEN ChargeHead_Text = 'B C' THEN 2
            WHEN ChargeHead_Text = 'HANDLING' THEN 3
            WHEN ChargeHead_Text = 'CARTAIGE' THEN 4
            WHEN ChargeHead_Text = 'DOOR DEL' THEN 5
            WHEN ChargeHead_Text = 'OTHERS' THEN 6
            WHEN ChargeHead_Text = 'BULKY' THEN 7
            WHEN ChargeHead_Text = 'CGST' THEN 8
            WHEN ChargeHead_Text = 'SGST' THEN 9
            WHEN ChargeHead_Text = 'IGST' THEN 10
            WHEN ChargeHead_Text = 'UGST' THEN 11
            WHEN ChargeHead_Text = 'COVID CHARGES' THEN 12
            WHEN ChargeHead_Text = 'HAMALI' THEN 13
            WHEN ChargeHead_Text = 'INS CHG' THEN 14
            WHEN ChargeHead_Text = 'RE BK CHG' THEN 15
            WHEN ChargeHead_Text = 'LC CHG' THEN 16
            WHEN ChargeHead_Text = 'B EXPS' THEN 17
            WHEN ChargeHead_Text = 'SUR CHG AOC' THEN 18
            WHEN ChargeHead_Text = 'BALANCE' THEN 19
            WHEN ChargeHead_Text = 'EWB CHG' THEN 20
            ELSE 99
           -- ELSE 99
        END AS SortOrder
    FROM FilteredCharges
)
SELECT * FROM OrderedCharges ORDER BY SortOrder;                               
                                  
 /* Get LR item details */                                
 select lr_dtls.row_id, lr_dtls.lr_details2lr_head,                                
  lr_dtls.item_rate,                                
  lr_dtls.item_qty,                                
  lr_dtls.item_act_wt,                                
  lr_dtls.item_charged_wt,                                
  lr_dtls.invoice_no,                                
  lr_dtls.invoice_amt,                               
  lr_dtls.job_no,                                
  lr_dtls.hawb_no,                                
  lr_dtls.be_no,                                  
  lr_dtls.distance,                                
  lr_dtls.item_length,                                
  lr_dtls.item_height,                                
  lr_dtls.item_width,                                
  lr_dtls.lr_consgmt_charges,                                
  lr_dtls.cntr_coll_chrg,                                
  lr_dtls.cntr_delv_chrg,                                
  lr_dtls.cntr_godwn_chrg,                                
  lr_dtls.item2itemmaster as Part_Code,                                
  lr_dtls.partno as Part_Text,           
  lr_dtls.partno,                                
  lr_dtls.lr_items2app_elm as ItemType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_items2app_elm) as ItemType_Text, item_desc,                 
  lr_dtls.lr_pkg_type2app_elm as PackingType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_pkg_type2app_elm) as PackingType_Text,                          
  lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_gen_units2app_elm) as GeneralUnits_Text,                                   
  lr_dtls.invoicedate, lr_dtls.pieces, lr_dtls.edi_no,                                   
  lr_dtls.createdate, lr_dtls.updatedate  ,  lr_dtls.po_no ,                              
  lr_dtls.eway_bill_no, lr_dtls.eway_bill_date, lr_dtls.eway_bill_validupto                      
  ,lr_dtls.Actual_CBM                          
 from tbl_lr_details lr_dtls with(nolock)                                
 where lr_dtls.lr_details2lr_head = @nEntityRowId;                                
                                
Normal_Or_Error_Exit:                                
                                
end try                                
begin catch                                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;           
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetPartyDetailsByGst') is not null drop function dbo.[lgt_sp_GetPartyDetailsByGst];
go
CREATE PROCEDURE lgt_sp_GetPartyDetailsByGst
    @json NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        JSON_VALUE(@json, '$.PartyDetails.gstin')      AS GstCustWise,
        JSON_VALUE(@json, '$.PartyDetails.tradeName')  AS CustName,
        JSON_VALUE(@json, '$.PartyDetails.address1')   AS Line1,
        JSON_VALUE(@json, '$.PartyDetails.address2')   AS Line2,
        JSON_VALUE(@json, '$.PartyDetails.pinCode')    AS PinCode,
        JSON_VALUE(@json, '$.PartyDetails.stateCode')  AS StateCode,
		JSON_VALUE(@json, '$.PartyDetails.txpType')    AS TaxType
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetSeriesNumber_LR') is not null drop function dbo.[lgt_sp_GetSeriesNumber_LR];
go
/*
	SWAYAMBHUUAT version of lgt_sp_GetSeriesNumber_LR.

	The legacy app is still booking LRs on this database, so CNs saved from the
	Angular / Ionic app must come out of the SAME series, not a second one.
	This reproduces the 'autonum' branch of the legacy Insert_LR_SP exactly:

	  * counter row : tbl_num_sch where src_tbl_id = 20 and des_row_id = branch
	                  and rel_nm = 'lr_frm2branch' (des_tbl_id = 12)
	  * number      : branch_id (3 chars) + zero padding to 12 + current cntr,
	                  e.g. BWD000117922; year + branch_id + cntr once the
	                  counter no longer fits (legacy quirk: year - 1)
	  * then        : cntr = cntr + 1 for that branch's src 20 rows
	  * no row yet  : one is added with cntr = 1, row_id from sp_CreateRowID
	                  tbl_id 66, as the legacy code does

	The counter row is read with updlock, holdlock. The caller
	(lgt_sp_postSaveLrEntity) runs inside the ORM save transaction, so the lock
	is held until commit and a legacy save on the same branch waits instead of
	taking the same number. A number that already exists in tbl_lr_head is
	skipped, never reused.

	Signature unchanged: @LoginBrachID is the CN's lr_created_at2branch.
*/
create procedure dbo.lgt_sp_GetSeriesNumber_LR
	@LoginBrachID int,
	@SeriesNumber varchar(15) output
as
begin
	set nocount on;

	declare @nSerLen int = 12,             -- legacy Insert_LR_SP: set @serLen = 12
	        @sBranchId varchar(3),
	        @nCntr int,
	        @sCntr varchar(10),
	        @nPad int,
	        @sYear char(2),
	        @nNumSchRowId bigint,
	        @nGuard int = 0;

	select @sBranchId = branch_id from tbl_branch with (nolock) where row_id = @LoginBrachID;
	if isnull(ltrim(rtrim(@sBranchId)), '') = ''
	begin
		raiserror('Branch %d has no branch_id; cannot number the LR.', 16, 1, @LoginBrachID);
		return;
	end;

	select @nCntr = cntr
	from tbl_num_sch with (updlock, holdlock)
	where src_tbl_id = 20 and des_row_id = @LoginBrachID and rel_nm = 'lr_frm2branch';

	if isnull(@nCntr, 0) = 0
	begin
		if not exists (select 1 from tbl_num_sch with (updlock, holdlock)
		               where src_tbl_id = 20 and des_tbl_id = 12 and rel_nm = 'lr_frm2branch'
		                 and des_row_id = @LoginBrachID)
		begin
			exec sp_CreateRowID 1, 66, @nNumSchRowId output;
			insert into tbl_num_sch (row_id, src_tbl_id, des_tbl_id, rel_nm, des_row_id, cntr, createdate, updatedate)
			values (@nNumSchRowId, 20, 12, 'lr_frm2branch', @LoginBrachID, 1, getdate(), getdate());
		end;
		set @nCntr = 1;
	end;

	while 1 = 1
	begin
		set @sCntr = ltrim(cast(@nCntr as varchar(10)));
		set @nPad = @nSerLen - (len(@sBranchId) + len(@sCntr));

		if @nPad > 0
			set @SeriesNumber = @sBranchId + replicate('0', @nPad) + @sCntr;
		else
		begin
			set @sYear = cast(right(year(getdate()), 2) - 1 as varchar(2));
			set @SeriesNumber = @sYear + @sBranchId + @sCntr;
		end;
		set @SeriesNumber = substring(ltrim(@SeriesNumber), 1, 12);

		-- consume this number exactly as the legacy code does
		update tbl_num_sch set cntr = cntr + 1, updatedate = getdate()
		where src_tbl_id = 20 and des_row_id = @LoginBrachID;

		if not exists (select 1 from tbl_lr_head with (nolock) where lr_id = @SeriesNumber)
			break;

		set @nGuard = @nGuard + 1;
		if @nGuard >= 1000
		begin
			raiserror('LR number generation skipped 1000 numbers already in use for branch %d.', 16, 1, @LoginBrachID);
			return;
		end;
		set @nCntr = @nCntr + 1;
	end;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getUserCred') is not null drop function dbo.[lgt_sp_getUserCred];
go
-- lgt_sp_getUserCred  'RCPL'   
CREATE procedure lgt_sp_getUserCred(                                   
 @nUserId nvarchar(500) = null                                 
)                                   
as                                   
begin try      
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';       
select *  
from TBL_USER  
where login_id = @nUserId;   
 
      
 
end try                                   
begin catch                                    
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                   
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;              
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_home_dashboard') is not null drop function dbo.[lgt_sp_home_dashboard];
go
/*
    Procedure : dbo.lgt_sp_home_dashboard
    Purpose   : Supplies all Home dashboard widgets in six ordered result sets.
    Inputs    : Login branch, department, financial year, user and dashboard range.
    Outputs   : Kpis, BookingTrend, DeliveryStatus, PendingActions,
                RecentActivity and ModuleCounts.
    Author    : OpenAI Codex
    Date      : 2026-10-03

    Scope note: The current operational list procedures are branch-scoped. The
    department and financial-year parameters are retained in the public contract
    for session context, but deliberately retain the approved branch-only scope.
    Relationships follow USP_TMS_BRANCH_OPERATIONS_DASHBOARD: current branch
    work and origin branch commitments; never expand to controlling branches.
    Booking uses CN creation; transit uses GDM creation; delivered/POD uses the
    latest DELIVERED tracking event. Waiting work uses its latest status event
    (creation if no tracking exists). All windows are [From,To).
    POD completion accepts either flag or the billing customer's exemption.
    Six packets are retained; Result3 adds waiting buckets so an unconnected
    booking is not misrepresented as transit. No indexes are created here.
*/
CREATE PROCEDURE dbo.lgt_sp_home_dashboard
    @BranchCode        int,
    @DepartmentCode    int = NULL,
    @FinancialYearCode int = NULL,
    @LoginUser         int = NULL,
    @Range             varchar(10) = 'TODAY'
AS
BEGIN
    SET NOCOUNT ON;

    SET @Range = UPPER(ISNULL(@Range, 'TODAY'));
    IF @Range NOT IN ('TODAY', '7_DAYS', 'MONTH')
        SET @Range = 'TODAY';

    IF @BranchCode IS NULL OR @BranchCode <= 0
    BEGIN
        RAISERROR('A valid login branch is required.', 16, 1);
        RETURN;
    END;

    DECLARE
        @Today             date = CONVERT(date, GETDATE()),
        @From              datetime2(7),
        @To                datetime2(7),
        @PreviousFrom      datetime2(7),
        @PreviousTo        datetime2(7),
        @ActiveCn          bigint,
        @PreviousActiveCn  bigint,
        @PendingPod        bigint,
        @Dispatches        bigint;

    IF @Range = 'TODAY'
    BEGIN
        SET @From = CONVERT(datetime2(7), @Today);
        SET @To = DATEADD(day, 1, @From);
        SET @PreviousFrom = DATEADD(day, -1, @From);
        SET @PreviousTo = @From;
    END
    ELSE IF @Range = '7_DAYS'
    BEGIN
        SET @From = DATEADD(day, -6, CONVERT(datetime2(7), @Today));
        SET @To = DATEADD(day, 1, CONVERT(datetime2(7), @Today));
        SET @PreviousFrom = DATEADD(day, -7, @From);
        SET @PreviousTo = @From;
    END
    ELSE
    BEGIN
        SET @From = CONVERT(datetime2(7), DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1));
        SET @To = DATEADD(month, 1, @From);
        SET @PreviousFrom = DATEADD(month, -1, @From);
        SET @PreviousTo = @From;
    END;

    DECLARE @DeliveredStatus int, @CancelledStatus int;
    SELECT @DeliveredStatus = MAX(CASE WHEN elm.elm_ref = 'DELIVERED' THEN elm.row_id END),
           @CancelledStatus = MAX(CASE WHEN elm.elm_ref = 'CANCELLED' THEN elm.row_id END)
    FROM dbo.TBL_APP_LIST_ELM AS elm WITH (NOLOCK)
    JOIN dbo.TBL_APP_LIST AS list WITH (NOLOCK) ON list.row_id = elm.list_elm2app_list
    WHERE list.list_ref = 'LR_OPS_STATUS';
    IF @DeliveredStatus IS NULL OR @CancelledStatus IS NULL
    BEGIN
        RAISERROR('LR operational status configuration is missing.', 16, 1);
        RETURN;
    END;

    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm, lr.lr_payment_type2app_elm,
           lr.lr_billingparty2bc_cust, lr.lr_cor2bc_cust, lr.lr_con2bc_cust,
           lr.is_pod_created, lr.is_pod_upload
    INTO #ScopedCn
    FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
    WHERE lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode
       OR (lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus) AND EXISTS
          (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
           JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
           WHERE detail.lr_dispatched2lr_head = lr.row_id AND gdm.gdm_to_br2branch = @BranchCode
             AND gdm.create_date >= @From AND gdm.create_date < @To
             AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                             WHERE lar.lar_gdm2gdm = gdm.row_id)));

    -- Aggregate the scoped tracking history once instead of scanning it twice
    -- for every CN. Dates are event dates, not document creation substitutes.
    SELECT t.lr_id2lr_head,
           MAX(CASE WHEN t.status2app_elm = @DeliveredStatus THEN t.createDate END) AS DeliveredAt,
           MAX(CASE WHEN t.status2app_elm = lr.lr_ops_status2app_elm THEN t.createDate END) AS StatusAt
    INTO #EventDates
    FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
    JOIN #ScopedCn AS lr ON lr.row_id = t.lr_id2lr_head
    GROUP BY t.lr_id2lr_head;

    /* One row per CN. APPLY/EXISTS prevent multiple GDM/tracking/charge rows
       multiplying counts. Missing delivery tracking is NOT a delivery today. */
    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm,
           ops.elm_ref AS StatusRef,
           COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
           CASE WHEN ISNULL(lr.is_pod_created, 0) = 1 OR ISNULL(lr.is_pod_upload, 0) = 1
                     OR ISNULL(billing.podnotrequired, 0) = 1 THEN 1 ELSE 0 END AS PodComplete,
           events.DeliveredAt,
           COALESCE(events.StatusAt, lr.creation_dt) AS StatusAt,
           transit.GdmRowId, transit.GdmNo, transit.DispatchedAt,
           CASE WHEN pay.elm_ref = 'TBB' AND NOT EXISTS
                     (SELECT 1 FROM dbo.TBL_LR_CHARGES AS charge WITH (NOLOCK)
                      WHERE charge.lr_chrg_item2lr_head = lr.row_id
                        AND charge.lr_chrg_challan2challen IS NOT NULL)
                THEN 1 ELSE 0 END AS PendingBilling
    INTO #CnContext
    FROM #ScopedCn AS lr
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = lr.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = lr.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_BUS_CUST AS billing WITH (NOLOCK) ON billing.row_id = lr.lr_billingparty2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
    LEFT JOIN #EventDates AS events ON events.lr_id2lr_head = lr.row_id
    OUTER APPLY
    (
        SELECT TOP (1) gdm.row_id AS GdmRowId, gdm.gdm_id AS GdmNo,
                       gdm.create_date AS DispatchedAt
        FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
        JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
        WHERE detail.lr_dispatched2lr_head = lr.row_id
          AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
          AND gdm.create_date >= @From AND gdm.create_date < @To
          AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                          WHERE lar.lar_gdm2gdm = gdm.row_id)
        ORDER BY gdm.create_date DESC, gdm.row_id DESC
    ) AS transit;

    /* Open CNs, without double-counting CN and Short GC. */
    SELECT @ActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @From
      AND lr.creation_dt < @To;

    SELECT @PreviousActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @PreviousFrom
      AND lr.creation_dt < @PreviousTo;

    /* Web inbound/outbound POD policy, limited to delivery events in range. */
    SELECT @PendingPod = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE lr.lr_ops_status2app_elm = @DeliveredStatus AND lr.PodComplete = 0
      AND lr.DeliveredAt >= @From AND lr.DeliveredAt < @To;

    /* Dispatch DOCUMENT count, not LR count: linked GDM with LAR pending. */
    SELECT @Dispatches = COUNT_BIG(*)
    FROM dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK)
    WHERE gdm.create_date >= @From AND gdm.create_date < @To
      AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                      WHERE lar.lar_gdm2gdm = gdm.row_id)
      AND EXISTS (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
                  JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK) ON lr.row_id = detail.lr_dispatched2lr_head
                  WHERE detail.gdm_det2gdm_head = gdm.row_id
                    AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
                    AND lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus));

    /* Result set 1: Kpis */
    SELECT
        CONVERT(int, @ActiveCn) AS ActiveCn,
        CONVERT(decimal(10, 2),
            CASE WHEN @PreviousActiveCn = 0 THEN NULL
                 ELSE ((@ActiveCn - @PreviousActiveCn) * 100.0) / @PreviousActiveCn
            END) AS ActiveCnChangePercent,
        CONVERT(int, @PendingPod) AS PendingPod,
        CONVERT(int, @Dispatches) AS Dispatches;

    /* Result set 2: BookingTrend. Calendar rows keep zero-count days visible. */
    ;WITH CalendarDays AS
    (
        SELECT CONVERT(date, @From) AS [Date]
        UNION ALL
        SELECT DATEADD(day, 1, [Date])
        FROM CalendarDays
        WHERE DATEADD(day, 1, [Date]) < CONVERT(date, @To)
    ), BookingCounts AS
    (
        SELECT CONVERT(date, lr.creation_dt) AS [Date], COUNT_BIG(*) AS [Count]
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        WHERE lr.lr_created_at2branch = @BranchCode
          AND lr.creation_dt >= @From
          AND lr.creation_dt < @To
        GROUP BY CONVERT(date, lr.creation_dt)
    )
    SELECT days.[Date], CONVERT(int, ISNULL(bookings.[Count], 0)) AS [Count]
    FROM CalendarDays AS days
    LEFT JOIN BookingCounts AS bookings ON bookings.[Date] = days.[Date]
    ORDER BY days.[Date]
    OPTION (MAXRECURSION 40);

    /* Result set 3: exclusive operational buckets. Transit is actual GDM/LAR
       relationship, not every open CN. Delivered rows use delivery event date. */
    SELECT lr.*,
           CASE WHEN StatusRef = 'DELIVERED' AND PodComplete = 0 THEN 'PendingPod'
                WHEN StatusRef = 'DELIVERED' THEN 'Delivered'
                WHEN GdmRowId IS NOT NULL THEN 'InTransit'
                WHEN StatusRef IN ('BOOKING', 'CROSSING') THEN 'PendingConnection'
                WHEN StatusRef IN ('UNLOADED', 'RETURNED') THEN 'PendingDelivery'
                WHEN StatusRef IN ('DELIVERY_PLANNED', 'OUT_FOR_DELIVERY') THEN 'OutForDelivery'
                ELSE 'Other' END AS Bucket,
           CASE WHEN StatusRef = 'DELIVERED' THEN DeliveredAt
                WHEN GdmRowId IS NOT NULL THEN DispatchedAt ELSE StatusAt END AS EventAt
    INTO #Lifecycle
    FROM #CnContext AS lr
    WHERE ISNULL(StatusRef, '') <> 'CANCELLED';

    SELECT CONVERT(int, COUNT(CASE WHEN Bucket = 'Delivered' THEN 1 END)) AS Delivered,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'InTransit' THEN 1 END)) AS InTransit,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingPod' THEN 1 END)) AS PendingPod,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingConnection' THEN 1 END)) AS PendingConnection,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingDelivery' THEN 1 END)) AS PendingDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'OutForDelivery' THEN 1 END)) AS OutForDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'Other' THEN 1 END)) AS Other
    FROM #Lifecycle WHERE EventAt >= @From AND EventAt < @To;

    /* Result set 4: one primary action per CN, oldest action event first.
       Billing is a fallback after physical movement/POD work. CN entry is the
       real mobile record drill-down; no web-only routes are returned. */
    ;WITH Actions AS
    (
        SELECT row_id, lr_id, Party, EventAt,
               CASE WHEN Bucket = 'PendingPod' THEN 'POD pending'
                    WHEN Bucket = 'PendingConnection' AND lr_current_br2site = @BranchCode THEN 'Connect to hub / GDM'
                    WHEN Bucket = 'PendingDelivery' AND lr_current_br2site = @BranchCode THEN 'Delivery / DRS pending'
                    WHEN Bucket = 'OutForDelivery' AND lr_current_br2site = @BranchCode THEN 'Settlement pending'
                    WHEN PendingBilling = 1 AND lr_current_br2site = @BranchCode THEN 'Billing pending'
               END AS ActionType
        FROM #Lifecycle
        WHERE EventAt >= @From AND EventAt < @To
    )
    SELECT TOP (5) lr_id AS Id, Party, ActionType,
           DATEDIFF(day, EventAt, GETDATE()) AS AgeDays,
           CONCAT('/domain/CNEntry?EntityRowId=', row_id) AS TargetRoute
    FROM Actions WHERE ActionType IS NOT NULL
    ORDER BY EventAt ASC, row_id ASC, ActionType ASC;

    /* Result set 5: RecentActivity across the core, non-duplicated modules. */
    ;WITH Activity AS
    (
        SELECT lr.row_id AS SortId, lr.lr_id AS Id, CAST('CN' AS varchar(20)) AS Module,
               COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
               lr.creation_dt AS CreatedAt,
               CONCAT('/domain/CNEntry?EntityRowId=', lr.row_id) AS TargetRoute
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
        WHERE lr.lr_created_at2branch = @BranchCode AND lr.creation_dt >= @From AND lr.creation_dt < @To

        /* indent removed for this client */

        UNION ALL
        SELECT lar.row_id, lar.lar_numer, 'LAR', '', lar.create_dt,
               CONCAT('/domain/LAREntry?EntityRowId=', lar.row_id)
        FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
        WHERE lar.lar_created2branch = @BranchCode AND lar.SaveThrAngularPage = 1
          AND lar.create_dt >= @From AND lar.create_dt < @To

        UNION ALL
        SELECT ds.row_id, ds.ds_id, 'Delivery', '', ds.ds_date,
               CONCAT('/domain/DeliveryEntry?EntityRowId=', ds.row_id)
        FROM dbo.TBL_DS_HEAD AS ds WITH (NOLOCK)
        WHERE ds.ds_head2branch = @BranchCode AND ds.ds_date >= @From AND ds.ds_date < @To

        UNION ALL
        SELECT drs.row_id, drs.temposheet_no, 'DRS', '', drs.createdatetime,
               CONCAT('/domain/DRSEntry?EntityRowId=', drs.row_id)
        FROM dbo.TBL_TEMPOSHEET_HEAD AS drs WITH (NOLOCK)
        WHERE drs.ts_from2branch = @BranchCode AND drs.SaveThrAngularPage = 1
          AND drs.createdatetime >= @From AND drs.createdatetime < @To
    )
    SELECT TOP (5) Id, Module, Party, CreatedAt, TargetRoute
    FROM Activity
    ORDER BY CreatedAt DESC, SortId DESC, Module ASC;

    /* Result set 6: ModuleCounts. TodayCount retains the agreed packet name;
       the value follows the selected dashboard range. */
    -- NCC approvals are optional in older dev databases. Missing storage is
    -- reported as NULL, never as a fabricated zero or a missing card badge.
    DECLARE @NccLhsCount bigint = NULL;
    IF OBJECT_ID('dbo.tbl_LHS_Approvel', 'U') IS NOT NULL
        SELECT @NccLhsCount = COUNT_BIG(*)
        FROM dbo.tbl_LHS_Approvel WITH (NOLOCK)
        WHERE requested_branch2branch = @BranchCode
          AND requested_at >= @From AND requested_at < @To;

    SELECT Module, CONVERT(int, TodayCount) AS TodayCount,
           CASE WHEN Module = 'Park Dispatch' THEN 'pending' ELSE 'new' END AS CountLabel
    FROM
    (
        SELECT 1 AS DisplayOrder, 'CN' AS Module, COUNT_BIG(*) AS TodayCount
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 2, 'Short GC', COUNT_BIG(*)
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 3, 'Indent', CAST(NULL AS bigint) /* indent removed for this client */
        UNION ALL
        SELECT 4, 'LAR', COUNT_BIG(*)
        FROM dbo.TBL_LAR_HEAD WITH (NOLOCK)
        WHERE lar_created2branch = @BranchCode AND SaveThrAngularPage = 1 AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 5, 'Delivery', COUNT_BIG(*)
        FROM dbo.TBL_DS_HEAD WITH (NOLOCK)
        WHERE ds_head2branch = @BranchCode AND ds_date >= @From AND ds_date < @To
        UNION ALL
        SELECT 6, 'DRS', COUNT_BIG(*)
        FROM dbo.TBL_TEMPOSHEET_HEAD WITH (NOLOCK)
        WHERE ts_from2branch = @BranchCode AND SaveThrAngularPage = 1 AND createdatetime >= @From AND createdatetime < @To
        UNION ALL
        SELECT 7, 'LHS', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD WITH (NOLOCK)
        WHERE lhs_org_br2branch = @BranchCode AND create_dt >= @From AND create_dt < @To
          AND ISNULL(lhs_type2app_list_elm, 0) NOT IN
              (dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FTL_LHS'),
               dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FLEET_LHS'))
        UNION ALL
        SELECT 8, 'NCC LHS', @NccLhsCount
        UNION ALL
        SELECT 9, 'GDM', COUNT_BIG(*)
        FROM dbo.TBL_GDM_HEAD WITH (NOLOCK)
        WHERE gdm_create2branch = @BranchCode AND create_date >= @From AND create_date < @To
        UNION ALL
        SELECT 10, 'Settlement', COUNT_BIG(*)
        FROM dbo.TBL_Settlement_Head WITH (NOLOCK)
        WHERE set_createdby2branch = @BranchCode AND SaveThrAngularPage = 1
          AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 12, 'Park Dispatch', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD AS lhs WITH (NOLOCK)
        INNER JOIN dbo.TBL_APP_LIST_ELM AS status_elm WITH (NOLOCK)
            ON status_elm.row_id = lhs.lhs_status2app_elm
        WHERE lhs.lhs_curr_br2branch = @BranchCode AND status_elm.elm_ref = 'PARKED'
          AND lhs.create_dt >= @From AND lhs.create_dt < @To
          AND EXISTS
          (
              SELECT 1 FROM dbo.TBL_LHS_DET AS detail WITH (NOLOCK)
              INNER JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.lhs_gdm2gdm_head
              WHERE detail.lhs_det2lhs_head = lhs.row_id AND gdm.gdm_to_br2branch = @BranchCode
          )
    ) AS counts
    ORDER BY DisplayOrder;
END;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_lr_getSearchBrowseResult') is not null drop function dbo.[lgt_sp_lr_getSearchBrowseResult];
go
-- exec lgt_sp_lr_getSearchBrowseResult null,null,null,-1,-1,null,268436231,'Open',268436373,'','',1
CREATE PROCEDURE [dbo].[lgt_sp_lr_getSearchBrowseResult](                  
 @sLrId varchar(50) = null,    
 @reference_no varchar(50) = null,     
 @dCreatedDate Datetime2(7) = null,                  
 @sConsignor int = -1, 
 @sConsignee int = -1,
 @sLrOpsStatus varchar(50) = null ,   
 @nLoginUser int = null  ,
 @TabChoice varchar(50) ,
 --@sVehicleNo VARCHAR(50) = null
 @nUserLoginBranch int = null,
 @dFromDate date = null,
 @dToDate date = null,
 @nBeforeRowId int = null,   -- paging (2026-10-27): only CNs with a smaller row_id = the page after the last one shown
 @nPageSize int = 200        -- rows per page (1..1000)
 --@bIsFromApp bit=null 
)                   
as                  
begin            
    
  
declare  @sBillingParty varchar(50) = null,   
 @sToCity varchar(50) = null,                  
 @sFromBranch varchar(50) = null,   
 @dCreatedDateTo varchar(50) = null ,                
 @sFromSiteId varchar(50) = null  ,               
 @sToSiteId varchar(50) = null,     
 @dCollectionDate Datetime2(7) = null    
  
             
declare @sLrIdSniffed varchar(50) = isnull(@sLrId, '%');                  
declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');            
declare @dCreatedDateSniffed  Datetime2(7) = isnull(@dCreatedDate, '2013-01-01');           
declare @dCollectionDateSniffed  Datetime2(7) = @dCollectionDate;           
          
declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');            
declare @sFromBranchSniffed varchar(50) = isnull(@sFromBranch, '%');                 
--declare @sConsignorSniffed varchar(200) = isnull(@sConsignor, -1);                  
--declare @sConsigneeSniffed varchar(200) = isnull(@sConsignee, -1);                  
--declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, -1);              
declare @dCreatedDateToSniffed  varchar(50)= isnull(@dCreatedDateTo, '9999-01-01');            
--declare @sFromSiteIdSniffed  varchar(50)= isnull(@sFromSiteId, '%');                  
--declare @sToSiteIdSniffed  varchar(50)= isnull(@sToSiteId, '%');                  
declare @nLoginUserRowIdSniffed int=@nLoginUser;          
          
  ---Fetch logged in user access class            
 declare @access_class_row_id int, @sAccessClass varchar(100);               
 
 select @access_class_row_id = user_role_map2user_role from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed                                  
 select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id           
             
 --Fetch party row_id associated with loggedin user            
 Declare @nLoginBusCust int=null, @nFM3PLBusCust int;          
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK) where contact_user2user=@nLoginUser            
            
         
            
--declare @nPageSizeSniffed int=@nPageSize;          
  IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT NULL                                           
BEGIN                                           
  DROP TABLE #T_LR_ID                          
END                            
create table #T_LR_ID(row_id int);          
          
          
INSERT INTO #T_LR_ID
select top (case when @nPageSize between 1 and 1000 then @nPageSize else 200 end)   -- one page            
 a.row_id           
from           
 tbl_lr_head a WITH (NOLOCK)   
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id             
 left join  tbl_bus_cust con WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id             
 left join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 left join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id 
 LEFT OUTER JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK) ON a.lr_vehicle2vehicle = vm.row_id

          
 where               
  (
        (@TabChoice = 'Closed' 
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477 ))
        )
        OR 
        (@TabChoice = 'Open' 
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477 ))
        )
	 )
	 --And (
  --      (@dFromDate is null And @dToDate is null)
  --  or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
  --  or  (@dFromDate is null And @dToDate is not null  And a.creation_dt <= @dToDate)
  --  or  (a.creation_dt between @dFromDate And @dToDate)
  --  )
  And (
    (@dFromDate is null And @dToDate is null)
    or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
    or  (@dFromDate is null And @dToDate is not null  And a.creation_dt < DATEADD(DAY, 1, @dToDate))
    or  (a.creation_dt >= @dFromDate And a.creation_dt < DATEADD(DAY, 1, @dToDate))
)
	and	(@dFromDate is not null or a.creation_dt >= '2023-01-01')   -- floor only when no From date; an explicit range can reach older CNs
  
  --AND  CAST(a.lr_id AS VARCHAR) = @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%'
 AND (@sLrIdSniffed = '%' OR CAST(a.lr_id AS VARCHAR) LIKE @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%' OR vm.rto_no LIKE '%' + @sLrIdSniffed + '%')

  --and ( @sConsignor =-1 or cor.row_id = @sConsignor)
  --and ( @sConsignee =-1 or con.row_id = @sConsignee)
  --and (a.lr_ops_status2app_elm = @sLrOpsStatus or -1= @sLrOpsStatus ) 
  and (@sConsignor = -1 or cor.row_id = @sConsignor)
and (@sConsignee = -1 or con.row_id = @sConsignee)
and (@sLrOpsStatus = -1 or a.lr_ops_status2app_elm = @sLrOpsStatus)

 -- and   a.creation_dt >= ISNULL(@dCreatedDate, '2023-01-01')

 and   a.creation_dt >= case when @dCreatedDatesniffed='1900-01-01 00:00:00.0000000' then '2025-01-01' else @dCreatedDatesniffed end                 
 and   a.creation_dt <= @dCreatedDateTosniffed   
 and   a.lr_created_at2branch = @nUserLoginBranch
 --and (@bIsFromApp is null or a.IsFromApp = @bIsFromApp)
 and   (@nBeforeRowId is null or a.row_id < @nBeforeRowId)   -- next page (load more on scroll)

   order by a.row_id desc          
CREATE CLUSTERED INDEX ix_TBL_INDENT_ROW_ID ON #T_LR_ID (row_id);          
             
 
SELECT TOP (case when @nPageSize between 1 and 1000 then @nPageSize else 200 end)   -- was TOP 200                
    a.row_id AS RowId, 
    a.lr_id AS [CN ID],    
	ISNULL(a.reference_no, '') AS [Manual CN ID	],
    '' AS [Indent Id], /* indent removed for this client */ 
    ISNULL(vm.rto_no, '') AS VehicleNo,    
	ISNULL(a.creation_dt, '') AS [Date],       
	ISNULL(a.expected_collection_date, '') AS ExpectedCollectionDate,  
	ISNULL(loc.[location], '') AS [Location],   
	ISNULL(bu.[business_unit], '') AS BusinessUnit,   
	ISNULL(cor.cust_name, '') AS Consignor,              
    ISNULL(con.cust_name, '') AS Consignee,            
    ISNULL(trans.cust_name, '') AS Transporter,
    ISNULL(a.location_source, 'None') AS [Status Source],
	ISNULL(a.gps_datetime, '') AS [Status Date Time], 
	Isnull(area.name,'') as CollectionAddress,
	Isnull(area1.name,'') as DeliveryAddress,
    ISNULL(j.[name], '') AS [Status], /* indent removed for this client */          
	 cast('' as datetime) AS [Actual Collection Date],        
     cast('' as datetime) AS [Actual Delivery Date] ,
	 '' AS [Action], 
	'' AS [Show POD],
   '' AS [url]           
 
 from #T_LR_ID lrrow join          
 tbl_lr_head a WITH (NOLOCK)  on lrrow.row_id=a.row_id          
 /* indent removed for this client */
 --inner join Carrier_data i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.indent_rowid2indent_head           
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id           
  left join  tbl_bus_cust con WITH (NOLOCK)  on con.row_id = a.lr_con2bc_cust           
   inner join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 inner join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id       
 left outer join TBL_VEHICLE_MASTER vm with(nolock) on a.lr_vehicle2vehicle  = vm.row_id     
  left outer join tbl_bus_cust trans WITH (NOLOCK)  on trans.row_id = a.transporter2bus_cust           
 left outer join tbl_business_unit bu WITH (NOLOCK)  on bu.row_id  =a.business_unit2business_unit           
 left outer join tbl_location loc WITH (NOLOCK)  on loc.row_id  =a.location2location           
           left join tbl_area area With (nolock) On area.row_id = a.lr_colled_at2area
		   left join tbl_area area1 with (nolock) On area1.row_id =a.lr_del_area2area
  /* indent removed for this client */
     left join TBL_APP_LIST_ELM ale WITH (NOLOCK)  on ale.row_id=a.tarriftype_trans2app_elm and  ale.list_elm2app_list=998435570  
	 --left join TBL_LHS_DET lhd with (nolock) on lhd.row_id2lr_head = a.row_id
	 --left join TBL_LAR_DETAILS lrd with (nolock) on lrd.lar_details2lR_head = a.row_id
 order by lrrow.row_id desc     
  
  

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_postSaveLrEntity') is not null drop function dbo.[lgt_sp_postSaveLrEntity];
go
CREATE PROCEDURE [dbo].[lgt_sp_postSaveLrEntity]                  
(    
 @nRowId int,  
@lIsNewEntry int= 1,  
@nLoginBranchRowId int,  
@sFinancialYear int,     
@sAddedRowIds varchar(max)= '0',   
@sDeletedRowIds varchar(max)= '',  
@sJsonEntity varchar(max),
@sIsManualCN BIT
)    
as                  
begin       
  
declare  @nGcIdScheme tinyint=2,                  
 @nFromBranchRowId int=268436380,                  
 @sAlfaCode varchar(10)='LR',                  
 @nNewLrRowId int=@nRowId,                  
 @sTempLrId varchar(50),                    
 @sUserEntryLrId varchar(50) = null,                   
 @sWalkinConsignor varchar(250) = null,                  
 @sWalkinConsignorPincode varchar(6) = null,                  
 @sWalkinConsignee varchar(250) = null,                  
 @sWalkinConsigneePincode varchar(6) = null,                   
 @nConsignorRowId int = null,                  
 @sConsignorGstNo varchar(15) = null,                  
 @nConsigneeRowId int = null,                  
 @sConsigneeGstNo varchar(15) = null,                   
 @nBillingPartyRowId int = null,                     
 @sBillingPartyGstNo varchar(15) = null,                    
 @lDirectPrint bit = 0,                  
 @sUserLoginId varchar(75) = null    
              
declare @nBr int             
  
BEGIN TRY                   
                  
   select @nBr = lr_created_at2branch from tbl_lr_head where row_id=@nNewLrRowId;   --lr_created_at2branch
   
   PRINT @nBr
 
  -- EXEC [dbo].[USP_TRACKING_SYSTEM] @nNewLrRowId ,@sUserLoginId ,  @nFromBranchRowId,@dept_id ,'BOOKING';              
END TRY              
BEGIN CATCH              
END CATCH  
   declare @nNewRowId int = 0;                  
     declare    @sNewLrId VARCHAR(30), @sNextLrIdHint  VARCHAR(30)           
                  
insert_linked_data:                  
   if (@lIsNewEntry = 1 )   
   begin  
    PRINT 'TEST'
 /* New LR id generated by way of GC scheme and now update it */        
    --declare @DOCNO varchar(20),@lrDt datetime= getdate();  
declare @GeneratedSeriesNumber VARCHAR(30), @IsManualCN BIT = 0, @ManualLrId VARCHAR(50);
  -- Manual CN (fixed 2026-10-24): .NET passes @sIsManualCN and has already inserted the typed
  -- number as lr_id. These used to be read with JSON_VALUE(@sJsonEntity, '$.LrHead...'), which is
  -- always NULL because the serialized property is 'lrHead' and JSON paths are case-sensitive,
  -- so every manual CN number was overwritten by lgt_sp_GetSeriesNumber_LR.
  SELECT @IsManualCN = isnull(@sIsManualCN, 0), @ManualLrId = ltrim(rtrim(lr_id)) FROM tbl_lr_head WHERE row_id = @nNewLrRowId;
PRINT @nBr
	if (@IsManualCN = 1)
     begin
         set @sNewLrId = @ManualLrId;
         -- A typed CN number that is already used is refused, never saved twice.
         if exists (select 1 from tbl_lr_head with (nolock) where lr_id = @sNewLrId and row_id <> @nNewLrRowId)
         begin
             raiserror('CN No %s already exists. Enter a different CN number.', 16, 1, @sNewLrId);
             return;
         end
     end
	 else
	 begin
		exec lgt_sp_GetSeriesNumber_LR @nBr,@GeneratedSeriesNumber out
		PRINT @GeneratedSeriesNumber
		select @sNewLrId =@GeneratedSeriesNumber; 
	end
	if (@sNewLrId is null or ltrim(rtrim(@sNewLrId)) = '')
    begin
        raiserror('LR_ID generation failed. Cannot save.', 16, 1);
        return;
    end
	print 'test1'
 update tbl_lr_head                  
  set lr_id =  @sNewLrId    , 
  lr_created_for2account=268435457,
  --createdDate =  getdate () ,                
  --creation_dt = case when isnull(is_autolr,0)=1 then creation_dt else CAST( getdate () as date)    end    
 -- lr_created_at2branch=(select  branch_id2branch from tbl_location loc where loc.row_id=location2location),
  lr_state2app_elm = 268435468,
  lr_ops_status2app_elm=268435473  
 where row_id = @nNewLrRowId;                
             	print 'test1'
				print 'Final LR_ID saved into tbl_lr_head: ' + @sNewLrId;

   end          
       PRINT 'TEST1'    
/* indent removed for this client */
           
                  
 if (len(isNull(@sConsignorGstNo, '')) > 0)                  
  update tbl_bus_cust                  
  set billing_party_gst_no = @sConsignorGstNo , updateDate = sysdatetime()                  
  where row_id = @nConsignorRowId;                     
                  
 if (len(isNull(@sConsigneeGstNo, '')) > 0)                  
update tbl_bus_cust                  
  set billing_party_gst_no = @sConsigneeGstNo , updateDate = sysdatetime()                  
  where row_id = @nConsigneeRowId;                     
                    
 if (len(isNull(@sBillingPartyGstNo, '')) > 0)                  
  update tbl_bus_cust                  
  set billing_party_gst_no = @sBillingPartyGstNo , updateDate = sysdatetime()                  
  where row_id = @nBillingPartyRowId;   
  
--update tbl_lr_head
--set lr_current_br2site = lr_to2branch
--where row_id = @nNewLrRowId
--  and lr_current_br2site is null;


                  
 --if (@lIsShowParkedVehicles > 0) exec jwf_sp_lr_updateParkingMaster @nLrRowId = @nNewLrRowId;                   
                 
   --Apply coontract rate              
 --exec jwf_sp_lr_ApplyContract  @nLrRowId= @nNewLrRowId              
    -- exec usp_update_Stuff_Col_data 'LR',@nNewLrRowId           
normal_exit:                  
 select @sNewLrId as SavedGcId, @sNextLrIdHint as NextGcIdHint;                   
  /* indent removed for this client */
       
            
               
              
--begin               
--exec  [dbo].[sp_InsertUpdateLog_LrEntry]   @scall_type='LR', @nLrEntryRowId=@nNewLrRowId             
 --exec jwf_sp_lr_ewaybill_inser_update @nNewLrRowId ;            
--end              
    --exec jwf_lr_remove_duplicate_charges @nLrRowId= @nNewLrRowId                 
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_ResolveEwayBillEntities') is not null drop function dbo.[lgt_sp_ResolveEwayBillEntities];
go

/*
	lgt_sp_ResolveEwayBillEntities

	Takes the Data node of an /api/ExternalAPI/GetEwayBill response and turns the
	free-text party names the portal returns into the Code + Text object
	references the CN Entry screen binds to. Item product names are returned as
	PartNo values and are deliberately not inserted into an item master.

	Consignor and consignee are matched on GSTIN first (that is the only value the
	portal guarantees is stable), then on trimmed name. A party that matches
	nothing is created in tbl_bus_cust with its address in tbl_address, both
	stamped IsAutoCreatedFromEway = 1 so these rows stay separable from the ones a
	human keyed in.

	Returns two result sets:
	  1. one head row
	  2. one row per ItemList entry

	@json is serialized PascalCase, matching EwayBillUtility.Core's EwayBillDetails.

	-- exec lgt_sp_ResolveEwayBillEntities '{"EwayBillNo":"242212276606"}', 268435457, 268436362, 1
*/
create procedure lgt_sp_ResolveEwayBillEntities
(
	@json nvarchar(max),
	@nBusAccRowId int,
	@nLoginBranchRowId int = 0,
	@lCreateMissingParties bit = 1
)
as
set nocount on;
begin try

	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;

	declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @dNow datetime2 = sysdatetime();

	/* A party arriving from an eway bill is a walk-in until someone reviews it, so
	   it is created as WALK-IN_ENQ.

	   bc_type2app_elm has to hold a real tbl_app_list_elm row:
	   lgt_sp_Select_ConsignorParty and its consignee twin INNER JOIN that table,
	   so a party created with a null type is stored correctly and is still
	   invisible in every consignor / consignee combo - which looks exactly like
	   the insert never happened.

	   The elm_ref is looked up directly as well as through the CUSTOMER_TYPES
	   list, because the list that owns this element is not named CUSTOMER_TYPES in
	   every deployment. */
	declare @nAutoPartyTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');

	if @nAutoPartyTypeRowId <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = e.row_id
		from tbl_app_list_elm e
		where ltrim(rtrim(isnull(e.elm_ref,''))) = 'WALK-IN_ENQ.'
		order by e.row_id;
	end;

	/* Last resort: whatever the parties already on this account use, which is by
	   definition a value the combos accept. */
	if isnull(@nAutoPartyTypeRowId, 0) <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = bc.bc_type2app_elm
		from tbl_bus_cust bc
		inner join tbl_app_list_elm e on bc.bc_type2app_elm = e.row_id
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		group by bc.bc_type2app_elm
		order by count(*) desc;
	end;

	if isnull(@nAutoPartyTypeRowId, 0) <= 0 set @nAutoPartyTypeRowId = null;

	----------------------------------------------------------------------------
	-- 1. Shred the head
	----------------------------------------------------------------------------
	declare
		@sEwayBillNo varchar(30), @sEwayBillDate varchar(40), @sValidUpto varchar(40),
		@sDocNo varchar(50), @sDocDate varchar(40),
		@nTotInvValue float,
		@sFromGstin varchar(50), @sFromTrdName varchar(200),
		@sFromAddr1 varchar(500), @sFromAddr2 varchar(500),
		@sFromPlace varchar(200), @sFromPincode varchar(10),
		@sToGstin varchar(50), @sToTrdName varchar(200),
		@sToAddr1 varchar(500), @sToAddr2 varchar(500),
		@sToPlace varchar(200), @sToPincode varchar(10),
		@sTransporterId varchar(50), @sTransporterName varchar(200),
		@sVehicleNo varchar(50), @sStatus varchar(50);

	/* json_value, not openjson ... with: openjson needs database compatibility
	   level 130, and older client databases (WEBTRANS_SWAYAMBHUUAT is 100) reject
	   the whole procedure. json_value works at any level. */
	select
		@sEwayBillNo = ltrim(rtrim(isnull(json_value(@json, '$.EwayBillNo'),''))),
		@sEwayBillDate = json_value(@json, '$.EwayBillDate'),
		@sValidUpto = json_value(@json, '$.ValidUpto'),
		@sDocNo = ltrim(rtrim(isnull(json_value(@json, '$.DocNo'),''))),
		@sDocDate = json_value(@json, '$.DocDate'),
		@nTotInvValue = cast(json_value(@json, '$.TotInvValue') as float),
		@sFromGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.FromGstin'),'')))),
		@sFromTrdName = ltrim(rtrim(isnull(json_value(@json, '$.FromTrdName'),''))),
		@sFromAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr1'),''))),
		@sFromAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr2'),''))),
		@sFromPlace = ltrim(rtrim(isnull(json_value(@json, '$.FromPlace'),''))),
		@sFromPincode = ltrim(rtrim(isnull(json_value(@json, '$.FromPincode'),''))),
		@sToGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.ToGstin'),'')))),
		@sToTrdName = ltrim(rtrim(isnull(json_value(@json, '$.ToTrdName'),''))),
		@sToAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr1'),''))),
		@sToAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr2'),''))),
		@sToPlace = ltrim(rtrim(isnull(json_value(@json, '$.ToPlace'),''))),
		@sToPincode = ltrim(rtrim(isnull(json_value(@json, '$.ToPincode'),''))),
		@sTransporterId = ltrim(rtrim(isnull(json_value(@json, '$.TransporterId'),''))),
		@sTransporterName = ltrim(rtrim(isnull(json_value(@json, '$.TransporterName'),''))),
		@sVehicleNo = ltrim(rtrim(isnull(json_value(@json, '$.VehicleNo'),''))),
		@sStatus = ltrim(rtrim(isnull(json_value(@json, '$.Status'),'')));

	if isnull(@sEwayBillNo,'') = ''
	begin
		raiserror('Eway bill payload carries no EwayBillNo.', 16, 1) with nowait;
		return;
	end;

	/* The portal writes 'URP' (unregistered person) where a party has no GST
	   registration. That is a marker, not a number: matching on it would tie
	   every unregistered consignee in the system to the same party record, and
	   storing it would put 'URP' in billing_party_gst_no. Anything that is not
	   15 characters is treated the same way. */
	if @sFromGstin = 'URP' or len(@sFromGstin) <> 15 set @sFromGstin = '';
	if @sToGstin = 'URP' or len(@sToGstin) <> 15 set @sToGstin = '';

	----------------------------------------------------------------------------
	-- 2. Resolve (and if asked, create) the two parties
	--    Both sides go through one table so the match/create rules cannot drift
	--    apart between consignor and consignee.
	----------------------------------------------------------------------------
	create table #aParties
	(
		Side varchar(3) primary key,      -- COR = consignor, CON = consignee
		Gstin varchar(50),
		TrdName varchar(200),
		Addr1 varchar(500),
		Addr2 varchar(500),
		Place varchar(200),
		Pincode varchar(10),
		PartyCode int null,
		PartyText varchar(200) null,
		AddressCode int null,
		AreaCode int null,
		AreaText varchar(100) null,
		IsNewParty bit not null default(0)
	);

	insert into #aParties (Side, Gstin, TrdName, Addr1, Addr2, Place, Pincode)
	values
		('COR', @sFromGstin, @sFromTrdName, @sFromAddr1, @sFromAddr2, @sFromPlace, @sFromPincode),
		('CON', @sToGstin,  @sToTrdName,  @sToAddr1,  @sToAddr2,  @sToPlace,  @sToPincode);

	/* Match on GSTIN. nchar(160) is a non-breaking space; the portal and some
	   legacy imports both leave them inside stored GST numbers. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.Gstin <> ''
		  and upper(replace(ltrim(rtrim(isnull(bc.billing_party_gst_no,''))), nchar(160), '')) = p.Gstin
		order by bc.row_id
	) bc;

	/* Fall back to an exact name match for parties recorded before GST capture. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.TrdName <> ''
		  and ltrim(rtrim(isnull(bc.cust_name,''))) = p.TrdName
		order by bc.row_id
	) bc
	where p.PartyCode is null;

	----------------------------------------------------------------------------
	-- 2b. Create whatever is still unmatched
	----------------------------------------------------------------------------
	if @lCreateMissingParties = 1
	   and exists (select 1 from #aParties where PartyCode is null and (TrdName <> '' or Gstin <> ''))
	begin
		/* Refuse to write a party the combos would then hide, rather than leave a
		   row that looks stored but never appears. */
		if @nAutoPartyTypeRowId is null
		begin
			raiserror('Cannot create a party from this eway bill: no usable customer type exists. Populate the CUSTOMER_TYPES app list.', 16, 1) with nowait;
			return;
		end;

		declare @sSide varchar(3), @nNewPartyRowId int, @nNewAddressRowId int;
		declare @sName varchar(200), @sGst varchar(50), @sL1 varchar(500), @sL2 varchar(500), @sPin varchar(10);
		declare @nAreaRowId int, @nCityRowId int, @nDistrictRowId int, @nStateRowId int, @nCountryRowId int;

		declare oPartyCursor cursor local fast_forward for
			select Side, TrdName, Gstin, Addr1, Addr2, Pincode
			from #aParties
			where PartyCode is null
			  and (TrdName <> '' or Gstin <> '');

		open oPartyCursor;
		fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;

		while @@fetch_status = 0
		begin
			if @sName = '' set @sName = @sGst;

			select
				@nAreaRowId = null, @nCityRowId = null,
				@nDistrictRowId = null, @nStateRowId = null, @nCountryRowId = null;

			select top (1)
				@nAreaRowId = area.row_id,
				@nCityRowId = city.row_id,
				@nDistrictRowId = district.row_id,
				@nStateRowId = state.row_id,
				@nCountryRowId = country.row_id
			from TBL_AREA area
			left join TBL_CITY city on area.area_belongs2city = city.row_id
			left join TBL_DISTRICT district on city.city2district = district.row_id
			left join TBL_STATE state on district.district2state = state.row_id
			left join TBL_COUNTRY country on state.state2country = country.row_id
			where @sPin <> '' and area.pincode = @sPin
			order by area.row_id;

			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_bus_cust', @nNewRowId = @nNewPartyRowId output;
			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_address',  @nNewRowId = @nNewAddressRowId output;

			/* address2bus_cust is what the consignee combo joins on, bc2primary_addr
			   what the consignor combo joins on, so both are set and point at each
			   other. */
			insert into tbl_address
			(
				row_id, line1, line2, pincode,
				address2area, address2city, address2district, address2state, address2country,
				address2bus_cust, party2bus_cust,
				isprimary, isbilling, active, gst_cust_wise,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewAddressRowId, nullif(@sL1,''), nullif(@sL2,''), nullif(@sPin,''),
				@nAreaRowId, @nCityRowId, @nDistrictRowId, @nStateRowId, @nCountryRowId,
				@nNewPartyRowId, @nNewPartyRowId,
				1, 1, 'ACTIVE', nullif(@sGst,''),
				1, @dNow, @dNow
			);

			/* is_sbp must be 0, not null: the consignee combo filters on
			   isnull(is_sbp,0) < 1 and the flags below are read by the combos and
			   the billing logic, so they are set explicitly rather than left null
			   for something downstream to interpret. An eway-bill walk-in gets no
			   credit until a human reviews it.

			   tbl_bus_cust.gst_cust_wise is an int flag (0 on existing parties), not
			   the GST number - writing the GSTIN there failed with "Conversion failed
			   when converting the varchar value ... to data type int". The GSTIN goes
			   to billing_party_gst_no and to tbl_address.gst_cust_wise (varchar). */
			insert into tbl_bus_cust
			(
				row_id, cust_name, cust_name_lgl,
				bc2primary_addr, bc_billing2address,
				bc_type2app_elm, bc_status2app_elm,
				cust_belongs2bus_ac, bus_cust_belongs2branch,
				billing_party_gst_no, gst_cust_wise, is_gst_applicable,
				is_sbp, iscreditallowed, is_contract, cash_on_sale,
				stax_app_to2app_elm, credit_period, credit_amount,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewPartyRowId, @sName, @sName,
				@nNewAddressRowId, @nNewAddressRowId,
				@nAutoPartyTypeRowId, @nActiveRowId,
				@nBusAccRowId, nullif(@nLoginBranchRowId,0),
				nullif(@sGst,''), 0, case when @sGst <> '' then 1 else 0 end,
				0, 0, 0, 0,
				0, 0, 0,
				1, @dNow, @dNow
			);

			update #aParties
				set PartyCode = @nNewPartyRowId,
					PartyText = @sName,
					AddressCode = @nNewAddressRowId,
					IsNewParty = 1
			where Side = @sSide;

			fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;
		end;

		close oPartyCursor;
		deallocate oPartyCursor;
	end;

	/* Collection / delivery area comes off the pincode regardless of whether the
	   party was matched or created, so an existing party still drives the route. */
	/* From Location comes from the consignor's pincode, To Location from the
	   consignee's - FromPincode / ToPincode on the eway bill, matched against
	   TBL_AREA.pincode.

	   Several areas commonly share one pincode, so the portal's FromPlace /
	   ToPlace breaks the tie: an exact area-name match wins, then a name that
	   starts with the place, and only then the lowest row_id for that pincode.
	   Without this, 440023 silently resolved to whichever Nagpur area happened to
	   have the smallest row_id. */
	update p
		set p.AreaCode = area.row_id,
			p.AreaText = ltrim(rtrim(isnull(area.name,'')))
	from #aParties p
	cross apply
	(
		select top (1) area.row_id, area.name
		from TBL_AREA area
		where p.Pincode <> '' and area.pincode = p.Pincode
		order by
			case
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) = p.Place then 0
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) like p.Place + '%' then 1
				when p.Place <> '' and p.Place like ltrim(rtrim(isnull(area.name,''))) + '%' then 2
				else 3
			end,
			area.row_id
	) area;

	----------------------------------------------------------------------------
	-- 3. Head result set
	----------------------------------------------------------------------------
	select
		@sEwayBillNo                                     as EwayBillNo,
		case when isdate(@sEwayBillDate) = 1 then convert(datetime2, @sEwayBillDate) end           as EwayBillDate,
		case when isdate(@sValidUpto) = 1 then convert(datetime2, @sValidUpto) end              as EwayBillValidupto,
		@sDocNo                                          as DocNo,
		case when isdate(@sDocDate) = 1 then convert(datetime2, @sDocDate) end                as DocDate,
		isnull(@nTotInvValue, 0)                         as TotalInvoiceValue,
		@sTransporterId                                  as TransporterId,
		@sTransporterName                                as TransporterName,
		@sVehicleNo                                      as VehicleNo,
		@sStatus                                         as EwayBillStatus,

		cor.PartyCode                                    as ConsignorCode,
		cor.PartyText                                    as ConsignorText,
		cor.Gstin                                        as ConsignorGstNo,
		cor.IsNewParty                                   as ConsignorIsNew,
		cor.AddressCode                                  as ConsignorAddressCode,
		ltrim(rtrim(cor.Addr1 + ' ' + cor.Addr2))        as ConsignorAddress,
		cor.AreaCode                                     as CollectionAreaCode,
		cor.AreaText                                     as CollectionAreaText,
		cor.Pincode                                      as ConsignorPincode,
		cor.Place                                        as ConsignorPlace,

		con.PartyCode                                    as ConsigneeCode,
		con.PartyText                                    as ConsigneeText,
		con.Gstin                                        as ConsigneeGstNo,
		con.IsNewParty                                   as ConsigneeIsNew,
		con.AddressCode                                  as ConsigneeAddressCode,
		ltrim(rtrim(con.Addr1 + ' ' + con.Addr2))        as ConsigneeAddress,
		con.AreaCode                                     as DeliveryAreaCode,
		con.AreaText                                     as DeliveryAreaText,
		con.Pincode                                      as ConsigneePincode,
		con.Place                                        as ConsigneePlace
	from (select * from #aParties where Side = 'COR') cor
	cross join (select * from #aParties where Side = 'CON') con;

	----------------------------------------------------------------------------
	-- 4. Items. ProductName is the CN detail PartNo. No item master/list rows are
	-- created from external E-Way Bill data.
	----------------------------------------------------------------------------
	create table #aItems
	(
		ItemNo int,
		ProductName varchar(500),
		ProductDesc varchar(500),
		HsnCode varchar(30),
		Quantity float,
		QtyUnit varchar(30),
		TaxableAmount float
	);

	-- One json_query per array element instead of openjson (compatibility level 130).
	declare @nItem int = 0, @sItem nvarchar(max);
	while 1 = 1
	begin
		set @sItem = json_query(@json, '$.ItemList[' + cast(@nItem as varchar(10)) + ']');
		if @sItem is null break;

		insert into #aItems (ItemNo, ProductName, ProductDesc, HsnCode, Quantity, QtyUnit, TaxableAmount)
		values
		(
			cast(json_value(@sItem, '$.ItemNo') as int),
			json_value(@sItem, '$.ProductName'),
			json_value(@sItem, '$.ProductDesc'),
			json_value(@sItem, '$.HsnCode'),
			cast(json_value(@sItem, '$.Quantity') as float),
			json_value(@sItem, '$.QtyUnit'),
			cast(json_value(@sItem, '$.TaxableAmount') as float)
		);

		set @nItem = @nItem + 1;
	end;

	select
		@sEwayBillNo                                  as EwayBillNo,
		t.ItemNo                                      as ItemNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductName,''))),''), isnull(t.ProductDesc,'')))) as PartNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductDesc,''))),''), isnull(t.ProductName,'')))) as ItemDescription,
		t.HsnCode                                     as HsnCode,
		isnull(t.Quantity, 0)                         as ItemQty,
		@sDocNo                                       as InvoiceNo,
		isnull(t.TaxableAmount, 0)                    as InvoiceAmount
	from #aItems t
	order by t.ItemNo;

	drop table #aItems;
	drop table #aParties;

end try
begin catch
	if cursor_status('local','oPartyCursor') >= 0
	begin
		close oPartyCursor;
		deallocate oPartyCursor;
	end;
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_Select_ConsignorParty') is not null drop function dbo.[lgt_sp_Select_ConsignorParty];
go
-- lgt_sp_Select_ConsignorParty    200 ,'%','%%','','',268436333,268435457
CREATE PROCEDURE lgt_sp_Select_ConsignorParty              
(            
    @nTopRows int ,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as      
set NoCount on;
begin try  
if @nTopRows <=0  set @nTopRows= 1000;
    -- Search by GSTIN (2026-10-27): the typed text without % / spaces, used as a GSTIN fragment only
    -- when it has 4+ characters and a digit, so plain name searches behave exactly as before.
    declare @sGstTerm varchar(30) = upper(replace(replace(replace(isnull(@sUserSearchText, ''), '%', ''), ' ', ''), nchar(160), ''));
    if len(@sGstTerm) < 4 or @sGstTerm not like '%[0-9]%' set @sGstTerm = '';

    Declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
	Declare @nCorporateRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');
    Declare @nWalkInRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');
    --Declare @nCustRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');

    Declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    Declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    Declare @nAreaRowId int = 0, @nDistrictRowId int = 0; 

   Create table #aResultData 
        (
            Code int primary key,
            Text varchar(200),
            OrderText varchar(10),
            CustType varchar(50),
            AddressCode int,
            AddressText varchar(400),
            AreaText varchar(100),
            AreaCode int,
            CityText varchar(100),
            CityCode int,
            BillingStationCode int,
            IsCreditAllowed bit,
            ServiceTaxByCode int,
            BillingPartyGstNo varchar(50),
            GstNo varchar(50)
        );

        insert into #aResultData
        (
            Code,Text,OrderText,CustType,AddressCode,AddressText,AreaCode,AreaText,CityCode,CityText,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo	
        )
        select top (2000)
				bc.row_id,                     
				bc.cust_name,                  
				left(bc.cust_name, 3),         
				a.name,            
				bc.bc2primary_addr,            -- AddressCode
				NULL,                          -- AddressText
				NULL,                          -- AreaCode
				NULL,                          -- AreaText
				NULL,                          -- CityCode
				NULL,                          -- CityText
				bc.billing_station2branch,     
				bc.iscreditallowed,            
				isnull(bc.stax_app_to2app_elm,0), 
				bc.billing_party_gst_no        
        from tbl_bus_cust bc
		inner join TBL_APP_LIST_ELM a on bc.bc_type2app_elm=a.row_id
        where bc.bc_status2app_elm = @nActiveRowId
          and bc.cust_belongs2bus_ac = @nLoggedInBusAccRowId
          and ( @sUserSearchText is null  or @sUserSearchText = '' or bc.cust_name LIKE @sUserSearchText + '%'
               or (@sGstTerm <> '' and (upper(replace(isnull(bc.billing_party_gst_no, ''), nchar(160), '')) like '%' + @sGstTerm + '%'
                 or exists (select 1 from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = bc.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%'))))
        order by bc.cust_name;

		

						update r
							set
								AddressText = isnull(a.line1, '') + isnull(a.line2, ''),
								AreaCode    = a.address2area,
								AreaText    = ar.name,
								CityCode    = a.address2city,
								CityText    = c.city_name
							from #aResultData r
							inner join tbl_address a
								on a.row_id = r.AddressCode
							left join tbl_area ar
								on ar.row_id = a.address2area
							left join tbl_city c
								on c.row_id = a.address2city;
        update r set GstNo = coalesce(
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where @sGstTerm <> '' and g.gst_no2buscust = bc.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%' order by g.row_id),
            nullif(ltrim(rtrim(bc.billing_party_gst_no)), ''),
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = bc.row_id and len(ltrim(rtrim(g.gstcust_no))) = 15 order by g.row_id))
        from #aResultData r join tbl_bus_cust bc on bc.row_id = r.Code;



        select
            Code,
            Text,
            OrderText,
            CustType,
            AddressCode,
            AddressText,
            AreaText,
            AreaCode,
            CityText,
            CityCode,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo,
            GstNo
        from #aResultData
        order by Text;
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;  

 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectConsignorParty') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectConsignorParty;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_selectArea_Party_Master') is not null drop function dbo.[lgt_sp_selectArea_Party_Master];
go
CREATE procedure [dbo].[lgt_sp_selectArea_Party_Master]     --- lgt_sp_selectArea_Party_Master 12000,'%SAYYED NAGAR HADAPSAR 411028%','',''      
(                          
 @nTopRows int,                          
 @sUserSearchText varchar(30)='%',                          
 @sUmbrellaSearchText varchar(30)='%',                          
 @sExcludeRowIds varchar(2000)                     
 --@sRowId int                      
)        
                     
as                              
begin try                              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
    
 select top 2000                          
  a.row_id as Code,     
  (a.name +' '+ a.pincode) as Text ,    
  -- +isnull( a.pincode ,'')as pincode,    
  a.pincode as pincode,    
  d.row_id as district_Code,    
  d.district_name as districtname_Text,    
  st.row_id as state_Code,    
  st.state_name as state_Text,    
  ct.row_id as city_Code,    
  ct.city_name as cityname_Text,    
  country.row_id as country_Code,    
  country.country_name as country_Text    
    
    
  from tbl_area a    
          
    inner  JOIN     --left      
            TBL_CITY ct ON a.area_belongs2city  = ct.row_id   
     inner JOIN        --left   
            TBL_DISTRICT d ON ct.city2district = d.row_id    
 inner join     --left    
   tbl_state st on d.district2state = st.row_id     
 inner join     --left    
   TBL_COUNTRY country on st.state2country = country.row_id    
      
 where ( @sUserSearchText = '' or @sUserSearchText = '%' or a.name LIKE '%' + @sUserSearchText + '%' or a.pincode LIKE '%' + @sUserSearchText + '%')              
  order by name              
goto Normal_Exit;           
                        
Custom_Error_Exit:                          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                           
Normal_Exit:                
                        
end try                              
begin catch                               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                          
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectBranch') is not null drop function dbo.[lgt_sp_SelectBranch];
go
-- lgt_sp_SelectBranch 200,'%','','',''       
CREATE PROCEDURE lgt_sp_SelectBranch        
  @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int =null      
AS        
                   
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where      
     branch_name like @sUserSearchText        
  order by branch_name    
      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectBranch_Vehicle_Tat') is not null drop function dbo.[lgt_sp_SelectBranch_Vehicle_Tat];
go
CREATE procedure [dbo].[lgt_sp_SelectBranch_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectConsigneeParty') is not null drop function dbo.[lgt_sp_SelectConsigneeParty];
go
-- lgt_sp_SelectConsigneeParty 2000,'%','%%','','',268436333,268435457
CREATE PROCEDURE lgt_sp_SelectConsigneeParty              
(            
    @nTopRows int,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as              
begin try
    -- Search by GSTIN (2026-10-27): the typed text without % / spaces, used as a GSTIN fragment only
    -- when it has 4+ characters and a digit, so plain name searches behave exactly as before.
    declare @sGstTerm varchar(30) = upper(replace(replace(replace(isnull(@sUserSearchText, ''), '%', ''), ' ', ''), nchar(160), ''));
    if len(@sGstTerm) < 4 or @sGstTerm not like '%[0-9]%' set @sGstTerm = '';            
        
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    declare @nAreaRowId int = 0, @nDistrictRowId int = 0;              
    declare @nActiveRowId int = (
        select TOP 1 b.row_id
        from tbl_app_list_elm b
        where b.elm_ref = 'ACTIVE'
    );                             
  
    declare @aCustTypes table (RowId int, CustType varchar(1));                 
        
    insert into @aCustTypes (RowId, CustType)    
    select row_id,
       CASE WHEN elm_ref = 'CORPORATE_CUSTOMER' THEN 'C'
            WHEN elm_ref = 'WALK-IN_ENQ.' THEN 'W'
       END
from tbl_app_list_elm
where elm_ref in ('WALK-IN_ENQ.','CORPORATE_CUSTOMER');                  
              
      ;WITH CustTypeLookup AS
    (
        SELECT CustType,
               MIN(RowId) AS RowId      -- guarantees only ONE RowId per type
        FROM @aCustTypes
        GROUP BY CustType
    )
    select top (2000)     
        a.row_id as Code,   
        a.cust_name as Text,     
        left(a.cust_name,3) as OrderText,             
        case               
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'C')) then 'Corporate'              
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'W')) then 'Walk In'              
        end as CustType,                       
        b.row_id as AddressCode,   
       -- b.line1 as AddressText,   
     RTRIM(
    COALESCE(b.line1, '') +
    CASE WHEN b.line1 IS NOT NULL AND b.line2 IS NOT NULL THEN ', ' ELSE '' END +
    COALESCE(b.line2, '')
) AS AddressText
,  
  area.name AS AreaText,   
  area.row_id AS AreaCode,   
  city.city_name as CityText,  
  city.row_id as CityCode,  
  
        a.billing_station2branch as BillingStationCode,   
        a.iscreditallowed as IsCreditAllowed,   
        isnull(a.stax_app_to2app_elm,0) as ServiceTaxByCode,              
        a.billing_party_gst_no as BillingPartyGstNo,
        coalesce(
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where @sGstTerm <> '' and g.gst_no2buscust = a.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%' order by g.row_id),
            nullif(ltrim(rtrim(a.billing_party_gst_no)), ''),
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = a.row_id and len(ltrim(rtrim(g.gstcust_no))) = 15 order by g.row_id)) as GstNo,              
        (select top 1 isnull(d.name,'')   
         from tbl_app_list_elm d   
         where d.row_id = a.buss_type2app_list_elm) as PartyBusinessType,              
        a.bus_cust_belongs2branch as Branch_code,  
  branch.branch_name as Branch_Text  
  FROM tbl_bus_cust a  
    LEFT JOIN TBL_ADDRESS b ON b.address2bus_cust = a.row_id  -- Join with address based on party2bus_cust  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area -- Join to fetch Area Address  
 LEFT JOIN TBL_CITY city ON city.row_id = b.address2city  
 LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch  
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id                
    where isnull(a.is_sbp, 0) < 1              
      and c.row_id = @nActiveRowId    
   AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  -- Show all data if @nCustomer is 0  
      and a.cust_belongs2bus_ac = @nLoggedInBusAccRowId    
   and a.bc_type2app_elm in (select RowId from @aCustTypes where CustType in ('W', 'C'))  
      and (a.cust_name like @sUserSearchText
           or (@sGstTerm <> '' and (upper(replace(isnull(a.billing_party_gst_no, ''), nchar(160), '')) like '%' + @sGstTerm + '%'
                 or exists (select 1 from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = a.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%'))));            
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectCustomerMulti') is not null drop function dbo.[lgt_sp_SelectCustomerMulti];
go
-- exec [lgt_sp_SelectCustomerMulti] 200,'%','','',0,'268435552,268575195'
CREATE procedure [dbo].[lgt_sp_SelectCustomerMulti]        
(                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000) ,                 
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)      
                   
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
   declare @CustRowId int;
  select @CustRowId= row_id from TBL_APP_LIST_ELM where name like '%Corporate Customer%'
  --select @CustRowId
	  select  a.row_id as Code, a.cust_name as Text from tbl_bus_cust a  
	    -- left JOIN tbl_app_list_elm c ON a.bc_type2app_elm = c.row_id   

	  where  a.row_id in (select warehouse2bus_cust from tbl_warehouseStock) and a.bc_type2app_elm = @CustRowId
	      and (
            ISNULL(@ExcludeCode, '') = ''
            OR a.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
       
        AND a.cust_name LIKE @sUserSearchText
    ORDER BY a.cust_name;

goto Normal_Exit;         
                      
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                         
Normal_Exit:              
                      
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectItemsCn') is not null drop function dbo.[lgt_sp_SelectItemsCn];
go
-- lgt_sp_SelectItemsCn 500,'%','','',''       
  
CREATE PROCEDURE lgt_sp_SelectItemsCn        
  @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int =null      
AS        
                   
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      
 select top (@nTopRows)                  
  applst.row_id as Code, applst.name as Text  
  from TBL_APP_LIST_ELM applst         
  where      
     applst.name like @sUserSearchText 
	 And applst.list_elm2app_list = 268435480
  order by applst.name    
      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectPartyForIndent') is not null drop function dbo.[lgt_sp_SelectPartyForIndent];
go
-- lgt_sp_SelectPartyForIndent 1500,'%','%%','','',268436333,268435457
CREATE PROCEDURE lgt_sp_SelectPartyForIndent            
(          
    @nTopRows INT,                         
    @sUserSearchText VARCHAR(30),     
    @sUmbrellaSearchText VARCHAR(30),                        
    @sExcludeRowIds VARCHAR(2000),  
    @nCustomer INT = 0,
    @sLoginBranchRowId INT = 0,  
    @nLoggedInBusAccRowId INT = 268435457       
)               
AS            
BEGIN TRY          
      
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT, @sCustomErrMsg VARCHAR(255) = '';                                  
    DECLARE @nRowCount INT = 0, @nStartRow INT = 0, @nEndRow INT = 0, @nNoOfPages INT = 0, @nEffectivePageNo INT = 0;             
    DECLARE @nAreaRowId INT = 0, @nDistrictRowId INT = 0;            

    DECLARE @nActiveRowId INT = ( 
        SELECT top 1 b.row_id   
        FROM tbl_app_list_elm b
        JOIN tbl_app_list a ON b.list_elm2app_list = a.row_id  
        WHERE b.elm_ref = 'ACTIVE'
		AND a.name = 'Object Status'
    );             

    DECLARE @aCustTypes TABLE (RowId INT, CustType VARCHAR(1));               
      
    INSERT INTO @aCustTypes  
    SELECT top 1 b.row_id, LEFT(b.elm_ref, 1)  
    FROM tbl_app_list a
    JOIN tbl_app_list_elm b ON b.list_elm2app_list = a.row_id            
    WHERE a.name = 'Account Types'          
      AND b.elm_ref IN ('CORPORATE_CUSTOMER');                

    SELECT TOP (@nTopRows)   
        a.row_id AS Code, 
        a.cust_name AS Text,   
        LEFT(a.cust_name, 3) AS OrderText,           
        CASE             
            WHEN (a.bc_type2app_elm In (SELECT top 1 RowId FROM @aCustTypes WHERE CustType = 'C')) THEN 'Corporate'            
        END AS CustType,                     
        b.row_id AS AddressCode, 
        LTRIM(RTRIM(ISNULL(b.line1, '') + CASE WHEN b.line2 IS NULL OR b.line2 = '' THEN '' ELSE ', ' + b.line2 END)) AS AddressText,
        area.name AS AreaText, 
        area.row_id AS AreaCode, 
        city.city_name AS CityText,
        city.row_id AS CityCode,
        a.billing_station2branch AS BillingStationCode, 
        a.iscreditallowed AS IsCreditAllowed, 
        ISNULL(a.stax_app_to2app_elm, 0) AS ServiceTaxByCode,            
        a.billing_party_gst_no AS BillingPartyGstNo,            
        (SELECT TOP 1 ISNULL(d.name, '') 
         FROM tbl_app_list_elm d 
         WHERE d.row_id = a.buss_type2app_list_elm) AS PartyBusinessType,            
        a.bus_cust_belongs2branch AS Branch_code,
        branch.branch_name AS Branch_Text
    FROM tbl_bus_cust a
    LEFT JOIN TBL_ADDRESS b ON b.row_id = a.bc2primary_addr  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area
    LEFT JOIN TBL_CITY city ON city.row_id = area.area_belongs2city
    LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id              
    WHERE ISNULL(a.is_sbp, 0) < 1            
        AND c.row_id = @nActiveRowId  
      --AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  
      --AND a.cust_belongs2bus_ac = @nLoggedInBusAccRowId  
      AND a.bc_type2app_elm IN (SELECT RowId FROM @aCustTypes WHERE CustType = 'C')
	  And a.bc_type2app_elm is Not Null
      AND a.cust_name LIKE @sUserSearchText;          
    GOTO Normal_Exit;                                  

Custom_Error_Exit:                  
    ;RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    

Normal_Exit:                          
END TRY       
BEGIN CATCH         
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();       
    ;RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;        
END CATCH;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectSupplierParts') is not null drop function dbo.[lgt_sp_SelectSupplierParts];
go
-- lgt_sp_SelectSupplierParts  500,'%','%%','',''      
CREATE procedure lgt_sp_SelectSupplierParts (                              
 @nTopRows int,                              
 @sUserSearchText varchar(30),                              
 @sUmbrellaSearchText varchar(30),                              
 @sExcludeRowIds varchar(2000),        
 @nPartyRowId int = 0                   
)                              
as                                  
begin try              
                           
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                              
               
  select --top (1500)          
  row_id as Code, part_no as Text,         
  discription part_discription ,        
  part_no2bus_cust partyRowId          
  from TBL_PART_MASTER          
  where       
  (part_no2bus_cust=0 or part_no2bus_cust=@nPartyRowId)   and      
   (part_no like @sUmbrellaSearchText+'%' )  or      
   (discription like @sUmbrellaSearchText+'%' )        
              
          
goto Normal_Exit;                              
                              
Custom_Error_Exit:                              
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                              
                              
Normal_Exit:                              
                              
end try                                  
begin catch                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                              
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                              
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectVehicleNumber') is not null drop function dbo.[lgt_sp_SelectVehicleNumber];
go
-- lgt_sp_SelectVehicleNumber 500,'%','%%','',268436333
CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleNumber]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
AS                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows with vehicle details  
    SELECT TOP (@nTopRows)                      
        vm.row_id AS Code,   
        vm.rto_no AS Text,   
        vt.type_id AS VehicleType_Text,  
          vt.row_id AS VehicleType_Code,  
  
        bt.cust_name AS VehicleVendor_Text,  
          bt.row_id AS VehicleVendor_Code  
  
    FROM   
        TBL_VEHICLE_MASTER vm  
    LEFT JOIN   
        TBL_VEHICLE_TYPE vt   
        ON vm.vehicle2vehicle_type = vt.row_id  
    LEFT JOIN   
        TBL_BUS_CUST bt   
        ON vm.veh_vendor2account = bt.row_id  
    WHERE           
        vm.rto_no LIKE '%' + @sUserSearchText + '%'  
        --AND   
        --(bt.bc_type2app_elm = 268435514 OR bt.bc_type2app_elm IS NULL)  
        AND   
        (@sExcludeRowIds IS NULL OR ',' + REPLACE(@sExcludeRowIds, ' ', '') + ',' NOT LIKE '%,' + CAST(vm.row_id AS VARCHAR(20)) + ',%') /* no STRING_SPLIT: compatibility level 100 */  
    ORDER BY   
        vm.rto_no;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    RAISERROR(@sErrMsg, @nErrServ, @nErrState);  
END CATCH;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectVehicleType') is not null drop function dbo.[lgt_sp_SelectVehicleType];
go
CREATE procedure lgt_sp_SelectVehicleType (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000)                 
 ,@sLoginBranchRowId int   =0               
)                      
as                          
begin try      
                   
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @vehicle_status2app_elm int;      
 select top (@nTopRows)                      
  row_id as Code, type_id as Text  from TBL_VEHICLE_TYPE         
  where           
     type_id like @sUserSearchText            
  order by type_id          
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getLoginSessionData') is not null drop function dbo.[rwf_sp_getLoginSessionData];
go

  -- rwf_sp_getLoginSessionData 268435614 
CREATE  PROCEDURE rwf_sp_getLoginSessionData   
(   
    @nEntityRowId Int 
)   
AS   
BEGIN TRY   
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT;   
   -- Exit early if user doesn't have role mapping   
    IF NOT EXISTS (   
        Select 1   
        FROM TBL_USER   
        WHERE row_id = @nEntityRowId   
    )   
    BEGIN   
        RETURN;   
    END   
    -- User Information with Role    
    Select TOP 1   
   ur.row_id As LoginUser_Code,   
  ur.login_id As LoginUser_Text,   
 
   '-1' As LoginDept_Code,   
  ' ' As LoginDept_Text,   
 
   '-1' As LoginBranch_Code,   
  ' ' As LoginBranch_Text,   
 
   '-1' As LoginAccount_Code,   
   ' 'As LoginAccount_Text,   
 
   ac.row_id As LoginUserAccessClass_Code,   
  ac.title As LoginUserAccessClass_Text,   
 
  '-1' As LoginGodown_Code,   
  '' As LoginGodown_Text,   
 
  '-1' As FinancialYearObj_Code,   
  ' ' As FinancialYearObj_Text,   
  ' ' As FinancialYear, 
 
 
  CAST(NEWID() As NVARCHAR(100)) As LegacySessionId 
  FROM TBL_USER ur  
  JOIN TBL_USER_ROLE_MAPPING urm WITH (NOLOCK) ON ur.row_id = urm.user_role_map2user 
  left join TBL_ACCESS_CLASS ac with (NOLOCK) ON  ac.row_id = urm.user_role_map2user_role 
  where ur.row_id = @nEntityRowId; 
 
	    -- Component Mapping (Grouped by NavManuHead) 
	WITH ComponentData AS ( 
    SELECT 
        cm.NavManuHead, 
        ISNULL( NavHead.name, 'No Parent') AS ParentComponentName, 
        cm.name AS ComponentName, 
        cm.Description AS ComponentDescription, 
		cm.position AS position, 
        ROW_NUMBER() OVER (PARTITION BY cm.name ORDER BY cm.row_id) AS RowNum 
     
    FROM TBL_COMPONENT_MASTER cm WITH (NOLOCK) 
 
    LEFT JOIN TBL_COMPONENT_MASTER NavHead WITH (NOLOCK) ON cm.NavManuHead = NavHead.row_id 
 
    WHERE EXISTS ( 
        SELECT 1 
        FROM TBL_COMPONENT_ROLE_MAPPING comprole WITH (NOLOCK) 
        JOIN TBL_USER_ROLE_MAPPING urm WITH (NOLOCK) 
             ON comprole.comp_rol_map2user_role = urm.user_role_map2user_role 
        WHERE cm.row_id = comprole.comp_rol_map2component_master 
        AND urm.user_role_map2user =@nEntityRowId 
    ) and cm.IsActive = 1 
      
) 
SELECT 
    NavManuHead, 
    ParentComponentName, 
     
    STUFF((SELECT ', ' + ComponentName 
           FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ComponentNames, 
 
    STUFF((SELECT ', ' + ComponentDescription 
           FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ComponentDescriptions, 
 
	STUFF((SELECT ', ' + ISNULL(CAST(position AS VARCHAR(20)), '0') 
		   FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS position 
FROM ComponentData c 
WHERE RowNum = 1 
GROUP BY NavManuHead, ParentComponentName; 
  
 
	---------------------------------------------------------	 
 --bus account  
 SELECT  
        row_id AS Code,  
        name AS Text 
    FROM TBL_BUS_ACC; 
 
 
	    -- 2. Departments 
	Select  
		row_id As Code, 
		name As Text 
    from     TBL_BUS_DEPT order by [name]; 
 
 
    -- 3. Branches 
	SELECT  
	br.row_id As Code,      
        br.branch_name As Text   
	FROM TBL_BRANCH br 
	left join tbl_user_branch ub  on ub.usr_branch2branch = br.row_id  
	WHERE ub.branch2user = @nEntityRowId     AND br.branch_status2app_elm = 268435547   	And br.branch_type2app_elm in (268435524,268435525)     AND br.branch_type2app_elm <> 268435519 
	ORDER BY br.branch_name ASC; 
 --   Select    
 --       br.row_id As Code,    
 --       br.branch_name As Text   
 --   from TBL_BRANCH br   
	--join TBL_CNTCT_WRKNG_BRNCH w on w.wrk_branch2branch = br.row_id 
	--join [TBL_CONTACT] c on w.wrkng_cntact2contact = c.row_id 
	--where c.contact_user2user = @nEntityRowId 
 
	--order by branch_name 
  --  where br.rep_branch2branch = @nRepBranchId; 
 
 
 
    -- 4. Financial Years 
    SELECT  
        row_id AS Code,  
        CAST(year1 AS VARCHAR(4)) + '-' + CAST(year2 AS VARCHAR(4)) AS Text 
    FROM TBL_FIN_YEAR order by     year(year1) desc; 
 
	 
END TRY   
BEGIN CATCH   
    SELECT    
        @sErrMsg = ERROR_MESSAGE(),    
        @nErrServ = ERROR_SEVERITY(),    
        @nErrState = ERROR_STATE();   
           
    RAISERROR(@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;   
END CATCH;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getNewRowId') is not null drop function dbo.[rwf_sp_getNewRowId];
go
create procedure rwf_sp_getNewRowId(@sSeqObjectName varchar(500), @nNewRowId int output)
as
begin
	declare @sSqlQry nvarchar(500) = '', @sRowIdParam nvarchar(100) = '@nNewRowId int output';

	set @sSqlQry = replace('set @nNewRowId = (next value for {0});','{0}', @sSeqObjectName);
	exec sp_executesql @sSqlQry, @sRowIdParam, @nNewRowId = @nNewRowId output;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go

