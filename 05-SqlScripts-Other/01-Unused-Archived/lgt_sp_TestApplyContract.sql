if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_TestApplyContract' and type = 'P')
begin
   drop procedure lgt_sp_TestApplyContract;
end

go

create procedure lgt_sp_TestApplyContract(
   @sLhsno varchar(30)
)   
as
begin 
   declare @nVehicleNoRowId int = 0, @nVehicleVendorRowId int = 0, @sLhsDate varchar(10) = '';
   declare @nFromBranchRowId int = 0,  @nToBranchRowId int = 0;
   
	select 
		@nVehicleNoRowId = veh_no2vehicle_master, @nVehicleVendorRowId = lhs_veh_vendor2bus_cust,
		@nFromBranchRowId = lhs_org_br2branch, @nToBranchRowId = lhs_final_br2branch, @sLhsDate = format(getdate(), 'yyyy-MM-dd')
	from tbl_lhs_head
	where lhs_no = @sLhsno; 
   
	exec lgt_sp_ApplyLhsPurchaseContract
		@nCallingContext = 0, @sLoadTypeRefText = 'REGULAR_GDM', @nVehicleNoRowId = @nVehicleNoRowId, @sLhsDate = @sLhsDate,
		@nVehicleVendorRowId = @nVehicleVendorRowId, @nFromBranchRowId = @nFromBranchRowId, @nToBranchRowId = @nToBranchRowId,   
		@nFromCityRowId = 0,   @nToCityRowId = 0,  @nLhsDistance = 0, @nLhsWeight = 0.0;
end;

go

/*
	exec lgt_sp_TestApplyContract @sLhsno = '2239005612';
*/