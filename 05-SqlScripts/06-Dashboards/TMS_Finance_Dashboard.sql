/*
Finance dashboard stored procedures for the TMS migration application.

These procedures intentionally follow the dashboard contract used by
USP_TMS_BRANCH_OPERATIONS_DASHBOARD: branch authorization is resolved once,
selected branch scope is materialized into temp tables, reusable filtered base
data is cached in temp tables, and the API receives stable, UI-friendly result
sets.
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'vehicle_std_expense_amount') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER
        ADD vehicle_std_expense_amount DECIMAL(18, 2) NULL;
END;
GO

IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'vehicle_std_mileage') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER
        ADD vehicle_std_mileage DECIMAL(18, 2) NULL;
END;
GO

IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'vehicle_allowed_idle_hours_per_day') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER
        ADD vehicle_allowed_idle_hours_per_day DECIMAL(9, 2) NULL;
END;
GO

IF COL_LENGTH('dbo.TBL_LR_HEAD', 'pod_upload_date') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_LR_HEAD
        ADD pod_upload_date DATETIME NULL;
END;
GO

IF OBJECT_ID('dbo.TBL_LR_HEAD', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_LR_HEAD')
         AND name = 'IX_TMS_Finance_LrHead_BranchDatePayment'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_LrHead_BranchDatePayment
    ON dbo.TBL_LR_HEAD (lr_frm2branch, creation_dt, lr_payment_type2app_elm)
    INCLUDE
    (
        lr_id,
        grand_total,
        lr_total_weight,
        lr_total_qty,
        lr_billingparty2bc_cust,
        lr_cor2bc_cust,
        lr_con2bc_cust,
        lr_to2branch,
        lr_current_br2site,
        lr_billing_status2app_elm,
        lr_ops_status2app_elm,
        reporting_date,
        is_pod_upload,
        is_pod_created,
        pod_upload_date
    );
END;
GO

IF OBJECT_ID('dbo.tbl_lr_tracking', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.tbl_lr_tracking')
         AND name = 'IX_TMS_Finance_LrTracking_LrStatusDate'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_LrTracking_LrStatusDate
    ON dbo.tbl_lr_tracking (lr_id2lr_head, status2app_elm, createDate);
END;
GO

IF OBJECT_ID('dbo.TBL_LR_CHARGES', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_LR_CHARGES')
         AND name = 'IX_TMS_Finance_LrCharges_LrChallan'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_LrCharges_LrChallan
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
         AND name = 'IX_TMS_Finance_ChallenSales_ReceiptMode'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_ChallenSales_ReceiptMode
    ON dbo.TBL_CHALLEN_HEAD_SALES (receiptmode2AppElm, row_id)
    INCLUDE (challen_id, create_dt);
END;
GO

IF OBJECT_ID('dbo.TBL_GDM_DETAILS', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_GDM_DETAILS')
         AND name = 'IX_TMS_Finance_GdmDetails_LrHead'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_GdmDetails_LrHead
    ON dbo.TBL_GDM_DETAILS (lr_dispatched2lr_head, gdm_det2gdm_head);
END;
GO

IF OBJECT_ID('dbo.TBL_BILL_SUBM_REMARKS', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_BILL_SUBM_REMARKS')
         AND name = 'IX_TMS_Finance_BillSubRemarks_Challan'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_BillSubRemarks_Challan
    ON dbo.TBL_BILL_SUBM_REMARKS (bill_sum_rem2challen)
    INCLUDE (bill_sum_rem2bill_submission);
END;
GO

IF OBJECT_ID('dbo.TBL_REFERENCE', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_REFERENCE')
         AND name = 'IX_TMS_Finance_Reference_BranchVoucher'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_Reference_BranchVoucher
    ON dbo.TBL_REFERENCE (ref_branch2branch, ref_vch_no2voucherdetail, amt_type2app_elm)
    INCLUDE (referenceid, amount, ref_type2app_elm);
END;
GO

IF OBJECT_ID('dbo.TBL_REFERENCE', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_REFERENCE')
         AND name = 'IX_TMS_Finance_Reference_ReferenceId'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_Reference_ReferenceId
    ON dbo.TBL_REFERENCE (referenceid, amt_type2app_elm)
    INCLUDE (amount, ref_branch2branch, ref_vch_no2voucherdetail, ref_type2app_elm);
END;
GO

IF OBJECT_ID('dbo.TBL_VOUCHER_DETAIL', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_VOUCHER_DETAIL')
         AND name = 'IX_TMS_Finance_VoucherDetail_Master'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_VoucherDetail_Master
    ON dbo.TBL_VOUCHER_DETAIL (voucherdetail2vmaster)
    INCLUDE (row_id, voucherdetail2ledgers);
END;
GO

IF OBJECT_ID('dbo.TBL_VMASTER', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_VMASTER')
         AND name = 'IX_TMS_Finance_VMaster_Date'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_VMaster_Date
    ON dbo.TBL_VMASTER (vch_date, row_id);
END;
GO

IF OBJECT_ID('dbo.TBL_TRIP_EXPENSE_DETAILS', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.TBL_TRIP_EXPENSE_DETAILS')
         AND name = 'IX_TMS_Finance_TripExpense_Trip'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_TripExpense_Trip
    ON dbo.TBL_TRIP_EXPENSE_DETAILS (trip_id2trip_head)
    INCLUDE (amount, charge2charge_head, IsExcluded);
END;
GO

IF OBJECT_ID('dbo.tbl_fuel_details', 'U') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.indexes
       WHERE object_id = OBJECT_ID('dbo.tbl_fuel_details')
         AND name = 'IX_TMS_Finance_FuelDetails_Trip'
   )
BEGIN
    CREATE NONCLUSTERED INDEX IX_TMS_Finance_FuelDetails_Trip
    ON dbo.tbl_fuel_details (trip_id2trip_head)
    INCLUDE (liter, openodo_meter, closedoldodo_meter);
END;
GO

IF OBJECT_ID('dbo.lgt_sp_finance_dashboard_getSummary', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_finance_dashboard_getSummary;
GO

CREATE PROCEDURE dbo.lgt_sp_finance_dashboard_getSummary
    @LoginUserId VARCHAR(50) = NULL,
    @LoginBranchRowId INT = NULL,
    @BranchRowIds VARCHAR(MAX) = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Customer VARCHAR(160) = NULL,
    @Vendor VARCHAR(160) = NULL,
    @Vehicle VARCHAR(80) = NULL,
    @Route VARCHAR(160) = NULL,
    @PaymentType VARCHAR(20) = NULL,
    @ReceiptMode VARCHAR(80) = NULL,
    @BillingStatus VARCHAR(80) = NULL,
    @PodStatus VARCHAR(40) = NULL,
    @Search VARCHAR(160) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    SET @ToDate = ISNULL(@ToDate, @Today);
    DECLARE @FinancialYearStart DATE = DATEFROMPARTS(CASE WHEN MONTH(@ToDate) >= 4 THEN YEAR(@ToDate) ELSE YEAR(@ToDate) - 1 END, 4, 1);
    SET @FromDate = ISNULL(@FromDate, @FinancialYearStart);

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @SwapDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @SwapDate;
    END;

    DECLARE @ToDateExclusive DATE = DATEADD(DAY, 1, @ToDate);
    DECLARE @LoginUserRowId INT = TRY_CONVERT(INT, @LoginUserId);
    DECLARE @CGS_rowID INT, @SGS_rowID INT, @IGS_rowID INT, @UGS_rowID INT;
    DECLARE @ControllingBrWiseLR INT = 0;
    DECLARE @ONBOOKING_Row_Id INT, @ONDELIVERYRow_ID INT, @ONPOD_Row_ID INT, @BILL_CLOSED_Row_ID INT, @DELIVERED_Row_ID INT, @nTBB INT;

    IF @LoginUserRowId IS NULL
    BEGIN
        SELECT TOP (1) @LoginUserRowId = u.row_id
        FROM dbo.TBL_USER AS u WITH (NOLOCK)
        WHERE u.login_id = @LoginUserId;
    END;

    SELECT TOP (1) @CGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@CGS';
    SELECT TOP (1) @SGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@SGS';
    SELECT TOP (1) @IGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@IGS';
    SELECT TOP (1) @UGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@UGS';
    SELECT @ControllingBrWiseLR = ISNULL(TRY_CONVERT(INT, def_value), 0)
    FROM dbo.tbl_app_config_var WITH (NOLOCK)
    WHERE var_name = 'ControllingBrWiseLR_inCS';

    SELECT @ONBOOKING_Row_Id = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONBOOKING');
    SELECT @ONDELIVERYRow_ID = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONDELIVERY');
    SELECT @ONPOD_Row_ID = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONPOD');
    SELECT @BILL_CLOSED_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_BILLING_STATUS', 'BILL_CLOSED');
    SELECT @DELIVERED_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS', 'DELIVERED');
    SELECT @nTBB = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES', 'TBB');

    IF @LoginBranchRowId IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.TBL_BRANCH WITH (NOLOCK) WHERE row_id = @LoginBranchRowId)
    BEGIN
        SELECT TOP (1) @LoginBranchRowId = l.lr_frm2branch
        FROM dbo.TBL_LR_HEAD AS l WITH (NOLOCK)
        INNER JOIN dbo.TBL_BRANCH AS b WITH (NOLOCK) ON b.row_id = l.lr_frm2branch
        WHERE l.creation_dt >= @FromDate
          AND l.creation_dt < @ToDateExclusive
          AND l.lr_frm2branch IS NOT NULL
        GROUP BY l.lr_frm2branch
        ORDER BY COUNT_BIG(*) DESC;

        IF @LoginBranchRowId IS NULL
        BEGIN
            SELECT TOP (1) @LoginBranchRowId = b.row_id
            FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
            ORDER BY b.branch_name;
        END;
    END;

    CREATE TABLE #RequestedBranches (BranchRowId INT NOT NULL PRIMARY KEY);

    IF NULLIF(LTRIM(RTRIM(ISNULL(@BranchRowIds, ''))), '') IS NOT NULL
    BEGIN
        INSERT INTO #RequestedBranches (BranchRowId)
        SELECT DISTINCT TRY_CONVERT(INT, value)
        FROM STRING_SPLIT(@BranchRowIds, ',')
        WHERE TRY_CONVERT(INT, value) IS NOT NULL;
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
    SELECT DISTINCT
        b.row_id,
        ISNULL(NULLIF(b.branch_id, ''), CONVERT(VARCHAR(50), b.row_id)),
        ISNULL(NULLIF(b.branch_name, ''), CONVERT(VARCHAR(160), b.row_id)),
        CONVERT(BIT, CASE WHEN b.row_id = @LoginBranchRowId THEN 1 ELSE 0 END),
        CONVERT(BIT, 1)
    FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
    WHERE b.row_id = @LoginBranchRowId
       OR EXISTS
       (
           SELECT 1
           FROM dbo.TBL_CONTACT AS c WITH (NOLOCK)
           INNER JOIN dbo.TBL_CNTCT_WRKNG_BRNCH AS wb WITH (NOLOCK)
               ON wb.wrkng_cntact2contact = c.row_id
           WHERE c.contact_user2user = @LoginUserRowId
             AND wb.wrk_branch2branch = b.row_id
       );

    IF NOT EXISTS (SELECT 1 FROM #AuthorizedBranches)
    BEGIN
        INSERT INTO #AuthorizedBranches (RowId, Code, Name, IsHomeBranch, IsSelectable)
        SELECT TOP (1)
            b.row_id,
            ISNULL(NULLIF(b.branch_id, ''), CONVERT(VARCHAR(50), b.row_id)),
            ISNULL(NULLIF(b.branch_name, ''), CONVERT(VARCHAR(160), b.row_id)),
            CONVERT(BIT, 1),
            CONVERT(BIT, 1)
        FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
        WHERE b.row_id = @LoginBranchRowId
        ORDER BY b.branch_name;
    END;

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
        ORDER BY CASE WHEN a.RowId = @LoginBranchRowId THEN 0 ELSE 1 END, a.Name;
    END;

    CREATE TABLE #SelectedBranchScope
    (
        RowId INT NOT NULL PRIMARY KEY,
        RepBranchRowId INT NULL
    );

    INSERT INTO #SelectedBranchScope (RowId, RepBranchRowId)
    SELECT sb.RowId, ISNULL(b.rep_branch2branch, sb.RowId)
    FROM #SelectedBranches AS sb
    LEFT JOIN dbo.TBL_BRANCH AS b WITH (NOLOCK) ON b.row_id = sb.RowId;

    CREATE TABLE #LrBase
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        LrNo VARCHAR(50) NOT NULL,
        CreatedDate DATETIME2 NULL,
        BranchRowId INT NOT NULL,
        BranchCode VARCHAR(50) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        CustomerRowId INT NULL,
        Customer VARCHAR(160) NOT NULL,
        Consignor VARCHAR(160) NULL,
        Consignee VARCHAR(160) NULL,
        PaymentType VARCHAR(20) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        Weight DECIMAL(18, 3) NOT NULL,
        Articles INT NOT NULL,
        BillingStatus VARCHAR(80) NOT NULL,
        PodStatus VARCHAR(40) NOT NULL,
        PodDate DATETIME NULL,
        OpsStatus VARCHAR(80) NOT NULL,
        IsDelivered BIT NOT NULL,
        ReportingDate DATETIME2 NULL,
        DeliveredDate DATETIME2 NULL,
        FirstGdmDate DATETIME2 NULL
    );

    INSERT INTO #LrBase
    (
        LrRowId, LrNo, CreatedDate, BranchRowId, BranchCode, BranchName,
        CustomerRowId, Customer, Consignor, Consignee, PaymentType, Amount,
        Weight, Articles, BillingStatus, PodStatus, PodDate, OpsStatus,
        ReportingDate, DeliveredDate, FirstGdmDate, IsDelivered
    )
    SELECT
        l.row_id,
        ISNULL(NULLIF(l.lr_id, ''), CONVERT(VARCHAR(50), l.row_id)),
        l.creation_dt,
        l.lr_frm2branch,
        ISNULL(NULLIF(br.branch_id, ''), CONVERT(VARCHAR(50), l.lr_frm2branch)),
        ISNULL(NULLIF(br.branch_name, ''), CONVERT(VARCHAR(160), l.lr_frm2branch)),
        l.lr_billingparty2bc_cust,
        ISNULL(NULLIF(bill.cust_name, ''), '-'),
        ISNULL(NULLIF(cor.cust_name, ''), ''),
        ISNULL(NULLIF(con.cust_name, ''), ''),
        CASE
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH') OR UPPER(ISNULL(pay.name, '')) = 'PAID' THEN 'Paid'
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TO_PAY', 'TOPAY') OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY' THEN 'To-Pay'
            ELSE 'TBB'
        END,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), l.grand_total), 0),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), l.lr_total_weight), 0),
        CONVERT(INT, ISNULL(l.lr_total_qty, 0)),
        ISNULL(NULLIF(billStatus.name, ''), 'Pending'),
        CASE WHEN ISNULL(l.is_pod_upload, 0) = 1 OR ISNULL(l.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END,
        l.pod_upload_date,
        ISNULL(NULLIF(ops.name, ''), 'Open'),
        l.reporting_date,
        delivered.DeliveredDate,
        firstGdm.FirstGdmDate,
        CONVERT(BIT, CASE WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' THEN 1 ELSE 0 END)
    FROM dbo.TBL_LR_HEAD AS l WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = l.lr_frm2branch
    LEFT JOIN dbo.TBL_BRANCH AS br WITH (NOLOCK) ON br.row_id = l.lr_frm2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS bill WITH (NOLOCK) ON bill.row_id = l.lr_billingparty2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = l.lr_cor2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = l.lr_con2bc_cust
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = l.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS billStatus WITH (NOLOCK) ON billStatus.row_id = l.lr_billing_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = l.lr_ops_status2app_elm
    OUTER APPLY
    (
        SELECT MIN(trk.createDate) AS DeliveredDate
        FROM dbo.tbl_lr_tracking AS trk WITH (NOLOCK)
        WHERE trk.lr_id2lr_head = l.row_id
          AND trk.status2app_elm = @DELIVERED_Row_ID
    ) AS delivered
    OUTER APPLY
    (
        SELECT MIN(gh.create_date) AS FirstGdmDate
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK)
            ON gh.row_id = gd.gdm_det2gdm_head
        WHERE gd.lr_dispatched2lr_head = l.row_id
    ) AS firstGdm
    WHERE l.creation_dt >= @FromDate
      AND l.creation_dt < @ToDateExclusive
      AND (@Customer IS NULL OR @Customer = '' OR bill.cust_name LIKE '%' + @Customer + '%' OR cor.cust_name LIKE '%' + @Customer + '%' OR con.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR
           CASE
               WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH') OR UPPER(ISNULL(pay.name, '')) = 'PAID' THEN 'Paid'
               WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TO_PAY', 'TOPAY') OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY' THEN 'To-Pay'
               ELSE 'TBB'
           END = @PaymentType)
      AND (@BillingStatus IS NULL OR @BillingStatus = '' OR ISNULL(billStatus.name, 'Pending') = @BillingStatus)
      AND (@PodStatus IS NULL OR @PodStatus = '' OR CASE WHEN ISNULL(l.is_pod_upload, 0) = 1 OR ISNULL(l.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END = @PodStatus)
      AND
      (
          @Search IS NULL OR @Search = ''
          OR l.lr_id LIKE '%' + @Search + '%'
          OR bill.cust_name LIKE '%' + @Search + '%'
          OR cor.cust_name LIKE '%' + @Search + '%'
          OR con.cust_name LIKE '%' + @Search + '%'
      );

    CREATE TABLE #BillLrs
    (
        LrRowId INT NOT NULL,
        BillRowId INT NOT NULL,
        BillNo VARCHAR(50) NOT NULL,
        BillDate DATETIME2 NULL,
        SubmittedDate DATETIME2 NULL,
        IsSubmitted BIT NOT NULL,
        IsCreditMode BIT NOT NULL,
        PRIMARY KEY (LrRowId, BillRowId)
    );

    INSERT INTO #BillLrs (LrRowId, BillRowId, BillNo, BillDate, SubmittedDate, IsSubmitted, IsCreditMode)
    SELECT DISTINCT
        l.LrRowId,
        ch.row_id,
        ISNULL(NULLIF(ch.challen_id, ''), CONVERT(VARCHAR(50), ch.row_id)),
        ch.create_dt,
        bs.[date],
        CONVERT(BIT, CASE WHEN sub.row_id IS NULL AND ISNULL(ch.isSubmitted, 0) = 0 THEN 0 ELSE 1 END),
        CONVERT(BIT, CASE
            WHEN ISNULL(ch.chal_sale_sub_type, '') = 'CS'
             AND (UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT' OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT')
                THEN 1
            ELSE 0
        END)
    FROM #LrBase AS l
    INNER JOIN dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
        ON lc.lr_chrg_item2lr_head = l.LrRowId
    INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
        ON ch.row_id = lc.lr_chrg_challan2challen
    LEFT JOIN dbo.TBL_BILL_SUBM_REMARKS AS sub WITH (NOLOCK)
        ON sub.bill_sum_rem2challen = ch.row_id
    LEFT JOIN dbo.TBL_BILL_SUBMISSION AS bs WITH (NOLOCK)
        ON bs.row_id = sub.bill_sum_rem2bill_submission
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK)
        ON receiptMode.row_id = ch.receiptmode2AppElm;

    CREATE TABLE #PendingBillingLrs
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        Amount DECIMAL(18, 2) NOT NULL
    );

    INSERT INTO #PendingBillingLrs (LrRowId, Amount)
    SELECT DISTINCT
        a.row_id,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), a.grand_total), 0)
    FROM dbo.TBL_LR_HEAD AS a WITH (NOLOCK)
    LEFT JOIN dbo.TBL_BUS_CUST AS c WITH (NOLOCK) ON a.lr_billingparty2bc_cust = c.row_id
    LEFT JOIN dbo.TBL_BUS_CUST AS e WITH (NOLOCK) ON a.lr_con2bc_cust = e.row_id
    LEFT JOIN dbo.TBL_BUS_CUST AS f WITH (NOLOCK) ON a.lr_cor2bc_cust = f.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = a.lr_payment_type2app_elm
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = a.lr_frm2branch
    WHERE a.creation_dt >= @FromDate
      AND a.creation_dt < @ToDateExclusive
      AND UPPER(ISNULL(pay.elm_ref, '')) = 'TBB'
      AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_LR_CHARGES AS billedLc WITH (NOLOCK)
          WHERE billedLc.lr_chrg_item2lr_head = a.row_id
            AND ISNULL(billedLc.lr_chrg_challan2challen, 0) > 0
      )
      AND (@Customer IS NULL OR @Customer = '' OR c.cust_name LIKE '%' + @Customer + '%' OR f.cust_name LIKE '%' + @Customer + '%' OR e.cust_name LIKE '%' + @Customer + '%')
      AND (@PodStatus IS NULL OR @PodStatus = '' OR CASE WHEN ISNULL(a.is_pod_upload, 0) = 1 OR ISNULL(a.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END = @PodStatus)
      AND
      (
          @Search IS NULL OR @Search = ''
          OR a.lr_id LIKE '%' + @Search + '%'
          OR c.cust_name LIKE '%' + @Search + '%'
          OR f.cust_name LIKE '%' + @Search + '%'
          OR e.cust_name LIKE '%' + @Search + '%'
      );

    CREATE TABLE #Receivable
    (
        LrRowId INT NOT NULL,
        BillRowId INT NULL,
        BillNo VARCHAR(50) NULL,
        CustomerRowId INT NULL,
        Customer VARCHAR(160) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        PaymentType VARCHAR(20) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        BillDate DATETIME2 NULL,
        DueDate DATE NULL,
        OverdueDays INT NOT NULL,
        IsCreditMode BIT NOT NULL,
        ReceiptMode VARCHAR(80) NOT NULL,
        ChallanType VARCHAR(80) NOT NULL,
        TotalAmount DECIMAL(18, 2) NOT NULL,
        ReceivedAmount DECIMAL(18, 2) NOT NULL,
        SuperBillingPartyRowId INT NULL,
        SuperBillingParty VARCHAR(160) NOT NULL,
        CaseId VARCHAR(80) NOT NULL,
        CaseCreateDate DATETIME2 NULL,
        CreditPeriod INT NOT NULL,
        RecoveryBranchRowId INT NULL,
        RecoveryBranchName VARCHAR(160) NOT NULL,
        ChallanCount INT NOT NULL,
        Reserv2 VARCHAR(80) NOT NULL,
        DueDays INT NOT NULL,
        BillSubmissionDate DATETIME2 NULL,
        BillSubmissionNo VARCHAR(80) NULL
    );

    SELECT TOP (0) *
    INTO #PendingFinalApproval
    FROM #Receivable;

    INSERT INTO #Receivable
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'CR Bill',
        CONVERT(DECIMAL(18, 2), ISNULL(s.total_amount, 0) - ISNULL(received.RecevedAmt, 0)),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate)
            ELSE 0
        END,
        0,
        'CR Bill',
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(s.total_amount, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(received.RecevedAmt, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        ISNULL(caseInfo.CaseId, ''),
        caseInfo.CreateDate,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        ISNULL(s.reserv2, ''),
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    INNER JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN
    (
        SELECT docs.foc_row_id, cases.CaseId, cases.CreateDate, cases.Description
        FROM dbo.tbl_impacted_docs AS docs WITH (NOLOCK)
        LEFT JOIN dbo.cases AS cases WITH (NOLOCK)
            ON cases.CaseId = docs.impacteddoc2case
           AND docs.foc_obj_id = 122
        WHERE cases.statusid NOT IN (5, 7)
    ) AS caseInfo ON caseInfo.foc_row_id = s.row_id AND caseInfo.Description LIKE 'Bill Amount%'
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    LEFT JOIN
    (
        SELECT bill_chal2challan, SUM(RecevedAmt) AS RecevedAmt
        FROM
        (
            SELECT det.bill_chal2challan,
                   SUM(ISNULL(det.amount, 0)) - SUM(ISNULL(det.excess_amt, 0)) AS RecevedAmt
            FROM dbo.TBL_BILL_CHALLANS_DET AS det WITH (NOLOCK)
            GROUP BY det.bill_chal2challan
            UNION ALL
            SELECT ch.row_id AS bill_chal2challan, SUM(ref.amount) AS RecevedAmt
            FROM dbo.TBL_REFERENCE AS ref WITH (NOLOCK)
            INNER JOIN dbo.TBL_VOUCHER_DETAIL AS vd WITH (NOLOCK) ON vd.row_id = ref.ref_vch_no2voucherdetail
            INNER JOIN dbo.TBL_VMASTER AS vm WITH (NOLOCK) ON vm.row_id = vd.voucherdetail2vmaster
            INNER JOIN dbo.TBL_VOUCHERTYPE AS vt WITH (NOLOCK) ON vt.row_id = vm.vmaster2vouchertype
            INNER JOIN dbo.TBL_CHALLEN_HEAD AS ch WITH (NOLOCK) ON ch.challen_id = ref.referenceid
            WHERE ch.chal_sale_sub_type = 'CR'
              AND ISNULL(vm._f_obj_id, 0) = 0
            GROUP BY ch.row_id
        ) AS allReceived
        GROUP BY bill_chal2challan
    ) AS received ON received.bill_chal2challan = s.row_id
    WHERE (ISNULL(s.total_amount, 0) - ISNULL(received.RecevedAmt, 0)) <> 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND s.chal_sale_sub_type = 'CR'
      AND s.chal_note <> 'Cancel Bill'
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR @PaymentType = 'CR Bill')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR s.reserv2 LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    INSERT INTO #Receivable
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'Credit Sales',
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0)) - ISNULL(s.Total_Received_Amount, 0)),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate)
            ELSE 0
        END,
        1,
        'Credit',
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        CONVERT(DECIMAL(18, 2), ISNULL(s.Total_Received_Amount, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        '',
        NULL,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        '',
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD_SALES AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    LEFT JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK) ON receiptMode.row_id = s.receiptmode2AppElm
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    WHERE ISNULL(s.isFinal, 0) = 1
      AND ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0)) - ISNULL(s.Total_Received_Amount, 0) > 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND ISNULL(s.chal_sale_sub_type, '') = 'CS'
      AND (UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT' OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT')
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR @PaymentType = 'Credit Sales')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    INSERT INTO #PendingFinalApproval
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'Pending Final',
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        0,
        0,
        ISNULL(NULLIF(receiptMode.elm_ref, ''), ISNULL(NULLIF(receiptMode.name, ''), '-')),
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        CONVERT(DECIMAL(18, 2), ISNULL(s.Total_Received_Amount, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        '',
        NULL,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        '',
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD_SALES AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    LEFT JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK) ON receiptMode.row_id = s.receiptmode2AppElm
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    WHERE ISNULL(s.isFinal, 0) = 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    CREATE TABLE #Payable
    (
        Code INT NOT NULL,
        ReferenceId VARCHAR(80) NOT NULL,
        Vendor VARCHAR(160) NOT NULL,
        LedgerRowId INT NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        ReferenceAmount DECIMAL(18, 2) NOT NULL,
        PaidAmount DECIMAL(18, 2) NOT NULL,
        RefDate DATE NULL,
        DueDate DATE NULL,
        OverdueDays INT NOT NULL,
        VoucherId INT NULL,
        VoucherNo VARCHAR(80) NULL,
        AmountTypeRowId INT NULL,
        AmountType VARCHAR(80) NULL,
        PartyRowId INT NULL,
        ParentReferenceRowId INT NULL,
        ChalType VARCHAR(80) NULL,
        DocType VARCHAR(160) NULL,
        PartyType VARCHAR(160) NULL
    );

    INSERT INTO #Payable
    (
        Code, ReferenceId, Vendor, LedgerRowId, BranchName, Amount, ReferenceAmount,
        PaidAmount, RefDate, DueDate, OverdueDays, VoucherId, VoucherNo,
        AmountTypeRowId, AmountType, PartyRowId, ParentReferenceRowId,
        ChalType, DocType, PartyType
    )
    SELECT
        ref.row_id,
        ref.referenceid,
        ISNULL(NULLIF(vendor.cust_name, ''), '-'),
        ISNULL(ref.party2Buscust, 0),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        CONVERT(DECIMAL(18, 2), ISNULL(ref.amount, 0) - ISNULL(paid.TotalDebit, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(ref.amount, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(paid.TotalDebit, 0)),
        CAST(ref.referencedate AS DATE),
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)), @ToDate)
            ELSE 0
        END,
        vm.row_id,
        vm.series_id,
        ref.amt_type2app_elm,
        amt.elm_ref,
        ref.party2Buscust,
        ref.parent_ref2Reference,
        refType.elm_ref,
        obj.name,
        partyType.name
    FROM dbo.TBL_REFERENCE AS ref WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = ref.ref_branch2branch
    LEFT JOIN
    (
        SELECT referenceid, SUM(amount) AS TotalDebit
        FROM dbo.TBL_REFERENCE WITH (NOLOCK)
        WHERE ref_type2app_elm = 268435683
        GROUP BY referenceid
    ) AS paid ON paid.referenceid = ref.referenceid
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK)
        ON branch.row_id = ref.ref_branch2branch
    INNER JOIN dbo.TBL_BUS_CUST AS vendor WITH (NOLOCK)
        ON ref.party2Buscust = vendor.row_id
    INNER JOIN dbo.TBL_APP_LIST_ELM AS partyType WITH (NOLOCK)
        ON vendor.bc_type2app_elm = partyType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS refType WITH (NOLOCK)
        ON ref.ref_type2app_elm = refType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS amt WITH (NOLOCK)
        ON ref.amt_type2app_elm = amt.row_id
    LEFT JOIN dbo.TBL_VOUCHER_DETAIL AS vd WITH (NOLOCK)
        ON ref.ref_vch_no2voucherdetail = vd.row_id
    LEFT JOIN dbo.TBL_VMASTER AS vm WITH (NOLOCK)
        ON vm.row_id = vd.voucherdetail2vmaster
    LEFT JOIN dbo.tbl_nms AS obj WITH (NOLOCK)
        ON obj.tbl_id = vm._f_obj_id
    WHERE ref.ref_type2app_elm = 268435682
      AND (ISNULL(ref.amount, 0) - ISNULL(paid.TotalDebit, 0)) > 0
      AND ISNULL(ref.referenceid, '') <> ''
      AND (@Vendor IS NULL OR @Vendor = '' OR vendor.cust_name LIKE '%' + @Vendor + '%')
      AND (@Search IS NULL OR @Search = '' OR ref.referenceid LIKE '%' + @Search + '%' OR vendor.cust_name LIKE '%' + @Search + '%' OR vm.series_id LIKE '%' + @Search + '%');

    CREATE TABLE #CostBase
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        Customer VARCHAR(160) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        Revenue DECIMAL(18, 2) NOT NULL,
        CostAmount DECIMAL(18, 2) NOT NULL,
        Weight DECIMAL(18, 3) NOT NULL,
        Articles INT NOT NULL
    );

    INSERT INTO #CostBase (LrRowId, Customer, BranchName, Revenue, CostAmount, Weight, Articles)
    SELECT
        l.LrRowId,
        l.Customer,
        l.BranchName,
        l.Amount,
        CONVERT(DECIMAL(18, 2), ISNULL(SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), cost.amount), 0)), 0)),
        l.Weight,
        l.Articles
    FROM #LrBase AS l
    LEFT JOIN dbo.TBL_LR_COSTING AS cost WITH (NOLOCK)
        ON cost.lr_cost2lr_head = l.LrRowId
    GROUP BY l.LrRowId, l.Customer, l.BranchName, l.Amount, l.Weight, l.Articles;

    CREATE TABLE #TripBase
    (
        TripRowId INT NOT NULL PRIMARY KEY,
        TripNo VARCHAR(50) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        VehicleRowId INT NULL,
        VehicleNo VARCHAR(80) NOT NULL,
        TripDate DATETIME NULL,
        CloseDate DATETIME NULL,
        ActualExpense DECIMAL(18, 2) NOT NULL,
        StandardExpense DECIMAL(18, 2) NOT NULL,
        FuelLiters DECIMAL(18, 3) NOT NULL,
        TripKm DECIMAL(18, 3) NOT NULL,
        StandardMileage DECIMAL(18, 2) NOT NULL,
        AllowedIdleHours DECIMAL(9, 2) NOT NULL,
        RouteName VARCHAR(160) NOT NULL,
        RouteExpectedExpense DECIMAL(18, 2) NOT NULL
    );

    INSERT INTO #TripBase
    (
        TripRowId, TripNo, BranchName, VehicleRowId, VehicleNo, TripDate, CloseDate,
        ActualExpense, StandardExpense, FuelLiters, TripKm, StandardMileage,
        AllowedIdleHours, RouteName, RouteExpectedExpense
    )
    SELECT
        t.row_id,
        ISNULL(NULLIF(t.tripid, ''), CONVERT(VARCHAR(50), t.row_id)),
        ISNULL(NULLIF(br.branch_name, ''), '-'),
        vm.row_id,
        COALESCE(NULLIF(vm.rto_no, ''), '-'),
        t.tripdate,
        tc.closing_dt,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), exp.ActualExpense), 0),
        COALESCE(TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_expense_amount), TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_amnt), 0),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), fuel.FuelLiters), 0),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), km.TripKm), 0),
        COALESCE(TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_mileage), TRY_CONVERT(DECIMAL(18, 2), vm.milage), 0),
        ISNULL(TRY_CONVERT(DECIMAL(9, 2), vm.vehicle_allowed_idle_hours_per_day), 24),
        ISNULL(NULLIF(route.route_name, ''), '-'),
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), route.ExpectedExpense), 0)
    FROM dbo.TBL_TRIP_HEAD AS t WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = t.trip_create2branch
    LEFT JOIN dbo.TBL_BRANCH AS br WITH (NOLOCK) ON br.row_id = t.trip_create2branch
    OUTER APPLY
    (
        SELECT TOP (1) closing.trip_vehicle2vehicle, closing.closing_dt
        FROM dbo.TBL_TRIP_CLOSING AS closing WITH (NOLOCK)
        WHERE closing.trip_vehicle2vehicle = t.trip_vehicle2vehicle
        ORDER BY closing.closing_dt DESC, closing.row_id DESC
    ) AS tc
    LEFT JOIN dbo.TBL_VEHICLE_MASTER AS vm WITH (NOLOCK)
        ON vm.row_id = ISNULL(t.trip_vehicle2vehicle, tc.trip_vehicle2vehicle)
    OUTER APPLY
    (
        SELECT COALESCE(SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), ch.amount), 0)), TRY_CONVERT(DECIMAL(18, 2), t.total_expenses), 0) AS ActualExpense
        FROM dbo.TBL_TRIP_CHARGES AS ch WITH (NOLOCK)
        WHERE ch.trip_chrg_item2trip_head = t.row_id
    ) AS exp
    OUTER APPLY
    (
        SELECT CONVERT(DECIMAL(18, 3), 0) AS FuelLiters,
               CONVERT(DECIMAL(18, 3), 0) AS OdoKm
    ) AS fuel
    OUTER APPLY
    (
        SELECT fuel.OdoKm AS TripKm
    ) AS km
    OUTER APPLY
    (
        SELECT TOP (1)
            rm.route_name,
            CONVERT(DECIMAL(18, 2), 0) AS ExpectedExpense
        FROM dbo.TBL_ROUTE_MASTER AS rm WITH (NOLOCK)
        WHERE rm.frombr2site = t.trip_create2branch
          AND (@Route IS NULL OR @Route = '' OR rm.route_name LIKE '%' + @Route + '%')
        GROUP BY rm.route_name
        ORDER BY rm.route_name
    ) AS route
    WHERE t.tripdate >= @FromDate
      AND t.tripdate < @ToDateExclusive
      AND (@Vehicle IS NULL OR @Vehicle = '' OR vm.rto_no LIKE '%' + @Vehicle + '%')
      AND (@Search IS NULL OR @Search = '' OR t.tripid LIKE '%' + @Search + '%' OR vm.rto_no LIKE '%' + @Search + '%');

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'Billing' AS Section, 'total-revenue' AS Id, 'Total LR Booked' AS Title, 'Sum of selected branch LR grand total' AS Subtitle,
               ISNULL(SUM(Amount), 0) AS PrimaryValue,
               COUNT(*) AS SecondaryValue, 'LR Count' AS SecondaryLabel,
               'currency' AS Unit, 'good' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'total-revenue' AS DrilldownType
        FROM #LrBase
        UNION ALL
        SELECT 'Billing' AS Section, 'revenue-paid' AS Id, 'Paid Amount' AS Title, 'Revenue booked for Paid LR' AS Subtitle,
               ISNULL(SUM(CASE WHEN PaymentType = 'Paid' THEN Amount ELSE 0 END), 0) AS PrimaryValue,
               COUNT(CASE WHEN PaymentType = 'Paid' THEN 1 END) AS SecondaryValue, 'LR Count' AS SecondaryLabel,
               'currency' AS Unit, 'good' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'revenue-paid' AS DrilldownType
        FROM #LrBase
        UNION ALL
        SELECT 'Billing', 'revenue-topay', 'To-Pay Amount', 'Revenue booked for To-Pay LR',
               ISNULL(SUM(CASE WHEN PaymentType = 'To-Pay' THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN PaymentType = 'To-Pay' THEN 1 END), 'LR Count', 'currency', 'watch', 0, 'revenue-topay'
        FROM #LrBase
        UNION ALL
        SELECT 'Billing', 'revenue-tbb', 'TBB Amount', 'Revenue booked for TBB LR',
               ISNULL(SUM(CASE WHEN PaymentType = 'TBB' THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN PaymentType = 'TBB' THEN 1 END), 'LR Count', 'currency', 'good', 0, 'revenue-tbb'
        FROM #LrBase
        UNION ALL
        SELECT 'Billing', 'pending-billing', 'Pending Billing', 'Delivered LR from selected branch without challan',
               ISNULL(SUM(Amount), 0),
               COUNT(*), 'LR Count', 'currency', 'critical', 0, 'pending-billing'
        FROM #PendingBillingLrs
        UNION ALL
        SELECT 'Billing', 'credit-cs', 'Credit CS', 'Challan generated with credit payment mode',
               ISNULL(SUM(Amount), 0),
               COUNT(*), 'LR Count', 'currency', 'watch', 0, 'credit-cs'
        FROM
        (
            SELECT DISTINCT l.LrRowId, l.Amount
            FROM #LrBase AS l
            INNER JOIN #BillLrs AS bl ON bl.LrRowId = l.LrRowId
            WHERE bl.IsCreditMode = 1
        ) AS creditCs
        UNION ALL
        SELECT 'Billing', 'pending-bill-submission', 'Pending Bill Submission', 'Bills not submitted to customer',
               ISNULL(SUM(CASE WHEN bl.IsSubmitted = 0 THEN l.Amount ELSE 0 END), 0),
               COUNT(DISTINCT CASE WHEN bl.IsSubmitted = 0 THEN bl.BillRowId END), 'Bill Count', 'currency', 'critical', 0, 'pending-bill-submission'
        FROM #LrBase AS l
        INNER JOIN #BillLrs AS bl ON bl.LrRowId = l.LrRowId
        UNION ALL
        SELECT 'Billing', 'pending-pod-upload', 'Pending POD Upload', 'LR without POD upload',
               SUM(CASE WHEN IsDelivered = 1 AND PodStatus = 'Pending' THEN Amount ELSE 0 END),
               COUNT(CASE WHEN IsDelivered = 1 AND PodStatus = 'Pending' THEN 1 END), 'LR Count', 'currency', 'critical', 0, 'pending-pod-upload'
        FROM #LrBase
    ) AS billing
    ORDER BY CASE Id
        WHEN 'total-revenue' THEN 1 WHEN 'revenue-paid' THEN 2 WHEN 'revenue-topay' THEN 3 WHEN 'revenue-tbb' THEN 4
        WHEN 'pending-billing' THEN 5 WHEN 'credit-cs' THEN 6 WHEN 'pending-bill-submission' THEN 7 ELSE 8 END;

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'Recovery' AS Section, 'total-outstanding' AS Id, 'Total Outstanding' AS Title,
               CONCAT(
                   'Receivable outstanding as on selected date',
                   '|ToPay/Paid: ', ISNULL(SUM(CASE WHEN PaymentType = 'Credit Sales' THEN 1 ELSE 0 END), 0),
                   '|TBB: ', ISNULL(SUM(CASE WHEN PaymentType = 'CR Bill' THEN 1 ELSE 0 END), 0)
               ) AS Subtitle,
               ISNULL(SUM(Amount), 0) AS PrimaryValue, COUNT(DISTINCT CustomerRowId) AS SecondaryValue, 'Customer Count' AS SecondaryLabel,
               'currency' AS Unit, 'critical' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'total-outstanding' AS DrilldownType
        FROM #Receivable
        UNION ALL
        SELECT 'Recovery', 'pending-final-approval', 'Pending Final/Approval',
               CONCAT(
                   'Sales challans awaiting final/approval',
                   ISNULL((
                       SELECT '|' + STUFF((
                           SELECT '|' + p.ReceiptMode + ': ' + CONVERT(VARCHAR(20), COUNT(1))
                           FROM #PendingFinalApproval AS p
                           GROUP BY p.ReceiptMode
                           ORDER BY p.ReceiptMode
                           FOR XML PATH(''), TYPE
                       ).value('.', 'nvarchar(max)'), 1, 1, '')
                   ), '')
               ),
               ISNULL(SUM(Amount), 0),
               COUNT(1), 'Challan Count', 'currency', 'watch', 0, 'pending-final-approval'
        FROM #PendingFinalApproval
        UNION ALL
        SELECT 'Recovery', 'receivable-30', '0-30 Days', 'CR bill balance up to 30 days old',
               ISNULL(SUM(CASE WHEN DueDays <= 30 THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN DueDays <= 30 THEN 1 END), 'Bill Count', 'currency', 'watch', 0, 'receivable-30'
        FROM #Receivable
        UNION ALL
        SELECT 'Recovery', 'receivable-60', '31-60 Days', 'CR bill balance between 31 and 60 days old',
               ISNULL(SUM(CASE WHEN DueDays > 30 AND DueDays <= 60 THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN DueDays > 30 AND DueDays <= 60 THEN 1 END), 'Bill Count', 'currency', 'watch', 0, 'receivable-60'
        FROM #Receivable
        UNION ALL
        SELECT 'Recovery', 'receivable-90', '61-90 Days', 'CR bill balance between 61 and 90 days old',
               ISNULL(SUM(CASE WHEN DueDays > 60 AND DueDays <= 90 THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN DueDays > 60 AND DueDays <= 90 THEN 1 END), 'Bill Count', 'currency', 'critical', 0, 'receivable-90'
        FROM #Receivable
        UNION ALL
        SELECT 'Recovery', 'receivable-90-plus', '90+ Days', 'CR bill balance above 90 days old',
               ISNULL(SUM(CASE WHEN DueDays > 90 THEN Amount ELSE 0 END), 0),
               COUNT(CASE WHEN DueDays > 90 THEN 1 END), 'Bill Count', 'currency', 'critical', 0, 'receivable-90-plus'
        FROM #Receivable
        UNION ALL
        SELECT 'Recovery', 'top-overdue-customers', 'Top Overdue Customers', 'Customers beyond credit period',
               ISNULL(SUM(CASE WHEN OverdueDays > 0 THEN Amount ELSE 0 END), 0),
               COUNT(DISTINCT CASE WHEN OverdueDays > 0 THEN CustomerRowId END), 'Customer Count', 'currency', 'critical', 0, 'top-overdue-customers'
        FROM #Receivable
    ) AS recovery
    ORDER BY CASE Id WHEN 'total-outstanding' THEN 1 WHEN 'pending-final-approval' THEN 2 WHEN 'receivable-30' THEN 3 WHEN 'receivable-60' THEN 4 WHEN 'receivable-90' THEN 5 WHEN 'receivable-90-plus' THEN 6 ELSE 7 END;

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'Payable' AS Section, 'total-payable' AS Id, 'Total Payable' AS Title, 'Vendor payable outstanding' AS Subtitle,
               SUM(Amount) AS PrimaryValue, COUNT(DISTINCT LedgerRowId) AS SecondaryValue, 'Vendor Count' AS SecondaryLabel,
               'currency' AS Unit, 'watch' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'total-payable' AS DrilldownType
        FROM #Payable
        UNION ALL
        SELECT 'Payable', 'top-overdue-payments', 'Top Overdue Payments', 'Vendors beyond credit period',
               SUM(CASE WHEN OverdueDays > 0 THEN Amount ELSE 0 END),
               COUNT(DISTINCT CASE WHEN OverdueDays > 0 THEN LedgerRowId END), 'Vendor Count', 'currency', 'critical', 0, 'top-overdue-payments'
        FROM #Payable
    ) AS payable
    ORDER BY CASE Id WHEN 'total-payable' THEN 1 ELSE 2 END;

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'Costing' AS Section, 'cost-per-kg' AS Id, 'Cost per KG' AS Title, 'Cost divided by booked weight' AS Subtitle,
               CASE WHEN SUM(Weight) = 0 THEN 0 ELSE SUM(CostAmount) / SUM(Weight) END AS PrimaryValue,
               SUM(Weight) AS SecondaryValue, 'KG' AS SecondaryLabel, 'decimal' AS Unit, 'neutral' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'cost-per-kg' AS DrilldownType
        FROM #CostBase
        UNION ALL
        SELECT 'Costing', 'cost-per-article', 'Cost per Article', 'Cost divided by article count',
               CASE WHEN SUM(Articles) = 0 THEN 0 ELSE SUM(CostAmount) / SUM(Articles) END,
               SUM(Articles), 'Articles', 'decimal', 'neutral', 0, 'cost-per-article'
        FROM #CostBase
        UNION ALL
        SELECT 'Costing', 'loss-customers', 'Top Loss-Making Customers', 'Customers where cost exceeds revenue',
               SUM(CASE WHEN CostAmount > Revenue THEN CostAmount - Revenue ELSE 0 END),
               COUNT(DISTINCT CASE WHEN CostAmount > Revenue THEN Customer END), 'Customer Count', 'currency', 'critical', 0, 'loss-customers'
        FROM #CostBase
        UNION ALL
        SELECT 'Costing', 'loss-branches', 'Top Loss-Making Branches', 'Branches where cost exceeds revenue',
               SUM(CASE WHEN CostAmount > Revenue THEN CostAmount - Revenue ELSE 0 END),
               COUNT(DISTINCT CASE WHEN CostAmount > Revenue THEN BranchName END), 'Branch Count', 'currency', 'critical', 0, 'loss-branches'
        FROM #CostBase
    ) AS costing
    ORDER BY CASE Id WHEN 'cost-per-kg' THEN 1 WHEN 'cost-per-article' THEN 2 WHEN 'loss-customers' THEN 3 ELSE 4 END;

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'KPI' AS Section, 'ontime-pickup-dispatch' AS Id, 'On-time Pickup / Dispatch' AS Title, 'LR creation date equals first GDM date' AS Subtitle,
               CASE WHEN COUNT(*) = 0 THEN 0 ELSE CONVERT(DECIMAL(9, 2), SUM(CASE WHEN FirstGdmDate IS NOT NULL AND CAST(CreatedDate AS DATE) = CAST(FirstGdmDate AS DATE) THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) END AS PrimaryValue,
               COUNT(*) AS SecondaryValue, 'LR Count' AS SecondaryLabel, 'percent' AS Unit, 'good' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'ontime-pickup-dispatch' AS DrilldownType
        FROM #LrBase
        UNION ALL
        SELECT 'KPI', 'ontime-delivery', 'On-time Delivery', 'Delivered on or before LR reporting date',
               CASE WHEN COUNT(*) = 0 THEN 0 ELSE CONVERT(DECIMAL(9, 2), SUM(CASE WHEN DeliveredDate IS NOT NULL AND ReportingDate IS NOT NULL AND DeliveredDate <= ReportingDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) END,
               COUNT(*), 'LR Count', 'percent', 'good', 0, 'ontime-delivery'
        FROM #LrBase
        UNION ALL
        SELECT 'KPI', 'vehicle-ontime-reach', 'Vehicle On-time Reach', 'Closed trips within expected trip window',
               CASE WHEN COUNT(*) = 0 THEN 0 ELSE CONVERT(DECIMAL(9, 2), SUM(CASE WHEN CloseDate IS NOT NULL AND DATEDIFF(DAY, TripDate, CloseDate) <= 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) END,
               COUNT(*), 'Trip Count', 'percent', 'good', 0, 'vehicle-ontime-reach'
        FROM #TripBase
        UNION ALL
        SELECT 'KPI', 'vehicle-utilization', 'Vehicle Utilization', 'Vehicles with a closed trip in the period',
               CASE WHEN COUNT(DISTINCT VehicleRowId) = 0 THEN 0 ELSE CONVERT(DECIMAL(9, 2), COUNT(DISTINCT CASE WHEN CloseDate IS NOT NULL THEN VehicleRowId END) * 100.0 / COUNT(DISTINCT VehicleRowId)) END,
               COUNT(DISTINCT VehicleRowId), 'Vehicle Count', 'percent', 'watch', 0, 'vehicle-utilization'
        FROM #TripBase
    ) AS kpi
    ORDER BY CASE Id WHEN 'ontime-pickup-dispatch' THEN 1 WHEN 'ontime-delivery' THEN 2 WHEN 'vehicle-ontime-reach' THEN 3 ELSE 4 END;

    SELECT Section, Id, Title, Subtitle, PrimaryValue, SecondaryValue, SecondaryLabel, Unit, Tone, TrendPercent, DrilldownType
    FROM
    (
        SELECT 'Vehicle Performance' AS Section, 'vehicle-expense-performance' AS Id, 'Vehicle Expense Performance' AS Title, 'Actual trip expense excluding road tax vs configured standard' AS Subtitle,
               SUM(ActualExpense - StandardExpense) AS PrimaryValue,
               COUNT(CASE WHEN ActualExpense > StandardExpense AND StandardExpense > 0 THEN 1 END) AS SecondaryValue,
               'Over Std Vehicles' AS SecondaryLabel, 'currency' AS Unit, 'critical' AS Tone, CONVERT(DECIMAL(9, 2), 0) AS TrendPercent, 'vehicle-expense-performance' AS DrilldownType
        FROM #TripBase
        UNION ALL
        SELECT 'Vehicle Performance', 'mileage-performance', 'Mileage Performance', 'Vehicle master mileage vs actual mileage',
               CASE WHEN SUM(FuelLiters) = 0 THEN 0 ELSE SUM(TripKm) / SUM(FuelLiters) END,
               COUNT(CASE WHEN FuelLiters > 0 AND StandardMileage > 0 AND (TripKm / NULLIF(FuelLiters, 0)) < StandardMileage THEN 1 END),
               'Underperforming Vehicles', 'decimal', 'watch', 0, 'mileage-performance'
        FROM #TripBase
        UNION ALL
        SELECT 'Vehicle Performance', 'vehicle-idle-time', 'Vehicle Idle Time', 'Vehicles exceeding allowed idle hours',
               SUM(CASE WHEN CloseDate IS NOT NULL THEN DATEDIFF(HOUR, CloseDate, DATEADD(DAY, 1, @ToDate)) ELSE 0 END),
               COUNT(CASE WHEN CloseDate IS NOT NULL AND DATEDIFF(HOUR, CloseDate, DATEADD(DAY, 1, @ToDate)) > AllowedIdleHours THEN 1 END),
               'Vehicle Count', 'hours', 'watch', 0, 'vehicle-idle-time'
        FROM #TripBase
        UNION ALL
        SELECT 'Vehicle Performance', 'route-expense-performance', 'Route Expense Performance', 'Route expected expense vs actual trip expense',
               SUM(ActualExpense - RouteExpectedExpense),
               COUNT(CASE WHEN ActualExpense > RouteExpectedExpense AND RouteExpectedExpense > 0 THEN 1 END),
               'Routes Over Std', 'currency', 'critical', 0, 'route-expense-performance'
        FROM #TripBase
    ) AS vehicle
    ORDER BY CASE Id WHEN 'vehicle-expense-performance' THEN 1 WHEN 'mileage-performance' THEN 2 WHEN 'vehicle-idle-time' THEN 3 ELSE 4 END;

    SELECT ChartId, Label, Series, Amount, CountValue, SortOrder
    FROM
    (
        SELECT 'revenue-by-payment' AS ChartId, PaymentType AS Label, 'Revenue' AS Series, SUM(Amount) AS Amount, COUNT(*) AS CountValue,
               CASE PaymentType WHEN 'Paid' THEN 1 WHEN 'To-Pay' THEN 2 ELSE 3 END AS SortOrder
        FROM #LrBase
        GROUP BY PaymentType
        UNION ALL
        SELECT 'outstanding-aging', Bucket, 'Receivable', SUM(Amount), COUNT(*), SortOrder
        FROM
        (
            SELECT Amount,
                   CASE WHEN DueDays <= 30 THEN '1-30'
                        WHEN DueDays BETWEEN 31 AND 60 THEN '31-60'
                        WHEN DueDays BETWEEN 61 AND 90 THEN '61-90'
                        ELSE '90+' END AS Bucket,
                   CASE WHEN DueDays <= 30 THEN 2 WHEN DueDays BETWEEN 31 AND 60 THEN 3 WHEN DueDays BETWEEN 61 AND 90 THEN 4 ELSE 5 END AS SortOrder
            FROM #Receivable
        ) AS aging
        GROUP BY Bucket, SortOrder
        UNION ALL
        SELECT 'payable-aging', Bucket, 'Payable', SUM(Amount), COUNT(*), SortOrder
        FROM
        (
            SELECT Amount,
                   CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN '1-30'
                        WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN '31-60'
                        WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN '61-90'
                        ELSE '90+' END AS Bucket,
                   CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN 2
                        WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN 3
                        WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN 4
                        ELSE 5 END AS SortOrder
            FROM #Payable
        ) AS aging
        GROUP BY Bucket, SortOrder
        UNION ALL
        SELECT 'costing', 'Revenue', 'Costing', SUM(Revenue), COUNT(*), 1 FROM #CostBase
        UNION ALL
        SELECT 'costing', 'Cost', 'Costing', SUM(CostAmount), COUNT(*), 2 FROM #CostBase
        UNION ALL
        SELECT 'vehicle-expense', 'Actual', 'Expense', SUM(ActualExpense), COUNT(*), 1 FROM #TripBase
        UNION ALL
        SELECT 'vehicle-expense', 'Standard', 'Expense', SUM(StandardExpense), COUNT(*), 2 FROM #TripBase
    ) AS charts
    ORDER BY ChartId, SortOrder, Label;

    SELECT ListId, RankNo, Name, Amount, CountValue, AuxiliaryAmount, AuxiliaryLabel, Tone, DrilldownType
    FROM
    (
        SELECT TOP (10)
            'overdue-customers' AS ListId,
            ROW_NUMBER() OVER (ORDER BY SUM(Amount) DESC) AS RankNo,
            Customer AS Name,
            SUM(Amount) AS Amount,
            COUNT(*) AS CountValue,
            MAX(DueDays) AS AuxiliaryAmount,
            'Max bill age days' AS AuxiliaryLabel,
            'critical' AS Tone,
            'top-overdue-customers' AS DrilldownType
        FROM #Receivable
        WHERE DueDays > 0
        GROUP BY Customer
        ORDER BY SUM(Amount) DESC
    ) AS overdueCustomers
    UNION ALL
    SELECT ListId, RankNo, Name, Amount, CountValue, AuxiliaryAmount, AuxiliaryLabel, Tone, DrilldownType
    FROM
    (
        SELECT TOP (10)
            'overdue-vendors' AS ListId,
            ROW_NUMBER() OVER (ORDER BY SUM(Amount) DESC) AS RankNo,
            Vendor AS Name,
            SUM(Amount) AS Amount,
            COUNT(*) AS CountValue,
            MAX(OverdueDays) AS AuxiliaryAmount,
            'Max overdue days' AS AuxiliaryLabel,
            'critical' AS Tone,
            'top-overdue-payments' AS DrilldownType
        FROM #Payable
        WHERE OverdueDays > 0
        GROUP BY Vendor
        ORDER BY SUM(Amount) DESC
    ) AS overdueVendors
    UNION ALL
    SELECT ListId, RankNo, Name, Amount, CountValue, AuxiliaryAmount, AuxiliaryLabel, Tone, DrilldownType
    FROM
    (
        SELECT TOP (10)
            'loss-customers' AS ListId,
            ROW_NUMBER() OVER (ORDER BY SUM(CostAmount - Revenue) DESC) AS RankNo,
            Customer AS Name,
            SUM(CostAmount - Revenue) AS Amount,
            COUNT(*) AS CountValue,
            SUM(Revenue) AS AuxiliaryAmount,
            'Revenue' AS AuxiliaryLabel,
            'critical' AS Tone,
            'loss-customers' AS DrilldownType
        FROM #CostBase
        WHERE CostAmount > Revenue
        GROUP BY Customer
        ORDER BY SUM(CostAmount - Revenue) DESC
    ) AS lossCustomers
    UNION ALL
    SELECT ListId, RankNo, Name, Amount, CountValue, AuxiliaryAmount, AuxiliaryLabel, Tone, DrilldownType
    FROM
    (
        SELECT TOP (10)
            'loss-branches' AS ListId,
            ROW_NUMBER() OVER (ORDER BY SUM(CostAmount - Revenue) DESC) AS RankNo,
            BranchName AS Name,
            SUM(CostAmount - Revenue) AS Amount,
            COUNT(*) AS CountValue,
            SUM(Revenue) AS AuxiliaryAmount,
            'Revenue' AS AuxiliaryLabel,
            'critical' AS Tone,
            'loss-branches' AS DrilldownType
        FROM #CostBase
        WHERE CostAmount > Revenue
        GROUP BY BranchName
        ORDER BY SUM(CostAmount - Revenue) DESC
    ) AS lossBranches
    UNION ALL
    SELECT ListId, RankNo, Name, Amount, CountValue, AuxiliaryAmount, AuxiliaryLabel, Tone, DrilldownType
    FROM
    (
        SELECT TOP (10)
            'underperforming-vehicles' AS ListId,
            ROW_NUMBER() OVER (ORDER BY StandardMileage - (TripKm / NULLIF(FuelLiters, 0)) DESC) AS RankNo,
            VehicleNo AS Name,
            ActualExpense - StandardExpense AS Amount,
            1 AS CountValue,
            CASE WHEN FuelLiters = 0 THEN 0 ELSE TripKm / FuelLiters END AS AuxiliaryAmount,
            'Actual mileage' AS AuxiliaryLabel,
            'watch' AS Tone,
            'mileage-performance' AS DrilldownType
        FROM #TripBase
        WHERE FuelLiters > 0
          AND StandardMileage > 0
          AND (TripKm / NULLIF(FuelLiters, 0)) < StandardMileage
        ORDER BY StandardMileage - (TripKm / NULLIF(FuelLiters, 0)) DESC
    ) AS underperformingVehicles;

    SELECT
        Bucket,
        SUM(ReceivableAmount) AS ReceivableAmount,
        SUM(PayableAmount) AS PayableAmount,
        SUM(CustomerCount) AS CustomerCount,
        SUM(VendorCount) AS VendorCount,
        SortOrder
    FROM
    (
        SELECT
            CASE WHEN DueDays <= 30 THEN '1-30'
                 WHEN DueDays BETWEEN 31 AND 60 THEN '31-60'
                 WHEN DueDays BETWEEN 61 AND 90 THEN '61-90'
                 ELSE '90+' END AS Bucket,
            SUM(Amount) AS ReceivableAmount,
            CONVERT(DECIMAL(18, 2), 0) AS PayableAmount,
            COUNT(DISTINCT CustomerRowId) AS CustomerCount,
            0 AS VendorCount,
            CASE WHEN DueDays <= 30 THEN 2 WHEN DueDays BETWEEN 31 AND 60 THEN 3 WHEN DueDays BETWEEN 61 AND 90 THEN 4 ELSE 5 END AS SortOrder
        FROM #Receivable
        GROUP BY CASE WHEN DueDays <= 30 THEN '1-30'
                      WHEN DueDays BETWEEN 31 AND 60 THEN '31-60'
                      WHEN DueDays BETWEEN 61 AND 90 THEN '61-90'
                      ELSE '90+' END,
                 CASE WHEN DueDays <= 30 THEN 2 WHEN DueDays BETWEEN 31 AND 60 THEN 3 WHEN DueDays BETWEEN 61 AND 90 THEN 4 ELSE 5 END
        UNION ALL
        SELECT
            CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN '1-30'
                 WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN '31-60'
                 WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN '61-90'
                 ELSE '90+' END,
            0,
            SUM(Amount),
            0,
            COUNT(DISTINCT LedgerRowId),
            CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN 2
                 WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN 3
                 WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN 4
                 ELSE 5 END
        FROM #Payable
        GROUP BY CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN '1-30'
                      WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN '31-60'
                      WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN '61-90'
                      ELSE '90+' END,
                 CASE WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30 THEN 2
                      WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60 THEN 3
                      WHEN DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90 THEN 4
                      ELSE 5 END
    ) AS aging
    GROUP BY Bucket, SortOrder
    ORDER BY SortOrder;

    SELECT Note
    FROM
    (
        VALUES
            ('Vehicle standard expense uses TBL_VEHICLE_MASTER.vehicle_std_expense_amount when configured, otherwise existing vehicle_std_amnt.'),
            ('Vehicle standard mileage uses TBL_VEHICLE_MASTER.vehicle_std_mileage when configured, otherwise existing milage.'),
            ('Route expense comparison uses the best route configured from the trip branch when an explicit trip-route link is unavailable.')
    ) AS notes(Note);

    SELECT RowId, Code, Name, IsHomeBranch, IsSelectable
    FROM #AuthorizedBranches
    ORDER BY Name;

    SELECT RowId, Code, Name, IsHomeBranch, IsSelectable
    FROM #SelectedBranches
    ORDER BY Name;
END;
GO

IF OBJECT_ID('dbo.lgt_sp_finance_dashboard_getDrilldown', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_finance_dashboard_getDrilldown;
GO

CREATE PROCEDURE dbo.lgt_sp_finance_dashboard_getDrilldown
    @CardType VARCHAR(80),
    @LoginUserId VARCHAR(50) = NULL,
    @LoginBranchRowId INT = NULL,
    @BranchRowIds VARCHAR(MAX) = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Customer VARCHAR(160) = NULL,
    @Vendor VARCHAR(160) = NULL,
    @Vehicle VARCHAR(80) = NULL,
    @Route VARCHAR(160) = NULL,
    @PaymentType VARCHAR(20) = NULL,
    @ReceiptMode VARCHAR(80) = NULL,
    @BillingStatus VARCHAR(80) = NULL,
    @PodStatus VARCHAR(40) = NULL,
    @Search VARCHAR(160) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    SET @ToDate = ISNULL(@ToDate, @Today);
    DECLARE @FinancialYearStart DATE = DATEFROMPARTS(CASE WHEN MONTH(@ToDate) >= 4 THEN YEAR(@ToDate) ELSE YEAR(@ToDate) - 1 END, 4, 1);
    SET @FromDate = ISNULL(@FromDate, @FinancialYearStart);

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @SwapDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @SwapDate;
    END;

    DECLARE @ToDateExclusive DATE = DATEADD(DAY, 1, @ToDate);
    DECLARE @LoginUserRowId INT = TRY_CONVERT(INT, @LoginUserId);
    DECLARE @CGS_rowID INT, @SGS_rowID INT, @IGS_rowID INT, @UGS_rowID INT;
    DECLARE @ControllingBrWiseLR INT = 0;
    DECLARE @ONBOOKING_Row_Id INT, @ONDELIVERYRow_ID INT, @ONPOD_Row_ID INT, @BILL_CLOSED_Row_ID INT, @DELIVERED_Row_ID INT, @nTBB INT;

    IF @LoginUserRowId IS NULL
    BEGIN
        SELECT TOP (1) @LoginUserRowId = u.row_id
        FROM dbo.TBL_USER AS u WITH (NOLOCK)
        WHERE u.login_id = @LoginUserId;
    END;

    SELECT TOP (1) @CGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@CGS';
    SELECT TOP (1) @SGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@SGS';
    SELECT TOP (1) @IGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@IGS';
    SELECT TOP (1) @UGS_rowID = row_id FROM dbo.TBL_CHRG_HEAD WITH (NOLOCK) WHERE chrg_code = '@UGS';
    SELECT @ControllingBrWiseLR = ISNULL(TRY_CONVERT(INT, def_value), 0)
    FROM dbo.tbl_app_config_var WITH (NOLOCK)
    WHERE var_name = 'ControllingBrWiseLR_inCS';

    SELECT @ONBOOKING_Row_Id = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONBOOKING');
    SELECT @ONDELIVERYRow_ID = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONDELIVERY');
    SELECT @ONPOD_Row_ID = dbo.rwf_fn_getAppListElmRowId('BILLINGCRITERIA', 'ONPOD');
    SELECT @BILL_CLOSED_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_BILLING_STATUS', 'BILL_CLOSED');
    SELECT @DELIVERED_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS', 'DELIVERED');
    SELECT @nTBB = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES', 'TBB');

    IF @LoginBranchRowId IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.TBL_BRANCH WITH (NOLOCK) WHERE row_id = @LoginBranchRowId)
    BEGIN
        SELECT TOP (1) @LoginBranchRowId = l.lr_frm2branch
        FROM dbo.TBL_LR_HEAD AS l WITH (NOLOCK)
        INNER JOIN dbo.TBL_BRANCH AS b WITH (NOLOCK) ON b.row_id = l.lr_frm2branch
        WHERE l.creation_dt >= @FromDate
          AND l.creation_dt < @ToDateExclusive
          AND l.lr_frm2branch IS NOT NULL
        GROUP BY l.lr_frm2branch
        ORDER BY COUNT_BIG(*) DESC;

        IF @LoginBranchRowId IS NULL
        BEGIN
            SELECT TOP (1) @LoginBranchRowId = b.row_id
            FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
            ORDER BY b.branch_name;
        END;
    END;

    CREATE TABLE #RequestedBranches (BranchRowId INT NOT NULL PRIMARY KEY);
    IF NULLIF(LTRIM(RTRIM(ISNULL(@BranchRowIds, ''))), '') IS NOT NULL
    BEGIN
        INSERT INTO #RequestedBranches (BranchRowId)
        SELECT DISTINCT TRY_CONVERT(INT, value)
        FROM STRING_SPLIT(@BranchRowIds, ',')
        WHERE TRY_CONVERT(INT, value) IS NOT NULL;
    END;

    CREATE TABLE #SelectedBranches (RowId INT NOT NULL PRIMARY KEY);

    INSERT INTO #SelectedBranches (RowId)
    SELECT b.row_id
    FROM dbo.TBL_BRANCH AS b WITH (NOLOCK)
    INNER JOIN #RequestedBranches AS r ON r.BranchRowId = b.row_id
    WHERE b.row_id = @LoginBranchRowId
       OR EXISTS
       (
           SELECT 1
           FROM dbo.TBL_CONTACT AS c WITH (NOLOCK)
           INNER JOIN dbo.TBL_CNTCT_WRKNG_BRNCH AS wb WITH (NOLOCK) ON wb.wrkng_cntact2contact = c.row_id
           WHERE c.contact_user2user = @LoginUserRowId
             AND wb.wrk_branch2branch = b.row_id
       );

    IF NOT EXISTS (SELECT 1 FROM #SelectedBranches)
    BEGIN
        INSERT INTO #SelectedBranches (RowId)
        SELECT @LoginBranchRowId
        WHERE @LoginBranchRowId IS NOT NULL;
    END;

    CREATE TABLE #SelectedBranchScope
    (
        RowId INT NOT NULL PRIMARY KEY,
        RepBranchRowId INT NULL
    );

    INSERT INTO #SelectedBranchScope (RowId, RepBranchRowId)
    SELECT sb.RowId, ISNULL(b.rep_branch2branch, sb.RowId)
    FROM #SelectedBranches AS sb
    LEFT JOIN dbo.TBL_BRANCH AS b WITH (NOLOCK) ON b.row_id = sb.RowId;

    CREATE TABLE #LrBase
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        LrNo VARCHAR(50) NOT NULL,
        CreatedDate DATETIME2 NULL,
        BranchName VARCHAR(160) NOT NULL,
        FromBranch VARCHAR(160) NOT NULL,
        ToBranch VARCHAR(160) NOT NULL,
        CurrentBranch VARCHAR(160) NOT NULL,
        BillingBranch VARCHAR(160) NOT NULL,
        CustomerRowId INT NULL,
        Customer VARCHAR(160) NOT NULL,
        Consignor VARCHAR(160) NULL,
        Consignee VARCHAR(160) NULL,
        Vendor VARCHAR(160) NULL,
        PaymentType VARCHAR(20) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        BillingStatus VARCHAR(80) NOT NULL,
        OpsStatus VARCHAR(80) NOT NULL,
        IsDelivered BIT NOT NULL,
        PodStatus VARCHAR(40) NOT NULL,
        SubmittedDate DATETIME2 NULL,
        BillRowId INT NULL,
        BillNo VARCHAR(50) NULL,
        BillDate DATETIME2 NULL,
        IsCreditMode BIT NOT NULL,
        ReportingDate DATETIME2 NULL,
        DeliveredDate DATETIME2 NULL,
        FirstGdmDate DATETIME2 NULL,
        OverdueDays INT NOT NULL,
        PendingDays INT NOT NULL,
        VehicleNo VARCHAR(80) NULL,
        TripNo VARCHAR(50) NULL,
        RouteName VARCHAR(160) NULL
    );

    INSERT INTO #LrBase
    (
        LrRowId, LrNo, CreatedDate, BranchName, FromBranch, ToBranch, CurrentBranch, BillingBranch,
        CustomerRowId, Customer, Consignor, Consignee, Vendor,
        PaymentType, Amount, BillingStatus, OpsStatus, IsDelivered, PodStatus, SubmittedDate, BillRowId,
        BillNo, BillDate, IsCreditMode, ReportingDate, DeliveredDate, FirstGdmDate,
        OverdueDays, PendingDays, VehicleNo, TripNo, RouteName
    )
    SELECT
        l.row_id,
        ISNULL(NULLIF(l.lr_id, ''), CONVERT(VARCHAR(50), l.row_id)),
        l.creation_dt,
        ISNULL(NULLIF(br.branch_name, ''), '-'),
        ISNULL(NULLIF(br.branch_name, ''), '-'),
        ISNULL(NULLIF(toBr.branch_name, ''), '-'),
        ISNULL(NULLIF(currentBr.branch_name, ''), '-'),
        ISNULL(NULLIF(billingBr.branch_name, ''), '-'),
        l.lr_billingparty2bc_cust,
        ISNULL(NULLIF(bill.cust_name, ''), '-'),
        ISNULL(NULLIF(cor.cust_name, ''), ''),
        ISNULL(NULLIF(con.cust_name, ''), ''),
        '',
        CASE
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH') OR UPPER(ISNULL(pay.name, '')) = 'PAID' THEN 'Paid'
            WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TO_PAY', 'TOPAY') OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY' THEN 'To-Pay'
            ELSE 'TBB'
        END,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), l.grand_total), 0),
        ISNULL(NULLIF(billStatus.name, ''), 'Pending'),
        ISNULL(NULLIF(ops.name, ''), ISNULL(NULLIF(ops.elm_ref, ''), 'Pending')),
        CONVERT(BIT, CASE WHEN UPPER(ISNULL(ops.elm_ref, '')) = 'DELIVERED' THEN 1 ELSE 0 END),
        CASE WHEN ISNULL(l.is_pod_upload, 0) = 1 OR ISNULL(l.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END,
        billInfo.SubmittedDate,
        billInfo.BillRowId,
        billInfo.BillNo,
        billInfo.BillDate,
        ISNULL(billInfo.IsCreditMode, 0),
        l.reporting_date,
        delivered.DeliveredDate,
        firstGdm.FirstGdmDate,
        CASE
            WHEN billInfo.BillDate IS NULL THEN 0
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(bill.credit_period, 0), CAST(billInfo.BillDate AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(bill.credit_period, 0), CAST(billInfo.BillDate AS DATE)), @ToDate)
            ELSE 0
        END,
        DATEDIFF(DAY, CAST(l.creation_dt AS DATE), @ToDate),
        gdm.VehicleNo,
        gdm.TripNo,
        gdm.RouteName
    FROM dbo.TBL_LR_HEAD AS l WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = l.lr_frm2branch
    LEFT JOIN dbo.TBL_BRANCH AS br WITH (NOLOCK) ON br.row_id = l.lr_frm2branch
    LEFT JOIN dbo.TBL_BRANCH AS toBr WITH (NOLOCK) ON toBr.row_id = l.lr_to2branch
    LEFT JOIN dbo.TBL_BRANCH AS currentBr WITH (NOLOCK) ON currentBr.row_id = l.lr_current_br2site
    LEFT JOIN dbo.TBL_BUS_CUST AS bill WITH (NOLOCK) ON bill.row_id = l.lr_billingparty2bc_cust
    LEFT JOIN dbo.TBL_BRANCH AS billingBr WITH (NOLOCK) ON billingBr.row_id = bill.billing_station2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = l.lr_cor2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = l.lr_con2bc_cust
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = l.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS billStatus WITH (NOLOCK) ON billStatus.row_id = l.lr_billing_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = l.lr_ops_status2app_elm
    OUTER APPLY
    (
        SELECT TOP (1)
            ch.row_id AS BillRowId,
            ISNULL(NULLIF(ch.challen_id, ''), CONVERT(VARCHAR(50), ch.row_id)) AS BillNo,
            ch.create_dt AS BillDate,
            bs.[date] AS SubmittedDate,
            CONVERT(BIT, CASE
                WHEN ISNULL(ch.chal_sale_sub_type, '') = 'CS'
                 AND (UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT' OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT')
                    THEN 1
                ELSE 0
            END) AS IsCreditMode
        FROM dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
        INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
            ON ch.row_id = lc.lr_chrg_challan2challen
        LEFT JOIN dbo.TBL_BILL_SUBM_REMARKS AS sub WITH (NOLOCK)
            ON sub.bill_sum_rem2challen = ch.row_id
        LEFT JOIN dbo.TBL_BILL_SUBMISSION AS bs WITH (NOLOCK)
            ON bs.row_id = sub.bill_sum_rem2bill_submission
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK)
            ON receiptMode.row_id = ch.receiptmode2AppElm
        WHERE lc.lr_chrg_item2lr_head = l.row_id
        ORDER BY ch.create_dt DESC, ch.row_id DESC
    ) AS billInfo
    OUTER APPLY
    (
        SELECT MIN(trk.createDate) AS DeliveredDate
        FROM dbo.tbl_lr_tracking AS trk WITH (NOLOCK)
        WHERE trk.lr_id2lr_head = l.row_id
          AND trk.status2app_elm = @DELIVERED_Row_ID
    ) AS delivered
    OUTER APPLY
    (
        SELECT MIN(gh.create_date) AS FirstGdmDate
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK)
            ON gh.row_id = gd.gdm_det2gdm_head
        WHERE gd.lr_dispatched2lr_head = l.row_id
    ) AS firstGdm
    OUTER APPLY
    (
        SELECT TOP (1)
            gh.vehile_no AS VehicleNo,
            gh.gdm_id AS TripNo,
            rm.route_name AS RouteName
        FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
        INNER JOIN dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK) ON gh.row_id = gd.gdm_det2gdm_head
        LEFT JOIN dbo.TBL_ROUTE_MASTER AS rm WITH (NOLOCK)
            ON rm.frombr2site = gh.gdm_from_br2branch
           AND rm.tobr2site = gh.gdm_to_br2branch
        WHERE gd.lr_dispatched2lr_head = l.row_id
        ORDER BY gh.create_date DESC
    ) AS gdm
    WHERE l.creation_dt >= @FromDate
      AND l.creation_dt < @ToDateExclusive
      AND (@Customer IS NULL OR @Customer = '' OR bill.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR
           CASE
               WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('PAID', 'PAID_CASH') OR UPPER(ISNULL(pay.name, '')) = 'PAID' THEN 'Paid'
               WHEN UPPER(ISNULL(pay.elm_ref, pay.name)) IN ('TO_PAY', 'TOPAY') OR REPLACE(UPPER(ISNULL(pay.name, '')), ' ', '') = 'TOPAY' THEN 'To-Pay'
               ELSE 'TBB'
           END = @PaymentType)
      AND (@BillingStatus IS NULL OR @BillingStatus = '' OR ISNULL(billStatus.name, 'Pending') = @BillingStatus)
      AND (@PodStatus IS NULL OR @PodStatus = '' OR CASE WHEN ISNULL(l.is_pod_upload, 0) = 1 OR ISNULL(l.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END = @PodStatus)
      AND (@Vehicle IS NULL OR @Vehicle = '' OR gdm.VehicleNo LIKE '%' + @Vehicle + '%')
      AND (@Route IS NULL OR @Route = '' OR gdm.RouteName LIKE '%' + @Route + '%')
      AND (@Search IS NULL OR @Search = '' OR l.lr_id LIKE '%' + @Search + '%' OR bill.cust_name LIKE '%' + @Search + '%' OR br.branch_name LIKE '%' + @Search + '%' OR billInfo.BillNo LIKE '%' + @Search + '%' OR gdm.TripNo LIKE '%' + @Search + '%');

    CREATE TABLE #BillLrs
    (
        LrRowId INT NOT NULL,
        BillRowId INT NOT NULL,
        BillNo VARCHAR(50) NOT NULL,
        BillDate DATETIME2 NULL,
        SubmittedDate DATETIME2 NULL,
        IsSubmitted BIT NOT NULL,
        IsCreditMode BIT NOT NULL,
        PRIMARY KEY (LrRowId, BillRowId)
    );

    INSERT INTO #BillLrs (LrRowId, BillRowId, BillNo, BillDate, SubmittedDate, IsSubmitted, IsCreditMode)
    SELECT DISTINCT
        l.LrRowId,
        ch.row_id,
        ISNULL(NULLIF(ch.challen_id, ''), CONVERT(VARCHAR(50), ch.row_id)),
        ch.create_dt,
        bs.[date],
        CONVERT(BIT, CASE WHEN sub.row_id IS NULL AND ISNULL(ch.isSubmitted, 0) = 0 THEN 0 ELSE 1 END),
        CONVERT(BIT, CASE
            WHEN ISNULL(ch.chal_sale_sub_type, '') = 'CS'
             AND (UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT' OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT')
                THEN 1
            ELSE 0
        END)
    FROM #LrBase AS l
    INNER JOIN dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
        ON lc.lr_chrg_item2lr_head = l.LrRowId
    INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
        ON ch.row_id = lc.lr_chrg_challan2challen
    LEFT JOIN dbo.TBL_BILL_SUBM_REMARKS AS sub WITH (NOLOCK)
        ON sub.bill_sum_rem2challen = ch.row_id
    LEFT JOIN dbo.TBL_BILL_SUBMISSION AS bs WITH (NOLOCK)
        ON bs.row_id = sub.bill_sum_rem2bill_submission
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK)
        ON receiptMode.row_id = ch.receiptmode2AppElm;

    CREATE TABLE #PendingBillingLrs
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        Amount DECIMAL(18, 2) NOT NULL
    );

    INSERT INTO #PendingBillingLrs (LrRowId, Amount)
    SELECT DISTINCT
        a.row_id,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), a.grand_total), 0)
    FROM dbo.TBL_LR_HEAD AS a WITH (NOLOCK)
    LEFT JOIN dbo.TBL_BUS_CUST AS c WITH (NOLOCK) ON a.lr_billingparty2bc_cust = c.row_id
    LEFT JOIN dbo.TBL_BUS_CUST AS e WITH (NOLOCK) ON a.lr_con2bc_cust = e.row_id
    LEFT JOIN dbo.TBL_BUS_CUST AS f WITH (NOLOCK) ON a.lr_cor2bc_cust = f.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = a.lr_payment_type2app_elm
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = a.lr_frm2branch
    WHERE a.creation_dt >= @FromDate
      AND a.creation_dt < @ToDateExclusive
      AND UPPER(ISNULL(pay.elm_ref, '')) = 'TBB'
      AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_LR_CHARGES AS billedLc WITH (NOLOCK)
          WHERE billedLc.lr_chrg_item2lr_head = a.row_id
            AND ISNULL(billedLc.lr_chrg_challan2challen, 0) > 0
      )
      AND (@Customer IS NULL OR @Customer = '' OR c.cust_name LIKE '%' + @Customer + '%' OR f.cust_name LIKE '%' + @Customer + '%' OR e.cust_name LIKE '%' + @Customer + '%')
      AND (@PodStatus IS NULL OR @PodStatus = '' OR CASE WHEN ISNULL(a.is_pod_upload, 0) = 1 OR ISNULL(a.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END = @PodStatus)
      AND
      (
          @Search IS NULL OR @Search = ''
          OR a.lr_id LIKE '%' + @Search + '%'
          OR c.cust_name LIKE '%' + @Search + '%'
          OR f.cust_name LIKE '%' + @Search + '%'
          OR e.cust_name LIKE '%' + @Search + '%'
      );

    CREATE TABLE #Receivable
    (
        LrRowId INT NOT NULL,
        BillRowId INT NULL,
        BillNo VARCHAR(50) NULL,
        CustomerRowId INT NULL,
        Customer VARCHAR(160) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        PaymentType VARCHAR(20) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        BillDate DATETIME2 NULL,
        DueDate DATE NULL,
        OverdueDays INT NOT NULL,
        IsCreditMode BIT NOT NULL,
        ReceiptMode VARCHAR(80) NOT NULL,
        ChallanType VARCHAR(80) NOT NULL,
        TotalAmount DECIMAL(18, 2) NOT NULL,
        ReceivedAmount DECIMAL(18, 2) NOT NULL,
        SuperBillingPartyRowId INT NULL,
        SuperBillingParty VARCHAR(160) NOT NULL,
        CaseId VARCHAR(80) NOT NULL,
        CaseCreateDate DATETIME2 NULL,
        CreditPeriod INT NOT NULL,
        RecoveryBranchRowId INT NULL,
        RecoveryBranchName VARCHAR(160) NOT NULL,
        ChallanCount INT NOT NULL,
        Reserv2 VARCHAR(80) NOT NULL,
        DueDays INT NOT NULL,
        BillSubmissionDate DATETIME2 NULL,
        BillSubmissionNo VARCHAR(80) NULL
    );

    SELECT TOP (0) *
    INTO #PendingFinalApproval
    FROM #Receivable;

    INSERT INTO #Receivable
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'CR Bill',
        CONVERT(DECIMAL(18, 2), ISNULL(s.total_amount, 0) - ISNULL(received.RecevedAmt, 0)),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate)
            ELSE 0
        END,
        0,
        'CR Bill',
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(s.total_amount, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(received.RecevedAmt, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        ISNULL(caseInfo.CaseId, ''),
        caseInfo.CreateDate,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        ISNULL(s.reserv2, ''),
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    INNER JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN
    (
        SELECT docs.foc_row_id, cases.CaseId, cases.CreateDate, cases.Description
        FROM dbo.tbl_impacted_docs AS docs WITH (NOLOCK)
        LEFT JOIN dbo.cases AS cases WITH (NOLOCK)
            ON cases.CaseId = docs.impacteddoc2case
           AND docs.foc_obj_id = 122
        WHERE cases.statusid NOT IN (5, 7)
    ) AS caseInfo ON caseInfo.foc_row_id = s.row_id AND caseInfo.Description LIKE 'Bill Amount%'
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    LEFT JOIN
    (
        SELECT bill_chal2challan, SUM(RecevedAmt) AS RecevedAmt
        FROM
        (
            SELECT det.bill_chal2challan,
                   SUM(ISNULL(det.amount, 0)) - SUM(ISNULL(det.excess_amt, 0)) AS RecevedAmt
            FROM dbo.TBL_BILL_CHALLANS_DET AS det WITH (NOLOCK)
            GROUP BY det.bill_chal2challan
            UNION ALL
            SELECT ch.row_id AS bill_chal2challan, SUM(ref.amount) AS RecevedAmt
            FROM dbo.TBL_REFERENCE AS ref WITH (NOLOCK)
            INNER JOIN dbo.TBL_VOUCHER_DETAIL AS vd WITH (NOLOCK) ON vd.row_id = ref.ref_vch_no2voucherdetail
            INNER JOIN dbo.TBL_VMASTER AS vm WITH (NOLOCK) ON vm.row_id = vd.voucherdetail2vmaster
            INNER JOIN dbo.TBL_VOUCHERTYPE AS vt WITH (NOLOCK) ON vt.row_id = vm.vmaster2vouchertype
            INNER JOIN dbo.TBL_CHALLEN_HEAD AS ch WITH (NOLOCK) ON ch.challen_id = ref.referenceid
            WHERE ch.chal_sale_sub_type = 'CR'
              AND ISNULL(vm._f_obj_id, 0) = 0
            GROUP BY ch.row_id
        ) AS allReceived
        GROUP BY bill_chal2challan
    ) AS received ON received.bill_chal2challan = s.row_id
    WHERE (ISNULL(s.total_amount, 0) - ISNULL(received.RecevedAmt, 0)) <> 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND s.chal_sale_sub_type = 'CR'
      AND s.chal_note <> 'Cancel Bill'
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR @PaymentType = 'CR Bill')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR s.reserv2 LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    INSERT INTO #Receivable
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'Credit Sales',
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0)) - ISNULL(s.Total_Received_Amount, 0)),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)), @ToDate)
            ELSE 0
        END,
        1,
        'Credit',
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        CONVERT(DECIMAL(18, 2), ISNULL(s.Total_Received_Amount, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        '',
        NULL,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        '',
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD_SALES AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    LEFT JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK) ON receiptMode.row_id = s.receiptmode2AppElm
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    WHERE ISNULL(s.isFinal, 0) = 1
      AND ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0)) - ISNULL(s.Total_Received_Amount, 0) > 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND ISNULL(s.chal_sale_sub_type, '') = 'CS'
      AND (UPPER(ISNULL(receiptMode.elm_ref, receiptMode.name)) = 'CREDIT' OR UPPER(ISNULL(receiptMode.name, '')) = 'CREDIT')
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND (@PaymentType IS NULL OR @PaymentType = '' OR @PaymentType = 'Credit Sales')
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    INSERT INTO #PendingFinalApproval
    (
        LrRowId, BillRowId, BillNo, CustomerRowId, Customer, BranchName,
        PaymentType, Amount, BillDate, DueDate, OverdueDays, IsCreditMode,
        ReceiptMode, ChallanType, TotalAmount, ReceivedAmount, SuperBillingPartyRowId, SuperBillingParty,
        CaseId, CaseCreateDate, CreditPeriod, RecoveryBranchRowId, RecoveryBranchName, ChallanCount, Reserv2, DueDays,
        BillSubmissionDate, BillSubmissionNo
    )
    SELECT
        s.row_id,
        s.row_id,
        s.challen_id,
        s.chal_for2bus_cust,
        ISNULL(NULLIF(cust.cust_name, ''), '-'),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        'Pending Final',
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        s.create_dt,
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, cust.credit_period), 0), CAST(s.create_dt AS DATE)),
        0,
        0,
        ISNULL(NULLIF(receiptMode.elm_ref, ''), ISNULL(NULLIF(receiptMode.name, ''), '-')),
        ISNULL(NULLIF(chalType.elm_ref, ''), ISNULL(NULLIF(chalType.name, ''), '-')),
        CONVERT(DECIMAL(18, 2), ISNULL(NULLIF(s.grand_Total, 0), ISNULL(s.total_amount, 0))),
        CONVERT(DECIMAL(18, 2), ISNULL(s.Total_Received_Amount, 0)),
        cust.sbillingparty2bus_cust,
        ISNULL(NULLIF(superCust.cust_name, ''), '-'),
        '',
        NULL,
        ISNULL(TRY_CONVERT(INT, cust.credit_period), 0),
        cust.bc_recoverybranch2branch,
        ISNULL(NULLIF(recoveryBranch.branch_name, ''), '-'),
        0,
        '',
        DATEDIFF(DAY, CAST(s.create_dt AS DATE), @ToDate),
        submission.[date],
        submission.submissionid
    FROM dbo.TBL_CHALLEN_HEAD_SALES AS s WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = s.chal_createdby2branch
    LEFT JOIN dbo.TBL_BUS_CUST AS cust WITH (NOLOCK) ON cust.row_id = s.chal_for2bus_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS superCust WITH (NOLOCK) ON superCust.row_id = cust.sbillingparty2bus_cust
    LEFT JOIN dbo.TBL_BRANCH AS recoveryBranch WITH (NOLOCK) ON recoveryBranch.row_id = cust.bc_recoverybranch2branch
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS chalType WITH (NOLOCK) ON chalType.row_id = s.chal_type2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS receiptMode WITH (NOLOCK) ON receiptMode.row_id = s.receiptmode2AppElm
    LEFT JOIN
    (
        SELECT ChallanRowId, [date], submissionid
        FROM
        (
            SELECT remark.bill_sum_rem2challen AS ChallanRowId,
                   submission.[date],
                   submission.submissionid,
                   ROW_NUMBER() OVER (PARTITION BY remark.bill_sum_rem2challen ORDER BY remark.row_id DESC) AS RowNum
            FROM dbo.TBL_BILL_SUBM_REMARKS AS remark WITH (NOLOCK)
            INNER JOIN dbo.TBL_BILL_SUBMISSION AS submission WITH (NOLOCK)
                ON submission.row_id = remark.bill_sum_rem2bill_submission
        ) AS ranked
        WHERE RowNum = 1
    ) AS submission ON submission.ChallanRowId = s.row_id
    WHERE ISNULL(s.isFinal, 0) = 0
      AND s.create_dt >= @FromDate
      AND s.create_dt < @ToDateExclusive
      AND (@Customer IS NULL OR @Customer = '' OR cust.cust_name LIKE '%' + @Customer + '%' OR superCust.cust_name LIKE '%' + @Customer + '%')
      AND (@ReceiptMode IS NULL OR @ReceiptMode = '' OR ISNULL(NULLIF(receiptMode.elm_ref, ''), ISNULL(NULLIF(receiptMode.name, ''), '-')) = @ReceiptMode)
      AND
      (
          @Search IS NULL OR @Search = ''
          OR s.challen_id LIKE '%' + @Search + '%'
          OR cust.cust_name LIKE '%' + @Search + '%'
          OR superCust.cust_name LIKE '%' + @Search + '%'
      );

    CREATE TABLE #Payable
    (
        Code INT NOT NULL,
        ReferenceId VARCHAR(80) NOT NULL,
        Vendor VARCHAR(160) NOT NULL,
        LedgerRowId INT NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        ReferenceAmount DECIMAL(18, 2) NOT NULL,
        PaidAmount DECIMAL(18, 2) NOT NULL,
        RefDate DATE NULL,
        DueDate DATE NULL,
        OverdueDays INT NOT NULL,
        VoucherId INT NULL,
        VoucherNo VARCHAR(80) NULL,
        AmountTypeRowId INT NULL,
        AmountType VARCHAR(80) NULL,
        PartyRowId INT NULL,
        ParentReferenceRowId INT NULL,
        ChalType VARCHAR(80) NULL,
        DocType VARCHAR(160) NULL,
        PartyType VARCHAR(160) NULL
    );

    INSERT INTO #Payable
    (
        Code, ReferenceId, Vendor, LedgerRowId, BranchName, Amount, ReferenceAmount,
        PaidAmount, RefDate, DueDate, OverdueDays, VoucherId, VoucherNo,
        AmountTypeRowId, AmountType, PartyRowId, ParentReferenceRowId,
        ChalType, DocType, PartyType
    )
    SELECT
        ref.row_id,
        ref.referenceid,
        ISNULL(NULLIF(vendor.cust_name, ''), '-'),
        ISNULL(ref.party2Buscust, 0),
        ISNULL(NULLIF(branch.branch_name, ''), '-'),
        CONVERT(DECIMAL(18, 2), ISNULL(ref.amount, 0) - ISNULL(paid.TotalDebit, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(ref.amount, 0)),
        CONVERT(DECIMAL(18, 2), ISNULL(paid.TotalDebit, 0)),
        CAST(ref.referencedate AS DATE),
        DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)),
        CASE
            WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)), @ToDate) > 0
                THEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(TRY_CONVERT(INT, vendor.credit_period), 0), CAST(ref.referencedate AS DATE)), @ToDate)
            ELSE 0
        END,
        vm.row_id,
        vm.series_id,
        ref.amt_type2app_elm,
        amt.elm_ref,
        ref.party2Buscust,
        ref.parent_ref2Reference,
        refType.elm_ref,
        obj.name,
        partyType.name
    FROM dbo.TBL_REFERENCE AS ref WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = ref.ref_branch2branch
    LEFT JOIN
    (
        SELECT referenceid, SUM(amount) AS TotalDebit
        FROM dbo.TBL_REFERENCE WITH (NOLOCK)
        WHERE ref_type2app_elm = 268435683
        GROUP BY referenceid
    ) AS paid ON paid.referenceid = ref.referenceid
    LEFT JOIN dbo.TBL_BRANCH AS branch WITH (NOLOCK) ON branch.row_id = ref.ref_branch2branch
    INNER JOIN dbo.TBL_BUS_CUST AS vendor WITH (NOLOCK) ON ref.party2Buscust = vendor.row_id
    INNER JOIN dbo.TBL_APP_LIST_ELM AS partyType WITH (NOLOCK) ON vendor.bc_type2app_elm = partyType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS refType WITH (NOLOCK) ON ref.ref_type2app_elm = refType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS amt WITH (NOLOCK) ON ref.amt_type2app_elm = amt.row_id
    LEFT JOIN dbo.TBL_VOUCHER_DETAIL AS vd WITH (NOLOCK) ON ref.ref_vch_no2voucherdetail = vd.row_id
    LEFT JOIN dbo.TBL_VMASTER AS vm WITH (NOLOCK) ON vm.row_id = vd.voucherdetail2vmaster
    LEFT JOIN dbo.tbl_nms AS obj WITH (NOLOCK) ON obj.tbl_id = vm._f_obj_id
    WHERE ref.ref_type2app_elm = 268435682
      AND (ISNULL(ref.amount, 0) - ISNULL(paid.TotalDebit, 0)) > 0
      AND ISNULL(ref.referenceid, '') <> ''
      AND (@Vendor IS NULL OR @Vendor = '' OR vendor.cust_name LIKE '%' + @Vendor + '%')
      AND (@Search IS NULL OR @Search = '' OR ref.referenceid LIKE '%' + @Search + '%' OR vendor.cust_name LIKE '%' + @Search + '%' OR vm.series_id LIKE '%' + @Search + '%');

    CREATE TABLE #CostBase
    (
        LrRowId INT NOT NULL PRIMARY KEY,
        Customer VARCHAR(160) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        Revenue DECIMAL(18, 2) NOT NULL,
        CostAmount DECIMAL(18, 2) NOT NULL,
        Weight DECIMAL(18, 3) NOT NULL,
        Articles INT NOT NULL
    );

    INSERT INTO #CostBase (LrRowId, Customer, BranchName, Revenue, CostAmount, Weight, Articles)
    SELECT
        l.LrRowId,
        l.Customer,
        l.BranchName,
        l.Amount,
        CONVERT(DECIMAL(18, 2), ISNULL(SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), cost.amount), 0)), 0)),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), lr.lr_total_weight), 0),
        CONVERT(INT, ISNULL(lr.lr_total_qty, 0))
    FROM #LrBase AS l
    INNER JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        ON lr.row_id = l.LrRowId
    LEFT JOIN dbo.TBL_LR_COSTING AS cost WITH (NOLOCK)
        ON cost.lr_cost2lr_head = l.LrRowId
    GROUP BY l.LrRowId, l.Customer, l.BranchName, l.Amount, lr.lr_total_weight, lr.lr_total_qty;

    CREATE TABLE #TripBase
    (
        TripRowId INT NOT NULL PRIMARY KEY,
        TripNo VARCHAR(50) NOT NULL,
        BranchName VARCHAR(160) NOT NULL,
        VehicleNo VARCHAR(80) NOT NULL,
        TripDate DATETIME NULL,
        CloseDate DATETIME NULL,
        ActualExpense DECIMAL(18, 2) NOT NULL,
        StandardExpense DECIMAL(18, 2) NOT NULL,
        FuelLiters DECIMAL(18, 3) NOT NULL,
        TripKm DECIMAL(18, 3) NOT NULL,
        StandardMileage DECIMAL(18, 2) NOT NULL,
        AllowedIdleHours DECIMAL(9, 2) NOT NULL,
        RouteName VARCHAR(160) NOT NULL,
        RouteExpectedExpense DECIMAL(18, 2) NOT NULL
    );

    INSERT INTO #TripBase
    SELECT
        t.row_id,
        ISNULL(NULLIF(t.tripid, ''), CONVERT(VARCHAR(50), t.row_id)),
        ISNULL(NULLIF(br.branch_name, ''), '-'),
        COALESCE(NULLIF(vm.rto_no, ''), '-'),
        t.tripdate,
        tc.closing_dt,
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), exp.ActualExpense), 0),
        COALESCE(TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_expense_amount), TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_amnt), 0),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), fuel.FuelLiters), 0),
        ISNULL(TRY_CONVERT(DECIMAL(18, 3), km.TripKm), 0),
        COALESCE(TRY_CONVERT(DECIMAL(18, 2), vm.vehicle_std_mileage), TRY_CONVERT(DECIMAL(18, 2), vm.milage), 0),
        ISNULL(TRY_CONVERT(DECIMAL(9, 2), vm.vehicle_allowed_idle_hours_per_day), 24),
        ISNULL(NULLIF(route.route_name, ''), '-'),
        ISNULL(TRY_CONVERT(DECIMAL(18, 2), route.ExpectedExpense), 0)
    FROM dbo.TBL_TRIP_HEAD AS t WITH (NOLOCK)
    INNER JOIN #SelectedBranches AS sb ON sb.RowId = t.trip_create2branch
    LEFT JOIN dbo.TBL_BRANCH AS br WITH (NOLOCK) ON br.row_id = t.trip_create2branch
    OUTER APPLY
    (
        SELECT TOP (1) closing.trip_vehicle2vehicle, closing.closing_dt
        FROM dbo.TBL_TRIP_CLOSING AS closing WITH (NOLOCK)
        WHERE closing.trip_vehicle2vehicle = t.trip_vehicle2vehicle
        ORDER BY closing.closing_dt DESC, closing.row_id DESC
    ) AS tc
    LEFT JOIN dbo.TBL_VEHICLE_MASTER AS vm WITH (NOLOCK) ON vm.row_id = ISNULL(t.trip_vehicle2vehicle, tc.trip_vehicle2vehicle)
    OUTER APPLY
    (
        SELECT COALESCE(SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), ch.amount), 0)), TRY_CONVERT(DECIMAL(18, 2), t.total_expenses), 0) AS ActualExpense
        FROM dbo.TBL_TRIP_CHARGES AS ch WITH (NOLOCK)
        WHERE ch.trip_chrg_item2trip_head = t.row_id
    ) AS exp
    OUTER APPLY
    (
        SELECT CONVERT(DECIMAL(18, 3), 0) AS FuelLiters,
               CONVERT(DECIMAL(18, 3), 0) AS OdoKm
    ) AS fuel
    OUTER APPLY
    (
        SELECT fuel.OdoKm AS TripKm
    ) AS km
    OUTER APPLY
    (
        SELECT TOP (1) rm.route_name,
               CONVERT(DECIMAL(18, 2), 0) AS ExpectedExpense
        FROM dbo.TBL_ROUTE_MASTER AS rm WITH (NOLOCK)
        WHERE rm.frombr2site = t.trip_create2branch
          AND (@Route IS NULL OR @Route = '' OR rm.route_name LIKE '%' + @Route + '%')
        GROUP BY rm.route_name
        ORDER BY rm.route_name
    ) AS route
    WHERE t.tripdate >= @FromDate
      AND t.tripdate < @ToDateExclusive
      AND (@Vehicle IS NULL OR @Vehicle = '' OR vm.rto_no LIKE '%' + @Vehicle + '%')
      AND (@Search IS NULL OR @Search = '' OR t.tripid LIKE '%' + @Search + '%' OR vm.rto_no LIKE '%' + @Search + '%');

    IF @CardType IN ('total-payable', 'top-overdue-payments', 'payable-30', 'payable-60', 'payable-90', 'payable-90-plus')
    BEGIN
        SELECT
            Code AS RowId,
            'Payable' AS EntityType,
            '' AS LrNo,
            ReferenceId AS BillNo,
            '' AS TripNo,
            '' AS Customer,
            Vendor,
            BranchName AS Branch,
            Amount,
            CASE WHEN OverdueDays > 0 THEN 'Overdue' ELSE 'Pending' END AS Status,
            DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) AS PendingDays,
            OverdueDays,
            CAST(RefDate AS DATETIME2) AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            ISNULL(AmountType, '') AS PaymentType,
            ISNULL(ChalType, '') AS BillingStatus,
            Code,
            ReferenceId AS Referenceid,
            ReferenceAmount,
            PaidAmount AS PaydAmount,
            Amount AS Balance,
            CAST(RefDate AS DATETIME2) AS referencedate,
            VoucherId,
            VoucherNo,
            BranchName AS Chal_createdby_branch_BRANCH_NAME,
            AmountTypeRowId AS amt_type2app_elm,
            AmountType,
            PartyRowId AS party2Buscust,
            ParentReferenceRowId AS parent_ref2Reference,
            ChalType,
            DocType,
            PartyType
        FROM #Payable
        WHERE @CardType = 'total-payable'
           OR (@CardType = 'top-overdue-payments' AND OverdueDays > 0)
           OR (@CardType = 'payable-30' AND DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) <= 30)
           OR (@CardType = 'payable-60' AND DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 31 AND 60)
           OR (@CardType = 'payable-90' AND DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) BETWEEN 61 AND 90)
           OR (@CardType = 'payable-90-plus' AND DATEDIFF(DAY, ISNULL(RefDate, @FromDate), @ToDate) > 90)
        ORDER BY RefDate DESC, ReferenceId;

        RETURN;
    END;

    IF @CardType IN ('total-outstanding', 'top-overdue-customers', 'receivable-30', 'receivable-60', 'receivable-90', 'receivable-90-plus', 'pending-final-approval')
    BEGIN
        SELECT
            r.BillRowId AS RowId,
            'Challan' AS EntityType,
            '' AS LrNo,
            r.BranchName AS FromBranch,
            '' AS ToBranch,
            r.BranchName AS CurrentBranch,
            r.BranchName AS BillingBranch,
            '' AS Consignor,
            '' AS Consignee,
            ISNULL(r.BillNo, '') AS BillNo,
            '' AS TripNo,
            r.Customer,
            '' AS Vendor,
            r.BranchName AS Branch,
            r.Amount,
            CASE WHEN r.OverdueDays > 0 THEN 'Overdue' ELSE 'Pending' END AS Status,
            DATEDIFF(DAY, CAST(ISNULL(r.BillDate, @FromDate) AS DATE), @ToDate) AS PendingDays,
            r.OverdueDays,
            r.BillDate AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            r.PaymentType,
            'Pending Receipt' AS BillingStatus,
            r.ReceiptMode,
            r.ChallanType,
            r.TotalAmount,
            r.Amount AS BalanceAmount,
            r.ReceivedAmount,
            r.SuperBillingPartyRowId,
            CASE WHEN r.SuperBillingParty = '-' THEN '' ELSE r.SuperBillingParty END AS SuperBillingParty,
            r.BillRowId AS row_id,
            r.BillDate AS Create_dt,
            r.TotalAmount AS total_amount,
            r.Amount AS balance_amount,
            r.ReceivedAmount AS RecevedAmt,
            r.CustomerRowId AS chal_for2bus_cust,
            ISNULL(r.SuperBillingPartyRowId, 0) AS superbillParty_rowid,
            CASE WHEN r.SuperBillingParty = '-' THEN '' ELSE r.SuperBillingParty END AS superbillParty_Text,
            r.BranchName AS Chal_createdby_branch_BRANCH_NAME,
            r.ChallanType AS ChalType,
            r.CaseId,
            r.CaseCreateDate,
            r.CreditPeriod AS credit_period,
            r.ChallanCount AS Challan_Count,
            r.Reserv2 AS reserv2,
            r.RecoveryBranchRowId AS bc_recoverybranch2branch,
            r.RecoveryBranchName AS district_name,
            r.DueDays AS dueday,
            r.TotalAmount AS total_Sum,
            r.BillSubmissionDate,
            r.BillSubmissionNo
        FROM
        (
            SELECT * FROM #Receivable WHERE @CardType <> 'pending-final-approval'
            UNION ALL
            SELECT * FROM #PendingFinalApproval WHERE @CardType = 'pending-final-approval'
        ) AS r
        WHERE @CardType = 'total-outstanding'
           OR @CardType = 'pending-final-approval'
           OR (@CardType = 'top-overdue-customers' AND r.OverdueDays > 0)
           OR (@CardType = 'receivable-30' AND r.DueDays <= 30)
           OR (@CardType = 'receivable-60' AND r.DueDays > 30 AND r.DueDays <= 60)
           OR (@CardType = 'receivable-90' AND r.DueDays > 60 AND r.DueDays <= 90)
           OR (@CardType = 'receivable-90-plus' AND r.DueDays > 90)
        ORDER BY r.BillDate DESC, r.BillNo;

        RETURN;
    END;

    IF @CardType IN ('credit-outstanding', 'cash-bank-outstanding', 'other-receipt-outstanding')
    BEGIN
        SELECT
            r.BillRowId AS RowId,
            'Challan' AS EntityType,
            '' AS LrNo,
            r.BranchName AS FromBranch,
            '' AS ToBranch,
            r.BranchName AS CurrentBranch,
            r.BranchName AS BillingBranch,
            '' AS Consignor,
            '' AS Consignee,
            ISNULL(r.BillNo, '') AS BillNo,
            '' AS TripNo,
            r.Customer,
            '' AS Vendor,
            r.BranchName AS Branch,
            r.Amount,
            CASE WHEN r.OverdueDays > 0 THEN 'Overdue' ELSE 'Pending' END AS Status,
            DATEDIFF(DAY, CAST(ISNULL(r.BillDate, @FromDate) AS DATE), @ToDate) AS PendingDays,
            r.OverdueDays,
            r.BillDate AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            r.PaymentType,
            'Pending Receipt' AS BillingStatus,
            r.ReceiptMode,
            r.ChallanType,
            r.TotalAmount,
            r.Amount AS BalanceAmount,
            r.ReceivedAmount,
            r.SuperBillingPartyRowId,
            CASE WHEN r.SuperBillingParty = '-' THEN '' ELSE r.SuperBillingParty END AS SuperBillingParty,
            r.BillRowId AS row_id,
            r.BillDate AS Create_dt,
            r.TotalAmount AS total_amount,
            r.Amount AS balance_amount,
            r.ReceivedAmount AS RecevedAmt,
            r.CustomerRowId AS chal_for2bus_cust,
            ISNULL(r.SuperBillingPartyRowId, 0) AS superbillParty_rowid,
            CASE WHEN r.SuperBillingParty = '-' THEN '' ELSE r.SuperBillingParty END AS superbillParty_Text,
            r.BranchName AS Chal_createdby_branch_BRANCH_NAME,
            r.ChallanType AS ChalType
        FROM #Receivable AS r
        WHERE (@CardType = 'credit-outstanding' AND r.PaymentType = 'Credit')
           OR (@CardType = 'cash-bank-outstanding' AND r.PaymentType = 'Cash/Bank')
           OR (@CardType = 'other-receipt-outstanding' AND r.PaymentType NOT IN ('Credit', 'Cash/Bank'))
        ORDER BY r.BillDate DESC, r.BillNo;

        RETURN;
    END;

    IF @CardType = 'pending-bill-submission'
    BEGIN
        SELECT
            bl.BillRowId AS RowId,
            'Bill' AS EntityType,
            '' AS LrNo,
            bl.BillNo,
            '' AS TripNo,
            MAX(l.Customer) AS Customer,
            '' AS Vendor,
            MAX(l.BranchName) AS Branch,
            SUM(l.Amount) AS Amount,
            'Pending' AS Status,
            MAX(DATEDIFF(DAY, CAST(l.CreatedDate AS DATE), @ToDate)) AS PendingDays,
            0 AS OverdueDays,
            CAST(MIN(bl.BillDate) AS DATETIME2) AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            '' AS PaymentType,
            '' AS BillingStatus
        FROM #BillLrs AS bl
        INNER JOIN #LrBase AS l ON l.LrRowId = bl.LrRowId
        WHERE bl.IsSubmitted = 0
        GROUP BY bl.BillRowId, bl.BillNo
        ORDER BY MIN(bl.BillDate) DESC, bl.BillNo;

        RETURN;
    END;

    IF @CardType = 'credit-cs'
    BEGIN
        SELECT
            l.LrRowId AS RowId,
            'LR' AS EntityType,
            l.LrNo,
            l.FromBranch,
            l.ToBranch,
            l.CurrentBranch,
            l.BillingBranch,
            l.Consignor,
            l.Consignee,
            bl.BillNo,
            ISNULL(l.TripNo, '') AS TripNo,
            l.Customer,
            '' AS Vendor,
            l.BranchName AS Branch,
            l.Amount,
            l.OpsStatus AS Status,
            l.PendingDays,
            l.OverdueDays,
            l.CreatedDate,
            l.SubmittedDate,
            l.PodStatus,
            ISNULL(l.VehicleNo, '') AS Vehicle,
            ISNULL(l.RouteName, '') AS Route,
            l.PaymentType,
            l.BillingStatus
        FROM #BillLrs AS bl
        INNER JOIN #LrBase AS l ON l.LrRowId = bl.LrRowId
        WHERE bl.IsCreditMode = 1
        ORDER BY bl.BillDate DESC, l.LrNo;

        RETURN;
    END;

    IF @CardType IN ('cost-per-kg', 'cost-per-article')
    BEGIN
        SELECT
            c.LrRowId AS RowId,
            'LR' AS EntityType,
            l.LrNo,
            l.FromBranch,
            l.ToBranch,
            l.CurrentBranch,
            l.BillingBranch,
            l.Consignor,
            l.Consignee,
            ISNULL(l.BillNo, '') AS BillNo,
            ISNULL(l.TripNo, '') AS TripNo,
            c.Customer,
            '' AS Vendor,
            c.BranchName AS Branch,
            c.CostAmount AS Amount,
            l.OpsStatus AS Status,
            l.PendingDays,
            0 AS OverdueDays,
            l.CreatedDate,
            l.SubmittedDate,
            l.PodStatus,
            ISNULL(l.VehicleNo, '') AS Vehicle,
            ISNULL(l.RouteName, '') AS Route,
            l.PaymentType,
            l.BillingStatus
        FROM #CostBase AS c
        INNER JOIN #LrBase AS l ON l.LrRowId = c.LrRowId
        ORDER BY c.CostAmount DESC, l.LrNo;

        RETURN;
    END;

    IF @CardType = 'loss-customers'
    BEGIN
        SELECT
            CAST(0 AS INT) AS RowId,
            'Customer' AS EntityType,
            '' AS LrNo,
            '' AS BillNo,
            '' AS TripNo,
            Customer,
            '' AS Vendor,
            MAX(BranchName) AS Branch,
            SUM(CostAmount - Revenue) AS Amount,
            'Loss' AS Status,
            0 AS PendingDays,
            0 AS OverdueDays,
            CAST(NULL AS DATETIME2) AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            '' AS PaymentType,
            '' AS BillingStatus
        FROM #CostBase
        WHERE CostAmount > Revenue
        GROUP BY Customer
        ORDER BY SUM(CostAmount - Revenue) DESC;

        RETURN;
    END;

    IF @CardType = 'loss-branches'
    BEGIN
        SELECT
            CAST(0 AS INT) AS RowId,
            'Branch' AS EntityType,
            '' AS LrNo,
            '' AS BillNo,
            '' AS TripNo,
            '' AS Customer,
            '' AS Vendor,
            BranchName AS Branch,
            SUM(CostAmount - Revenue) AS Amount,
            'Loss' AS Status,
            0 AS PendingDays,
            0 AS OverdueDays,
            CAST(NULL AS DATETIME2) AS CreatedDate,
            CAST(NULL AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            '' AS Vehicle,
            '' AS Route,
            '' AS PaymentType,
            '' AS BillingStatus
        FROM #CostBase
        WHERE CostAmount > Revenue
        GROUP BY BranchName
        ORDER BY SUM(CostAmount - Revenue) DESC;

        RETURN;
    END;

    IF @CardType IN ('vehicle-expense-performance', 'mileage-performance', 'vehicle-idle-time', 'route-expense-performance')
    BEGIN
        SELECT
            TripRowId AS RowId,
            'Trip' AS EntityType,
            '' AS LrNo,
            '' AS BillNo,
            TripNo,
            '' AS Customer,
            '' AS Vendor,
            BranchName AS Branch,
            CASE
                WHEN @CardType = 'mileage-performance' THEN CASE WHEN FuelLiters = 0 THEN 0 ELSE TripKm / FuelLiters END
                WHEN @CardType = 'vehicle-idle-time' THEN CASE WHEN CloseDate IS NULL THEN 0 ELSE DATEDIFF(HOUR, CloseDate, DATEADD(DAY, 1, @ToDate)) END
                WHEN @CardType = 'route-expense-performance' THEN ActualExpense - RouteExpectedExpense
                ELSE ActualExpense - StandardExpense
            END AS Amount,
            CASE
                WHEN @CardType = 'mileage-performance' AND FuelLiters > 0 AND StandardMileage > 0 AND TripKm / NULLIF(FuelLiters, 0) < StandardMileage THEN 'Underperforming'
                WHEN @CardType = 'vehicle-idle-time' AND CloseDate IS NOT NULL AND DATEDIFF(HOUR, CloseDate, DATEADD(DAY, 1, @ToDate)) > AllowedIdleHours THEN 'Idle Breach'
                WHEN @CardType = 'route-expense-performance' AND ActualExpense > RouteExpectedExpense AND RouteExpectedExpense > 0 THEN 'Over Route Std'
                WHEN @CardType = 'vehicle-expense-performance' AND ActualExpense > StandardExpense AND StandardExpense > 0 THEN 'Over Vehicle Std'
                ELSE 'On Track'
            END AS Status,
            CASE WHEN TripDate IS NULL THEN 0 ELSE DATEDIFF(DAY, TripDate, @ToDate) END AS PendingDays,
            0 AS OverdueDays,
            CAST(TripDate AS DATETIME2) AS CreatedDate,
            CAST(CloseDate AS DATETIME2) AS SubmittedDate,
            '' AS PodStatus,
            VehicleNo AS Vehicle,
            RouteName AS Route,
            '' AS PaymentType,
            '' AS BillingStatus
        FROM #TripBase
        WHERE (@CardType <> 'mileage-performance' OR (FuelLiters > 0 AND StandardMileage > 0 AND TripKm / NULLIF(FuelLiters, 0) < StandardMileage))
          AND (@CardType <> 'vehicle-idle-time' OR (CloseDate IS NOT NULL AND DATEDIFF(HOUR, CloseDate, DATEADD(DAY, 1, @ToDate)) > AllowedIdleHours))
          AND (@CardType <> 'route-expense-performance' OR (ActualExpense > RouteExpectedExpense AND RouteExpectedExpense > 0))
          AND (@CardType <> 'vehicle-expense-performance' OR (ActualExpense > StandardExpense AND StandardExpense > 0))
        ORDER BY Amount DESC;

        RETURN;
    END;

    IF @CardType = 'pending-billing'
    BEGIN
        SELECT
            a.row_id AS RowId,
            'LR' AS EntityType,
            ISNULL(NULLIF(a.lr_id, ''), CONVERT(VARCHAR(50), a.row_id)) AS LrNo,
            ISNULL(NULLIF(fromBr.branch_name, ''), '-') AS FromBranch,
            ISNULL(NULLIF(toBr.branch_name, ''), '-') AS ToBranch,
            ISNULL(NULLIF(currentBr.branch_name, ''), '-') AS CurrentBranch,
            ISNULL(NULLIF(billingBr.branch_name, ''), '-') AS BillingBranch,
            ISNULL(NULLIF(cor.cust_name, ''), '') AS Consignor,
            ISNULL(NULLIF(con.cust_name, ''), '') AS Consignee,
            ISNULL(billInfo.BillNo, '') AS BillNo,
            ISNULL(gdm.TripNo, '') AS TripNo,
            ISNULL(NULLIF(bill.cust_name, ''), '-') AS Customer,
            '' AS Vendor,
            ISNULL(NULLIF(fromBr.branch_name, ''), '-') AS Branch,
            u.Amount,
            ISNULL(NULLIF(lrStatus.name, ''), ISNULL(NULLIF(lrStatus.elm_ref, ''), 'Pending')) AS Status,
            DATEDIFF(DAY, CAST(a.creation_dt AS DATE), @ToDate) AS PendingDays,
            0 AS OverdueDays,
            a.creation_dt AS CreatedDate,
            billInfo.SubmittedDate,
            CASE WHEN ISNULL(a.is_pod_upload, 0) = 1 OR ISNULL(a.is_pod_created, 0) = 1 THEN 'Uploaded' ELSE 'Pending' END AS PodStatus,
            ISNULL(gdm.VehicleNo, '') AS Vehicle,
            ISNULL(gdm.RouteName, '') AS Route,
            'TBB' AS PaymentType,
            ISNULL(NULLIF(billStatus.name, ''), 'Pending') AS BillingStatus
        FROM #PendingBillingLrs AS u
        INNER JOIN dbo.TBL_LR_HEAD AS a WITH (NOLOCK)
            ON a.row_id = u.LrRowId
        LEFT JOIN dbo.TBL_BRANCH AS fromBr WITH (NOLOCK)
            ON fromBr.row_id = a.lr_frm2branch
        LEFT JOIN dbo.TBL_BRANCH AS toBr WITH (NOLOCK)
            ON toBr.row_id = a.lr_to2branch
        LEFT JOIN dbo.TBL_BRANCH AS currentBr WITH (NOLOCK)
            ON currentBr.row_id = a.lr_current_br2site
        LEFT JOIN dbo.TBL_BUS_CUST AS bill WITH (NOLOCK)
            ON bill.row_id = a.lr_billingparty2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK)
            ON cor.row_id = a.lr_cor2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK)
            ON con.row_id = a.lr_con2bc_cust
        LEFT JOIN dbo.TBL_BRANCH AS billingBr WITH (NOLOCK)
            ON billingBr.row_id = bill.billing_station2branch
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS lrStatus WITH (NOLOCK)
            ON lrStatus.row_id = a.lr_ops_status2app_elm
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS billStatus WITH (NOLOCK)
            ON billStatus.row_id = a.lr_billing_status2app_elm
        OUTER APPLY
        (
            SELECT TOP (1)
                ch.row_id AS BillRowId,
                ISNULL(NULLIF(ch.challen_id, ''), CONVERT(VARCHAR(50), ch.row_id)) AS BillNo,
                ch.create_dt AS BillDate,
                bs.[date] AS SubmittedDate
            FROM dbo.TBL_LR_CHARGES AS lc WITH (NOLOCK)
            INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS ch WITH (NOLOCK)
                ON ch.row_id = lc.lr_chrg_challan2challen
            LEFT JOIN dbo.TBL_BILL_SUBM_REMARKS AS sub WITH (NOLOCK)
                ON sub.bill_sum_rem2challen = ch.row_id
            LEFT JOIN dbo.TBL_BILL_SUBMISSION AS bs WITH (NOLOCK)
                ON bs.row_id = sub.bill_sum_rem2bill_submission
            WHERE lc.lr_chrg_item2lr_head = a.row_id
            ORDER BY ch.create_dt DESC, ch.row_id DESC
        ) AS billInfo
        OUTER APPLY
        (
            SELECT TOP (1)
                gh.vehile_no AS VehicleNo,
                gh.gdm_id AS TripNo,
                rm.route_name AS RouteName
            FROM dbo.TBL_GDM_DETAILS AS gd WITH (NOLOCK)
            INNER JOIN dbo.TBL_GDM_HEAD AS gh WITH (NOLOCK)
                ON gh.row_id = gd.gdm_det2gdm_head
            LEFT JOIN dbo.TBL_ROUTE_MASTER AS rm WITH (NOLOCK)
                ON rm.frombr2site = gh.gdm_from_br2branch
               AND rm.tobr2site = gh.gdm_to_br2branch
            WHERE gd.lr_dispatched2lr_head = a.row_id
            ORDER BY gh.create_date DESC
        ) AS gdm
        ORDER BY a.creation_dt DESC, a.lr_id;

        RETURN;
    END;

    SELECT
        LrRowId AS RowId,
        'LR' AS EntityType,
        LrNo,
        FromBranch,
        ToBranch,
        CurrentBranch,
        BillingBranch,
        Consignor,
        Consignee,
        ISNULL(BillNo, '') AS BillNo,
        ISNULL(TripNo, '') AS TripNo,
        Customer,
        ISNULL(Vendor, '') AS Vendor,
        BranchName AS Branch,
        Amount,
        OpsStatus AS Status,
        PendingDays,
        OverdueDays,
        CreatedDate,
        SubmittedDate,
        PodStatus,
        ISNULL(VehicleNo, '') AS Vehicle,
        ISNULL(RouteName, '') AS Route,
        PaymentType,
        BillingStatus
    FROM #LrBase
    WHERE
      (
          @CardType IS NULL OR @CardType = ''
          OR @CardType = 'total-revenue'
          OR (@CardType = 'revenue-paid' AND PaymentType = 'Paid')
          OR (@CardType = 'revenue-topay' AND PaymentType = 'To-Pay')
          OR (@CardType = 'revenue-tbb' AND PaymentType = 'TBB')
          OR (@CardType = 'pending-pod-upload' AND IsDelivered = 1 AND PodStatus = 'Pending')
          OR (@CardType IN ('ontime-pickup-dispatch', 'ontime-delivery'))
      )
    ORDER BY CreatedDate DESC, LrNo;
END;
GO

/*
Supporting indexes are created above with IF NOT EXISTS guards.
*/
