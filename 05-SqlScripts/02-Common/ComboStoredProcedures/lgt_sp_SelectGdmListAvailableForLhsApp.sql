/* 
	Date			: 28-02-2024
	SP Name		: lgt_sp_SelectGdmListAvailableForLhs
	Description	: Fetch GDMs available for loading into LHS 
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectGdmListAvailableForLhsApp' and type = 'P')
begin
   drop procedure lgt_sp_SelectGdmListAvailableForLhsApp;
end

go
-- lgt_sp_SelectGdmListAvailableForLhsApp 100,'%','%','','Regular','268436349','268441282','268495588'
create procedure lgt_sp_SelectGdmListAvailableForLhsApp(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLhsLoadType varchar(200),
	@sCurrBranchRowId varchar(15),
	@sVehicleRowId varchar(15),
	@sVehicleVendor varchar(15)
	--@sGdmId varchar(15)
)	
as
begin
	select top (@nTopRows)
		a.row_id as Code, a.gdm_id Text, a.create_date as GdmCreatedDate,
		a.driver_name as GdmDriverName,
		a.veh_cell_no as GdmVehicleCellNo,
		b.elm_ref as GdmType, c.elm_ref as GdmStatus, a.gdm_vehicle2vehicle as VehicleNoCode , d.rto_no as VehicleNo, 
		cast(a.gdm_from_br2branch as varchar) as GdmFromBranch_Code, (select branch_name from tbl_branch where row_id = a.gdm_from_br2branch) as GdmFromBranch_Text,
		cast(a.gdm_to_br2branch as varchar) as GdmToBranch_Code, (select branch_name from tbl_branch where row_id = a.gdm_to_br2branch) as GdmToBranch_Text,		
		(select sum(lr_itm_qty) from tbl_gdm_details where gdm_det2gdm_head = a.row_id) as GdmQuantity,
		a.gdm_weight as GdmWeight, format(a.reporting_date, 'yyyy-MM-dd hh:mm:ss tt') as GdmEta, a.driver_amount, format(getdate(),'yyyy-MM-dd') as linked_dt		
	from tbl_gdm_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_vehicle_master d
	where a.load_type2app_list_elm = b.row_id
	 and  a.gdm_status2app_elm = c.row_id
	and   a.gdm_vehicle2vehicle = d.row_id
	and   a.gdm_create2branch= cast(@sCurrBranchRowId as int)
	and   (a.gdm_vehicle2vehicle = cast(@sVehicleRowId as int) or a.gdm_vehicle2vehicle=null)
	and   a.gdm_veh2bus_cust = cast(@sVehicleVendor as int)
	and   b.name = @sLhsLoadType    
	--and   a.gdm_id = @sGdmId
	and   c.elm_ref in ('DISPATCH','LOADING')
	order by a.row_id desc;  
	
	exit_proc:
end;

go

/*
	exec lgt_sp_SelectGdmListAvailableForLhs 
		@nTopRows = 400, @sUserSearchText = '', @sUmbrellaSearchText = '', @sExcludeRowIds = '',
		@sLhsLoadType = 'REGULAR_GDM', @sCurrBranchRowId = '0', @sVehicleRowId = '268485481';
*/
