IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectApplist_Asset_Transfer') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectApplist_Asset_Transfer;
END
GO
																		                                       
 --     lgt_sp_SelectApplist_Asset_Transfer 100,'','','',805308392                                               --   Branch
 --     lgt_sp_SelectApplist_Asset_Transfer 100,'','','',268435533                                               --   Employee
 --     lgt_sp_SelectApplist_Asset_Transfer 100,'','','',268435657                                               --   Vehicle

CREATE PROCEDURE [dbo].[lgt_sp_SelectApplist_Asset_Transfer]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%%',
    @sUmbrellaSearchText VARCHAR(30) = '%%',
    @sExcludeRowIds VARCHAR(2000),
    @sSelectedAppListElm INT
)        
AS                
BEGIN TRY                
    DECLARE @sErrMsg AS NVARCHAR(1000), @nErrServ AS SMALLINT, @nErrState AS SMALLINT, @sCustomErrMsg VARCHAR(255) = '';        
    
    -- Table to store excluded row IDs
    DECLARE @ExcludeIdsTable TABLE (ExcludedId INT);

    -- Parse and populate the exclusion list
    IF ISNULL(@sExcludeRowIds, '') <> ''
    BEGIN
        INSERT INTO @ExcludeIdsTable (ExcludedId)
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;
    END

    -- Handle empty or whitespace-only search parameters using LTRIM(RTRIM())
    IF LTRIM(RTRIM(@sUserSearchText)) = ''
    BEGIN
        SET @sUserSearchText = '%%';
    END

    IF LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
    BEGIN
        SET @sUmbrellaSearchText = '%%';
    END

    -- Get the row_id for 'Branch', 'Employee', and 'Vehicle' dynamically
    DECLARE @BranchRowId INT = dbo.rwf_fn_getAppListElmRowId('ITEM_LIST', 'Branch');
    DECLARE @EmployeeRowId INT = dbo.rwf_fn_getAppListElmRowId('CONTACT_ROLES', 'EMPLOYEE');
    DECLARE @VehicleRowId INT = dbo.rwf_fn_getAppListElmRowId('EXTERNAL_BUSINESS_PROCESS', 'VEHICLE_ ');
	

    -- Check if the input ID matches the dynamically obtained BranchRowId
    IF @sSelectedAppListElm = @BranchRowId
    BEGIN
        SELECT TOP (@nTopRows)
            br.row_id AS Code,
            br.branch_name AS Text
        FROM TBL_BRANCH br
        WHERE
            br.branch_name LIKE @sUserSearchText
            AND br.branch_name LIKE @sUmbrellaSearchText
            AND br.row_id NOT IN (SELECT ExcludedId FROM @ExcludeIdsTable WHERE ExcludedId IS NOT NULL)
        ORDER BY br.branch_name;
    END
    -- Added: Employee selection block

    ELSE IF @sSelectedAppListElm = @EmployeeRowId
    BEGIN
       SELECT TOP (@nTopRows)
         emp.row_id AS Code,
         emp.name AS Text
       FROM tbl_employee_master emp
       WHERE
         emp.name LIKE @sUserSearchText
         AND emp.name LIKE @sUmbrellaSearchText
         AND emp.row_id NOT IN (SELECT ExcludedId FROM @ExcludeIdsTable WHERE ExcludedId IS NOT NULL)
       ORDER BY emp.name;
    END
    -- Existing: Vehicle selection block

    ELSE IF @sSelectedAppListElm = @VehicleRowId
    BEGIN
        SELECT TOP (@nTopRows)
            veh.row_id AS Code,
            veh.rto_no AS Text
        FROM TBL_VEHICLE_MASTER veh
        WHERE
            veh.rto_no LIKE @sUserSearchText
            AND veh.rto_no LIKE @sUmbrellaSearchText
            AND veh.row_id NOT IN (SELECT ExcludedId FROM @ExcludeIdsTable WHERE ExcludedId IS NOT NULL)
        ORDER BY veh.rto_no;
    END
    ELSE
    BEGIN
        -- Returns an empty result set with expected columns if @sSelectedAppListElm does not match any known ID
        SELECT NULL AS Code, NULL AS Text WHERE 1=0;
    END
            
GOTO Normal_Exit;            
                    
Custom_Error_Exit:                        
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;            
                        
Normal_Exit:            
    RETURN;
END TRY            
BEGIN CATCH            
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();            
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;            
END CATCH;