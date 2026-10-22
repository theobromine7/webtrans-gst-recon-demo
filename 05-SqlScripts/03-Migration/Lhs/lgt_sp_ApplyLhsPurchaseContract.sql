/* 
   Date          : 22-03-2024
   SP Name       : lgt_sp_ApplyLhsPurchaseContract
   Description   : This SP will apply or execute LHS purhcase contract
   Calling		  : Will be called from LHS apply contract and LAR component also	
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_ApplyLhsPurchaseContract' and type = 'P')
begin
   drop procedure lgt_sp_ApplyLhsPurchaseContract;
end

go

create procedure lgt_sp_ApplyLhsPurchaseContract(
   @nCallingContext int,
   @sLoadTypeRefText varchar(30),                                       
   @nVehicleNoRowId int,
   @nVehicleVendorRowId int,
   @nFromBranchRowId int,
   @nToBranchRowId int,   
   @nFromCityRowId int,
   @nToCityRowId int,
   @sLhsDate varchar(10),
   @nLhsDistance int,	-- distance vs final branch in tbl_lhs_route_seq
   @nLhsWeight float		-- sum of weights of all GDMs added in LHS 
)   
as
begin 
	declare @sCustomErrMsg varchar(500) = '', @nNoOfContracts int = 0, @nNoOfGeoScopes int = 0, @sGeoScopeType varchar(100) = '';	
	
	/* All table types needed are below */
	declare @aContracts table (row_id int primary key, self_contract bit);
	declare @aGeoScopes_Initial 
      table(cntr_row_id int, geo_scope_row_id int);

	/* Get all base inputs can make this as udt to avoid too long dump code taking too much space */	
	declare @nActiveRowId int = 0, @nPurchaseTypeRowId int = 0, @nFinalizedRowId int = 0;	
	declare @nFromRegionRowId int = 0, @nFromAreaRowId int = 0, @nToRegionRowId int = 0, @nToAreaRowId int = 0;
	declare @nVehicleTypeRowId int = 0; 

	select @nFromRegionRowId = isnull(branch_region2region,0) from tbl_branch where row_id = @nFromBranchRowId;
	select @nFromAreaRowId = isnull(b.address2area,0) 
		from tbl_branch a, tbl_address b 
		where a.br_primary_add2address = b.row_id
		and   a.row_id = @nFromBranchRowId;

	select @nToRegionRowId = isnull(branch_region2region,0) from tbl_branch where row_id = @nToBranchRowId;
	select @nToAreaRowId = isnull(b.address2area,0) 
		from tbl_branch a, tbl_address b 
		where a.br_primary_add2address = b.row_id
		and   a.row_id = @nToBranchRowId;
		
	select @nActiveRowId = b.row_id 
		from tbl_app_list a, tbl_app_list_elm b
		where b.list_elm2app_list = a.row_id
		and   a.list_ref = 'OBJECT_STATUS'
		and   b.elm_ref = 'ACTIVE';
		
	select @nPurchaseTypeRowId = b.row_id 
		from tbl_app_list a, tbl_app_list_elm b
		where b.list_elm2app_list = a.row_id
		and   a.list_ref = 'CONTRACT_TYPES'
		and   b.elm_ref = 'PURCHASE';

	select @nFinalizedRowId = b.row_id 
		from tbl_app_list a, tbl_app_list_elm b
		where b.list_elm2app_list = a.row_id
		and   a.list_ref = 'CONTRACT_STATUS'
		and   b.elm_ref = 'CONTRACT_FINALIZED';
	
	select @nVehicleTypeRowId = a.row_id  
		from tbl_vehicle_type a, tbl_vehicle_master b
		where b.vehicle2vehicle_type = a.row_id
		and   b.row_id = @nVehicleNoRowId;

	/* Get single vendor or many self contracts */
	insert into @aContracts
		select 
			a.row_id, cast(case when a.self_contract > 0 then 1 else 0 end as bit) as self_contract
		from tbl_cntr_head a, tbl_bus_cust b 
		where a.cntr_party2bus_cust = b.row_id 
		and   a.cntr_validstatus2app_elm = @nActiveRowId
		and   a.cntr_status2app_elm = @nFinalizedRowId
		and   a.cntr_type2app_elm = @nPurchaseTypeRowId
		and   b.row_id = @nVehicleVendorRowId
		and   @sLhsDate between a.eff_dt and a.end_dt;
	
	set @nNoOfContracts = @@rowcount;   
   if @nNoOfContracts > 0 goto Filter_Geoscopes; 	

Get_Self_Contract:
	delete from @aContracts;

	insert into @aContracts
		select 
			a.row_id, cast(case when a.self_contract > 0 then 1 else 0 end as bit) as is_self_contract
		from tbl_cntr_head a
		where a.cntr_validstatus2app_elm = @nActiveRowId
		and   a.cntr_status2app_elm = @nFinalizedRowId
		and   a.cntr_type2app_elm = @nPurchaseTypeRowId
		and   a.self_contract > 0
		and   @sLhsDate between a.eff_dt and a.end_dt;
   	
   	set @nNoOfContracts = @@rowcount;   	
   	if @nNoOfContracts < 1 goto GeoScopes_Found_Or_Zero_Contracts;   	 
   	
Filter_Geoscopes:
   /* Check for 'Area To Branches' (from_br_area2area, cntr_to_br2branch) */
   insert into @aGeoScopes_Initial
      select a.row_id as cntr_row_id, b.row_id as geo_scope_row_id
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id      
      and   b.from_br_area2area = @nFromAreaRowId
      and   c.cntr_to_br2branch = @nToBranchRowId
      and   b.from_km > 0;
	
   set @nNoOfGeoScopes = @@rowcount;
   set @sGeoScopeType = 'Area To Branches';
   if (@nNoOfGeoScopes > 0) goto GeoScopes_Found_Or_Zero_Contracts; 
	
	/* Check for 'Branch To Areas' (from_br2branch, cntr_to_area2area) */	
   insert into @aGeoScopes_Initial
      select a.row_id as cntr_row_id, b.row_id as geo_scope_row_id
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id      
      and   b.from_br2branch = @nFromBranchRowId
      and   c.cntr_to_area2area = @nToAreaRowId
      and   b.from_km > 0;
   
   set @nNoOfGeoScopes = @@rowcount;
   set @sGeoScopeType = 'Branch To Areas';
   if (@nNoOfGeoScopes > 0) goto GeoScopes_Found_Or_Zero_Contracts; 
	
   /* Check for 'Branch To Branches' (from_br2branch, cntr_to_br2branch) */
   insert into @aGeoScopes_Initial
      select a.row_id as cntr_row_id, b.row_id as geo_scope_row_id
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
      and   b.from_br2branch = @nFromBranchRowId
      and   c.cntr_to_br2branch = @nToBranchRowId;
	
   set @nNoOfGeoScopes = @@rowcount;
   set @sGeoScopeType = 'Branch To Branches';
   if (@nNoOfGeoScopes > 0) goto GeoScopes_Found_Or_Zero_Contracts; 

	/* Check for 'Region To Branches' (from_reg2region, cntr_to_br2branch) */
   insert into @aGeoScopes_Initial
      select a.row_id as cntr_row_id, b.row_id as geo_scope_row_id
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
      and   b.from_reg2region = @nFromRegionRowId
      and   c.cntr_to_br2branch = @nToBranchRowId

   set @nNoOfGeoScopes = @@rowcount;
   set @sGeoScopeType = 'Region To Branches';
	
GeoScopes_Found_Or_Zero_Contracts:
	if (@nNoOfContracts < 1)
		select -1 as AppliedContract_Code, null as AppliedContract_Text, 0 as self_contract
	else begin			
		select 
			distinct a.cntr_row_id as AppliedContract_Code, b.cntr_id as AppliedContract_Text,
			cast(case when b.self_contract > 0 then 1 else 0 end as bit) as self_contract
		from @aGeoScopes_Initial a, tbl_cntr_head b
		where a.cntr_row_id = b.row_id;
		set @nNoOfContracts = @@rowcount;
	end;		
	
	select CoreQry.* from (
		select 
				b.row_id, a.geo_scope_row_id,    				
				right(c.chrg_code, 3) as chrg_code,
				b.chrg2chrg_head as ChargeHead_Code, (select title from tbl_chrg_head where row_id = b.chrg2chrg_head) as ChargeHead_Text,
				(select elm_ref from tbl_app_list_elm where b.chrge_scope2app_elm = row_id) as ChargeScopeTypeAsText,
				case (select elm_ref from tbl_app_list_elm where  b.chrge_scope2app_elm = row_id)
					when 'FOR' then 1
					when 'ABOVE' then 2
					when 'LESS_THAN' then 3
					when 'EACH' then 4
				end as ChargeScopeTypeAsInt,		
				cast(isnull(b.input1, 0) as int) as input1, cast(isnull(b.input2, 0) as int) as input2,		
				b.chrge_unit2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.chrge_unit2app_elm) as GeneralUnits_Text,
				b.applychrge_unit2app_elm as ApplyChargeUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.applychrge_unit2app_elm) as ApplyChargeUnits_Text,
				b.amount,
				b.chrg_apply2app_elm as ChargesUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.chrg_apply2app_elm) as ChargesUnits_Text,
				case 
					when isnull(b.cntr_cd_vch_type2vehicl_type,0) = 0 then 0
					when b.cntr_cd_vch_type2vehicl_type = 0 then 0
					else b.cntr_cd_vch_type2vehicl_type
				end as VehicleTypeRowId,				
				b.extra_amount, 
				b.extra_chrg_units2app_elm as ExtraChargesUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = b.extra_chrg_units2app_elm) as ExtraChargesUnits_Text
			from @aGeoScopes_Initial a, tbl_cntr_charge_scope_details b, tbl_chrg_head c   
			where b.cntr_chrge_det2cntr_geo_scope = a.geo_scope_row_id
			and   b.chrg2chrg_head = c.row_id
		) CoreQry		 
		order by CoreQry.chrg_code, CoreQry.ChargeScopeTypeAsInt, CoreQry.input1; 	
	
	/* Below used for just information for application logging */
	select 
		@nNoOfContracts as HowManyContracts, @sGeoScopeType as WhichGeoScope, (select count(*) from @aGeoScopes_Initial) as HowManyGeoScopes,
		@nFromBranchRowId as FromBranchRowId, (select branch_name from tbl_branch where row_id = @nFromBranchRowId) as FromBranchName,		
		@nToBranchRowId as ToBranchRowId, (select branch_name from tbl_branch where row_id = @nToBranchRowId) as ToBranchName,
		@nFromRegionRowId as FromRegionRowId, (select regionname from tbl_region where row_id = @nFromRegionRowId) as FromRegionName,
		@nToRegionRowId as ToRegionRowId, (select regionname from tbl_region where row_id = @nToRegionRowId) as ToRegionName,
		@nFromAreaRowId as FromAreaRowId, (select name from tbl_area where row_id = @nFromAreaRowId) as FromAreaName,
		@nToAreaRowId as ToAreaRowId,	(select name from tbl_area where row_id = @nToAreaRowId) as ToAreaName

Normal_Exit:	

end;

go

/*
	declare @nResult int = 0;
	exec lgt_sp_ApplyLhsPurchaseContract
		@nNoOfContractsFound = @nResult output,
		@nCallingContext = 0,
		@sLoadTypeRefText = 'REGULAR_GDM',                                       
		@nVehicleNoRowId = 0,
		@nVehicleVendorRowId = 268452531,
		@nFromBranchRowId = 268436055,
		@nToBranchRowId = 268436060,   
		@nFromCityRowId = 0,
		@nToCityRowId = 0,
		@nLhsDistance = 0,
		@nLhsWeight = 0.0;
		
		select @nResult;
*/