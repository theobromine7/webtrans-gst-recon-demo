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
            t.createDate AS TripCreateDate
        FROM dbo.tbl_trip t
        WHERE t.createDate >= @dFromDate
          AND t.createDate < @dToDateExclusive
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
            MAX(route.parked_datetime) AS EndDateTime,
            SUM(CAST(route.actual_distance_traveled AS FLOAT)) AS ActualKm
        FROM dbo.tbl_lhs_route_seq route
        GROUP BY route.lhs_route2lhs_head
    ),
    LhsFuel AS
    (
        SELECT
            fuel.lhs_id2lhs_head AS LhsRowId,
            SUM(CAST(fuel.liter AS FLOAT)) AS DieselLitres,
            MIN(fuel.openodo_meter) AS StartKm,
            MAX(fuel.closedoldodo_meter) AS EndKm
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
            SUM(CAST(ISNULL(expense.amount, 0) AS FLOAT)) AS AllCharges,
            SUM(CASE WHEN charge.title LIKE '%DIESEL%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS DieselCharges,
            SUM(CASE WHEN charge.title LIKE '%FLEET%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS FleetCharges,
            SUM(CASE WHEN charge.title LIKE '%GREEN%TAX%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS GreenTax,
            SUM(CASE WHEN charge.title LIKE '%TOLL%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Toll,
            SUM(CASE WHEN charge.title LIKE '%HAMALI%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Hamali,
            SUM(CASE WHEN charge.title LIKE '%LUNCH%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Lunch,
            SUM(CASE WHEN charge.title LIKE '%ROAD%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Road,
            SUM(CASE WHEN charge.title LIKE '%WEIGH%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS WeighBridge,
            SUM(CASE WHEN charge.title LIKE '%DRIVER%SALARY%'
                           AND charge.title NOT LIKE '%FINAL%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS DriverSalary,
            SUM(CASE WHEN charge.title LIKE '%REIMBURS%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS DriverReimbursement,
            SUM(CASE WHEN charge.title LIKE '%TYRE%PUNCTURE%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS TyrePuncture,
            SUM(CASE WHEN charge.title LIKE '%INCENTIVE%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Incentives,
            SUM(CASE WHEN charge.title LIKE '%TYRE%PURCHASE%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS TyrePurchase,
            SUM(CASE WHEN charge.title LIKE '%MAINT%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS Maintenance,
            SUM(CASE WHEN charge.title LIKE '%FINAL%SALARY%'
                           OR charge.title LIKE '%SALARY%FINAL%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS DriverFinalSalary,
            SUM(CASE WHEN charge.title LIKE '%TRAFFIC%CHALLAN%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS TrafficChallan,
            SUM(CASE WHEN charge.title LIKE '%RTO%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS RTO,
            SUM(CASE WHEN charge.title LIKE '%SALARY%ADVANCE%'
                           OR charge.title LIKE '%ADVANCE%SALARY%'
                     THEN CAST(ISNULL(expense.amount, 0) AS FLOAT) ELSE 0 END) AS SalaryAdvance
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
            fromCity.city_name AS LhsFromCity,
            toCity.city_name AS LhsToCity,
            vehicleType.type_id AS VehicleType,
            vehicleType.carry_capacity AS VehicleCapacity,
            lhs.lhs_weight AS LhsWeight,
            COALESCE(NULLIF(LTRIM(RTRIM(lhs.driver_name)), ''), employee.name) AS DriverName,
            employee.deposit_amount AS DriverDeposit,
            COALESCE(travel.StartDateTime, lhs.entry_date, lhs.create_dt) AS LhsStartDateTime,
            travel.EndDateTime AS LhsEndDateTime,
            fuel.StartKm AS LhsStartKm,
            fuel.EndKm AS LhsEndKm,
            travel.ActualKm AS LhsActualKm,
            fuel.DieselLitres AS LhsDieselLitres,
            ISNULL(advance.AdvanceAmount, 0) AS LhsAdvance,
            lhs.std_freight AS LhsFreight,
            route.Distance AS LhsStandardKm,
            route.TatDays AS LhsTatDays,
            route.LatePenaltyAmount,
            route.DriverPenaltyPerKm,
            ISNULL(tripFuel.DieselLitres, 0) AS TripDieselLitres,
            ISNULL(charges.AllCharges, 0) AS TripAllCharges,
            ISNULL(charges.DieselCharges, 0) AS TripDieselCharges,
            ISNULL(charges.FleetCharges, 0) AS TripFleetCharges,
            ISNULL(charges.GreenTax, 0) AS TripGreenTax,
            ISNULL(charges.Toll, 0) AS TripToll,
            ISNULL(charges.Hamali, 0) AS TripHamali,
            ISNULL(charges.Lunch, 0) AS TripLunch,
            ISNULL(charges.Road, 0) AS TripRoad,
            ISNULL(charges.WeighBridge, 0) AS TripWeighBridge,
            ISNULL(charges.DriverSalary, 0) AS TripDriverSalary,
            ISNULL(charges.DriverReimbursement, 0) AS TripDriverReimbursement,
            ISNULL(charges.TyrePuncture, 0) AS TripTyrePuncture,
            ISNULL(charges.Incentives, 0) AS TripIncentives,
            ISNULL(charges.TyrePurchase, 0) AS TripTyrePurchase,
            ISNULL(charges.Maintenance, 0) AS TripMaintenance,
            ISNULL(charges.DriverFinalSalary, 0) AS TripDriverFinalSalary,
            ISNULL(charges.TrafficChallan, 0) AS TripTrafficChallan,
            ISNULL(charges.RTO, 0) AS TripRTO,
            ISNULL(charges.SalaryAdvance, 0) AS TripSalaryAdvance,
            ISNULL(charges.Maintenance, 0) AS TripMaintenanceCost,
            ISNULL(tripAdvance.AdvanceAmount, 0) AS TripAdvanceTotal,
            tripActualKm.ActualKm AS TripActualKm,
            trip.OperationKm,
            ROW_NUMBER() OVER (PARTITION BY trip.TripRowId ORDER BY lhs.row_id) AS LhsOrdinal,
            STUFF((
                SELECT ' -> ' + branch.branch_name
                FROM dbo.tbl_lhs_route_seq touching
                INNER JOIN dbo.tbl_branch branch
                    ON branch.row_id = touching.lhs_route_add2branch
                WHERE touching.lhs_route2lhs_head = lhs.row_id
                  AND touching.parked_datetime IS NOT NULL
                ORDER BY touching.seq_no
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)'), 1, 4, '') AS TouchingBranches
        FROM FilteredTrips trip
        LEFT JOIN dbo.tbl_lhs_head lhs
            ON lhs.lhs_head2trip = trip.TripRowId
           AND ISNULL(lhs.IsExcluded, 0) = 0
        LEFT JOIN dbo.tbl_vehicle_master vehicle
            ON vehicle.row_id = COALESCE(lhs.veh_no2vehicle_master, trip.VehicleRowId)
        LEFT JOIN dbo.TBL_VEHICLE_TYPE vehicleType
            ON vehicleType.row_id = lhs.lhs_veh_type2vehicle_type
        LEFT JOIN dbo.tbl_city fromCity
            ON fromCity.row_id = lhs.from_city2city
        LEFT JOIN dbo.tbl_city toCity
            ON toCity.row_id = lhs.lhs_city2city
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
            CASE
                WHEN source.LhsStartDateTime IS NULL OR source.LhsEndDateTime IS NULL THEN NULL
                ELSE DATEDIFF(SECOND, source.LhsStartDateTime, source.LhsEndDateTime) / 3600.0
            END AS LhsTimeTakenHours,
            CASE
                WHEN source.LhsTatDays IS NULL THEN NULL
                ELSE source.LhsTatDays * 24.0
            END AS LhsStandardTimeHours,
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
                WHEN calculated.LhsTimeTakenHours > calculated.LhsStandardTimeHours
                THEN calculated.LhsTimeTakenHours - calculated.LhsStandardTimeHours
                WHEN calculated.LhsTimeTakenHours IS NOT NULL
                     AND calculated.LhsStandardTimeHours IS NOT NULL THEN 0
                ELSE NULL
            END AS LhsExcessTimeHours,
            CASE
                WHEN calculated.LhsTotalKm > calculated.LhsStandardKmValue
                THEN calculated.LhsTotalKm - calculated.LhsStandardKmValue
                WHEN calculated.LhsTotalKm IS NOT NULL
                     AND calculated.LhsStandardKmValue IS NOT NULL THEN 0
                ELSE NULL
            END AS LhsExcessKm
        FROM LhsCalculated calculated
    ),
    ReportRows AS
    (
        SELECT
            penalties.*,
            CASE
                WHEN penalties.LhsExcessTimeHours > 0
                THEN ISNULL(penalties.LatePenaltyAmount, 0)
                ELSE 0
            END AS LhsLatePenalty,
            CASE
                WHEN penalties.LhsExcessKm > 0
                THEN penalties.LhsExcessKm * ISNULL(penalties.DriverPenaltyPerKm, 0)
                ELSE 0
            END AS LhsExtraKmCharge,
            SUM(CASE WHEN penalties.LhsExcessTimeHours > 0
                     THEN ISNULL(penalties.LatePenaltyAmount, 0) ELSE 0 END)
                OVER (PARTITION BY penalties.TripRowId) AS TripLatePenaltyTotal,
            SUM(CASE WHEN penalties.LhsExcessKm > 0
                     THEN penalties.LhsExcessKm * ISNULL(penalties.DriverPenaltyPerKm, 0) ELSE 0 END)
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
        report.LhsFromCity,
        report.LhsToCity,
        report.VehicleType,
        report.VehicleCapacity,
        report.LhsWeight,
        report.DriverName,
        report.DriverDeposit,
        report.LhsStartDateTime,
        report.LhsEndDateTime,
        report.LhsTimeTakenHours,
        report.LhsStandardTimeHours,
        report.LhsExcessTimeHours,
        report.LhsLatePenalty,
        report.LhsStartKm,
        report.LhsEndKm,
        report.LhsTotalKm,
        report.LhsStandardKmValue AS LhsStandardKm,
        report.LhsExcessKm,
        report.LhsExtraKmCharge,
        report.LhsDieselLitres,
        report.TripDieselLitres,
        report.TripAllCharges - report.TripDieselCharges AS TripExDieselExp,
        report.TripAllCharges - report.TripDieselCharges - report.TripFleetCharges AS TripExFleetExp,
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
        report.TripDriverFinalSalary
            - report.TripTrafficChallan
            - report.TripRTO
            - report.TripAdvanceTotal
            - report.TripSalaryAdvance
            - report.TripLatePenaltyTotal
            - report.TripExtraKmChargeTotal AS TripFinalPayable,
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

END
GO
