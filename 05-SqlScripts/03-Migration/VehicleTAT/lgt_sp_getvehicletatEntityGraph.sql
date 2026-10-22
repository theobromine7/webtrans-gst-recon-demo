if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getVehicleTatEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getVehicleTatEntityGraph;
end
go
 -- lgt_sp_getVehicleTatEntityGraph 4045
create PROCEDURE lgt_sp_getVehicleTatEntityGraph 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT 
        d.row_id,
        d.from_branch2branch AS FromBranch_Code,
        fb.branch_name AS FromBranch_Text,
        d.to_branch2branch AS ToBranch_Code,
        tb.branch_name AS ToBranch_Text,
        d.from_city2city AS FromCity_Code,
        fc.city_name AS FromCity_Text,
        d.to_city2city AS ToCity_Code,
        tc.city_name AS ToCity_Text,
        d.from_km,
        d.to_km,
        d.customer2bus_cust AS Customer_Code,
        cust.cust_name AS Customer_Text,
        d.vehicle_type2vehicle_type as VehicleType_Code,
		vt.type_id AS VehicleType_Text,
        d.tatdays_internal,
        d.tatdays_customer,
		d.dktFlag
    FROM 
        tbl_vehicle_tat d
		left join tbl_branch fb with (nolock) on fb.row_id = d.from_branch2branch
		left join tbl_branch tb with (nolock) on tb.row_id = d.to_branch2branch
		left join tbl_city fc with (nolock) on fc.row_id = d.from_city2city
		left join tbl_city tc with (nolock) on tc.row_id = d.to_city2city
		left join tbl_bus_cust cust with (nolock) on cust.row_id = d.customer2bus_cust
		left join tbl_vehicle_type vt with (nolock) on vt.row_id = d.vehicle_type2vehicle_type
    WHERE 
        d.row_id = @nEntityRowId;
END



