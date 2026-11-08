/* Read-only independent KPI counts. Bind @BranchCode, @From, @To from the
   verification runner. Codes here are verified Webtrans_NG_CTS LR status IDs. */
SELECT
 (SELECT COUNT_BIG(*) FROM dbo.TBL_LR_HEAD h
  WHERE (h.lr_current_br2site=@BranchCode OR h.lr_frm2branch=@BranchCode)
    AND h.lr_ops_status2app_elm NOT IN (268435477,268435478)
    AND h.creation_dt>=@From AND h.creation_dt<@To) AS ActiveCn,
 (SELECT COUNT_BIG(*) FROM dbo.TBL_LR_HEAD h
  LEFT JOIN dbo.TBL_BUS_CUST b ON b.row_id=h.lr_billingparty2bc_cust
  WHERE (h.lr_current_br2site=@BranchCode OR h.lr_frm2branch=@BranchCode)
    AND h.lr_ops_status2app_elm=268435477
    AND ISNULL(h.is_pod_created,0)=0 AND ISNULL(h.is_pod_upload,0)=0
    AND ISNULL(b.podnotrequired,0)=0
    AND (SELECT MAX(t.createDate) FROM dbo.tbl_lr_tracking t
         WHERE t.lr_id2lr_head=h.row_id AND t.status2app_elm=268435477)>=@From
    AND (SELECT MAX(t.createDate) FROM dbo.tbl_lr_tracking t
         WHERE t.lr_id2lr_head=h.row_id AND t.status2app_elm=268435477)<@To) AS PendingPod,
 (SELECT COUNT_BIG(*) FROM dbo.TBL_GDM_HEAD g
  WHERE g.create_date>=@From AND g.create_date<@To
    AND NOT EXISTS(SELECT 1 FROM dbo.TBL_LAR_HEAD a WHERE a.lar_gdm2gdm=g.row_id)
    AND EXISTS(SELECT 1 FROM dbo.TBL_GDM_DETAILS d JOIN dbo.TBL_LR_HEAD h ON h.row_id=d.lr_dispatched2lr_head
       WHERE d.gdm_det2gdm_head=g.row_id
         AND (h.lr_frm2branch=@BranchCode OR g.gdm_to_br2branch=@BranchCode)
         AND h.lr_ops_status2app_elm NOT IN (268435477,268435478))) AS Dispatches,
 (SELECT COUNT(DISTINCT h.row_id) FROM dbo.TBL_LR_HEAD h
  JOIN dbo.TBL_GDM_DETAILS d ON d.lr_dispatched2lr_head=h.row_id
  JOIN dbo.TBL_GDM_HEAD g ON g.row_id=d.gdm_det2gdm_head
  WHERE (h.lr_frm2branch=@BranchCode OR g.gdm_to_br2branch=@BranchCode)
    AND h.lr_ops_status2app_elm NOT IN (268435477,268435478)
    AND g.create_date>=@From AND g.create_date<@To
    AND NOT EXISTS(SELECT 1 FROM dbo.TBL_LAR_HEAD a WHERE a.lar_gdm2gdm=g.row_id)) AS InTransit,
 (SELECT COUNT_BIG(*) FROM dbo.TBL_LR_HEAD h
  WHERE h.lr_created_at2branch=@BranchCode AND h.creation_dt>=@From AND h.creation_dt<@To) AS Bookings;
