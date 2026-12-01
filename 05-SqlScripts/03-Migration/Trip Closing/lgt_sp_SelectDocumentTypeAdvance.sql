USE [WEBTRANS_NG_CTS]
GO
/****** Object:  StoredProcedure [dbo].[lgt_sp_SelectDocumentTypeAdvance]    Script Date: 11/25/2026 6:08:56 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[lgt_sp_SelectDocumentTypeAdvance]
    @DocType VARCHAR(20) = NULL,
    @VehicleId VARCHAR(50) = NULL,
    @TripId VARCHAR(50) = NULL,
    @nTopRows INT = 200,
    @sUserSearchText VARCHAR(30) = '',
    @sUmbrellaSearchText VARCHAR(30) = '',
    @sExcludeRowIds VARCHAR(2000) = ''
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VehicleIdInt INT =
        TRY_CAST(NULLIF(@VehicleId, '') AS INT);

    DECLARE @TripIdInt INT =
        TRY_CAST(NULLIF(@TripId, '') AS INT);

    DECLARE @TripCreateDate DATETIME = NULL;
    DECLARE @IsCurrentOpenTrip BIT = 0;

    IF @TripIdInt IS NOT NULL
    BEGIN
        SELECT
            @VehicleIdInt = ISNULL(@VehicleIdInt, t.vehicle_no),
            @TripCreateDate = t.createDate
        FROM dbo.tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @TripIdInt;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.tbl_vehicle_master v WITH (NOLOCK)
            WHERE v.row_id = @VehicleIdInt
              AND v.row_id2trip = @TripIdInt
        )
        BEGIN
            SET @IsCurrentOpenTrip = 1;
        END;
    END;

    SET @DocType =
        NULLIF(UPPER(LTRIM(RTRIM(ISNULL(@DocType, '')))), '');

    IF @DocType = 'TS'
        SET @DocType = 'DRS';

    SELECT TOP (@nTopRows)
        X.Code,
        X.DocNo AS [Text],  -- Selected value shown in textbox
        X.DocNo,            -- Document number shown in popup
        X.DocType
    FROM
    (
        SELECT
            CAST(fm.row_id AS VARCHAR(50)) AS Code,
            fm.firstmile_no AS DocNo,
            'FIRSTMILE' AS DocType
        FROM dbo.TBL_FIRSTMILE_HEAD fm WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'FIRSTMILE')
          AND
          (
              @VehicleIdInt IS NULL
              OR fm.fm_vehicle2vehicle = @VehicleIdInt
          )
          AND
          (
              @TripIdInt IS NULL
              OR fm.fm_head2trip = @TripIdInt
              OR
              (
                  @IsCurrentOpenTrip = 1
                  AND ISNULL(fm.fm_head2trip, -1) IN (-1, 0)
                  AND COALESCE(
                          fm.createdatetime,
                          fm.tdate,
                          @TripCreateDate
                      ) >= ISNULL(
                          @TripCreateDate,
                          COALESCE(
                              fm.createdatetime,
                              fm.tdate,
                              @TripCreateDate
                          )
                      )
              )
          )

        UNION ALL

        SELECT
            CAST(lhs.row_id AS VARCHAR(50)) AS Code,
            lhs.lhs_no AS DocNo,
            'LHS' AS DocType
        FROM dbo.tbl_lhs_head lhs WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'LHS')
          AND ISNULL(lhs.IsExcluded, 0) = 0
          AND
          (
              @VehicleIdInt IS NULL
              OR lhs.veh_no2vehicle_master = @VehicleIdInt
          )
          AND
          (
              @TripIdInt IS NULL
              OR lhs.lhs_head2trip = @TripIdInt
              OR
              (
                  @IsCurrentOpenTrip = 1
                  AND ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)
                  AND COALESCE(
                          lhs.create_dt,
                          lhs.entry_date,
                          @TripCreateDate
                      ) >= ISNULL(
                          @TripCreateDate,
                          COALESCE(
                              lhs.create_dt,
                              lhs.entry_date,
                              @TripCreateDate
                          )
                      )
              )
          )

        UNION ALL

        SELECT
            CAST(ts.row_id AS VARCHAR(50)) AS Code,
            ts.temposheet_no AS DocNo,
            'DRS' AS DocType
        FROM dbo.TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'DRS')
          AND ISNULL(ts.IsExcluded, 0) = 0
          AND
          (
              @VehicleIdInt IS NULL
              OR ts.ts_vehicle2vehicle = @VehicleIdInt
          )
          AND
          (
              @TripIdInt IS NULL
              OR ts.ts_head2trip = @TripIdInt
              OR
              (
                  @IsCurrentOpenTrip = 1
                  AND ISNULL(ts.ts_head2trip, -1) IN (-1, 0)
                  AND COALESCE(
                          ts.createdatetime,
                          ts.tdate,
                          @TripCreateDate
                      ) >= ISNULL(
                          @TripCreateDate,
                          COALESCE(
                              ts.createdatetime,
                              ts.tdate,
                              @TripCreateDate
                          )
                      )
              )
          )
    ) X
    ORDER BY X.DocNo DESC;
END;
