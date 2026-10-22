----  exec lgt_sp_getVehicleList '';
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getVehicleList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getVehicleList;
END
GO

CREATE PROCEDURE lgt_sp_getVehicleList
(
    @sUmbrellaSearchText VARCHAR(30) = '%'
)
AS
BEGIN
    SELECT TOP 1000
	
	V.row_id as RowId,
        V.rto_no AS VehicleNumber,
       isnull(V.chasis_no,'') AS ChasisNumber,
        
    ISNULL(CONVERT(VARCHAR(10), V.permit_dt, 103), '') AS PermitDate,        -- dd/MM/yyyy
    ISNULL(CONVERT(VARCHAR(10), V.rto_reg_dt, 103), '') AS RtoRegistrationDate,
    ISNULL(CONVERT(VARCHAR(10), V.puc_dt, 103), '') AS PucDate,
    ISNULL(CONVERT(VARCHAR(10), V.fitness_check, 103), '') AS FitnessCheckDate,

        isnull(VT.[type_id],'') AS VehicleType,
        isnull(elm_own.[name],'' )AS Nature,
        isnull(BC.cust_name,'') AS VehicleVendorAccount,
        isnull(elm_status.[name],'') AS Status

    FROM dbo.TBL_VEHICLE_MASTER V
    LEFT JOIN TBL_VEHICLE_TYPE VT WITH (NOLOCK) 
        ON V.vehicle2vehicle_type = VT.row_id
    LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK) 
        ON V.veh_vendor2account = BC.row_id
    LEFT JOIN TBL_APP_LIST_ELM elm_own WITH (NOLOCK) 
        ON V.vehicle_ownership2app_elm = elm_own.row_id
    LEFT JOIN TBL_APP_LIST_ELM elm_status WITH (NOLOCK) 
        ON V.[veh_cond_status2app_elm]= elm_status.row_id 
    WHERE 
        (V.rto_no LIKE '%' + @sUmbrellaSearchText + '%')
        OR (CAST(VT.[type_id] AS VARCHAR) LIKE '%' + @sUmbrellaSearchText + '%') -- Handling type_id if numeric
    ORDER BY V.row_id DESC;
END
GO


