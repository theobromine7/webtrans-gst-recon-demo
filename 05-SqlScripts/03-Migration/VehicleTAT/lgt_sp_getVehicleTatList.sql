if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getVehicleTatList') and type = 'P')
begin
 drop procedure lgt_sp_getVehicleTatList;
end
go
 -- lgt_sp_getVehicleTatList '%'
create PROCEDURE lgt_sp_getVehicleTatList (
  @sUmbrellaSearchText varchar(30)
)
AS
BEGIN
  SELECT TOP 1000
    vt.row_id AS RowId,
    isnull(b1.branch_name,'') AS FromBranch,
    isnull(b2.branch_name,'') AS ToBranch,
    isnull(c1.city_name,'') AS FromCity,
    isnull(c2.city_name,'') AS ToCity,
    vt.from_km As FromKm,
    vt.to_km As ToKm,
    isnull(cus.cust_name,'') AS Customer,
    isnull(v.type_id,'') AS VehicleType,
    vt.tatdays_internal As TatDaysInternal,
    vt.tatdays_customer As TatDaysCustomer,
	isnull(vt.DktFlag, 0) AS DktFlag

  FROM tbl_vehicle_tat vt
  left JOIN TBL_BRANCH b1 with (nolock) ON vt.from_branch2branch = b1.row_id
  left JOIN TBL_BRANCH b2 with (nolock) ON vt.to_branch2branch = b2.row_id
  left JOIN TBL_CITY c1 with (nolock) ON vt.from_city2city = c1.row_id
  left JOIN TBL_CITY c2 with (nolock) ON vt.to_city2city = c2.row_id
  left JOIN TBL_BUS_CUST cus with (nolock) ON vt.customer2bus_cust = cus.row_id
  left JOIN TBL_VEHICLE_TYPE v with (nolock) ON vt.vehicle_type2vehicle_type = v.row_id

  WHERE (cus.cust_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (b1.branch_name LIKE '%' + @sUmbrellaSearchText + '%') 
		OR (b2.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (c1.city_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (c2.city_name LIKE '%' + @sUmbrellaSearchText + '%')
       -- OR(v.type_id LIKE '%' + @sUmbrellaSearchText + '%')-- Assuming type_id is the correct column
  ORDER BY vt.row_id DESC;
END;


