IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_tracking' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_tracking;
END
GO
create PROCEDURE lgt_sp_tracking -- lgt_sp_tracking '26390327589'
(
    @dktId VARCHAR(25)='',
    @refNo VARCHAR(25)='',
    @ewayBillNo VARCHAR(25)=''
)
AS
BEGIN

SET NOCOUNT ON;

DECLARE @lrrowid TABLE (lrrowid INT)

IF ISNULL(@ewayBillNo,'') <> ''
BEGIN
    SELECT @dktId = lr.lr_id
    FROM tbl_lr_head lr
    INNER JOIN tbl_lr_details lrd 
        ON lr.row_id = lrd.lr_details2lr_head
    WHERE lrd.eway_bill_no = @ewayBillNo

    SET @ewayBillNo = ''
END

IF LEN(ISNULL(@dktId,'')) > 4
BEGIN
    INSERT INTO @lrrowid
    SELECT row_id FROM tbl_lr_head WHERE lr_id = @dktId
END

IF ISNULL(@refNo,'') <> '' AND LEN(@refNo) > 4
BEGIN
    SET @refNo = '%' + @refNo + '%'
    INSERT INTO @lrrowid
    SELECT row_id FROM tbl_lr_head WHERE reference_no LIKE @refNo
END

DECLARE @tLrConsrConse TABLE 
(
    ROW_ID INT,
    ConsignorName VARCHAR(150),
    ConsigneeName VARCHAR(150)
)

INSERT INTO @tLrConsrConse
SELECT 
L.ROW_ID,
ISNULL(
    CASE 
        WHEN CONSR.cUST_NAME ='WALK IN' AND WALKCONSR.walkinconsignor <> '' 
            THEN WALKCONSR.walkinconsignor
        ELSE CONSR.cust_name
    END,''),
ISNULL(
    CASE 
        WHEN CONSE.cUST_NAME ='WALK IN' AND WALKCONSE.walkinconsignee <> '' 
            THEN WALKCONSE.walkinconsignee
        ELSE CONSE.cust_name
    END,'')
FROM tbl_lr_head L
INNER JOIN TBL_BUS_CUST CONSR ON CONSR.ROW_ID = L.lr_cor2bc_cust
INNER JOIN TBL_BUS_CUST CONSE ON CONSE.row_id = L.lr_con2bc_cust
LEFT JOIN TBL_WALKIN_PARTY WALKCONSE 
    ON WALKCONSE.walkinparty2lr_head = L.row_id
LEFT JOIN TBL_WALKIN_PARTY WALKCONSR 
    ON WALKCONSR.walkinparty2lr_head = L.row_id
INNER JOIN @lrrowid tlr ON tlr.lrrowid = L.row_id

SELECT DISTINCT  


ISNULL(l.lr_id,'') AS lr_no,
l.row_id as lr_row_id,
l.lr_frm2branch as document_branch_row_id,
ISNULL(offi.branch_name,'') as document_branch_name,
l.lr_frm2branch as lr_branch_row_id,
ISNULL(offi.branch_name,'') as lr_branch_name,
ISNULL(CONVERT(VARCHAR(10), l.creation_dt, 105),'') AS lr_date,

ISNULL(Party.ConsignorName,'') AS consignor,
ISNULL(Party.ConsigneeName,'') AS consignee,
--Isnull(l.ConsignorMobileNo,'') as consignor_mobile_no,
--Isnull(l.ConsigneeMobileNo,'') as consignee_mobile_no,
ISNULL(BPRTY.Cust_Name,'') AS billing_party,
ISNULL(offi.branch_name,'') AS booking_branch,
ISNULL(TBL_BRANCH.branch_name,'') AS current_branch,
ISNULL(CASE WHEN tost.branch_name='FTL Branch' 
    THEN '' ELSE tost.branch_name END,'') AS to_branch,
ISNULL(DelArea.name,'') AS delivery_at,
ISNULL(Concity.city_name,'') AS city,
ISNULL(DelTp.name,'') AS del_type,
ISNULL(TBL_APP_LIST_ELM_2.name,'') AS pay_type,
ISNULL(
 (SELECT TOP 1 invoice_no 
  FROM TBL_LR_DETAILS 
  WHERE lr_details2lr_head=l.row_id),'') AS invno,
ISNULL(lrDet.TotalQty,0) AS qty,
ISNULL(lrDet.TotalWeight,0) AS weight,
ISNULL(chgamt.Booking,0) AS booking_amount,
ISNULL(l.Reference_no,'') AS reference_no,

ISNULL(
CASE  
WHEN l.lr_current_br2site = l.lr_frm2branch AND l.lr_ops_status2app_elm = 268435473  
    THEN CONCAT('stock available for LS/MF at branch:',ISNULL(TBL_BRANCH.branch_name,''))

WHEN l.lr_current_br2site = l.lr_frm2branch AND l.lr_ops_status2app_elm = 268435629  
    THEN 'manifest generated'

WHEN l.lr_current_br2site = l.lr_frm2branch AND l.lr_ops_status2app_elm IN (268435474,268435479)  
    THEN 'in transit'

WHEN l.lr_current_br2site = l.lr_to2branch  
    THEN CONCAT('stock available for MR Branch:',ISNULL(tost.branch_name,''))

END,'') AS updated_status,

ISNULL(CASE WHEN dm.name ='Delivered' THEN dm.name ELSE '' END,'') AS delivery_mark,

CASE 
    WHEN ISNULL(l.is_pod_upload,0)=0 THEN 'NO' 
    ELSE 'YES' 
END AS is_pod_upload,

ISNULL(
CASE 
    WHEN ISNULL(l.pod_upload_dt,'1900-01-01') <> '1900-01-01'
        THEN ISNULL(CONVERT(VARCHAR(10), l.pod_upload_dt, 105),'') 
END,'') AS pod_upload_date,

ISNULL(
CASE 
    WHEN ISNULL(pod.del_date,'1900-01-01') <> '1900-01-01'
        THEN   ISNULL(CONVERT(VARCHAR(10),pod.del_date, 105),'')  
END,'') AS del_date,
isnull(l.eway_bill_no,'') as eway_bill_no,
ISNULL(pods.name,'') AS pod_status,
isnull(usr.login_id,'') as user_name,
isnull(l.entry_date,'') as entry_date
FROM dbo.TBL_LR_HEAD l
INNER JOIN @lrrowid r ON r.lrrowid = l.row_id

LEFT JOIN TBL_POD_DETAILS pod ON pod.pod_lr2lr_head=l.row_id
LEFT JOIN TBL_APP_LIST_ELM pods ON pod.pod_status2app_elm=pods.row_id
LEFT JOIN TBL_APP_LIST_ELM dm ON dm.row_id=l.lr_ops_status2app_elm
Left Join tbl_user usr On usr.row_id = l.createdBy
INNER JOIN dbo.TBL_BRANCH offi ON l.lr_frm2branch = offi.row_id
LEFT JOIN dbo.TBL_BRANCH tost ON l.lr_to2branch = tost.row_id
INNER JOIN dbo.TBL_BRANCH ON l.lr_current_br2site = dbo.TBL_BRANCH.row_id

LEFT JOIN dbo.TBL_APP_LIST_ELM TBL_APP_LIST_ELM_2 
    ON l.lr_payment_type2app_elm = TBL_APP_LIST_ELM_2.row_id

LEFT JOIN dbo.TBL_BUS_CUST BPRTY 
    ON l.lr_billingparty2bc_cust = BPRTY.row_id

LEFT JOIN (
    SELECT SUM(amount) AS Booking, lr_chrg_item2lr_head
    FROM TBL_LR_CHARGES
    GROUP BY lr_chrg_item2lr_head
) chgamt ON chgamt.lr_chrg_item2lr_head = l.row_id

LEFT JOIN (
    SELECT SUM(item_qty) AS TotalQty, SUM(item_act_wt) AS TotalWeight, lr_details2lr_head
    FROM tbl_lr_details
    GROUP BY lr_details2lr_head
) lrDet ON lrDet.lr_details2lr_head = l.row_id

LEFT JOIN @tLrConsrConse Party ON Party.Row_id = l.Row_id
LEFT JOIN TBL_APP_LIST_ELM DelTp ON DelTp.row_id = l.lr_del_typ2app_elm
LEFT JOIN tbl_Area DelArea ON DelArea.row_id = l.lr_del_area2area
LEFT JOIN TBL_City Concity ON Concity.row_id = l.lr_tocity

select
LHS.row_id as lhs_row_id,
LHS.lhs_org_br2branch as document_branch_row_id,
isnull(brnch.branch_name,'') as document_branch_name,
LHS.lhs_org_br2branch as lhs_branch_row_id,
isnull(brnch.branch_name,'') as lhs_branch_name,
isnull(LHSTYPE.elm_ref,'REGULAR_LHS') as lhs_type_ref,
isnull(sts.name,'') as lhs_status,
ISNULL(LHS.lhs_no,'') AS [lhs_no__LHS No],
ISNULL(CONVERT(VARCHAR(10), LHS.create_dt, 105),'') AS lhs_date,
 --ISNULL(CONVERT(VARCHAR(10),LHS.entry_date, 105),'') AS entry_date,
 --ISNULL(CONVERT(VARCHAR(10),LHS.create_dt, 105),'') AS lhs_create_date,
ISNULL(VEH.rto_no,'') AS vehicle_no,
isnull(vty.type_id,'') as vehicle_type,
isnull(bcst.cust_name,'') as vendor_name,
isnull(LHS.driver_contact,'') as driver_contact_no,
isnull(brnch.branch_name,'') as lhs_from_branch,
isnull(branch.branch_name,'') as lhs_to_branch,
isnull(LHS.lhs_weight,'') as lhs_weight,
ISNULL(FROM_BR.branch_name,'') AS from_branch,
ISNULL(
    CASE 
        WHEN FINBR.branch_name IS NULL THEN FINAR.name
        ELSE FINBR.branch_name
    END,'') AS to_branch,
ISNULL(USR.login_id,'') AS user_name,
ISNULL(LR.reference_no,'') AS reference_no,
ISNULL(LHS.remarks,'') AS remarks,
-- ROUTELIST
ISNULL(
    lhsfb.branch_id + '-' +
    STUFF((
        SELECT '-' + b.branch_id
        FROM TBL_LHS_ROUTE lhr WITH(NOLOCK)
        INNER JOIN TBL_BRANCH b WITH(NOLOCK)
            ON b.row_id = lhr.lhs_via_br_2branches
        WHERE LHS.row_id = lhr.lhs_route2lhs_head
        ORDER BY seq_no
        FOR XML PATH('')
    ),1,1,'')
,'') AS routelist,

ISNULL(LR.lr_id,'') AS lr_id,
LR.row_id as lr_row_id,
LR.lr_frm2branch as lr_branch_row_id,
ISNULL(LR_FROM.branch_name,'') as lr_branch_name

FROM dbo.TBL_LR_HEAD LR WITH(NOLOCK)

INNER JOIN dbo.TBL_GDM_DETAILS GD WITH(NOLOCK)
    ON LR.row_id = GD.lr_dispatched2lr_head

INNER JOIN dbo.TBL_GDM_HEAD GDM WITH(NOLOCK)
    ON GD.gdm_det2gdm_head = GDM.row_id

OUTER APPLY (
    SELECT TOP 1 LinkedLhsRowId
    FROM (
        -- FTL LHS relation
        SELECT GDM.gdm2lhs_headftl AS LinkedLhsRowId, 1 AS RelationPriority
        WHERE GDM.gdm2lhs_headftl IS NOT NULL

        UNION ALL

        -- Regular LHS relation
        SELECT LDET.lhs_det2lhs_head AS LinkedLhsRowId, 2 AS RelationPriority
        FROM dbo.TBL_LHS_DET LDET WITH(NOLOCK)
        WHERE LDET.lhs_gdm2gdm_head = GDM.row_id
    ) LhsRelations
    WHERE LinkedLhsRowId IS NOT NULL
    ORDER BY RelationPriority
) LhsLink

LEFT JOIN dbo.TBL_LHS_HEAD LHS WITH(NOLOCK)
    ON LHS.row_id = LhsLink.LinkedLhsRowId

LEFT JOIN dbo.TBL_VEHICLE_MASTER VEH WITH(NOLOCK)
    ON VEH.row_id = LHS.veh_no2vehicle_master

LEFT JOIN dbo.TBL_BRANCH FROM_BR WITH(NOLOCK)
    ON FROM_BR.row_id = LHS.lhs_org_br2branch

LEFT JOIN dbo.TBL_BRANCH TO_BR WITH(NOLOCK)
    ON TO_BR.row_id = GDM.gdm_to_br2branch

LEFT JOIN dbo.TBL_BRANCH GDM_FROM WITH(NOLOCK)
    ON GDM_FROM.row_id = GDM.gdm_from_br2branch

LEFT JOIN dbo.TBL_BRANCH GDM_CREATE WITH(NOLOCK)
    ON GDM_CREATE.row_id = GDM.gdm_create2branch

LEFT JOIN dbo.TBL_USER USR WITH(NOLOCK)
    ON LHS.lhs_create2user = USR.row_id

LEFT JOIN dbo.TBL_USER GDM_USR WITH(NOLOCK)
    ON GDM.gdm_create2user = GDM_USR.row_id

LEFT JOIN dbo.TBL_BRANCH LR_FROM WITH(NOLOCK)
    ON LR_FROM.row_id = LR.lr_frm2branch

left Join TBL_BRANCH brnch with(nolock) On brnch.row_id = LHS.lhs_org_br2branch
left Join TBL_BRANCH branch with(nolock) On branch.row_id = LHS.lhs_final_br2branch

LEFT JOIN dbo.TBL_BRANCH lhsfb WITH(NOLOCK)
    ON lhsfb.row_id = LHS.lhs_org_br2branch

LEFT JOIN tbl_branch FINBR WITH(NOLOCK)
    ON FINBR.row_id = LHS.lhs_final_br2branch

LEFT JOIN tbl_Area FINAR WITH(NOLOCK)
    ON FINAR.row_id = LHS.LHS_To_Area2Area

LEFT JOIN TBL_City CONCITY WITH(NOLOCK)
    ON CONCITY.row_id = LR.lr_tocity

		LEFT JOIN tbl_app_list_elm sts WITH (NOLOCK)
		ON sts.row_id = LHS.lhs_status2app_elm

LEFT JOIN tbl_app_list_elm LHSTYPE WITH (NOLOCK)
    ON LHSTYPE.row_id = LHS.lhs_type2app_list_elm

LEFT JOIN tbl_Area DELAREA WITH(NOLOCK)
    ON DELAREA.row_id = LR.lr_del_area2area
	left Join TBL_VEHICLE_TYPE vty with(nolock) On vty.row_id = LHS.lhs_veh_type2vehicle_type 
	left Join tbl_bus_cust bcst with(nolock) On bcst.row_id = LHS.lhs_veh_vendor2bus_cust
	

WHERE LR.row_id IN (SELECT lrrowid FROM @lrrowid)

ORDER BY LHS.create_dt DESC

SELECT DISTINCT
GDM.row_id AS gdm_row_id,
GDM.gdm_create2branch AS document_branch_row_id,
ISNULL(GDM_CREATE.branch_name,'') AS document_branch_name,
GDM.gdm_create2branch AS gdm_branch_row_id,
ISNULL(GDM_CREATE.branch_name,'') AS gdm_branch_name,
ISNULL(GDM.gdm_id,'') AS [gdm_no__GDM No],
ISNULL(CONVERT(VARCHAR(10), GDM.create_date, 105),'') AS gdm_date,
ISNULL(CONVERT(VARCHAR(10), GDM.entry_date, 105),'') AS gdm_entry_date,
ISNULL(GDMTYPE.name,'') AS gdm_type,
ISNULL(GDMSTATUS.name,'') AS gdm_status,
ISNULL(GDM_FROM_BRANCH.branch_name,'') AS gdm_from,
ISNULL(
    CASE
        WHEN GDM.gdm_from_br2branch = GDM.gdm_to_br2branch
            THEN ISNULL(DELIVERY_AREA.name,'') + ' - ' + ISNULL(DEST_CITY.city_name,'')
        ELSE ISNULL(GDM_TO_BRANCH.branch_name,'')
    END,'') AS gdm_to,
ISNULL(NULLIF(GDM.vehile_no,''), ISNULL(GDM_VEHICLE.rto_no,'')) AS vehicle_no,
ISNULL(GDM_USER.login_id,'') AS user_name
FROM dbo.TBL_LR_HEAD LR WITH(NOLOCK)
INNER JOIN dbo.TBL_GDM_DETAILS GD WITH(NOLOCK)
    ON LR.row_id = GD.lr_dispatched2lr_head
INNER JOIN dbo.TBL_GDM_HEAD GDM WITH(NOLOCK)
    ON GD.gdm_det2gdm_head = GDM.row_id
LEFT JOIN dbo.TBL_BRANCH GDM_CREATE WITH(NOLOCK)
    ON GDM_CREATE.row_id = GDM.gdm_create2branch
LEFT JOIN dbo.TBL_BRANCH GDM_FROM_BRANCH WITH(NOLOCK)
    ON GDM_FROM_BRANCH.row_id = GDM.gdm_from_br2branch
LEFT JOIN dbo.TBL_BRANCH GDM_TO_BRANCH WITH(NOLOCK)
    ON GDM_TO_BRANCH.row_id = GDM.gdm_to_br2branch
LEFT JOIN dbo.TBL_APP_LIST_ELM GDMTYPE WITH(NOLOCK)
    ON GDMTYPE.row_id = GDM.load_type2app_list_elm
LEFT JOIN dbo.TBL_APP_LIST_ELM GDMSTATUS WITH(NOLOCK)
    ON GDMSTATUS.row_id = GDM.gdm_status2app_elm
LEFT JOIN dbo.TBL_VEHICLE_MASTER GDM_VEHICLE WITH(NOLOCK)
    ON GDM_VEHICLE.row_id = GDM.gdm_vehicle2vehicle
LEFT JOIN dbo.TBL_USER GDM_USER WITH(NOLOCK)
    ON GDM_USER.row_id = GDM.gdm_create2user
LEFT JOIN dbo.TBL_AREA DELIVERY_AREA WITH(NOLOCK)
    ON DELIVERY_AREA.row_id = LR.lr_del_area2area
LEFT JOIN dbo.TBL_CITY DEST_CITY WITH(NOLOCK)
    ON DEST_CITY.row_id = LR.lr_tocity
WHERE LR.row_id IN (SELECT lrrowid FROM @lrrowid)
ORDER BY gdm_date DESC

SELECT 
    isnull(dbo.TBL_ds_HEAD.ds_id ,'')AS pod_no,
	B.row_id AS lr_row_id,
	dbo.TBL_DS_HEAD.ds_head2branch AS document_branch_row_id,
	ISNULL(dbo.TBL_BRANCH.branch_name,'') AS document_branch_name,
	dbo.TBL_DS_HEAD.ds_head2branch AS pod_branch_row_id,
	ISNULL(dbo.TBL_BRANCH.branch_name,'') AS pod_branch_name,
	B.lr_frm2branch AS lr_branch_row_id,
	ISNULL(POD_LR_BRANCH.branch_name,'') AS lr_branch_name,
	ISNULL(CONVERT(VARCHAR(10),dbo.TBL_ds_HEAD.ds_date , 105),'')  AS entry_date,
    isnull(cntct.salutation+cntct.fname+cntct.mname+cntct.lname,'') as reciever_name,
	isnull(A.is_clean,'') as clean_flag,
	isnull(A.arr_date,'') as submission_date,
    ISNULL(CONVERT(VARCHAR(10), A.del_date , 105),'')  AS del_date,
    isnull(dbo.TBL_ds_HEAD.ds_ref,'') AS pod_ref,
    isnull(C.name,'') AS status,
    isnull(dbo.TBL_BRANCH.branch_name,'') AS branch,
    B.lr_id AS lrno,
    isnull(B.reference_no,'') AS reference_no,
   isnull( A.remarks,'') AS remarks,
	 dbo.TBL_ds_HEAD.row_id as pod_row_id
FROM dbo.TBL_POD_DETAILS AS A WITH (NOLOCK)

INNER JOIN dbo.TBL_ds_HEAD WITH (NOLOCK)
    ON A.pod_details2ds_head = dbo.TBL_ds_HEAD.row_id

left JOIN dbo.TBL_BRANCH WITH (NOLOCK)
    ON dbo.TBL_DS_HEAD.ds_head2branch = dbo.TBL_BRANCH.row_id

LEFT JOIN dbo.TBL_LR_HEAD AS B WITH (NOLOCK)
    ON A.pod_lr2lr_head = B.row_id

LEFT JOIN dbo.TBL_BRANCH POD_LR_BRANCH WITH (NOLOCK)
    ON POD_LR_BRANCH.row_id = B.lr_frm2branch

LEFT JOIN dbo.TBL_APP_LIST_ELM AS C WITH (NOLOCK)
    ON A.pod_status2app_elm = C.row_id

	left Join TBL_CONTACT cntct with(nolock) On cntct.row_id = A.pod_receiver2contact

WHERE B.row_id IN (SELECT lrrowid FROM @lrrowid)

	select 
	fmd.row_id as firstmile_row_id,
	fmd.fm_from2branch as document_branch_row_id,
	isnull(brnch.branch_name,'') as document_branch_name,
	fmd.fm_from2branch as firstmile_branch_row_id,
	isnull(brnch.branch_name,'') as firstmile_branch_name,
	isnull(fmd.firstmile_no,'') as doc_id,
	isnull(vm.rto_no,'') as vehicle_no,
	isnull(vty.type_id,'') as vehicle_type,
	isnull(bcst.cust_name,'') as vendor_name,
	isnull(fmd.drivername,'') as driver_name,
	isnull(fmd.contactno,'') as driver_contact_no,
	isnull(brnch.branch_name,'') as from_branch_name,
	isnull(alm.name,'') as status,
	isnull(fmd.createdatetime,'') as create_date,
	isnull(usr.login_id,'') as user_name
	from TBL_FIRSTMILE_HEAD fmd
	inner join TBL_FIRSTMILE_DET fmdet on fmdet.fm_det2fm_head = fmd.row_id
	left Join TBL_VEHICLE_MASTER vm with(nolock) On vm.row_id = fmd.fm_vehicle2vehicle
	left Join TBL_VEHICLE_TYPE vty with(nolock) On vty.row_id = vm.vehicle2vehicle_type
	left Join tbl_bus_cust bcst with(nolock) On bcst.row_id = fmd.vendor2bus_Cust
	left Join tbl_branch brnch with(nolock) On brnch.row_id = fmd.fm_from2branch
	left Join TBL_APP_LIST_ELM alm with(nolock) On alm.row_id = fmd.fm_status2app_elm
	left Join tbl_user usr with(nolock) On usr.row_id = fmd.fm_create2user
	WHERE fmdet.fm_det2lr_head IN (SELECT lrrowid FROM @lrrowid)

	select 
	larhead.row_id as lar_row_id,
	gdmhead.row_id as gdm_row_id,
	larhead.lar_unloaded2branch as lar_branch_row_id,
	isnull(branch.branch_name,'') as lar_branch_name,
	gdmhead.gdm_create2branch as gdm_branch_row_id,
	isnull(GDM_BRANCH.branch_name,'') as gdm_branch_name,
	isnull(larhead.lar_numer,'') as lar_number,
	isnull(larhead.create_dt,'') as doc_create_date,
	isnull(larhead.arrivaldate,'') as arrival_date,
	isnull(larhead.unloaddate,'') as unload_date,
	isnull(gdmhead.gdm_id,'') as gdm_no,
	isnull(branch.branch_name,'') as recieve_branch,
	isnull(aple.name,'') as delivery_type,
	isnull(larhead.create_dt,'') as created_date,
	isnull(usr.login_id,'') as user_name
	from TBL_LAR_HEAD larhead
	left Join tbl_gdm_head gdmhead with(nolock) On gdmhead.row_id = larhead.lar_gdm2gdm
	left Join tbl_branch branch with (nolock) On branch.row_id = larhead.lar_unloaded2branch
	left Join tbl_branch GDM_BRANCH with (nolock) On GDM_BRANCH.row_id = gdmhead.gdm_create2branch
	inner Join TBL_LAR_DETAILS lardetails with(nolock) On lardetails.lar_details2lar_head = larhead.row_id
	left Join TBL_GDM_DETAILS gdmdet with(nolock) On gdmdet.row_id = lardetails.lar_details2gdm_details
	left Join TBL_APP_LIST_ELM aple with(nolock) On aple.row_id = lardetails.lar_details_del_type2app_elm
	left Join tbl_user usr with(nolock) On usr.row_id = larhead.lar_created2user
	where gdmdet.lr_dispatched2lr_head IN (SELECT lrrowid FROM @lrrowid)

	select 
	larhead.row_id as lar_row_id,
	gdh.row_id as gdm_row_id,
	larhead.lar_unloaded2branch as lar_branch_row_id,
	isnull(LAR_BRANCH.branch_name,'') as lar_branch_name,
	gdh.gdm_create2branch as gdm_branch_row_id,
	isnull(GDM_EXTRA_BRANCH.branch_name,'') as gdm_branch_name,
	isnull(larhead.lar_numer,'') as lar_number,
	isnull(aple.name,'') as item,
	isnull(aple1.name,'') as packing_type,
	isnull(led.invoice_no,'') as invoice_no,
	isnull(lardet.ShortQuantity,'') as short_quantity,
	isnull(led.extra_qty,'') as extra_qty,
	isnull(gdh.gdm_id,'') as gdm_no,
	isnull(larhead.lar_numer,'') as lar_no,
	isnull(larhead.create_dt,'') as lar_create_date,
	isnull(usr.login_id,'') as user_name
	from TBL_LAR_EXTRA_DETAILS led
	left Join TBL_APP_LIST_ELM aple with(nolock) On aple.row_id = led.lar_extraitem2app_elm
	left Join TBL_APP_LIST_ELM aple1 with(nolock) On aple1.row_id = led.lar_extrapkgtype2app_elm
	inner Join TBL_LAR_HEAD larhead with(nolock) On larhead.row_id = led.lar_extra2lar_head
	inner Join TBL_LAR_DETAILS lardet  with(nolock) On lardet.lar_details2lar_head = larhead.row_id
	left Join TBL_GDM_HEAD gdh with(nolock) On gdh.row_id = led.lar_extra2gdm_head
	left Join tbl_branch LAR_BRANCH with(nolock) On LAR_BRANCH.row_id = larhead.lar_unloaded2branch
	left Join tbl_branch GDM_EXTRA_BRANCH with(nolock) On GDM_EXTRA_BRANCH.row_id = gdh.gdm_create2branch
	left Join tbl_user usr with(nolock) On usr.row_id = larhead.lar_created2user
	Where
	led.lar_extra2lr_head IN (SELECT lrrowid FROM @lrrowid)
	--drs details
	select 
	temphd.row_id as drs_row_id,
	temphd.ts_from2branch as document_branch_row_id,
	isnull(brnch.branch_name,'') as document_branch_name,
	temphd.ts_from2branch as drs_branch_row_id,
	isnull(brnch.branch_name,'') as drs_branch_name,
	isnull(temphd.temposheet_no,'') as drs_no,
	isnull(temphd.createdatetime,'') as date,
	isnull(brnch.branch_name,'') as branch_name,
	isnull(vm.rto_no,'') as vehicle_no,
	isnull(bcst.cust_name,'') as vendor,
	isnull(temphd.drivername,'') as driver_name,
	isnull(temphd.contactno,'') as driver_no,
	chalh.row_id as cash_inv_row_id,
	chalh.chal_createdby2branch as cash_memo_branch_row_id,
	isnull(CASH_MEMO_BRANCH.branch_name,'') as cash_memo_branch_name,
	isnull(chalh.challen_id,'') as cash_inv_no,
	isnull(chalh.create_dt,'') as create_date,
	sth.row_id as settlement_row_id,
	sth.set_createdby2branch as settlement_branch_row_id,
	isnull(SETTLEMENT_BRANCH.branch_name,'') as settlement_branch_name,
	isnull(sth.settlement_no,'') as settlement_no,
	isnull(apl.name,'') as reciept_status,
	isnull(std.transaction_date,'') as reciept_date,
	isnull(std.CSAMOUNT,'') as lr_amount,
	isnull(std.Total_Received_Amount,'') as recieved_amount,
	isnull(std.Deduction,'') as deduction,
	isnull(std.TDS,'') as tds,
	isnull(sth.set_createdby2user,'') as user_name,
	isnull(sth.entry_date,'') as entry_date
	from TBL_TEMPOSHEET_HEAD temphd
	left Join TBL_BRANCH brnch with(nolock) On brnch.row_id = temphd.ts_from2branch
	left Join TBL_VEHICLE_MASTER vm with(nolock) On vm.row_id = temphd.ts_vehicle2vehicle
	left Join tbl_bus_cust bcst with(nolock) On bcst.row_id = temphd.vendor2bus_Cust
	left Join TBL_TEMPOSHEET_DET tmpdt with(nolock) On tmpdt.ts_det2ts_head =  temphd.row_id
	left Join TBL_CHALLEN_HEAD chalh with(nolock) On tmpdt.ts_challen2challen_head = chalh.row_id
	left Join TBL_Settlement_Head sth with(nolock) On sth.set_for2ts_head = temphd.row_id
	left Join TBL_BRANCH CASH_MEMO_BRANCH with(nolock) On CASH_MEMO_BRANCH.row_id = chalh.chal_createdby2branch
	left Join TBL_BRANCH SETTLEMENT_BRANCH with(nolock) On SETTLEMENT_BRANCH.row_id = sth.set_createdby2branch
	left Join tbl_settlement_detail std with(nolock) On std.set_for2st_head = sth.row_id
	left Join tbl_app_list_elm apl with(nolock) On apl.row_id = std.payment_status2app_elm
	where tmpdt.ts_det2lr_head IN (SELECT lrrowid FROM @lrrowid)
	--cash memo
		select 
	isnull(chds.row_id,0) as cm_row_id,
	isnull(chds.challen_id,'') as challen_id,
	isnull(chds.create_dt,'') as create_date,
	isnull(brnch.branch_name,'') as branch_name,
	isnull(chds.total_amount,'') as total_amount,
	isnull(applst.name,'') as rec_mode,
	isnull(chds.Total_received_Amount,'') as received_amount,
	isnull(chds.Deduction,'') as deduction,
	isnull(chds.TDS,'') as tds,
	isnull(usr.login_id,'') as user_name,
	isnull(chdt.AdditionalCharges,'') as extra

	from TBL_CHALLEN_HEAD_SALES chds
	left Join tbl_branch brnch with(nolock) On brnch.row_id = chds.chal_createdby2branch
	left Join TBL_APP_LIST_ELM applst with(nolock) On applst.row_id = chds.receiptmode2AppElm
	left Join tbl_user usr with(nolock) On usr.row_id = chds.chal_createdby2user
	left join TBL_CHALLEN_DETAILS_SALES chdt with(nolock) On chdt.chal_for2chal_head = chds.row_id
	Where chdt.chal_for2challr_head IN (SELECT lrrowid FROM @lrrowid)
	and chds.chal_sale_sub_type = 'CS'

	--credit invoice
	SELECT   
    c.challen_id AS billno,
	ISNULL(CONVERT(VARCHAR(10), c.create_dt , 105),'') AS billdate,
    bc.cust_name AS billing_party,
    SUM(chr.amount) AS billamount,
    lr.lr_id AS lrno,
	lr.row_id as lr_row_id,
    0 AS recvdamt,
   isnull( lr.reference_no,'') AS reference_no,
    b.branch_name AS billing_branch,
    u.login_id AS userid,
    'REGULAR BILL' AS bil_type,
    '' AS description,
	c.row_id as bill_row_id

FROM tbl_challen_head_sales c WITH (NOLOCK)
LEFT JOIN TBL_CHALLEN_DETAILS_SALES det ON det.chal_for2chal_head = c.row_id
LEFT JOIN TBL_LR_HEAD lr ON det.chal_for2challr_head = lr.row_id
LEFT JOIN TBL_LR_CHARGES chr ON chr.lr_chrg_item2lr_head = lr.row_id
LEFT JOIN TBL_BRANCH b ON c.chal_createdby2branch = b.row_id
LEFT JOIN TBL_USER u ON c.chal_createdby2user = u.row_id
LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = c.chal_for2bus_cust 


WHERE lr.row_id IN (SELECT lrrowid FROM @lrrowid) and c.chal_sale_sub_type = 'CR' 

GROUP BY 
    c.challen_id,
    c.create_dt,
    bc.cust_name,
    lr.lr_id,
	lr.row_id,
    lr.reference_no,
    b.branch_name,
    u.login_id,
	c.row_id 

SELECT
    trans.row_id AS transfer_row_id,
    ISNULL(trans.transferno, '') AS transferno,
    ISNULL(CONVERT(VARCHAR(10), trans.transdate, 105), '') AS transdate,
    trans.trans_from_1br2branch AS stock_transfer_branch_row_id,
    ISNULL(frBr.branch_name, '') AS stock_transfer_branch_name,
    ISNULL(frBr.branch_name, '') AS from_branch,
    ISNULL(toBr.branch_name, '') AS to_branch,
    ISNULL(vehi.rto_no, '') AS vehicle_no,
    lrHed.row_id AS lr_row_id,
    ISNULL(lrHed.lr_id, '') AS lrno,
    lrHed.lr_frm2branch AS lr_branch_row_id,
    ISNULL(lrBr.branch_name, '') AS lr_branch_name,
    ISNULL(usern.login_id, '') AS created_user
FROM TBL_TRANSFER_HEAD trans WITH (NOLOCK)
INNER JOIN TBL_TRANSFER_DETAILS det WITH (NOLOCK)
    ON det.transdet2transfer_head = trans.row_id
INNER JOIN TBL_LR_HEAD lrHed WITH (NOLOCK)
    ON lrHed.row_id = det.transdet2lr_head
LEFT JOIN TBL_BRANCH frBr WITH (NOLOCK)
    ON frBr.row_id = trans.trans_from_1br2branch
LEFT JOIN TBL_BRANCH toBr WITH (NOLOCK)
    ON toBr.row_id = trans.trans_to_br2branch
LEFT JOIN TBL_BRANCH lrBr WITH (NOLOCK)
    ON lrBr.row_id = lrHed.lr_frm2branch
LEFT JOIN TBL_USER usern WITH (NOLOCK)
    ON trans.trans_create2user = usern.row_id
LEFT JOIN TBL_VEHICLE_MASTER vehi WITH (NOLOCK)
    ON trans.trans_vehicle2vehicle = vehi.row_id
WHERE det.transdet2lr_head IN (SELECT lrrowid FROM @lrrowid)

END
