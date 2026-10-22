IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_tracking' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_tracking;
END
GO
create PROCEDURE lgt_sp_tracking --       lgt_sp_tracking '55904'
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
isnull(collsts.name,'') as CollectionStatus,
ISNULL(CONVERT(VARCHAR(10), l.creation_dt, 105),'') AS lr_date,
Isnull(l.ConsignorMobileNo,'') as consignor_mobile_no,
Isnull(l.ConsigneeMobileNo,'') as consignee_mobile_no,
ISNULL(Party.ConsignorName,'') AS consignor,
ISNULL(Party.ConsigneeName,'') AS consignee,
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
ISNULL(lrsts.name, '') as updated_status,
ISNULL(CASE WHEN dm.name ='Delivered' THEN dm.name ELSE '' END,'') AS delivery_mark,
--CASE 
--    WHEN ISNULL(l.is_pod_upload,0)=0 THEN 'NO' 
--    ELSE 'YES' 
--END AS is_pod_upload,

isnull(l.is_pod_upload,0) as is_pod_upload,
isnull(l.is_pod_created,0) as is_pod_created,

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
l.row_id as lr_row_id,
isnull(usr.login_id,'') as user_name,
isnull(l.entry_date,'') as entry_date
FROM dbo.TBL_LR_HEAD l
INNER JOIN @lrrowid r ON r.lrrowid = l.row_id

LEFT JOIN TBL_POD_DETAILS pod ON pod.pod_lr2lr_head=l.row_id
LEFT JOIN TBL_APP_LIST_ELM pods ON pod.pod_status2app_elm=pods.row_id
LEFT JOIN TBL_APP_LIST_ELM dm ON dm.row_id=l.lr_ops_status2app_elm
Left Join tbl_user usr On usr.row_id = l.lr_create2user
INNER JOIN dbo.TBL_BRANCH offi ON l.lr_frm2branch = offi.row_id
LEFT JOIN dbo.TBL_BRANCH tost ON l.lr_to2branch = tost.row_id
INNER JOIN dbo.TBL_BRANCH ON l.lr_current_br2site = dbo.TBL_BRANCH.row_id
LEFT JOIN dbo.TBL_APP_LIST_ELM collsts ON l.lr_coll_status2app_elm = collsts.row_id
LEFT JOIN dbo.TBL_APP_LIST_ELM TBL_APP_LIST_ELM_2 ON l.lr_payment_type2app_elm = TBL_APP_LIST_ELM_2.row_id
LEFT JOIN dbo.TBL_BUS_CUST BPRTY ON l.lr_billingparty2bc_cust = BPRTY.row_id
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
LEFT JOIN TBL_APP_LIST_ELM lrsts ON lrsts.row_id = l.lr_ops_status2app_elm

SELECT
    ISNULL(LHS.row_id,0) AS lhs_row_id,
    ISNULL(sts.name,'') AS lhs_status,
    ISNULL(LHS.lhs_no,'') AS lhs_no,
    ISNULL(CONVERT(VARCHAR(10), LHS.create_dt, 105),'') AS lhs_date,
    ISNULL(CONVERT(VARCHAR(10), LHS.entry_date, 105),'') AS entry_date,
    ISNULL(CONVERT(VARCHAR(10), LHS.create_dt, 105),'') AS lhs_create_date,

    ISNULL(VEH.rto_no,'') AS vehicle_no,
    ISNULL(vty.type_id,'') AS vehicle_type,
    ISNULL(bcst.cust_name,'') AS vendor_name,
    ISNULL(LHS.driver_contact,'') AS driver_contact_no,

    ISNULL(brnch.branch_name,'') AS lhs_from_branch,
    ISNULL(branch.branch_name,'') AS lhs_to_branch,
    ISNULL(CAST(LHS.lhs_weight AS VARCHAR(20)),'') AS lhs_weight,

    ISNULL(FROM_BR.branch_name,'') AS from_branch,

    ISNULL(
        CASE
            WHEN FINBR.branch_name IS NULL
                THEN FINAR.name
            ELSE FINBR.branch_name
        END,''
    ) AS to_branch,

    gdm.row_id AS gdm_no_row_id,
    ISNULL(GDM.gdm_id,'') AS gdm_no,
    ISNULL(CONVERT(VARCHAR(10), GDM.create_date, 105),'') AS gdm_date,

    ISNULL(GDM_FROM.branch_name,'') AS gdm_from,

    ISNULL(
        CASE
            WHEN GDM.gdm_from_br2branch = GDM.gdm_to_br2branch
                THEN ISNULL(DELAREA.name,'') + ' - ' + ISNULL(CONCITY.city_name,'')
            ELSE TO_BR.branch_name
        END,''
    ) AS gdm_to,

   ISNULL(
    CASE 
        WHEN LHS.row_id IS NOT NULL 
            THEN USR.login_id
        ELSE GDM_USR.login_id
    END
,'') AS user_name,
    ISNULL(LR.reference_no,'') AS reference_no,
    ISNULL(LHS.remarks,'') AS remarks,

    ISNULL(
        lhsfb.branch_id + '-' +
        STUFF(
        (
            SELECT '-' + b.branch_id
            FROM TBL_LHS_ROUTE lhr WITH(NOLOCK)
            INNER JOIN TBL_BRANCH b WITH(NOLOCK)
                ON b.row_id = lhr.lhs_via_br_2branches
            WHERE LHS.row_id = lhr.lhs_route2lhs_head
            ORDER BY seq_no
            FOR XML PATH('')
        ),1,1,'')
    ,'') AS routelist,

    ISNULL(LR.lr_id,'') AS gc_no,
    LR.row_id AS lr_row_id

FROM dbo.TBL_GDM_HEAD GDM WITH(NOLOCK)

INNER JOIN dbo.TBL_GDM_DETAILS GD WITH(NOLOCK)
ON GD.gdm_det2gdm_head = GDM.row_id

INNER JOIN dbo.TBL_LR_HEAD LR WITH(NOLOCK)
ON LR.row_id = GD.lr_dispatched2lr_head

/* LHS IS OPTIONAL */
LEFT JOIN dbo.TBL_LHS_DET LDET WITH(NOLOCK)
    ON GDM.row_id = LDET.lhs_gdm2gdm_head

LEFT JOIN dbo.TBL_LHS_HEAD LHS WITH(NOLOCK)
    ON LDET.lhs_det2lhs_head = LHS.row_id

INNER JOIN TBL_BRANCH GDM_BRANCH WITH(NOLOCK)
ON GDM_BRANCH.row_id = GDM.gdm_from_br2branch

LEFT JOIN dbo.TBL_VEHICLE_MASTER VEH WITH(NOLOCK)
    ON VEH.row_id = LHS.veh_no2vehicle_master

LEFT JOIN dbo.TBL_BRANCH FROM_BR WITH(NOLOCK)
    ON FROM_BR.row_id = GDM.gdm_from_br2branch

LEFT JOIN dbo.TBL_BRANCH TO_BR WITH(NOLOCK)
    ON TO_BR.row_id = GDM.gdm_to_br2branch

LEFT JOIN dbo.TBL_BRANCH GDM_FROM WITH(NOLOCK)
    ON GDM_FROM.row_id = GDM.gdm_from_br2branch

LEFT JOIN dbo.TBL_USER USR WITH(NOLOCK)
    ON LHS.lhs_create2user = USR.row_id

LEFT JOIN dbo.TBL_USER GDM_USR WITH(NOLOCK)
ON GDM.gdm_create2user = GDM_USR.row_id

LEFT JOIN TBL_BRANCH brnch WITH(NOLOCK)
    ON brnch.row_id = LHS.lhs_org_br2branch

LEFT JOIN TBL_BRANCH branch WITH(NOLOCK)
    ON branch.row_id = LHS.lhs_final_br2branch

LEFT JOIN dbo.TBL_BRANCH lhsfb WITH(NOLOCK)
    ON lhsfb.row_id = LHS.lhs_org_br2branch

LEFT JOIN tbl_branch FINBR WITH(NOLOCK)
    ON FINBR.row_id = LHS.lhs_final_br2branch

LEFT JOIN tbl_Area FINAR WITH(NOLOCK)
    ON FINAR.row_id = LHS.LHS_To_Area2Area

LEFT JOIN TBL_City CONCITY WITH(NOLOCK)
    ON CONCITY.row_id = LR.lr_tocity

LEFT JOIN tbl_app_list_elm sts WITH(NOLOCK)
    ON sts.row_id = LHS.lhs_status2app_elm

LEFT JOIN tbl_Area DELAREA WITH(NOLOCK)
    ON DELAREA.row_id = LR.lr_del_area2area

LEFT JOIN TBL_VEHICLE_TYPE vty WITH(NOLOCK)
    ON vty.row_id = LHS.lhs_veh_type2vehicle_type

LEFT JOIN tbl_bus_cust bcst WITH(NOLOCK)
    ON bcst.row_id = LHS.lhs_veh_vendor2bus_cust

WHERE 
(
    (@dktId <> '' AND LR.lr_id = @dktId)
    OR
    (@refNo <> '' AND LR.reference_no = @refNo)
)

and GDM.gdm_from_br2branch = LHS.lhs_org_br2branch

ORDER BY LHS.create_dt DESC

SELECT 
    isnull(head.ds_id ,'')AS pod_no,
	ISNULL(CONVERT(VARCHAR(10),head.ds_date , 105),'')  AS entry_date,
    isnull(cntct.salutation+cntct.fname+cntct.mname+cntct.lname,'') as reciever_name,
	isnull(A.is_clean,'') as clean_flag,
	isnull(A.arr_date,'') as submission_date,
    ISNULL(CONVERT(VARCHAR(10), A.del_date , 105),'')  AS del_date,
    isnull(head.ds_ref,'') AS pod_ref,
    isnull(C.name,'') AS status,
    isnull(brc.branch_name,'') AS branch,
	lr.row_id as lr_row_id,
    lr.lr_id AS lrno,
    isnull(lr.reference_no,'') AS reference_no,
    isnull( A.remarks,'') AS remarks,
    head.row_id as pod_row_id

FROM dbo.TBL_POD_DETAILS A WITH (NOLOCK)

left JOIN TBL_ds_HEAD head WITH (NOLOCK) ON A.pod_details2ds_head = head.row_id
left JOIN TBL_BRANCH brc WITH (NOLOCK)  ON head.ds_head2branch = brc.row_id
LEFT JOIN TBL_LR_HEAD lr WITH (NOLOCK) ON A.pod_lr2lr_head = lr.row_id
LEFT JOIN dbo.TBL_APP_LIST_ELM C WITH (NOLOCK) ON A.pod_status2app_elm = C.row_id
left Join TBL_CONTACT cntct with(nolock) On cntct.row_id = A.pod_receiver2contact

WHERE lr.lr_id = @dktId

    --(
    --    (@dktId IS NOT NULL AND LEN(@dktId) > 4 AND B.lr_id = @dktId)
    --    OR
    --    (@refNo IS NOT NULL AND LEN(@refNo) > 3 AND B.reference_no = @refNo)
    --)

	select 
	fmd.row_id,
	isnull(fmd.temposheet_no,'') as doc_id,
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
	inner join TBL_FIRSTMILE_DET fmdet on fmdet.ts_det2ts_head = fmd.row_id
	left Join TBL_VEHICLE_MASTER vm with(nolock) On vm.row_id = fmd.ts_vehicle2vehicle
	left Join TBL_VEHICLE_TYPE vty with(nolock) On vty.row_id = vm.vehicle2vehicle_type
	left Join tbl_bus_cust bcst with(nolock) On bcst.row_id = fmd.vendor2bus_Cust
	left Join tbl_branch brnch with(nolock) On brnch.row_id = fmd.ts_from2branch
	left Join TBL_APP_LIST_ELM alm with(nolock) On alm.row_id = fmd.ts_status2app_elm
	left Join tbl_user usr with(nolock) On usr.row_id = fmd.ts_create2user
	WHERE fmdet.ts_det2lr_head = (select row_id from tbl_lr_head where lr_id = @dktId)

	select 
	larhead.row_id as lar_row_id,
	isnull(larhead.lar_numer,'') as lar_number,
	isnull(larhead.create_dt,'') as doc_create_date,
	isnull(larhead.arrivaldate,'') as arrival_date,
	isnull(larhead.unloaddate,'') as unload_date,
	gdmhead.row_id as gdm_row_id,
	isnull(gdmhead.gdm_id,'') as gdm_no,
	isnull(branch.branch_name,'') as recieve_branch,
	isnull(aple.name,'') as delivery_type,
	isnull(larhead.create_dt,'') as created_date,
	isnull(usr.login_id,'') as user_name
	from TBL_LAR_HEAD larhead
	left Join tbl_gdm_head gdmhead with(nolock) On gdmhead.row_id = larhead.lar_gdm2gdm
	left Join tbl_branch branch with (nolock) On branch.row_id = larhead.lar_unloaded2branch
	inner Join TBL_LAR_DETAILS lardetails with(nolock) On lardetails.lar_details2lar_head = larhead.row_id
	left Join TBL_GDM_DETAILS gdmdet with(nolock) On gdmdet.row_id = lardetails.lar_details2gdm_details
	left Join TBL_APP_LIST_ELM aple with(nolock) On aple.row_id = lardetails.lar_details_del_type2app_elm
	left Join tbl_user usr with(nolock) On usr.row_id = larhead.lar_created2user
	where gdmdet.lr_dispatched2lr_head = (select row_id from tbl_lr_head where lr_id = @dktId)

	select 
	larhead.row_id as lar_row_id,
	isnull(larhead.lar_numer,'') as lar_number,
	isnull(aple.name,'') as item,
	isnull(aple1.name,'') as packing_type,
	isnull(led.invoice_no,'') as invoice_no,
	isnull(lardet.ShortQuantity,'') as short_quantity,
	isnull(led.extra_qty,'') as extra_qty,
	gdh.row_id as gdm_row_id,
	isnull(gdh.gdm_id,'') as gdm_no,
	isnull(larhead.create_dt,'') as lar_create_date,
	isnull(usr.login_id,'') as user_name
	from TBL_LAR_EXTRA_DETAILS led
	left Join TBL_APP_LIST_ELM aple with(nolock) On aple.row_id = led.lar_extraitem2app_elm
	left Join TBL_APP_LIST_ELM aple1 with(nolock) On aple1.row_id = led.lar_extrapkgtype2app_elm
	inner Join TBL_LAR_HEAD larhead with(nolock) On larhead.row_id = led.lar_extra2lar_head
	inner Join TBL_LAR_DETAILS lardet  with(nolock) On lardet.lar_details2lar_head = larhead.row_id
	left Join TBL_GDM_HEAD gdh with(nolock) On gdh.row_id = led.lar_extra2gdm_head
	left Join tbl_user usr with(nolock) On usr.row_id = larhead.lar_created2user
	Where
	led.lar_extra2lr_head = (Select row_id from tbl_lr_head where lr_id = @dktId)

	select 
	temphd.row_id as drs_row_id,
	isnull(temphd.temposheet_no,'') as drs_no,
	isnull(temphd.createdatetime,'') as date,
	isnull(brnch.branch_name,'') as branch_name,
	isnull(vm.rto_no,'') as vehicle_no,
	isnull(bcst.cust_name,'') as vendor,
	isnull(temphd.drivername,'') as driver_name,
	isnull(temphd.contactno,'') as driver_no,
	isnull(chalh.challen_id,'') as cash_inv_no,
	isnull(chalh.create_dt,'') as create_date,
	isnull(sth.settlement_no,'') as settlement_no,
	isnull(apl.name,'') as reciept_status,
	isnull(std.transaction_date,'') as reciept_date,
	isnull(std.CSAMOUNT,'') as lr_amount,
	isnull(std.Total_Received_Amount,'') as recieved_amount,
	isnull(std.Deduction,'') as deduction,
	isnull(std.TDS,'') as tds,
	isnull(usr.login_id,'') as user_name,
	isnull(sth.entry_date,'') as entry_date
	from TBL_TEMPOSHEET_HEAD temphd
	left Join TBL_BRANCH brnch with(nolock) On brnch.row_id = temphd.ts_from2branch
	left Join TBL_VEHICLE_MASTER vm with(nolock) On vm.row_id = temphd.ts_vehicle2vehicle
	left Join tbl_bus_cust bcst with(nolock) On bcst.row_id = temphd.vendor2bus_Cust
	left Join TBL_TEMPOSHEET_DET tmpdt with(nolock) On tmpdt.ts_det2ts_head =  temphd.row_id
	left Join TBL_CHALLEN_HEAD chalh with(nolock) On tmpdt.ts_challen2challen_head = chalh.row_id
	left Join TBL_Settlement_Head sth with(nolock) On sth.set_for2ts_head = temphd.row_id
	left Join TBL_USER usr with(nolock) On sth.set_createdby2user = usr.row_id
	left Join tbl_settlement_detail std with(nolock) On std.set_for2st_head = sth.row_id
	left Join tbl_app_list_elm apl with(nolock) On apl.row_id = std.payment_status2app_elm
	where tmpdt.ts_det2lr_head  = (select row_id from tbl_lr_head where lr_id = @dktId)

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
	Where chdt.chal_for2challr_head = (select row_id from tbl_lr_head where lr_id = @dktId)
	and chds.chal_sale_sub_type = 'CS'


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


--INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
--INNER JOIN dbo.TBL_LR_CHARGES chr WITH (NOLOCK)
--    ON lr.row_id = chr.lr_chrg_item2lr_head

--INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES c WITH (NOLOCK)
--    ON chr.lr_chrg_challan2challen = c.row_id

--    ON dbo.TBL_BUS_CUST.row_id = c.chal_for2bus_cust

--INNER JOIN TBL_BRANCH b WITH (NOLOCK)
--    ON b.row_id = c.chal_createdby2branch

--INNER JOIN TBL_USER u WITH (NOLOCK)
--    ON u.row_id = c.chal_createdby2user

--INNER JOIN dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
--    ON dbo.TBL_APP_LIST_ELM.row_id = C.chal_type2app_elm  
--    AND dbo.TBL_APP_LIST_ELM.elm_ref = 'CREDITINVOICE'

WHERE lr.lr_id = @dktId and c.chal_sale_sub_type = 'CR' 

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

END