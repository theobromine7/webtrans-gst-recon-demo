



CREATE OR ALTER PROCEDURE lgt_sp_getServiceEntryEntityGraph --2003
    @nEntityRowId INT= null
AS
BEGIN
    SET NOCOUNT ON;

    
  
SELECT row_id,service_id,(select top 1 workorder_id from TBL_WORKORDER_HEAD where row_id=workorderid2WorkOrder_Head)workorder_id,vehicle2vehicle VehicleNo_Code,(select top 1 rto_no from TBL_VEHICLE_MASTER where row_id=vehicle2vehicle) VehicleNo_Text,
vender_to2vender_master VenderName_Code,(select top 1 cust_name from tbl_bus_cust where row_id=vender_to2vender_master) VenderName_Text,
driver_to2driver_master DriverName_Code,(select top 1 name from tbl_driver_master where row_id=driver_to2driver_master) DriverName_Text
, assigned_to2user AssignedTo_Code,(select top 1 login_id from TBL_USER where row_id=assigned_to2user) AssignedTo_Text,

created_br2branch CreatedBranch_Code, (select top 1 branch_name from TBL_BRANCH where row_id=created_br2branch) CreatedBranch_Text, odometer,

initial_notes, created_by2user CreatedBy_Code,(select top 1 login_id from TBL_USER where row_id=created_by2user) CreatedBy_Text,
created_date, updated_by2user UpdatedBy_Code,(select top 1 login_id from TBL_USER where row_id=updated_by2user) UpdatedBy_Text,
updated_date, createdIp,
created_for2account CreatedForAccount_Code ,(select top 1 name from TBL_BUS_ACC where row_id=created_for2account) CreatedForAccount_Text,
created2bus_dept CreatedForBusDept_Code,(select top 1 name from TBL_BUS_DEPT where row_id=created2bus_dept) CreatedForBusDept_Text,
invoice_date,invoice_no,paid_date,transactionid,workorderid2WorkOrder_Head,payment_mode2app_elm ModeOfPayment_Code,
 (select top 1 [name] from TBL_APP_LIST_ELM where row_id=payment_mode2app_elm) ModeOfPayment_Text
FROM TBL_SERVICEENTRY_HEAD 
WHERE row_id = @nEntityRowId ;

 --   -- WorkOrderHeadReminders
 --   SELECT r.row_id,r.serviceentry2head,r.service_reminder2reminder ServiceReminder_Code,
	--(select top 1 reminder_name from TBL_SERVICE_REMINDER where row_id=r.service_reminder2reminder) as ServiceReminder_Text
	--,r.created_date
 --   FROM TBL_SERVICEENTRY_HEAD_REMINDER r
 --   INNER JOIN TBL_SERVICEENTRY_HEAD h ON h.row_id = r.servicedetails2head
 --   WHERE h.row_id = @nEntityRowId ;

    -- WorkOrderDetails
    SELECT d.row_id,d.servicedetails2head,d.job_type JobType_Code ,
	--(select top 1 job_type from TBL_JOB_SUBTYPE where row_id=d.job_type) as JobType_Text
	(select top 1 name from TBL_APP_LIST_ELM where row_id=d.job_type) as JobType_Text,
	d.job_subtype,
	--,d.job_subtype JobSubType_Code,(select top 1 job_type from TBL_JOB_SUBTYPE where row_id=d.job_subtype) as JobSubType_Text,
	d.service_job_type ServiceJobType_Code ,(select top 1 name from TBL_APP_LIST_ELM where row_id=d.service_job_type) as ServiceJobType_Text
	,d.service_subjobs,d.remarks,d.service_repairersn_type ServiceRepaireResonType_Code,
	(select top 1 reason_name from TBL_SERVICE_REPAIR_REASON_TYPE where row_id=d.service_repairersn_type) ServiceRepaireResonType_Text
    FROM TBL_SERVICEENTRY_DETAILS d
    INNER JOIN TBL_SERVICEENTRY_HEAD h ON h.row_id = d.servicedetails2head
    WHERE h.row_id = @nEntityRowId ;

    
END;
GO
