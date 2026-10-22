/* 
	Date			: 06-11-2023
	SP Name		: rwf_sp_getAppVariables
	Description	: Rafai web framework utilties SP to get app variables organized by <name>=<value> pair in API global and UI space
	Updates     : 28-04-2028 list of string data type variables with diff value access classwise also now fetched properly, programmer
                 has to send optional parameter logged in access class row id	(only if vars list contains list of string type)
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getAppVariables' and type = 'P')
begin
   drop procedure rwf_sp_getAppVariables;
end

go

create procedure rwf_sp_getAppVariables(
	@sAppVarNames varchar(2000),
	@sAccessClassRowId varchar(15)='-1'
)	
as 
begin
	declare @aAppVars table (
		row_id int primary key,
		var_name varchar(100),
		is_scalar bit
	);	
	
	declare @aUnmappedAppVars table (
		row_id int primary key,
		var_name varchar(100)
	);		
	
	/* Dummy app variables area */
	declare @nOdcBranchRowId int = (  
		select row_id from tbl_branch   
		where branch_name = (select def_value from tbl_app_config_var where var_name = 'ODC_BRANCH')  
	);  
	declare @sRwfOdcBranch varchar(800) = '';  
   
	set @nOdcBranchRowId = isnull(@nOdcBranchRowId, -2);  
	if (@nOdcBranchRowId < 0)   
		set @sRwfOdcBranch = '-2,ODC Branch Not Found';  
	else   
		set @sRwfOdcBranch = (select concat(cast(row_id as varchar),',',branch_name) from tbl_branch where row_id = @nOdcBranchRowId);  
  
	/* get all passed app variables as scalar or non scalar flags */
  	insert into @aAppVars
		select a.row_id, upper(a.var_name), 
			case when b.elm_ref = 'LIST_OF_STRINGS' then 0 else 1 end as is_scalar
			from tbl_app_config_var a, tbl_app_list_elm b,
				(select upper(val) as value from dbo.fn_String_To_Table(@sAppVarNames, ',',1)) c
		where a.datatypes2app_elm = b.row_id
		and 	upper(a.var_name) = upper(c.value)
		and   len(ltrim(rtrim(a.var_name))) > 0;  
		
	insert into @aUnmappedAppVars
		select appvar.row_id, appvar.var_name
		from @aAppVars as appvar
		where appvar.is_scalar = 0
		and appvar.row_id not in (
			select distinct a.row_id
			from tbl_app_config_var a, tbl_config_var_access_cls b, tbl_access_class c, @aAppVars d
			where b.shared_var2app_cfg_var = a.row_id
			and   b.shared2access_cls = c.row_id
			and   a.row_id = d.row_id
			and   d.is_scalar = 0
			and   c.row_id = cast(@sAccessClassRowId as int)
		);	
  
	select coreqry.* from 
	(  
			select a.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, @aAppVars b
			where a.row_id = b.row_id
			and   b.is_scalar = 1
		union all  			
			select b.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, tbl_config_var_access_cls b, tbl_access_class c, @aAppVars d
			where b.shared_var2app_cfg_var = a.row_id
			and   b.shared2access_cls = c.row_id
			and   a.row_id = d.row_id
			and   d.is_scalar = 0
			and   c.row_id = cast(@sAccessClassRowId as int)
		union all
			select a.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, @aUnmappedAppVars b
			where a.row_id = b.row_id
		union all  
			select @sRwfOdcBranch as app_var_value, 'RWF_ODC_BRANCH' as app_var_name  
	) coreqry   
	order by coreqry.app_var_name;  
end

go

/*
	exec rwf_sp_getAppVariables 
		@sAccessClassRowId = '268435456',
		@sAppVarNames = 'IsRouteComp,MaxWeight,PurchaseCntrOnPartyArea,Mkt_Fr_percent_ratio,vech_market_percentage,APPLY_CONTRACTLHS_LAR,LGT_LHS_PRINT_URL,LGT_LHS_ADMIN_ACCESS_CLASS,CHARGESEDIT';
	go
*/