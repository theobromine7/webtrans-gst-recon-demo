/* 
	Date			: 21-02-2024
	SP Name		: lgt_sp_getNewLhsEntryRouteData
	Description	: Fetch routes for new LHS using from and final branch ids
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getNewLhsEntryRouteData' and type = 'P')
begin
   drop procedure lgt_sp_getNewLhsEntryRouteData;
end

go

create procedure lgt_sp_getNewLhsEntryRouteData(
	@nFromBranchRowId int,
	@nFinalBranchRowId int,
	@nLhsHeadRowId int
)	
as
begin
	declare @nLhsRoutesCount int = 0, @nRouteStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_ROUTE_STATUS','DISPATCHED');

	select 
		route_details.sequenceid as seq_no, sysdatetime() as linked_dt,
		route_master.frombr2site as RouteAddressBranch_Code, 
			(select branch_name from tbl_branch where row_id = route_master.frombr2site) as RouteAddressBranch_Text,
		cast(row_number() over(order by route_details.sequenceid) as int) as row_id, 0 as lhs_route2lhs_head,
		@nFromBranchRowId as RouteAddressBranch_Code, 
			(select branch_name from tbl_branch where row_id = @nFromBranchRowId) as RouteAddressBranch_Text,
		route_details.visitingbr2site as RouteViaBranch_Code, branch.branch_name  as RouteViaBranch_Text, 
		cast(@nRouteStatusRowId as varchar) as RouteStatus_Code, '' as RouteStatus_Text, 
		case when route_details.sequenceid = 1 then cast(0 as float) else cast(route_details.dist_km as float) end as distance,		
		null as eta, '' as eta_hours_mins		
	from tbl_route_master route_master
		inner join tbl_route_details route_details on route_master.row_id = route_details.routedetails2routehead
		inner join tbl_branch branch on route_details.visitingbr2site = branch.row_id
	where route_master.frombr2site = @nFromBranchRowId
	and	route_master.tobr2site = @nFinalBranchRowId
	order by route_details.sequenceid;
end;

go

/*
	exec lgt_sp_getNewLhsEntryRouteData @nFromBranchRowId=268436333, @nFinalBranchRowId = 268436518, @nLhsHeadRowId = 0;
	go
*/
