  
  
CREATE OR ALTER PROCEDURE lgt_sp_getWorkOrderEntityGraph_for_service --2023  
    @nEntityRowId INT= null  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    -- WorkOrderHead  
    
SELECT -1 as row_id, row_id as workorderid2WorkOrder_Head,workorder_id ,vehicle2vehicle VehicleNo_Code,(select top 1 rto_no from TBL_VEHICLE_MASTER where row_id=vehicle2vehicle) VehicleNo_Text,  
service_reminder ServiceReminder_Code,'' ServiceReminder_Text,   
driver_to2driver_master DriverName_Code,(select top 1 name from tbl_driver_master where row_id=driver_to2driver_master) DriverName_Text  
, assigned_to2user AssignedTo_Code,(select top 1 login_id from TBL_USER where row_id=assigned_to2user) AssignedTo_Text,  
start_date, due_date, work_location WorkLocation_Code,(select top 1 name from TBL_AREA where row_id=work_location) WorkLocation_Text,  
created_br2branch CreatedBranch_Code, (select top 1 branch_name from TBL_BRANCH where row_id=created_br2branch) CreatedBranch_Text, odometer,  
priority Priority_Code,(select top 1 name from TBL_APP_LIST_ELM where row_id=priority) Priority_Text,  
initial_notes, created_by2user CreatedBy_Code,(select top 1 login_id from TBL_USER where row_id=created_by2user) CreatedBy_Text,  
created_date, updated_by2user UpdatedBy_Code,(select top 1 login_id from TBL_USER where row_id=updated_by2user) UpdatedBy_Text,  
updated_date, createdIp,  
created_for2account CreatedForAccount_Code ,(select top 1 name from TBL_BUS_ACC where row_id=created_for2account) CreatedForAccount_Text,  
created2bus_dept CreatedForBusDept_Code,(select top 1 name from TBL_BUS_DEPT where row_id=created2bus_dept) CreatedForBusDept_Text  
FROM TBL_WORKORDER_HEAD  
WHERE row_id = @nEntityRowId ;  
  
 --   -- WorkOrderHeadReminders  
 --   SELECT -1 as row_id,r.workorder_head2head,r.service_reminder2reminder ServiceReminder_Code,  
 --(select top 1 reminder_name from TBL_SERVICE_REMINDER where row_id=r.service_reminder2reminder) as ServiceReminder_Text  
 --,r.created_date
 --   FROM TBL_WORKORDER_HEAD_REMINDER r  
 --   INNER JOIN TBL_WORKORDER_HEAD h ON h.row_id = r.workorder_head2head  
 --   WHERE h.row_id = @nEntityRowId ;  
  
    -- WorkOrderDetails  
    SELECT -1 as row_id,d.workorder2head,d.job_type JobType_Code ,  
 --(select top 1 job_type from TBL_JOB_SUBTYPE where row_id=d.job_type) as JobType_Text  
 (select top 1 name from TBL_APP_LIST_ELM where row_id=d.job_type) as JobType_Text,  
 d.job_subtype,  
 --,d.job_subtype JobSubType_Code,(select top 1 job_type from TBL_JOB_SUBTYPE where row_id=d.job_subtype) as JobSubType_Text,  
 d.service_job_type ServiceJobType_Code ,(select top 1 name from TBL_APP_LIST_ELM where row_id=d.service_job_type) as ServiceJobType_Text  
 ,d.service_subjobs,d.remarks
    FROM TBL_WORKORDER_DETAILS d  
    INNER JOIN TBL_WORKORDER_HEAD h ON h.row_id = d.workorder2head  
    WHERE h.row_id = @nEntityRowId ;  
  
    -- WorkOrderDetailSubJobs  
    --SELECT s.row_id,s.workorder_detail2detail,s.service_subjob2subjob,s.created_date  
    --FROM TBL_WORKORDER_DETAIL_SUBJOB s  
    --INNER JOIN TBL_WORKORDER_DETAILS d ON d.row_id = s.workorder_detail2detail  
    --INNER JOIN TBL_WORKORDER_HEAD h ON h.row_id = d.workorder2head  
    --WHERE h.row_id = @nEntityRowId OR @nEntityRowId = -1;  
END;  