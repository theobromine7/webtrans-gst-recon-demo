Alter PROCEDURE lgt_sp_getExcelPurchaseContractData
    @JsonData NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '--- STEP 1: Parsing incoming JSON ---';

    IF OBJECT_ID('tempdb..#ExcelUploadTemp') IS NOT NULL
        DROP TABLE #ExcelUploadTemp;

    SELECT 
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
        ChargeType,
        RateAmount,
        Consignor,
        Consignee
    INTO #ExcelUploadTemp
    FROM OPENJSON(@JsonData)
    WITH (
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
        ChargeType NVARCHAR(100),
        RateAmount DECIMAL(18,2),
        Consignor NVARCHAR(200),
        Consignee NVARCHAR(200)
    );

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

	--  Deduplicated master tables for all types of locations
	-- CITY
    IF OBJECT_ID('tempdb..#CITY') IS NOT NULL DROP TABLE #CITY;
    SELECT UPPER(city_name) AS name, MIN(row_id) AS row_id 
    INTO #CITY 
    FROM TBL_CITY 
    GROUP BY UPPER(city_name);

    -- STATE
    IF OBJECT_ID('tempdb..#STATE') IS NOT NULL DROP TABLE #STATE;
    SELECT UPPER(state_name) AS name, MIN(row_id) AS row_id 
    INTO #STATE 
    FROM TBL_STATE 
    GROUP BY UPPER(state_name);

    -- CITY ZONE
    IF OBJECT_ID('tempdb..#CITYZONE') IS NOT NULL DROP TABLE #CITYZONE;
    SELECT UPPER(Title) AS name, MIN(row_id) AS row_id 
    INTO #CITYZONE 
    FROM tbl_city_zone_head 
    GROUP BY UPPER(Title);

    -- PINCODE
   IF OBJECT_ID('tempdb..#PINCODE') IS NOT NULL DROP TABLE #PINCODE;
SELECT 
    UPPER(a.pincode) AS name, 
    MIN(a.row_id) AS row_id
INTO #PINCODE
FROM tbl_area a
WHERE a.pincode IS NOT NULL AND a.pincode <> ''
GROUP BY UPPER(a.pincode);


    -- AIRPORT (from tbl_branch)
    IF OBJECT_ID('tempdb..#AIRPORT') IS NOT NULL DROP TABLE #AIRPORT;
    SELECT UPPER(branch_name) AS name, MIN(row_id) AS row_id 
    INTO #AIRPORT 
    FROM tbl_branch 
    WHERE branch_name LIKE '%AIRPORT%' 
    GROUP BY UPPER(branch_name);

    ----------------------------------------------------------------------
    -- Step 3: Final Select with DISTINCT to eliminate duplicates
    ----------------------------------------------------------------------

    PRINT '--- STEP 3: Mapping and Joining ---';

    SELECT 
        GS.row_id AS [GeoScope_Code],
        E.GeoScope AS [GeoScope_Text],

		-- From Location Code Logic
        CASE 
            WHEN E.GeoScope = 'City_To_City' THEN ISNULL(FCITY.row_id, 0)
            WHEN E.GeoScope = 'State_To_State' THEN ISNULL(FS.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_Airport' THEN ISNULL(FAIR.row_id, 0)
            WHEN E.GeoScope = 'City_To_Airport' THEN ISNULL(FCITY.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_City' THEN ISNULL(FAIR.row_id, 0)
            WHEN E.GeoScope = 'Pincode_To_Airport' THEN ISNULL(FPIN.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_Pincode' THEN ISNULL(FAIR.row_id, 0)
            ELSE 0
        END AS [FromLocation_Code],
        E.FromLocation AS [FromLocation_Text],

        -- To Location Code Logic
        CASE 
            WHEN E.GeoScope = 'City_To_City' THEN ISNULL(TCITY.row_id, 0)
            WHEN E.GeoScope = 'State_To_State' THEN ISNULL(TS.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_Airport' THEN ISNULL(TAIR.row_id, 0)
            WHEN E.GeoScope = 'City_To_Airport' THEN ISNULL(TAIR.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_City' THEN ISNULL(TCITY.row_id, 0)
            WHEN E.GeoScope = 'Pincode_To_Airport' THEN ISNULL(TAIR.row_id, 0)
            WHEN E.GeoScope = 'Airport_To_Pincode' THEN ISNULL(TPIN.row_id, 0)
            ELSE 0
        END AS [ToLocation_Code],
        E.ToLocation AS [ToLocation_Text],
        ISNULL(TM.row_id, 0) AS [TransportMode_Code],
        E.TransportMode AS [TransportMode_Text],

        ISNULL(CH.row_id, 0) AS [ChargeHead_Code],
        E.ChargeHead AS [ChargeHead_Text],

        E.FromKm,
        E.ToKm,

        ISNULL(U.row_id, 0) AS [ChargeUnit_Code],
        E.ChargeUnit AS [ChargeUnit_Text],

        E.UnitStart,
        E.UnitEnd,

        ISNULL(CA.row_id, 0) AS [ChargeType_Code],
        E.ChargeType AS [ChargeType_Text],

        E.RateAmount,

        ISNULL(CN.row_id, 0) AS [Consignor_Code],
        E.Consignor AS [Consignor_Text],
        ISNULL(CE.row_id, 0) AS [Consignee_Code],
        E.Consignee AS [Consignee_Text]

    FROM #ExcelUploadTemp E
        LEFT JOIN (
            SELECT name, MIN(row_id) AS row_id
            FROM TBL_APP_LIST_ELM
            WHERE list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'CONTRACT_GEOGRAPHY')
            GROUP BY name
        ) GS ON UPPER(GS.name) = UPPER(E.GeoScope)

		 -- CITY
        LEFT JOIN #CITY FCITY ON UPPER(FCITY.name) = UPPER(E.FromLocation)
        LEFT JOIN #CITY TCITY ON UPPER(TCITY.name) = UPPER(E.ToLocation)

        -- STATE
        LEFT JOIN #STATE FS ON UPPER(FS.name) = UPPER(E.FromLocation)
        LEFT JOIN #STATE TS ON UPPER(TS.name) = UPPER(E.ToLocation)

        -- PINCODE (tbl_area)
        LEFT JOIN #PINCODE FPIN ON UPPER(FPIN.name) = UPPER(E.FromLocation)
        LEFT JOIN #PINCODE TPIN ON UPPER(TPIN.name) = UPPER(E.ToLocation)

        -- AIRPORT (tbl_branch)
        LEFT JOIN #AIRPORT FAIR ON UPPER(FAIR.name) = UPPER(E.FromLocation)
        LEFT JOIN #AIRPORT TAIR ON UPPER(TAIR.name) = UPPER(E.ToLocation)

        LEFT JOIN (
            SELECT name, MIN(row_id) AS row_id
            FROM TBL_APP_LIST_ELM
            WHERE list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'TRANSPORT_MODE')
            GROUP BY name
        ) TM ON UPPER(TM.name) = UPPER(E.TransportMode)

        LEFT JOIN #CH CH ON UPPER(CH.title) = UPPER(E.ChargeHead)

        LEFT JOIN (
            SELECT name, MIN(row_id) AS row_id
            FROM TBL_APP_LIST_ELM
            WHERE list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'GEN_UNITS')
            GROUP BY name
        ) U ON UPPER(U.name) = UPPER(E.ChargeUnit)

        LEFT JOIN (
            SELECT name, MIN(row_id) AS row_id
            FROM TBL_APP_LIST_ELM
            WHERE list_elm2app_list IN (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'CONTRACT_CHARGE_APPLY')
            GROUP BY name
        ) CA ON UPPER(CA.name) = UPPER(E.ChargeType)

        LEFT JOIN (
            SELECT cust_name, MIN(row_id) AS row_id FROM TBL_BUS_CUST GROUP BY cust_name
        ) CN ON UPPER(CN.cust_name) = UPPER(E.Consignor)

        LEFT JOIN (
            SELECT cust_name, MIN(row_id) AS row_id FROM TBL_BUS_CUST GROUP BY cust_name
        ) CE ON UPPER(CE.cust_name) = UPPER(E.Consignee);

    PRINT '--- STEP 4: Final result returned ---';
END
