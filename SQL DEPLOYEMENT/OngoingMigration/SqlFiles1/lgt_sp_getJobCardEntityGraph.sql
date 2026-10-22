if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getJobCardEntityGraph') and type = 'P') 
begin
 drop procedure lgt_sp_getJobCardEntityGraph;
end
go

--lgt_sp_getJobCardEntityGraph -1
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
    CAST(parts_charges  AS FLOAT) AS parts_charges,
    CAST(total_charges  AS FLOAT) AS total_charges,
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
    WHERE (@nEntityRowId IS NULL OR  row_id = @nEntityRowId)
       -- row_id = @nEntityRowId;

    -- JobCard Details
    SELECT Distinct
        d.row_id,
        d.jobcard2head ,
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
        INNER JOIN TBL_JOBCARD_HEAD h ON h.row_id = d.jobcard2head
    WHERE 
       -- h.row_id = @nEntityRowId;
		(@nEntityRowId IS NULL OR h.row_id = @nEntityRowId)
------------------------------Req Head----------------------------
		SELECT 
        r.row_id,
        r.jobcard2head ,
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
		(SELECT TOP 1 po_number FROM TBL_PURCHASE_ORDER_HEAD WHERE row_id = r.po_number) AS PoNumber_Text,
		r.po_status2app_list_elm AS POStatusId_Code,
		  (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = r.po_status2app_list_elm) AS POStatusId_Text
    FROM 
        Tbl_REQUISITION_HEAD r
        INNER JOIN TBL_JOBCARD_HEAD h ON h.row_id = r.jobcard2head
    WHERE 
      --  h.row_id = @nEntityRowId;
		(@nEntityRowId IS NULL OR h.row_id = @nEntityRowId)
---------------------------Req Detail---------------------------------

SELECT 
    r.row_id,
    r.req_det2jobcard_head,
    r.req_det2req_head,
    r.IsBillable,
    r.item_desc,

    r.req_det2partno AS PartNo_Code,
    itm.Part_no AS PartNo_Text,

    r.remarks,
    r.quantity,
    r.issue_quantity,
    r.rate,
    r.amount,

    r.reqdet_status2app_list_elm AS ReqDetailStatus_Code,
    st.name AS ReqDetailStatus_Text,

    r.reqdetstock_status2app_list_elm AS ReqDetailStockStatus_Code,
    st2.name AS ReqDetailStockStatus_Text,

    itm.Unit2unit AS UnitId_Code,
    unit.name AS UnitId_Text,

    ALE.row_id AS ItemNature_Code,
    ALE.name AS ItemNature_Text,

    isb.status2app_elm AS ReqDetailStockStatus_Code,
    st3.name AS ReqDetailStockStatus_Text

FROM Tbl_REQUISITION_DETAILS r

INNER JOIN Tbl_REQUISITION_HEAD rh 
    ON rh.row_id = r.req_det2req_head

LEFT JOIN TBL_ITEM_PURCHASE itm 
    ON itm.row_id = r.req_det2partno

LEFT JOIN TBL_APP_LIST_ELM ALE 
    ON ALE.row_id = itm.ITEM_NATURE  

LEFT JOIN TBL_APP_LIST_ELM unit 
    ON unit.row_id = itm.Unit2unit 

LEFT JOIN TBL_APP_LIST_ELM st
    ON st.row_id = r.reqdet_status2app_list_elm

LEFT JOIN TBL_APP_LIST_ELM st2
    ON st2.row_id = r.reqdetstock_status2app_list_elm

LEFT JOIN tbl_inventory_StockBalance isb 
    ON isb.Item2Item_purchase = r.req_det2partno

LEFT JOIN TBL_APP_LIST_ELM st3
    ON st3.row_id = isb.status2app_elm

WHERE rh.jobcard2head = -1;
      --  rh.jobcard2head = @nEntityRowId;
END;
GO