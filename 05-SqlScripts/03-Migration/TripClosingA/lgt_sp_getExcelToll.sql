
if exists (select 1 from sys.objects where LOWER(name) = LOWER('lgt_sp_getExcelToll') and type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getExcelToll;
END
GO
CREATE  PROCEDURE lgt_sp_getExcelToll
    @JsonData NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    -------------------------------------------------------
    -- STEP 1: Parse JSON
    -------------------------------------------------------
    IF OBJECT_ID('tempdb..#ExcelUploadTemp') IS NOT NULL
        DROP TABLE #ExcelUploadTemp;

    SELECT
        Amount,
        Place,
        Lhs,
        Vehicle,
        Trip,
        DocType,
        DocNo,
        [Date]
    INTO #ExcelUploadTemp
    FROM OPENJSON(@JsonData)
    WITH (
        Amount   INT,
        Place    NVARCHAR(1000),
        Lhs      NVARCHAR(1000),
        Vehicle  NVARCHAR(1000),
        Trip     NVARCHAR(1000),
        DocType  NVARCHAR(1000),
        DocNo    NVARCHAR(1000),
        [Date]   DATETIME
    );

    -------------------------------------------------------
    -- STEP 2: Master lookups (deduplicated)
    -------------------------------------------------------

    -- AREA / PLACE
    IF OBJECT_ID('tempdb..#AR') IS NOT NULL DROP TABLE #AR;
    SELECT
        UPPER(name) AS name,
        MIN(row_id) AS row_id
    INTO #AR
    FROM TBL_AREA
    GROUP BY UPPER(name);

    -- TRIP
    IF OBJECT_ID('tempdb..#TRIP') IS NOT NULL DROP TABLE #TRIP;
    SELECT
        UPPER(trip_id) AS name,
        MIN(row_id) AS row_id
    INTO #TRIP
    FROM TBL_TRIP
    GROUP BY UPPER(trip_id);

    -- LHS
    IF OBJECT_ID('tempdb..#LH') IS NOT NULL DROP TABLE #LH;
    SELECT
        UPPER(lhs_no) AS name,
        MIN(row_id) AS row_id
    INTO #LH
    FROM TBL_LHS_HEAD
    GROUP BY UPPER(lhs_no);

    -- FIRST MILE
    IF OBJECT_ID('tempdb..#FM') IS NOT NULL DROP TABLE #FM;
    SELECT
        UPPER(firstmile_no) AS name,
        MIN(row_id) AS row_id
    INTO #FM
    FROM TBL_FIRSTMILE_HEAD
    GROUP BY UPPER(firstmile_no);

    -- VEHICLE
    IF OBJECT_ID('tempdb..#VEH') IS NOT NULL DROP TABLE #VEH;
    SELECT
        UPPER(rto_no) AS name,
        MIN(row_id) AS row_id
    INTO #VEH
    FROM TBL_VEHICLE_MASTER
    GROUP BY UPPER(rto_no);

    -------------------------------------------------------
    -- STEP 3: Final Mapping
    -------------------------------------------------------
    SELECT
        E.Amount,
        E.[Date],

        -- Vehicle
        Veh.row_id     AS Vehicle_Code,
        Veh.name       AS Vehicle_Text,

        -- Place
        AR.row_id      AS Place_Code,
        AR.name        AS Place_Text,

        -- Trip
        Tr.row_id      AS Trip_Code,
        Tr.name        AS Trip_Text,

        -- DocType
        CASE
            WHEN UPPER(E.DocType) = 'LHS'       THEN LH.row_id
            WHEN UPPER(E.DocType) = 'FIRSTMILE' THEN FM.row_id
            ELSE 0
        END AS DocType_Code,

        E.DocType AS DocType_Text,

        -- Doc No
        CASE
            WHEN UPPER(E.DocType) = 'LHS'       THEN LH.row_id
            WHEN UPPER(E.DocType) = 'FIRSTMILE' THEN FM.row_id
            ELSE 0
        END AS DocNo_Code,

        CASE
            WHEN UPPER(E.DocType) = 'LHS'       THEN LH.name
            WHEN UPPER(E.DocType) = 'FIRSTMILE' THEN FM.name
            ELSE ''
        END AS DocNo_Text

    FROM #ExcelUploadTemp E
        LEFT JOIN #LH  LH   ON UPPER(LH.name)  = UPPER(E.DocNo)
        LEFT JOIN #FM  FM   ON UPPER(FM.name)  = UPPER(E.DocNo)
        LEFT JOIN #VEH Veh  ON UPPER(Veh.name) = UPPER(E.Vehicle)
        LEFT JOIN #TRIP Tr  ON UPPER(Tr.name)  = UPPER(E.Trip)
        LEFT JOIN #AR  AR   ON UPPER(AR.name)  = UPPER(E.Place);

END;
GO
