ALTER PROCEDURE lgt_sp_tracking --   lgt_sp_tracking '16MUM00000000008'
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
ISNULL(CONVERT(VARCHAR(10), l.creation_dt, 105),'') AS lr_date,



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

ISNULL(pods.name,'') AS pod_status,
l.row_id as lr_row_id

FROM dbo.TBL_LR_HEAD l
INNER JOIN @lrrowid r ON r.lrrowid = l.row_id

LEFT JOIN TBL_POD_DETAILS pod ON pod.pod_lr2lr_head=l.row_id
LEFT JOIN TBL_APP_LIST_ELM pods ON pod.pod_status2app_elm=pods.row_id
LEFT JOIN TBL_APP_LIST_ELM dm ON dm.row_id=l.lr_ops_status2app_elm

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
ISNULL(LHS.lhs_no,'') AS lhs_no,

ISNULL(CONVERT(VARCHAR(10), LHS.create_dt, 105),'') AS lhs_date,
 ISNULL(CONVERT(VARCHAR(10),LHS.entry_date, 105),'') AS entry_date,
 

ISNULL(VEH.rto_no,'') AS vehicle_no,

ISNULL(FROM_BR.branch_name,'') AS from_branch,

ISNULL(
    CASE 
        WHEN FINBR.branch_name IS NULL THEN FINAR.name
        ELSE FINBR.branch_name
    END,'') AS to_branch,

ISNULL(GDM.gdm_id,'') AS gdm_no,
ISNULL(CONVERT(VARCHAR(10), GDM.create_date, 105),'') AS gdm_date,
ISNULL(CONVERT(VARCHAR(10), GDM.entry_date, 105),'') AS gdm_entry_date,

ISNULL(GDM_FROM.branch_name,'') AS gdm_from,

ISNULL(
    CASE 
        WHEN GDM.gdm_from_br2branch = GDM.gdm_to_br2branch
            THEN ISNULL(DELAREA.name,'') + ' - ' + ISNULL(CONCITY.city_name,'')
        ELSE TO_BR.branch_name
    END,'') AS gdm_to,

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

ISNULL(LR.lr_id,'') AS gc_no,
LHS.row_id as lhs_row_id

FROM dbo.TBL_LR_HEAD LR WITH(NOLOCK)

INNER JOIN dbo.TBL_GDM_DETAILS GD WITH(NOLOCK)
    ON LR.row_id = GD.lr_dispatched2lr_head

INNER JOIN dbo.TBL_GDM_HEAD GDM WITH(NOLOCK)
    ON GD.gdm_det2gdm_head = GDM.row_id

INNER JOIN dbo.TBL_LHS_DET LDET WITH(NOLOCK)
    ON GDM.row_id = LDET.lhs_gdm2gdm_head

INNER JOIN dbo.TBL_LHS_HEAD LHS WITH(NOLOCK)
    ON LDET.lhs_det2lhs_head = LHS.row_id

LEFT JOIN dbo.TBL_VEHICLE_MASTER VEH WITH(NOLOCK)
    ON VEH.row_id = LHS.veh_no2vehicle_master

LEFT JOIN dbo.TBL_BRANCH FROM_BR WITH(NOLOCK)
    ON FROM_BR.row_id = LHS.lhs_org_br2branch

LEFT JOIN dbo.TBL_BRANCH TO_BR WITH(NOLOCK)
    ON TO_BR.row_id = GDM.gdm_to_br2branch

LEFT JOIN dbo.TBL_BRANCH GDM_FROM WITH(NOLOCK)
    ON GDM_FROM.row_id = GDM.gdm_from_br2branch

LEFT JOIN dbo.TBL_USER USR WITH(NOLOCK)
    ON LHS.lhs_create2user = USR.row_id

LEFT JOIN dbo.TBL_BRANCH lhsfb WITH(NOLOCK)
    ON lhsfb.row_id = LHS.lhs_org_br2branch

LEFT JOIN tbl_branch FINBR WITH(NOLOCK)
    ON FINBR.row_id = LHS.lhs_final_br2branch

LEFT JOIN tbl_Area FINAR WITH(NOLOCK)
    ON FINAR.row_id = LHS.LHS_To_Area2Area

LEFT JOIN TBL_City CONCITY WITH(NOLOCK)
    ON CONCITY.row_id = LR.lr_tocity

LEFT JOIN tbl_Area DELAREA WITH(NOLOCK)
    ON DELAREA.row_id = LR.lr_del_area2area


WHERE 
(
    (@dktId <> '' AND LR.lr_id = @dktId)
    OR
    (@refNo <> '' AND LR.reference_no = @refNo)
)

ORDER BY LHS.create_dt DESC

SELECT 
    isnull(dbo.TBL_ds_HEAD.ds_id ,'')AS pod_no,
	ISNULL(CONVERT(VARCHAR(10),dbo.TBL_ds_HEAD.ds_date , 105),'')  AS entry_date,
    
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

LEFT JOIN dbo.TBL_APP_LIST_ELM AS C WITH (NOLOCK)
    ON A.pod_status2app_elm = C.row_id

WHERE 
    (
        (@dktId IS NOT NULL AND LEN(@dktId) > 4 AND B.lr_id = @dktId)
        OR
        (@refNo IS NOT NULL AND LEN(@refNo) > 3 AND B.reference_no = @refNo)
    )


	SELECT   
    c.challen_id AS billno,
	ISNULL(CONVERT(VARCHAR(10), c.create_dt , 105),'') AS billdate,
     
    TBL_BUS_CUST.cust_name AS billing_party,
    SUM(TBL_LR_CHARGES.amount) AS billamount,
    dbo.TBL_LR_HEAD.lr_id AS lrno,
    0 AS recvdamt,
   isnull( dbo.TBL_LR_HEAD.reference_no,'') AS reference_no,
    b.branch_name AS billing_branch,
    u.login_id AS userid,
    'REGULAR BILL' AS bil_type,
    '' AS description,
	c.row_id as bill_row_id

FROM dbo.TBL_BUS_CUST WITH (NOLOCK)

INNER JOIN dbo.TBL_LR_HEAD WITH (NOLOCK)
INNER JOIN dbo.TBL_LR_CHARGES WITH (NOLOCK)
    ON dbo.TBL_LR_HEAD.row_id = dbo.TBL_LR_CHARGES.lr_chrg_item2lr_head

INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES c WITH (NOLOCK)
    ON dbo.TBL_LR_CHARGES.lr_chrg_challan2challen = c.row_id

    ON dbo.TBL_BUS_CUST.row_id = c.chal_for2bus_cust

INNER JOIN TBL_BRANCH b WITH (NOLOCK)
    ON b.row_id = c.chal_createdby2branch

INNER JOIN TBL_USER u WITH (NOLOCK)
    ON u.row_id = c.chal_createdby2user

INNER JOIN dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
    ON dbo.TBL_APP_LIST_ELM.row_id = C.chal_type2app_elm  
    AND dbo.TBL_APP_LIST_ELM.elm_ref = 'CREDITINVOICE'

WHERE dbo.TBL_LR_HEAD.lr_id = @dktId

GROUP BY 
    c.challen_id,
    c.create_dt,
    TBL_BUS_CUST.cust_name,
    dbo.TBL_LR_HEAD.lr_id,
    dbo.TBL_LR_HEAD.reference_no,
    b.branch_name,
    u.login_id,
	c.row_id 

END