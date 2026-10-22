
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getJobCardPrintDetails') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getJobCardPrintDetails;
END
GO

-- lgt_sp_getJobCardPrintDetails 2142
CREATE PROCEDURE lgt_sp_getJobCardPrintDetails 
     @nEntityRowId INT  AS BEGIN     SET NOCOUNT ON;    -- JobCard Head  
    SELECT Distinct  
       isnull(row_id,'') as SrNo,   
       isnull(job_no,'') as JobNo,  
    isnull(created_date,'') as CreatedDate ,  
        vehicle2vehicle AS VehicleNo_Code,  
        isnull((SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = vehicle2vehicle),'') AS VehicleNo_Text,  
        trailer_no TrailerNo_Code,  
  isnull((SELECT TOP 1 rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = trailer_no),'') AS TrailerNo_Text,  
        vehicle_model2app_elm AS VehicleModel_Code,  
  isnull((select top 1 Model from TBL_VEHICLE_MASTER where row_id = vehicle2vehicle),'') as VehicleModel_Text,  
  isnull((select top 1 Make from TBL_VEHICLE_MASTER where row_id = vehicle2vehicle),'') as VehicleMake_Text,  
        vehicle_type2app_elm AS VehicleType_Code,  
  (select top 1 type_id from tbl_vehicle_type where row_id = vehicle_type2app_elm) as VehicleType_Text,  
          
       vender_to2vender_master VenderName_Code,(select top 1 cust_name from tbl_bus_cust where row_id=vender_to2vender_master) VenderName_Text,  
        driver_to2driver_master DriverName_Code,(select top 1 name from tbl_employee_mAster where row_id=driver_to2driver_master) DriverName_Text,  
  isnull((jobcard_cust2bc_cust),'') Customer_Code,  
  isnull((select top 1 cust_name from tbl_bus_cust where row_id=jobcard_cust2bc_cust),'') Customer_Text,  
        assigned_to2user AS AssignedTo_Code,  
        isnull((SELECT TOP 1 name FROM tbl_employee_mAster WHERE row_id = assigned_to2user),'') AS AssignedTo_Text,  
          isnull(currency,'') AS Currency_Code,  
  isnull((SELECT TOP 1 currency_name FROM TBL_CURRENCY WHERE row_id = currency),'') AS Currency_Text,  
        isnull((entry_datetime),'') as EntryDatetime,  
        estimated_datetime ,  
        isnull((out_datetime),'') as OutDatetime ,  
   ops_status2app_elm AS OperationalStatus_Code,  
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = ops_status2app_elm) AS OperationalStatus_Text,  
        isnull(odometer,'') as Running_Kms, isnull(next_service_due,'') as NextServiceDue,isnull((next_service_datetime),'') as NextServiceDateTime,  
        workorderid2WorkOrder_Head,  
        service_job_type AS ServiceJobTypes_Code,  
        isnull((SELECT TOP 1 title FROM TBL_TASK_MASTER WHERE row_id = service_job_type),'') AS ServiceJobTypes_Text  
        , created_by2user AS CreatedBy_Code,  
           (select login_id from tbl_user with(nolock) where row_id = created_by2user) as CreatedBy_Text,  
  isnull((SELECT TOP 1 login_id FROM TBL_USER WHERE row_id = approved_by2user),'') AS ApprovedBy_Text ,

 isnull((SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id = parkslot_to2app_elm),'') AS ParkSlotType_Text
    FROM  TBL_JOBCARD_HEAD   
    WHERE  row_id = @nEntityRowId;    SELECT Distinct  
        isnull(d.row_id,'') as SrNo,  
        d.jobcard2head ,  
        d.service_job_type AS ServiceJobType_Code,  
        isnull((SELECT TOP 1 title FROM TBL_TASK_MASTER WHERE row_id = d.service_job_type),'') AS ServiceJobType_Text,  
        d.service_subjobs ,--ServiceSubJobs_Code,  
  --(SELECT TOP 1 description FROM TBL_SUB_TASK WHERE row_id = d.service_job_type) AS ServiceSubJobs_Text,  
        isnull(d.remarks,'') as Remarks,  
        STUFF((  
        SELECT ', ' + j.[Text]  
        FROM OPENJSON(d.service_subjobs)  
        WITH (  
            [Code] NVARCHAR(50),  
            [Text] NVARCHAR(200)  
        ) j  
        FOR XML PATH(''), TYPE  
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ServiceSubJobs_Text,  
  isnull(CAST(d.Hours AS FLOAT),0) AS Hours,  
   --CAST(DATEDIFF(MINUTE, entry_datetime, out_datetime) / 60 AS VARCHAR) 
   -- + ':' + 
   -- RIGHT('00' + CAST(DATEDIFF(MINUTE, entry_datetime, out_datetime) % 60 AS VARCHAR), 2) AS Hours, 
        isnull(CAST(d.LabourCharge  AS FLOAT),0) AS LabourCharge,  
        isnull(d.IsBillable,0) as IsBillable  
    FROM   
        TBL_JOBCARD_DETAILS d  
        INNER JOIN TBL_JOBCARD_HEAD h ON h.row_id = d.jobcard2head  
    WHERE   
        h.row_id = @nEntityRowId;    ---------------------------Req Detail---------------------------------  
  
SELECT   
        isnull(r.row_id,'') as SrNo,  
        r.req_det2jobcard_head ,r.req_det2req_head,  
  isnull(r.IsBillable,0) as IsBillable,  
  r.item_desc,r.req_det2partno AS PartNo_Code,  
   isnull((SELECT TOP 1 Part_no FROM TBL_ITEM_PURCHASE WHERE row_id =  r.req_det2partno),'') AS PartNo_Text,  
   isnull((SELECT TOP 1 ITEM_NAME FROM TBL_ITEM_PURCHASE WHERE row_id =  r.req_det2partno),'') AS PartName_Text,  
  isnull(r.remarks,'') as Remark,isnull(r.quantity,0) Qty,r.issue_quantity,isnull(r.rate,0)Rate,isnull(r.amount,0) Amount,  
        r.reqdet_status2app_list_elm AS ReqDetailStatus_Code,  
        (SELECT TOP 1 [name] FROM TBL_APP_LIST_ELM WHERE row_id =  r.reqdet_status2app_list_elm) AS ReqDetailStatus_Text,  
        r.reqdetstock_status2app_list_elm AS ReqDetailStockStatus_Code,  
       isnull((select top 1 name from TBL_APP_LIST_ELM where row_id=isb.status2app_elm ),'') as ReqDetailStockStatus_Text   
    
    FROM   
        Tbl_REQUISITION_DETAILS r  
   INNER JOIN Tbl_REQUISITION_HEAD rh ON rh.row_id = r.req_det2req_head  
      LEFT JOIN TBL_ITEM_PURCHASE itm ON itm.row_id = r.req_det2partno  
   LEFT JOIN tbl_inventory_StockBalance isb ON isb.Item2Item_purchase= r.req_det2partno  
    WHERE   rh.requisition2jobcard  = @nEntityRowId; 
	----------------------------------------------------------
-- SERVICE REPAIR ORDER
----------------------------------------------------------
SELECT
    RH.row_id AS SrNo,

    RH.repair_issue_no AS RepairIssueNo,
    RH.repair_issue_dt AS RepairIssueDate,

    RH.status2_app_list AS Status_Code,
    ISNULL(AL.name, '') AS Status_Text,

    RD.row_id AS RepairDetailRowId,

    RD.repair_iss2item_master AS PartNo_Code,
    ISNULL(IP.part_no, '') AS PartNo_Text,
    ISNULL(IP.item_name, '') AS ItemDescription,

    ISNULL(RRD.quantity, RD.quantity) AS Quantity,
    ISNULL(RRD.rate, 0) AS Rate,
    ISNULL(RRD.amount, 0) AS Amount,
    ISNULL(RRD.discount, 0) AS Discount,
	(
    ISNULL(RRD.grand_amount, 0)- ISNULL(RRD.taxable_amount, 0)
    ) AS TaxAmount,
    ISNULL(RRD.taxable_amount, 0) AS TaxableAmount,
    ISNULL(RRD.grand_amount, 0) AS GrandAmount,
	RD.category AS Category_Code,
    ISNULL(c.category_name, '') AS Category_Text

FROM TBL_REPAIR_ISSUE_HEAD RH

INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD
    ON RH.row_id = RD.row_id2repairIssueHead

LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH
    ON RRH.row_id2repair_issue_head = RH.row_id

LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD
    ON RRD.row_id2rpr_rcv_head = RRH.row_id
    AND RRD.row_id2item_master = RD.repair_iss2item_master

LEFT JOIN TBL_ITEM_PURCHASE IP
    ON IP.row_id = RD.repair_iss2item_master

LEFT JOIN TBL_APP_LIST_ELM AL
    ON AL.row_id = RH.status2_app_list

LEFT JOIN TBL_CATEGORY_MASTER c ON c.row_id = RD.category


WHERE RH.asseterepair2jobcard = @nEntityRowId;


END;
GO
	
	 