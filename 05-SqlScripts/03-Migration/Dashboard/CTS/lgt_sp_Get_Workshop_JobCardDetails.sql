IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_Get_Workshop_JobCardDetails') 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Get_Workshop_JobCardDetails;
END
GO

CREATE PROCEDURE lgt_sp_Get_Workshop_JobCardDetails --lgt_sp_Get_Workshop_JobCardDetails 'ActiveInProgress'
(
    @FilterType VARCHAR(50) = NULL   -- AllCards / MechanicAssigned / WaitingForParts / ActiveInProgress
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CompleteStatusId INT;

    -- Get COMPLETE status
    SELECT TOP 1 @CompleteStatusId = row_id
    FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'COMPLETE'
    AND list_elm2app_list = (
        SELECT TOP 1 row_id 
        FROM TBL_APP_LIST 
        WHERE list_ref = 'JOBCARD_OPSSTATUS'
    );

    ---------------------------------------------------------
    -- MAIN QUERY (COMMON)
    ---------------------------------------------------------
    SELECT DISTINCT
        H.row_id,
        ISNULL(H.job_no,'-') AS JobNumber,
        FORMAT(H.created_date, 'dd/MM/yyyy') AS CreateDate,
		isnull(E.name,'') as Mechanic,
       -- H.vehicle2vehicle,
	   V.row_id,
        isnull(V.rto_no, '') AS VehicleNo,
        H.driver_to2driver_master AS Driver_Code,
        isnull((SELECT TOP 1 name FROM tbl_employee_master WHERE row_id = H.driver_to2driver_master), '') AS DriverName,
        (SELECT TOP 1 cust_name FROM tbl_bus_cust WHERE row_id = H.jobcard_cust2bc_cust) AS Customer,
        H.odometer,
        H.total_charges AS TotalCharges,
        H.estimated_datetime AS EstimatedDateTime,
        H.assigned_to2user
       -- H.is_waiting_for_part,
       -- H.ops_status2app_elm

    FROM TBL_JOBCARD_HEAD H WITH (NOLOCK)
    LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
	LEFT JOIN tbl_employee_master E ON H.assigned_to2user = E.row_id
    WHERE 
    (
        -------------------------------------------------
        -- ALL CARDS (OPEN)
        -------------------------------------------------
        (@FilterType = 'AllCards' AND 
            H.ops_status2app_elm NOT IN (@CompleteStatusId)
        )

        -------------------------------------------------
        -- MECHANIC ASSIGNED
        -------------------------------------------------
        OR (@FilterType = 'MechanicAssigned' AND 
            H.assigned_to2user IS NOT NULL 
            AND H.assigned_to2user <> ''
        )

        -------------------------------------------------
        -- WAITING FOR PARTS
        -------------------------------------------------
        OR (@FilterType = 'WaitingForParts' AND 
            H.is_waiting_for_part = 1
        )

        -------------------------------------------------
        -- ACTIVE IN PROGRESS
        -------------------------------------------------
       OR (
    @FilterType = 'ActiveInProgress'
    AND H.ops_status2app_elm NOT IN (
        SELECT row_id 
        FROM TBL_APP_LIST_ELM 
        WHERE elm_ref = 'INPROGRESS_START'
        AND list_elm2app_list = (
            SELECT TOP 1 row_id 
            FROM TBL_APP_LIST 
            WHERE list_ref = 'JOBCARD_OPSSTATUS'
        )
    )
)
)

    ORDER BY H.row_id DESC;

END
GO