SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE dbo.lgt_trip_settlement_sheet
    @trip_id NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    SET @trip_id = NULLIF(LTRIM(RTRIM(@trip_id)), N'');

    IF @trip_id IS NULL
        THROW 50001, 'Trip ID is required.', 1;

    IF (SELECT COUNT_BIG(1) FROM dbo.tbl_trip WHERE trip_id = @trip_id) > 1
        THROW 50002, 'Trip ID is not unique in dbo.tbl_trip.', 1;

    DECLARE @TripRowId INT;
    DECLARE @VehicleId INT;
    DECLARE @VehicleCurrentTripId INT;
    DECLARE @TripCreateDate DATETIME;
    DECLARE @IsFinalClose BIT;

    SELECT
        @TripRowId = t.row_id,
        @VehicleId = TRY_CONVERT(INT, t.vehicle_no),
        @TripCreateDate = t.createDate,
        @IsFinalClose = t.is_final_close
    FROM dbo.tbl_trip AS t
    WHERE t.trip_id = @trip_id;

    IF @TripRowId IS NULL
        THROW 50003, 'Trip ID was not found in dbo.tbl_trip.', 1;

    SELECT @VehicleCurrentTripId = vm.row_id2trip
    FROM dbo.tbl_vehicle_master AS vm
    WHERE vm.row_id = @VehicleId;

    ;WITH TripInfo AS
    (
        SELECT
            t.row_id,
            t.trip_id,
            t.driver_name,
            t.createDate,
            t.close_date,
            t.start_km,
            t.close_km,
            t.loaded_km,
            t.empty_run_km,
            TRY_CONVERT(INT, t.vehicle_no) AS vehicle_id,
            vm.rto_no,
            vt.type_id,
            b.branch_name AS closing_branch,
            u.login_id AS trip_user
        FROM dbo.tbl_trip AS t
        LEFT JOIN dbo.tbl_vehicle_master AS vm
            ON vm.row_id = TRY_CONVERT(INT, t.vehicle_no)
        LEFT JOIN dbo.tbl_vehicle_type AS vt
            ON vt.row_id = vm.vehicle2vehicle_type
        LEFT JOIN dbo.tbl_branch AS b
            ON b.row_id = t.trip_create2branch
        LEFT JOIN dbo.tbl_user AS u
            ON u.row_id = t.trip_create2user
        WHERE t.row_id = @TripRowId
    ),
    Movements AS
    (
        SELECT
            CAST('LHS' AS VARCHAR(20)) AS document_type,
            lhs.row_id AS document_row_id,
            lhs.lhs_no AS document_no,
            COALESCE(lhs.entry_date, lhs.create_dt) AS document_date,
            lhs.demand_amount AS freight_amount,
            lhs.lhs_weight AS total_weight,
            COALESCE(vendor.cust_name, '') AS party_name,
            COALESCE(from_branch.branch_name, '') AS from_name,
            COALESCE(to_branch.branch_name, '') AS to_name,
            CASE
                WHEN COALESCE(NULLIF(LTRIM(RTRIM(from_area.name)), ''), from_branch.branch_name) IS NULL
                 AND COALESCE(NULLIF(LTRIM(RTRIM(to_area.name)), ''), to_branch.branch_name) IS NULL
                    THEN ''
                ELSE CONCAT(
                    COALESCE(NULLIF(LTRIM(RTRIM(from_area.name)), ''), from_branch.branch_name, ''),
                    ' - ',
                    COALESCE(NULLIF(LTRIM(RTRIM(to_area.name)), ''), to_branch.branch_name, '')
                )
            END AS route_name
        FROM dbo.tbl_lhs_head AS lhs
        LEFT JOIN dbo.tbl_bus_cust AS vendor
            ON vendor.row_id = lhs.lhs_veh_vendor2bus_cust
        LEFT JOIN dbo.tbl_branch AS from_branch
            ON from_branch.row_id = lhs.lhs_org_br2branch
        LEFT JOIN dbo.tbl_branch AS to_branch
            ON to_branch.row_id = lhs.lhs_final_br2branch
        LEFT JOIN dbo.tbl_area AS from_area
            ON from_area.row_id = lhs.lhs_from_area2area
        LEFT JOIN dbo.tbl_area AS to_area
            ON to_area.row_id = lhs.lhs_to_area2area
        WHERE ISNULL(lhs.IsExcluded, 0) = 0
          AND
          (
              lhs.lhs_head2trip = @TripRowId
              OR
              (
                  ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)
                  AND lhs.veh_no2vehicle_master = @VehicleId
                  AND
                  (
                      ISNULL(@IsFinalClose, 0) = 1
                      OR
                      (
                          @VehicleCurrentTripId = @TripRowId
                          AND COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate)
                              >= ISNULL(@TripCreateDate, COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate))
                      )
                  )
              )
          )

        UNION ALL

        SELECT
            CAST('DRS' AS VARCHAR(20)) AS document_type,
            drs.row_id AS document_row_id,
            drs.temposheet_no AS document_no,
            COALESCE(drs.tdate, drs.createdatetime) AS document_date,
            freight.amount AS freight_amount,
            CAST(NULL AS FLOAT) AS total_weight,
            COALESCE(vendor.cust_name, '') AS party_name,
            COALESCE(from_area.name, '') AS from_name,
            COALESCE(to_area.name, '') AS to_name,
            CASE
                WHEN NULLIF(LTRIM(RTRIM(from_area.name)), '') IS NULL
                 AND NULLIF(LTRIM(RTRIM(to_area.name)), '') IS NULL
                    THEN ''
                ELSE CONCAT(
                    COALESCE(from_area.name, ''),
                    ' - ',
                    COALESCE(to_area.name, '')
                )
            END AS route_name
        FROM dbo.TBL_TEMPOSHEET_HEAD AS drs
        LEFT JOIN dbo.tbl_bus_cust AS vendor
            ON vendor.row_id = drs.vendor2bus_Cust
        LEFT JOIN dbo.tbl_area AS from_area
            ON from_area.row_id = drs.temofrom2Area
        LEFT JOIN dbo.tbl_area AS to_area
            ON to_area.row_id = drs.tempoto2Area
        OUTER APPLY
        (
            SELECT SUM(charge.amount) AS amount
            FROM dbo.TBL_TS_PURCHASE_CHARGES AS charge
            INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
                ON charge_head.row_id = charge.ts_purchase_chrg2chrg_head
            WHERE charge.ts_purchase_chrg2ts_head = drs.row_id
              AND charge_head.chrg_code = '@FRT'
              AND ISNULL(charge.IsExcluded, 0) = 0
        ) AS freight
        WHERE ISNULL(drs.IsExcluded, 0) = 0
          AND
          (
              drs.ts_head2trip = @TripRowId
              OR
              (
                  ISNULL(drs.ts_head2trip, -1) IN (-1, 0)
                  AND drs.ts_vehicle2vehicle = @VehicleId
                  AND
                  (
                      ISNULL(@IsFinalClose, 0) = 1
                      OR
                      (
                          @VehicleCurrentTripId = @TripRowId
                          AND COALESCE(drs.createdatetime, drs.tdate, @TripCreateDate)
                              >= ISNULL(@TripCreateDate, COALESCE(drs.createdatetime, drs.tdate, @TripCreateDate))
                      )
                  )
              )
          )
    )
    SELECT
        trip.trip_id AS tripid,
        trip.rto_no,
        trip.createDate AS from_date,
        trip.close_date AS to_date,
        trip.close_date AS settle_date,
        CAST('' AS VARCHAR(500)) AS remarks,
        trip.driver_name AS dricer_first,
        CASE
            WHEN trip.start_km IS NOT NULL
             AND trip.close_km IS NOT NULL
             AND trip.close_km >= trip.start_km
                THEN trip.close_km - trip.start_km
            ELSE 0
        END AS km_run,
        trip.start_km AS trip_start_km,
        trip.close_km AS trip_end_km,
        movement.document_date AS loadingrreport_date,
        movement.party_name AS party_name,
        movement.from_name AS lhs_frmbranch,
        movement.to_name AS lhs_tobranch,
        movement.document_date AS lDate,
        movement.route_name AS routess,
        CAST(NULL AS DATETIME) AS Rptudate,
        CAST(NULL AS DATETIME) AS lar_unload_date,
        CAST(NULL AS INT) AS Trip_diff,
        CAST(NULL AS FLOAT) AS goods_qty,
        movement.total_weight AS TotalWt,
        movement.freight_amount AS fri_amt,
        movement.document_no AS challen_no,
        CAST(NULL AS DATETIME) AS billdate,
        CAST('' AS VARCHAR(100)) AS ref_no,
        CAST('' AS VARCHAR(200)) AS branch_pump,
        CAST('' AS VARCHAR(500)) AS bill_remarks,
        ROW_NUMBER() OVER
        (
            PARTITION BY movement.document_no
            ORDER BY movement.document_date, movement.document_row_id
        ) AS trip_rank,
        CAST(NULL AS FLOAT) AS qty,
        CAST(NULL AS FLOAT) AS disel_amt,
        CAST(NULL AS FLOAT) AS cash,
        expense.trip_ex_amt AS trip_ex_amt,
        CAST('' AS VARCHAR(100)) AS trip_ex_chrg,
        ROW_NUMBER() OVER
        (
            PARTITION BY movement.document_type
            ORDER BY movement.document_date, movement.document_row_id
        ) AS trip_qty_rank,
        CASE
            WHEN trip.createDate IS NOT NULL AND trip.close_date IS NOT NULL
                THEN DATEDIFF(DAY, trip.createDate, trip.close_date)
            ELSE NULL
        END AS trip_days,
        toll.etagcharges,
        CAST(NULL AS FLOAT) AS total_amount,
        toll.etal_remark,
        trip.type_id,
        CAST(NULL AS INT) AS trip_closing_id,
        CAST(NULL AS FLOAT) AS Detention,
        CAST(NULL AS FLOAT) AS Loading,
        CAST(NULL AS FLOAT) AS Unloading,
        CAST(NULL AS FLOAT) AS Dala,
        CAST('' AS VARCHAR(200)) AS billing_party,
        trip.trip_user AS Trip_user,
        trip.closing_branch AS ClosingBranch,
        ROW_NUMBER() OVER
        (
            PARTITION BY CAST('' AS VARCHAR(100))
            ORDER BY movement.document_date, movement.document_row_id
        ) AS trip_exp_rank
    FROM TripInfo AS trip
    INNER JOIN Movements AS movement
        ON 1 = 1
    OUTER APPLY
    (
        SELECT SUM(expense.amount) AS trip_ex_amt
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS expense
        WHERE expense.trip_id2trip_head = @TripRowId
          AND ISNULL(expense.IsExcluded, 0) = 0
    ) AS expense
    OUTER APPLY
    (
        SELECT
            SUM(toll.amount) AS etagcharges,
            STRING_AGG(CONVERT(NVARCHAR(MAX), NULLIF(LTRIM(RTRIM(toll.remark)), '')), N' + ') AS etal_remark
        FROM dbo.tbl_toll_tax_detail AS toll
        WHERE toll.trip2trip = @TripRowId
          AND ISNULL(toll.IsExcluded, 0) = 0
    ) AS toll
    ORDER BY movement.document_date, movement.document_row_id;
END
GO
