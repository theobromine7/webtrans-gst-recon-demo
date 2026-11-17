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
            SUM(CAST(fuel.liter AS FLOAT)) AS DieselLitres
        FROM dbo.tbl_fuel_details fuel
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
    TripAdvance AS
    (
        SELECT
            lhs.lhs_head2trip AS TripRowId,
            SUM(CAST(ISNULL(advance.amount, 0) AS FLOAT)) AS AdvanceAmount
        FROM dbo.tbl_lhs_advance advance
        INNER JOIN dbo.tbl_lhs_head lhs
            ON lhs.row_id = advance.lhs_advance2lhs_head
        WHERE ISNULL(advance.IsExcluded, 0) = 0
          AND lhs.lhs_head2trip IS NOT NULL
          AND ISNULL(lhs.IsExcluded, 0) = 0
        GROUP BY lhs.lhs_head2trip
    ),
    TripCharges AS
    (
        SELECT
            expense.trip_id2trip_head AS TripRowId,
            SUM(CAST(expense.amount AS FLOAT)) AS AllCharges,
            SUM(CASE WHEN charge.title LIKE '%DIESEL%'
                     THEN CAST(expense.amount AS FLOAT) END) AS DieselCharges,
            SUM(CASE WHEN charge.title LIKE '%FLEET%'
                     THEN CAST(expense.amount AS FLOAT) END) AS FleetCharges,
            SUM(CASE WHEN charge.title LIKE '%GREEN%TAX%'
                     THEN CAST(expense.amount AS FLOAT) END) AS GreenTax,
            SUM(CASE WHEN charge.title LIKE '%TOLL%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Toll,
            SUM(CASE WHEN charge.title LIKE '%HAMALI%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Hamali,
            SUM(CASE WHEN charge.title LIKE '%LUNCH%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Lunch,
            SUM(CASE WHEN charge.title LIKE '%ROAD%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Road,
            SUM(CASE WHEN charge.title LIKE '%WEIGH%'
                     THEN CAST(expense.amount AS FLOAT) END) AS WeighBridge,
            SUM(CASE WHEN charge.title LIKE '%DRIVER%SALARY%'
                           AND charge.title NOT LIKE '%FINAL%'
                     THEN CAST(expense.amount AS FLOAT) END) AS DriverSalary,
            SUM(CASE WHEN charge.title LIKE '%REIMBURS%'
                     THEN CAST(expense.amount AS FLOAT) END) AS DriverReimbursement,
            SUM(CASE WHEN charge.title LIKE '%TYRE%PUNCTURE%'
                     THEN CAST(expense.amount AS FLOAT) END) AS TyrePuncture,
            SUM(CASE WHEN charge.title LIKE '%INCENTIVE%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Incentives,
            SUM(CASE WHEN charge.title LIKE '%TYRE%PURCHASE%'
                     THEN CAST(expense.amount AS FLOAT) END) AS TyrePurchase,
            SUM(CASE WHEN charge.title LIKE '%MAINT%'
                     THEN CAST(expense.amount AS FLOAT) END) AS Maintenance,
            SUM(CASE WHEN charge.title LIKE '%FINAL%SALARY%'
                           OR charge.title LIKE '%SALARY%FINAL%'
                     THEN CAST(expense.amount AS FLOAT) END) AS DriverFinalSalary,
            SUM(CASE WHEN charge.title LIKE '%TRAFFIC%CHALLAN%'
                     THEN CAST(expense.amount AS FLOAT) END) AS TrafficChallan,
            SUM(CASE WHEN charge.title LIKE '%RTO%'
                     THEN CAST(expense.amount AS FLOAT) END) AS RTO,
            SUM(CASE WHEN charge.title LIKE '%SALARY%ADVANCE%'
                           OR charge.title LIKE '%ADVANCE%SALARY%'
                     THEN CAST(expense.amount AS FLOAT) END) AS SalaryAdvance
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS expense
        LEFT JOIN dbo.TBL_CHRG_HEAD charge
            ON charge.row_id = expense.charge2charge_head
        WHERE ISNULL(expense.IsExcluded, 0) = 0
        GROUP BY expense.trip_id2trip_head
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
            charges.AllCharges AS TripAllCharges,
            charges.DieselCharges AS TripDieselCharges,
            charges.FleetCharges AS TripFleetCharges,
            charges.GreenTax AS TripGreenTax,
            charges.Toll AS TripToll,
            charges.Hamali AS TripHamali,
            charges.Lunch AS TripLunch,
            charges.Road AS TripRoad,
            charges.WeighBridge AS TripWeighBridge,
            charges.DriverSalary AS TripDriverSalary,
            charges.DriverReimbursement AS TripDriverReimbursement,
            charges.TyrePuncture AS TripTyrePuncture,
            charges.Incentives AS TripIncentives,
            charges.TyrePurchase AS TripTyrePurchase,
            charges.Maintenance AS TripMaintenance,
            charges.DriverFinalSalary AS TripDriverFinalSalary,
            charges.TrafficChallan AS TripTrafficChallan,
            charges.RTO AS TripRTO,
            charges.SalaryAdvance AS TripSalaryAdvance,
            charges.Maintenance AS TripMaintenanceCost,
            ISNULL(tripAdvance.AdvanceAmount, 0) AS TripAdvanceTotal,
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
        LEFT JOIN TripCharges charges
            ON charges.TripRowId = trip.TripRowId
        LEFT JOIN TripAdvance tripAdvance
            ON tripAdvance.TripRowId = trip.TripRowId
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
                ELSE DATEDIFF_BIG(NANOSECOND, source.LhsStartDateTime, source.LhsEndDateTime) / 60000000000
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
            SUM(CASE WHEN penalties.LhsExcessTimeMinutes > 0
                     THEN ISNULL(penalties.LatePenaltyAmount, 0) ELSE 0 END)
                OVER (PARTITION BY penalties.TripRowId) AS TripLatePenaltyTotal,
            SUM(CASE WHEN penalties.LhsOrdinal = 1
                          AND penalties.TripExcessKm IS NOT NULL
                          AND penalties.TripDriverPenaltyPerKm IS NOT NULL
                     THEN penalties.TripExcessKm * penalties.TripDriverPenaltyPerKm ELSE 0 END)
                OVER (PARTITION BY penalties.TripRowId) AS TripExtraKmChargeTotal,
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
        report.TripAllCharges - ISNULL(report.TripDieselCharges, 0) AS TripExDieselExp,
        report.TripAllCharges - ISNULL(report.TripDieselCharges, 0) - ISNULL(report.TripFleetCharges, 0) AS TripExFleetExp,
        report.TripGreenTax,
        report.TripToll,
        report.TripHamali,
        report.TripLunch,
        report.TripRoad,
        report.TripWeighBridge,
        report.TripDriverSalary,
        report.TripDriverReimbursement,
        report.TripTyrePuncture,
        report.TripIncentives,
        report.TripTyrePurchase,
        report.TripMaintenance,
        report.TripDriverFinalSalary,
        report.TripTrafficChallan,
        report.TripRTO,
        report.LhsAdvance,
        report.TripSalaryAdvance,
        ISNULL(report.TripDriverFinalSalary, 0)
            - ISNULL(report.TripTrafficChallan, 0)
            - ISNULL(report.TripRTO, 0)
            - ISNULL(report.TripAdvanceTotal, 0)
            - ISNULL(report.TripSalaryAdvance, 0)
            - ISNULL(report.TripLatePenaltyTotal, 0)
            - ISNULL(report.TripExtraKmChargeTotal, 0) AS TripFinalPayable,
        report.TripAllCharges,
        report.TripMaintenanceCost,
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

    SELECT
        trip.row_id AS TripRowId,
        charge.row_id AS ChargeHeadRowId,
        charge.title AS ChargeHeadName,
        SUM(CAST(ISNULL(expense.amount, 0) AS FLOAT)) AS ChargeHeadAmount
    FROM dbo.tbl_trip trip
    INNER JOIN dbo.TBL_TRIP_EXPENSE_DETAILS expense
        ON expense.trip_id2trip_head = trip.row_id
    INNER JOIN dbo.TBL_CHRG_HEAD charge
        ON charge.row_id = expense.charge2charge_head
    WHERE trip.createDate >= @dFromDate
      AND trip.createDate < @dToDateExclusive
      AND ISNULL(trip.close_km, 0) > 0
      AND ISNULL(expense.IsExcluded, 0) = 0
      AND (
            @lVehicleFilter = 0
            OR EXISTS (
                SELECT 1
                FROM @VehicleRowIds selectedVehicle
                WHERE selectedVehicle.RowId = trip.vehicle_no
            )
      )
    GROUP BY trip.row_id, charge.row_id, charge.title
    ORDER BY trip.row_id, charge.title;
END
GO