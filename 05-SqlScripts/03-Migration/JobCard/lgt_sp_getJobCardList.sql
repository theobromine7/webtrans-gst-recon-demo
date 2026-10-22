if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getJobCardList') and type = 'P') 
begin
 drop procedure lgt_sp_getJobCardList;
end
go
--lgt_sp_getJobCardList 
CREATE  PROCEDURE lgt_sp_getJobCardList
(
    @nLoginUser INT = NULL,
    @sUmbrellaSearchText NVARCHAR(100) = NULL,  
    @dCreatedDate DATETIME2(7) = NULL,
	@dToDate DATETIME2(7) = NULL,
    @nBranchRowId INT = NULL,
	@TabChoice NVARCHAR(50) = NULL  
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Distinct
        H.row_id,
        IsNULL(H.job_no,'-') AS JobNumber,
       -- H.created_date AS CreateDate,
		FORMAT(H.created_date, 'dd/MM/yyyy') AS CreateDate,
        H.vehicle2vehicle,
        V.rto_no AS VehicleNo,
        H.driver_to2driver_master AS Driver_Code,
		--(select top 1 name from tbl_employee_mAster where row_id=H.driver_to2driver_master) AS DriverName,
	    ISNULL((SELECT TOP 1 Name FROM tbl_employee_master WHERE row_id = H.driver_to2driver_master),'') AS DriverName,
		(select top 1 cust_name from tbl_bus_cust where row_id=H.jobcard_cust2bc_cust) Customer,
       -- D.name AS DriverName,
       -- H.assigned_to2user,
       -- (select top 1 name from tbl_employee_mAster where row_id=H.assigned_to2user) AS AssignedTo,
       -- H.vender_to2vender_master AS Vendor_Code,
       -- VM.name AS VendorName,
        H.odometer,
       -- H.workorderid2WorkOrder_Head AS WorkOrderId,
       -- H.transactionid,
        --H.total_charges AS TotalCharges,
		H.total_charges + ISNULL((
    SELECT SUM(ISNULL(RRD.grand_amount, 0))
    FROM TBL_REPAIR_ISSUE_HEAD RH
    INNER JOIN TBL_REPAIR_ISSUE_DETAIL RD 
        ON RH.row_id = RD.row_id2repairIssueHead
    LEFT JOIN TBL_REPAIR_RECEIVE_HEAD RRH 
        ON RRH.row_id2repair_issue_head = RH.row_id
    LEFT JOIN TBL_REPAIR_RECEIVE_DETAIL RRD 
        ON RRD.row_id2rpr_rcv_head = RRH.row_id
        AND RRD.row_id2item_master = RD.repair_iss2item_master
    WHERE RH.asseterepair2jobcard = H.row_id
), 0) AS TotalCharges,
		H.estimated_datetime EstimatedDateTime,
		isnull(usr.login_id,'') as CreatedUser,
		H.labour_charges as LabourCharges,
		H.parts_charges as PartCharges,
		--H.sro_charges as SroCharges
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
        WHERE RH.asseterepair2jobcard = H.row_id
    ), 0) AS SroCharges

      --  H.currency
        --,H.is_approved AS IsApproved
    FROM 
        TBL_JOBCARD_HEAD H
        LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
        LEFT JOIN tbl_employee_mAster U ON H.assigned_to2user = U.row_id
        LEFT JOIN TBL_DRIVER_MASTER D ON H.driver_to2driver_master = D.row_id
		LEFT JOIN tbl_user usr ON H.created_by2user = usr.row_id
       -- LEFT JOIN TBL_VENDER_MASTER VM ON H.vender_to2vender_master = VM.row_id
    WHERE 
        (@sUmbrellaSearchText IS NULL 
         OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
         OR H.job_no LIKE '%' + @sUmbrellaSearchText + '%'
        )
		AND (
        (@TabChoice IS NULL OR @TabChoice = 'Closed' 
            and  (H.ops_status2app_elm IN (select row_id from TBL_APP_LIST_ELM where elm_ref='COMPLETE'and 
			list_elm2app_list=(SELECT top 1 row_id FROM TBL_APP_LIST WHERE list_ref = 'JOBCARD_OPSSTATUS') ))
        )
        OR 
        (@TabChoice IS NULL OR @TabChoice = 'Open' 
           and  (H.ops_status2app_elm  NOT IN ( select row_id from TBL_APP_LIST_ELM where elm_ref='COMPLETE' 
		   and list_elm2app_list=(SELECT top 1 row_id FROM TBL_APP_LIST WHERE list_ref = 'JOBCARD_OPSSTATUS') ))
         )
	   )
        AND (@nBranchRowId IS NULL OR H.created_br2branch = @nBranchRowId)
        --AND (@dCreatedDate IS NULL OR CAST(H.created_date AS DATE) = CAST(@dCreatedDate AS DATE))
		AND ( ISNULL(NULLIF(@dCreatedDate, ''), '') = '' OR H.created_date >= CAST(@dCreatedDate AS DATE))
        AND (ISNULL(NULLIF(@dToDate, ''), '') = '' OR H.created_date < DATEADD(DAY, 1, CAST(@dToDate AS DATE)))

    GROUP BY 
        H.row_id, H.job_no, H.created_date, H.vehicle2vehicle, V.rto_no,
        H.driver_to2driver_master, D.name,-- H.assigned_to2user,
		U.name,H.jobcard_cust2bc_cust,
		H.estimated_datetime,
		usr.login_id,
       -- H.vender_to2vender_master,
		--VM.name,
		H.odometer, H.workorderid2WorkOrder_Head,
         H.total_charges,--, H.currency, 
		--H.is_approved
		H.labour_charges,
		H.parts_charges,
		H.sro_charges
    ORDER BY 
        H.row_id DESC;
END;
GO