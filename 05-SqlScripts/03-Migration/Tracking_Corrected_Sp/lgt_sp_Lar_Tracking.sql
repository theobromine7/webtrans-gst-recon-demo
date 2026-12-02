IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_Lar_Tracking')
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Lar_Tracking;
END
GO


--               EXEC lgt_sp_Lar_Tracking '78000015468'


CREATE PROCEDURE dbo.lgt_sp_Lar_Tracking
(
    @sLarNo NVARCHAR(100)
)
AS
BEGIN

    SET NOCOUNT ON;

    DECLARE @nLarHeadId INT;
 

    SELECT
        @nLarHeadId = row_id
    FROM TBL_LAR_HEAD WITH(NOLOCK)
    WHERE lar_numer = @sLarNo;

    --------------------------------------------------------
    -- RESULT 1 : LAR HEAD
    --------------------------------------------------------

    SELECT
        LH.row_id AS lar_row_id,
        LH.lar_unloaded2branch AS document_branch_row_id,
        ISNULL(BR1.branch_name,'') AS document_branch_name,
        LH.lar_unloaded2branch AS lar_branch_row_id,
        ISNULL(BR1.branch_name,'') AS lar_branch_name,
        ISNULL(LH.lar_numer,'') as lar_numer,
        isnull(LH.gdm_eta,'') as gdm_eta,
        isnull(LH.create_dt,'') as create_dt,
        isnull(LH.PlannedTransitDays,0) as PlannedTransitDays,
        isnull(LH.unloaddate,'') as unloaddate,
        isnull(LH.UnloadingComplete,'') as UnloadingComplete,
        isnull(LH.TransitDelay,0) as TransitDelay,
        ISNULL(LH.transit_days,0) as transit_days,
        ISNULL(LH.remarks, '') as remarks,       
        ISNULL(LH.lr_with_error,0) AS lr_with_error,
        ISNULL(LH.PenalityAmt,0) AS PenalityAmt,
       ISNULL(GH.row_id,'') AS gdm_row_id,
       ISNULL(GH.gdm_id,'') AS gdm_id,
       GH.gdm_create2branch AS gdm_branch_row_id,
       ISNULL(GDM_BRANCH.branch_name,'') AS gdm_branch_name,
        ISNULL(ALE.name,'') AS lar_status,       
        ISNULL(BR1.branch_name,'') AS lar_unloaded_branch,
        isnull(BR2.branch_name,'') AS lar_created_branch,
        isnull(BA.name,'') AS lar_created_account,
        isnull(BD.name,'') AS lar_created_dept,
        isnull(USR.login_id,'') AS lar_created_user,
        isnull(BC.cust_name,'') AS supervisor,
        (CT.salutation + ' ' + CT.fname + ' ' + CT.lname) AS lar_unloader,
        isnull(BR3.branch_name,'') AS lar_godown_branch

    FROM TBL_LAR_HEAD LH WITH(NOLOCK)

    LEFT JOIN TBL_GDM_HEAD GH
        ON GH.row_id = LH.lar_gdm2gdm

    LEFT JOIN TBL_APP_LIST_ELM ALE
        ON ALE.row_id = LH.lar_status2app_elm

    LEFT JOIN TBL_BRANCH BR1
        ON BR1.row_id = LH.lar_unloaded2branch

    LEFT JOIN TBL_BRANCH BR2
        ON BR2.row_id = LH.lar_created2branch

    LEFT JOIN TBL_BRANCH BR3
        ON BR3.row_id = LH.lar_godown2branch

    LEFT JOIN TBL_BRANCH GDM_BRANCH
        ON GDM_BRANCH.row_id = GH.gdm_create2branch

    LEFT JOIN TBL_BUS_ACC BA
        ON BA.row_id = LH.lar_created2bus_acc

    LEFT JOIN TBL_BUS_DEPT BD
        ON BD.row_id = LH.lar_created2bus_dept

    LEFT JOIN TBL_USER USR
        ON USR.row_id = LH.lar_created2user

    LEFT JOIN TBL_BUS_CUST BC
        ON BC.row_id = LH.lar_unloader2bus_cust

    LEFT JOIN TBL_CONTACT CT
        ON CT.row_id = LH.lar_unloader2contact

    WHERE LH.row_id = @nLarHeadId;


    --------------------------------------------------------
    -- RESULT 2 : LAR DETAILS
    --------------------------------------------------------

    SELECT       
	    GH.row_id AS gdm_row_id,
	    isnull(GH.gdm_id, '') AS gdm_id,
		GH.gdm_create2branch AS gdm_branch_row_id,
		ISNULL(GDM_BRANCH.branch_name, '') AS gdm_branch_name,
		LRH.row_id as lar_det_lr_row_id,
		isnull(LRH.lr_id, '') AS lr_no,
		LRH.lr_frm2branch AS lr_branch_row_id,
		ISNULL(LR_BRANCH.branch_name, '') AS lr_branch_name,
        LD.qty_disp,
        LD.good_qty_rec,
        LD.bad_qty_rec,
        isnull(LD.remark, '' ) AS remark,
        LD.isdeliverd,
        isnull(CS.Status, '') AS lar_item_status,
        isnull(ALE.name, '') AS lar_delivery_type,
        isnull(LD.upload_path, '') as upload_path,
        
        isnull(BC.cust_name,'') AS LrConsinee,
        isnull(BC.route_name,'') AS LrConsinee_Route,
        isnull(LRD.invoice_no,'') AS InvoiceNo,
        isnull(ITEM.name,'') AS Item,
        isnull(PKG.name,'') AS PackageType,     
        LD.ShortQuantity,
        ISNULL(LD.IsImageUpload,0) AS IsImageUpload,
        ISNULL(LD.IsPodUpload,0) AS IsPodUpload

    FROM TBL_LAR_DETAILS LD WITH(NOLOCK)

    LEFT JOIN TBL_GDM_HEAD GH
        ON GH.row_id = LD.lar_details2gdm_head

    LEFT JOIN CaseStatus CS
        ON CS.StatusId = LD.lar_item_status2app_elm

    LEFT JOIN TBL_APP_LIST_ELM ALE
        ON ALE.row_id = LD.lar_details_del_type2app_elm

    LEFT JOIN TBL_GDM_DETAILS GD
        ON GD.row_id = LD.lar_details2gdm_details

    LEFT JOIN TBL_LR_HEAD LRH
        ON LRH.row_id = GD.lr_dispatched2lr_head

    LEFT JOIN TBL_BRANCH GDM_BRANCH
        ON GDM_BRANCH.row_id = GH.gdm_create2branch

    LEFT JOIN TBL_BRANCH LR_BRANCH
        ON LR_BRANCH.row_id = LRH.lr_frm2branch

    LEFT JOIN TBL_BUS_CUST BC
        ON BC.row_id = LRH.lr_con2bc_cust

    LEFT JOIN TBL_LR_DETAILS LRD
        ON LRD.row_id = GD.gdm_ref2lr_details

    LEFT JOIN TBL_APP_LIST_ELM ITEM
        ON ITEM.row_id = LRD.lr_items2app_elm

    LEFT JOIN TBL_APP_LIST_ELM PKG
        ON PKG.row_id = LRD.lr_pkg_type2app_elm

    WHERE LD.lar_details2lar_head = @nLarHeadId;

	--------------------------------------------------------
-- RESULT 3 : LAR EXTRA DETAILS
--------------------------------------------------------

SELECT
    ISNULL(LRH.row_id, 0) AS lr_row_id,
    ISNULL(LRH.lr_id, '') AS LRNO,
    LRH.lr_frm2branch AS lr_branch_row_id,
    ISNULL(LR_BRANCH.branch_name, '') AS lr_branch_name,
    ISNULL(LED.invoice_no, '') AS invoice_no,
    ISNULL(BC.cust_name, '') AS Consignee,
    ISNULL(BC.route_name, '') AS Consignee_Route,
    ISNULL(GH.row_id, 0) AS gdm_row_id,
    ISNULL(GH.gdm_id, '') AS GDMNO,
    GH.gdm_create2branch AS gdm_branch_row_id,
    ISNULL(GDM_BRANCH.branch_name, '') AS gdm_branch_name,
    ISNULL(LED.extra_qty, 0) AS extra_qty,
    ISNULL(LED.extra_damqty, 0) AS extra_damqty,
    ISNULL(ITEM.name, '') AS Item,
    ISNULL(PKG.name, '') AS PackageType,
    ISNULL(CS.Status, '') AS ItemStatus,
    ISNULL(LED.remarks, '') AS remarks,
    ISNULL(LED.upload_path, '') AS upload_path,
    ISNULL(LED.IsImageUpload,0) AS IsImageUpload

FROM TBL_LAR_EXTRA_DETAILS LED WITH(NOLOCK)

LEFT JOIN TBL_LR_HEAD LRH
    ON LRH.row_id = LED.lar_extra2lr_head

LEFT JOIN TBL_BUS_CUST BC
    ON BC.row_id = LRH.lr_con2bc_cust

LEFT JOIN TBL_GDM_HEAD GH
    ON GH.row_id = LED.lar_extra2gdm_head

LEFT JOIN TBL_BRANCH LR_BRANCH
    ON LR_BRANCH.row_id = LRH.lr_frm2branch

LEFT JOIN TBL_BRANCH GDM_BRANCH
    ON GDM_BRANCH.row_id = GH.gdm_create2branch

LEFT JOIN TBL_APP_LIST_ELM ITEM
    ON ITEM.row_id = LED.lar_extraitem2app_elm

LEFT JOIN TBL_APP_LIST_ELM PKG
    ON PKG.row_id = LED.lar_extrapkgtype2app_elm

LEFT JOIN CaseStatus CS
    ON CS.StatusId = LED.lar_extraitem_status2app_elm

WHERE LED.lar_extra2lar_head = @nLarHeadId;

END
GO
