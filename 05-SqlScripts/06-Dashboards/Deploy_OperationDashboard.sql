/*
Real-data stored procedures for the Branch Operations dashboard.

These procedures read from the Caper/TMS operational objects already used by
the LR entry module. They intentionally keep the API-facing result-set contract
stable, so the Angular dashboard can switch from in-memory data to SQL without
UI changes.
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.USP_TMS_BRANCH_OPERATIONS_DASHBOARD', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_TMS_BRANCH_OPERATIONS_DASHBOARD;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.TBL_LR_HEAD')
      AND name = 'IX_TMS_Dashboard_LrHead_CurrentStatusDate'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_LrHead_CurrentStatusDate
    ON dbo.TBL_LR_HEAD (lr_current_br2site, lr_ops_status2app_elm, creation_dt)
    INCLUDE
    (
        lr_id,
        lr_total_weight,
        lr_total_qty,
        lr_payment_type2app_elm,
        lr_billing_status2app_elm,
        grand_total,
        lr_frm2branch,
        lr_to2branch,
        is_pod_created,
        is_pod_upload,
        lr_cor2bc_cust,
        lr_con2bc_cust,
        lr_billingparty2bc_cust
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.tbl_lr_tracking')
      AND name = 'IX_TMS_Dashboard_LrTracking_StatusDateLr'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_LrTracking_StatusDateLr
    ON dbo.tbl_lr_tracking (status2app_elm, createDate, lr_id2lr_head);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.TBL_LR_HEAD')
      AND name = 'IX_TMS_Dashboard_LrHead_ToBranchStatus'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_LrHead_ToBranchStatus
    ON dbo.TBL_LR_HEAD (lr_to2branch, lr_ops_status2app_elm, lr_current_br2site)
    INCLUDE
    (
        lr_id,
        creation_dt,
        lr_total_weight,
        lr_total_qty,
        lr_payment_type2app_elm,
        lr_billing_status2app_elm,
        grand_total,
        lr_frm2branch,
        is_pod_created,
        is_pod_upload,
        lr_cor2bc_cust,
        lr_con2bc_cust,
        lr_billingparty2bc_cust
    );
END;
GO

IF OBJECT_ID('dbo.TBL_GDM_HEAD', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_GDM_HEAD')
         AND name = 'IX_TMS_Dashboard_GdmHead_ToBranchReporting'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_GdmHead_ToBranchReporting
    ON dbo.TBL_GDM_HEAD (gdm_to_br2branch, reporting_date, create_date)
    INCLUDE (gdm_id, vehile_no, gdm_from_br2branch, driver_name, veh_cell_no, gdm_status2app_elm);
END;
GO

IF OBJECT_ID('dbo.TBL_GDM_DETAILS', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_GDM_DETAILS')
         AND name = 'IX_TMS_Dashboard_GdmDetails_GdmHead'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_GdmDetails_GdmHead
    ON dbo.TBL_GDM_DETAILS (gdm_det2gdm_head)
    INCLUDE (lr_dispatched2lr_head);
END;
GO

IF OBJECT_ID('dbo.TBL_GDM_DETAILS', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_GDM_DETAILS')
         AND name = 'IX_TMS_Dashboard_GdmDetails_LrHead'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_GdmDetails_LrHead
    ON dbo.TBL_GDM_DETAILS (lr_dispatched2lr_head)
    INCLUDE (gdm_det2gdm_head);
END;
GO

IF OBJECT_ID('dbo.TBL_LAR_HEAD', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_LAR_HEAD')
         AND name = 'IX_TMS_Dashboard_LarHead_GdmCreate'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_LarHead_GdmCreate
    ON dbo.TBL_LAR_HEAD (lar_gdm2gdm, create_dt)
    INCLUDE (UnloadingComplete);
END;
GO

IF OBJECT_ID('dbo.TBL_LR_CHARGES', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_LR_CHARGES')
         AND name = 'IX_TMS_Dashboard_LrCharges_LrChallan'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_LrCharges_LrChallan
    ON dbo.TBL_LR_CHARGES (lr_chrg_item2lr_head, lr_chrg_challan2challen)
    INCLUDE (lr_chrg_hd2chrg_hd);
END;
GO

IF OBJECT_ID('dbo.TBL_CHALLEN_HEAD_SALES', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_CHALLEN_HEAD_SALES')
         AND name = 'IX_TMS_Dashboard_ChallenSales_ReceiptMode'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Dashboard_ChallenSales_ReceiptMode
    ON dbo.TBL_CHALLEN_HEAD_SALES (receiptmode2AppElm, row_id)
    INCLUDE (challen_id, create_dt);
END;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE dbo.USP_TMS_BRANCH_OPERATIONS_DASHBOARD
    @LoginUserId VARCHAR(50) = NULL,
    @LoginBranchRowId INT = NULL,
    @BranchRowIds VARCHAR(MAX) = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Customer VARCHAR(160) = NULL,
    @BillingParty VARCHAR(160) = NULL,
    @Status VARCHAR(50) = NULL,
    @AgingBucket VARCHAR(50) = NULL,
    @Search VARCHAR(160) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    SET @FromDate = ISNULL(@FromDate, @Today);
    SET @ToDate = ISNULL(@ToDate, @Today);

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @SwapDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @SwapDate;
    END;

    CREATE TABLE #RequestedBranches (BranchRowId INT PRIMARY KEY);
    IF NULLIF(LTRIM(RTRIM(ISNULL(@BranchRowIds, ''))), '') IS NOT NULL
    BEGIN
        DECLARE @BranchXml XML = TRY_CONVERT(XML, '<r><v>' + REPLACE(REPLACE(@BranchRowIds, '&', '&amp;'), ',', '</v><v>') + '</v></r>');

        INSERT INTO #RequestedBranches (BranchRowId)
        SELECT DISTINCT TRY_CONVERT(INT, NodeValue.value('.', 'varchar(30)'))
        FROM @BranchXml.nodes('/r/v') AS Branches(NodeValue)
        WHERE TRY_CONVERT(INT, NodeValue.value('.', 'varchar(30)')) IS NOT NULL;
    END;

    DECLARE @EffectiveLoginBranchRowId INT = NULL;
    SELECT @EffectiveLoginBranchRowId = b.row_id
    FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
    WHERE b.row_id = @LoginBranchRowId;

    IF @EffectiveLoginBranchRowId IS NULL
    BEGIN
        SELECT TOP (1) @EffectiveLoginBranchRowId = s.curr_branch_row_id
        FROM dbo.added_view_lr_stock AS s WITH (NOLOCK)
        WHERE s.curr_branch_row_id IS NOT NULL
        GROUP BY s.curr_branch_row_id
        ORDER BY COUNT_BIG(*) DESC;
    END;

    CREATE TABLE #AuthorizedBranches
    (
        RowId INT NOT NULL PRIMARY KEY,
        Code VARCHAR(50) NOT NULL,
        Name VARCHAR(160) NOT NULL,
        IsHomeBranch BIT NOT NULL,
        IsSelectable BIT NOT NULL
    );

    INSERT INTO #AuthorizedBranches (RowId, Code, Name, IsHomeBranch, IsSelectable)
    SELECT
        b.row_id,
        ISNULL(NULLIF(b.branch_id, ''), CONVERT(VARCHAR(50), b.row_id)),
        ISNULL(NULLIF(b.branch_name, ''), CONVERT(VARCHAR(160), b.row_id)),
        CONVERT(BIT, CASE WHEN b.row_id = @EffectiveLoginBranchRowId THEN 1 ELSE 0 END),
        CONVERT(BIT, 1)
    FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
    WHERE b.row_id IS NOT NULL;

    CREATE TABLE #SelectedBranches
    (
        RowId INT NOT NULL PRIMARY KEY,
        Code VARCHAR(50) NOT NULL,
        Name VARCHAR(160) NOT NULL,
        IsHomeBranch BIT NOT NULL,
        IsSelectable BIT NOT NULL
    );

    INSERT INTO #SelectedBranches (RowId, Code, Name, IsHomeBranch, IsSelectable)
    SELECT a.RowId, a.Code, a.Name, a.IsHomeBranch, a.IsSelectable
    FROM #AuthorizedBranches AS a
    INNER JOIN #RequestedBranches AS r ON r.BranchRowId = a.RowId;

    IF NOT EXISTS (SELECT 1 FROM #SelectedBranches)
    BEGIN
        INSERT INTO #SelectedBranches (RowId, Code, Name, IsHomeBranch, IsSelectable)
        SELECT TOP (1) a.RowId, a.Code, a.Name, a.IsHomeBranch, a.IsSelectable
        FROM #AuthorizedBranches AS a
        ORDER BY
            CASE WHEN a.RowId = @EffectiveLoginBranchRowId THEN 0 ELSE 1 END,
            a.Name;
    END;

    CREATE TABLE #StockBase
    (
        LrRowId INT NOT NULL,
        LrNo VARCHAR(50) NOT NULL,
        CreationDate DATETIME2 NULL,
        GodownAgeDate DATETIME2 NULL,
        BranchRowId INT NOT NULL,
        BranchCode VARCHAR(50) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        OriginBranch VARCHAR(160) NULL,
        DestinationBranch VARCHAR(160) NULL,
        CurrentStatus VARCHAR(80) NOT NULL,
        StatusRef VARCHAR(80) NULL,
        DashboardStatus VARCHAR(50) NOT NULL,
        PaymentType VARCHAR(20) NOT NULL,
        Weight DECIMAL(18, 3) NOT NULL,
        Quantity INT NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        Consignor VARCHAR(160) NULL,
        Consignee VARCHAR(160) NULL,
        BillingParty VARCHAR(160) NULL,
        IsPodCreated INT NULL,
        IsPodUploaded BIT NULL,
        DeliveredTrackingDate DATETIME NULL,
        BillingStatus VARCHAR(80) NULL
    );

    CREATE TABLE #DeliveredTracking
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        DeliveredDate DATETIME NULL
    );

    CREATE TABLE #DeliveredStatus (RowId INT NOT NULL PRIMARY KEY);
    INSERT INTO #DeliveredStatus (RowId)
    SELECT elm.row_id
    FROM dbo.TBL_APP_LIST_ELM AS elm WITH (NOLOCK)
    INNER JOIN dbo.TBL_APP_LIST AS list WITH (NOLOCK)
        ON list.row_id = elm.list_elm2app_list
       AND list.list_ref = 'LR_OPS_STATUS'
    WHERE UPPER(ISNULL(elm.elm_ref, '')) = 'DELIVERED';

    INSERT INTO #DeliveredTracking (LrRowId, DeliveredDate)
    SELECT
        t.lr_id2lr_head,
        MAX(t.createDate) AS DeliveredDate
    FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
    INNER JOIN #DeliveredStatus AS deliveredStatus ON deliveredStatus.RowId = t.status2app_elm
    INNER JOIN dbo.TBL_LR_HEAD AS h WITH (NOLOCK) ON h.row_id = t.lr_id2lr_head
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = h.lr_current_br2site
    WHERE t.createDate >= @FromDate
      AND t.createDate < DATEADD(DAY, 1, @ToDate)
    GROUP BY t.lr_id2lr_head;

    INSERT INTO #StockBase
    (
        LrRowId,
        LrNo,
        CreationDate,
        GodownAgeDate,
        BranchRowId,
        BranchCode,
        BranchName,
        OriginBranch,
        DestinationBranch,
        CurrentStatus,
        StatusRef,
        DashboardStatus,
        PaymentType,
        Weight,
        Quantity,
        Amount,
        Consignor,
        Consignee,
        BillingParty,
        IsPodCreated,
        IsPodUploaded,
        DeliveredTrackingDate,
        BillingStatus
    )
    SELECT
        h.row_id,
        h.lr_id,
        h.creation_dt,
        CASE
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'BOOKING' THEN h.creation_dt
            ELSE COALESCE(lastLar.LastLarCreateDate, h.creation_dt)
        END,
        h.lr_current_br2site,
        ISNULL(NULLIF(cb.branch_id, ''), CONVERT(VARCHAR(50), h.lr_current_br2site)),
        ISNULL(NULLIF(cb.branch_name, ''), CONVERT(VARCHAR(160), h.lr_current_br2site)),
        ISNULL(fb.branch_name, ''),
        ISNULL(tb.branch_name, ''),
        ISNULL(NULLIF(ops.name, ''), ISNULL(ops.elm_ref, 'Unknown')),
        ops.elm_ref,
        CASE
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'BOOKING' THEN 'Booking'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'CROSSING' THEN 'Crossing'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'UNLOADED' THEN 'Unloaded'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'OUT_FOR_DELIVERY' THEN 'Out For Delivery'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERY_PLANNED' THEN 'Delivery Planned'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' THEN 'Delivered'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'RETURNED' THEN 'Returned'
            WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DISPATCHED' THEN 'Dispatched'
            ELSE ISNULL(NULLIF(ops.name, ''), ISNULL(ops.elm_ref, 'Unknown'))
        END,
        CASE
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH', 'PAID CREDIT')
              OR UPPER(ISNULL(pay.name, '')) = 'PAID'
                THEN 'Paid'
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TOPAY', 'TO_PAY', 'TO PAY')
              OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY'
                THEN 'Topay'
            ELSE 'TBB'
        END,
        CONVERT(DECIMAL(18, 3), ISNULL(h.lr_total_weight, 0)),
        CONVERT(INT, ISNULL(h.lr_total_qty, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(h.grand_total, 0)),
        '',
        '',
        '',
        ISNULL(h.is_pod_created, 0),
        ISNULL(h.is_pod_upload, 0),
        delivered.DeliveredDate,
        ISNULL(NULLIF(bill.name, ''), ISNULL(bill.elm_ref, ''))
    FROM dbo.TBL_LR_HEAD AS h WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = h.lr_current_br2site
    LEFT JOIN dbo.TBL_BRANCH AS cb WITH (NOLOCK) ON cb.row_id = h.lr_current_br2site
    LEFT JOIN dbo.TBL_BRANCH AS fb WITH (NOLOCK) ON fb.row_id = h.lr_frm2branch
    LEFT JOIN dbo.TBL_BRANCH AS tb WITH (NOLOCK) ON tb.row_id = h.lr_to2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = h.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST AS opsList WITH (NOLOCK) ON opsList.row_id = ops.list_elm2app_list AND opsList.list_ref = 'LR_OPS_STATUS'
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = h.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS bill WITH (NOLOCK) ON bill.row_id = h.lr_billing_status2app_elm
    LEFT JOIN #DeliveredTracking AS delivered ON delivered.LrRowId = h.row_id
    OUTER APPLY
    (
        SELECT TOP (1) lar.create_dt AS LastLarCreateDate
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK) ON lar.lar_gdm2gdm = gd.gdm_det2gdm_head
        WHERE gd.lr_dispatched2lr_head = h.row_id
        ORDER BY lar.create_dt DESC, lar.row_id DESC
    ) AS lastLar
    WHERE (@Status IS NULL OR @Status = '' OR ops.elm_ref = @Status OR ops.name = @Status)
      AND (@Customer IS NULL OR @Customer = '' OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Customer + '%' OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Customer + '%')
      AND (@BillingParty IS NULL OR @BillingParty = '' OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @BillingParty + '%')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR h.lr_id LIKE '%' + @Search + '%'
          OR fb.branch_name LIKE '%' + @Search + '%'
          OR tb.branch_name LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @Search + '%'
      )
    OPTION (RECOMPILE);

    CREATE NONCLUSTERED INDEX IX_StockBase_DashboardStatus ON #StockBase (DashboardStatus, BranchRowId) INCLUDE (LrRowId, Weight, Quantity, Amount, PaymentType, CreationDate, GodownAgeDate, IsPodCreated, IsPodUploaded, BillingStatus, DeliveredTrackingDate);
    CREATE NONCLUSTERED INDEX IX_StockBase_CreationDate ON #StockBase (CreationDate) INCLUDE (LrRowId, Weight, Quantity, Amount);

    CREATE TABLE #CreditCsLrs
    (
        LrRowId INT NOT NULL PRIMARY KEY
    );

    INSERT INTO #CreditCsLrs (LrRowId)
    SELECT DISTINCT sb.LrRowId
    FROM #StockBase AS sb
    INNER JOIN dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
        ON lc.lr_chrg_item2lr_head = sb.LrRowId
    INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
        ON ch.row_id = lc.lr_chrg_challan2challen
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK)
        ON receiptMode.row_id = ch.receiptmode2AppElm
    WHERE UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT'
       OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT';

    CREATE TABLE #PendingBillingLrs
    (
        LrRowId INT NOT NULL PRIMARY KEY
    );

    INSERT INTO #PendingBillingLrs (LrRowId)
    SELECT DISTINCT sb.LrRowId
    FROM #StockBase AS sb
    WHERE sb.PaymentType = 'TBB'
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
          WHERE lc.lr_chrg_item2lr_head = sb.LrRowId
            AND lc.lr_chrg_challan2challen IS NOT NULL
      );

    CREATE TABLE #ExpectedArrivalBase
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        Weight DECIMAL(18, 3) NOT NULL,
        Quantity INT NOT NULL
    );

    INSERT INTO #ExpectedArrivalBase (LrRowId, Weight, Quantity)
    SELECT
        h.row_id,
        CONVERT(DECIMAL(18, 3), ISNULL(h.lr_total_weight, 0)),
        CONVERT(INT, ISNULL(h.lr_total_qty, 0))
    FROM dbo.TBL_LR_HEAD AS h WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = h.lr_to2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = h.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST AS opsList WITH (NOLOCK) ON opsList.row_id = ops.list_elm2app_list AND opsList.list_ref = 'LR_OPS_STATUS'
    WHERE ISNULL(h.lr_current_br2site, 0) <> h.lr_to2branch
      AND UPPER(ISNULL(ops.elm_ref, '')) <> 'DELIVERED'
      AND (@Status IS NULL OR @Status = '' OR ops.elm_ref = @Status OR ops.name = @Status)
      AND (@Customer IS NULL OR @Customer = '' OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Customer + '%' OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Customer + '%')
      AND (@BillingParty IS NULL OR @BillingParty = '' OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @BillingParty + '%')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR h.lr_id LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @Search + '%'
      )
    OPTION (RECOMPILE);

    CREATE TABLE #GodownStatus (StatusName VARCHAR(50) NOT NULL, SortOrder INT NOT NULL);
    INSERT INTO #GodownStatus VALUES ('Booking', 1), ('Crossing', 2), ('Unloaded', 3), ('Returned', 4);

    CREATE TABLE #PaymentType (PaymentType VARCHAR(20) NOT NULL, SortOrder INT NOT NULL);
    INSERT INTO #PaymentType VALUES ('Paid', 1), ('Topay', 2), ('TBB', 3);

    SELECT RowId, Code, Name, IsHomeBranch, IsSelectable
    FROM #AuthorizedBranches
    ORDER BY Name;

    SELECT RowId, Code, Name, IsHomeBranch, IsSelectable
    FROM #SelectedBranches
    ORDER BY Name;

    SELECT 'lr-booked' AS Id, 'LR Booked Today' AS Title, 'Booking stock for selected branch' AS Subtitle,
           COUNT(DISTINCT LrRowId) AS Count, SUM(Weight) AS Weight, SUM(Quantity) AS Packages,
           CONVERT(DECIMAL(9, 2), 0) AS ChangePercent, 'flat' AS Trend, 'good' AS Tone, 'lr-booked' AS DrilldownType
    FROM #StockBase WHERE CAST(CreationDate AS DATE) BETWEEN @FromDate AND @ToDate
    UNION ALL
    SELECT 'lr-delivered', 'LR Delivered Today', 'Delivered in selected branch/date range',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'good', 'lr-delivered'
    FROM #StockBase WHERE DashboardStatus = 'Delivered' AND CAST(DeliveredTrackingDate AS DATE) BETWEEN @FromDate AND @ToDate
    UNION ALL
    SELECT 'expected-arrivals', 'Expected To Arrive', 'Destination branch selected; not yet arrived',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'watch', 'expected-arrivals'
    FROM #ExpectedArrivalBase
    UNION ALL
    SELECT 'pending-hub', 'Pending Connect To Hub', 'Booking/Crossing stock awaiting hub connection',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'watch', 'pending-hub'
    FROM #StockBase WHERE DashboardStatus IN ('Booking', 'Crossing')
    UNION ALL
    SELECT 'pending-last-mile', 'Pending Last Mile', 'Unloaded/returned LR awaiting last-mile action',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'watch', 'pending-last-mile'
    FROM #StockBase WHERE DashboardStatus IN ('Unloaded', 'Returned')
    UNION ALL
    SELECT 'returned-lr', 'Returned LR', 'Returned LR count at selected branch',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'critical', 'returned-lr'
    FROM #StockBase WHERE DashboardStatus = 'Returned'
    UNION ALL
    SELECT 'pending-pod', 'Pending POD', 'Delivered LR pending POD upload',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'critical', 'pending-pod'
    FROM #StockBase WHERE DashboardStatus = 'Delivered' AND ISNULL(IsPodUploaded, 0) <> 1
    UNION ALL
    SELECT 'pending-billing', 'Pending Billing', 'TBB LR with bill not generated',
           COUNT(DISTINCT sb.LrRowId), SUM(sb.Weight), SUM(sb.Quantity), 0, 'flat', 'watch', 'pending-billing'
    FROM #StockBase AS sb
    INNER JOIN #PendingBillingLrs AS pb ON pb.LrRowId = sb.LrRowId
    UNION ALL
    SELECT 'credit-cs', 'Credit CS', 'Challan generated with credit payment mode',
           COUNT(DISTINCT sb.LrRowId), SUM(sb.Weight), SUM(sb.Quantity), 0, 'flat', 'watch', 'credit-cs'
    FROM #StockBase AS sb
    INNER JOIN #CreditCsLrs AS creditCs ON creditCs.LrRowId = sb.LrRowId
    UNION ALL
    SELECT 'out-for-delivery', 'Out For Delivery', 'Active delivery runs',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'good', 'out-for-delivery'
    FROM #StockBase WHERE DashboardStatus = 'Delivery Planned'
    UNION ALL
    SELECT 'parked-manifests', 'Parked Manifests', 'LAR/GDM pending closure',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'watch', 'parked-manifests'
    FROM #StockBase WHERE DashboardStatus = 'Unloaded'
    UNION ALL
    SELECT 'pending-godown-delivery', 'Pending Godown Delivery', 'Godown handover pending',
           COUNT(DISTINCT LrRowId), SUM(Weight), SUM(Quantity), 0, 'flat', 'watch', 'pending-godown-delivery'
    FROM #StockBase WHERE DashboardStatus = 'Unloaded';

    SELECT
        sb.RowId AS BranchRowId,
        sb.Code AS BranchCode,
        sb.Name AS BranchName,
        gs.StatusName AS Status,
        pt.PaymentType,
        ISNULL(agg.LrCount, 0) AS LrCount,
        ISNULL(agg.Weight, 0) AS Weight,
        ISNULL(agg.Quantity, 0) AS Quantity,
        ISNULL(agg.Amount, 0) AS Amount
    FROM #SelectedBranches AS sb
    CROSS JOIN #GodownStatus AS gs
    CROSS JOIN #PaymentType AS pt
    LEFT JOIN
    (
        SELECT BranchRowId, DashboardStatus, PaymentType,
               COUNT(DISTINCT LrRowId) AS LrCount,
               SUM(Weight) AS Weight,
               SUM(Quantity) AS Quantity,
               SUM(Amount) AS Amount
        FROM #StockBase
        WHERE DashboardStatus IN ('Booking', 'Crossing', 'Unloaded', 'Returned')
        GROUP BY BranchRowId, DashboardStatus, PaymentType
    ) AS agg
        ON agg.BranchRowId = sb.RowId
       AND agg.DashboardStatus = gs.StatusName
       AND agg.PaymentType = pt.PaymentType
    ORDER BY sb.Name, gs.SortOrder, pt.SortOrder;

    SELECT
        buckets.Bucket,
        ISNULL(agg.BookingStock, 0) AS BookingStock,
        ISNULL(agg.CrossingStock, 0) AS CrossingStock,
        ISNULL(agg.UnloadedStock, 0) AS UnloadedStock,
        ISNULL(agg.ReturnedStock, 0) AS ReturnedStock,
        ISNULL(agg.TotalStock, 0) AS TotalStock,
        ISNULL(agg.BookingStock, 0) AS ArrivalPending,
        ISNULL(agg.CrossingStock, 0) AS DeliveryPending,
        ISNULL(agg.UnloadedStock, 0) AS PodPending,
        ISNULL(agg.ReturnedStock, 0) AS BillingPending,
        ISNULL(agg.TotalStock, 0) AS HubConnectionPending
    FROM
    (
        SELECT '1-10 Days' AS Bucket, 1 AS SortOrder
        UNION ALL SELECT '11-20 Days', 2
        UNION ALL SELECT '21-30 Days', 3
        UNION ALL SELECT 'More Than 30 Days', 4
    ) AS buckets
    LEFT JOIN
    (
        SELECT Bucket,
               SUM(CASE WHEN DashboardStatus = 'Booking' THEN 1 ELSE 0 END) AS BookingStock,
               SUM(CASE WHEN DashboardStatus = 'Crossing' THEN 1 ELSE 0 END) AS CrossingStock,
               SUM(CASE WHEN DashboardStatus = 'Unloaded' THEN 1 ELSE 0 END) AS UnloadedStock,
               SUM(CASE WHEN DashboardStatus = 'Returned' THEN 1 ELSE 0 END) AS ReturnedStock,
               COUNT(1) AS TotalStock
        FROM
        (
            SELECT
                DashboardStatus,
                CASE
                    WHEN DATEDIFF(DAY, GodownAgeDate, GETDATE()) <= 10 THEN '1-10 Days'
                    WHEN DATEDIFF(DAY, GodownAgeDate, GETDATE()) <= 20 THEN '11-20 Days'
                    WHEN DATEDIFF(DAY, GodownAgeDate, GETDATE()) <= 30 THEN '21-30 Days'
                    ELSE 'More Than 30 Days'
                END AS Bucket
            FROM #StockBase
            WHERE DashboardStatus IN ('Booking', 'Crossing', 'Unloaded', 'Returned')
              AND GodownAgeDate IS NOT NULL
        ) AS bucketed
        GROUP BY Bucket
    ) AS agg ON agg.Bucket = buckets.Bucket
    ORDER BY
        buckets.SortOrder;

    SELECT
        CAST(CreationDate AS DATE) AS BusinessDate,
        CONVERT(VARCHAR(6), CAST(CreationDate AS DATE), 106) AS DateLabel,
        COUNT(DISTINCT LrRowId) AS LrCount,
        SUM(Weight) AS Weight,
        SUM(Quantity) AS Packages
    FROM #StockBase
    WHERE CreationDate IS NOT NULL
      AND CAST(CreationDate AS DATE) BETWEEN @FromDate AND @ToDate
    GROUP BY CAST(CreationDate AS DATE)
    ORDER BY BusinessDate;

    SELECT TOP (12)
        gh.gdm_id AS ManifestNo,
        ISNULL(NULLIF(gh.vehile_no, ''), '-') AS VehicleNo,
        ISNULL(fb.branch_name, '-') AS OriginBranch,
        ISNULL(tb.branch_name, '-') AS DestinationBranch,
        ISNULL(gh.reporting_date, gh.create_date) AS Eta,
        CASE
            WHEN ISNULL(gh.reporting_date, gh.create_date) < GETDATE() THEN 'Delayed'
            WHEN DATEDIFF(HOUR, GETDATE(), ISNULL(gh.reporting_date, gh.create_date)) <= 6 THEN 'At Risk'
            ELSE 'On Time'
        END AS DelayStatus,
        COUNT(DISTINCT gd.lr_dispatched2lr_head) AS LrCount,
        CONVERT(DECIMAL(18, 3), SUM(ISNULL(lr.lr_total_weight, 0))) AS Weight,
        CONVERT(INT, SUM(ISNULL(lr.lr_total_qty, 0))) AS Packages
    FROM dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = gh.gdm_to_br2branch
    LEFT JOIN dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK) ON gd.gdm_det2gdm_head = gh.row_id
    LEFT JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK) ON lr.row_id = gd.lr_dispatched2lr_head
    LEFT JOIN dbo.TBL_BRANCH AS fb WITH (NOLOCK) ON fb.row_id = gh.gdm_from_br2branch
    LEFT JOIN dbo.TBL_BRANCH AS tb WITH (NOLOCK) ON tb.row_id = gh.gdm_to_br2branch
    WHERE CAST(ISNULL(gh.reporting_date, gh.create_date) AS DATE) BETWEEN DATEADD(DAY, -7, @FromDate) AND DATEADD(DAY, 7, @ToDate)
      AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK) WHERE lar.lar_gdm2gdm = gh.row_id)
    GROUP BY gh.gdm_id, gh.vehile_no, fb.branch_name, tb.branch_name, ISNULL(gh.reporting_date, gh.create_date)
    ORDER BY Eta DESC;

    SELECT TOP (12)
        gh.gdm_id AS ManifestId,
        ISNULL(lar.create_dt, gh.create_date) AS ManifestDate,
        ISNULL(NULLIF(gh.vehile_no, ''), '-') AS VehicleNo,
        ISNULL(NULLIF(gh.driver_name, ''), '-') AS DriverName,
        ISNULL(NULLIF(gh.veh_cell_no, ''), '-') AS DriverMobile,
        ISNULL(fb.branch_name, '-') AS FromBranch,
        ISNULL(tb.branch_name, '-') AS ToBranch,
        COUNT(DISTINCT gd.lr_dispatched2lr_head) AS LrCount,
        CONVERT(DECIMAL(18, 3), SUM(ISNULL(lr.lr_total_weight, 0))) AS Weight,
        CONVERT(INT, SUM(ISNULL(lr.lr_total_qty, 0))) AS Packages,
        CASE WHEN lar.UnloadingComplete IS NULL THEN 'Unload Pending' ELSE 'Parked At Dock' END AS CurrentStatus,
        ISNULL(lar.create_dt, gh.create_date) AS ParkedSince,
        CONCAT(DATEDIFF(HOUR, ISNULL(lar.create_dt, gh.create_date), GETDATE()), 'h') AS Aging,
        CASE
            WHEN DATEDIFF(HOUR, ISNULL(lar.create_dt, gh.create_date), GETDATE()) >= 24 THEN 'Red'
            WHEN DATEDIFF(HOUR, ISNULL(lar.create_dt, gh.create_date), GETDATE()) >= 8 THEN 'Amber'
            ELSE 'Green'
        END AS Priority
    FROM dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = gh.gdm_to_br2branch
    LEFT JOIN dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK) ON lar.lar_gdm2gdm = gh.row_id
    LEFT JOIN dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK) ON gd.gdm_det2gdm_head = gh.row_id
    LEFT JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK) ON lr.row_id = gd.lr_dispatched2lr_head
    LEFT JOIN dbo.TBL_BRANCH AS fb WITH (NOLOCK) ON fb.row_id = gh.gdm_from_br2branch
    LEFT JOIN dbo.TBL_BRANCH AS tb WITH (NOLOCK) ON tb.row_id = gh.gdm_to_br2branch
    WHERE CAST(ISNULL(lar.create_dt, gh.create_date) AS DATE) BETWEEN DATEADD(DAY, -15, @FromDate) AND DATEADD(DAY, 1, @ToDate)
      AND (lar.UnloadingComplete IS NULL OR DATEDIFF(HOUR, lar.create_dt, GETDATE()) >= 2)
    GROUP BY gh.gdm_id, ISNULL(lar.create_dt, gh.create_date), gh.vehile_no, gh.driver_name, gh.veh_cell_no,
             fb.branch_name, tb.branch_name, lar.UnloadingComplete
    ORDER BY ParkedSince DESC;

    SELECT CAST(NULL AS VARCHAR(80)) AS Label, CAST(0 AS INT) AS Count, CAST(0 AS DECIMAL(18, 3)) AS Weight,
           CAST(0 AS INT) AS Packages, CAST('neutral' AS VARCHAR(20)) AS Tone, CAST(NULL AS VARCHAR(80)) AS DrilldownType
    WHERE 1 = 0;

    SELECT CAST(NULL AS VARCHAR(80)) AS Label, CAST(0 AS INT) AS Count, CAST(0 AS DECIMAL(18, 3)) AS Weight,
           CAST(0 AS INT) AS Packages, CAST('neutral' AS VARCHAR(20)) AS Tone, CAST(NULL AS VARCHAR(80)) AS DrilldownType
    WHERE 1 = 0;

    SELECT CAST(NULL AS VARCHAR(80)) AS Label, CAST(0 AS INT) AS Count, CAST(0 AS DECIMAL(18, 3)) AS Weight,
           CAST(0 AS INT) AS Packages, CAST('neutral' AS VARCHAR(20)) AS Tone, CAST(NULL AS VARCHAR(80)) AS DrilldownType
    WHERE 1 = 0;

    SELECT CAST(NULL AS VARCHAR(80)) AS Label, CAST(0 AS INT) AS Count, CAST(0 AS DECIMAL(18, 3)) AS Weight,
           CAST(0 AS INT) AS Packages, CAST('neutral' AS VARCHAR(20)) AS Tone, CAST(NULL AS VARCHAR(80)) AS DrilldownType
    WHERE 1 = 0;

    SELECT CAST(NULL AS VARCHAR(20)) AS Severity, CAST(NULL AS VARCHAR(160)) AS Title,
           CAST(NULL AS VARCHAR(300)) AS Message, CAST(0 AS INT) AS Count,
           CAST(NULL AS VARCHAR(40)) AS AgeLabel, CAST(NULL AS VARCHAR(80)) AS DrilldownType
    WHERE 1 = 0;

    SELECT CAST(NULL AS VARCHAR(80)) AS Title, CAST(NULL AS VARCHAR(160)) AS Name,
           CAST(0 AS INT) AS LrCount, CAST(0 AS DECIMAL(18, 3)) AS Revenue,
           CAST(0 AS DECIMAL(18, 3)) AS Weight, CAST('neutral' AS VARCHAR(20)) AS Tone
    WHERE 1 = 0;
END;
GO

IF OBJECT_ID('dbo.USP_TMS_BRANCH_OPERATIONS_DRILLDOWN', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_TMS_BRANCH_OPERATIONS_DRILLDOWN;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE dbo.USP_TMS_BRANCH_OPERATIONS_DRILLDOWN
    @DrilldownType VARCHAR(80),
    @LoginUserId VARCHAR(50) = NULL,
    @LoginBranchRowId INT = NULL,
    @BranchRowIds VARCHAR(MAX) = NULL,
    @StockBranchRowId INT = NULL,
    @StockStatus VARCHAR(50) = NULL,
    @PaymentType VARCHAR(20) = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Customer VARCHAR(160) = NULL,
    @BillingParty VARCHAR(160) = NULL,
    @Status VARCHAR(50) = NULL,
    @AgingBucket VARCHAR(50) = NULL,
    @Search VARCHAR(160) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    SET @FromDate = ISNULL(@FromDate, @Today);
    SET @ToDate = ISNULL(@ToDate, @Today);
    IF ISNULL(@StockBranchRowId, 0) = 0 SET @StockBranchRowId = NULL;

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @SwapDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @SwapDate;
    END;

    DECLARE @NormalizedAgingBucket VARCHAR(50) = NULLIF(LTRIM(RTRIM(ISNULL(@AgingBucket, ''))), '');
    IF @NormalizedAgingBucket IS NOT NULL
    BEGIN
        SET @NormalizedAgingBucket =
            CASE UPPER(@NormalizedAgingBucket)
                WHEN '0-4 HOURS' THEN '1-10 Days'
                WHEN '4-8 HOURS' THEN '1-10 Days'
                WHEN '8-24 HOURS' THEN '1-10 Days'
                WHEN '24-48 HOURS' THEN '1-10 Days'
                WHEN 'MORE THAN 48 HOURS' THEN 'More Than 30 Days'
                WHEN '1-10 DAYS' THEN '1-10 Days'
                WHEN '11-20 DAYS' THEN '11-20 Days'
                WHEN '21-30 DAYS' THEN '21-30 Days'
                WHEN 'MORE THAN 30 DAYS' THEN 'More Than 30 Days'
                ELSE @NormalizedAgingBucket
            END;
    END;

    CREATE TABLE #RequestedBranches (BranchRowId INT PRIMARY KEY);
    IF NULLIF(LTRIM(RTRIM(ISNULL(@BranchRowIds, ''))), '') IS NOT NULL
    BEGIN
        DECLARE @BranchXml XML = TRY_CONVERT(XML, '<r><v>' + REPLACE(REPLACE(@BranchRowIds, '&', '&amp;'), ',', '</v><v>') + '</v></r>');

        INSERT INTO #RequestedBranches (BranchRowId)
        SELECT DISTINCT TRY_CONVERT(INT, NodeValue.value('.', 'varchar(30)'))
        FROM @BranchXml.nodes('/r/v') AS Branches(NodeValue)
        WHERE TRY_CONVERT(INT, NodeValue.value('.', 'varchar(30)')) IS NOT NULL;
    END;

    DECLARE @EffectiveLoginBranchRowId INT = NULL;
    SELECT @EffectiveLoginBranchRowId = b.row_id
    FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
    WHERE b.row_id = @LoginBranchRowId;

    IF @EffectiveLoginBranchRowId IS NULL
    BEGIN
        SELECT TOP (1) @EffectiveLoginBranchRowId = s.curr_branch_row_id
        FROM dbo.added_view_lr_stock AS s WITH (NOLOCK)
        WHERE s.curr_branch_row_id IS NOT NULL
        GROUP BY s.curr_branch_row_id
        ORDER BY COUNT_BIG(*) DESC;
    END;

    CREATE TABLE #SelectedBranches (RowId INT NOT NULL PRIMARY KEY);
    INSERT INTO #SelectedBranches (RowId)
    SELECT BranchRowId FROM #RequestedBranches
    WHERE EXISTS (SELECT 1 FROM dbo.TBL_BRANCH AS b WITH (NOLOCK) WHERE b.row_id = BranchRowId);

    IF NOT EXISTS (SELECT 1 FROM #SelectedBranches)
    BEGIN
        INSERT INTO #SelectedBranches (RowId)
        SELECT @EffectiveLoginBranchRowId
        WHERE @EffectiveLoginBranchRowId IS NOT NULL;
    END;

    CREATE TABLE #DeliveredStatus (RowId INT NOT NULL PRIMARY KEY);
    INSERT INTO #DeliveredStatus (RowId)
    SELECT elm.row_id
    FROM dbo.TBL_APP_LIST_ELM AS elm WITH (NOLOCK)
    INNER JOIN dbo.TBL_APP_LIST AS list WITH (NOLOCK)
        ON list.row_id = elm.list_elm2app_list
       AND list.list_ref = 'LR_OPS_STATUS'
    WHERE UPPER(ISNULL(elm.elm_ref, '')) = 'DELIVERED';

    CREATE TABLE #DeliveredTracking
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        DeliveredDate DATETIME NULL
    );

    INSERT INTO #DeliveredTracking (LrRowId, DeliveredDate)
    SELECT
        t.lr_id2lr_head,
        MAX(t.createDate) AS DeliveredDate
    FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
    INNER JOIN #DeliveredStatus AS deliveredStatus ON deliveredStatus.RowId = t.status2app_elm
    INNER JOIN dbo.TBL_LR_HEAD AS h WITH (NOLOCK) ON h.row_id = t.lr_id2lr_head
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = h.lr_current_br2site
    WHERE t.createDate >= @FromDate
      AND t.createDate < DATEADD(DAY, 1, @ToDate)
    GROUP BY t.lr_id2lr_head;

    CREATE TABLE #CandidateLr
    (
        RowId INT NOT NULL PRIMARY KEY,
        SortDate DATETIME NULL,
        StatusRef VARCHAR(80) NULL,
        CurrentMilestone VARCHAR(80) NULL,
        CurrentStatus VARCHAR(120) NULL,
        StockStatus VARCHAR(50) NULL,
        PaymentType VARCHAR(20) NULL,
        DeliveredDate DATETIME NULL
    );

    INSERT INTO #CandidateLr
    (
        RowId,
        SortDate,
        StatusRef,
        CurrentMilestone,
        CurrentStatus,
        StockStatus,
        PaymentType,
        DeliveredDate
    )
    SELECT TOP (250)
        h.row_id,
        CASE WHEN @DrilldownType = 'godown-stock' THEN godownAge.GodownAgeDate ELSE h.creation_dt END,
        UPPER(ISNULL(ops.elm_ref, '')),
        statusMap.CurrentMilestone,
        ISNULL(NULLIF(ops.name, ''), ISNULL(ops.elm_ref, '')),
        statusMap.StockStatus,
        paymentMap.PaymentType,
        delivered.DeliveredDate
    FROM dbo.TBL_LR_HEAD AS h WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb
        ON
        (
            (@DrilldownType = 'expected-arrivals' AND sb.RowId = h.lr_to2branch)
            OR (ISNULL(@DrilldownType, '') <> 'expected-arrivals' AND sb.RowId = h.lr_current_br2site)
        )
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = h.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST AS opsList WITH (NOLOCK) ON opsList.row_id = ops.list_elm2app_list AND opsList.list_ref = 'LR_OPS_STATUS'
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = h.lr_payment_type2app_elm
    LEFT JOIN #DeliveredTracking AS delivered ON delivered.LrRowId = h.row_id
    CROSS APPLY
    (
        SELECT
            CASE
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'BOOKING' THEN 'Booking'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'CROSSING' THEN 'Crossing'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'UNLOADED' THEN 'Unloaded'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'OUT_FOR_DELIVERY' THEN 'Out For Delivery'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERY_PLANNED' THEN 'Delivery Planned'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' THEN 'Delivered'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'RETURNED' THEN 'Returned'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DISPATCHED' THEN 'Dispatched'
                ELSE ISNULL(NULLIF(ops.name, ''), ISNULL(ops.elm_ref, ''))
            END AS CurrentMilestone,
            CASE
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'BOOKING' THEN 'Booking'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'CROSSING' THEN 'Crossing'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'UNLOADED' THEN 'Unloaded'
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'RETURNED' THEN 'Returned'
                ELSE ISNULL(NULLIF(ops.name, ''), ISNULL(ops.elm_ref, ''))
            END AS StockStatus
    ) AS statusMap
    CROSS APPLY
    (
        SELECT CASE
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH', 'PAID CREDIT')
              OR UPPER(ISNULL(pay.name, '')) = 'PAID'
                THEN 'Paid'
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TOPAY', 'TO_PAY', 'TO PAY')
              OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY'
                THEN 'Topay'
            ELSE 'TBB'
        END AS PaymentType
    ) AS paymentMap
    OUTER APPLY
    (
        SELECT TOP (1) lar.create_dt AS LastLarCreateDate
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK) ON lar.lar_gdm2gdm = gd.gdm_det2gdm_head
        WHERE gd.lr_dispatched2lr_head = h.row_id
        ORDER BY lar.create_dt DESC, lar.row_id DESC
    ) AS lastLar
    CROSS APPLY
    (
        SELECT
            CASE
                WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'BOOKING' THEN h.creation_dt
                ELSE COALESCE(lastLar.LastLarCreateDate, h.creation_dt)
            END AS GodownAgeDate
    ) AS godownAge
    CROSS APPLY
    (
        SELECT
            CASE
                WHEN DATEDIFF(DAY, godownAge.GodownAgeDate, GETDATE()) <= 10 THEN '1-10 Days'
                WHEN DATEDIFF(DAY, godownAge.GodownAgeDate, GETDATE()) <= 20 THEN '11-20 Days'
                WHEN DATEDIFF(DAY, godownAge.GodownAgeDate, GETDATE()) <= 30 THEN '21-30 Days'
                ELSE 'More Than 30 Days'
            END AS GodownAgeBucket
    ) AS godownBucket
    WHERE
      (
          @DrilldownType IS NULL OR @DrilldownType = ''
          OR (@DrilldownType = 'lr-booked' AND h.creation_dt >= @FromDate AND h.creation_dt < DATEADD(DAY, 1, @ToDate))
          OR (@DrilldownType = 'lr-delivered' AND UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' AND delivered.DeliveredDate IS NOT NULL)
          OR (@DrilldownType = 'expected-arrivals'
              AND ISNULL(h.lr_current_br2site, 0) <> h.lr_to2branch
              AND UPPER(ISNULL(ops.elm_ref, '')) <> 'DELIVERED')
          OR (@DrilldownType = 'pending-hub' AND UPPER(ISNULL(ops.elm_ref, '')) IN ('BOOKING', 'CROSSING'))
          OR (@DrilldownType = 'pending-last-mile' AND UPPER(ISNULL(ops.elm_ref, '')) IN ('UNLOADED', 'RETURNED'))
          OR (@DrilldownType = 'returned-lr' AND UPPER(ISNULL(ops.elm_ref, '')) = 'RETURNED')
          OR (@DrilldownType = 'pending-pod' AND UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' AND ISNULL(h.is_pod_upload, 0) <> 1)
          OR (@DrilldownType = 'pending-billing'
              AND paymentMap.PaymentType = 'TBB'
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
                  WHERE lc.lr_chrg_item2lr_head = h.row_id
                    AND lc.lr_chrg_challan2challen IS NOT NULL
              ))
          OR (@DrilldownType = 'credit-cs' AND EXISTS
              (
                  SELECT 1
                  FROM dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
                  INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
                      ON ch.row_id = lc.lr_chrg_challan2challen
                  LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK)
                      ON receiptMode.row_id = ch.receiptmode2AppElm
                  WHERE lc.lr_chrg_item2lr_head = h.row_id
                    AND
                    (
                        UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT'
                        OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT'
                    )
              ))
          OR (@DrilldownType = 'out-for-delivery' AND UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERY_PLANNED')
          OR (@DrilldownType IN ('parked-manifests', 'pending-godown-delivery') AND UPPER(ISNULL(ops.elm_ref, '')) = 'UNLOADED')
          OR (@DrilldownType = 'godown-stock' AND statusMap.StockStatus IN ('Booking', 'Crossing', 'Unloaded', 'Returned'))
          OR (@DrilldownType = 'trend-date' AND h.creation_dt >= @FromDate AND h.creation_dt < DATEADD(DAY, 1, @ToDate))
      )
      AND (@StockBranchRowId IS NULL OR h.lr_current_br2site = @StockBranchRowId)
      AND (@StockStatus IS NULL OR @StockStatus = '' OR statusMap.StockStatus = @StockStatus)
      AND (@PaymentType IS NULL OR @PaymentType = '' OR paymentMap.PaymentType = @PaymentType)
      AND (@NormalizedAgingBucket IS NULL OR @DrilldownType <> 'godown-stock' OR godownBucket.GodownAgeBucket = @NormalizedAgingBucket)
      AND (@Status IS NULL OR @Status = '' OR ops.elm_ref = @Status OR ops.name = @Status)
      AND (@Customer IS NULL OR @Customer = '' OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Customer + '%' OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Customer + '%')
      AND (@BillingParty IS NULL OR @BillingParty = '' OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @BillingParty + '%')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR h.lr_id LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_cor2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_con2bc_cust) LIKE '%' + @Search + '%'
          OR dbo.Fun_BusCustName(h.lr_billingparty2bc_cust) LIKE '%' + @Search + '%'
      )
    ORDER BY CASE WHEN @DrilldownType = 'godown-stock' THEN godownAge.GodownAgeDate ELSE h.creation_dt END DESC, h.lr_id
    OPTION (RECOMPILE);

    SELECT
        h.row_id AS RowId,
        h.lr_id AS LrNo,
        h.creation_dt AS LrDate,
        ISNULL(dbo.Fun_BusCustName(h.lr_billingparty2bc_cust), '') AS Customer,
        ISNULL(dbo.Fun_BusCustName(h.lr_cor2bc_cust), '') AS Consignor,
        ISNULL(dbo.Fun_BusCustName(h.lr_con2bc_cust), '') AS Consignee,
        ISNULL(dbo.Fun_BusCustName(h.lr_billingparty2bc_cust), '') AS BillingParty,
        ISNULL(fb.branch_name, '') AS Origin,
        ISNULL(tb.branch_name, '') AS Destination,
        ISNULL(cb.branch_name, '') AS CurrentBranch,
        ISNULL(c.CurrentStatus, '') AS CurrentStatus,
        ISNULL(c.CurrentMilestone, '') AS CurrentMilestone,
        ISNULL(gdm.gdm_id, '') AS ManifestNo,
        ISNULL(drs.DrsNo, '') AS DrsNo,
        CASE WHEN c.StatusRef IN ('UNLOADED', 'DELIVERED', 'RETURNED') THEN 'Arrived' ELSE 'Pending' END AS ArrivalStatus,
        CASE WHEN c.StatusRef = 'DELIVERED' THEN 'Delivered'
             WHEN c.StatusRef = 'DELIVERY_PLANNED' THEN 'Out For Delivery'
             WHEN c.StatusRef = 'RETURNED' THEN 'Returned'
             ELSE 'Pending' END AS DeliveryStatus,
        CASE WHEN ISNULL(h.is_pod_upload, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END AS PodStatus,
        ISNULL(NULLIF(bill.name, ''), ISNULL(bill.elm_ref, 'Pending')) AS BillingStatus,
        CONVERT(DECIMAL(18, 3), ISNULL(h.lr_total_weight, 0)) AS Weight,
        CONVERT(INT, ISNULL(h.lr_total_qty, 0)) AS Packages,
        CONCAT(DATEDIFF(HOUR, ISNULL(c.SortDate, h.creation_dt), GETDATE()), 'h') AS Aging,
        CASE WHEN DATEDIFF(HOUR, ISNULL(c.SortDate, h.creation_dt), GETDATE()) >= 48 THEN 'Breached'
             WHEN DATEDIFF(HOUR, ISNULL(c.SortDate, h.creation_dt), GETDATE()) >= 24 THEN 'At Risk'
             ELSE 'On Track' END AS SlaStatus
    FROM #CandidateLr AS c
    INNER JOIN dbo.TBL_LR_HEAD AS h WITH (NOLOCK) ON h.row_id = c.RowId
    LEFT JOIN dbo.TBL_BRANCH AS cb WITH (NOLOCK) ON cb.row_id = h.lr_current_br2site
    LEFT JOIN dbo.TBL_BRANCH AS fb WITH (NOLOCK) ON fb.row_id = h.lr_frm2branch
    LEFT JOIN dbo.TBL_BRANCH AS tb WITH (NOLOCK) ON tb.row_id = h.lr_to2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS bill WITH (NOLOCK) ON bill.row_id = h.lr_billing_status2app_elm
    OUTER APPLY
    (
        SELECT TOP (1) gh.gdm_id
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK) ON gh.row_id = gd.gdm_det2gdm_head
        WHERE gd.lr_dispatched2lr_head = h.row_id
        ORDER BY gh.create_date DESC
    ) AS gdm
    OUTER APPLY
    (
        SELECT TOP (1) th.temposheet_no AS DrsNo
        FROM dbo.TBL_TEMPOSHEET_DET AS td WITH (NOLOCK)
        INNER JOIN dbo.TBL_TEMPOSHEET_HEAD AS th WITH (NOLOCK) ON th.row_id = td.ts_det2ts_head
        WHERE td.ts_det2lr_head = h.row_id
        ORDER BY ISNULL(td.linked_dt, th.createdatetime) DESC, td.row_id DESC
    ) AS drs
    ORDER BY c.SortDate DESC, h.lr_id;
END;
GO
