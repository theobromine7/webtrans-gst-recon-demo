IF EXISTS (
    SELECT 1
    FROM sys.all_objects
    WHERE LOWER(name) = LOWER('lgt_sp_SelectVehicleNos')
      AND type = 'P'
)
    DROP PROCEDURE dbo.lgt_sp_SelectVehicleNos;
GO

CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleNos]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000)
)
AS
BEGIN
    SELECT TOP (@nTopRows)
        a.row_id AS Code,
        a.rto_no AS Text,
        b.type_id AS VehicleType,
        c.elm_ref AS VehicleNature,
        d.cust_name AS VehicleVendor
    FROM tbl_vehicle_master a
    INNER JOIN tbl_vehicle_type b ON a.vehicle2vehicle_type = b.row_id
    INNER JOIN tbl_app_list_elm c ON a.vehicle_ownership2app_elm = c.row_id
    INNER JOIN tbl_bus_cust d ON a.veh_vendor2account = d.row_id

    WHERE c.elm_ref = 'OWNED'

    ORDER BY a.rto_no;
END;
GO