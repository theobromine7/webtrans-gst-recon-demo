if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetAddTripData_ByLhsNo_Freight_tiger') and type = 'P')
begin
   drop procedure lgt_sp_GetAddTripData_ByLhsNo_Freight_tiger;
end

go
CREATE PROCEDURE lgt_sp_GetAddTripData_ByLhsNo_Freight_tiger
(
    @lhs_no VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
      
        --unload_city
		lh.lhs_no as feedUniqueId,
		vm.rto_no as vehicleNumber
		,lh.driver_contact as driverNumber,
		lh.driver_name as driverNumber,
		bc.cust_name as transporter_name
		,bc.billing_party_gst_no as transporter_name,
		'' as consignee_name,
		'' as consignee_name
		,fcity.city_name as load_city,
		tcity.city_name as unload_city

    FROM tbl_lhs_head lh
	left join TBL_VEHICLE_MASTER vm on vm.row_id= lh.veh_no2vehicle_master
	left join TBL_BUS_CUST bc on bc.row_id= lh.lhs_veh_vendor2bus_cust
	--left join TBL_BUS_CUST consinee on consinee.row_id= lh.con
	left join TBL_CITY fcity on fcity.row_id= lh.from_city2city
	left join TBL_CITY tcity on tcity.row_id= lh.lhs_city2city
    WHERE lh.lhs_no = @lhs_no;
END

--select  trip_id,* from tbl_lhs_head   where lhs_no='2639005755'