IF EXISTS (
    SELECT 1
    FROM sys.all_objects
    WHERE LOWER(name) = LOWER('lgt_sp_VehicleTripReport')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_VehicleTripReport;
END
GO

CREATE PROCEDURE dbo.lgt_sp_VehicleTripReport
    @sFromDate       VARCHAR(20),
    @sToDate         VARCHAR(20),
    @sVehicleRowIds  VARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @dFromDate DATE = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sFromDate)), ''), 23);
    DECLARE @dToDate DATE = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sToDate)), ''), 23);
    DECLARE @dToDateExclusive DATE;
    DECLARE @lVehicleFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@sVehicleRowIds)), '') IS NULL THEN 0 ELSE 1 END;
    DECLARE @VehicleRowIds TABLE (RowId INT NOT NULL PRIMARY KEY);

    IF @dFromDate IS NULL OR @dToDate IS NULL
    BEGIN
        RAISERROR('From Date and To Date must be valid dates.', 16, 1);
        RETURN;
    END;

    IF @dFromDate > @dToDate
    BEGIN
        RAISERROR('From Date cannot be later than To Date.', 16, 1);
        RETURN;
    END;

    SET @dToDateExclusive = DATEADD(DAY, 1, @dToDate);

    IF @lVehicleFilter = 1
    BEGIN
        INSERT INTO @VehicleRowIds (RowId)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@sVehicleRowIds, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    ;WITH FilteredTrips AS
    (
        SELECT
            t.row_id AS TripRowId,
            t.trip_id AS TripNo,
            t.vehicle_no AS VehicleRowId,
            t.driver2employee AS DriverRowId,
            t.operation_km AS OperationKm,
            t.start_km AS TripStartKm,
            t.close_km AS TripCloseKm,
            t.createDate AS TripCreateDate
        FROM dbo.tbl_trip t
        WHERE t.createDate >= @dFromDate
          AND t.createDate < @dToDateExclusive
          -- Closed trips only: a trip is closed once the Trip Closing screen has saved its Close KM.
          -- Open trips (close_km NULL / 0) are not returned.
          AND ISNULL(t.close_km, 0) > 0
          AND (
                @lVehicleFilter = 0
                OR EXISTS (
                    SELECT 1
                    FROM @VehicleRowIds selectedVehicle
                    WHERE selectedVehicle.RowId = t.vehicle_no
                )
          )
    ),
    LhsTravel AS
    (
        SELECT
            route.lhs_route2lhs_head AS LhsRowId,
            MIN(route.dispatched_datetime) AS StartDateTime,
            -- End = park date & time of the LAST destination (highest seq_no) of the LHS
            (
                SELECT TOP (1) lastStop.parked_datetime
                FROM dbo.tbl_lhs_route_seq lastStop
                WHERE lastStop.lhs_route2lhs_head = route.lhs_route2lhs_head
                ORDER BY lastStop.seq_no DESC, lastStop.row_id DESC
            ) AS EndDateTime,
            SUM(CAST(route.actual_distance_traveled AS FLOAT)) AS ActualKm
        FROM dbo.tbl_lhs_route_seq route
        GROUP BY route.lhs_route2lhs_head
    ),
    LhsFuel AS
    (
        SELECT
            fuel.lhs_id2lhs_head AS LhsRowId,
            SUM(CAST(fuel.liter AS FLOAT)) AS DieselLitres
        FROM dbo.tbl_fuel_details fuel
        WHERE ISNULL(fuel.IsExcluded, 0) = 0
        GROUP BY fuel.lhs_id2lhs_head
    ),
    TripFuel AS
    (
        SELECT
            fuel.trip_id2trip_head AS TripRowId,
            SUM(CAST(fuel.liter AS FLOAT)) AS DieselLitres,
            SUM(CAST(ISNULL(fuel.total_amount, 0) AS FLOAT)) AS DieselExpenseAmount
        FROM dbo.tbl_fuel_details fuel
        INNER JOIN FilteredTrips filtered
            ON filtered.TripRowId = fuel.trip_id2trip_head
        WHERE ISNULL(fuel.IsExcluded, 0) = 0
        GROUP BY fuel.trip_id2trip_head
    ),
    LhsAdvance AS
    (
        SELECT
            advance.lhs_advance2lhs_head AS LhsRowId,
            SUM(CAST(ISNULL(advance.amount, 0) AS FLOAT)) AS AdvanceAmount
        FROM dbo.tbl_lhs_advance advance
        WHERE ISNULL(advance.IsExcluded, 0) = 0
        GROUP BY advance.lhs_advance2lhs_head
    ),
    TripActualKm AS
    (
        SELECT
            lhs.lhs_head2trip AS TripRowId,
            SUM(travel.ActualKm) AS ActualKm
        FROM dbo.tbl_lhs_head lhs
        INNER JOIN FilteredTrips filtered
            ON filtered.TripRowId = lhs.lhs_head2trip
        LEFT JOIN LhsTravel travel
            ON travel.LhsRowId = lhs.row_id
        WHERE ISNULL(lhs.IsExcluded, 0) = 0
        GROUP BY lhs.lhs_head2trip
    ),
    LhsSource AS
    (
        SELECT
            trip.TripRowId,
            trip.TripNo,
            trip.TripCreateDate,
            COALESCE(lhs.veh_no2vehicle_master, trip.VehicleRowId) AS VehicleRowId,
            vehicle.rto_no AS VehicleNo,
            lhs.row_id AS LhsRowId,
            lhs.lhs_no AS LhsNo,
            fromBranch.branch_name AS LhsFromBranch,
            toBranch.branch_name AS LhsToBranch,
            vehicleType.type_id AS VehicleType,
            -- Vehicle capacity as a number only (e.g. 30000.00), never text.
            -- Handles plain numbers ("30,000.00") and text like "ASHOK LAYLAND (30,000.00)".
            CAST(
                COALESCE(
                    TRY_CONVERT(DECIMAL(18,2), REPLACE(CAST(vehicleType.carry_capacity AS VARCHAR(100)), ',', '')),
                    TRY_CONVERT(DECIMAL(18,2), REPLACE(
                        SUBSTRING(CAST(vehicleType.carry_capacity AS VARCHAR(100)),
                                  NULLIF(CHARINDEX('(', CAST(vehicleType.carry_capacity AS VARCHAR(100))), 0) + 1,
                                  NULLIF(CHARINDEX(')', CAST(vehicleType.carry_capacity AS VARCHAR(100))), 0)
                                    - NULLIF(CHARINDEX('(', CAST(vehicleType.carry_capacity AS VARCHAR(100))), 0) - 1),
                        ',', ''))
                ) AS DECIMAL(18,2)) AS VehicleCapacity,
            lhs.lhs_weight AS LhsWeight,
            COALESCE(NULLIF(LTRIM(RTRIM(lhs.driver_name)), ''), employee.name) AS DriverName,
            employee.deposit_amount AS DriverDeposit,
            -- Start = LHS create date & time
            lhs.create_dt AS LhsStartDateTime,
            -- End = park date & time of the last destination of the LHS
            travel.EndDateTime AS LhsEndDateTime,
            trip.TripStartKm,
            trip.TripCloseKm,
            travel.ActualKm AS LhsActualKm,
            fuel.DieselLitres AS LhsDieselLitres,
            advance.AdvanceAmount AS LhsAdvance,
            lhs.std_freight AS LhsFreight,
            route.Distance AS LhsStandardKm,
            route.TatDays AS LhsTatDays,
            route.LatePenaltyAmount,
            route.DriverPenaltyPerKm,
            ISNULL(tripFuel.DieselLitres, 0) AS TripDieselLitres,
            ISNULL(tripFuel.DieselExpenseAmount, 0) AS TripDieselExpenseAmount,
            tripActualKm.ActualKm AS TripActualKm,
            trip.OperationKm,
            ROW_NUMBER() OVER (PARTITION BY trip.TripRowId ORDER BY lhs.row_id) AS LhsOrdinal,
            STUFF((
                SELECT ', ' + branch.branch_name
                FROM dbo.tbl_lhs_route_seq touching
                INNER JOIN dbo.tbl_branch branch
                    ON branch.row_id = touching.lhs_via_br_2branches
                WHERE touching.lhs_route2lhs_head = lhs.row_id
                  AND touching.lhs_via_br_2branches IS NOT NULL
                  AND touching.parked_datetime IS NOT NULL
                GROUP BY branch.branch_name
                ORDER BY MIN(touching.seq_no)
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS TouchingBranches
        FROM FilteredTrips trip
        INNER JOIN dbo.tbl_lhs_head lhs
            ON lhs.lhs_head2trip = trip.TripRowId
           AND ISNULL(lhs.IsExcluded, 0) = 0
        LEFT JOIN dbo.tbl_vehicle_master vehicle
            ON vehicle.row_id = COALESCE(lhs.veh_no2vehicle_master, trip.VehicleRowId)
        LEFT JOIN dbo.TBL_VEHICLE_TYPE vehicleType
            ON vehicleType.row_id = lhs.lhs_veh_type2vehicle_type
        LEFT JOIN dbo.tbl_branch fromBranch
            ON fromBranch.row_id = lhs.lhs_org_br2branch
        LEFT JOIN dbo.tbl_branch toBranch
            ON toBranch.row_id = lhs.lhs_final_br2branch
        LEFT JOIN dbo.tbl_employee_master employee
            ON employee.row_id = trip.DriverRowId
        LEFT JOIN LhsTravel travel
            ON travel.LhsRowId = lhs.row_id
        LEFT JOIN LhsFuel fuel
            ON fuel.LhsRowId = lhs.row_id
        LEFT JOIN LhsAdvance advance
            ON advance.LhsRowId = lhs.row_id
        LEFT JOIN TripFuel tripFuel
            ON tripFuel.TripRowId = trip.TripRowId
        LEFT JOIN TripActualKm tripActualKm
            ON tripActualKm.TripRowId = trip.TripRowId
        OUTER APPLY
        (
            SELECT TOP (1)
                routeMaster.distance AS Distance,
                routeMaster.tatdays AS TatDays,
                routeMaster.late_penalty_amount AS LatePenaltyAmount,
                routeMaster.driver_penalty_per_km AS DriverPenaltyPerKm
            FROM dbo.tbl_route_master routeMaster
            WHERE routeMaster.frombr2site = lhs.lhs_org_br2branch
              AND routeMaster.tobr2site = lhs.lhs_final_br2branch
            ORDER BY routeMaster.row_id
        ) route
    ),
    LhsCalculated AS
    (
        SELECT
            source.*,
            -- Keep report durations in whole minutes; the UI formats them as hours.minutes.
            CASE
                WHEN source.LhsStartDateTime IS NULL OR source.LhsEndDateTime IS NULL THEN NULL
                ELSE CONVERT(
                    BIGINT,
                    ROUND(
                        CAST(DATEDIFF_BIG(NANOSECOND, source.LhsStartDateTime, source.LhsEndDateTime) AS DECIMAL(38, 0))
                            / 60000000000.0,
                        0
                    )
                )
            END AS LhsTimeTakenMinutes,
            CASE
                WHEN source.LhsTatDays IS NULL THEN NULL
                ELSE CONVERT(BIGINT, FLOOR(CAST(source.LhsTatDays AS DECIMAL(18, 9)) * 1440))
            END AS LhsStandardTimeMinutes,
            CASE
                WHEN source.LhsStandardKm IS NULL THEN NULL
                ELSE source.LhsStandardKm
            END AS LhsStandardKmValue,
            CASE
                WHEN source.LhsActualKm IS NOT NULL THEN source.LhsActualKm
                WHEN source.LhsRowId IS NULL THEN source.OperationKm
                WHEN ISNULL(source.TripActualKm, 0) = 0
                     AND source.LhsOrdinal = 1 THEN source.OperationKm
                ELSE NULL
            END AS LhsTotalKm,
            CASE
                WHEN source.TripStartKm IS NOT NULL
                     AND ISNULL(source.TripCloseKm, 0) > 0
                     AND source.TripCloseKm >= source.TripStartKm
                THEN CAST(source.TripCloseKm AS FLOAT) - CAST(source.TripStartKm AS FLOAT)
                ELSE NULL
            END AS TripKmTravelled,
            SUM(source.LhsStandardKm) OVER (PARTITION BY source.TripRowId) AS TripStandardKm,
            -- tbl_trip has no route FK; use the route matched to the first LHS for the trip.
            MAX(CASE WHEN source.LhsOrdinal = 1 THEN source.DriverPenaltyPerKm END)
                OVER (PARTITION BY source.TripRowId) AS TripDriverPenaltyPerKm,
            CASE
                WHEN ISNULL(source.TripActualKm, 0) <> 0 THEN source.TripActualKm
                ELSE source.OperationKm
            END AS TripTotalKm
        FROM LhsSource source
    ),
    LhsPenalties AS
    (
        SELECT
            calculated.*,
            CASE
                WHEN calculated.LhsTimeTakenMinutes > calculated.LhsStandardTimeMinutes
                THEN calculated.LhsTimeTakenMinutes - calculated.LhsStandardTimeMinutes
                WHEN calculated.LhsTimeTakenMinutes IS NOT NULL
                     AND calculated.LhsStandardTimeMinutes IS NOT NULL THEN 0
                ELSE NULL
            END AS LhsExcessTimeMinutes,
            CASE
                WHEN calculated.TripKmTravelled > calculated.TripStandardKm
                THEN calculated.TripKmTravelled - calculated.TripStandardKm
                WHEN calculated.TripKmTravelled IS NOT NULL
                     AND calculated.TripStandardKm IS NOT NULL THEN 0
                ELSE NULL
            END AS TripExcessKm
        FROM LhsCalculated calculated
    ),
    ReportRows AS
    (
        SELECT
            penalties.*,
            CASE
                WHEN penalties.LhsExcessTimeMinutes > 0
                THEN penalties.LatePenaltyAmount
                ELSE NULL
            END AS LhsLatePenalty,
            CASE
                WHEN penalties.TripExcessKm IS NOT NULL
                     AND penalties.TripDriverPenaltyPerKm IS NOT NULL
                THEN penalties.TripExcessKm * penalties.TripDriverPenaltyPerKm
                ELSE NULL
            END AS TripExtraKmCharge,
            SUM(ISNULL(penalties.LhsFreight, 0))
                OVER (PARTITION BY penalties.TripRowId) AS TripFreight,
            MIN(penalties.LhsStartDateTime)
                OVER (PARTITION BY penalties.TripRowId) AS TripStartDateTime,
            MAX(penalties.LhsEndDateTime)
                OVER (PARTITION BY penalties.TripRowId) AS TripEndDateTime
        FROM LhsPenalties penalties
    )
    SELECT
        report.VehicleNo,
        report.VehicleRowId,
        report.TripRowId,
        report.TripNo,
        report.LhsRowId,
        report.LhsNo,
        report.LhsFromBranch,
        report.LhsToBranch,
        report.VehicleType,
        report.VehicleCapacity,
        report.LhsWeight,
        report.DriverName,
        report.DriverDeposit,
        report.LhsStartDateTime,
        report.LhsEndDateTime,
        report.LhsTimeTakenMinutes,
        report.LhsStandardTimeMinutes,
        report.LhsExcessTimeMinutes,
        report.LhsLatePenalty,
        -- Start / End KM come from tbl_trip.start_km / close_km (same fields the Trip Closing screen
        -- loads via lgt_sp_getTripEntityGraph). 0 / NULL means the KM has not been entered.
        CASE
            WHEN report.TripStartKm IS NULL THEN NULL
            WHEN ISNULL(report.TripStartKm, 0) = 0 AND ISNULL(report.TripCloseKm, 0) <= 0 THEN NULL
            ELSE CAST(report.TripStartKm AS FLOAT)
        END AS TripStartKm,
        CASE
            WHEN ISNULL(report.TripCloseKm, 0) <= 0 THEN NULL
            ELSE CAST(report.TripCloseKm AS FLOAT)
        END AS TripCloseKm,
        -- Total Km = End Km - Start Km (trip level); NULL when either KM is missing or End < Start.
        report.TripKmTravelled,
        report.LhsTotalKm,
        report.LhsStandardKmValue AS LhsStandardKm,
        report.TripExcessKm,
        report.TripExtraKmCharge,
        report.LhsDieselLitres,
        report.TripDieselLitres,
        report.TripDieselExpenseAmount,
        report.LhsAdvance,
        report.TripTotalKm,
        CASE
            WHEN report.TripStartDateTime IS NULL OR report.TripEndDateTime IS NULL THEN NULL
            WHEN DATEDIFF(SECOND, report.TripStartDateTime, report.TripEndDateTime) < 86400 THEN 1.0
            ELSE DATEDIFF(SECOND, report.TripStartDateTime, report.TripEndDateTime) / 86400.0
        END AS TripDays,
        report.TripFreight,
        report.TouchingBranches
    FROM ReportRows report
    ORDER BY report.VehicleNo, report.TripCreateDate, report.TripRowId, report.LhsRowId;

    ;WITH FilteredTrips AS
    (
        SELECT trip.row_id AS TripRowId
        FROM dbo.tbl_trip trip
        WHERE trip.createDate >= @dFromDate
          AND trip.createDate < @dToDateExclusive
          AND ISNULL(trip.close_km, 0) > 0
          AND (
                @lVehicleFilter = 0
                OR EXISTS (
                    SELECT 1
                    FROM @VehicleRowIds selectedVehicle
                    WHERE selectedVehicle.RowId = trip.vehicle_no
                )
          )
    ),
    TripChargeAmounts AS
    (
        SELECT
            trip.TripRowId,
            expense.charge2charge_head AS ChargeHeadRowId,
            SUM(CAST(ISNULL(expense.amount, 0) AS FLOAT)) AS ChargeHeadAmount
        FROM FilteredTrips trip
        INNER JOIN dbo.TBL_TRIP_EXPENSE_DETAILS expense
            ON expense.trip_id2trip_head = trip.TripRowId
        WHERE ISNULL(expense.IsExcluded, 0) = 0
        GROUP BY trip.TripRowId, expense.charge2charge_head
    ),
    TemplateChargeHeads AS
    (
        SELECT
            detail.chrg_tmpl_det2chrg_head AS ChargeHeadRowId,
            MIN(detail.[rank]) AS ChargeHeadSequence
        FROM dbo.tbl_chrg_tmpl_def template WITH (NOLOCK)
        INNER JOIN dbo.tbl_chrg_tmpl_det detail WITH (NOLOCK)
            ON detail.chrg_tmpl_det2chrg_tmpl_def = template.row_id
        WHERE template.tml_id = 'TRIPENTRY'
        GROUP BY detail.chrg_tmpl_det2chrg_head
    ),
    -- Heads of the TRIPENTRY template PLUS any head that actually has an expense on a filtered trip.
    -- Previously only template heads were returned, so expenses saved under other heads were dropped
    -- and Total Trip Cost showed 0 for those trips.
    TripEntryChargeHeads AS
    (
        SELECT
            charge.row_id AS ChargeHeadRowId,
            charge.title AS ChargeHeadName,
            MIN(heads.ChargeHeadSequence) AS ChargeHeadSequence
        FROM
        (
            SELECT ChargeHeadRowId, ChargeHeadSequence FROM TemplateChargeHeads
            UNION ALL
            SELECT DISTINCT ChargeHeadRowId, CAST(NULL AS INT) FROM TripChargeAmounts
        ) heads
        INNER JOIN dbo.TBL_CHRG_HEAD charge WITH (NOLOCK)
            ON charge.row_id = heads.ChargeHeadRowId
        GROUP BY charge.row_id, charge.title
    ),
    TripFastagAmounts AS
    (
        SELECT
            trip.TripRowId,
            SUM(CAST(ISNULL(fastag.amount, 0) AS FLOAT)) AS FastagAmount
        FROM dbo.tbl_toll_tax_detail fastag
        CROSS APPLY
        (
            SELECT COALESCE(NULLIF(fastag.trip2trip, 0), fastag.trip_id2trip_head) AS TripRowId
        ) fastagTrip
        INNER JOIN FilteredTrips trip
            ON trip.TripRowId = fastagTrip.TripRowId
        WHERE ISNULL(fastag.IsExcluded, 0) = 0
        GROUP BY trip.TripRowId
    ),
    TripDieselAmounts AS
    (
        SELECT
            trip.TripRowId,
            SUM(CAST(ISNULL(fuel.total_amount, 0) AS FLOAT)) AS DieselAmount
        FROM dbo.tbl_fuel_details fuel
        INNER JOIN FilteredTrips trip
            ON trip.TripRowId = fuel.trip_id2trip_head
        WHERE ISNULL(fuel.IsExcluded, 0) = 0
        GROUP BY trip.TripRowId
    )
    SELECT
        trip.TripRowId,
        chargeHead.ChargeHeadRowId,
        chargeHead.ChargeHeadName,
        chargeHead.ChargeHeadSequence,
        CASE
            WHEN UPPER(LTRIM(RTRIM(chargeHead.ChargeHeadName))) = 'FASTAG'
                THEN COALESCE(fastagAmounts.FastagAmount, amounts.ChargeHeadAmount, 0)
            WHEN UPPER(LTRIM(RTRIM(chargeHead.ChargeHeadName))) IN ('DIESEL EXP CALH', 'DIESEL EXP CDLH')
                THEN 0
            WHEN UPPER(LTRIM(RTRIM(chargeHead.ChargeHeadName))) IN ('DIESEL EXP', 'DIESEL EXPENSE')
                THEN COALESCE(dieselAmounts.DieselAmount, amounts.ChargeHeadAmount, 0)
            WHEN chargeHead.ChargeHeadName LIKE '%DIESEL%'
                THEN COALESCE(dieselAmounts.DieselAmount, amounts.ChargeHeadAmount, 0)
            ELSE ISNULL(amounts.ChargeHeadAmount, 0)
        END AS ChargeHeadAmount
    FROM FilteredTrips trip
    CROSS JOIN TripEntryChargeHeads chargeHead
    LEFT JOIN TripChargeAmounts amounts
        ON amounts.TripRowId = trip.TripRowId
       AND amounts.ChargeHeadRowId = chargeHead.ChargeHeadRowId
    LEFT JOIN TripFastagAmounts fastagAmounts
        ON fastagAmounts.TripRowId = trip.TripRowId
    LEFT JOIN TripDieselAmounts dieselAmounts
        ON dieselAmounts.TripRowId = trip.TripRowId
    ORDER BY
        trip.TripRowId,
        CASE WHEN chargeHead.ChargeHeadSequence IS NULL THEN 1 ELSE 0 END,
        chargeHead.ChargeHeadSequence,
        chargeHead.ChargeHeadRowId;
END
GO