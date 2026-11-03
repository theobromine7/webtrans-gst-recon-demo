if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getExcelSalesContractData') and type = 'P')
begin
 drop procedure lgt_sp_getExcelSalesContractData;
end
go

CREATE PROCEDURE lgt_sp_getExcelSalesContractData
    @JsonData NVARCHAR(MAX),
    @ContractHeadRowId INT = 0,
    @DeletedDetailRowIds NVARCHAR(MAX) = N'',
    @PartyRowId INT = 0,
    @IsSelfContract BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(@IsSelfContract, 0) = 0 AND ISNULL(@PartyRowId, 0) <= 0
        THROW 50001, 'Party is required before importing contract details when Is Self Contract is unchecked.', 1;

    PRINT '--- STEP 1: Parsing incoming JSON ---';

    IF OBJECT_ID('tempdb..#ExcelUploadTemp') IS NOT NULL
        DROP TABLE #ExcelUploadTemp;

    SELECT 
        ExcelRowNumber,
        ExcelSheetName,
        GeoScope,
        FromLocation,
        ToLocation,
        TransportMode,
        ChargeHead,
        FromKm,
        ToKm,
        ChargeUnit,
        UnitStart,
        UnitEnd,
        MinimumWeight,
        ChargeType,
        RateAmount,
        MinAmt,
        Item,
        LrType,
        PkgType,
        VehicleType,
        Consignor,
        Consignee,
        IsClubCharges
    INTO #ExcelUploadTemp
    FROM OPENJSON(@JsonData)
    WITH (
        ExcelRowNumber INT,
        ExcelSheetName NVARCHAR(128),
        GeoScope NVARCHAR(100),
        FromLocation NVARCHAR(200),
        ToLocation NVARCHAR(200),
        TransportMode NVARCHAR(100),
        ChargeHead NVARCHAR(200),
        FromKm DECIMAL(18,2),
        ToKm DECIMAL(18,2),
        ChargeUnit NVARCHAR(100),
        UnitStart DECIMAL(18,2),
        UnitEnd DECIMAL(18,2),
        MinimumWeight DECIMAL(18,2),
        ChargeType NVARCHAR(100),
        RateAmount DECIMAL(18,2),
        MinAmt DECIMAL(18,2),
        Item NVARCHAR(200),
        LrType NVARCHAR(200),
        PkgType NVARCHAR(200),
        VehicleType NVARCHAR(200),
        Consignor NVARCHAR(200),
        Consignee NVARCHAR(200),
        IsClubCharges bit
    );

    ----------------------------------------------------------------------
    -- Preserve the existing DISTINCT business rule while retaining the
    -- first worksheet row number for precise import diagnostics.
    ----------------------------------------------------------------------
    ;WITH RankedExcelRows AS
    (
        SELECT *,
            ROW_NUMBER() OVER
            (
                PARTITION BY
                    GeoScope, FromLocation, ToLocation, TransportMode,
                    ChargeHead, FromKm, ToKm, ChargeUnit, UnitStart, UnitEnd,
                    MinimumWeight, ChargeType, RateAmount, MinAmt, Item, LrType,
                    PkgType, VehicleType, Consignor, Consignee, IsClubCharges
                ORDER BY ExcelRowNumber
            ) AS DuplicateRank
        FROM #ExcelUploadTemp
    )
    DELETE FROM RankedExcelRows
    WHERE DuplicateRank > 1;

    ----------------------------------------------------------------------
    -- Normalized Geo Scope key. Accepts both the elm_ref format
    -- (BRANCH_TO_REGIONS) and the display name ("Branch to Regions").
    ----------------------------------------------------------------------
    ALTER TABLE #ExcelUploadTemp ADD GeoScopeKey NVARCHAR(100) NULL;

    UPDATE #ExcelUploadTemp
    SET GeoScopeKey = UPPER(REPLACE(REPLACE(LTRIM(RTRIM(ISNULL(GeoScope, N''))), N' ', N'_'), N'-', N'_'));

    DECLARE @CountExcel INT;
    SELECT @CountExcel = COUNT(*) FROM #ExcelUploadTemp;
    PRINT 'Excel Records Parsed: ' + CAST(@CountExcel AS NVARCHAR(10));

    ----------------------------------------------------------------------
    -- Step 2: Build Deduplicated Master Tables
    ----------------------------------------------------------------------

    PRINT '--- STEP 2: Preparing master mappings ---';

    IF OBJECT_ID('tempdb..#CH') IS NOT NULL DROP TABLE #CH;
    SELECT DISTINCT ch.row_id, ch.title
    INTO #CH
    FROM TBL_CHRG_TMPL_DEF def
    INNER JOIN TBL_CHRG_TMPL_DET det ON det.chrg_tmpl_det2chrg_tmpl_def = def.row_id
    INNER JOIN TBL_CHRG_HEAD ch ON ch.row_id = det.chrg_tmpl_det2chrg_head
    WHERE def.tml_id = 'LR';

    -- CITY
    IF OBJECT_ID('tempdb..#CITY') IS NOT NULL DROP TABLE #CITY;
    SELECT UPPER(city_name) AS name, MIN(row_id) AS row_id 
    INTO #CITY 
    FROM TBL_CITY 
    GROUP BY UPPER(city_name);

    -- AREA
    IF OBJECT_ID('tempdb..#AREA') IS NOT NULL DROP TABLE #AREA;
    SELECT UPPER(name) AS name, MIN(row_id) AS row_id
    INTO #AREA
    FROM TBL_AREA
    GROUP BY UPPER(name);

    -- STATE
    IF OBJECT_ID('tempdb..#STATE') IS NOT NULL DROP TABLE #STATE;
    SELECT UPPER(state_name) AS name, MIN(row_id) AS row_id 
    INTO #STATE 
    FROM TBL_STATE 
    GROUP BY UPPER(state_name);

    -- CITY ZONE
    IF OBJECT_ID('tempdb..#CITYZONE') IS NOT NULL DROP TABLE #CITYZONE;
    SELECT UPPER(LTRIM(RTRIM(Title))) AS name, MIN(row_id) AS row_id 
    INTO #CITYZONE 
    FROM tbl_city_zone_head
    WHERE ISNULL(@PartyRowId, 0) <= 0 OR customer2bus_cust = @PartyRowId
    GROUP BY UPPER(LTRIM(RTRIM(Title)));

    -- REGION (party region/zone) - used only by ZONE_TO_ZONE
    IF OBJECT_ID('tempdb..#REGION') IS NOT NULL DROP TABLE #REGION;
    SELECT UPPER(LTRIM(RTRIM(Title))) AS name, MIN(row_id) AS row_id
    INTO #REGION
    FROM tbl_region_head
    WHERE ISNULL(@PartyRowId, 0) <= 0 OR customer2bus_cust = @PartyRowId
    GROUP BY UPPER(LTRIM(RTRIM(Title)));

    -- REGION MASTER (TBL_REGION) - used by the Contract Geography REGION scopes.
    -- No party filter, because the To Location combo has none.
    IF OBJECT_ID('tempdb..#MREGION') IS NOT NULL DROP TABLE #MREGION;
    SELECT UPPER(LTRIM(RTRIM(regionname))) AS name, MIN(row_id) AS row_id
    INTO #MREGION
    FROM TBL_REGION
    GROUP BY UPPER(LTRIM(RTRIM(regionname)));

    -- PINCODE
    IF OBJECT_ID('tempdb..#PINCODE') IS NOT NULL DROP TABLE #PINCODE;
    SELECT 
        UPPER(a.pincode) AS name, 
        MIN(a.row_id) AS row_id
    INTO #PINCODE
    FROM tbl_area a
    WHERE a.pincode IS NOT NULL AND a.pincode <> ''
    GROUP BY UPPER(a.pincode);

    -- BRANCH
    IF OBJECT_ID('tempdb..#BRANCH') IS NOT NULL DROP TABLE #BRANCH;
    SELECT UPPER(branch_name) AS name, MIN(row_id) AS row_id
    INTO #BRANCH
    FROM TBL_BRANCH
    GROUP BY UPPER(branch_name);

    -- AIRPORT (from tbl_branch)
    IF OBJECT_ID('tempdb..#AIRPORT') IS NOT NULL DROP TABLE #AIRPORT;
    SELECT UPPER(branch_name) AS name, MIN(row_id) AS row_id 
    INTO #AIRPORT 
    FROM tbl_branch 
    WHERE branch_name LIKE '%AIRPORT%' 
    GROUP BY UPPER(branch_name);

    ----------------------------------------------------------------------
    -- Step 3: Final Select
    ----------------------------------------------------------------------

    PRINT '--- STEP 3: Mapping and Joining ---';

    SELECT DISTINCT
        E.ExcelRowNumber,
        E.ExcelSheetName,
        GSC.row_id AS [GeoScope_Code],
        E.GeoScope AS [GeoScope_Text],

        LOC.FromCode AS [FromLocation_Code],
        E.FromLocation AS [FromLocation_Text],

        LOC.ToCode AS [ToLocation_Code],
        E.ToLocation AS [ToLocation_Text],

        (SELECT top 1 row_id FROM TBL_APP_LIST_ELM TM where UPPER(TM.name) = UPPER(E.TransportMode)) AS [TransportMode_Code],
        E.TransportMode AS [TransportMode_Text],

        ISNULL(CH.row_id, 0) AS [ChargeHead_Code],
        E.ChargeHead AS [ChargeHead_Text],

        E.FromKm,
        E.ToKm,

        (SELECT top 1 row_id FROM TBL_APP_LIST_ELM U where UPPER(U.name) = UPPER(E.ChargeUnit)) AS [ChargeUnit_Code],
        E.ChargeUnit AS [ChargeUnit_Text],

        E.UnitStart,
        E.UnitEnd,
        E.MinimumWeight,
        (SELECT top 1 row_id FROM TBL_APP_LIST_ELM CA where UPPER(CA.name) = UPPER(E.ChargeType)) AS [ChargeType_Code],
        E.ChargeType AS [ChargeType_Text],

        E.RateAmount,
        E.MinAmt,

        (SELECT top 1 row_id FROM TBL_ITEM_MASTER ITM where UPPER(ITM.itemname) = UPPER(E.Item)) AS [Item_Code],
        E.Item AS [Item_Text],

        (SELECT top 1 row_id FROM TBL_APP_LIST_ELM LT where UPPER(LT.name) = UPPER(E.LrType)) AS [LrType_Code],
        E.LrType AS [LrType_Text],

        (SELECT top 1 row_id FROM TBL_APP_LIST_ELM PT where UPPER(PT.name) = UPPER(E.PkgType)) AS [PkgType_Code],
        E.PkgType AS [PkgType_Text],

        (SELECT top 1 row_id FROM TBL_VEHICLE_TYPE VT where UPPER(VT.type_id) = UPPER(E.VehicleType)) AS [VehicleType_Code],
        E.VehicleType AS [VehicleType_Text],

        (SELECT TOP 1 row_id FROM TBL_BUS_CUST CN WHERE UPPER(LTRIM(RTRIM(CN.cust_name))) = UPPER(LTRIM(RTRIM(E.Consignor)))) AS [Consignor_Code],
        E.Consignor AS [Consignor_Text],

        (SELECT TOP 1 row_id FROM TBL_BUS_CUST CN WHERE UPPER(LTRIM(RTRIM(CN.cust_name))) = UPPER(LTRIM(RTRIM(E.Consignee)))) AS [Consignee_Code],
        E.Consignee AS [Consignee_Text],

        E.IsClubCharges,
        ExistingDetail.row_id AS ExistingDetailRowId,
        ExistingDetail.weight_start AS ExistingUnitStart,
        ExistingDetail.weight_end AS ExistingUnitEnd

    FROM #ExcelUploadTemp E
        -- CITY
        LEFT JOIN #CITY FCITY ON UPPER(FCITY.name) = UPPER(E.FromLocation)
        LEFT JOIN #CITY TCITY ON UPPER(TCITY.name) = UPPER(E.ToLocation)
        -- CITY ZONE
        LEFT JOIN #CITYZONE FCZ ON UPPER(FCZ.name) = UPPER(E.FromLocation)
        LEFT JOIN #CITYZONE TCZ ON UPPER(TCZ.name) = UPPER(E.ToLocation)
        -- REGION (tbl_region_head, party filtered) - ZONE_TO_ZONE only
        LEFT JOIN #REGION FREGION ON UPPER(FREGION.name) = UPPER(E.FromLocation)
        LEFT JOIN #REGION TREGION ON UPPER(TREGION.name) = UPPER(E.ToLocation)
        -- REGION MASTER (TBL_REGION) - Contract Geography REGION scopes
        LEFT JOIN #MREGION FMREG ON FMREG.name = UPPER(LTRIM(RTRIM(E.FromLocation)))
        LEFT JOIN #MREGION TMREG ON TMREG.name = UPPER(LTRIM(RTRIM(E.ToLocation)))
        -- STATE
        LEFT JOIN #STATE FS ON UPPER(FS.name) = UPPER(E.FromLocation)
        LEFT JOIN #STATE TS ON UPPER(TS.name) = UPPER(E.ToLocation)
        -- PINCODE (tbl_area)
        LEFT JOIN #PINCODE FPIN ON UPPER(FPIN.name) = UPPER(E.FromLocation)
        LEFT JOIN #PINCODE TPIN ON UPPER(TPIN.name) = UPPER(E.ToLocation)
        -- AIRPORT (tbl_branch)
        LEFT JOIN #AIRPORT FAIR ON UPPER(FAIR.name) = UPPER(E.FromLocation)
        LEFT JOIN #AIRPORT TAIR ON UPPER(TAIR.name) = UPPER(E.ToLocation)
        -- AREA
        LEFT JOIN #AREA FAREA ON UPPER(FAREA.name) = UPPER(E.FromLocation)
        LEFT JOIN #AREA TAREA ON UPPER(TAREA.name) = UPPER(E.ToLocation)
        -- BRANCH
        LEFT JOIN #BRANCH FBR ON UPPER(FBR.name) = UPPER(E.FromLocation)
        LEFT JOIN #BRANCH TBR ON UPPER(TBR.name) = UPPER(E.ToLocation)
        LEFT JOIN #CH CH ON UPPER(CH.title) = UPPER(E.ChargeHead)

        -- Geo Scope id, matched on the normalized key
        OUTER APPLY
        (
            SELECT TOP 1 GS.row_id
            FROM TBL_APP_LIST_ELM GS
            WHERE UPPER(GS.elm_ref) = E.GeoScopeKey
            ORDER BY GS.row_id
        ) GSC

        -- From/To location ids, computed once and reused below
        CROSS APPLY
        (
            SELECT
                CASE E.GeoScopeKey
                    WHEN 'CITY_TO_CITY'            THEN ISNULL(FCITY.row_id, 0)
                    WHEN 'STATE_TO_STATE'          THEN ISNULL(FS.row_id, 0)
                    WHEN 'AIRPORT_TO_AIRPORT'      THEN ISNULL(FAIR.row_id, 0)
                    WHEN 'CITY_TO_AIRPORT'         THEN ISNULL(FCITY.row_id, 0)
                    WHEN 'AIRPORT_TO_CITY'         THEN ISNULL(FAIR.row_id, 0)
                    WHEN 'PINCODE_TO_AIRPORT'      THEN ISNULL(FPIN.row_id, 0)
                    WHEN 'AIRPORT_TO_PINCODE'      THEN ISNULL(FAIR.row_id, 0)
                    WHEN 'AREA_TO_BRANCHES'        THEN ISNULL(FAREA.row_id, 0)
                    WHEN 'CITY_ZONE_TO_CITY_ZONE'  THEN ISNULL(FCZ.row_id, 0)
                    WHEN 'CITY_ZONE_TO_CITY'       THEN ISNULL(FCZ.row_id, 0)
                    WHEN 'CITY_TO_CITY_ZONE'       THEN ISNULL(FCITY.row_id, 0)
                    WHEN 'ZONE_TO_ZONE'            THEN ISNULL(FREGION.row_id, 0)
                    -- Contract Geography scopes
                    WHEN 'REGION_TO_REGIONS'       THEN ISNULL(FMREG.row_id, 0)
                    WHEN 'REGION_TO_BRANCHES'      THEN ISNULL(FMREG.row_id, 0)
                    WHEN 'BRANCH_TO_REGIONS'       THEN ISNULL(FBR.row_id, 0)
                    WHEN 'BRANCH_TO_BRANCHES'      THEN ISNULL(FBR.row_id, 0)
                    WHEN 'BRANCH_TO_AREAS'         THEN ISNULL(FBR.row_id, 0)
                    WHEN 'BRANCH_TO_CITIES'        THEN ISNULL(FBR.row_id, 0)
                    WHEN 'AREA_TO_CITIES'          THEN ISNULL(FAREA.row_id, 0)
                    ELSE 0
                END AS FromCode,
                CASE E.GeoScopeKey
                    WHEN 'CITY_TO_CITY'            THEN ISNULL(TCITY.row_id, 0)
                    WHEN 'STATE_TO_STATE'          THEN ISNULL(TS.row_id, 0)
                    WHEN 'AIRPORT_TO_AIRPORT'      THEN ISNULL(TAIR.row_id, 0)
                    WHEN 'CITY_TO_AIRPORT'         THEN ISNULL(TAIR.row_id, 0)
                    WHEN 'AIRPORT_TO_CITY'         THEN ISNULL(TCITY.row_id, 0)
                    WHEN 'PINCODE_TO_AIRPORT'      THEN ISNULL(TAIR.row_id, 0)
                    WHEN 'AIRPORT_TO_PINCODE'      THEN ISNULL(TPIN.row_id, 0)
                    WHEN 'AREA_TO_BRANCHES'        THEN ISNULL(TBR.row_id, 0)
                    WHEN 'CITY_ZONE_TO_CITY_ZONE'  THEN ISNULL(TCZ.row_id, 0)
                    WHEN 'CITY_ZONE_TO_CITY'       THEN ISNULL(TCITY.row_id, 0)
                    WHEN 'CITY_TO_CITY_ZONE'       THEN ISNULL(TCZ.row_id, 0)
                    WHEN 'ZONE_TO_ZONE'            THEN ISNULL(TREGION.row_id, 0)
                    -- Contract Geography scopes
                    WHEN 'REGION_TO_REGIONS'       THEN ISNULL(TMREG.row_id, 0)
                    WHEN 'REGION_TO_BRANCHES'      THEN ISNULL(TBR.row_id, 0)
                    WHEN 'BRANCH_TO_REGIONS'       THEN ISNULL(TMREG.row_id, 0)
                    WHEN 'BRANCH_TO_BRANCHES'      THEN ISNULL(TBR.row_id, 0)
                    WHEN 'BRANCH_TO_AREAS'         THEN ISNULL(TAREA.row_id, 0)
                    WHEN 'BRANCH_TO_CITIES'        THEN ISNULL(TCITY.row_id, 0)
                    WHEN 'AREA_TO_CITIES'          THEN ISNULL(TCITY.row_id, 0)
                    ELSE 0
                END AS ToCode
        ) LOC

        OUTER APPLY
        (
            SELECT TOP 1
                D.row_id,
                D.weight_start,
                D.weight_end
            FROM tbl_contract_details D
            WHERE @ContractHeadRowId > 0
              AND D.contract_id2contract_head = @ContractHeadRowId
              AND ISNULL(D.geo_scope2app_elm, 0) = ISNULL(GSC.row_id, 0)
              AND ISNULL(D.from_location, 0) = LOC.FromCode
              AND ISNULL(D.to_location, 0) = LOC.ToCode
              AND ISNULL(D.transport_mode2app_elm, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM TM
                    WHERE UPPER(TM.name) = UPPER(E.TransportMode)
                  ), 0)
              AND ISNULL(D.charge2charge_head, 0) = ISNULL(CH.row_id, 0)
              AND ISNULL(D.consignor2bus_cust, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_BUS_CUST CN
                    WHERE UPPER(LTRIM(RTRIM(CN.cust_name))) = UPPER(LTRIM(RTRIM(E.Consignor)))
                  ), 0)
              AND ISNULL(D.consignee2bus_cust, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_BUS_CUST CN
                    WHERE UPPER(LTRIM(RTRIM(CN.cust_name))) = UPPER(LTRIM(RTRIM(E.Consignee)))
                  ), 0)
              AND ISNULL(D.Pkg_type2app_elm, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM PT
                    WHERE UPPER(PT.name) = UPPER(E.PkgType)
                  ), 0)
              AND ISNULL(D.item2item_master, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_ITEM_MASTER ITM
                    WHERE UPPER(ITM.itemname) = UPPER(E.Item)
                  ), 0)
              AND ISNULL(D.vehicle_type2app_elm, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_VEHICLE_TYPE VT
                    WHERE UPPER(VT.type_id) = UPPER(E.VehicleType)
                  ), 0)
              AND ISNULL(D.lr_type2app_elm, 0) = ISNULL((
                    SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM LT
                    WHERE UPPER(LT.name) = UPPER(E.LrType)
                  ), 0)
              AND NOT (D.weight_end < E.UnitStart OR D.weight_start > E.UnitEnd)
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM STRING_SPLIT(@DeletedDetailRowIds, ',') DeletedRow
                  WHERE TRY_CAST(DeletedRow.value AS INT) = D.row_id
              )
            ORDER BY D.row_id
        ) ExistingDetail;

    PRINT '--- STEP 4: Final result returned ---';
END
go