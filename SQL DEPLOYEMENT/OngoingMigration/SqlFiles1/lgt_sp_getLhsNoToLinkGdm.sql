/* 
	Date			: 28-11-2023, 12-01-2024, 25-07-2024
	SP Name		: lgt_sp_getLhsNoToLinkGdm
	Description	: Get LHS No to link GDM to LHS from GDM new save process/flow
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLhsNoToLinkGdm' and type = 'P')
begin
   drop procedure lgt_sp_getLhsNoToLinkGdm;
end

go
--select * from TBL_BRANCH where branch_name like '%jai%'
--select * from TBL_BRANCH where branch_name like '%hub bhi%'

 --lgt_sp_getLhsNoToLinkGdm  @nVehicleNoRowId=268438306 ,@nLoginBranchRowId=268436372,@GdmBranchRowId=268436372
create procedure lgt_sp_getLhsNoToLinkGdm(
	@nVehicleNoRowId int,
	@nLoginBranchRowId int	
	,@GdmBranchRowId int=0
)	
as
begin
declare @Isroute int;
   select @Isroute= def_value  from tbl_APP_CONFIG_VAR where var_name ='IsRouteComp'
		select 
			cast(a.row_id as varchar) as Code, a.lhs_no as Text 
		from tbl_lhs_head a, tbl_vehicle_master b, tbl_app_list_elm c  ,TBL_LHS_ROUTE_SEQ d
		where b.row_id2lhs_Head = a.row_id
		and   a.lhs_status2app_elm = c.row_id		
		and   b.vehicle2branch = @nLoginBranchRowId
		and   a.lhs_curr_br2branch = @nLoginBranchRowId  -- take care of org and curr both branches
		and   b.row_id = @nVehicleNoRowId
		and   c.elm_ref in ('INITIATED','LHS_DISPATCHED','PARKED')
		and d.lhs_route2lhs_head =a.row_id
		and (@Isroute != 1 or d.lhs_via_br_2branches = @GdmBranchRowId)

	
		--select lhs_curr_br2branch,lhs_curr_br2branch,lhs_status2app_elm, veh_no2vehicle_master,* from TBL_LHS_HEAD where lhs_no='2500200226'
		--select vehicle2branch,row_id2lhs_Head,* from tbl_vehicle_master where rto_no='MH12EF7644'
		----select * from TBL_APP_LIST_ELM where row_id=268435499
		--select * from TBL_BRANCH where row_id=268436372
		--select lhs_via_br_2branches,* from TBL_LHS_ROUTE_SEQ where lhs_route2lhs_head=268564599
		----update tbl_vehicle_master set row_id2lhs_Head=268564596 where rto_no='MH12AU7525'



end;

go

/*
	exec lgt_sp_getLhsNoToLinkGdm @nVehicleNoRowId = 268435641, @nLoginBranchRowId = 268436333;
	go
*/
