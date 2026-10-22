/* 
	Date			: 10-02-2025
	SP Name		: lgt_sp_getFleetLhsEntityGraph
	Description	: Get Lhs full entity data from DB so JSON model can be build from POCO object to send to UI
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getFleetLhsDefaultData' and type = 'P')
begin
   drop procedure lgt_sp_getFleetLhsDefaultData;
end

go

/*
	TRANSPORT_MODE,SURFACE
*/
create procedure lgt_sp_getFleetLhsDefaultData	
as
begin
	declare @aDefaultValues table (
		default_item varchar(100) primary key,
		default_value varchar(100)
	);	
	
	declare 
		@nLhsNewStateRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_STATE','NEW_LHS'),
		@nLhsNewStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','INITIATED'),
		@nLhsFleetTypeRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FLEET_LHS'),
		@nDirectCollectionTypeRowId int = dbo.rwf_fn_getAppListElmRowId('COLLECTION_TYPE','DIRECT_COLLECTION'),
		@nLocalDeliveryTypeRowId int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','LOCAL_DELIVERY'),
		@nLrNewStateRowId int = dbo.rwf_fn_getAppListElmRowId('LR_STATE','NEW'),		
		@nLrNewStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM'),		
		@nLrFleetTypeRowId int = dbo.rwf_fn_getAppListElmRowId('LR_TYPES','FTL'),
		@nLrPayableTypeRowId int = dbo.rwf_fn_getAppListElmRowId('GC_PAYABLE_BY','BILLING_PARTY'),
		@nLrTransportModeRowId int = dbo.rwf_fn_getAppListElmRowId('TRANSPORT_MODE','SURFACE'),
		@nLrPackingTypeRowId int = dbo.rwf_fn_getAppListElmRowId('PACKAGING_TYPES','AS_PER_INVOICE'),
		@nLrGenUnitsRowId int = dbo.rwf_fn_getAppListElmRowId('GEN_UNITS','AS_PER_INVOICE'),
		@nGdmTypeRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_TYPE','FTL_GDM'),
		@nGdmStateRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_STATE','GDM_IN_TRANSIT'),
		@nGdmStatusRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LINK_TO_LHS');		

	declare @nFtlFleetToBranchRowId int = (select row_id
	from tbl_branch
	where branch_name = (
		select upper(def_value) from TBL_APP_CONFIG_VAR 
		where upper(var_name) = 'LGT_FTL_FLEET_TO_BRANCH'
		)
	);
	set @nFtlFleetToBranchRowId = isnull(@nFtlFleetToBranchRowId,-1);

	declare @nWalkInPartyRowId int = (
		select ltrim(rtrim(def_value)) from tbl_app_config_var 
		where upper(var_name) = 'LGT_WALK_IN_PARTY'
	);
	set @nWalkInPartyRowId = isnull(@nWalkInPartyRowId,-1);	
	
	insert into @aDefaultValues (default_item,default_value) values ('LHS_NEW_STATE_CODE',cast(@nLhsNewStateRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('LHS_NEW_STATUS_CODE',cast(@nLhsNewStatusRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('FLEET_LHS_TYPE_CODE',cast(@nLhsFleetTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('DIRECT_COLLECTION_CODE',cast(@nDirectCollectionTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('LOCAL_DELIVERY_CODE',cast(@nLocalDeliveryTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('LR_NEW_STATE_CODE',cast(@nLrNewStateRowId as varchar));		
	insert into @aDefaultValues (default_item,default_value) values ('LR_NEW_STATUS_CODE',cast(@nLrNewStatusRowId as varchar));	
	insert into @aDefaultValues (default_item,default_value) values ('LR_FLEET_TYPE_CODE',cast(@nLrFleetTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('TRANSPORT_MODE_SURFACE_CODE',cast(@nLrTransportModeRowId as varchar));	
	insert into @aDefaultValues (default_item,default_value) values ('LR_PAYABLE_BILLING_PARTY_CODE',cast(@nLrPayableTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('LR_PACKAGING_TYPE_CODE',cast(@nLrPackingTypeRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('LR_GEN_UNITS_CODE',cast(@nLrGenUnitsRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('GDM_TYPE_CODE',cast(@nGdmTypeRowId as varchar));				
	insert into @aDefaultValues (default_item,default_value) values ('GDM_STATE_CODE',cast(@nGdmStateRowId as varchar));				
	insert into @aDefaultValues (default_item,default_value) values ('GDM_STATUS_CODE',cast(@nGdmStatusRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('FTL_FLEET_TO_BRANCH_CODE',cast(@nFtlFleetToBranchRowId as varchar));
	insert into @aDefaultValues (default_item,default_value) values ('WALK_IN_PARTY_CODE',cast(@nWalkInPartyRowId as varchar));

	select default_item,default_value from @aDefaultValues;
end;

go

/*
	exec lgt_sp_getFleetLhsDefaultData;
	go
*/
