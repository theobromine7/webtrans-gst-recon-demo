/*
    Procedure : dbo.lgt_sp_home_dashboard
    Purpose   : Supplies all Home dashboard widgets in six ordered result sets.
    Inputs    : Login branch, department, financial year, user and dashboard range.
    Outputs   : Kpis, BookingTrend, DeliveryStatus, PendingActions,
                RecentActivity and ModuleCounts.
    Author    : OpenAI Codex
    Date      : 2026-10-03

    Scope note: The current operational list procedures are branch-scoped. The
    department and financial-year parameters are retained in the public contract
    for session context, but deliberately retain the approved branch-only scope.
    Relationships follow USP_TMS_BRANCH_OPERATIONS_DASHBOARD: current branch
    work and origin branch commitments; never expand to controlling branches.
    Booking uses CN creation; transit uses GDM creation; delivered/POD uses the
    latest DELIVERED tracking event. Waiting work uses its latest status event
    (creation if no tracking exists). All windows are [From,To).
    POD completion accepts either flag or the billing customer's exemption.
    Six packets are retained; Result3 adds waiting buckets so an unconnected
    booking is not misrepresented as transit. No indexes are created here.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_home_dashboard
    @BranchCode        int,
    @DepartmentCode    int = NULL,
    @FinancialYearCode int = NULL,
    @LoginUser         int = NULL,
    @Range             varchar(10) = 'TODAY'
AS
BEGIN
    SET NOCOUNT ON;

    SET @Range = UPPER(ISNULL(@Range, 'TODAY'));
    IF @Range NOT IN ('TODAY', '7_DAYS', 'MONTH')
        SET @Range = 'TODAY';

    IF @BranchCode IS NULL OR @BranchCode <= 0
    BEGIN
        RAISERROR('A valid login branch is required.', 16, 1);
        RETURN;
    END;

    DECLARE
        @Today             date = CONVERT(date, GETDATE()),
        @From              datetime2(7),
        @To                datetime2(7),
        @PreviousFrom      datetime2(7),
        @PreviousTo        datetime2(7),
        @ActiveCn          bigint,
        @PreviousActiveCn  bigint,
        @PendingPod        bigint,
        @Dispatches        bigint;

    IF @Range = 'TODAY'
    BEGIN
        SET @From = CONVERT(datetime2(7), @Today);
        SET @To = DATEADD(day, 1, @From);
        SET @PreviousFrom = DATEADD(day, -1, @From);
        SET @PreviousTo = @From;
    END
    ELSE IF @Range = '7_DAYS'
    BEGIN
        SET @From = DATEADD(day, -6, CONVERT(datetime2(7), @Today));
        SET @To = DATEADD(day, 1, CONVERT(datetime2(7), @Today));
        SET @PreviousFrom = DATEADD(day, -7, @From);
        SET @PreviousTo = @From;
    END
    ELSE
    BEGIN
        SET @From = CONVERT(datetime2(7), DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1));
        SET @To = DATEADD(month, 1, @From);
        SET @PreviousFrom = DATEADD(month, -1, @From);
        SET @PreviousTo = @From;
    END;

    DECLARE @DeliveredStatus int, @CancelledStatus int;
    SELECT @DeliveredStatus = MAX(CASE WHEN elm.elm_ref = 'DELIVERED' THEN elm.row_id END),
           @CancelledStatus = MAX(CASE WHEN elm.elm_ref = 'CANCELLED' THEN elm.row_id END)
    FROM dbo.TBL_APP_LIST_ELM AS elm WITH (NOLOCK)
    JOIN dbo.TBL_APP_LIST AS list WITH (NOLOCK) ON list.row_id = elm.list_elm2app_list
    WHERE list.list_ref = 'LR_OPS_STATUS';
    IF @DeliveredStatus IS NULL OR @CancelledStatus IS NULL
    BEGIN
        RAISERROR('LR operational status configuration is missing.', 16, 1);
        RETURN;
    END;

    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm, lr.lr_payment_type2app_elm,
           lr.lr_billingparty2bc_cust, lr.lr_cor2bc_cust, lr.lr_con2bc_cust,
           lr.is_pod_created, lr.is_pod_upload
    INTO #ScopedCn
    FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
    WHERE lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode
       OR (lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus) AND EXISTS
          (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
           JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
           WHERE detail.lr_dispatched2lr_head = lr.row_id AND gdm.gdm_to_br2branch = @BranchCode
             AND gdm.create_date >= @From AND gdm.create_date < @To
             AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                             WHERE lar.lar_gdm2gdm = gdm.row_id)));

    -- Aggregate the scoped tracking history once instead of scanning it twice
    -- for every CN. Dates are event dates, not document creation substitutes.
    SELECT t.lr_id2lr_head,
           MAX(CASE WHEN t.status2app_elm = @DeliveredStatus THEN t.createDate END) AS DeliveredAt,
           MAX(CASE WHEN t.status2app_elm = lr.lr_ops_status2app_elm THEN t.createDate END) AS StatusAt
    INTO #EventDates
    FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
    JOIN #ScopedCn AS lr ON lr.row_id = t.lr_id2lr_head
    GROUP BY t.lr_id2lr_head;

    /* One row per CN. APPLY/EXISTS prevent multiple GDM/tracking/charge rows
       multiplying counts. Missing delivery tracking is NOT a delivery today. */
    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm,
           ops.elm_ref AS StatusRef,
           COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
           CASE WHEN ISNULL(lr.is_pod_created, 0) = 1 OR ISNULL(lr.is_pod_upload, 0) = 1
                     OR ISNULL(billing.podnotrequired, 0) = 1 THEN 1 ELSE 0 END AS PodComplete,
           events.DeliveredAt,
           COALESCE(events.StatusAt, lr.creation_dt) AS StatusAt,
           transit.GdmRowId, transit.GdmNo, transit.DispatchedAt,
           CASE WHEN pay.elm_ref = 'TBB' AND NOT EXISTS
                     (SELECT 1 FROM dbo.TBL_LR_CHARGES AS charge WITH (NOLOCK)
                      WHERE charge.lr_chrg_item2lr_head = lr.row_id
                        AND charge.lr_chrg_challan2challen IS NOT NULL)
                THEN 1 ELSE 0 END AS PendingBilling
    INTO #CnContext
    FROM #ScopedCn AS lr
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = lr.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = lr.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_BUS_CUST AS billing WITH (NOLOCK) ON billing.row_id = lr.lr_billingparty2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
    LEFT JOIN #EventDates AS events ON events.lr_id2lr_head = lr.row_id
    OUTER APPLY
    (
        SELECT TOP (1) gdm.row_id AS GdmRowId, gdm.gdm_id AS GdmNo,
                       gdm.create_date AS DispatchedAt
        FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
        JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
        WHERE detail.lr_dispatched2lr_head = lr.row_id
          AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
          AND gdm.create_date >= @From AND gdm.create_date < @To
          AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                          WHERE lar.lar_gdm2gdm = gdm.row_id)
        ORDER BY gdm.create_date DESC, gdm.row_id DESC
    ) AS transit;

    /* Open CNs, without double-counting CN and Short GC. */
    SELECT @ActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @From
      AND lr.creation_dt < @To;

    SELECT @PreviousActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @PreviousFrom
      AND lr.creation_dt < @PreviousTo;

    /* Web inbound/outbound POD policy, limited to delivery events in range. */
    SELECT @PendingPod = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE lr.lr_ops_status2app_elm = @DeliveredStatus AND lr.PodComplete = 0
      AND lr.DeliveredAt >= @From AND lr.DeliveredAt < @To;

    /* Dispatch DOCUMENT count, not LR count: linked GDM with LAR pending. */
    SELECT @Dispatches = COUNT_BIG(*)
    FROM dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK)
    WHERE gdm.create_date >= @From AND gdm.create_date < @To
      AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                      WHERE lar.lar_gdm2gdm = gdm.row_id)
      AND EXISTS (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
                  JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK) ON lr.row_id = detail.lr_dispatched2lr_head
                  WHERE detail.gdm_det2gdm_head = gdm.row_id
                    AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
                    AND lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus));

    /* Result set 1: Kpis */
    SELECT
        CONVERT(int, @ActiveCn) AS ActiveCn,
        CONVERT(decimal(10, 2),
            CASE WHEN @PreviousActiveCn = 0 THEN NULL
                 ELSE ((@ActiveCn - @PreviousActiveCn) * 100.0) / @PreviousActiveCn
            END) AS ActiveCnChangePercent,
        CONVERT(int, @PendingPod) AS PendingPod,
        CONVERT(int, @Dispatches) AS Dispatches;

    /* Result set 2: BookingTrend. Calendar rows keep zero-count days visible. */
    ;WITH CalendarDays AS
    (
        SELECT CONVERT(date, @From) AS [Date]
        UNION ALL
        SELECT DATEADD(day, 1, [Date])
        FROM CalendarDays
        WHERE DATEADD(day, 1, [Date]) < CONVERT(date, @To)
    ), BookingCounts AS
    (
        SELECT CONVERT(date, lr.creation_dt) AS [Date], COUNT_BIG(*) AS [Count]
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        WHERE lr.lr_created_at2branch = @BranchCode
          AND lr.creation_dt >= @From
          AND lr.creation_dt < @To
        GROUP BY CONVERT(date, lr.creation_dt)
    )
    SELECT days.[Date], CONVERT(int, ISNULL(bookings.[Count], 0)) AS [Count]
    FROM CalendarDays AS days
    LEFT JOIN BookingCounts AS bookings ON bookings.[Date] = days.[Date]
    ORDER BY days.[Date]
    OPTION (MAXRECURSION 40);

    /* Result set 3: exclusive operational buckets. Transit is actual GDM/LAR
       relationship, not every open CN. Delivered rows use delivery event date. */
    SELECT lr.*,
           CASE WHEN StatusRef = 'DELIVERED' AND PodComplete = 0 THEN 'PendingPod'
                WHEN StatusRef = 'DELIVERED' THEN 'Delivered'
                WHEN GdmRowId IS NOT NULL THEN 'InTransit'
                WHEN StatusRef IN ('BOOKING', 'CROSSING') THEN 'PendingConnection'
                WHEN StatusRef IN ('UNLOADED', 'RETURNED') THEN 'PendingDelivery'
                WHEN StatusRef IN ('DELIVERY_PLANNED', 'OUT_FOR_DELIVERY') THEN 'OutForDelivery'
                ELSE 'Other' END AS Bucket,
           CASE WHEN StatusRef = 'DELIVERED' THEN DeliveredAt
                WHEN GdmRowId IS NOT NULL THEN DispatchedAt ELSE StatusAt END AS EventAt
    INTO #Lifecycle
    FROM #CnContext AS lr
    WHERE ISNULL(StatusRef, '') <> 'CANCELLED';

    SELECT CONVERT(int, COUNT(CASE WHEN Bucket = 'Delivered' THEN 1 END)) AS Delivered,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'InTransit' THEN 1 END)) AS InTransit,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingPod' THEN 1 END)) AS PendingPod,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingConnection' THEN 1 END)) AS PendingConnection,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingDelivery' THEN 1 END)) AS PendingDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'OutForDelivery' THEN 1 END)) AS OutForDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'Other' THEN 1 END)) AS Other
    FROM #Lifecycle WHERE EventAt >= @From AND EventAt < @To;

    /* Result set 4: one primary action per CN, oldest action event first.
       Billing is a fallback after physical movement/POD work. CN entry is the
       real mobile record drill-down; no web-only routes are returned. */
    ;WITH Actions AS
    (
        SELECT row_id, lr_id, Party, EventAt,
               CASE WHEN Bucket = 'PendingPod' THEN 'POD pending'
                    WHEN Bucket = 'PendingConnection' AND lr_current_br2site = @BranchCode THEN 'Connect to hub / GDM'
                    WHEN Bucket = 'PendingDelivery' AND lr_current_br2site = @BranchCode THEN 'Delivery / DRS pending'
                    WHEN Bucket = 'OutForDelivery' AND lr_current_br2site = @BranchCode THEN 'Settlement pending'
                    WHEN PendingBilling = 1 AND lr_current_br2site = @BranchCode THEN 'Billing pending'
               END AS ActionType
        FROM #Lifecycle
        WHERE EventAt >= @From AND EventAt < @To
    )
    SELECT TOP (5) lr_id AS Id, Party, ActionType,
           DATEDIFF(day, EventAt, GETDATE()) AS AgeDays,
           CONCAT('/domain/CNEntry?EntityRowId=', row_id) AS TargetRoute
    FROM Actions WHERE ActionType IS NOT NULL
    ORDER BY EventAt ASC, row_id ASC, ActionType ASC;

    /* Result set 5: RecentActivity across the core, non-duplicated modules. */
    ;WITH Activity AS
    (
        SELECT lr.row_id AS SortId, lr.lr_id AS Id, CAST('CN' AS varchar(20)) AS Module,
               COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
               lr.creation_dt AS CreatedAt,
               CONCAT('/domain/CNEntry?EntityRowId=', lr.row_id) AS TargetRoute
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
        WHERE lr.lr_created_at2branch = @BranchCode AND lr.creation_dt >= @From AND lr.creation_dt < @To

        UNION ALL
        SELECT ind.row_id, ind.lr_id, 'Indent',
               COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), ''), ind.creation_dt,
               CONCAT('/domain/IndentEntry?EntityRowId=', ind.row_id)
        FROM dbo.TBL_INDENT_HEAD AS ind WITH (NOLOCK)
        LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = ind.lr_cor2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = ind.lr_con2bc_cust
        WHERE ind.lr_created_at2branch = @BranchCode AND ind.creation_dt >= @From AND ind.creation_dt < @To

        UNION ALL
        SELECT lar.row_id, lar.lar_numer, 'LAR', '', lar.create_dt,
               CONCAT('/domain/LAREntry?EntityRowId=', lar.row_id)
        FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
        WHERE lar.lar_created2branch = @BranchCode AND lar.SaveThrAngularPage = 1
          AND lar.create_dt >= @From AND lar.create_dt < @To

        UNION ALL
        SELECT ds.row_id, ds.ds_id, 'Delivery', '', ds.ds_date,
               CONCAT('/domain/DeliveryEntry?EntityRowId=', ds.row_id)
        FROM dbo.TBL_DS_HEAD AS ds WITH (NOLOCK)
        WHERE ds.ds_head2branch = @BranchCode AND ds.ds_date >= @From AND ds.ds_date < @To

        UNION ALL
        SELECT drs.row_id, drs.temposheet_no, 'DRS', '', drs.createdatetime,
               CONCAT('/domain/DRSEntry?EntityRowId=', drs.row_id)
        FROM dbo.TBL_TEMPOSHEET_HEAD AS drs WITH (NOLOCK)
        WHERE drs.ts_from2branch = @BranchCode AND drs.SaveThrAngularPage = 1
          AND drs.createdatetime >= @From AND drs.createdatetime < @To
    )
    SELECT TOP (5) Id, Module, Party, CreatedAt, TargetRoute
    FROM Activity
    ORDER BY CreatedAt DESC, SortId DESC, Module ASC;

    /* Result set 6: ModuleCounts. TodayCount retains the agreed packet name;
       the value follows the selected dashboard range. */
    -- NCC approvals are optional in older dev databases. Missing storage is
    -- reported as NULL, never as a fabricated zero or a missing card badge.
    DECLARE @NccLhsCount bigint = NULL;
    IF OBJECT_ID('dbo.tbl_LHS_Approvel', 'U') IS NOT NULL
        SELECT @NccLhsCount = COUNT_BIG(*)
        FROM dbo.tbl_LHS_Approvel WITH (NOLOCK)
        WHERE requested_branch2branch = @BranchCode
          AND requested_at >= @From AND requested_at < @To;

    SELECT Module, CONVERT(int, TodayCount) AS TodayCount,
           CASE WHEN Module = 'Park Dispatch' THEN 'pending' ELSE 'new' END AS CountLabel
    FROM
    (
        SELECT 1 AS DisplayOrder, 'CN' AS Module, COUNT_BIG(*) AS TodayCount
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 2, 'Short GC', COUNT_BIG(*)
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 3, 'Indent', COUNT_BIG(*)
        FROM dbo.TBL_INDENT_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 4, 'LAR', COUNT_BIG(*)
        FROM dbo.TBL_LAR_HEAD WITH (NOLOCK)
        WHERE lar_created2branch = @BranchCode AND SaveThrAngularPage = 1 AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 5, 'Delivery', COUNT_BIG(*)
        FROM dbo.TBL_DS_HEAD WITH (NOLOCK)
        WHERE ds_head2branch = @BranchCode AND ds_date >= @From AND ds_date < @To
        UNION ALL
        SELECT 6, 'DRS', COUNT_BIG(*)
        FROM dbo.TBL_TEMPOSHEET_HEAD WITH (NOLOCK)
        WHERE ts_from2branch = @BranchCode AND SaveThrAngularPage = 1 AND createdatetime >= @From AND createdatetime < @To
        UNION ALL
        SELECT 7, 'LHS', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD WITH (NOLOCK)
        WHERE lhs_org_br2branch = @BranchCode AND create_dt >= @From AND create_dt < @To
          AND ISNULL(lhs_type2app_list_elm, 0) NOT IN
              (dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FTL_LHS'),
               dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FLEET_LHS'))
        UNION ALL
        SELECT 8, 'NCC LHS', @NccLhsCount
        UNION ALL
        SELECT 9, 'GDM', COUNT_BIG(*)
        FROM dbo.TBL_GDM_HEAD WITH (NOLOCK)
        WHERE gdm_create2branch = @BranchCode AND create_date >= @From AND create_date < @To
        UNION ALL
        SELECT 10, 'Settlement', COUNT_BIG(*)
        FROM dbo.TBL_Settlement_Head WITH (NOLOCK)
        WHERE set_createdby2branch = @BranchCode AND SaveThrAngularPage = 1
          AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 12, 'Park Dispatch', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD AS lhs WITH (NOLOCK)
        INNER JOIN dbo.TBL_APP_LIST_ELM AS status_elm WITH (NOLOCK)
            ON status_elm.row_id = lhs.lhs_status2app_elm
        WHERE lhs.lhs_curr_br2branch = @BranchCode AND status_elm.elm_ref = 'PARKED'
          AND lhs.create_dt >= @From AND lhs.create_dt < @To
          AND EXISTS
          (
              SELECT 1 FROM dbo.TBL_LHS_DET AS detail WITH (NOLOCK)
              INNER JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.lhs_gdm2gdm_head
              WHERE detail.lhs_det2lhs_head = lhs.row_id AND gdm.gdm_to_br2branch = @BranchCode
          )
    ) AS counts
    ORDER BY DisplayOrder;
END;
GO
