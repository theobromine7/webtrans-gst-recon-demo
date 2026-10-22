CREATE OR ALTER PROCEDURE lgt_sp_getServiceEntryList --'268436706','AMH12KP7565','268436706'
(
    @nLoginUser INT = NULL,
    @sUmbrellaSearchText NVARCHAR(100) = NULL,  
    @dCreatedDate Datetime2(7) = null, 
    @nBranchRowId INT = NULL   
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        H.row_id,H.service_id ServiceId,H.created_date CreateDate ,
        H.vehicle2vehicle,
        V.rto_no AS  VehicleNo,
        H.driver_to2driver_master AS Driver_Code,
        D.name AS DriverName,
        H.assigned_to2user ,
        U.login_id AS AssignedTo
    FROM 
        TBL_SERVICEENTRY_HEAD H
        LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
        LEFT JOIN TBL_USER U ON H.assigned_to2user = U.row_id
        LEFT JOIN TBL_DRIVER_MASTER D ON H.driver_to2driver_master = D.row_id
        LEFT JOIN TBL_SERVICEENTRY_HEAD_REMINDER R ON R.serviceentry2head = H.row_id
        LEFT JOIN TBL_SERVICEENTRY_DETAILS WD ON WD.servicedetails2head = H.row_id
    WHERE 
       -- (@sUmbrellaSearchText IS NULL OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%')
		( @sUmbrellaSearchText IS NULL 
    OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
    OR H.service_id LIKE '%' + @sUmbrellaSearchText + '%')
        AND (@nBranchRowId IS NULL OR H.created_br2branch = @nBranchRowId)
	  
    GROUP BY 
        H.row_id, H.vehicle2vehicle, V.rto_no,H.service_id, 
        H.driver_to2driver_master, D.name,
        H.assigned_to2user, U.login_id,H.created_date
    ORDER BY 
        H.row_id DESC;
END;
GO
