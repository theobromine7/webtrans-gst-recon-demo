
CREATE OR ALTER PROCEDURE lgt_sp_getWorkOrderList --'268436706','','268436706'
(
    @nLoginUser INT = NULL,
    @sUmbrellaSearchText NVARCHAR(100) = NULL, 
	@dCreatedDate Datetime2(7) = null, 
    @nBranchRowId INT = NULL ,
	@TabChoice varchar(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        H.row_id, H.workorder_id WorkorderId,H.created_date CreatedDate ,
        H.vehicle2vehicle,
        V.rto_no VehicleNo,
        H.driver_to2driver_master  Driver_Code,
		(select top 1 name from tbl_driver_master where row_id=H.driver_to2driver_master) DriverName,
        H.assigned_to2user,
        U.login_id AS AssignedTo,
        H.start_date StartDate,
        H.due_date DueDate,( select top 1 name from TBL_AREA where row_id=H.work_location) as WorkLocation
        
    FROM 
        TBL_WORKORDER_HEAD H
        LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
        LEFT JOIN TBL_USER U ON H.assigned_to2user = U.row_id
        LEFT JOIN TBL_WORKORDER_HEAD_REMINDER R ON R.workorder_head2head = H.row_id
        LEFT JOIN TBL_WORKORDER_DETAILS WD ON WD.workorder2head = H.row_id
		
    WHERE 
        (@sUmbrellaSearchText IS NULL OR 
             V.rto_no LIKE '%' + @sUmbrellaSearchText + '%' OR  H.workorder_id LIKE '%' + @sUmbrellaSearchText + '%' ) 
        AND (@nBranchRowId IS NULL OR H.created_br2branch= @nBranchRowId)
    --    	AND NOT EXISTS (
    --SELECT 1 
    --FROM TBL_SERVICEENTRY_HEAD S
    --WHERE S.workorderid2WorkOrder_Head = H.row_id)
	AND (
            (@TabChoice = 'Closed' AND EXISTS (
                SELECT 1 
                FROM TBL_SERVICEENTRY_HEAD S
                WHERE S.workorderid2WorkOrder_Head = H.row_id
            ))
            OR
            (@TabChoice = 'Open' AND NOT EXISTS (
                SELECT 1 
                FROM TBL_SERVICEENTRY_HEAD S
                WHERE S.workorderid2WorkOrder_Head = H.row_id
            ))
        )
    GROUP BY 
        H.row_id, H.vehicle2vehicle, V.rto_no,H.workorder_id, 
        H.driver_to2driver_master,  
        H.assigned_to2user, U.login_id,
        H.start_date, H.due_date,H.work_location,H.created_date 
    ORDER BY 
        H.row_id DESC;
END
GO
