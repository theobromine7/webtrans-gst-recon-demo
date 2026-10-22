if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getJobCardEntityGraph') and type = 'P') 
begin
 drop procedure lgt_sp_getJobCardEntityGraph;
end
go
--lgt_sp_getJobCardEntityGraph 2058
CREATE  PROCEDURE lgt_sp_getJobCardEntityGraph 
    @nEntityRowId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- JobCard Head
    SELECT Distinct
        row_id,
        job_no,
        vehicle2vehicle AS VehicleNo_Code,
        (SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = vehicle2vehicle) AS VehicleNo_Text,
        trailer_no TrailerNo_Code,(SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = trailer_no) AS TrailerNo_Text,
        vehicle_model2app_elm AS VehicleModel_Code,
		(select top 1 Model from TBL_VEHICLE_MASTER where row_id = vehicle2vehicle) as VehicleModel_Text,
        vehicle_type2app_elm AS VehicleType_Code,
		(select top 1 type_id from tbl_vehicle_type where row_id = vehicle_type2app_elm) as VehicleType_Text,
       vender_to2vender_master VenderName_Code,(select top 1 cust_name from tbl_bus_cust where row_id=vender_to2vender_master) VenderName_Text,
        driver_to2driver_master DriverName_Code,(select top 1 name from tbl_employee_mAster where row_id=driver_to2driver_master) DriverName_Text,
		jobcard_cust2bc_cust Customer_Code,(select top 1 cust_name from tbl_bus_cust where row_id=jobcard_cust2bc_cust) Customer_Text,
        assigned_to2user AS AssignedTo_Code,
        (SELECT TOP 1 name FROM tbl_employee_mAster WHERE row_id = assigned_to2user) AS AssignedTo_Text,
        entry_datetime,
        estimated_datetime ,
        out_datetime ,
		 ops_status2app_elm AS OperationalStatus_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = ops_status2app_elm) AS OperationalStatus_Text,
		 parkslot_to2app_elm AS ParkSlotType_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = parkslot_to2app_elm) AS ParkSlotType_Text,
       -- invoice_date ,
       -- payment_mode2app_elm AS ModeOfPayment_Code,
       -- (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = payment_mode2app_elm) AS ModeOfPayment_Text,
        remarks,
        paid_date ,
        transactionid ,
        created_br2branch AS CreatedBranch_Code,
        (SELECT TOP 1 branch_name FROM TBL_BRANCH WHERE row_id = created_br2branch) AS CreatedBranch_Text,
        odometer,next_service_due,next_service_datetime,
        workorderid2WorkOrder_Head ,
        service_job_type AS ServiceJobTypes_Code,
        (SELECT TOP 1 title FROM TBL_TASK_MASTER WHERE row_id = service_job_type) AS ServiceJobTypes_Text,
        initial_notes ,
        CAST(labour_charges AS FLOAT) AS labour_charges,
		ISNULL((
    SELECT SUM(ISNULL(r.amount, 0))
    FROM TBL_REQUISITION_DETAILS r
    INNER JOIN TBL_REQUISITION_HEAD rh
        ON rh.row_id = r.req_det2req_head
    WHERE rh.requisition2jobcard = TBL_JOBCARD_HEAD.row_id
), 0) AS parts_charges,
    --CAST(parts_charges  AS FLOAT) AS parts_charges,
    --CAST(total_charges  AS FLOAT) AS total_charges,
--	CAST(total_charges AS FLOAT) +
--    ISNULL((
--    SELECT SUM(ISNULL(RRD.grand_amount, 0))
--    FROM TBL_REPAIR_ISSUE_HEAD RH
--    INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD 
--        ON RH.row_id = RD.row_id2repairIssueHead
--    LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH 
--        ON RRH.row_id2repair_issue_head = RH.row_id
--    LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD 
--        ON RRD.row_id2rpr_rcv_head = RRH.row_id
--        AND RRD.row_id2item_master = RD.repair_iss2item_master
--    WHERE RH.asseterepair2jobcard = TBL_JOBCARD_HEAD.row_id
--), 0) AS total_charges,
CAST(ISNULL(labour_charges, 0) AS FLOAT)
+
ISNULL((
    SELECT SUM(ISNULL(r.amount, 0))
    FROM TBL_REQUISITION_DETAILS r
    INNER JOIN TBL_REQUISITION_HEAD rh
        ON rh.row_id = r.req_det2req_head
    WHERE rh.requisition2jobcard = TBL_JOBCARD_HEAD.row_id
), 0)
+
ISNULL((
    SELECT SUM(ISNULL(RRD.grand_amount, 0))
    FROM TBL_REPAIR_ISSUE_HEAD RH
    INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD
        ON RH.row_id = RD.row_id2repairIssueHead
    LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH
        ON RRH.row_id2repair_issue_head = RH.row_id
    LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD
        ON RRD.row_id2rpr_rcv_head = RRH.row_id
        AND RRD.row_id2item_master = RD.repair_iss2item_master
    WHERE RH.asseterepair2jobcard = TBL_JOBCARD_HEAD.row_id
), 0) AS total_charges,
	--sro_charges as sro_charges,
	ISNULL((
    SELECT SUM(ISNULL(RRD.grand_amount, 0))
    FROM TBL_REPAIR_ISSUE_HEAD RH
    INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD 
        ON RH.row_id = RD.row_id2repairIssueHead
    LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH 
        ON RRH.row_id2repair_issue_head = RH.row_id
    LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD 
        ON RRD.row_id2rpr_rcv_head = RRH.row_id
        AND RRD.row_id2item_master = RD.repair_iss2item_master
    WHERE RH.asseterepair2jobcard = TBL_JOBCARD_HEAD.row_id
), 0) AS sro_charges,
        currency AS Currency_Code,
		(SELECT TOP 1 currency_name FROM TBL_CURRENCY WHERE row_id = currency) AS Currency_Text,
        is_approved ,
        approved_by2user AS ApprovedBy_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = approved_by2user) AS ApprovedBy_Text,
        approved_date ,
        created_for2account AS CreatedForAccount_Code,
        (SELECT TOP 1 name FROM TBL_BUS_ACC WHERE row_id = created_for2account) AS CreatedForAccount_Text,
        created2bus_dept AS CreatedForBusDept_Code,
        (SELECT TOP 1 name FROM TBL_BUS_DEPT WHERE row_id = created2bus_dept) AS CreatedForBusDept_Text,
        createdIp ,
        created_by2user AS CreatedBy_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = created_by2user) AS CreatedBy_Text,
        created_date ,
        updated_by2user AS UpdatedBy_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = updated_by2user) AS UpdatedBy_Text,
        updated_date ,clocktime,is_waiting_for_part,waiting_for_part_datetime,start_datetime,pausetime,resumetime
    FROM 
        TBL_JOBCARD_HEAD 
    WHERE 
      (@nEntityRowId IS NULL OR  row_id = @nEntityRowId)
    -- JobCard Details
    SELECT Distinct
        d.row_id,
        d.jobcard2head ,
		
        d.mechanic ,
        d.service_job_type AS ServiceJobType_Code,
        (SELECT TOP 1 title FROM TBL_TASK_MASTER WHERE row_id = d.service_job_type) AS ServiceJobType_Text,
        d.service_subjobs ,--ServiceSubJobs_Code,
		--(SELECT TOP 1 description FROM TBL_SUB_TASK WHERE row_id = d.service_job_type) AS ServiceSubJobs_Text,
        d.remarks,
		CAST(d.Hours AS FLOAT) AS Hours,
        CAST(d.LabourCharge  AS FLOAT) AS LabourCharge,
        d.IsBillable
    FROM 
        TBL_JOBCARD_DETAILS d
        , TBL_JOBCARD_HEAD h  
    WHERE 
	(h.row_id = d.jobcard2head ) and 
       (@nEntityRowId IS NULL OR h.row_id = @nEntityRowId )
--------------------------------Req Head----------------------------
		SELECT 
        r.row_id,
        r.jobcard2head ,
		r.req2jobcardinv,
		r.req_no,r.requisition_date,
		r.req2created_branch AS CreatedBranch_Code,
        (SELECT TOP 1 branch_name FROM TBL_BRANCH WHERE row_id = r.req2created_branch) AS CreatedBranch_Text,
        r.req_status2app_list_elm AS ReqStatusId_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id =  r.req_status2app_list_elm) AS ReqStatusId_Text,
        r.createdIP ,r.updatedIP,
        r.createdby_user AS CreatedByUser_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = r.createdby_user) AS CreatedByUser_Text,
        create_date ,
        r.updatedby_user AS UpdatedByUser_Code,
        (SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = r.updatedby_user) AS UpdatedByUser_Text,
        update_date,r.remarks,
			r.updatedby_branch AS UpdatedByBranch_Code,
        (SELECT TOP 1 branch_name FROM TBL_BRANCH WHERE row_id = r.updatedby_branch) AS UpdatedByBranch_Text,
		 r.vehicle2vehicle AS VehicleNo_Code,
        (SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = r.vehicle2vehicle) AS VehicleNo_Text,
		--r.po_number,
		r.po_number AS PoNumber_Code,
		r.requisition2jobcard as JobCard_Code,'' as JobCard_Text,
		r.jobcard2head,
		(SELECT TOP 1 po_number FROM TBL_PURCHASE_ORDER_HEAD WHERE row_id = r.po_number) AS PoNumber_Text,
		r.po_status2app_list_elm AS POStatusId_Code,
		  (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = r.po_status2app_list_elm) AS POStatusId_Text
    --FROM 
    --    Tbl_REQUISITION_HEAD r
    --    INNER JOIN TBL_JOBCARD_HEAD h ON h.row_id = r.jobcard2head
    --WHERE 
    --  (@nEntityRowId IS NULL OR h.row_id = @nEntityRowId)
	--jobcard2head
	FROM Tbl_REQUISITION_HEAD r ,TBL_JOBCARD_HEAD jc1
     
   WHERE 
   ( jc1.row_id = r.requisition2jobcard or jc1.row_id = r.jobcard2head or jc1.row_id = r.req2jobcardinv  ) and
    (@nEntityRowId IS NULL 
     OR r.requisition2jobcard = @nEntityRowId or  r.jobcard2head = @nEntityRowId or r.req2jobcardinv=@nEntityRowId)
---------------------------Req Detail---------------------------------
SELECT Distinct
        r.row_id,
        r.req_det2jobcard_head ,r.req_det2req_head,
		r.IsBillable,
		r.item_desc,r.req_det2partno AS PartNo_Code,
		 (SELECT TOP 1 Part_no FROM TBL_ITEM_PURCHASE WHERE row_id =  r.req_det2partno) AS PartNo_Text,
		r.remarks,r.quantity,r.issue_quantity,r.rate,r.amount,
        r.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id =  r.reqdet_status2app_list_elm) AS ReqDetailStatus_Text,
        r.reqdetstock_status2app_list_elm AS ReqDetailStockStatus_Code,
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id =  r.reqdetstock_status2app_list_elm) AS ReqDetailStockStatus_Text,
		 itm.Unit2unit as UnitId_Code,(select name from TBL_APP_LIST_ELM where row_id=itm.Unit2unit) as UnitId_Text ,
   ALE.row_id ItemNature_Code,ALE.name ItemNature_Text,isb.status2app_elm as ReqDetailStockStatus_Code,
   (select name from TBL_APP_LIST_ELM where row_id=isb.status2app_elm ) as ReqDetailStockStatus_Text, r.attachment_id,
      rh.req_no AS ReqNo,
      rh.req_status2app_list_elm AS ReqStatusId_Code,(SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM 
      WHERE row_id = rh.req_status2app_list_elm) AS ReqStatusId_Text


  --  FROM 
  --      Tbl_REQUISITION_DETAILS r
		--inner  JOIN Tbl_REQUISITION_HEAD rh ON rh.row_id = r.req_det2req_head
  --    LEFT JOIN TBL_ITEM_PURCHASE itm ON itm.row_id = r.req_det2partno
  --    LEFT JOIN TBL_APP_LIST_ELM ALE ON ALE.row_id = itm.ITEM_NATURE  
  --    LEFT JOIN TBL_APP_LIST_ELM unit ON unit.row_id = itm.Unit2unit 
	 --  LEFT JOIN tbl_inventory_StockBalance isb ON isb.Item2Item_purchase= r.req_det2partno
  --  WHERE 
  --       @nEntityRowId IS NULL OR rh.jobcard2head =@nEntityRowId;

  FROM 
    Tbl_REQUISITION_DETAILS r
    INNER JOIN Tbl_REQUISITION_HEAD rh 
        ON rh.row_id = r.req_det2req_head
    LEFT JOIN TBL_ITEM_PURCHASE itm 
        ON itm.row_id = r.req_det2partno
    LEFT JOIN TBL_APP_LIST_ELM ALE 
        ON ALE.row_id = itm.ITEM_NATURE  
    LEFT JOIN TBL_APP_LIST_ELM unit 
        ON unit.row_id = itm.Unit2unit 
    LEFT JOIN tbl_inventory_StockBalance isb 
        ON isb.Item2Item_purchase = r.req_det2partno
WHERE 
    @nEntityRowId IS NULL 
    OR rh.requisition2jobcard = @nEntityRowId;


----------------------------------------------------------
-- SERVICE REPAIR ORDER
----------------------------------------------------------
SELECT
    RH.row_id,
    RH.repair_issue_no,
    RH.repair_issue_dt,
    RH.status2_app_list AS Status_Code,
    AL.name AS Status_Text,
    RD.row_id AS RepairDetailRowId,
    RD.repair_iss2item_master AS PartNo_Code,
    IP.part_no AS PartNo_Text,
    IP.item_name AS ItemDescription,
    ISNULL(RRD.quantity, RD.quantity) AS quantity,
    ISNULL(RRD.rate, 0) AS rate,
    ISNULL(RRD.amount, 0) AS amount,
    ISNULL(RRD.discount, 0) AS discount,
    ISNULL(RRD.taxable_amount, 0) AS taxable_amount,
    ISNULL(RRD.grand_amount, 0) AS grand_amount
FROM TBL_REPAIR_ISSUE_HEAD RH
INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD ON RH.row_id = RD.row_id2repairIssueHead
LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH ON RRH.row_id2repair_issue_head = RH.row_id
LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD ON RRD.row_id2rpr_rcv_head = RRH.row_id
AND RRD.row_id2item_master = RD.repair_iss2item_master
LEFT JOIN TBL_ITEM_PURCHASE IP ON IP.row_id = RD.repair_iss2item_master
LEFT JOIN TBL_APP_LIST_ELM AL ON AL.row_id = RH.status2_app_list
WHERE RH.asseterepair2jobcard = @nEntityRowId;



----------------------------------------------------------
-- COMMON REQUISITION HEAD + DETAIL RESULT SET
----------------------------------------------------------
SELECT DISTINCT

    ------------------------------------------------------
    -- REQUISITION HEAD
    ------------------------------------------------------
	 rh.row_id,

    rh.row_id AS RequisitionHeadRowId,

    rh.jobcard2head AS JobCard2Head,

    rh.req_no AS ReqNo,

    rh.requisition_date AS RequisitionDate,

    rh.req2created_branch AS CreatedBranch_Code,
    (
        SELECT TOP 1 branch_name
        FROM TBL_BRANCH
        WHERE row_id = rh.req2created_branch
    ) AS CreatedBranch_Text,

    rh.req_status2app_list_elm AS ReqStatusId_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = rh.req_status2app_list_elm
    ) AS ReqStatusId_Text,

    rh.createdIP AS CreatedIP,

    rh.updatedIP AS UpdatedIP,

    rh.createdby_user AS CreatedByUser_Code,
    (
        SELECT TOP 1 login_id
        FROM TBL_USER
        WHERE row_id = rh.createdby_user
    ) AS CreatedByUser_Text,

    rh.create_date AS CreateDate,

    rh.updatedby_user AS UpdatedByUser_Code,
    (
        SELECT TOP 1 login_id
        FROM TBL_USER
        WHERE row_id = rh.updatedby_user
    ) AS UpdatedByUser_Text,

    rh.update_date AS UpdateDate,

    rh.remarks AS HeadRemarks,

    rh.updatedby_branch AS UpdatedByBranch_Code,
    (
        SELECT TOP 1 branch_name
        FROM TBL_BRANCH
        WHERE row_id = rh.updatedby_branch
    ) AS UpdatedByBranch_Text,

    rh.vehicle2vehicle AS VehicleNo_Code,
    (
        SELECT TOP 1 rto_no
        FROM TBL_VEHICLE_MASTER
        WHERE row_id = rh.vehicle2vehicle
    ) AS VehicleNo_Text,

    rh.po_number AS PoNumber_Code,
    (
        SELECT TOP 1 po_number
        FROM TBL_PURCHASE_ORDER_HEAD
        WHERE row_id = rh.po_number
    ) AS PoNumber_Text,

    rh.po_status2app_list_elm AS POStatusId_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = rh.po_status2app_list_elm
    ) AS POStatusId_Text,


    ------------------------------------------------------
    -- REQUISITION DETAIL
    ------------------------------------------------------
    r.row_id AS RequisitionDetailRowId,

    r.req_det2jobcard_head AS ReqDet2JobCardHead,

    r.req_det2req_head AS ReqDet2ReqHead,

    r.IsBillable AS IsBillable,

    r.item_desc AS ItemDescription,

    r.req_det2partno AS PartNo_Code,
    (
        SELECT TOP 1 Part_no
        FROM TBL_ITEM_PURCHASE
        WHERE row_id = r.req_det2partno
    ) AS PartNo_Text,

    r.remarks AS DetailRemarks,

    r.quantity AS Quantity,

    r.issue_quantity AS IssueQuantity,

    r.rate AS Rate,

    r.amount AS DetailAmount,

    r.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = r.reqdet_status2app_list_elm
    ) AS ReqDetailStatus_Text,

    r.reqdetstock_status2app_list_elm AS ReqDetailStockStatus_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = r.reqdetstock_status2app_list_elm
    ) AS ReqDetailStockStatus_Text,

    itm.Unit2unit AS UnitId_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = itm.Unit2unit
    ) AS UnitId_Text,

    itm.ITEM_NATURE AS ItemNature_Code,
    (
        SELECT TOP 1 [name]
        FROM TBL_APP_LIST_ELM
        WHERE row_id = itm.ITEM_NATURE
    ) AS ItemNature_Text,

    r.attachment_id AS AttachmentId

FROM TBL_REQUISITION_HEAD rh

INNER JOIN TBL_REQUISITION_DETAILS r
    ON rh.row_id = r.req_det2req_head

LEFT JOIN TBL_ITEM_PURCHASE itm
    ON itm.row_id = r.req_det2partno

WHERE
    @nEntityRowId IS NULL
    OR rh.requisition2jobcard = @nEntityRowId;


END ;
GO

