if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLhsFleetList' and type = 'P')
begin
   drop procedure lgt_sp_getLhsFleetList;
end

go
--lgt_sp_getLhsFleetList 268436023,'%%',1
create procedure lgt_sp_getLhsFleetList
	@nLoginBranch int,
	@sUmbrellaSearchText varchar(30),
	@lIsShowOpenLhsList bit	
as
begin
			declare @nLhsTypeRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FLEET_LHS')
			--select @nLhsTypeRowId
	select top 200
		a.row_id, a.lhs_no, format(a.create_dt,'dd-MM-yyyy') as create_dt, 
		--a.lhs_org_br2branch as OriginalBranch_Code, b.branch_name as OriginalBranch_Text,
		a.lhs_type2app_list_elm as LhsType_Code, (select name from tbl_app_list_elm where row_id = a.lhs_type2app_list_elm) as LhsType_Text,
		--a.lhs_curr_br2branch as CurrentBranch_Code, b.branch_name as CurrentBranch_Text,
		isnull(a.lhs_final_br2branch,'') as FinalBranch_Code,  isnull(c.branch_name,'') as FinalBranch_Text,
		a.lhs_status2app_elm as Status_Code, e.name as Status_Text,
		a.load_type2app_list_elm as LoadType_Code, (select name from tbl_app_list_elm where row_id = a.load_type2app_list_elm) as LoadType_Text,
		a.veh_no2vehicle_master as VehicleRtoNo_Code, d.rto_no as VehicleRtoNo_Text,
		a.lhs_veh_type2vehicle_type as VehicleType_Code, (select type_id from tbl_vehicle_type where row_id = a.lhs_veh_type2vehicle_type) as VehicleType_Text,
		a.lhs_veh_vendor2bus_cust as VehicleVendor_Code, (select cust_name from tbl_bus_cust where row_id = a.lhs_veh_vendor2bus_cust) as VehicleVendor_Text
	from 
		tbl_lhs_head a,
		--tbl_branch b,
		tbl_branch c,
		tbl_vehicle_master d, tbl_app_list_elm e
	where
	--a.lhs_curr_br2branch = b.row_id and
	  
	a.lhs_final_br2branch = c.row_id
	and   a.veh_no2vehicle_master = d.row_id
	and   a.lhs_status2app_elm = e.row_id
	and   a.lhs_org_br2branch = @nLoginBranch
	and (a.lhs_type2app_list_elm = @nLhsTypeRowId )


	and   1 = case 
			when (@lIsShowOpenLhsList < 1) and (e.elm_ref in ('PARKED','LHS_STATUS_CLOSED')) then 1
			   when (@lIsShowOpenLhsList > 0)and (e.elm_ref  not in ('PARKED','LHS_STATUS_CLOSED'))  then 1  
			else 0
		end
	and  1 = case
			when @sUmbrellaSearchText ='%' then 1
			when a.lhs_no like @sUmbrellaSearchText then 1
			when d.rto_no like @sUmbrellaSearchText then 1
			else 0
		end			
	order by a.create_dt desc;
end;

go

/*
	exec lgt_sp_getLhsList	@nLoginBranch = 268435724, @sUmbrellaSearchText = '%MH12%',	@lIsShowOpenLhsList = 0;
*/



--update tbl_lhs_head set lhs_final_br2branch=268436378 where row_id=500001421