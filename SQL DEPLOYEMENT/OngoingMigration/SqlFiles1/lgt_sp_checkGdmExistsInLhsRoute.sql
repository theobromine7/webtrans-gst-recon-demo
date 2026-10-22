   if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_checkGdmExistsInLhsRoute') and type = 'P')
begin
   drop procedure lgt_sp_checkGdmExistsInLhsRoute;
end

go 
--lgt_sp_checkGdmExistsInLhsRoute '500006557,500006558,500006559',268436325,268436341
CREATE PROCEDURE lgt_sp_checkGdmExistsInLhsRoute  
(
    @GdmRowIds NVARCHAR(MAX),         
    @FromBranchRowId INT,             
    @FinalBranchRowId INT            
)
AS
BEGIN
    SET NOCOUNT ON;
	declare @IsCheckRouteSequence int;
	select @IsCheckRouteSequence=def_value from TBL_APP_CONFIG_VAR where var_name='LGT_IS_GDM_ROUTE_SEQ';
	set @IsCheckRouteSequence=isnull(@IsCheckRouteSequence,0);
	--select @IsCheckRouteSequence
    -----------------------------------------------------------
    -- 1. Split GDM RowIds into a table 
    -----------------------------------------------------------
    DECLARE @GdmList TABLE (gdm_row_id INT);

    INSERT INTO @GdmList(gdm_row_id)
    SELECT TRY_CAST(value AS INT)
    FROM STRING_SPLIT(@GdmRowIds, ',')
    WHERE value <> '';

    -----------------------------------------------------------
    -- 2. Fetch RouteViaBranch list from existing SP
    -----------------------------------------------------------
    CREATE TABLE #RouteData
    (
        seq_no INT,
        linked_dt DATETIME2,
        RouteAddressBranch_Code INT,
        RouteAddressBranch_Text NVARCHAR(200),
        row_id INT,
        lhs_route2lhs_head INT,
        FromBranchCode INT,
        FromBranchText NVARCHAR(200),
        RouteViaBranch_Code INT,
        RouteViaBranch_Text NVARCHAR(200),
        RouteStatus_Code VARCHAR(50),
        RouteStatus_Text VARCHAR(50),
        distance FLOAT,
        eta NVARCHAR(50),
        eta_hours_mins NVARCHAR(50)
    );

    INSERT INTO #RouteData
    EXEC lgt_sp_getNewLhsEntryRouteData 
            @FromBranchRowId,
            @FinalBranchRowId,
            0;   
			
    -----------------------------------------------------------
    -- 3. Get all valid route branches
    -----------------------------------------------------------
    DECLARE @RouteBranches TABLE (branch_id INT);

    INSERT INTO @RouteBranches(branch_id)
    SELECT DISTINCT RouteViaBranch_Code
    FROM #RouteData;

    -----------------------------------------------------------
    -- 4. Compare each GDM's gdm_to_br2branch with route list
    -----------------------------------------------------------
    SELECT 
        g.row_id AS GdmRowId,
        g.gdm_id as gdm_no,
        g.gdm_to_br2branch AS ToBranch,
        b.branch_name AS ToBranchName
    FROM tbl_gdm_head g
    LEFT JOIN tbl_branch b ON g.gdm_to_br2branch = b.row_id
    INNER JOIN @GdmList gl ON g.row_id = gl.gdm_row_id
    WHERE g.gdm_to_br2branch NOT IN (SELECT branch_id FROM @RouteBranches)
	and @IsCheckRouteSequence=1;

END;
GO