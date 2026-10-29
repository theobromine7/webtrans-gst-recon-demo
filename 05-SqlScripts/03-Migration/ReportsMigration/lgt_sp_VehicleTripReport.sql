/* ============================================================================================
   lgt_sp_VehicleTripReport
   --------------------------------------------------------------------------------------------
   Recreates the layout of VehicleTripReport_Format.xlsx (vertical matrix):
     - one row per LHS (the "TCS NO / lhs" columns of the workbook)
     - trip level facts are repeated on every LHS row of that trip and de-duplicated by the
       Angular component (by TripRowId) before they are summed into the "Total" column.
     - LHS level facts (weight, start/end km, time, per LHS charges) are reported per LHS.

   Parameters (all supplied by the generic executesp endpoint as strings)
     @sFromDate      From date (inclusive)  - trip.createDate
     @sToDate        To date   (inclusive)  - trip.createDate
     @sVehicleRowIds Comma separated tbl_vehicle_master.row_id list ('' / NULL = all vehicles)

   Data sources / joins
     tbl_trip                 t   - trip header (createDate is the date filter)
     TBL_LHS_HEAD             lh  - LHS documents of the trip (lh.lhs_head2trip = t.row_id)
     tbl_vehicle_master       vm  - rto_no (vehicle number)
     TBL_VEHICLE_TYPE         vt  - type_id / carry_capacity
     TBL_CITY                 fc/tc - from / to city
     TBL_LHS_ROUTE_SEQ        rs  - start (first dispatch/park), end (final park), touching branches
     tbl_route_master         rm  - distance / tatdays / route_name (LHS origin -> final branch)
     tbl_lhs_advance          adv - "Advance to Driver for Road Expenses"
     TBL_TRIP_EXPENSE_DETAILS ex  - trip charge heads
     TBL_CHRG_HEAD            ch  - charge head title / legacy id
     tbl_fuel_details         fl  - diesel litres

   Attribution rule for expenses / fuel (no double counting)
     1. If the row has a valid lhs_id2lhs_head belonging to the selected trip  -> that LHS.
     2. Else if it has a transaction date inside exactly one LHS operating window (first movement
        .. final park, ordered by LHS start)                                        -> that LHS.
     3. Else                                                                       -> trip level,
        returned once per LHS row as Trip* values and used only in the Total column by Angular.

   Charge head grouping is title driven (case-insensitive LIKE). Only when the title is empty the
   legacy ids from Sheet2 of the workbook are used as a fallback (1 GreenTax, 2/3 Road,
   4/5 Diesel, 6/7 Toll, 8 Maintenance, 9 RTO, 10 TyrePuncture, 11 Hamali, 12 WeighBridge,
   13 Lunch, 15 Fleet, 16 Escort). Unmatched charge heads fall into "Other".

   Prerequisites (already part of the trip closing scripts):
     TripClosingA\trip_closing_relationship_columns.sql adds IsExcluded to tbl_fuel_details,
     tbl_lhs_advance, tbl_lhs_head and TBL_TRIP_EXPENSE_DETAILS.

   Fields of the workbook that have no database source are NOT invented here and are rendered as
   N/A by the Angular component: Driver Deposit, Penalty on Being Late, Charges for Extra KM
   (no driver penalty per km column on tbl_route_master), Deposit Returned, Final Payable to
   Driver and Total Drivers Cost.

   FIX: in the fuel step (#FuelSource) the LEFT JOIN alias is lhsOwner, but the COALESCE read
   "owner.lhs_head2trip" -> "The multi-part identifier owner.lhs_head2trip could not be bound".
   It now reads lhsOwner.lhs_head2trip.
   ============================================================================================ */

   --  EXEC dbo.lgt_sp_VehicleTripReport @sFromDate = '2026-10-01', @sToDate = '2026-10-27',@sVehicleRowIds = '';

IF EXISTS (SELECT 1 FROM sys.all_objects WHERE lower(name) = lower('lgt_sp_VehicleTripReport') AND type = 'P')
    DROP PROCEDURE dbo.lgt_sp_VehicleTripReport;
GO

CREATE PROCEDURE dbo.lgt_sp_VehicleTripReport
    @sFromDate      VARCHAR(20)  = NULL,
    @sToDate        VARCHAR(20)  = NULL,
    @sVehicleRowIds VARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @dFromDate        DATE,
            @dToDate          DATE,
            @dToDateExclusive DATE;

    SET @dFromDate = COALESCE(TRY_CONVERT(DATE, @sFromDate, 23), TRY_CONVERT(DATE, @sFromDate, 105), TRY_CONVERT(DATE, @sFromDate));
    SET @dToDate   = COALESCE(TRY_CONVERT(DATE, @sToDate,   23), TRY_CONVERT(DATE, @sToDate,   105), TRY_CONVERT(DATE, @sToDate));

    IF @dFromDate IS NULL SET @dFromDate = DATEADD(DAY, -30, CAST(GETDATE() AS DATE));
    IF @dToDate   IS NULL SET @dToDate   = CAST(GETDATE() AS DATE);
    IF @dToDate < @dFromDate SET @dToDate = @dFromDate;

    SET @dToDateExclusive = DATEADD(DAY, 1, @dToDate);
    SET @sVehicleRowIds   = REPLACE(ISNULL(@sVehicleRowIds, ''), ' ', '');

    /* ---------------------------------------------------------------------------------------
       1. Trip / LHS base (LHS grain). A trip without LHS still produces one row with a NULL
          LhsRowId so that the trip is not silently lost.
       --------------------------------------------------------------------------------------- */
    IF OBJECT_ID('tempdb..#TripLhs') IS NOT NULL DROP TABLE #TripLhs;
    CREATE TABLE #TripLhs
    (
        VehicleRowId        INT           NULL,
        VehicleNo           NVARCHAR(50)  NULL,
        VehicleType         NVARCHAR(100) NULL,
        VehicleCapacity     FLOAT         NULL,
        TripRowId           INT           NOT NULL,
        TripNo              NVARCHAR(50)  NULL,
        TripCreateDate      DATETIME      NULL,
        LhsRowId            INT           NULL,
        LhsNo               NVARCHAR(50)  NULL,
        LhsCreateDate       DATETIME      NULL,
        LhsFromCity         NVARCHAR(100) NULL,
        LhsToCity           NVARCHAR(100) NULL,
        LhsWeight           FLOAT         NULL,
        LhsFreight          FLOAT         NULL,
        LhsDistance         FLOAT         NULL,
        DriverName          NVARCHAR(100) NULL,
        RouteDistance       FLOAT         NULL,
        RouteTatDays        FLOAT         NULL,
        RouteName           NVARCHAR(200) NULL,
        LhsStartDateTime    DATETIME      NULL,
        LhsEndDateTime      DATETIME      NULL,
        LhsTimeTakenHours   FLOAT         NULL,
        LhsStandardTimeHours FLOAT        NULL,
        LhsExcessTimeHours  FLOAT         NULL,
        LhsStartKm          FLOAT         NULL,
        LhsEndKm            FLOAT         NULL,
        LhsTotalKm          FLOAT         NULL,
        LhsStandardKm       FLOAT         NULL,
        LhsExcessKm         FLOAT         NULL,
        TouchingBranches    NVARCHAR(MAX) NULL,
        LhsAdvance          FLOAT         NULL
    );

    INSERT INTO #TripLhs
    (
        VehicleRowId, VehicleNo, VehicleType, VehicleCapacity,
        TripRowId, TripNo, TripCreateDate,
        LhsRowId, LhsNo, LhsCreateDate, LhsFromCity, LhsToCity,
        LhsWeight, LhsFreight, LhsDistance, DriverName,
        RouteDistance, RouteTatDays, RouteName,
        LhsStartDateTime, LhsEndDateTime, LhsTimeTakenHours, LhsStandardTimeHours, LhsExcessTimeHours,
        LhsStartKm, LhsEndKm, LhsTotalKm, LhsStandardKm, LhsExcessKm,
        TouchingBranches, LhsAdvance
    )
    SELECT
        COALESCE(t.vehicle_no, lh.veh_no2vehicle_master)                         AS VehicleRowId,
        vm.rto_no                                                                AS VehicleNo,
        vt.type_id                                                               AS VehicleType,
        vt.carry_capacity                                                        AS VehicleCapacity,
        t.row_id                                                                 AS TripRowId,
        COALESCE(NULLIF(t.trip_id, ''), CAST(t.row_id AS VARCHAR(20)))            AS TripNo,
        t.createDate                                                             AS TripCreateDate,
        lh.row_id                                                                AS LhsRowId,
        COALESCE(NULLIF(lh.lhs_no, ''), CAST(lh.row_id AS VARCHAR(20)))           AS LhsNo,
        lh.create_dt                                                             AS LhsCreateDate,
        fc.city_name                                                             AS LhsFromCity,
        tc.city_name                                                             AS LhsToCity,
        lh.lhs_weight                                                            AS LhsWeight,
        lh.std_freight                                                           AS LhsFreight,
        lh.distance                                                              AS LhsDistance,
        COALESCE(NULLIF(lh.driver_name, ''), NULLIF(t.driver_name, ''), emp.name) AS DriverName,
        rm.distance                                                              AS RouteDistance,
        NULLIF(rm.tatdays, 0)                                                    AS RouteTatDays,
        rm.route_name                                                            AS RouteName,
        CASE WHEN lh.row_id IS NULL THEN NULL ELSE COALESCE(dt.StartDateTime, lh.create_dt) END AS LhsStartDateTime,
        CASE WHEN lh.row_id IS NULL THEN NULL ELSE dt.EndDateTime END             AS LhsEndDateTime,
        CASE WHEN lh.row_id IS NULL THEN NULL ELSE tm.TimeTakenHours END          AS LhsTimeTakenHours,
        CASE WHEN lh.row_id IS NULL THEN NULL
             WHEN NULLIF(rm.tatdays, 0) IS NULL THEN NULL
             ELSE rm.tatdays * 24.0 END                                          AS LhsStandardTimeHours,
        CASE WHEN lh.row_id IS NULL THEN NULL ELSE xt.ExcessTimeHours END         AS LhsExcessTimeHours,
        lh.start_km                                                              AS LhsStartKm,
        t.gps_km                                                                AS LhsEndKm,
        km.TotalKm                                                               AS LhsTotalKm,
        sk.StandardKm                                                            AS LhsStandardKm,
        xk.ExcessKm                                                              AS LhsExcessKm,
        br.TouchingBranches                                                      AS TouchingBranches,
        ISNULL(adv.AdvanceAmount, 0)                                             AS LhsAdvance
    FROM tbl_trip t WITH (NOLOCK)
    LEFT JOIN TBL_LHS_HEAD lh WITH (NOLOCK)
           ON lh.lhs_head2trip = t.row_id
          AND ISNULL(lh.IsExcluded, 0) = 0
    LEFT JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK)
           ON vm.row_id = COALESCE(t.vehicle_no, lh.veh_no2vehicle_master)
    LEFT JOIN TBL_VEHICLE_TYPE vt WITH (NOLOCK)
           ON vt.row_id = vm.vehicle2vehicle_type
    LEFT JOIN TBL_EMPLOYEE_MASTER emp WITH (NOLOCK)
           ON emp.row_id = t.driver2employee
    LEFT JOIN TBL_CITY fc WITH (NOLOCK)
           ON fc.row_id = lh.from_city2city
    LEFT JOIN TBL_CITY tc WITH (NOLOCK)
           ON tc.row_id = lh.lhs_city2city
    /* first / last route sequence branch (fallback for missing LHS origin/final branch) */
    OUTER APPLY
    (
        SELECT TOP 1 s.lhs_via_br_2branches AS BranchId
        FROM TBL_LHS_ROUTE_SEQ s WITH (NOLOCK)
        WHERE s.lhs_route2lhs_head = lh.row_id
        ORDER BY s.seq_no, s.row_id
    ) seqFirst
    OUTER APPLY
    (
        SELECT TOP 1 s.lhs_via_br_2branches AS BranchId
        FROM TBL_LHS_ROUTE_SEQ s WITH (NOLOCK)
        WHERE s.lhs_route2lhs_head = lh.row_id
        ORDER BY s.seq_no DESC, s.row_id DESC
    ) seqLast
    OUTER APPLY
    (
        SELECT COALESCE(lh.lhs_org_br2branch, seqFirst.BranchId)   AS OriginBranchId,
               COALESCE(lh.lhs_final_br2branch, seqLast.BranchId)  AS FinalBranchId
    ) brch
    /* route master matched on LHS origin -> final branch */
    OUTER APPLY
    (
        SELECT TOP 1 r.distance, r.tatdays, r.route_name
        FROM tbl_route_master r WITH (NOLOCK)
        WHERE r.frombr2site = brch.OriginBranchId
          AND r.tobr2site   = brch.FinalBranchId
        ORDER BY r.row_id
    ) rm
    /* trip start / end */
    OUTER APPLY
    (
        SELECT MIN(COALESCE(s.dispatched_datetime, s.parked_datetime)) AS FirstMovement,
               MAX(s.parked_datetime)                                   AS LastPark
        FROM TBL_LHS_ROUTE_SEQ s WITH (NOLOCK)
        WHERE s.lhs_route2lhs_head = lh.row_id
    ) rs
    OUTER APPLY
    (
        SELECT rs.FirstMovement AS StartDateTime,
               rs.LastPark      AS EndDateTime
    ) dt
    OUTER APPLY
    (
        SELECT CASE
                   WHEN dt.StartDateTime IS NULL OR dt.EndDateTime IS NULL OR dt.EndDateTime < dt.StartDateTime THEN NULL
                   ELSE DATEDIFF(MINUTE, dt.StartDateTime, dt.EndDateTime) / 60.0
               END AS TimeTakenHours
    ) tm
    OUTER APPLY
    (
        SELECT CASE
                   WHEN tm.TimeTakenHours IS NULL OR NULLIF(rm.tatdays, 0) IS NULL THEN NULL
                   WHEN tm.TimeTakenHours > rm.tatdays * 24.0 THEN tm.TimeTakenHours - (rm.tatdays * 24.0)
                   ELSE 0
               END AS ExcessTimeHours
    ) xt
    /* km */
    OUTER APPLY
    (
        SELECT CASE
                   WHEN lh.start_km IS NULL OR t.loaded_km IS NULL THEN NULL
                   ELSE t.empty_run_km - t.operation_km
               END AS TotalKm
    ) km
    OUTER APPLY
    (
        SELECT CASE
                   WHEN rm.distance IS NOT NULL AND rm.distance > 0 THEN rm.distance
                   ELSE lh.distance
               END AS StandardKm
    ) sk
    OUTER APPLY
    (
        SELECT CASE
                   WHEN km.TotalKm IS NULL OR sk.StandardKm IS NULL THEN NULL
                   WHEN km.TotalKm > sk.StandardKm THEN km.TotalKm - sk.StandardKm
                   ELSE 0
               END AS ExcessKm
    ) xk
    /* touching branches, in sequence order */
    OUTER APPLY
    (
        SELECT STUFF((
                   SELECT ' > ' + ISNULL(b.branch_name, '')
                   FROM TBL_LHS_ROUTE_SEQ s WITH (NOLOCK)
                   LEFT JOIN TBL_BRANCH b WITH (NOLOCK) ON b.row_id = s.lhs_via_br_2branches
                   WHERE s.lhs_route2lhs_head = lh.row_id
                     AND s.lhs_via_br_2branches IS NOT NULL
                   ORDER BY s.seq_no, s.row_id
                   FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 3, '') AS TouchingBranches
    ) br
    /* LHS advance */
    OUTER APPLY
    (
        SELECT SUM(ISNULL(a.amount, 0)) AS AdvanceAmount
        FROM tbl_lhs_advance a WITH (NOLOCK)
        WHERE a.lhs_advance2lhs_head = lh.row_id
          AND ISNULL(a.IsExcluded, 0) = 0
    ) adv
    WHERE t.createDate >= @dFromDate
      AND t.createDate <  @dToDateExclusive
      AND (
            @sVehicleRowIds = ''
            OR CHARINDEX(
                   ',' + CAST(COALESCE(t.vehicle_no, lh.veh_no2vehicle_master) AS VARCHAR(20)) + ',',
                   ',' + @sVehicleRowIds + ','
               ) > 0
          );

    CREATE CLUSTERED INDEX IX_TripLhs_Trip ON #TripLhs (TripRowId, LhsRowId);
    CREATE INDEX IX_TripLhs_Lhs ON #TripLhs (LhsRowId);

    /* ---------------------------------------------------------------------------------------
       2. Trip level aggregates (repeated on every LHS row; Angular de-duplicates by TripRowId)
       --------------------------------------------------------------------------------------- */
    IF OBJECT_ID('tempdb..#TripAgg') IS NOT NULL DROP TABLE #TripAgg;
    SELECT
        TripRowId,
        SUM(ISNULL(LhsTotalKm, 0))  AS TripTotalKm,
        SUM(ISNULL(LhsFreight, 0))  AS TripFreight,
        CASE
            WHEN MIN(LhsStartDateTime) IS NULL OR MAX(LhsEndDateTime) IS NULL THEN NULL
            ELSE CASE
                     WHEN DATEDIFF(DAY, CAST(MIN(LhsStartDateTime) AS DATE), CAST(MAX(LhsEndDateTime) AS DATE)) + 1 < 1 THEN 1
                     ELSE DATEDIFF(DAY, CAST(MIN(LhsStartDateTime) AS DATE), CAST(MAX(LhsEndDateTime) AS DATE)) + 1
                 END
        END                          AS TripDays,
        MIN(LhsStartDateTime)        AS TripStartDateTime,
        MAX(LhsEndDateTime)          AS TripEndDateTime
    INTO #TripAgg
    FROM #TripLhs
    GROUP BY TripRowId;

    /* ---------------------------------------------------------------------------------------
       3. Expenses -> (trip, lhs, charge group)
       --------------------------------------------------------------------------------------- */
    IF OBJECT_ID('tempdb..#ExpenseSource') IS NOT NULL DROP TABLE #ExpenseSource;
    CREATE TABLE #ExpenseSource
    (
        ExpenseRowId    INT           NOT NULL,
        TripRowId       INT           NULL,
        LhsRowId        INT           NULL,
        TransactionDate DATE          NULL,
        Amount          FLOAT         NULL,
        ChargeGroup     VARCHAR(30)   NULL
    );

    INSERT INTO #ExpenseSource (ExpenseRowId, TripRowId, LhsRowId, TransactionDate, Amount, ChargeGroup)
    SELECT
        e.row_id,
        /* Prefer the selected trip that owns the linked LHS; only then trust the trip link.
           This keeps an expense on a stale/zero trip_id but a valid LHS in the report. */
        COALESCE(
            (SELECT TOP 1 x.TripRowId FROM #TripLhs x WHERE x.LhsRowId = e.lhs_id2lhs_head),
            (SELECT TOP 1 x.TripRowId FROM #TripLhs x WHERE x.TripRowId = e.trip_id2trip_head),
            lhsOwner.lhs_head2trip
        )                                                  AS TripRowId,
        e.lhs_id2lhs_head                                  AS LhsRowId,
        e.transaction_date                                 AS TransactionDate,
        ISNULL(e.amount, 0)                                AS Amount,
        CASE
            /* ------------------------------------------------ title driven grouping */
            WHEN ch.title IS NULL OR LTRIM(RTRIM(ch.title)) = '' THEN
                /* legacy Sheet2 ids, only used when the title is empty */
                CASE ch.row_id
                    WHEN 1  THEN 'GreenTax'
                    WHEN 2  THEN 'Road'
                    WHEN 3  THEN 'Road'
                    WHEN 4  THEN 'Diesel'
                    WHEN 5  THEN 'Diesel'
                    WHEN 6  THEN 'Toll'
                    WHEN 7  THEN 'Toll'
                    WHEN 8  THEN 'Maintenance'
                    WHEN 9  THEN 'RTO'
                    WHEN 10 THEN 'TyrePuncture'
                    WHEN 11 THEN 'Hamali'
                    WHEN 12 THEN 'WeighBridge'
                    WHEN 13 THEN 'Lunch'
                    WHEN 15 THEN 'Fleet'
                    WHEN 16 THEN 'Escort'
                    ELSE 'Other'
                END
            WHEN ch.title LIKE '%FINAL%SALARY%'                                       THEN 'DriverFinalSalary'
            WHEN ch.title LIKE '%SALARY%ADV%'                                         THEN 'SalaryAdvance'
            WHEN ch.title LIKE '%SALARY%'                                             THEN 'DriverSalary'
            WHEN ch.title LIKE '%GREEN%TAX%'                                          THEN 'GreenTax'
            WHEN ch.title LIKE '%TOLL%'                                               THEN 'Toll'
            WHEN ch.title LIKE '%HAMALI%' OR ch.title LIKE '%HAMAL%' OR ch.title LIKE '%HAMMAL%' THEN 'Hamali'
            WHEN ch.title LIKE '%LUNCH%'                                              THEN 'Lunch'
            WHEN ch.title LIKE '%ROAD%'                                               THEN 'Road'
            WHEN ch.title LIKE '%WEIGH%'                                              THEN 'WeighBridge'
            WHEN ch.title LIKE '%PUNCTURE%'                                           THEN 'TyrePuncture'
            WHEN ch.title LIKE '%TYRE%' OR ch.title LIKE '%TIRE%'                     THEN 'TyrePurchase'
            WHEN ch.title LIKE '%MAINT%' OR ch.title LIKE '%REPAIR%'                  THEN 'Maintenance'
            WHEN ch.title LIKE '%RTO%'                                                THEN 'RTO'
            WHEN ch.title LIKE '%CHALLAN%'                                            THEN 'TrafficChallan'
            WHEN ch.title LIKE '%INCENT%'                                             THEN 'Incentives'
            WHEN ch.title LIKE '%REIMBURS%'                                           THEN 'DriverReimbursement'
            WHEN ch.title LIKE '%FLEET%'                                              THEN 'Fleet'
            WHEN ch.title LIKE '%DIESEL%' OR ch.title LIKE '%FUEL%'                   THEN 'Diesel'
            WHEN ch.title LIKE '%ESCORT%'                                             THEN 'Escort'
            ELSE 'Other'
        END                                                AS ChargeGroup
    FROM TBL_TRIP_EXPENSE_DETAILS e WITH (NOLOCK)
    LEFT JOIN TBL_LHS_HEAD lhsOwner WITH (NOLOCK)
           ON lhsOwner.row_id = e.lhs_id2lhs_head
    LEFT JOIN TBL_CHRG_HEAD ch WITH (NOLOCK)
           ON ch.row_id = e.charge2charge_head
    WHERE ISNULL(e.IsExcluded, 0) = 0
      AND (
            EXISTS (SELECT 1 FROM #TripLhs x WHERE x.TripRowId = e.trip_id2trip_head)
            OR EXISTS (SELECT 1 FROM #TripLhs x WHERE x.LhsRowId = e.lhs_id2lhs_head)
          );

    IF OBJECT_ID('tempdb..#ExpenseGroup') IS NOT NULL DROP TABLE #ExpenseGroup;
    CREATE TABLE #ExpenseGroup
    (
        TripRowId   INT           NOT NULL,
        LhsRowId    INT           NULL,
        ChargeGroup VARCHAR(30)   NULL,
        Amount      FLOAT         NULL
    );

    INSERT INTO #ExpenseGroup (TripRowId, LhsRowId, ChargeGroup, Amount)
    SELECT
        es.TripRowId,
        /* rule 1 - valid LHS link, rule 2 - first LHS whose operating window contains the date,
           rule 3 - NULL (trip level, Total column only) */
        CASE
            WHEN es.LhsRowId IS NOT NULL
                 AND EXISTS (SELECT 1 FROM #TripLhs x WHERE x.TripRowId = es.TripRowId AND x.LhsRowId = es.LhsRowId)
                THEN es.LhsRowId
            ELSE (
                SELECT TOP 1 x.LhsRowId
                FROM #TripLhs x
                WHERE x.TripRowId = es.TripRowId
                  AND x.LhsRowId IS NOT NULL
                  AND x.LhsStartDateTime IS NOT NULL
                  AND x.LhsEndDateTime IS NOT NULL
                  AND es.TransactionDate IS NOT NULL
                  AND es.TransactionDate BETWEEN CAST(x.LhsStartDateTime AS DATE) AND CAST(x.LhsEndDateTime AS DATE)
                ORDER BY x.LhsStartDateTime, x.LhsRowId
            )
        END AS LhsRowId,
        es.ChargeGroup,
        es.Amount
    FROM #ExpenseSource es
    WHERE EXISTS (SELECT 1 FROM #TripLhs t WHERE t.TripRowId = es.TripRowId);

    IF OBJECT_ID('tempdb..#ExpenseLhs') IS NOT NULL DROP TABLE #ExpenseLhs;
    SELECT
        TripRowId,
        LhsRowId,
        SUM(Amount)                                                                         AS AllCharges,
        SUM(CASE WHEN ChargeGroup = 'GreenTax'            THEN Amount ELSE 0 END)             AS GreenTax,
        SUM(CASE WHEN ChargeGroup = 'Toll'                THEN Amount ELSE 0 END)             AS Toll,
        SUM(CASE WHEN ChargeGroup = 'Hamali'              THEN Amount ELSE 0 END)             AS Hamali,
        SUM(CASE WHEN ChargeGroup = 'Lunch'               THEN Amount ELSE 0 END)             AS Lunch,
        SUM(CASE WHEN ChargeGroup = 'Road'                THEN Amount ELSE 0 END)             AS Road,
        SUM(CASE WHEN ChargeGroup = 'WeighBridge'         THEN Amount ELSE 0 END)             AS WeighBridge,
        SUM(CASE WHEN ChargeGroup = 'DriverSalary'        THEN Amount ELSE 0 END)             AS DriverSalary,
        SUM(CASE WHEN ChargeGroup = 'DriverReimbursement' THEN Amount ELSE 0 END)             AS DriverReimbursement,
        SUM(CASE WHEN ChargeGroup = 'TyrePuncture'        THEN Amount ELSE 0 END)             AS TyrePuncture,
        SUM(CASE WHEN ChargeGroup = 'Incentives'          THEN Amount ELSE 0 END)             AS Incentives,
        SUM(CASE WHEN ChargeGroup = 'TyrePurchase'        THEN Amount ELSE 0 END)             AS TyrePurchase,
        SUM(CASE WHEN ChargeGroup = 'Maintenance'         THEN Amount ELSE 0 END)             AS Maintenance,
        SUM(CASE WHEN ChargeGroup = 'DriverFinalSalary'   THEN Amount ELSE 0 END)             AS DriverFinalSalary,
        SUM(CASE WHEN ChargeGroup = 'TrafficChallan'      THEN Amount ELSE 0 END)             AS TrafficChallan,
        SUM(CASE WHEN ChargeGroup = 'RTO'                 THEN Amount ELSE 0 END)             AS RTO,
        SUM(CASE WHEN ChargeGroup = 'SalaryAdvance'       THEN Amount ELSE 0 END)             AS SalaryAdvance,
        SUM(CASE WHEN ChargeGroup = 'Diesel'              THEN Amount ELSE 0 END)             AS Diesel,
        SUM(CASE WHEN ChargeGroup = 'Fleet'               THEN Amount ELSE 0 END)             AS Fleet,
        SUM(CASE WHEN ChargeGroup = 'Escort'              THEN Amount ELSE 0 END)             AS Escort,
        SUM(CASE WHEN ChargeGroup = 'Other'               THEN Amount ELSE 0 END)             AS Other
    INTO #ExpenseLhs
    FROM #ExpenseGroup
    WHERE LhsRowId IS NOT NULL
    GROUP BY TripRowId, LhsRowId;

    IF OBJECT_ID('tempdb..#ExpenseTrip') IS NOT NULL DROP TABLE #ExpenseTrip;
    SELECT
        TripRowId,
        SUM(Amount)                                                                         AS AllCharges,
        SUM(CASE WHEN ChargeGroup = 'GreenTax'            THEN Amount ELSE 0 END)             AS GreenTax,
        SUM(CASE WHEN ChargeGroup = 'Toll'                THEN Amount ELSE 0 END)             AS Toll,
        SUM(CASE WHEN ChargeGroup = 'Hamali'              THEN Amount ELSE 0 END)             AS Hamali,
        SUM(CASE WHEN ChargeGroup = 'Lunch'               THEN Amount ELSE 0 END)             AS Lunch,
        SUM(CASE WHEN ChargeGroup = 'Road'                THEN Amount ELSE 0 END)             AS Road,
        SUM(CASE WHEN ChargeGroup = 'WeighBridge'         THEN Amount ELSE 0 END)             AS WeighBridge,
        SUM(CASE WHEN ChargeGroup = 'DriverSalary'        THEN Amount ELSE 0 END)             AS DriverSalary,
        SUM(CASE WHEN ChargeGroup = 'DriverReimbursement' THEN Amount ELSE 0 END)             AS DriverReimbursement,
        SUM(CASE WHEN ChargeGroup = 'TyrePuncture'        THEN Amount ELSE 0 END)             AS TyrePuncture,
        SUM(CASE WHEN ChargeGroup = 'Incentives'          THEN Amount ELSE 0 END)             AS Incentives,
        SUM(CASE WHEN ChargeGroup = 'TyrePurchase'        THEN Amount ELSE 0 END)             AS TyrePurchase,
        SUM(CASE WHEN ChargeGroup = 'Maintenance'         THEN Amount ELSE 0 END)             AS Maintenance,
        SUM(CASE WHEN ChargeGroup = 'DriverFinalSalary'   THEN Amount ELSE 0 END)             AS DriverFinalSalary,
        SUM(CASE WHEN ChargeGroup = 'TrafficChallan'      THEN Amount ELSE 0 END)             AS TrafficChallan,
        SUM(CASE WHEN ChargeGroup = 'RTO'                 THEN Amount ELSE 0 END)             AS RTO,
        SUM(CASE WHEN ChargeGroup = 'SalaryAdvance'       THEN Amount ELSE 0 END)             AS SalaryAdvance,
        SUM(CASE WHEN ChargeGroup = 'Diesel'              THEN Amount ELSE 0 END)             AS Diesel,
        SUM(CASE WHEN ChargeGroup = 'Fleet'               THEN Amount ELSE 0 END)             AS Fleet,
        SUM(CASE WHEN ChargeGroup = 'Escort'              THEN Amount ELSE 0 END)             AS Escort,
        SUM(CASE WHEN ChargeGroup = 'Other'               THEN Amount ELSE 0 END)             AS Other
    INTO #ExpenseTrip
    FROM #ExpenseGroup
    GROUP BY TripRowId;

    /* ---------------------------------------------------------------------------------------
       4. Fuel -> litres per LHS / per trip
       --------------------------------------------------------------------------------------- */
    IF OBJECT_ID('tempdb..#FuelSource') IS NOT NULL DROP TABLE #FuelSource;
    CREATE TABLE #FuelSource
    (
        FuelRowId   INT   NOT NULL,
        TripRowId   INT   NULL,
        LhsRowId    INT   NULL,
        FuelDate    DATE  NULL,
        Litres      FLOAT NULL
    );

    INSERT INTO #FuelSource (FuelRowId, TripRowId, LhsRowId, FuelDate, Litres)
    SELECT
        f.row_id,
        COALESCE(
            (SELECT TOP 1 x.TripRowId FROM #TripLhs x WHERE x.LhsRowId = f.lhs_id2lhs_head),
            (SELECT TOP 1 x.TripRowId FROM #TripLhs x WHERE x.TripRowId = f.trip_id2trip_head),
            lhsOwner.lhs_head2trip
        )                                                  AS TripRowId,
        f.lhs_id2lhs_head                                  AS LhsRowId,
        CAST(f.fuel_date AS DATE)                          AS FuelDate,
        ISNULL(f.liter, 0)                                 AS Litres
    FROM tbl_fuel_details f WITH (NOLOCK)
    LEFT JOIN TBL_LHS_HEAD lhsOwner WITH (NOLOCK)
           ON lhsOwner.row_id = f.lhs_id2lhs_head
    WHERE ISNULL(f.IsExcluded, 0) = 0
      AND (
            EXISTS (SELECT 1 FROM #TripLhs x WHERE x.TripRowId = f.trip_id2trip_head)
            OR EXISTS (SELECT 1 FROM #TripLhs x WHERE x.LhsRowId = f.lhs_id2lhs_head)
          );

    IF OBJECT_ID('tempdb..#FuelGroup') IS NOT NULL DROP TABLE #FuelGroup;
    CREATE TABLE #FuelGroup
    (
        TripRowId INT   NOT NULL,
        LhsRowId  INT   NULL,
        Litres    FLOAT NULL
    );

    INSERT INTO #FuelGroup (TripRowId, LhsRowId, Litres)
    SELECT
        fs.TripRowId,
        CASE
            WHEN fs.LhsRowId IS NOT NULL
                 AND EXISTS (SELECT 1 FROM #TripLhs x WHERE x.TripRowId = fs.TripRowId AND x.LhsRowId = fs.LhsRowId)
                THEN fs.LhsRowId
            ELSE (
                SELECT TOP 1 x.LhsRowId
                FROM #TripLhs x
                WHERE x.TripRowId = fs.TripRowId
                  AND x.LhsRowId IS NOT NULL
                  AND x.LhsStartDateTime IS NOT NULL
                  AND x.LhsEndDateTime IS NOT NULL
                  AND fs.FuelDate IS NOT NULL
                  AND fs.FuelDate BETWEEN CAST(x.LhsStartDateTime AS DATE) AND CAST(x.LhsEndDateTime AS DATE)
                ORDER BY x.LhsStartDateTime, x.LhsRowId
            )
        END AS LhsRowId,
        fs.Litres
    FROM #FuelSource fs
    WHERE EXISTS (SELECT 1 FROM #TripLhs t WHERE t.TripRowId = fs.TripRowId);

    IF OBJECT_ID('tempdb..#FuelLhs') IS NOT NULL DROP TABLE #FuelLhs;
    SELECT TripRowId, LhsRowId, SUM(Litres) AS Litres
    INTO #FuelLhs
    FROM #FuelGroup
    WHERE LhsRowId IS NOT NULL
    GROUP BY TripRowId, LhsRowId;

    IF OBJECT_ID('tempdb..#FuelTrip') IS NOT NULL DROP TABLE #FuelTrip;
    SELECT TripRowId, SUM(Litres) AS Litres
    INTO #FuelTrip
    FROM #FuelGroup
    GROUP BY TripRowId;

    /* ---------------------------------------------------------------------------------------
       5. Final flat result set - LHS grain
       --------------------------------------------------------------------------------------- */
    SELECT
        tl.VehicleRowId,
        tl.VehicleNo,
        tl.VehicleType,
        tl.VehicleCapacity,

        tl.TripRowId,
        tl.TripNo,
        tl.TripCreateDate,

        tl.LhsRowId,
        tl.LhsNo,
        tl.LhsCreateDate,
        tl.LhsFromCity,
        tl.LhsToCity,
        tl.LhsWeight,
        tl.LhsFreight,
        tl.LhsDistance,
        tl.DriverName,

        tl.LhsStartDateTime,
        tl.LhsEndDateTime,
        tl.LhsTimeTakenHours,
        tl.LhsStandardTimeHours,
        tl.LhsExcessTimeHours,

        tl.LhsStartKm,
        tl.LhsEndKm,
        tl.LhsTotalKm,
        tl.LhsStandardKm,
        tl.LhsExcessKm,
        tl.RouteName,
        tl.TouchingBranches,

        ta.TripTotalKm,
        ta.TripFreight,
        ta.TripDays,
        ta.TripStartDateTime,
        ta.TripEndDateTime,

        ISNULL(tl.LhsAdvance, 0)                    AS LhsAdvance,

        ISNULL(fl.Litres, 0)                        AS LhsDieselLitres,
        ISNULL(ft.Litres, 0)                        AS TripDieselLitres,

        ISNULL(el.AllCharges, 0)                    AS LhsAllCharges,
        ISNULL(et.AllCharges, 0)                    AS TripAllCharges,
        ISNULL(et.AllCharges, 0) - ISNULL(et.Diesel, 0)                   AS TripExDieselExp,
        ISNULL(et.AllCharges, 0) - ISNULL(et.Diesel, 0) - ISNULL(et.Fleet, 0) AS TripExFleetExp,
        ISNULL(et.Maintenance, 0)                   AS TripMaintenanceCost,

        /* per charge head: Lhs* = attributed to this LHS, Trip* = whole trip (Total column) */
        ISNULL(el.GreenTax, 0)            AS LhsGreenTax,            ISNULL(et.GreenTax, 0)            AS TripGreenTax,
        ISNULL(el.Toll, 0)                AS LhsToll,                ISNULL(et.Toll, 0)                AS TripToll,
        ISNULL(el.Hamali, 0)              AS LhsHamali,              ISNULL(et.Hamali, 0)              AS TripHamali,
        ISNULL(el.Lunch, 0)               AS LhsLunch,               ISNULL(et.Lunch, 0)               AS TripLunch,
        ISNULL(el.Road, 0)                AS LhsRoad,                ISNULL(et.Road, 0)                AS TripRoad,
        ISNULL(el.WeighBridge, 0)         AS LhsWeighBridge,         ISNULL(et.WeighBridge, 0)         AS TripWeighBridge,
        ISNULL(el.DriverSalary, 0)        AS LhsDriverSalary,        ISNULL(et.DriverSalary, 0)        AS TripDriverSalary,
        ISNULL(el.DriverReimbursement, 0) AS LhsDriverReimbursement, ISNULL(et.DriverReimbursement, 0) AS TripDriverReimbursement,
        ISNULL(el.TyrePuncture, 0)        AS LhsTyrePuncture,        ISNULL(et.TyrePuncture, 0)        AS TripTyrePuncture,
        ISNULL(el.Incentives, 0)          AS LhsIncentives,          ISNULL(et.Incentives, 0)          AS TripIncentives,
        ISNULL(el.TyrePurchase, 0)        AS LhsTyrePurchase,        ISNULL(et.TyrePurchase, 0)        AS TripTyrePurchase,
        ISNULL(el.Maintenance, 0)         AS LhsMaintenance,         ISNULL(et.Maintenance, 0)         AS TripMaintenance,
        ISNULL(el.DriverFinalSalary, 0)   AS LhsDriverFinalSalary,   ISNULL(et.DriverFinalSalary, 0)   AS TripDriverFinalSalary,
        ISNULL(el.TrafficChallan, 0)      AS LhsTrafficChallan,      ISNULL(et.TrafficChallan, 0)      AS TripTrafficChallan,
        ISNULL(el.RTO, 0)                 AS LhsRTO,                 ISNULL(et.RTO, 0)                 AS TripRTO,
        ISNULL(el.SalaryAdvance, 0)       AS LhsSalaryAdvance,       ISNULL(et.SalaryAdvance, 0)       AS TripSalaryAdvance,
        ISNULL(el.Diesel, 0)              AS LhsDieselAmount,        ISNULL(et.Diesel, 0)              AS TripDieselAmount,
        ISNULL(el.Fleet, 0)               AS LhsFleet,               ISNULL(et.Fleet, 0)               AS TripFleet,
        ISNULL(el.Escort, 0)              AS LhsEscort,              ISNULL(et.Escort, 0)              AS TripEscort,
        ISNULL(el.Other, 0)               AS LhsOther,               ISNULL(et.Other, 0)               AS TripOther
    FROM #TripLhs tl
    LEFT JOIN #TripAgg     ta ON ta.TripRowId = tl.TripRowId
    LEFT JOIN #ExpenseLhs  el ON el.TripRowId = tl.TripRowId AND el.LhsRowId = tl.LhsRowId
    LEFT JOIN #ExpenseTrip et ON et.TripRowId = tl.TripRowId
    LEFT JOIN #FuelLhs     fl ON fl.TripRowId = tl.TripRowId AND fl.LhsRowId = tl.LhsRowId
    LEFT JOIN #FuelTrip    ft ON ft.TripRowId = tl.TripRowId
    ORDER BY tl.VehicleNo, tl.TripCreateDate, tl.TripRowId, tl.LhsCreateDate, tl.LhsRowId;

    /* cleanup */
    IF OBJECT_ID('tempdb..#TripLhs')      IS NOT NULL DROP TABLE #TripLhs;
    IF OBJECT_ID('tempdb..#TripAgg')      IS NOT NULL DROP TABLE #TripAgg;
    IF OBJECT_ID('tempdb..#ExpenseSource') IS NOT NULL DROP TABLE #ExpenseSource;
    IF OBJECT_ID('tempdb..#ExpenseGroup') IS NOT NULL DROP TABLE #ExpenseGroup;
    IF OBJECT_ID('tempdb..#ExpenseLhs')   IS NOT NULL DROP TABLE #ExpenseLhs;
    IF OBJECT_ID('tempdb..#ExpenseTrip')  IS NOT NULL DROP TABLE #ExpenseTrip;
    IF OBJECT_ID('tempdb..#FuelSource')   IS NOT NULL DROP TABLE #FuelSource;
    IF OBJECT_ID('tempdb..#FuelGroup')    IS NOT NULL DROP TABLE #FuelGroup;
    IF OBJECT_ID('tempdb..#FuelLhs')      IS NOT NULL DROP TABLE #FuelLhs;
    IF OBJECT_ID('tempdb..#FuelTrip')     IS NOT NULL DROP TABLE #FuelTrip;
END
GO
