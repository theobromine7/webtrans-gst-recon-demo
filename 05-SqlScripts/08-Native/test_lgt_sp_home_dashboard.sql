/*
    Read-only verification for dbo.lgt_sp_home_dashboard.
    Set the session values below to the user being reconciled.
*/
SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @BranchCode int = 268436362; -- BHIWANDI in Webtrans_NG_CTS
DECLARE @DepartmentCode int = NULL;
DECLARE @FinancialYearCode int = NULL;
DECLARE @LoginUser int = NULL;

EXEC dbo.lgt_sp_home_dashboard
    @BranchCode = @BranchCode,
    @DepartmentCode = @DepartmentCode,
    @FinancialYearCode = @FinancialYearCode,
    @LoginUser = @LoginUser,
    @Range = 'TODAY';

EXEC dbo.lgt_sp_home_dashboard @BranchCode, @DepartmentCode, @FinancialYearCode, @LoginUser, '7_DAYS';
EXEC dbo.lgt_sp_home_dashboard @BranchCode, @DepartmentCode, @FinancialYearCode, @LoginUser, 'MONTH';

/* Direct reconciliation for TODAY after the approved 2026-10-03 web-policy
   alignment. Compare these values with Results 1/3/2 above. Expected differences
   from POD Upload List: POD exemption, either completion flag, event date and
   current/origin branch scope. Do not change that list as part of this test. */
DECLARE @From datetime2(7) = CONVERT(date, GETDATE());
DECLARE @To datetime2(7) = DATEADD(day, 1, @From);

SELECT 'ActiveCn' AS Metric, COUNT_BIG(*) AS DirectCount
FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
WHERE (lr_current_br2site = @BranchCode OR lr_frm2branch = @BranchCode)
  AND lr_ops_status2app_elm NOT IN (268435478, 268435477)
  AND creation_dt >= @From AND creation_dt < @To
UNION ALL
SELECT 'PendingPod', COUNT_BIG(*)
FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
LEFT JOIN dbo.TBL_BUS_CUST AS billing WITH (NOLOCK) ON billing.row_id = lr.lr_billingparty2bc_cust
WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
  AND lr.lr_ops_status2app_elm = 268435477
  AND ISNULL(lr.is_pod_created, 0) = 0 AND ISNULL(lr.is_pod_upload, 0) = 0
  AND ISNULL(billing.podnotrequired, 0) = 0
  AND (SELECT MAX(t.createDate) FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
       WHERE t.lr_id2lr_head = lr.row_id AND t.status2app_elm = 268435477) >= @From
  AND (SELECT MAX(t.createDate) FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
       WHERE t.lr_id2lr_head = lr.row_id AND t.status2app_elm = 268435477) < @To
UNION ALL
SELECT 'Dispatches', COUNT_BIG(*)
FROM dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK)
WHERE gdm.create_date >= @From AND gdm.create_date < @To
  AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD lar WHERE lar.lar_gdm2gdm = gdm.row_id)
  AND EXISTS (SELECT 1 FROM dbo.TBL_GDM_DETAILS detail
              JOIN dbo.TBL_LR_HEAD lr ON lr.row_id = detail.lr_dispatched2lr_head
              WHERE detail.gdm_det2gdm_head = gdm.row_id
                AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
                AND lr.lr_ops_status2app_elm NOT IN (268435477,268435478));

/* Distinct CN grain, not GDM detail grain, for actual transit. */
SELECT COUNT(DISTINCT lr.row_id) AS DirectInTransit
FROM dbo.TBL_LR_HEAD lr
JOIN dbo.TBL_GDM_DETAILS detail ON detail.lr_dispatched2lr_head = lr.row_id
JOIN dbo.TBL_GDM_HEAD gdm ON gdm.row_id = detail.gdm_det2gdm_head
WHERE (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
  AND lr.lr_ops_status2app_elm NOT IN (268435477,268435478)
  AND gdm.create_date >= @From AND gdm.create_date < @To
  AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD lar WHERE lar.lar_gdm2gdm = gdm.row_id);

/* Missing event dates remain unknown; never count creation as delivery. */
SELECT COUNT_BIG(*) AS DeliveredWithoutTracking
FROM dbo.TBL_LR_HEAD lr
WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
  AND lr.lr_ops_status2app_elm = 268435477
  AND NOT EXISTS (SELECT 1 FROM dbo.tbl_lr_tracking t
                  WHERE t.lr_id2lr_head = lr.row_id AND t.status2app_elm = 268435477);

/* Isolation check: counts must be independently scoped for each branch. */
SELECT TOP (10) lr_created_at2branch AS BranchCode, COUNT_BIG(*) AS TodayBookings
FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
WHERE creation_dt >= @From AND creation_dt < @To
GROUP BY lr_created_at2branch
ORDER BY TodayBookings DESC, lr_created_at2branch;

/* Boundary and previous-period-zero checks. */
EXEC dbo.lgt_sp_home_dashboard @BranchCode = -1, @Range = 'TODAY'; -- expected validation error
EXEC dbo.lgt_sp_home_dashboard @BranchCode = @BranchCode, @Range = 'UNKNOWN'; -- falls back to TODAY

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
