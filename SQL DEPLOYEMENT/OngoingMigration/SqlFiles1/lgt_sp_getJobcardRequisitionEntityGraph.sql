if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getJobcardRequisitionEntityGraph') and type = 'P') 
begin
 drop procedure lgt_sp_getJobcardRequisitionEntityGraph;
end
go
--lgt_sp_getJobcardRequisitionEntityGraph 2106
CREATE PROCEDURE lgt_sp_getJobcardRequisitionEntityGraph
    @nEntityRowId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
	
------------------------------Req Head----------------------------
		SELECT Distinct
        r.row_id,
        r.jobcard2head ,
		r.jobcard2head as JobCardNo_Code,
		(SELECT TOP 1 job_no FROM TBL_JOBCARD_HEAD WHERE row_id =r.jobcard2head) AS JobCardNo_Text,
		r.req_no,r.requisition_date,
		r.req2created_branch AS CreatedBranch_Code,
        (SELECT TOP 1 branch_name FROM TBL_BRANCH WHERE row_id = r.req2created_branch) AS CreatedBranch_Text,

        r.req_status2app_list_elm AS ReqStatusId_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id =  r.req_status2app_list_elm) AS ReqStatusId_Text,
        r.createdIP ,r.updatedIP,
        r.createdby_user AS CreatedByUser_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = r.createdby_user) AS CreatedByUser_Text,
        r.create_date ,
        
        r.updatedby_user AS UpdatedByUser_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = r.updatedby_user) AS UpdatedByUser_Text,
        r.update_date,r.remarks,
			r.updatedby_branch AS UpdatedByBranch_Code,
        (SELECT TOP 1 branch_name FROM TBL_BRANCH WHERE row_id = r.updatedby_branch) AS UpdatedByBranch_Text,
		 h.vehicle2vehicle AS VehicleNo_Code,
        (SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = h.vehicle2vehicle) AS VehicleNo_Text,
		r.po_number AS PoNumber_Code,
		(SELECT TOP 1 po_number FROM TBL_PURCHASE_ORDER_HEAD WHERE row_id = r.po_number) AS PoNumber_Text,
		r.po_status2app_list_elm AS POStatusId_Code,
		  (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = r.po_status2app_list_elm) AS POStatusId_Text
    FROM 
        Tbl_REQUISITION_HEAD r
        LEFT JOIN TBL_JOBCARD_HEAD h ON h.row_id = r.jobcard2head
		LEFT JOIN TBL_PURCHASE_ORDER_HEAD  PH ON PH.req_no = r.req_no
    WHERE 
        r.row_id = @nEntityRowId;
---------------------------Req Detail---------------------------------
SELECT Distinct
    r.row_id,
    r.req_det2jobcard_head,
    r.req_det2req_head,
    r.IsBillable,

    ISNULL(inv.AvailableQty, 0) AS AvailableQty,

    r.item_desc,
    r.req_det2partno AS PartNo_Code,
   (SELECT TOP 1 ITEM_NAME FROM TBL_ITEM_PURCHASE WHERE row_id = r.req_det2partno) AS PartNo_Text,

    r.remarks,
    r.quantity,
    r.issue_quantity,
    r.rate,
    r.amount,

    r.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
    stat1.[name] AS ReqDetailStatus_Text,

   -- r.reqdetstock_status2app_list_elm AS ReqDetailStockStatus_Code,
   -- stat2.[name] AS ReqDetailStockStatus_Text,
	 itm.Unit2unit as UnitId_Code,(select name from TBL_APP_LIST_ELM where row_id=itm.Unit2unit) as UnitId_Text ,
   ALE.row_id ItemNature_Code,ALE.name ItemNature_Text,isb.status2app_elm as ReqDetailStockStatus_Code,
   (select name from TBL_APP_LIST_ELM where row_id=isb.status2app_elm ) as ReqDetailStockStatus_Text 

FROM Tbl_REQUISITION_DETAILS r
JOIN Tbl_REQUISITION_HEAD rh ON rh.row_id = r.req_det2req_head
LEFT JOIN TBL_JOBCARD_HEAD h  ON h.row_id = r.req_det2jobcard_head
 LEFT JOIN tbl_inventory_StockBalance isb ON isb.Item2Item_purchase= r.req_det2partno
-- INVENTORY AGGREGATION (CORRECT)
LEFT JOIN (
    SELECT Item2Item_purchase,SUM(ISNULL(quantity, 0)) AS AvailableQty
    FROM tbl_inventory_StockBalance
    GROUP BY Item2Item_purchase
) inv  ON inv.Item2Item_purchase =  CAST(r.req_det2partno AS INT)

LEFT JOIN TBL_ITEM_PURCHASE itm ON itm.row_id = r.req_det2partno
LEFT JOIN TBL_APP_LIST_ELM stat1 ON stat1.row_id = r.reqdet_status2app_list_elm
LEFT JOIN TBL_APP_LIST_ELM stat2  ON stat2.row_id = r.reqdetstock_status2app_list_elm
LEFT JOIN TBL_APP_LIST_ELM ALE ON ALE.row_id = itm.ITEM_NATURE  
LEFT JOIN TBL_APP_LIST_ELM unit ON unit.row_id = itm.Unit2unit 
WHERE rh.row_id = @nEntityRowId;

END;
GO