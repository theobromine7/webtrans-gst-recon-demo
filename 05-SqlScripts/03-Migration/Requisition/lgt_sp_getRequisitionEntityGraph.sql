
IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getRequisitionEntityGraph') 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getRequisitionEntityGraph;
END
GO
--lgt_sp_getRequisitionEntityGraph 2280 
CREATE PROCEDURE lgt_sp_getRequisitionEntityGraph  
    @nEntityRowId INT = NULL  
AS  
BEGIN  
    SET NOCOUNT ON;  

/* ============================================================
   ====================== REQUISITION HEAD ====================
   ============================================================ */

SELECT  
        r.row_id,
        r.jobcard2head,
        r.jobcard2head AS JobCardNo_Code,
        jc.job_no AS JobCardNo_Text,

        r.req_no,
        r.requisition_date,

        r.req2created_branch AS CreatedBranch_Code,
        br.branch_name AS CreatedBranch_Text,

        r.req_status2app_list_elm AS ReqStatusId_Code,
        reqsts.name AS ReqStatusId_Text,

        r.createdIP,
        r.updatedIP,

        r.createdby_user AS CreatedByUser_Code,
        cu.login_id AS CreatedByUser_Text,

        r.create_date,

        r.updatedby_user AS UpdatedByUser_Code,
        uu.login_id AS UpdatedByUser_Text,

        r.update_date,
        r.remarks,

        r.updatedby_branch AS UpdatedByBranch_Code,
        ubr.branch_name AS UpdatedByBranch_Text,

        --jc.vehicle2vehicle AS VehicleNo_Code,
        --vm.rto_no AS VehicleNo_Text,
		r.vehicle2vehicle AS VehicleNo_Code,
        vmm.rto_no AS VehicleNo_Text,r.approved_date,r.approvedby_user ApprovedByUser_Code,
		(select top 1 login_id from TBL_USER where row_id=r.approvedby_user) ApprovedByUser_Text,

        --ph.row_id AS PoNumber_Code,
        --ph.po_number AS PoNumber_Text,

        --ph.po_status2app_list_elm AS POStatusId_Code,
        --poststs.name AS POStatusId_Text 
		
		r.requisition2jobcard AS JobCard_Code,
        jc1.job_no AS JobCard_Text

FROM Tbl_REQUISITION_HEAD r  

LEFT JOIN TBL_JOBCARD_HEAD jc ON jc.row_id = r.jobcard2head 
LEFT JOIN TBL_JOBCARD_HEAD jc1 ON jc1.row_id = r.requisition2jobcard  

LEFT JOIN TBL_BRANCH br  ON br.row_id = r.req2created_branch  
LEFT JOIN TBL_BRANCH ubr ON ubr.row_id = r.updatedby_branch  
LEFT JOIN TBL_USER cu ON cu.row_id = r.createdby_user  
LEFT JOIN TBL_USER uu  ON uu.row_id = r.updatedby_user  
LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = jc.vehicle2vehicle  
LEFT JOIN TBL_VEHICLE_MASTER vmm ON vmm.row_id =r.vehicle2vehicle 
LEFT JOIN TBL_APP_LIST_ELM reqsts ON reqsts.row_id = r.req_status2app_list_elm

--LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph 
--    ON ph.req_no = r.req_no  

--LEFT JOIN TBL_APP_LIST_ELM poststs
--    ON poststs.row_id = ph.po_status2app_list_elm

WHERE r.row_id = @nEntityRowId;


/* ============================================================
   ===================== REQUISITION DETAILS ==================
   ============================================================ */

SELECT  
        rd.row_id,
        rd.req_det2jobcard_head,
        rd.req_det2req_head,
        rd.IsBillable,
        ISNULL(inve.AvailableQty, 0) AS AvailableQty,
        rd.item_desc,
        rd.req_det2partno AS PartNo_Code,
        itm.Part_no AS PartNo_Text,
        rd.remarks,
		rd.specifications,
        rd.quantity,
        rd.issue_quantity,
        inv.rate,
        rd.amount,
        rd.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
        detsts.name AS ReqDetailStatus_Text,
        itm.Unit2unit AS UnitId_Code,
        unit.name AS UnitId_Text,
        nat.row_id AS ItemNature_Code,
        nat.name AS ItemNature_Text,
        stock.status2app_elm AS ReqDetailStockStatus_Code,
        stocksts.name AS ReqDetailStockStatus_Text,
        rh.req_status2app_list_elm AS RequisionStatus_Code,
        rhsts.name AS RequisionStatus_Text,
		 ph.row_id AS PoNumber_Code,
        ph.po_number AS PoNumber_Text,
        ph.po_status2app_list_elm AS POStatusId_Code,
        poststs.name AS POStatusId_Text , 
		ph.row_id2supplier AS SupplierId_Code,
	    BC.cust_name AS SupplierId_Text,rd.inventory_item_row_ids,
		rd.attachment_id,
		rh.req_status2app_list_elm AS ReqStatusId_Code,(SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM 
      WHERE row_id = rh.req_status2app_list_elm) AS ReqStatusId_Text


FROM Tbl_REQUISITION_DETAILS rd  

INNER JOIN Tbl_REQUISITION_HEAD rh 
    ON rh.row_id = rd.req_det2req_head
--	LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph   ON ph.req_no = rh.req_no  
--LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph 
--ON ph.row_id = (
--    SELECT TOP 1 row_id
--    FROM TBL_PURCHASE_ORDER_HEAD
--    WHERE req_no = rh.req_no
--    ORDER BY row_id 
--)
LEFT JOIN TBL_PURCHASE_ORDER_DETAILS pod ON pod.req_detailrow_id2purchase_det = rd.row_id
LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph ON ph.row_id = pod.row_id2purchase_order_head
left JOIN TBL_BUS_CUST BC with (nolock) on BC.row_id = ph.row_id2supplier
LEFT JOIN TBL_APP_LIST_ELM poststs ON poststs.row_id = ph.po_status2app_list_elm

/* ===== Latest Non-Null Inventory Rate ===== */
OUTER APPLY
(
    SELECT TOP 1 rate
    FROM TBL_INVENTORY i
    WHERE i.stock_det2purchase_master = rd.req_det2partno
          AND i.rate IS NOT NULL
    ORDER BY i.row_id DESC
) inv

/* ===== Latest Stock Status ===== */
OUTER APPLY
(
    SELECT TOP 1 status2app_elm
    FROM tbl_inventory_StockBalance sb
    WHERE sb.Item2Item_purchase = rd.req_det2partno
    ORDER BY sb.row_id DESC
) stock

/* ===== Available Quantity Aggregation ===== */
LEFT JOIN (
    SELECT
        Item2Item_purchase,
        SUM(ISNULL(quantity,0)) AS AvailableQty
    FROM tbl_inventory_StockBalance
    GROUP BY Item2Item_purchase
) inve
    ON inve.Item2Item_purchase = rd.req_det2partno

LEFT JOIN TBL_ITEM_PURCHASE itm 
    ON itm.row_id = rd.req_det2partno

LEFT JOIN TBL_APP_LIST_ELM detsts
    ON detsts.row_id = rd.reqdet_status2app_list_elm

LEFT JOIN TBL_APP_LIST_ELM unit
    ON unit.row_id = itm.Unit2unit

LEFT JOIN TBL_APP_LIST_ELM nat
    ON nat.row_id = itm.ITEM_NATURE

LEFT JOIN TBL_APP_LIST_ELM stocksts
    ON stocksts.row_id = stock.status2app_elm

LEFT JOIN TBL_APP_LIST_ELM rhsts
    ON rhsts.row_id = rh.req_status2app_list_elm

WHERE rh.row_id = @nEntityRowId;

END
GO
