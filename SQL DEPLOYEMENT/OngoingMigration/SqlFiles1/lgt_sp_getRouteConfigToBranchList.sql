/* 
	Date			: 15-12-2023
	SP Name		: lgt_sp_getRouteConfigToBranchList
	Description	: Get allowed to branch list for GC list filter only for regular GDM type
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getRouteConfigToBranchList' and type = 'P')
begin
   drop procedure lgt_sp_getRouteConfigToBranchList;
end

go

create procedure lgt_sp_getRouteConfigToBranchList(
	@nGdmFromBranchRowId int,
	@nGdmToBranchRowId int
)	
as
begin
	select distinct 
		t1.to_allowed_station_branch_id as gc_allowed_to_branch_row_id
	from tbl_route_file_detail t1      
	inner join 
		tbl_route_file_gdm_master t2 on t2.row_id = t1.route_file_gdm_master_id      
		and t2.route_file_master_id = t1.route_file_master_id      
		and t2.gdm_from_branch_id = @nGdmFromBranchRowId         
		and t2.gdm_to_branch_id = @nGdmToBranchRowId;    
end;

go

/*
	exec lgt_sp_getRouteConfigToBranchList @nGdmFromBranchRowId = 268436254, @nGdmToBranchRowId = 268436238;
	go
*/
