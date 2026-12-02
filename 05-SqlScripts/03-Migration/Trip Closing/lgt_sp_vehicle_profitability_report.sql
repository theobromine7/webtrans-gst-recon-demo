
/****** Object:  StoredProcedure [dbo].[lgt_sp_vehicle_profitability_report]    Script Date: 11/23/2026 7:02:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
    Vehicle profitability report
    ----------------------------
    Grain:
      Result1 - one status row
      Result2 - one company vehicle with a trip in the requested period
      Result3 - one trip in the requested period
      Result4 - auditable ledger rows; LR allocations are summarized per trip

    The Tools API injects @nLoginBranch and @nLoginUser. Branch is intentionally
    not used as a filter: this report is scoped only by date and company ownership.
    exec lgt_sp_vehicle_profitability_report '20260401', '20261030', 1, 1
*/
create or ALTER   PROCEDURE [dbo].[lgt_sp_vehicle_profitability_report]
    @FromDate date,
    @ToDate date,
    @nLoginBranch int=null,
    @nLoginUser int=null
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @FromDate IS NULL
       OR @ToDate IS NULL
       OR @FromDate > @ToDate
       OR DATEDIFF(day, @FromDate, @ToDate) > 366
    BEGIN
        THROW 51000, 'Choose an ordered reporting period of up to 366 days.', 1;
    END;

    IF ISNULL(@nLoginUser, 0) <= 0
    BEGIN
        THROW 51001, 'An authenticated Webtrans user session is required.', 1;
    END;

    DECLARE @ToDateExclusive date = DATEADD(day, 1, @ToDate);

    /* 1. Company trips in the requested period. */
    SELECT
        t.row_id AS tripId,
        t.trip_id AS tripNo,
        v.row_id AS vehicleId,
        v.rto_no AS vehicleNo,
        COALESCE(vt.type_id, 'Unspecified') AS vehicleType,
        COALESCE(b.branch_name, 'Unassigned') AS branch,
        ownership.name AS ownership,
        CONVERT(
            varchar(10),
            CASE WHEN ISNULL(t.is_final_close, 0) = 1 THEN t.close_date ELSE t.createDate END,
            23
        ) AS reportDate,
        CASE WHEN ISNULL(t.is_final_close, 0) = 1 THEN 'Closed' ELSE 'Open' END AS status,
        th.from_date AS [from],
        th.to_date AS [to],
        CASE WHEN th.opening_odometer IS NOT NULL AND th.closing_odometer IS NOT NULL AND th.closing_odometer >= th.opening_odometer THEN th.closing_odometer - th.opening_odometer ELSE NULL END AS totalKm,
        CAST(NULL AS decimal(18, 2)) AS emptyKm,
        CAST(NULL AS decimal(18, 2)) AS loadedKm
    INTO #Trips
    FROM dbo.tbl_trip AS t
    LEFT JOIN dbo.TBL_TRIP_HEAD AS th ON th.row_id = t.row_id
    INNER JOIN dbo.TBL_VEHICLE_MASTER AS v
        ON v.row_id = TRY_CONVERT(int, t.vehicle_no)
    INNER JOIN dbo.TBL_APP_LIST_ELM AS ownership
        ON ownership.row_id = v.vehicle_ownership2app_elm
    LEFT JOIN dbo.TBL_VEHICLE_TYPE AS vt
        ON vt.row_id = v.vehicle2vehicle_type
    LEFT JOIN dbo.TBL_BRANCH AS b
        ON b.row_id = v.vehicle2branch
    WHERE ISNULL(t.is_terminated, 0) = 0
      AND ISNULL(t.is_final_close, 0) = 1
      AND UPPER(LTRIM(RTRIM(ownership.name))) IN ('OWN', 'OWNED', 'COMPANY')
      AND
      (
          (
              ISNULL(t.is_final_close, 0) = 1
              AND t.close_date >= @FromDate
              AND t.close_date < @ToDateExclusive
          )
          OR
          (
              ISNULL(t.is_final_close, 0) <> 1
              AND t.createDate >= @FromDate
              AND t.createDate < @ToDateExclusive
          )
      );

    CREATE UNIQUE CLUSTERED INDEX IX_Trips_TripId ON #Trips(tripId);
    CREATE INDEX IX_Trips_VehicleId ON #Trips(vehicleId);

    /* 2. Trip documents used for freight revenue. */
    CREATE TABLE #Documents
    (
        docType varchar(20) NOT NULL,
        docId int NOT NULL,
        docNo nvarchar(160) NULL,
        tripId int NOT NULL,
        PRIMARY KEY CLUSTERED (docType, docId)
    );

    INSERT #Documents (docType, docId, docNo, tripId)
    SELECT 'LHS', h.row_id, h.lhs_no, h.lhs_head2trip
    FROM dbo.tbl_lhs_head AS h
    INNER JOIN #Trips AS t ON t.tripId = h.lhs_head2trip
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = h.lhs_status2app_elm
    WHERE ISNULL(h.IsExcluded, 0) = 0
      AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED');

    INSERT #Documents (docType, docId, docNo, tripId)
    SELECT 'DRS', h.row_id, h.temposheet_no, h.ts_head2trip
    FROM dbo.TBL_TEMPOSHEET_HEAD AS h
    INNER JOIN #Trips AS t ON t.tripId = h.ts_head2trip
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = h.ts_status2app_elm
    WHERE ISNULL(h.IsExcluded, 0) = 0
      AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED');

    INSERT #Documents (docType, docId, docNo, tripId)
    SELECT
        'FirstMile',
        fm.row_id,
        fm.firstmile_no,
        MIN(ts.ts_head2trip)
    FROM dbo.TBL_FIRSTMILE_HEAD AS fm
    INNER JOIN dbo.TBL_TEMPOSHEET_HEAD AS ts
        ON ts.temposheet_no = fm.temposheet_no
    INNER JOIN #Trips AS t
        ON t.tripId = ts.ts_head2trip
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS fmStatus ON fmStatus.row_id = fm.fm_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS tsStatus ON tsStatus.row_id = ts.ts_status2app_elm
    WHERE ISNULL(ts.IsExcluded, 0) = 0
      AND UPPER(ISNULL(fmStatus.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')
      AND UPPER(ISNULL(tsStatus.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')
    GROUP BY fm.row_id, fm.firstmile_no
    HAVING COUNT(DISTINCT ts.ts_head2trip) = 1;

    CREATE INDEX IX_Documents_TripId ON #Documents(tripId);

    /* 3. Output ledger. Advances are cash movements and remain separate from expense. */
    CREATE TABLE #Entries
    (
        entryId varchar(100) NOT NULL,
        tripId int NOT NULL,
        kind varchar(30) NOT NULL,
        category nvarchar(120) NOT NULL,
        document nvarchar(160) NULL,
        amount decimal(19, 4) NULL,
        quantity decimal(19, 4) NULL,
        sourceTable varchar(80) NOT NULL,
        sourceRowId int NOT NULL,
        approval nvarchar(120) NULL,
        note nvarchar(500) NULL,
        PRIMARY KEY CLUSTERED (entryId)
    );

    /*
       Freight is a provisional revenue source requested for this report.
       #Freight keeps document keys so missing revenue is detected at document grain.
    */
    CREATE TABLE #Freight
    (
        entryId varchar(100) NOT NULL,
        tripId int NOT NULL,
        docType varchar(20) NOT NULL,
        docId int NOT NULL,
        document nvarchar(160) NULL,
        amount decimal(19, 4) NULL,
        sourceTable varchar(80) NOT NULL,
        sourceRowId int NOT NULL,
        note nvarchar(500) NOT NULL,
        PRIMARY KEY CLUSTERED (entryId)
    );

    INSERT #Freight
    SELECT
        CONCAT('LHS-', charge.row_id),
        doc.tripId,
        doc.docType,
        doc.docId,
        doc.docNo,
        charge.amount,
        'tbl_lhs_charges',
        charge.row_id,
        'Provisional vehicle earnings from the @FRT charge.'
    FROM #Documents AS doc
    INNER JOIN dbo.tbl_lhs_charges AS charge
        ON doc.docType = 'LHS'
       AND charge.lhs_chrg_det2lhs_head = doc.docId
    INNER JOIN dbo.TBL_CHRG_HEAD AS chargeHead
        ON chargeHead.row_id = charge.lhs_chrg_hd2chrg_hd
       AND chargeHead.chrg_code = '@FRT';

    INSERT #Freight
    SELECT
        CONCAT('DRS-', charge.row_id),
        doc.tripId,
        doc.docType,
        doc.docId,
        doc.docNo,
        charge.amount,
        'TBL_TS_PURCHASE_CHARGES',
        charge.row_id,
        'Provisional vehicle earnings from the @FRT purchase charge.'
    FROM #Documents AS doc
    INNER JOIN dbo.TBL_TS_PURCHASE_CHARGES AS charge
        ON doc.docType = 'DRS'
       AND charge.ts_purchase_chrg2ts_head = doc.docId
    INNER JOIN dbo.TBL_CHRG_HEAD AS chargeHead
        ON chargeHead.row_id = charge.ts_purchase_chrg2chrg_head
       AND chargeHead.chrg_code = '@FRT'
    WHERE ISNULL(charge.IsExcluded, 0) = 0
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_FIRSTMILE_HEAD AS fm
          WHERE fm.temposheet_no = doc.docNo
      );

    INSERT #Freight
    SELECT
        CONCAT('FM-', charge.row_id),
        doc.tripId,
        doc.docType,
        doc.docId,
        doc.docNo,
        charge.amount,
        'TBL_FIRSTMILE_CHARGES',
        charge.row_id,
        'First-mile freight counted once; linked DRS freight is suppressed.'
    FROM #Documents AS doc
    INNER JOIN dbo.TBL_FIRSTMILE_CHARGES AS charge
        ON doc.docType = 'FirstMile'
       AND charge.fm_purchase_chrg2fm_head = doc.docId
    INNER JOIN dbo.TBL_CHRG_HEAD AS chargeHead
        ON chargeHead.row_id = charge.fm_purchase_chrg2chrg_head
       AND chargeHead.chrg_code = '@FRT'
    WHERE ISNULL(charge.IsExcluded, 0) = 0;

    INSERT #Entries
    SELECT
        entryId,
        tripId,
        'Freight',
        'Freight proxy',
        document,
        amount,
        NULL,
        sourceTable,
        sourceRowId,
        'Trip document',
        note
    FROM #Freight;

    INSERT #Entries
    SELECT
        CONCAT('MISSING-', doc.docType, '-', doc.docId),
        doc.tripId,
        'Freight',
        'Freight proxy',
        doc.docNo,
        NULL,
        NULL,
        CASE doc.docType
            WHEN 'LHS' THEN 'tbl_lhs_head'
            WHEN 'DRS' THEN 'TBL_TEMPOSHEET_HEAD'
            ELSE 'TBL_FIRSTMILE_HEAD'
        END,
        doc.docId,
        'Missing freight',
        'No @FRT charge exists for this included document; contribution is unavailable.'
    FROM #Documents AS doc
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM #Freight AS freight
        WHERE freight.docType = doc.docType
          AND freight.docId = doc.docId
    )
      AND NOT
      (
          doc.docType = 'DRS'
          AND EXISTS
          (
              SELECT 1
              FROM dbo.TBL_FIRSTMILE_HEAD AS fm
              WHERE fm.temposheet_no = doc.docNo
          )
      );

    /*
       LR revenue is linked globally before the date filter. This prevents a full
       LR grand total from being repeated when the LR appears on multiple trips.
    */
    SELECT DISTINCT link.tripId, link.lrId
    INTO #AllTripLr
    FROM
    (
        SELECT h.lhs_head2trip AS tripId, gdm.lr_dispatched2lr_head AS lrId
        FROM dbo.tbl_lhs_head AS h
        INNER JOIN dbo.TBL_LHS_DET AS detail ON detail.lhs_det2lhs_head = h.row_id
        INNER JOIN dbo.TBL_GDM_DETAILS AS gdm ON gdm.gdm_det2gdm_head = detail.lhs_gdm2gdm_head
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = h.lhs_status2app_elm
        WHERE ISNULL(h.IsExcluded, 0) = 0
          AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')

        UNION ALL

        SELECT h.ts_head2trip, detail.ts_det2lr_head
        FROM dbo.TBL_TEMPOSHEET_HEAD AS h
        INNER JOIN dbo.TBL_TEMPOSHEET_DET AS detail ON detail.ts_det2ts_head = h.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = h.ts_status2app_elm
        WHERE ISNULL(h.IsExcluded, 0) = 0
          AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')

        UNION ALL

        SELECT MIN(ts.ts_head2trip), detail.fm_det2lr_head
        FROM dbo.TBL_FIRSTMILE_HEAD AS fm
        INNER JOIN dbo.TBL_TEMPOSHEET_HEAD AS ts ON ts.temposheet_no = fm.temposheet_no
        INNER JOIN dbo.TBL_FIRSTMILE_DET AS detail ON detail.fm_det2fm_head = fm.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS fmStatus ON fmStatus.row_id = fm.fm_status2app_elm
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS tsStatus ON tsStatus.row_id = ts.ts_status2app_elm
        WHERE ISNULL(ts.IsExcluded, 0) = 0
          AND UPPER(ISNULL(fmStatus.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')
          AND UPPER(ISNULL(tsStatus.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED')
        GROUP BY fm.row_id, detail.fm_det2lr_head
        HAVING COUNT(DISTINCT ts.ts_head2trip) = 1
    ) AS link
    WHERE link.tripId IS NOT NULL
      AND link.lrId IS NOT NULL;

    CREATE UNIQUE CLUSTERED INDEX IX_AllTripLr ON #AllTripLr(lrId, tripId);

    ;WITH LrLegCount AS
    (
        SELECT lrId, COUNT_BIG(*) AS tripCount
        FROM #AllTripLr
        GROUP BY lrId
    )
    SELECT
        selectedTrip.tripId,
        lr.row_id AS lrId,
        CAST(
            CAST(lr.grand_total AS decimal(19, 4))
                / NULLIF(legCount.tripCount, 0)
            AS decimal(19, 4)
        ) AS allocatedAmount
    INTO #SelectedLrAllocation
    FROM #AllTripLr AS selectedTrip
    INNER JOIN #Trips AS trip ON trip.tripId = selectedTrip.tripId
    INNER JOIN dbo.TBL_LR_HEAD AS lr ON lr.row_id = selectedTrip.lrId
    INNER JOIN LrLegCount AS legCount ON legCount.lrId = selectedTrip.lrId
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = lr.lr_ops_status2app_elm
    WHERE UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED');

    CREATE UNIQUE CLUSTERED INDEX IX_SelectedLrAllocation
        ON #SelectedLrAllocation(tripId, lrId);

    INSERT #Entries
    SELECT
        CONCAT('LR-SUM-', allocation.tripId),
        allocation.tripId,
        'LR',
        'Allocated LR total',
        CONCAT(COUNT(allocation.allocatedAmount), ' linked LRs'),
        SUM(allocation.allocatedAmount),
        COUNT(allocation.allocatedAmount),
        'TBL_LR_HEAD',
        0,
        'Trip allocation',
        'Sum of equal LR shares across globally linked trips.'
    FROM #SelectedLrAllocation AS allocation
    WHERE allocation.allocatedAmount IS NOT NULL
    GROUP BY allocation.tripId;

    INSERT #Entries
    SELECT
        CONCAT('LR-MISSING-', allocation.tripId),
        allocation.tripId,
        'LR',
        'Allocated LR total',
        CONCAT(COUNT_BIG(*) - COUNT(allocation.allocatedAmount), ' LRs missing grand total'),
        NULL,
        COUNT_BIG(*) - COUNT(allocation.allocatedAmount),
        'TBL_LR_HEAD',
        0,
        'Missing LR grand total',
        'Known LR allocations are reported separately; contribution remains unavailable.'
    FROM #SelectedLrAllocation AS allocation
    GROUP BY allocation.tripId
    HAVING COUNT_BIG(*) > COUNT(allocation.allocatedAmount);

    /* 4. Operating expenses. */
    INSERT #Entries
    SELECT
        CONCAT('FUEL-', fuel.row_id),
        trip.tripId,
        'Expense',
        'Fuel',
        fuel.fuel_id,
        fuel.total_amount,
        fuel.liter,
        'tbl_fuel_details',
        fuel.row_id,
        COALESCE(statusElm.name, 'Unmapped'),
        CASE
            WHEN TRY_CONVERT(int, fuel.vehicle2vehicle) <> trip.vehicleId
                THEN 'Vehicle differs from the parent trip; trip linkage was used.'
            ELSE 'Recorded fuel purchase cost.'
        END
    FROM dbo.tbl_fuel_details AS fuel
    INNER JOIN #Trips AS trip ON trip.tripId = fuel.trip_id2trip_head
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = fuel.status2app_elm
    WHERE ISNULL(fuel.IsExcluded, 0) = 0
      AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED');

    INSERT #Entries
    SELECT
        CONCAT('TOLL-', toll.row_id),
        trip.tripId,
        'Expense',
        'Toll / FASTag',
        toll.reference_no,
        toll.amount,
        NULL,
        'tbl_toll_tax_detail',
        toll.row_id,
        COALESCE(statusElm.name, 'Unmapped'),
        CASE
            WHEN toll.trip2trip > 0
             AND toll.trip_id2trip_head > 0
             AND toll.trip2trip <> toll.trip_id2trip_head
                THEN 'Conflicting trip keys; trip_id2trip_head was used once.'
            ELSE 'Toll expense; wallet recharge is not treated as an expense.'
        END
    FROM dbo.tbl_toll_tax_detail AS toll
    INNER JOIN #Trips AS trip
        ON trip.tripId = COALESCE(NULLIF(NULLIF(toll.trip_id2trip_head, 0), -1), toll.trip2trip)
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = toll.status2app_elm
    WHERE ISNULL(toll.IsExcluded, 0) = 0
      AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('CANCELLED', 'CANCELED', 'REJECTED');

    INSERT #Entries
    SELECT
        CONCAT('EXP-', expense.row_id),
        trip.tripId,
        'Expense',
        COALESCE(chargeHead.title, 'Unmapped expense'),
        expense.expense_id,
        expense.amount,
        NULL,
        'TBL_TRIP_EXPENSE_DETAILS',
        expense.row_id,
        COALESCE(approvalElm.name, 'Unmapped'),
        'Review receipt references for overlap with dedicated fuel or toll entries.'
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS expense
    INNER JOIN #Trips AS trip ON trip.tripId = expense.trip_id2trip_head
    LEFT JOIN dbo.TBL_CHRG_HEAD AS chargeHead ON chargeHead.row_id = expense.charge2charge_head
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS approvalElm ON approvalElm.row_id = expense.approval_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS statusElm ON statusElm.row_id = expense.status2app_elm
    WHERE ISNULL(expense.IsExcluded, 0) = 0
      AND UPPER(ISNULL(approvalElm.name, '')) NOT IN ('REJECTED', 'CANCELLED', 'CANCELED')
      AND UPPER(ISNULL(statusElm.name, '')) NOT IN ('REJECTED', 'CANCELLED', 'CANCELED')
      AND ISNULL(chargeHead.chrg_code, '') NOT IN ('@ADV', '@BAL');

    /* 5. Advances are shown for settlement context, never added to expense. */
    INSERT #Entries
    SELECT
        CONCAT('ADV-', advance.row_id),
        trip.tripId,
        'Advance',
        'Advance',
        lhs.lhs_no,
        advance.amount,
        NULL,
        'tbl_lhs_advance',
        advance.row_id,
        'Settlement only',
        'Cash movement, excluded from contribution.'
    FROM dbo.tbl_lhs_advance AS advance
    INNER JOIN #Trips AS trip ON trip.tripId = advance.triprow_id
    LEFT JOIN dbo.tbl_lhs_head AS lhs ON lhs.row_id = advance.lhs_advance2lhs_head
    WHERE ISNULL(advance.IsExcluded, 0) = 0;

    INSERT #Entries
    SELECT
        CONCAT('DRSADV-', charge.row_id),
        doc.tripId,
        'Advance',
        'Advance',
        doc.docNo,
        charge.amount,
        NULL,
        'TBL_TS_PURCHASE_CHARGES',
        charge.row_id,
        'Settlement only',
        'Cash movement, excluded from contribution.'
    FROM #Documents AS doc
    INNER JOIN dbo.TBL_TS_PURCHASE_CHARGES AS charge
        ON doc.docType = 'DRS'
       AND charge.ts_purchase_chrg2ts_head = doc.docId
    INNER JOIN dbo.TBL_CHRG_HEAD AS chargeHead
        ON chargeHead.row_id = charge.ts_purchase_chrg2chrg_head
       AND chargeHead.chrg_code = '@ADV'
    WHERE ISNULL(charge.IsExcluded, 0) = 0;

    INSERT #Entries
    SELECT
        CONCAT('FMADV-', charge.row_id),
        doc.tripId,
        'Advance',
        'Advance',
        doc.docNo,
        charge.amount,
        NULL,
        'TBL_FIRSTMILE_CHARGES',
        charge.row_id,
        'Settlement only',
        'Cash movement, excluded from contribution.'
    FROM #Documents AS doc
    INNER JOIN dbo.TBL_FIRSTMILE_CHARGES AS charge
        ON doc.docType = 'FirstMile'
       AND charge.fm_purchase_chrg2fm_head = doc.docId
    INNER JOIN dbo.TBL_CHRG_HEAD AS chargeHead
        ON chargeHead.row_id = charge.fm_purchase_chrg2chrg_head
       AND chargeHead.chrg_code = '@ADV'
    WHERE ISNULL(charge.IsExcluded, 0) = 0;

    /* Tools API contract: metadata, vehicles, trips, ledger. */
    SELECT
        'Ready' AS status,
        'Company vehicle trips in the requested date range; Freight revenue only from LHS, DRS and FIRSTMILE @FRT charges; no branch filter applied.' AS message,
        CONVERT(varchar(33), SYSUTCDATETIME(), 126) + 'Z' AS asOfUtc;

    SELECT DISTINCT
        vehicleId,
        vehicleNo,
        vehicleType,
        branch,
        ownership
    FROM #Trips
    ORDER BY vehicleNo;

    SELECT
        tripId,
        tripNo,
        vehicleId,
        reportDate,
        status,
        [from],
        [to],
        totalKm,
        emptyKm,
        loadedKm
    FROM #Trips
    ORDER BY reportDate, tripId;

    SELECT
        entryId,
        tripId,
        kind,
        category,
        CASE
            WHEN entry.sourceTable = 'tbl_lhs_charges' THEN CONCAT(entry.document, ' | ', lhs.lhs_From_Area2Area, ' → ', lhs.lhs_To_Area2Area)
            ELSE entry.document
        END AS document,
        CASE
            WHEN sourceTable = 'tbl_lhs_charges' OR sourceTable = 'tbl_lhs_advance' THEN 'LHS'
            WHEN sourceTable IN ('TBL_TS_PURCHASE_CHARGES') THEN 'DRS'
            WHEN sourceTable IN ('TBL_FIRSTMILE_CHARGES') THEN 'FIRSTMILE'
            ELSE 'TRIP'
        END AS docType,
        amount,
         entry.quantity quantity,
        sourceTable,
        sourceRowId,
        approval,
        note
    FROM #Entries AS entry
    LEFT JOIN dbo.tbl_lhs_head AS lhs ON lhs.row_id = entry.sourceRowId AND entry.sourceTable = 'tbl_lhs_charges'
    ORDER BY tripId, kind, entryId;
END;
