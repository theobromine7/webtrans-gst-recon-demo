SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_checkGdmExistsInLhsRoute
    @GdmRowIds nvarchar(max),
    @FromBranchRowId int,
    @FinalBranchRowId int,
    @LhsRowId int = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IsCheckRouteSequence int =
        ISNULL((SELECT TOP (1) def_value FROM dbo.tbl_app_config_var WHERE var_name = 'LGT_IS_GDM_ROUTE_SEQ'), 0);

    IF @IsCheckRouteSequence = 0 OR NULLIF(@GdmRowIds, '') IS NULL
        RETURN;

    DECLARE @GdmList table (gdm_row_id int PRIMARY KEY);
    INSERT @GdmList (gdm_row_id)
    SELECT DISTINCT TRY_CAST(value AS int)
    FROM STRING_SPLIT(@GdmRowIds, ',')
    WHERE TRY_CAST(value AS int) IS NOT NULL;

    IF @LhsRowId > 0
    BEGIN
        SELECT g.row_id AS GdmRowId,
               g.gdm_id AS gdm_no,
               g.gdm_to_br2branch AS ToBranch,
               b.branch_name AS ToBranchName
        FROM dbo.tbl_gdm_head g
        INNER JOIN @GdmList gl ON gl.gdm_row_id = g.row_id
        LEFT JOIN dbo.tbl_branch b ON b.row_id = g.gdm_to_br2branch
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.tbl_lhs_route_seq r
            WHERE r.lhs_route2lhs_head = @LhsRowId
              AND r.lhs_via_br_2branches = g.gdm_to_br2branch
        );
        RETURN;
    END;

    CREATE TABLE #RouteData
    (
        seq_no int,
        linked_dt datetime2,
        RouteAddressBranch_Code int,
        RouteAddressBranch_Text nvarchar(200),
        row_id int,
        lhs_route2lhs_head int,
        FromBranchCode int,
        FromBranchText nvarchar(200),
        RouteViaBranch_Code int,
        RouteViaBranch_Text nvarchar(200),
        RouteStatus_Code varchar(50),
        RouteStatus_Text varchar(50),
        distance float,
        eta nvarchar(50),
        eta_hours_mins nvarchar(50)
    );

    INSERT #RouteData
    EXEC dbo.lgt_sp_getNewLhsEntryRouteData @FromBranchRowId, @FinalBranchRowId, 0;

    SELECT g.row_id AS GdmRowId,
           g.gdm_id AS gdm_no,
           g.gdm_to_br2branch AS ToBranch,
           b.branch_name AS ToBranchName
    FROM dbo.tbl_gdm_head g
    INNER JOIN @GdmList gl ON gl.gdm_row_id = g.row_id
    LEFT JOIN dbo.tbl_branch b ON b.row_id = g.gdm_to_br2branch
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM #RouteData r
        WHERE r.RouteViaBranch_Code = g.gdm_to_br2branch
    );
END;

GO
