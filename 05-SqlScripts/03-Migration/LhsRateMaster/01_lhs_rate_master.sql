/*
   LHS Rate Master - schema + procedures.

   The rate sheet reuses the Route Master tables rather than new ones: tbl_route_master for the
   head (From Branch / To City / Vehicle Type) and tbl_route_charges for the charge lines.
   tbl_route_charges was empty before this feature, so nothing existing is disturbed; the head
   table already holds ~7,300 live routes, so every rate row is tagged record_type = 'LHS_RATE'
   and both list procedures filter on it. The route detail table is not used at all here.

   Idempotent: safe to re-run. STEP1 adds the missing columns, then the procedures.
*/

SET XACT_ABORT ON;
GO

/* ---------------------------------------------------------------- STEP1 - add-only columns */
IF COL_LENGTH('dbo.tbl_route_master', 'to_city2city') IS NULL
    ALTER TABLE dbo.tbl_route_master ADD to_city2city INT NULL;
ELSE
    PRINT 'No change needed for [to_city2city].';
GO

IF COL_LENGTH('dbo.tbl_route_master', 'vehicle_type2vehicle_type') IS NULL
    ALTER TABLE dbo.tbl_route_master ADD vehicle_type2vehicle_type INT NULL;
ELSE
    PRINT 'No change needed for [vehicle_type2vehicle_type].';
GO

/* Discriminator. NULL on every pre-existing row, which is read as an ordinary route. */
IF COL_LENGTH('dbo.tbl_route_master', 'record_type') IS NULL
    ALTER TABLE dbo.tbl_route_master ADD record_type VARCHAR(20) NULL;
ELSE
    PRINT 'No change needed for [record_type].';
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_tbl_route_master_lhs_rate')
    CREATE INDEX IX_tbl_route_master_lhs_rate
        ON dbo.tbl_route_master (record_type, frombr2site, to_city2city, vehicle_type2vehicle_type);
GO

/* ---------------------------------------------------------------- rate sheet list */
IF OBJECT_ID('dbo.lgt_sp_getLhsRateList', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getLhsRateList;
GO
/* @nLoginBranch / @nLoginUser are appended by the generic executesp route when SendSessionData is
   true, so they have to be on the signature even though the list is not filtered by them. */
CREATE PROCEDURE dbo.lgt_sp_getLhsRateList
    @sSearchText VARCHAR(200) = '',
    @nFromBranchRowId INT = -1,
    @nLoginBranch INT = 0,
    @nLoginUser INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT r.row_id                       AS RowId,
           ISNULL(r.route_id, '')         AS RateId,
           ISNULL(r.route_name, '')       AS RateName,
           ISNULL(r.frombr2site, -1)      AS FromBranch_Code,
           ISNULL(fb.branch_name, '')     AS FromBranch,
           ISNULL(r.to_city2city, -1)     AS ToCity_Code,
           ISNULL(tc.city_name, '')       AS ToCity,
           ISNULL(r.vehicle_type2vehicle_type, -1) AS VehicleType_Code,
           ISNULL(vt.type_id, '')         AS VehicleType,
           (SELECT COUNT(*) FROM dbo.tbl_route_charges c
             WHERE c.route_charg2route_head = r.row_id)        AS ChargeCount,
           (SELECT ISNULL(SUM(c.amount_1), 0) FROM dbo.tbl_route_charges c
             WHERE c.route_charg2route_head = r.row_id)        AS TotalAmount
      FROM dbo.tbl_route_master r
           LEFT JOIN dbo.tbl_branch       fb ON fb.row_id = r.frombr2site
           LEFT JOIN dbo.TBL_CITY         tc ON tc.row_id = r.to_city2city
           LEFT JOIN dbo.tbl_vehicle_type vt ON vt.row_id = r.vehicle_type2vehicle_type
     WHERE r.record_type = 'LHS_RATE'
       AND (@nFromBranchRowId < 0 OR r.frombr2site = @nFromBranchRowId)
       AND (LTRIM(RTRIM(ISNULL(@sSearchText, ''))) = ''
            OR fb.branch_name LIKE '%' + @sSearchText + '%'
            OR tc.city_name   LIKE '%' + @sSearchText + '%'
            OR vt.type_id     LIKE '%' + @sSearchText + '%'
            OR r.route_name   LIKE '%' + @sSearchText + '%')
     ORDER BY r.row_id DESC;
END;
GO

/* ---------------------------------------------------------------- rate sheet entity graph */
IF OBJECT_ID('dbo.lgt_sp_getLhsRateEntityGraph', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getLhsRateEntityGraph;
GO
CREATE PROCEDURE dbo.lgt_sp_getLhsRateEntityGraph
    @nRateRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    /* head.
       RafaiWFOrm maps plain scalars by their DB COLUMN name (row_id, route_name, ...) and only
       ObjectReference properties by property name + _Code / _Text. Aliasing the scalars to the C#
       property names leaves them null on load. */
    SELECT r.row_id,
           r.route_id,
           r.route_name,
           r.record_type,
           ISNULL(r.frombr2site, -1)               AS FromBranch_Code,
           ISNULL(fb.branch_name, '')              AS FromBranch_Text,
           ISNULL(r.to_city2city, -1)              AS ToCity_Code,
           ISNULL(tc.city_name, '')                AS ToCity_Text,
           ISNULL(r.vehicle_type2vehicle_type, -1) AS VehicleType_Code,
           ISNULL(vt.type_id, '')                  AS VehicleType_Text
      FROM dbo.tbl_route_master r
           LEFT JOIN dbo.tbl_branch       fb ON fb.row_id = r.frombr2site
           LEFT JOIN dbo.TBL_CITY         tc ON tc.row_id = r.to_city2city
           LEFT JOIN dbo.tbl_vehicle_type vt ON vt.row_id = r.vehicle_type2vehicle_type
     WHERE r.row_id = @nRateRowId
       AND r.record_type = 'LHS_RATE';

    /* charges - amount_1 only; amount_2 (Two Way) is not used by the rate sheet */
    SELECT c.row_id,
           c.route_charg2route_head,
           c.amount_1,
           ISNULL(c.route_charg2charg_head, -1) AS RouteChargToChargHead_Code,
           ISNULL(ch.title, '')            AS RouteChargToChargHead_Text
      FROM dbo.tbl_route_charges c
           LEFT JOIN dbo.tbl_chrg_head ch ON ch.row_id = c.route_charg2charg_head
     WHERE c.route_charg2route_head = @nRateRowId
     ORDER BY c.row_id;
END;
GO

/*
   ---------------------------------------------------------------- rate lookup for Apply Contract

   Returns the rate sheet charges for a From Branch / To City / Vehicle Type combination, shaped
   like the charge result set of lgt_sp_ApplyLhsPurchaseContract so the API can read it with the
   same LhsApplyContractCharge mapping. Vehicle type is optional on the sheet: a sheet with no
   vehicle type applies to any vehicle, and an exact vehicle match is preferred over it.
*/
IF OBJECT_ID('dbo.lgt_sp_getLhsRateForRoute', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getLhsRateForRoute;
GO
CREATE PROCEDURE dbo.lgt_sp_getLhsRateForRoute
    @nFromBranchRowId INT,
    @nToCityRowId INT,
    @nVehicleTypeRowId INT = -1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nRateRowId INT = NULL;

    SELECT TOP 1 @nRateRowId = r.row_id
      FROM dbo.tbl_route_master r
     WHERE r.record_type = 'LHS_RATE'
       AND r.frombr2site = @nFromBranchRowId
       AND r.to_city2city = @nToCityRowId
       AND (r.vehicle_type2vehicle_type = @nVehicleTypeRowId
            OR ISNULL(r.vehicle_type2vehicle_type, -1) <= 0)
     ORDER BY CASE WHEN r.vehicle_type2vehicle_type = @nVehicleTypeRowId THEN 0 ELSE 1 END,
              r.row_id DESC;

    /* head - empty result set when nothing matched, same shape either way */
    SELECT ISNULL(@nRateRowId, -1)   AS AppliedContract_Code,
           ISNULL(r.route_name, '')  AS AppliedContract_Text,
           CAST(1 AS BIT)            AS self_contract
      FROM dbo.tbl_route_master r
     WHERE r.row_id = @nRateRowId;

    /* charges */
    SELECT RIGHT(ch.chrg_code, 3)          AS chrg_code,
           c.route_charg2charg_head        AS ChargeHead_Code,
           ISNULL(ch.title, '')            AS ChargeHead_Text,
           ISNULL(c.amount_1, 0)           AS amount
      FROM dbo.tbl_route_charges c
           JOIN dbo.tbl_chrg_head ch ON ch.row_id = c.route_charg2charg_head
     WHERE c.route_charg2route_head = @nRateRowId
       AND ISNULL(c.amount_1, 0) > 0
     ORDER BY ch.chrg_code;
END;
GO

/*
   ---------------------------------------------------------------- keep rate rows out of route views

   Most consumers of tbl_route_master are safe without a change: a rate sheet has no
   tbl_route_details children and leaves tobr2site NULL, so anything that inner joins the detail
   table or filters on the To Branch drops it already (lgt_sp_getNewLhsEntryRouteData, vw_route,
   lhs_vw_route, View_RouteMaster_forExport all do one or both). vw_route_master is the exception -
   it left joins everything and filters nothing, so it needs the record_type guard.
*/
IF OBJECT_ID('dbo.vw_route_master', 'V') IS NOT NULL
    EXEC('
    ALTER VIEW [dbo].[vw_route_master] as SELECT
    A.row_id,A.route_id as ''Route_id'',A.route_name as
    ''Route_name'',A.length_route as
    ''Length_route'',B.branch_name as
    ''Frombr_site_BRANCH_NAME''
    ,C.branch_name as ''Tobr_site_BRANCH_NAME''
    ,D.name as ''Frombr_area_NAME''
    ,E.name as ''Tobr_area_NAME''
    ,A.frombr2site,A.tobr2site,A.frombr2area,A.tobr2area
    FROM TBL_ROUTE_MASTER A
    left outer join TBL_BRANCH B  on A.FROMBR2SITE
    =B.row_id
    left outer join TBL_BRANCH C  on A.TOBR2SITE
    =C.row_id
    left outer join TBL_AREA D  on A.FROMBR2AREA
    =D.row_id
    left outer join TBL_AREA E  on A.TOBR2AREA =E.row_id
    where isnull(A.record_type, '''') <> ''LHS_RATE''
    ');
GO

PRINT 'LHS Rate Master schema and procedures deployed.';
GO
