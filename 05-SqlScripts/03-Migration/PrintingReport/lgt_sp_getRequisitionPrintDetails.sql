


IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getRequisitionPrintDetails') 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getRequisitionPrintDetails;
END
GO
--lgt_sp_getRequisitionPrintDetails 2114 
CREATE PROCEDURE lgt_sp_getRequisitionPrintDetails  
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
		isnull(jc.job_no,'') as JobCardNo,
        isnull(r.req_no,'') as req_no,
        isnull(r.requisition_date,'') as requisition_date,
		--isnull((SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = jc.vehicle2vehicle),'') AS VehicleNo_Text,
		isnull((SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = jc.trailer_no),'') AS TrailerNo_Text,
		isnull((select top 1 Model from TBL_VEHICLE_MASTER where row_id = jc.vehicle2vehicle),'') as VehicleModel_Text,
		isnull((select top 1 Make from TBL_VEHICLE_MASTER where row_id = jc.vehicle2vehicle),'') as VehicleMake_Text,
        r.req_status2app_list_elm AS ReqStatusId_Code,
        reqsts.name AS ReqStatusId_Text,
		isnull((select top 1 cust_name from tbl_bus_cust where row_id=jc.jobcard_cust2bc_cust),'') Customer_Text,
		--isnull((SELECT TOP 1 name FROM tbl_employee_mAster WHERE row_id =jc.assigned_to2user),'') AS AssignedTo_Text,
        

        r.createdby_user AS CreatedByUser_Code,
        cu.login_id AS CreatedByUser_Text,

        r.create_date,

        r.remarks,

       
        jc.vehicle2vehicle AS VehicleNo_Code,

        isnull(vm.rto_no,'') AS VehicleNo_Text,
		isnull((SELECT TOP 1 name FROM tbl_employee_mAster WHERE row_id = jc.assigned_to2user),'') AS AssignedTo_Text,
		isnull((jc.entry_datetime),'') as EntryDatetime,
        isnull((jc.out_datetime),'') as OutDatetime ,
        isnull(jc.odometer,'') as Running_Kms, isnull(jc.next_service_due,'') as NextServiceDue,isnull((jc.next_service_datetime),'') as NextServiceDateTime,
		isnull(jc.currency,'') AS Currency_Code,
		isnull((SELECT TOP 1 currency_symbol FROM TBL_CURRENCY WHERE row_id = jc.currency),'') AS CurrencySymbol,
		  isnull(r.approvedby_user ,'') as ApprovedBy_Code,
     isnull((select login_id from tbl_user where r.approvedby_user = row_id),'') as ApprovedBy_Text  

FROM Tbl_REQUISITION_HEAD r  

LEFT JOIN TBL_JOBCARD_HEAD jc  ON jc.row_id = r.jobcard2head  

LEFT JOIN TBL_BRANCH br  ON br.row_id = r.req2created_branch  

LEFT JOIN TBL_BRANCH ubr  ON ubr.row_id = r.updatedby_branch  

LEFT JOIN TBL_USER cu  ON cu.row_id = r.createdby_user  

LEFT JOIN TBL_USER uu  ON uu.row_id = r.updatedby_user  

LEFT JOIN TBL_VEHICLE_MASTER vm  ON vm.row_id = jc.vehicle2vehicle  

LEFT JOIN TBL_APP_LIST_ELM reqsts ON reqsts.row_id = r.req_status2app_list_elm

LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph  ON ph.req_no = r.req_no  

LEFT JOIN TBL_APP_LIST_ELM poststs ON poststs.row_id = ph.po_status2app_list_elm

WHERE r.row_id = @nEntityRowId;


/* ============================================================
   ===================== REQUISITION DETAILS ==================
   ============================================================ */

SELECT  
        rd.row_id,
        rd.req_det2jobcard_head,
		(select top 1 job_no from TBL_JOBCARD_HEAD where row_id= rd.req_det2jobcard_head) as JobCardNo,
        rd.req_det2req_head,

        ISNULL(rd.IsBillable,0) IsBillable,

        ISNULL(inve.AvailableQty, 0) AS AvailableQty,

        rd.item_desc,
        rd.req_det2partno AS PartNo_Code,
        ISNULL(itm.Part_no,'') AS PartNo_Text,
		ISNULL(itm.ITEM_NAME,'') AS PartName_Text,
        ISNULL(rd.remarks,'') Remark,
        ISNULL(rd.quantity,0) Qty,
        rd.issue_quantity,

        ISNULL(inv.rate,0) Rate,
        ISNULL(rd.amount,0) Amount,

        rd.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
        detsts.name AS ReqDetailStatus_Text,

        itm.Unit2unit AS UnitId_Code,
        unit.name AS UnitId_Text,

        nat.row_id AS ItemNature_Code,
        nat.name AS ItemNature_Text,
        stock.status2app_elm AS ReqDetailStockStatus_Code,
        ISNULL(stocksts.name,'') AS ReqDetailStockStatus_Text,
        rh.req_status2app_list_elm AS RequisionStatus_Code,
        ISNULL(rhsts.name,'') AS RequisionStatus_Text

FROM Tbl_REQUISITION_DETAILS rd  

INNER JOIN Tbl_REQUISITION_HEAD rh 
    ON rh.row_id = rd.req_det2req_head  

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
