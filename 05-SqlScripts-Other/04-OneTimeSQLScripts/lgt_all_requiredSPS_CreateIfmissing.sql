 ALTER DATABASE webtrans_ctstest SET COMPATIBILITY_LEVEL = 130
 go 
 
  

/****** Object:  StoredProcedure [dbo].[rwf_sp_getAppVariables]    Script Date: 05/08/2025 12:34:43 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create procedure [dbo].[rwf_sp_getAppVariables](
	@sAppVarNames varchar(2000),
	@sAccessClassRowId varchar(15)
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

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_getLegacySessionData]    Script Date: 05/08/2025 12:34:44 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[rwf_sp_getLegacySessionData](
	@sLegacySessionId varchar(200)
)	
as 
begin  
	select legacy_session_id, legacy_session_data		
	from s_legacy_session_data
	where legacy_session_id = @sLegacySessionId;
end

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_getSubscribedComboDialogConfigs]    Script Date: 05/08/2025 12:34:45 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[rwf_sp_getSubscribedComboDialogConfigs](
	@sConfigIds varchar(500)
)	
as
begin
	declare @aConfigIds table (config_id varchar(200)); 
	
	insert into @aConfigIds (config_id)
	select * from dbo.fn_String_To_Table(@sConfigIds,',',1);
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config a, @aConfigIds b
	where a.id = b.config_id
	and   a.active = 1
	order by a.id, a.combo_dialog_mode;
end;

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_getSearchDataComboDialogConfig]    Script Date: 05/08/2025 12:34:45 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[rwf_sp_getSearchDataComboDialogConfig](
	@sConfigId varchar(80), 
	@nComboDialogMode int
)	
as
begin
	declare @nRowCount int = (select count(*) from s_combo_dialog_config where id = @sConfigId and combo_dialog_mode = @nComboDialogMode); 

	/* if no dialog configuration found then override input parm and look for combo configuration */
	if (@nRowCount = 0 and @nComboDialogMode = 1) begin
		print 'overriding input parm and will look for combo configuration ..';
		set @nComboDialogMode = 0;
	end;		
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config
	where id = @sConfigId
	and   combo_dialog_mode = @nComboDialogMode
	and   active = 1;
end;

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_getPageDropdownLists]    Script Date: 05/08/2025 12:34:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[rwf_sp_getPageDropdownLists](
	@sAppListRefNames varchar(2000)
)	
as 
begin  
	select
		a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text, b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position
	from tbl_app_list a, tbl_app_list_elm b
	where b.list_elm2app_list = a.row_id
	and   a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))
	order by a.list_ref, b.pos;
end

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_create_seq_for_table]    Script Date: 05/08/2025 12:34:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[rwf_sp_create_seq_for_table](@sTableName varchar(500), @sSeqName varchar(500))
as
begin
	declare @sSqlQry nvarchar(500) = '',@nMaxRowId int = 0;
	declare @sMaxRowIdParam nvarchar(100) = '@nMaxRowId int output';
	
	set @sTableName = lower(@sTableName);
	
	if exists(select 1 from sys.objects where upper(type) = 'SO' and lower(name) = lower(@sSeqName)) begin
		print replace('Sequence object ''{0}'' already exists', '{0}', @sSeqName);
		goto Normal_Exit;
	end;
	
	set @sSqlQry = concat('select @nMaxRowId = isnull(max(row_id), 0) + 2000 from ',@sTableName,';');
	exec sp_executesql @sSqlQry, @sMaxRowIdParam, @nMaxRowId = @nMaxRowId output;
	
	select @nMaxRowId;
	
	set @sSqlQry = 'create sequence {0} as int start with {1} increment by 1;';
	set @sSqlQry = replace(@sSqlQry, '{0}', @sSeqName);
	set @sSqlQry = replace(@sSqlQry, '{1}', cast(@nMaxRowId as varchar));
	
	print @sSqlQry;
	
	execute sp_executesql @sSqlQry;

Normal_Exit:

end;

GO

/****** Object:  StoredProcedure [dbo].[rwf_sp_getNewRowId]    Script Date: 05/08/2025 12:34:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE view [dbo].[Vw_Access_cls]  
as  
select row_id,title from TBL_ACCESS_CLASS   
go

CREATE Procedure [dbo].[rwf_sp_getNewRowId](@sSeqObjectName varchar(500), @nNewRowId int output)
as
begin
	declare @sSqlQry nvarchar(500) = '', @sRowIdParam nvarchar(100) = '@nNewRowId int output';

	set @sSqlQry = replace('set @nNewRowId = (next value for {0});','{0}', @sSeqObjectName);
	exec sp_executesql @sSqlQry, @sRowIdParam, @nNewRowId = @nNewRowId output;
end;

GO




create Procedure [dbo].[UspSaveLoginSessionData]      
    @Session_id NVARCHAR(MAX),      
    @JsonData NVARCHAR(MAX)      
AS      
BEGIN      
Declare @cnt as int=0      
set @cnt=(select count(*) from s_legacy_session_data where legacy_session_id=@Session_id)      
  if @cnt=0      
      begin      
        INSERT INTO s_legacy_session_data (legacy_session_id,legacy_session_data) VALUES (@Session_id, @JsonData);      
      end       
  else       
      begin      
   update s_legacy_session_data set legacy_session_data=@JsonData where legacy_session_id=@Session_id      
   end       
END;      
    go  
  
create Procedure [dbo].[rwf_sp_getLegacySessionData](
	@sLegacySessionId varchar(200)
)	
as 
begin  
	select legacy_session_id, legacy_session_data		
	from s_legacy_session_data
	where legacy_session_id = @sLegacySessionId;
end
go
CREATE Procedure [dbo].[rwf_sp_getPageDropdownLists](  
 @sAppListRefNames varchar(2000)  
)   
as   
begin    
 select  
  a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text, b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position  
 from tbl_app_list a, tbl_app_list_elm b  
 where b.list_elm2app_list = a.row_id  
 and   a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))  
 order by a.list_ref, b.pos;  
end  
  

  go


CREATE Procedure [dbo].[lgt_sp_SelectCustomer_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
 -- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @city_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, cust_name as Text  from tbl_bus_cust      
  where       
     cust_name like @sUserSearchText        
  order by cust_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;

 go



CREATE Procedure [dbo].[lgt_sp_postSaveLhsEntity](
   @nLhsHeadRowId int,
   @lIsNewLhsEntry bit,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sAddedGdmRowIds varchar(3000),  
   @sDeletedGdmRowIds varchar(3000),
   @sLhsJsonEntity varchar(max)
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';
   declare @sNewLhsNo varchar(20) = '',
   @nLhsHeadExists int = (select count(*) from tbl_lhs_head where row_id = @nLhsHeadRowId and @nLhsHeadRowId >0);  
   declare @nGdmCounts int = 0, @nGdmIndex int = 0, @nGdmBeingProcessRowId int = 0;    

   /* For unit testing from SQL window */  
   declare @nAddedGdmUpdated int = 0, @nDeletedGdmUpdated int = 0;  
   
   declare @nGdmLinktoLhsRowId int = (
      select b.row_id 
      from tbl_app_list_elm b, tbl_app_list a
      where b.list_elm2app_list = a.row_id
      and   a.list_ref = 'GDM_OPS_STATUS'
      and   b.elm_ref = 'LINK_TO_LHS'
   );      

   /* Get all valid status for GDM to reset and validate before moving to linked to lhs */  
   declare @nLoadingRowId int = (  
      select b.row_id  
      from tbl_app_list_elm b, tbl_app_list a  
      where b.list_elm2app_list = a.row_id  
      and   a.list_ref = 'GDM_OPS_STATUS'  
      and   b.elm_ref = 'LOADING'  
   );   
   
   declare @nDispatchRowId int = (  
      select b.row_id  
      from tbl_app_list_elm b, tbl_app_list a  
      where b.list_elm2app_list = a.row_id  
      and   a.list_ref = 'GDM_OPS_STATUS'  
      and   b.elm_ref = 'DISPATCH'  
   ); 
   
   declare @aGdmRowIds table (  
      gdm_row_id int primary key,  
      gdm_index int  
   );      
   
   if (@nLhsHeadExists < 1) begin
      set @sCustomErrMsg = replace('Lhs entity with row id ''{0}'' does not exists post save process aborted','{0}',cast(@nLhsHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   
   
   /* Process added Gdm Ids for status update to link to LHS */
   insert into @aGdmRowIds (gdm_index, gdm_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGdmRowIds,',',1);
   
   set @nGdmCounts = @@rowcount;
   set @nGdmIndex = 1;
   
   while (@nGdmIndex <= @nGdmCounts) begin   
      select @sLhsSaveFailedMsg = (
         select concat('Lhs save failed, GDM ''', a.gdm_id, ''' with date ''', format(a.create_date,'dd-MM-yyyy'), ''' status ''',b.name, ''' cannot be added to Lhs')  
         from tbl_gdm_head a with (updlock), tbl_app_list_elm b
         where a.gdm_status2app_elm = b.row_id
         and   a.gdm_status2app_elm not in (@nLoadingRowId, @nDispatchRowId)
         and   a.row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex)
      );
      set @sLhsSaveFailedMsg  = isnull(@sLhsSaveFailedMsg ,'');
      if (len(@sLhsSaveFailedMsg ) > 0) break; 
   
      update tbl_gdm_head
      set gdm_status2app_elm = @nGdmLinktoLhsRowId
      where row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex);      

      set @nGdmIndex = @nGdmIndex + 1;
   end;

   /* If Via multi tab user add same GC added to other GDM or two differ user already added GC to other GDM */
   if (len(@sLhsSaveFailedMsg) > 0) begin
      set @sCustomErrMsg = @sLhsSaveFailedMsg;
      goto Custom_Error_Exit;
   end;
   
   /* Process deleted Gdm Ids for status update to loading */
   delete from @aGdmRowIds;
   
   insert into @aGdmRowIds (gdm_index, gdm_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGdmRowIds,',',1);
   
   set @nGdmCounts = @@rowcount;
   set @nGdmIndex = 1;
   
   while (@nGdmIndex <= @nGdmCounts) begin   
      select @sLhsSaveFailedMsg = (
         select concat('Lhs save failed, GDM ''', a.gdm_id, ''' with date ''', format(a.create_date,'dd-MM-yyyy'), ''' status ''',b.name, ''' cannot be removed from Lhs')  
         from tbl_gdm_head a with (updlock), tbl_app_list_elm b
         where a.gdm_status2app_elm = b.row_id
         and   a.gdm_status2app_elm <> @nGdmLinktoLhsRowId  
         and   a.row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex)
      );
      set @sLhsSaveFailedMsg  = isnull(@sLhsSaveFailedMsg ,'');
      if (len(@sLhsSaveFailedMsg ) > 0) break; 
   
      update tbl_gdm_head
      set gdm_status2app_elm = @nLoadingRowId
      where row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex);      

      set @nGdmIndex = @nGdmIndex + 1;
   end;

   /* Ig Via multi tab user GDM status modified some way so GDM is not in Linked to LHS (rare case) */
   if (len(@sLhsSaveFailedMsg) > 0) begin
      set @sCustomErrMsg = @sLhsSaveFailedMsg;
      goto Custom_Error_Exit;
   end;   

   exec lgt_sp_extended_postSaveLhsEntity 
      @nLhsHeadRowId = @nLhsHeadRowId,
      @lIsNewLhsEntry = @lIsNewLhsEntry ,   
      @nLoginBranchRowId = @nLoginBranchRowId,  
      @sFinancialYear = @sFinancialYear,   
      @sLhsJsonEntity = @sLhsJsonEntity;
   
   if (@lIsNewLhsEntry > 0) begin
      exec lgt_sp_getNewLhsNo 
         @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear,
         @sNewLhsNo = @sNewLhsNo output;         
      update tbl_lhs_head set lhs_no = @sNewLhsNo, lhs_chrg_tmp2charg_tmpl =1 where row_id = @nLhsHeadRowId;

      update TBL_CHALLEN_DOCUMENTS set document_id  = @sNewLhsNo,document_fld  = 268435647   
      where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId;

   
     declare @vchrrowid_purchase  as int ,@vchrrowid_pay as int   
	  set @vchrrowid_purchase = (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
		 and vmaster2vouchertype=268435461)  
	  --set @vchrrowid_pay = (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
	  --  and vmaster2vouchertype=268435457)  
  
	  update tbl_vmaster  set doc_num= @sNewLhsNo , vch_Remarks =substring(vch_Remarks,1,10) + ' ' + @sNewLhsNo       
    + ' ' + substring (vch_Remarks,23,len(vch_Remarks)) where row_id = @vchrrowid_purchase    
    
    update tbl_vmaster  set doc_num= @sNewLhsNo , vch_Remarks =substring(vch_Remarks,1,10) + ' ' + @sNewLhsNo +      
    substring (vch_Remarks,23,len(vch_Remarks)) where row_id in     
    (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46     
    and vmaster2vouchertype=268435457)


	  update [TBL_REFERENCE ] set referenceid = @sNewLhsNo where ref_vch_no2voucherdetail in   
	  (select row_id from TBL_VOUCHER_DETAIL vd where voucherdetail2vmaster   
	  in     
    (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46     
    and vmaster2vouchertype=268435457))  

	  update [TBL_REFERENCE ] set referenceid = @sNewLhsNo where ref_vch_no2voucherdetail in   
	  (select row_id from TBL_VOUCHER_DETAIL vd where voucherdetail2vmaster   
	  in (   select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
		 and vmaster2vouchertype=268435461))   

	  exec lgt_sp_updateVehicleStatus @sContext = 'LHS', @nGdmRowId = -1, @nLhsRowId = @nLhsHeadRowId;	
	 
	  --exec uSP_LR_Status_fromLHS @nLhsHeadRowId  
	  -- Update lr current branch of lr to gdm to branch if to branch is franchise
	 
		declare @FranchiseType int 
		select @FranchiseType = row_id from TBL_APP_LIST_ELM where elm_ref like 'THIRD_PARTY_FRIANCHISE'

		update e set  e.lr_current_br2site =c.gdm_to_br2branch
		from TBL_LHS_HEAD a 
		join TBL_LHS_DET  b on  b.lhs_det2lhs_head = a.row_id
		join TBL_GDM_HEAD  c on c.row_id  = b.lhs_gdm2gdm_head
		join TBL_GDM_DETAILS  d on d.gdm_det2gdm_head  = c.row_id
		join TBL_LR_HEAD e on e.row_id = d.lr_dispatched2lr_head
		join TBL_BRANCH f on f.row_id = c.gdm_to_br2branch
		where a.row_id =@nLhsHeadRowId and f.branch_type2app_elm = @FranchiseType
		-- If GDM Deleted then revert lr current branch to login branch
		update e set  e.lr_current_br2site = @nLoginBranchRowId
		from 
		 TBL_GDM_HEAD  c 
		join TBL_GDM_DETAILS  d on d.gdm_det2gdm_head  = c.row_id
		join TBL_LR_HEAD e on e.row_id = d.lr_dispatched2lr_head
		join TBL_BRANCH f on f.row_id = c.gdm_to_br2branch
		where  f.branch_type2app_elm = @FranchiseType
		and c.row_id in ( select gdm_row_id from @aGdmRowIds)

   end;      
   
   goto Normal_Exit;

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;


 go


CREATE Procedure [dbo].[lgt_sp_SelectVehicleType_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)           
 -- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @city_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, type_id as Text  from tbl_vehicle_type      
  where       
     type_id like @sUserSearchText        
  order by type_id      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
 go


   
CREATE Procedure [dbo].[lgt_sp_SelectVehicleWithVendorTds] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId varchar(15)  
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
 declare @nObjectActiveRowId int = (  
   select b.row_id  
   from tbl_app_list_elm b, tbl_app_list a  
   where b.list_elm2app_list = a.row_id  
   and   upper(a.list_ref) = 'OBJECT_STATUS'  
   and   upper(b.elm_ref) = 'ACTIVE'  
  );  
 declare @sVehicleReadyRefText varchar(30) = 'READYFORLOADING';  
 declare @nVehicleReadyRowId int = (select row_id from tbl_app_list_elm where upper(elm_ref) = @sVehicleReadyRefText);  
  
 select top (@nTopRows)  
  a.row_id as Code, a.rto_no as Text, b.row_id as VehicleType_Code, b.type_id as VehicleType_Text,     
  c.row_id as VehicleNature_Code, c.elm_ref as VehicleNature_Text,  
  a.veh_status2app_list_elm as VehicleStatus_Code,  
   (select elm_ref from tbl_app_list_elm where row_id = a.veh_status2app_list_elm) as VehicleStatus_Text,  
  isnull(d.gst_cust_wise,0) as IsGstApplicable,     
  d.row_id as VehicleVendor_Code, d.cust_name as VehicleVendor_Text,    
  (  
   select tds_master.tds  
   from tbl_tds_master tds_master, tbl_vendor_tdsnature vendor_tdsnature, tbl_tds_nature tds_nature  
   where tds_master.tds_master2tds_nature = tds_nature.row_id  
   and   vendor_tdsnature.tdsvendor2tds_nature = tds_nature.row_id  
   and   vendor_tdsnature.tdsvendor2app_elm = @nObjectActiveRowId  
   and   vendor_tdsnature.tdsvendor2bus_cust = a.veh_vendor2account  
   and   tds_master.effectivedate >= format(getdate(), 'yyyy-MM-dd')  
  ) as TdsPercentage    
 from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d  
 where a.vehicle2vehicle_type = b.row_id   
 and   a.vehicle_ownership2app_elm = c.row_id  
 and   a.veh_vendor2account = d.row_id  
 --and   a.row_id2lhs_Head is null  
-- and   a.vehicle2branch = cast(@sLoginBranchRowId as int)  
 and   a.veh_cond_status2app_elm = @nObjectActiveRowId  
 and   a.rto_no like @sUserSearchText;  
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  
   go



	  CREATE Proc [dbo].[lgt_GCwise_CashinvoicePosting_bookingStock]
	  as  
	  begin 
			declare @PendData as table (lrrowid int,rowindx int identity(1,1))
			insert into @PendData select row_id from tbl_lr_head where lr_id ='222'
		
				   declare @cntlrc as int, @startcnt as int =1        
				   set @cntlrc = (select count(*) from @PendData)      
					declare @lrrowid int 
			  while @startcnt<= @cntlrc 
			  begin
				set @lrrowid = (select lrrowid from @PendData where rowindx = @startcnt)
				exec  [lgt_GCwise_CashinvoicePosting] @lrrowid
			  set @startcnt = @startcnt+1
			  end 
		  end
 go


CREATE Procedure [dbo].[lgt_sp_SelectCommonBankName] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	--select * from vw_getledgerswithpayreconlyselectedbanks
	--ledgers2maingroup	grp_ref	Ledger_row_Id	sub_name	ledger2bus_acc

	select
		top (@nTopRows)
		a.ledger_row_id as Code, a.sub_name as Text
	from (select distinct ledger_row_id, sub_name from vw_getledgerswithpayreconlyselectedbanks) a
	where a.sub_name like @sUserSearchText	
	order by a.sub_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go




CREATE Procedure [dbo].[lgt_sp_getDockettatEntityGraph]        
(    
    @nEntityRowId INT    
)    
AS    
BEGIN    
    SELECT       
        d.row_id,    
        d.from_branch2branch as FromBranch_Code,    
        fb.branch_name AS FromBranch_Text,    
        d.to_branch2branch as ToBranch_Code,    
        tb.branch_name AS ToBranch_Text,    
        d.from_city2city as FromCity_Code,    
        fc.city_name  AS FromCity_Text,    
        d.to_city2city as ToCity_Code,    
        tc.city_name AS ToCity_Text,    
        d.from_km,    
        d.to_km,    
        d.customer2bus_cust as Customer_Code,    
        cust.cust_name AS Customer_Text,    
        d.tatdays_internal,    
        d.tatdays_customer,    
        d.cutoff_time    
    FROM     
        tbl_docket_tat d 
  inner join tbl_branch fb with (nolock) on fb.row_id = d.from_branch2branch 
  inner join tbl_branch tb with (nolock) on tb.row_id = d.to_branch2branch   
  inner join tbl_city fc with (nolock) on fc.row_id = d.from_city2city  
  inner join tbl_city tc with (nolock) on tc.row_id = d.to_city2city  
  inner join tbl_bus_cust cust with (nolock) on cust.row_id=d.customer2bus_cust  
    WHERE     
        d.row_id = @nEntityRowId; 
		
		print('Data fetched')   
END
 go


CREATE Procedure [dbo].[lgt_sp_SelectGdmListAvailableForLhs](
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLhsLoadType varchar(200),
	@sCurrBranchRowId varchar(15),
	@sVehicleRowId varchar(15),
	@sVehicleVendor varchar(15)
)	
as
begin
	select top (@nTopRows)
		a.row_id as Code, a.gdm_id Text, a.create_date as GdmCreatedDate,		
		b.elm_ref as GdmType, c.elm_ref as GdmStatus, a.gdm_vehicle2vehicle, d.rto_no as VehicleNo, 
		cast(a.gdm_from_br2branch as varchar) as GdmFromBranch_Code, (select branch_name from tbl_branch where row_id = a.gdm_from_br2branch) as GdmFromBranch_Text,
		cast(a.gdm_to_br2branch as varchar) as GdmToBranch_Code, (select branch_name from tbl_branch where row_id = a.gdm_to_br2branch) as GdmToBranch_Text,		
		(select sum(lr_itm_qty) from tbl_gdm_details where gdm_det2gdm_head = a.row_id) as GdmQuantity,
		a.gdm_weight as GdmWeight, format(a.reporting_date, 'yyyy-MM-dd hh:mm:ss tt') as GdmEta, a.driver_amount, format(getdate(),'yyyy-MM-dd') as linked_dt		
	from tbl_gdm_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_vehicle_master d
	where a.load_type2app_list_elm = b.row_id
	and   a.gdm_status2app_elm = c.row_id
	and   a.gdm_vehicle2vehicle = d.row_id
	and   a.gdm_create2branch= cast(@sCurrBranchRowId as int)
	and   a.gdm_vehicle2vehicle = cast(@sVehicleRowId as int)
	and   a.gdm_veh2bus_cust = cast(@sVehicleVendor as int)
	and   b.elm_ref = @sLhsLoadType                       
	and   c.elm_ref in ('DISPATCH','LOADING')
	order by a.row_id desc;  
	
	exit_proc:
end;

 go


-- lgt_sp_getDocketTatList

CREATE Procedure [dbo].[lgt_sp_getDocketTatList] (
  @sUmbrellaSearchText varchar(30)
)
AS
BEGIN
  SELECT TOP 1000
    dt.row_id AS RowId,
    b1.branch_name AS FromBranch,
    b2.branch_name AS ToBranch,
    c1.city_name AS FromCity,
    c2.city_name AS ToCity,
    dt.from_km,
    dt.to_km,
    cus.cust_name AS Customer,
    dt.tatdays_internal,
    dt.tatdays_customer,
    dt.cutoff_time
  FROM tbl_docket_tat dt
  INNER JOIN TBL_BRANCH b1 ON dt.from_branch2branch = b1.row_id
  INNER JOIN TBL_BRANCH b2 ON dt.to_branch2branch = b2.row_id
  INNER JOIN TBL_CITY c1 ON dt.from_city2city = c1.row_id
  INNER JOIN TBL_CITY c2 ON dt.to_city2city = c2.row_id
  INNER JOIN TBL_BUS_CUST cus ON dt.customer2bus_cust = cus.row_id
  WHERE (cus.cust_name LIKE '%' + @sUmbrellaSearchText + '%')
  OR (b1.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
  OR (b2.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
  OR (c1.city_name LIKE '%' + @sUmbrellaSearchText + '%')
  OR(c2.city_name LIKE '%' + @sUmbrellaSearchText + '%')

  -- Add more OR conditions for other searchable columns if needed
  ORDER BY dt.row_id DESC;
END;












 go

-- lgt_sp_postSaveDocketTatEntity

CREATE Proc [dbo].[lgt_sp_postSaveDocketTatEntity](
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS    
BEGIN    
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewLhsNo VARCHAR(20) = '';   

select row_id from tbl_docket_tat where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END; 


 go

CREATE Procedure [dbo].[lgt_sp_saveNewVehicle](
	@sVehiclePocoAsJson nvarchar(max),
	@sNewVehicleObject varchar(500) output,
	@sNewVehicleData varchar(500) output
)	
as
begin try
	declare @sErrMsg as varchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';   
	declare @oTable table (new_row_id int); 
	declare @nNewRowId int = 0, @nRtoNoCount int = 0, @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'); 
	declare @nVehicleReadyRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','READYFORLOADING');
	declare @sRtnNo varchar(15) = upper( cast(json_value(@sVehiclePocoAsJson,'$.RtoNo') as varchar) );	
	
	select @nRtoNoCount = count(*) from tbl_vehicle_master where upper(rto_no) = @sRtnNo;  
   if (@nRtoNoCount > 0) begin
      set @sCustomErrMsg = replace('Vehicle with Rto No ''{0}'' alredy exists. New vehicle not saved.','{0}', @sRtnNo);
      set @nNewRowId = -1;
      goto Custom_Error_Exit;
   end;
	
	begin transaction;
	
	insert @oTable(new_row_id) exec dbo.jwf_sp_getNewRowId @sObject = 'vehicle_master';
	select top 1 @nNewRowId = new_row_id + 1 from @oTable;
	
	insert into tbl_vehicle_master (
		row_id,	rto_no, 
		vehicle2vehicle_type, vehicle_ownership2app_elm, veh_vendor2account, veh_cond_status2app_elm, 
		veh_status2app_list_elm, createdate
	) values	(
		@nNewRowId, @sRtnNo,
		json_value(@sVehiclePocoAsJson,'$.VehicleType.Code'),
		json_value(@sVehiclePocoAsJson,'$.VehicleNature.Code'),
		json_value(@sVehiclePocoAsJson,'$.VehicleVendor.Code'),
		@nActiveRowId, @nVehicleReadyRowId,
		getdate()
	);						
	
	commit transaction;
	
	goto Normal_Exit;

	Custom_Error_Exit:
		set @sNewVehicleObject = concat(cast(@nNewRowId as varchar), ',', @sCustomErrMsg); 			

	Normal_Exit:	
		select @sNewVehicleObject = concat(cast(row_id as varchar), ',', rto_no) from tbl_vehicle_master where row_id = @nNewRowId;		
		
		select @sNewVehicleData = concat(cast(b.row_id as varchar), ',', b.type_id, ',', cast(c.row_id as varchar), ',', c.cust_name)		
		from tbl_vehicle_master a, TBL_VEHICLE_TYPE b, tbl_bus_cust c
		where a.vehicle2vehicle_type = b.row_id 
		and   a.veh_vendor2account = c.row_id
		and   a.row_id = @nNewRowId;
end try
begin catch
	 select @sErrMsg = concat('SQL error in Vehicle Save SP lgt_sp_saveNewVehicle : ', error_message()), @nErrServ = error_severity(), @nErrState = error_state();
	 if @@trancount > 0 rollback transaction;
	 set @sNewVehicleObject = concat(cast(-2 as varchar), ',', @sErrMsg);
end catch;   

 go




CREATE Procedure [dbo].[lgt_sp_SelectCustomer_Docket_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)
 -- @sLoginBranchRowId int               
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @customer_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, cust_name as Text  from TBL_BUS_CUST      
  where       
     cust_name like @sUserSearchText        
  order by cust_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
 go


CREATE Procedure [dbo].[lgt_sp_getBillReceiptList]  
 @nLoginBranch int,  
 @sUmbrellaSearchText varchar(30),  
 @lIsShowOpenList bit   
as  
begin  
 select top 1000  
  a.row_id as RowId, a.bill_number as BillNumber, format(a.billdate, 'dd/MM/yyyy') as CreateDate, b.cust_name as Customer 
    
 from TBL_BILL_RECEIPTS a, tbl_bus_cust b 
 where 
 a.bill_for2bus_cust =b.row_id
  and  a.bill_recfor2branch = @nLoginBranch   
 
 and  1 = case  
   when @sUmbrellaSearchText ='%' then 1  
   when a.bill_number like @sUmbrellaSearchText then 1  
   when b.cust_name like @sUmbrellaSearchText then 1  
   else 0  
  end     
 order by a.billdate desc;  
end;  
   go



CREATE Procedure [dbo].[lgt_sp_getNewBillReceiptId](  
 @nLoginBranchRowId int,  
 @sFinancialYear varchar(4),  
 @sNewGdmId varchar(15) output  
)   
as  
begin  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_BILL_RECEIPT_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nGdmNewCounter int = 0, @sGdmNewCounter varchar(15) = '', @sBranchId varchar(6) = '';  
   
 select @nGdmNewCounter = gdm_counter,   
  @sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)  
 from s_gdm_num_scheme with (updlock, index(unique_gdm_num_scheme))  
 where branch_row_id = @nLoginBranchRowId;  
  
 update s_gdm_num_scheme   
 set gdm_counter = gdm_counter + 1   
 where branch_row_id = @nLoginBranchRowId;  
  
 set @sGdmNewCounter = format(@nGdmNewCounter, @sPadZeros);    
 set @sNewGdmId = concat(@sFinancialYear, @sBranchId, @sGdmNewCounter);   
end;  
  
   go




CREATE Procedure [dbo].[lgt_sp_postSaveBillReceiptEntity](
   @nRowId int,
   @lIsNewEntry bit,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sAddedGcRowIds varchar(3000),  
   @sDeletedGcRowIds varchar(3000),
   @sJsonEntity varchar(max)
)   
as
begin 
  	declare @sCustomErrMsg varchar(500) = '';
   
   goto Normal_Exit;

   --print 'Updated GC counts - Added, Updated = ' + cast(@nAddedGcUpdated as varchar) + ' , ' + cast(@nDeletedGcUpdated as varchar);

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

 go
        
--  select * from tbl_lr_head where row_id = 540398407 lr_id ='15840713070'      
--select * from tbl_vmaster where vch_remarks like '%15840713072%'      
----select * from tbl_branch where row_id = 268436502      
--select * from tbl_num_sch where des_row_id =268436502      
--select * from tbl_vmaster where VCH_REMARKS like '%1584071308%'      
--SELECT * FROM TBL_ErrorMessage ORDER BY errorrowID DESC      
--SELECT * FROM ddddddd      
CREATE Proc [dbo].[lgt_GCwise_CashinvoicePosting_ForFM]                          
--declare                      
@sAddedGCRowIds int        
as                        
begin                       
              
--insert into  ddddddd select  @fmbranch as Loginbr,12 as sss               
DECLARE                       
@LoginBranchID int ,                      
@tdate datetime,                      
@LoginAccountID int,                      
@BookingAmount float=0,                   
@LRpaytype int,                      
@LoginDeptID int ,                      
@LoginUserID int ,                      
@_f_object_id int =20  ,                      
@vmaster2vouchertype int ,                      
@lr_id varchar(20),                        
@debitLedgerrowid int,                    
@vch_remarks   varchar(200)   ,                                                        
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int    , @FMLR int =0     ,@lrfmcust  int,@fmbranchid int,@_F_obj_ID int =257      
                  ,@lr_gdnbranch as int    
                       
 select @tdate = creation_dt,@LoginBranchID =    lr_current_br2site  ,@LoginAccountID = lr_created_for2account                      
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                      
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch                  
 , @olddata =isnull( lr_chrg2chrg_tmpl,0), @lrfmcust = lr_franchise2bus_cust       
   ,@lr_gdnbranch = isnull(lr_gdn2branch,0)   ,  
 @FMLR =   1  -- 0 for new data.. 1 for old (before migrtion) data               
 from tbl_lr_head lr       
 where   lr.row_id = @sAddedGCRowIds                        
           
      
              
declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');                   
declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                    
declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');            
declare @TBBtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');        
declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                    
declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                   
declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                   
        
        
  if @olddata =1 -- for old data logic              
   begin              
   goto NoPosting              
  end         
      
      
      
  declare @ChlnType as varchar(20),@chltyperowid as int                        
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                         
  where e.row_id = elm.list_elm2app_list                         
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                         
                             
 declare @vchrowid int                       
 select @vchrowid = (select top 1 row_id from tbl_vmaster where                 
 _f_obj_id = @_F_obj_ID and _f_row_id =@sAddedGCRowIds and vch_doc_type2app_elm = @chltyperowid )                     
  --and vmaster2vouchertype= @vmaster2vouchertype )                      
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                  
   begin                       
     delete from TBL_VOUCHER_DETAIL where                        
     exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = @_F_obj_ID and                      
  _f_row_id =@sAddedGCRowIds                       
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                        
  and voucherdetail2vmaster =v.row_id and v.row_id >0)                      
                      
    delete   from tbl_vmaster where  _f_obj_id = @_F_obj_ID and _f_row_id =@sAddedGCRowIds                       
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                       
  and  row_id >0                     
                      
  end                      
                 
  if @lrpaytype in ( @PAIDpaytype,@TBBtype)      
  begin              
   goto NoPosting              
  end     
    
  DECLARE @series_id VARCHAR(20);                                    
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID ,@series_id output             
      
Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)        
        
 declare @lrc as table                       
  (lrrowid int,                       
  lr_chargeheadrowid int,                      
  lrchrgamt float,                       
  LedgerRowid int,                      
  rowindex int identity(1,1) )          
        
 if @lrpaytype in ( @PAIDpaytype,@TBBtype)       
 BEGIN      
  select @BookingAmount = (select sum(amount) from tbl_lr_Charges RC with (nolock) , TBL_CHRG_HEAD C where                      
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp AND RC.LR_CHRG_HD2CHRG_HD =C.ROW_ID       
  AND C.CHRG_CODE NOT IN ('@FRT'))                 
        
  insert into @lrc                       
    select        
     tlrc.lr_chrg_item2lr_head ,                       
     tlrc.lr_chrg_hd2chrg_hd ,                      
     sum(amount) as amt,                      
     isnull(chrg.chrg_income2ledger,0)                      
     from tbl_lr_Charges tlrc with (nolock)                      
     inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                      
     where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp         
     AND chrg.CHRG_CODE NOT IN ('@FRT')      
     group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                       
         
      
 END      
 ELSE      
 BEGIN      
  select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                      
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                      
       
      
  insert into @lrc                       
    select                       
     tlrc.lr_chrg_item2lr_head ,                       
     tlrc.lr_chrg_hd2chrg_hd ,                      
     sum(amount) as amt,                      
     isnull(chrg.chrg_income2ledger,0)                      
     from tbl_lr_Charges tlrc with (nolock)                      
     inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                      
     where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp                      
     group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                       
         
      
 END       
                       
                  
                      
                    
   declare @cntlrc as int, @startcnt as int =1                      
   set @cntlrc = (select count(*) from @lrc)                      
                       
                        
 set @startcnt   =1        
                    
   select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE with (nolock)  where vt_name ='SALES'          
   set @debitLedgerrowid =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')          
        
 declare @fmCustomer  as varchar(300) =isnull( (select cust_name from tbl_bus_cust with (nolock) where       
  row_id = @lrfmcust),'')      
      
 set @vch_remarks= '  GC No: '+cast(@lr_id as varchar(20)) +' Franchisee:'+ @fmCustomer +'  ;';           
        
      
                  
              
       
begin                      
VoucherPosting:                  
                                    
                       
 declare  @vmaster_row_id  as [int]                                                                      
                     
  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                 
                
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,                      
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,                      
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                       
    ,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                                  
     values (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@lr_id,@vmaster2vouchertype,                              
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,                      
    @vch_status2app_elm,@series_id,@chltyperowid,0,                              
    @sAddedGCRowIds,@_F_obj_ID,0)                              
                         
    declare @vdetails_row_id    as [int]                                                         
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output         
         
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                                  
     values (@vdetails_row_id,@BookingAmount,@vmaster_row_id, @debitLedgerrowid,@Debit_RowID,'Debit')                                                  
                         
 declare @lrc_ledgerwise as table                       
  (lrrowid int,                         
  lrchrgamt float,                       
  LedgerRowid int,                      
  rowindex int identity(1,1) )                      
   delete from @lrc_ledgerwise                
                
   declare @PostingChargeheadwise as int = (select def_value from TBL_APP_CONFIG_VAR with (nolock) where var_name ='ChargeHeadWisePosting')                
                 
   if @PostingChargeheadwise =1                 
   begin                
                
   insert into @lrc_ledgerwise                       
    select tlrc.lrrowid ,                     
    sum(tlrc.lrchrgamt) as amt, isnull(tlrc.LedgerRowid,0)                      
    from @lrc tlrc                      
    group by  tlrc.lrrowid, isnull(tlrc.LedgerRowid,0)                   
   end                
   else                
                  
                  
  begin                 
             
         
      
    declare @CRLedger as int                 
    if  @LRpaytype in (@PAIDpaytype)                 
     begin                
     set @CRLedger =      
  (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name  =   'FM_PAID_INCOME_LEDGER'  )                
     end                
    if @LRpaytype in ( @TOPAYtype )                
     begin                
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name =  'FM_TOPAY_INCOME_LEDGER'  )                
     end                
       if @LRpaytype in ( @TBBtype )                
     begin                
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name =  'FM_TBB_INCOME_LEDGER'  )                
     end          
        
      
   insert into @lrc_ledgerwise                       
      select tlrc.lrrowid ,                     
      sum(tlrc.lrchrgamt) as amt,    @CRLedger                
      from @lrc tlrc                      
      group by  tlrc.lrrowid                  
                    
   end                
                
   set @cntlrc =0                   
   set @startcnt =1                      
   set @cntlrc = (select count(*) from @lrc_ledgerwise)                      
                        
  while @startcnt<= @cntlrc                        
  begin                      
                         
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                 
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                               
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                       
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                
                   
      declare @creditLedgerrowid as int =0, @cramt as float                       
      set @cramt =0                      
      select  @creditLedgerrowid =  LedgerRowid,@cramt = tlrc.lrchrgamt                      
     from  @lrc_ledgerwise tlrc   where   tlrc.lrrowid = @sAddedGCRowIds                       
     and tlrc.rowindex = @startcnt                      
                          
                      
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                                  
    values (@vdetails_row_id,@cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                                  
                       
 set @startcnt =@startcnt+1                      
end                      
end                      
                 
   NoPosting:              
              
 end 
   go   
 --select * from tbl_branch             
 --select * from TBL_CHALLEN_HEAD where isnull(challen_god2godown ,0) =268436552 and chal_createdby2branch =268436118 order by create_dt , challen_id  -- =268435457             
CREATE Proc [dbo].[lgt_sp_GetCashInvoiceNumber]                   
 @LoginBrachID int        ,@Logingodown int    , @CashInvoiceNumber varchar(15)  output            
--declare  @LoginBrachID int =268436118 , @CashInvoiceNumber varchar(15)           ,@Logingodown int=268436552                      
  as                             
begin                
            
-- --create table cs_series_log (loginbranch int, logingodon int)        
-- insert into cs_series_log values( @LoginBrachID,@Logingodown)        
declare @docTypeRowid as [int],@mAlfa_code as [varchar](50),@mSeriesType as [varchar](50),@branch_max_row_id as [int], @cashinv_frm2branch int,@cur_id as [varchar](10)                                                                                        

  
    
      
        
          
                                    
declare @serLen as [int],@padded as [varchar](10),@padval as [int]                                                                                                              
set @serLen=10;            
              
            
 declare @stationarybr as int ,@count_br int,@Stationary_Type varchar(50)             
 select @count_br=Branch_row_id,@Stationary_Type=stn_type_elm_ref from vw_getseriesdetails             
 with (nolock) where Branch_row_id=@Logingodown and doc_type='CASHINVOICE' and status=1 order by stationary_row_id                
             
 if (@Stationary_Type is null)                                              
 begin              
  set @Stationary_Type='autonum'          
   --SELECT  @Stationary_Type='autonum' FROM TBL_DOCUMENT_TYPES where doc_type='CASHINVOICE' and isautonum=1             
             
   select @docTypeRowid=row_id   from TBL_APP_LIST_ELM where elm_ref='CASHINVOICE'                                              
 end               
            
 --select @Stationary_Type,@docTypeRowid            
             
 IF (ISNULL(@Logingodown,0)<>0 and @count_br>0)                                                  
 BEGIN                                                  
   SET @cashinv_frm2branch=@Logingodown;                    
 END                    
                                                
IF @Stationary_Type='POSTPRINTED'                                                                                                          
begin                                                                                                          
  select top 1 @docTypeRowid=doc_type_row_id,@mAlfa_code=alfa_code,@mSeriesType=series_type_elm_ref from  vw_getseriesdetails    
  with (nolock) where Branch_row_id=@cashinv_frm2branch and doc_type='CASHINVOICE' and status=1 order by stationary_row_id           
    
     
  IF @mAlfa_code<>'' AND @mSeriesType='ALFANUM'                                                                                                                         
  BEGIN                                                                                                                            
   select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@cashinv_frm2branch and Doc_row_id=@docTypeRowid and alfa_code=@mAlfa_code                                                                             

  
  END                                                                                                                            
  ELSE                                                                                         
  BEGIN                                                                             
   select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@cashinv_frm2branch and Doc_row_id=@docTypeRowid                      
  END                                                     
                                                           
  select @cur_id=cur_id+1 from  TBL_BRANCH_MAX_IDS   with (updlock) where row_id=@branch_max_row_id                                                                                                                       
    update      TBL_BRANCH_MAX_IDS   with (updlock)  set    cur_id =cur_id+1             where row_id=@branch_max_row_id                                                                            
  IF @mSeriesType='ALFANUM'                                                  
   BEGIN                                                                                                                           
     IF @mAlfa_code<>''                                                                                                                            
     BEGIN                                                                                                          
       set @padval=@serLen-(len(@cur_id)+len(@mAlfa_code))                                                                        
       if @padval=0 set @padval= @padval+1                               
        IF @padval>=0                                                                            
         BEGIN                                              
        set @padded='';declare @i as [int];set @i=0;                                                                                                                            
        WHILE (@i<=@padval-1)                                                
         BEGIN                                                                                                                            
          set @padded=@padded+'0';set @i=@i+1 ;                                                                                                                           
         END                                                                                                                            
        set @CashInvoiceNumber=@mAlfa_code+@padded+@cur_id                          
        END                                                                                                              
     END                                                 
   END                                                                                                           
 END                                                                                                   
ELSE IF @Stationary_Type='autonum'                  
begin            
    Declare    @BranchWise varchar(3),@InvNum varchar(20)                              
                               
    select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                              
                              
    select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                              
                              
    if(@BranchWise='0')                              
    begin                              
    Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                              
    select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'                              
    if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)                              
    begin                              
     declare @max_row_id int;declare @new_row_id int;                              
     select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                              
     set @new_row_id=@max_row_id +1;                              
     insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'1001',@des_row_id_central,'33',0)                              
    end                              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                              
    declare @nsrln int                              
    set @nsrln=@serlen-LEN(@centralCode)                              
    declare @Ccntr int ;set @Ccntr=@cntr+1                              
    set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                              
    update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                              
    end                              
    else                               
    begin                              
    Declare @BranchCode varchar(3);Declare @Bcntr int;                              
    select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;                              
    if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)                              
    begin                              
     declare @max_row_id1 int;declare @new_row_id1 int;                              
     select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                              
     set @new_row_id1=@max_row_id1 +1;                              
     insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'1001',@LoginBrachID,'12');                              
    end                              
    SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                              
    declare @nsrln1 int                              
    set @nsrln1=@serlen-LEN(@BranchCode)                              
    Declare @Bncntr int; set @Bncntr=@Bcntr+1;                
                
    declare @totalen as int =   LEN(@Bncntr)                   
    declare @balLen as int = @nsrln1 - @totalen                
                
                
    set @InvNum=@BranchCode+REPLICATE('0',  @balLen) + CAST(@Bncntr as VARCHAR);                  
    --set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                              
    update TBL_NUM_SCH with (updlock) set cntr= @Bncntr WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
    set @CashInvoiceNumber= @InvNum              
    end                     
  end            
                   
    --select @CashInvoiceNumber             
            
end 

 go
 
 CREATE proc [dbo].[lgt_GCwise_CashinvoicePosting]                      
--declare                  
@sAddedGCRowIds int-- =812421947                 
as                    
begin                   
        begin try          
DECLARE                   
@LoginBranchID int ,                  
@tdate datetime,                  
@LoginAccountID int,                  
@BookingAmount float=0,               
@LRpaytype int,                  
@LoginDeptID int ,                  
@LoginUserID int ,                  
@_f_object_id int =20  ,                  
@vmaster2vouchertype int ,                  
@lr_id varchar(20),                    
@debitLedgerrowid int,                
@vch_remarks   varchar(200)   ,                                                    
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int           
  ,@chqdate datetime, @chqno varchar(20)     ,@lr_gdnbranch as int         
             
 select @tdate = creation_dt,@LoginBranchID = lr_frm2branch,@LoginAccountID = lr_created_for2account                  
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                  
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch              
 , @olddata =isnull( lr_chrg2chrg_tmpl,0),@debitLedgerrowid = isnull(lr_bank2ledger,0) -- 0 for new data.. 1 for old (before migrtion) data          
 ,@lr_gdnbranch = isnull(lr_gdn2branch,0)  
 ,@chqno=chequeNo,@chqdate=cheque_dt  
 from tbl_lr_head  where row_id = @sAddedGCRowIds  
 
           --insert into cs_series_log_lr values( @LoginBranchID,@lr_gdnbranch,@sAddedGCRowIds)   

		   --select * from  cs_series_log_lr
		   --select lr_gdn2branch ,* from tbl_lr_head where lr_id in ('CHD0084261' )





  if @olddata =1 -- for old data logic          
  begin          
 goto NoPosting          
  end          
       
       
   Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)    
    
          
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');               
 declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                
 declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');               
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');               
                  
 select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                  
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                  
                   
                  
  declare @lrc as table                   
  (lrrowid int,                   
  lr_chargeheadrowid int,                  
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )                  
                  
 insert into @lrc                   
  select                   
   tlrc.lr_chrg_item2lr_head ,                   
   tlrc.lr_chrg_hd2chrg_hd ,                  
   sum(amount) as amt,                  
   isnull(chrg.chrg_income2ledger,0)                  
      from tbl_lr_Charges tlrc with (nolock)                  
   inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                  
   where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp                  
   group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                   
                  
   declare @cntlrc as int, @startcnt as int =1                  
   set @cntlrc = (select count(*) from @lrc)                  
                  
                  
  declare @ChlnType as varchar(20),@chltyperowid as int                  
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                   
  where e.row_id = elm.list_elm2app_list                   
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                   
  --select @ChlnType,@chltyperowid             
                
 begin                  
                  
                  
  declare @chrowid int                   
 select @chrowid = (select top 1 row_id from [TBL_CHALLEN_HEAD_SALES] where                   
   _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and chal_sale_sub_type = @ChlnType                  
    and chal_type2app_elm= @chltyperowid )                  
 if   exists(select top 1 row_id from  [TBL_CHALLEN_HEAD_SALES]  with(nolock)  where row_id =@chrowid)                                       
   begin                
    delete from TBL_CHALLEN_HEAD_SALES where row_id = @chrowid   and row_id >0                
    delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head = @chrowid  and row_id >0                
    delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head = @chrowid and row_id >0                 
  end                  
                  
 if @PAIDpaytype = @LRpaytype --Paid posting and create CS                   
begin            
 SELECT @nChallenHead_RowId=NEXT VALUE FOR seq_CHALLEN_HEAD_SALES;                     
 DECLARE @ChallenInvoice_No VARCHAR(150),@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                              
                
  EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID,@lr_gdnbranch, @ChallenInvoice_No output                   
  --EXEC [dbo].[lgt_sp_GetCashInvoiceNumber_ex] @LoginBranchID,1,@ChallenInvoice_No output,                  
  --@nBaseCounter output,@nserlen   output, @sPrefix    output                           
                    
 INSERT INTO [dbo].[TBL_CHALLEN_HEAD_SALES]                                              
  ([row_id],[challen_id],[create_dt],[total_amount],[chal_createdby2branch],[chal_createdfor2bus_acc]                  
  ,[chal_createdfor2bus_dept],[chal_createdby2user],[_f_row_id] ,[_f_obj_id],                  
  isFinal,chal_sale_sub_type,                  
  chal_type2app_elm)                                                        
  values(@nChallenHead_RowId,@ChallenInvoice_No,@tdate,@BookingAmount, @LoginBranchID,                  
  @LoginAccountID ,@LoginDeptID,@LoginUserID,@sAddedGCRowIds,@_f_object_id,1,                  
  @ChlnType,@chltyperowid)                                                        
  --Insert in TBL_CHALLEN_HEAD_SALES End                                                        
                         
  declare @ChallenDetail_RowId as int                  
  SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES ;                  
  INSERT INTO [dbo].[TBL_CHALLEN_DETAILS_SALES]                                                        
   ([row_id], [chal_for2chal_head],[chal_for2challr_head],[BookingAmount],[AdditionalCharges],                  
   [CSAmount], RecievedAmount, [createdate])                                                        
  values (@ChallenDetail_RowId,@nChallenHead_RowId, @sAddedGCRowIds,                  
  @BookingAmount,0,@BookingAmount,@BookingAmount, @tdate )                                                        
  --Insert in TBL_CHALLEN_DETAILS_SALES End                                 
                  
                  
                    
 set @startcnt   =1                  
  declare @Challencharges_RowId as int =0                  
  while @startcnt<= @cntlrc                    
  begin                  
    set @Challencharges_RowId   =0                  
    SELECT @Challencharges_RowId=NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;                  
                  
    INSERT INTO [dbo].[TBL_CHALLEN_CHARGES_SALES]                  
    ( row_id ,charges_amount,chal_charges2charg_head, chal_for2chal_head,                  
    chal_chrg_bp2app_elm, chal_for2challr_head ,createdate ,_f_row_id ,_f_obj_id)                  
    select @Challencharges_RowId,  (lrchrgamt) ,tlrc.lr_chargeheadrowid, @nChallenHead_RowId                  
    , @booking_bp , @sAddedGCRowIds , getdate(),@sAddedGCRowIds , 20                  
    from  @lrc tlrc                   
    where   tlrc.lrrowid = @sAddedGCRowIds   and tlrc.rowindex = @startcnt                  
                      
                  
   set @startcnt = @startcnt +1                  
   end                  
             
             
                  
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE with (nolock)  where vt_name ='Receipt'      
        
     
  set @debitLedgerrowid =   case when  isnull(@debitLedgerrowid,0)  =0 then           
  isnull((select  branches2ledgers from tbl_branch with (nolock) where row_id = @LoginBranchID ) ,0) else @debitLedgerrowid end                 
                    
                  
                    
  set @vch_remarks= 'CS Number: ' +@ChallenInvoice_No+' ; CS Amount: '+ cast(@BookingAmount as varchar(20))                  
       +' ; GC No: '+cast(@lr_id as varchar(20))+' DelBranch:'+ @To_branchname +' ;';                    
                  
  --goto voucherposting                  
                  
   end                 
                  
end                  
                     
if @TOPAYtype = @LRpaytype --topay Voucher SALE posting                  
                 
begin                   
                   
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE where vt_name ='Sales'                  
  set @vch_remarks= '  GC No: '+cast(@lr_id as varchar(20)) +' DelBranch:'+ @To_branchname +'  ;';       
        
  set @debitLedgerrowid =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')      
  --isnull((select  link.debitledger from TBL_BRANCH_LINKING link where                  
  --link.branch_rowid = @tobranchrowid ) ,0)                  
                
end                
              
                  
              
                   
 declare @vchrowid int                   
 select @vchrowid = (select top 1 row_id from tbl_vmaster where             
 _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and vch_doc_type2app_elm = @chltyperowid )                 
  --and vmaster2vouchertype= @vmaster2vouchertype )                  
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                       
   begin                   
     delete from TBL_VOUCHER_DETAIL where                    
     exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = 20 and                  
  _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                    
  and voucherdetail2vmaster =v.row_id and v.row_id >0)                  
                  
    delete   from tbl_vmaster where  _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                   
  and  row_id >0                 
                  
  end                  
              
if @LRpaytype in (@PAIDpaytype,@TOPAYtype)                   
                  
begin                  
VoucherPosting:              
              
          
  DECLARE @series_id VARCHAR(20);    
     
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output     
  
  
 declare  @vmaster_row_id  as [int]                      
 ----SQL Script to generate VMaster Row Id                                              
 --select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                           
 --      update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                       
 --      select @vmaster_row_id = POWER(2,28)*1 + isnull(@vmaster_row_id,1)                    
                 
  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output             
            
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,                  
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,                  
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                   
    ,  is_edit,_f_row_id,_f_obj_id,APIEntry,chqno,chqdate)                                              
     values (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@lr_id,@vmaster2vouchertype,                          
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,                  
    @vch_status2app_elm,@series_id,@chltyperowid,0,                          
    @sAddedGCRowIds,20,0,@chqno,@chqdate)                          
                     
    declare @vdetails_row_id    as [int]                                                                                                                               
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                             
     --  update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                           
     --  select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                   
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                       
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
     values (@vdetails_row_id,@BookingAmount,@vmaster_row_id, @debitLedgerrowid,@Debit_RowID,'Debit')                                              
                     
 declare @lrc_ledgerwise as table                   
  (lrrowid int,                     
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )                  
   delete from @lrc_ledgerwise            
            
   declare @PostingChargeheadwise as int = (select def_value from TBL_APP_CONFIG_VAR with (nolock) where var_name ='ChargeHeadWisePosting')            
             
   if @PostingChargeheadwise =1             
   begin            
            
   insert into @lrc_ledgerwise                   
    select tlrc.lrrowid ,                 
    sum(tlrc.lrchrgamt) as amt, isnull(tlrc.LedgerRowid,0)                  
    from @lrc tlrc                  
    group by  tlrc.lrrowid, isnull(tlrc.LedgerRowid,0)               
   end            
   else            
              
              
  begin             
            
    declare @CRLedger as int             
    if  @LRpaytype in (@PAIDpaytype)             
     begin            
     set @CRLedger =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='PAID_INCOME_LEDGER')            
     end            
    if @LRpaytype in ( @TOPAYtype )            
     begin            
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='TOPAY_INCOME_LEDGER')            
     end            
             
   insert into @lrc_ledgerwise                   
      select tlrc.lrrowid ,                 
      sum(tlrc.lrchrgamt) as amt,    @CRLedger            
      from @lrc tlrc                  
      group by  tlrc.lrrowid              
                
   end            
            
   set @cntlrc =0               
   set @startcnt =1                  
   set @cntlrc = (select count(*) from @lrc_ledgerwise)                  
                    
  while @startcnt<= @cntlrc                    
  begin                  
                     
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                      
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                           
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                   
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output            
               
      declare @creditLedgerrowid as int =0, @cramt as float                   
      set @cramt =0                  
      select  @creditLedgerrowid =  LedgerRowid,@cramt = tlrc.lrchrgamt                  
     from  @lrc_ledgerwise tlrc   where   tlrc.lrrowid = @sAddedGCRowIds                   
     and tlrc.rowindex = @startcnt                  
                      
                  
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
    values (@vdetails_row_id,@cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                              
                   
 set @startcnt =@startcnt+1                  
end                  
end                  
              
   NoPosting:          
   END TRY                                                                                                                      
  BEGIN CATCH                                                                                 
    PRINT ERROR_MESSAGE();                                                                                                       
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                                                                          
   DECLARE @ErrorSeverity INT;                                                                                                                
   DECLARE @ErrorState INT;                                                                                                                                                                            
   DECLARE @Errornumber1 INT;             
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                         
   DECLARE @loguserid nvarchar(120);                                                                                      
                                                                                                  
 SELECT                                                                                                                                                                             
  @ErrorMessage = ERROR_MESSAGE(),                                                                                                                     
  @ErrorSeverity = ERROR_SEVERITY(),                                                                                                                                
  @ErrorState = ERROR_STATE(),                
  @Errornumber1 =  ERROR_NUMBER() ,                                                                                                                                                                            
  @ErrorSP=ERROR_PROCEDURE(),                                                                                                                                                                       
  @Errorline=ERROR_LINE(),                                                                                                                     
  @loguserid=11                                          
    
  INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',257,'POST','POST'                                        
                                                  
                                                                                                                                                         
  END CATCH                 
 end       
  go
    
    
    
--select * from tbl_branch where branch_name ='beed'    
---- lgt_sp_GetUnSettledDRSCount '268436333'    
CREATE Procedure [dbo].[lgt_sp_GetUnSettledDRSCount]            
   @nLoginBranch int --=268436480    
 As       
 begin    
 declare @nSettled int, @nDrsCount int=0, @nSettlementCount int=0 ;    
 select @nSettled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED')    
 select @nDrsCount=count(1)   from TBL_TEMPOSHEET_HEAD a     
 where     
 ts_status2app_elm<>@nSettled and    
  a.ts_from2branch= @nLoginBranch    
 and a.createdatetime < cast(getdate() as date)    
 and a.createdatetime >  '2025/04/25'    
 and not exists (select set_for2ts_head from TBL_Settlement_Head with (nolock) where set_for2ts_head = a.row_id )  
 and not exists (select ts_set_det2ts_head from TBL_TS_SETTLEMENT_DET with (nolock) where ts_set_det2ts_head = a.row_id )  
 --and 1=2;    
    
 select @nSettlementCount=count(1) from TBL_Settlement_Head a    
 where set_createdby2branch=@nLoginBranch and a.isFinal <> 1    
 and a.create_dt < cast(getdate() as date)    
 and a.create_dt >   '2025/04/25'    
 --return final result.     
 select @nDrsCount as drs_count, @nSettlementCount as settlement_count ;    
end 
 go

--------select * from tbl_lr_head where lr_id ='17090002873'                                          
----------select * from tbl_lr_charges where lr_chrg_item2lr_head =269826526                                   
----select * from tbl_branch where branch_name like 'udgir%'                                 
CREATE Procedure                                                                                                                                    
 [dbo].[lgt_sp_GodownStock_Report]--    '268436477' , 'TO PAY, PAID'                                                                                   
    --declare                                                                            
   @LoginBranch as varchar(max)   --  =268436358                                                                                      
 ,                                                                                            
 @PayType as varchar(max)                                                                                            
                                                                                                
 AS              
       Declare @Fromdate datetime                                                                                                          
 set @Fromdate = '2016-04-12T00:00:00'          
         
 declare @stockbranch as table (branchrowid   int)                                                            
insert into  @stockbranch                                                            
select [val]   from dbo.[fn_String_To_Table](@LoginBranch,',',1)          
   
     
                                                    
  declare @tLAR as table (row_id   int, lr_id   varChar (50) , Stocktype      varChar (50),CurrentBranchId   int , GrpbranchId   int)            
insert into   @tLAR                                                                               
 --select    row_id,lr_id,'Delivery' as Stocktype ,--LARDT.lar_created2branch                                                                               
 --   CurrentBranchId ,  GrpbranchId    , ''   as LAR_dt                                                            
                                                                       
 --  from      (        
           
   select      lr.row_id,lr.lr_id,        
   case when lr.lr_frm2branch = lr.lr_current_br2site then  
  'Booking'  
   when lr.lr_current_br2site = lr.lr_to2branch then         
       'Delivery'          
    else        
  'Crossing'         
    end as Stocktype    ,                                                                        
   lr.lr_current_br2site as  CurrentBranchId ,lr.lr_frm2branch as GrpbranchId                                                        
   from   tbl_LR_head LR   with (nolock)                                                           
   --inner join #tchlnt tc on tc.row_id = lr.row_id                                                         
   inner join tbl_app_list_elm elm  with (nolock)on elm.row_id = lr.LR_OPS_STATUS2APP_ELM                                                     
   inner join tbl_branch br  with (nolock)on br.row_id = lr_current_br2site                                                      
   inner join tbl_branch tobr with (nolock) on tobr.row_id = lr_to2branch                                                      
   inner join tbl_gdm_details gd  with (nolock)on gd.lr_dispatched2lr_head = LR.row_id --,                                                  
   inner join @stockbranch t on t.branchrowid = lr_current_br2site                                                       
                                                                            
   where upper( elm.elm_ref) NOT in ('DELIVERED','DELIVERY_PLANNED')   --and br.rep_branch2branch =tobr.rep_branch2branch                                                 
   --and lr_id =@lrid                                      
   and creation_dt >=@Fromdate group by lr.row_id,lr.lr_id,                                                                              
   lr.lr_current_br2site   ,lr.lr_frm2branch ,lr.lr_to2branch        
        
    
        
   declare @LARTemp as table (lar_numer     varChar (50)   ,create_dt   Date, Row_id   int , rowindx   int )         
           
   insert into  @LARTemp        
   select lar_numer, create_dt,row_id,rowindx  from (                    
           
    -- insert into  @LARTemp        
  select LARH.lar_numer, LARH.create_dt,LRH.row_id ,               
  ROW_NUMBER()                                                                       
  OVER (PARTITION BY lrh.row_id                                                                      
  ORDER BY lrh.row_id) as rowindx  from (                    
  select lar_details2lar_head ,lar_details2gdm_head                               
  from TBL_LAR_DETAILS with (nolock) group by lar_details2lar_head,lar_details2gdm_head) LARD inner join TBL_LAR_HEAD LARH ON LARH.row_id = LARD.lar_details2lar_head                                    
                         
  inner join (select gdm_det2gdm_head,lr_dispatched2lr_head from  TBL_GDM_DETAILS  with (nolock) group by gdm_det2gdm_head,lr_dispatched2lr_head)  GDD ON GDD.gdm_det2gdm_head = LARD.lar_details2gdm_head                                     
        inner join TBL_LR_HEAD LRH with (nolock) ON LRH.row_id = GDD.lr_dispatched2lr_head  inner join tbl_app_list_elm elm on elm.row_id = LRH.LR_OPS_STATUS2APP_ELM                                    
    inner join @stockbranch t on t.branchrowid = lr_current_br2site   --arc12_03                                                    
                                    
  inner join tbl_branch br with (nolock) on br.row_id = lrh.lr_current_br2site                                                      
  inner join tbl_branch tobr with (nolock) on tobr.row_id = lrh.lr_to2branch                                    
  --inner join                                  
  --   (select lr_chrg_challan2challen,lr_chrg_item2lr_head from TBL_LR_CHARGES   with (nolock)                               
  --    group by lr_chrg_challan2challen,lr_chrg_item2lr_head) lrc                                  
  --    ON LRC.lr_chrg_item2lr_head = LRH.row_id                                    
      where   upper( elm.elm_ref) not in ('DELIVERED','DELIVERY_PLANNED')  -- and br.rep_branch2branch =tobr.rep_branch2branch                                     
      and LRH.creation_dt > '2019-04-12T00:00:00'-- and isnull(LRC.lr_chrg_challan2challen,0) =0                                  
            --and lr_id = @lrid                 
      group by LARH.lar_numer, LARH.create_dt,LRH.row_id         
   ) as  ss where rowindx =1           
           
                                 
 select   LRMain.lr_id,creation_dt,Cons.cust_name as Lr_consignee,consr.cust_name as Lr_Consigner,                                                                                                  
 CurrentBR.branch_name as loginBranch, groupBR.branch_name as  groupingBranch,Deltype.name as Lr_del_typ_app_elm_NAME,                                                                
 LrfromBr.branch_name as  Lr_frm_branch_BRANCH_NAME,paytype.name as pAytype1,  paytype.name  as paytype, lr_total_weight AS WT, lr_total_qty AS Qty,                                                                               
 case when lr_payment_type2app_elm =268435463 --tpya                                           
 then  grand_total else 0 end as grand_total                                                                               
 , invoice_no,                                                                                                  
 invoice_value,0 as Lr_state_app_elm_NAME,Stocktype as GodownStatus, CurrentBranchId as  LR_CURRENT_BR2SITE                                                                                         
 ,CurrentBR.branch_name as Lr_current_br_site_BRANCH_NAME,lrGodown.branch_name as Godown_Branch,                                                                              
 Controlling_Branch.branch_name as controlling_branch_name ,convert(date, (LAR.create_dt  )) as Lar_dt                                            
 , tobr.branch_name as ToBranch , isnull(LAR.lar_numer,'') as LARNO,                         
 fcb.branch_name as FromCB, Tcb.branch_name as ToCb ,                                  
 DATEDIFF(day, LAR.create_dt, getdate()) AS Aging     ,                  
 LRMain.reference_no                                                                         
 from TBL_LR_HEAD LRMain with (nolock)        
         
  INNER JOIN                                                                                         
 --(                                                                                                               
                                                                                
 ( select  row_id,lr_id,Stocktype,CurrentBranchId,GrpbranchId,'' as LAR_dt from @tLAR                                                                                                
                                            
)as Stcok                                                                        
                                                                                               
 ON Stcok.row_id=LRMain.row_id                                                                                             
 INNER JOIN TBL_BUS_CUST Cons  with (nolock) ON cons.row_id =lr_con2bc_cust                                                                                                  
 INNER JOIN TBL_BUS_CUST Consr  with (nolock) ON consr.row_id =lr_cor2bc_cust                                                                                                  
 INNER JOIN TBL_BRANCH CurrentBR  with (nolock) ON CurrentBR.row_id =CurrentBranchId                                                                                                  
 INNER JOIN TBL_BRANCH groupBR with (nolock)  ON groupBR.row_id =GrpbranchId                                                                
 INNER JOIN TBL_APP_LIST_ELM Deltype  with (nolock) ON Deltype.row_id =lr_del_typ2app_elm                                                                                                  
 INNER JOIN TBL_APP_LIST_ELM paytype with (nolock)  ON paytype.row_id =lr_payment_type2app_elm                                                                                                  
 INNER JOIN TBL_BRANCH LrfromBr  with (nolock) ON LrfromBr.row_id = lr_frm2branch                                                                                                  
 INNER JOIN TBL_BRANCH LrCntBr with (nolock)  ON LrCntBr.row_id = GrpbranchId                                                                                                  
 LEFT OUTER JOIN TBL_BRANCH lrGodown  with (nolock) ON lrGodown.row_id =lr_gdn2branch                                                                                                  
 --LEFT OUTER JOIN TBL_BRANCH Controlling_Branch  with (nolock) ON Controlling_Branch.row_id =LrCntBr.rep_branch2branch                                                                                                  
 LEFT OUTER JOIN TBL_BRANCH Controlling_Branch  with (nolock) ON Controlling_Branch.row_id =lrmain.lr_current_br2site                                                                              
  LEFT OUTER JOIN TBL_BRANCH tobr  with (nolock) ON tobr.row_id =lrmain.lr_to2branch                                                                              
      --left outer join #tstock ts on ts.row_id = lrmain.row_id                                                               
   left outer join TBL_BRANCHVASULI_DET bd on bd.branchvas_det2lr_head    = lrmain.row_id                                   
  --left outer join #tchlnt tc on tc.row_id = lrmain.row_id                                                       
   inner join @stockbranch br on br.branchrowid =   CurrentBR.row_id                       
   left outer join tbl_branch Fcb with (nolock) on Fcb.row_id = LrfromBr.rep_branch2branch                                     
   left outer join tbl_branch tcb with (nolock) on tcb.row_id = tobr.rep_branch2branch                        
   left outer join @LARTemp as LAR ON LAR.row_id =   LRMain.row_id                                                           
   
   
 --WHERE  -- isnull(tc.row_id ,0) =0 and                                                  
                                                
 --   LRMain.lr_frm2branch <> LRMain.lr_current_br2site                                                                  
               
                                              
 group by                                               
  LRMain.lr_id,creation_dt,Cons.cust_name,consr.cust_name,                                                                                                  
 CurrentBR.branch_name , groupBR.branch_name  ,Deltype.name ,                                                                                                  
 LrfromBr.branch_name  ,paytype.name ,lr_total_weight , lr_total_qty  ,                                                                               
   lr_payment_type2app_elm , --tpya                                                                               
    grand_total                                                
 , invoice_no,                                                                                                  
 invoice_value,Stocktype , CurrentBranchId                                                                                                   
 ,CurrentBR.branch_name ,lrGodown.branch_name ,                                                                              
 Controlling_Branch.branch_name  ,isnull(LAR_dt,'')                                                
 , tobr.branch_name    ,LAR.lar_numer ,LAR.create_dt                                                                          
    ,fcb.branch_name , Tcb.branch_name                       
 , LRMain.reference_no          
 order by LRMain.lr_id                                       
                                                                                              
                                                                                
 --select @time = DATEDIFF(second, @startproc, @endproc)                                
                                                                                
 --Insert into storeprocedure_time values(@Sp_Name,@startproc,@endproc,@todaydate,@time) 
  go



CREATE Procedure [dbo].[lgt_sp_getCashMemoList]                  
 @nLoginBranch int,                  
 @sUmbrellaSearchText varchar(30),                  
 @lIsShowOpenCashMemoList bit                   
as                  
begin                  
 select top 200                  
  a.row_id as RowId, a.challen_id as InvoiceNo, format(a.create_dt, 'dd/MM/yyyy') as CreateDate,                  
  a.total_amount as TotalAmount,               
  case               
  when a.chal_for2bus_cust is not null then (select cust_name from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)              
  else ''              
  End as CustomerName,              
  a.chal_note as Remark,              
  b.name as ModeofReceipt,  
  c.name as Status,  
  c.elm_ref as StatusRef
 from TBL_CHALLEN_HEAD_SALES a with(nolock) left outer join tbl_app_list_elm b with(nolock)--, TBL_BUS_CUST c                
on isnull(a.receiptmode2AppElm,0) = b.row_id     
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id   
 where    
 --and   a.chal_for2bus_cust = c.row_id                  
   a.chal_createdby2branch = @nLoginBranch                   
 --and   1 = case                   
 --  when (@lIsShowOpenCashMemoList > 0) and (c.elm_ref <> 'GDM_STATUS_CLOSED') then 1                  
 --  when (@lIsShowOpenCashMemoList < 1) and (c.elm_ref = 'GDM_STATUS_CLOSED') then 1                  
 --  else 0                  
 -- end                  
 and  1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when a.challen_id like @sUmbrellaSearchText then 1                  
   when a.total_amount like @sUmbrellaSearchText then 1                 
   else 0                  
  end                     
 -- and _f_row_id is null and _f_obj_id is null    
 and convert(date,create_dt ) >'01/25/2025'
 order by  convert(date,create_dt ), a.challen_id desc--- -  a.row_id desc;          
         
end;       
 go



          
      
                
 
CREATE Proc [dbo].[lgt_sp_GetGDMForLAR]       
@nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int        
as      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';        
Declare @LHS_STATUS_PARKED int;                      
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL                      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'                      
                      
Declare @LHS_STATUS_LHS_DISPATCHED int;                      
select @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL                      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                      
                    
Declare @GDM_OPS_STATUS_CLOSED int; select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL                      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                      
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'            
          
Declare @GDM_OPS_UNLOADING int; select @GDM_OPS_UNLOADING=ALM.row_id from TBL_APP_LIST AL                      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                      
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='UNLOADING'           
                    
Declare @LHS_STATUS_INITIATED int;                        
select @LHS_STATUS_INITIATED=ALM.row_id from TBL_APP_LIST AL                        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='INITIATED'                        
                        
                        
select @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL                        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                      
                     
select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL                        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'         
      
      
      
      
select top (@nTopRows)   t3.row_id as Code,t3.gdm_id as Text,l.row_id as LHSHEADID,l.lhs_no,t3.reporting_date,t3.create_date      
      
FROM TBL_LHS_HEAD AS L inner join       
TBL_LHS_DET AS t2 on L.row_id=t2.lhs_det2lhs_head       
inner join TBL_GDM_HEAD t3 on t2.lhs_gdm2gdm_head=t3.row_id                            
WHERE t3.gdm_to_br2branch=@sLoginBranchRowId       
 and L.lhs_curr_br2branch=@sLoginBranchRowId       
 and (L.lhs_status2app_elm = @LHS_STATUS_PARKED                    
)      
and t3.gdm_status2app_elm not in (@GDM_OPS_STATUS_CLOSED,      
@GDM_OPS_UNLOADING)      
      
 and t3.gdm_id like @sUserSearchText     
 
 and convert(date,t3.create_date) >'01/25/2025'
      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch; 
   

    go



          
      
 --lgt_sp_geParktDispachLHS 268436477,'%'               
CREATE Proc [dbo].[lgt_sp_geParktDispachLHS] (@LoginBranchID int, @sUmbrellaSearchText varchar(30)  )                       
as                       
begin                       
Declare @days int;      
set @days=200;      
Declare @LHS_STATUS_PARKED int;                        
select top 1 @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST  AL  with(nolock)                      
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'                        
                        
Declare @LHS_STATUS_LHS_DISPATCHED int;                        
select top 1 @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL with(nolock)                       
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                        
                      
Declare @GDM_OPS_STATUS_CLOSED int;   
select top 1 @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL with(nolock)                       
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'              
            
Declare @GDM_OPS_UNLOADING int;   
select top 1 @GDM_OPS_UNLOADING=ALM.row_id from TBL_APP_LIST AL with(nolock)                      
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                        
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='UNLOADING'             
                      
                      
                      
                      
 Declare @LHS_STATUS_INITIATED int;                          
select top 1  @LHS_STATUS_INITIATED=ALM.row_id from TBL_APP_LIST AL with(nolock)                          
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='INITIATED'                          
                          
                          
select top 1 @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL with(nolock)                        
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                        
                       
select top 1 @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL with(nolock)                      
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED' 


declare @IsRoute int;
--set @IsRoute=1;
select top 1 @IsRoute=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='IsRouteComp'
               
  if @IsRoute=1
			   begin

	 declare @tblLHS table(                            
[row_id] [int] primary key NOT NULL,
	[lhs_no] [varchar](30) NULL,
	[create_dt] [datetime2](7) NULL,
	[lhs_org_br2branch] [int] NULL,
	[lhs_curr_br2branch] [int] NULL,
	[lhs_status2app_elm] [int] NULL,
	[lhs_final_br2branch] [int] NULL,
	[veh_no2vehicle_master] [int] NULL,
	[seqNO] [int] NULL 
)  

insert into @tblLHS ([row_id],[lhs_no],[create_dt],[lhs_org_br2branch],[lhs_curr_br2branch],[lhs_status2app_elm],[lhs_final_br2branch],[veh_no2vehicle_master],[seqNO] )

select  LH.[row_id],LH.[lhs_no],LH.[create_dt],LH.[lhs_org_br2branch],LH.[lhs_curr_br2branch],LH.[lhs_status2app_elm],LH.[lhs_final_br2branch],LH.[veh_no2vehicle_master],LHRS.seq_no from TBL_LHS_HEAD LH inner join TBL_LHS_ROUTE_SEQ LHRS on LH.row_id=LHRS.
lhs_route2lhs_head
where ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                           
 or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID))
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days and LHRS.lhs_via_br_2branches=@LoginBranchID
 and convert(date,LH.create_dt) >'01/25/2025'

			   select distinct ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                          
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt , max(ldata.GDMIds) as GDMIds,max(ldata.UnloadSpace) as UnloadSpace,max(ldata.CurrentLoad) as CurrentLoad from (

select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                     
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                  
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                  
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                         
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text
,                           
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                         
FROM TBL_LHS_DET AS t2 with(nolock) inner join TBL_GDM_HEAD t3 with(nolock) on t2.lhs_gdm2gdm_head=t3.row_id                                               
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID  AND (t3.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND t3.gdm_status2app_elm <> @GDM_OPS_UNLOADING)                                     
FOR XML PATH('')), 1, 1, '') AS GDMIds,  
--''as GDMIds,  
sum(GH1.gdm_weight) as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)              
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                            
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt from @tblLHS LH  inner join  TBL_VEHICLE_MASTER VM with(nolock)                            
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                           
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)  on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)                            
on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)                           
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                            
 on ALE.row_id=LH.lhs_status2app_elm where  GH1.gdm_to_br2branch=@LoginBranchID 
 --and ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                           
 --or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID))
 and (GH1.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND GH1.gdm_status2app_elm <> @GDM_OPS_UNLOADING)    
 
     
      
        
  and 1 = case                    
   when @sUmbrellaSearchText ='%' then 1                    
   when LH.lhs_no like @sUmbrellaSearchText then 1                    
   when VM.rto_no like @sUmbrellaSearchText then 1                     
   else 0                    
  end         
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days     and convert(date,LH.create_dt) >'01/25/2025'    
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity,                          
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,
LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                          
ALE.name,LH.create_dt     

----order by LH.create_dt desc  
union all
select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                     
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                  
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                  
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                         
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text, '' as GDMIds,                          
0 as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)              
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                            
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad  ,LH.create_dt
from @tblLHS LH  inner join  TBL_VEHICLE_MASTER VM with(nolock)                            
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                           
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id 
  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)                           
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                            
 on ALE.row_id=LH.lhs_status2app_elm 
 --inner join TBL_LHS_ROUTE_SEQ LRQ  with(nolock) on LRQ.lhs_route2lhs_head=LH.row_id and LRQ.lhs_via_br_2branches=@LoginBranchID
 where  
 --((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                           
 --or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID)) 
 --and Exists (select top 1 a.row_id from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.lhs_via_br_2branches=@LoginBranchID )
-- and LRQ.lhs_via_br_2branches=@LoginBranchID
  LH.seqNO >  (isnull((select top 1  a.seq_no from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.parked_datetime is not null order by row_id desc),0))

 and LH.lhs_org_br2branch <>@LoginBranchID
  and 1 = case                    
   when @sUmbrellaSearchText ='%' then 1                    
   when LH.lhs_no like @sUmbrellaSearchText then 1                    
   when VM.rto_no like @sUmbrellaSearchText then 1                     
   else 0                    
  end         
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'     
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity,                          
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                          
ALE.name,LH.create_dt
) as ldata 

group by ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                          
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt                          

order by ldata.create_dt desc   


declare @tblLHS_dis table(                            
[row_id] [int] primary key NOT NULL,
	[lhs_no] [varchar](30) NULL,
	[create_dt] [datetime2](7) NULL,
	[lhs_org_br2branch] [int] NULL,
	[lhs_curr_br2branch] [int] NULL,
	[lhs_status2app_elm] [int] NULL,
	[lhs_final_br2branch] [int] NULL,
	[veh_no2vehicle_master] [int] NULL,
	[seqNO] [int] NULL
)  

insert into @tblLHS_dis ([row_id],[lhs_no],[create_dt],[lhs_org_br2branch],[lhs_curr_br2branch],[lhs_status2app_elm],[lhs_final_br2branch],[veh_no2vehicle_master],[seqNO] )

select  LH.[row_id],LH.[lhs_no],LH.[create_dt],LH.[lhs_org_br2branch],LH.[lhs_curr_br2branch],LH.[lhs_status2app_elm],LH.[lhs_final_br2branch],LH.[veh_no2vehicle_master],LHRS.seq_no from TBL_LHS_HEAD LH inner join TBL_LHS_ROUTE_SEQ LHRS on LH.row_id=LHRS.
lhs_route2lhs_head
where 
  (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                      
) and lh.lhs_curr_br2branch=@LoginBranchID   and LHRS.lhs_via_br_2branches=@LoginBranchID  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days 




         select distinct ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                          
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt , max(ldata.GDMIds) as GDMIds,max(ldata.UnloadSpace) as UnloadSpace,max(ldata.CurrentLoad) as CurrentLoad from (

select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                      
isnull(VT.carry_capacity,0)  as Capacity,                
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                 
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                 
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                      
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                     
FROM TBL_LHS_DET AS t2  with(nolock)  inner join TBL_GDM_HEAD t3  with(nolock)  on t2.lhs_gdm2gdm_head=t3.row_id                              
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID                                     
FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                       
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                        
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from @tblLHS_dis LH   inner join  TBL_VEHICLE_MASTER VM with(nolock)                        
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)                        
on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)  on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)                        
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                        
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                        
GH1.gdm_to_br2branch=@LoginBranchID and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                      
) and lh.lhs_curr_br2branch=@LoginBranchID          
 and 1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when LH.lhs_no like @sUmbrellaSearchText then 1                  
   when VM.rto_no like @sUmbrellaSearchText then 1                   
   else 0                  
  end        
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days   and convert(date,LH.create_dt) >'01/25/2025'    
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                      
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                      
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt                     
-- order by LH.create_dt desc            
union
select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                      
isnull(VT.carry_capacity,0)  as Capacity,                
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                 
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                 
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                      
'' AS GDMIds,   0 as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                       
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                        
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from @tblLHS_dis LH   inner join  TBL_VEHICLE_MASTER VM with(nolock)                        
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id    inner join TBL_BRANCH FB with(nolock)                        
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                        
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                        
--  Exists (select top 1 a.row_id from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.lhs_via_br_2branches=@LoginBranchID )
-- and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                      
--) and lh.lhs_curr_br2branch=@LoginBranchID          
 --and 
 1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when LH.lhs_no like @sUmbrellaSearchText then 1                  
   when VM.rto_no like @sUmbrellaSearchText then 1                   
   else 0                  
  end        
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'   
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                      
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                      
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt   ) as ldata

group by ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                          
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt                          

order by ldata.create_dt desc    
			   end
			   else
			   begin
select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                   
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                       
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text,                         
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                       
FROM TBL_LHS_DET AS t2 with(nolock) inner join TBL_GDM_HEAD t3 with(nolock) on t2.lhs_gdm2gdm_head=t3.row_id                                             
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID  AND (t3.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND t3.gdm_status2app_elm <> @GDM_OPS_UNLOADING)     
FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)            
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                          
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt from TBL_LHS_HEAD LH with(nolock) inner join  TBL_VEHICLE_MASTER VM with(nolock)                          
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                         
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)  on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)                          
on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)                         
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                          
 on ALE.row_id=LH.lhs_status2app_elm where  GH1.gdm_to_br2branch=@LoginBranchID and ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                         
 or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID)) and (GH1.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND GH1.gdm_status2app_elm <> @GDM_OPS_UNLOADING)   

   
    
      
  and 1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when LH.lhs_no like @sUmbrellaSearchText then 1                  
   when VM.rto_no like @sUmbrellaSearchText then 1                   
   else 0                  
  end       
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days     and convert(date,LH.create_dt) >'01/25/2025'  
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity,                        
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                        
ALE.name,LH.create_dt                        
order by LH.create_dt desc                      
                
                      
select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                      
isnull(VT.carry_capacity,0)  as Capacity,                
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                 
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                 
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                      
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                     
FROM TBL_LHS_DET AS t2  with(nolock)  inner join TBL_GDM_HEAD t3  with(nolock)  on t2.lhs_gdm2gdm_head=t3.row_id                              
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID                                     
FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                       
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                        
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from TBL_LHS_HEAD LH with(nolock)  inner join  TBL_VEHICLE_MASTER VM with(nolock)                        
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)                        
on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)  on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)                        
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                        
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                        
GH1.gdm_to_br2branch=@LoginBranchID and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                      
) and lh.lhs_curr_br2branch=@LoginBranchID          
 and 1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when LH.lhs_no like @sUmbrellaSearchText then 1                  
   when VM.rto_no like @sUmbrellaSearchText then 1                   
   else 0                  
  end        
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'   
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                      
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                      
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt                     
 order by LH.create_dt desc                       
    end
	
                      
 end
  go

  
   
  --select * from tbl_branch where branch_name like '%bkg f%'                      
     
         
CREATE Proc [dbo].[lgt_GCwise_CashinvoicePosting_backpost]                      
--declare                  
@sAddedGCRowIds int-- =812421947                 
as                    
begin                   
        begin try          
DECLARE                   
@LoginBranchID int ,                  
@tdate datetime,                  
@LoginAccountID int,                  
@BookingAmount float=0,               
@LRpaytype int,                  
@LoginDeptID int ,                  
@LoginUserID int ,                  
@_f_object_id int =20  ,                  
@vmaster2vouchertype int ,                  
@lr_id varchar(20),                    
@debitLedgerrowid int,                
@vch_remarks   varchar(200)   ,                                                    
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int           
              
                  
 select @tdate = creation_dt,@LoginBranchID = lr_frm2branch,@LoginAccountID = lr_created_for2account                  
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                  
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch              
 , @olddata =isnull( lr_chrg2chrg_tmpl,0) -- 0 for new data.. 1 for old (before migrtion) data           
 from tbl_lr_head  where row_id = @sAddedGCRowIds                    
            
 -- if @olddata =1 -- for old data logic          
 -- begin          
 --goto NoPosting          
 -- end          
       
       
   Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)    
    
          
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');               
 declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                
 declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');               
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');               
                  
 select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                  
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                  
                   
                  
  declare @lrc as table                   
  (lrrowid int,                   
  lr_chargeheadrowid int,                  
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )                  
                  
 insert into @lrc                   
  select                   
   tlrc.lr_chrg_item2lr_head ,                   
   tlrc.lr_chrg_hd2chrg_hd ,                  
   sum(amount) as amt,                  
   isnull(chrg.chrg_income2ledger,0)                  
      from tbl_lr_Charges tlrc with (nolock)                  
   inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                  
   where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp                  
   group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                   
                  
   declare @cntlrc as int, @startcnt as int =1                  
   set @cntlrc = (select count(*) from @lrc)                  
                  
                  
  declare @ChlnType as varchar(20),@chltyperowid as int                  
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                   
  where e.row_id = elm.list_elm2app_list                   
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                   
  --select @ChlnType,@chltyperowid             
                
 begin                  
                  
                  
  declare @chrowid int                   
 select @chrowid = (select top 1 row_id from [TBL_CHALLEN_HEAD_SALES] where                   
   _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and chal_sale_sub_type = @ChlnType                  
    and chal_type2app_elm= @chltyperowid )                  
 if   exists(select top 1 row_id from  [TBL_CHALLEN_HEAD_SALES]  with(nolock)  where row_id =@chrowid)                                       
   begin                
    delete from TBL_CHALLEN_HEAD_SALES where row_id = @chrowid   and row_id >0                
    delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head = @chrowid  and row_id >0                
    delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head = @chrowid and row_id >0                 
  end                  
                  
 if @PAIDpaytype = @LRpaytype --Paid posting and create CS                   
begin            
 SELECT @nChallenHead_RowId=NEXT VALUE FOR seq_CHALLEN_HEAD_SALES;                     
 DECLARE @ChallenInvoice_No VARCHAR(150),@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                              
                
  EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID, @ChallenInvoice_No output                   
  --EXEC [dbo].[lgt_sp_GetCashInvoiceNumber_ex] @LoginBranchID,1,@ChallenInvoice_No output,                  
  --@nBaseCounter output,@nserlen   output, @sPrefix    output                           
                    
 INSERT INTO [dbo].[TBL_CHALLEN_HEAD_SALES]                                              
  ([row_id],[challen_id],[create_dt],[total_amount],[chal_createdby2branch],[chal_createdfor2bus_acc]                  
  ,[chal_createdfor2bus_dept],[chal_createdby2user],[_f_row_id] ,[_f_obj_id],                  
  isFinal,chal_sale_sub_type,                  
  chal_type2app_elm)                                                        
  values(@nChallenHead_RowId,@ChallenInvoice_No,@tdate,@BookingAmount, @LoginBranchID,                  
  @LoginAccountID ,@LoginDeptID,@LoginUserID,@sAddedGCRowIds,@_f_object_id,1,                  
  @ChlnType,@chltyperowid)                                                        
  --Insert in TBL_CHALLEN_HEAD_SALES End                                                        
                         
  declare @ChallenDetail_RowId as int                  
  SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES ;                  
  INSERT INTO [dbo].[TBL_CHALLEN_DETAILS_SALES]                                                        
   ([row_id], [chal_for2chal_head],[chal_for2challr_head],[BookingAmount],[AdditionalCharges],                  
   [CSAmount], RecievedAmount, [createdate])                                                        
  values (@ChallenDetail_RowId,@nChallenHead_RowId, @sAddedGCRowIds,                  
  @BookingAmount,0,@BookingAmount,@BookingAmount, @tdate )                                                        
  --Insert in TBL_CHALLEN_DETAILS_SALES End                                 
                  
                  
                    
 set @startcnt   =1                  
  declare @Challencharges_RowId as int =0                  
  while @startcnt<= @cntlrc                    
  begin                  
    set @Challencharges_RowId   =0                  
    SELECT @Challencharges_RowId=NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;                  
                  
    INSERT INTO [dbo].[TBL_CHALLEN_CHARGES_SALES]                  
    ( row_id ,charges_amount,chal_charges2charg_head, chal_for2chal_head,                  
    chal_chrg_bp2app_elm, chal_for2challr_head ,createdate ,_f_row_id ,_f_obj_id)                  
    select @Challencharges_RowId,  (lrchrgamt) ,tlrc.lr_chargeheadrowid, @nChallenHead_RowId                  
    , @booking_bp , @sAddedGCRowIds , getdate(),@sAddedGCRowIds , 20                  
    from  @lrc tlrc                 
    where   tlrc.lrrowid = @sAddedGCRowIds   and tlrc.rowindex = @startcnt                  
                      
                  
   set @startcnt = @startcnt +1                  
   end                  
             
             
                  
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE with (nolock)  where vt_name ='Receipt'      
        
     
  set @debitLedgerrowid =                  
  isnull((select  branches2ledgers from tbl_branch with (nolock) where row_id = @LoginBranchID ) ,0)                  
                    
                  
                    
  set @vch_remarks= 'CS Number: ' +@ChallenInvoice_No+' ; CS Amount: '+ cast(@BookingAmount as varchar(20))                  
       +' ; GC No: '+cast(@lr_id as varchar(20))+' DelBranch:'+ @To_branchname +' ;';                    
                  
  --goto voucherposting                  
                  
   end                 
                  
end                  
                     
if @TOPAYtype = @LRpaytype --topay Voucher SALE posting                  
                 
begin                   
                   
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE where vt_name ='Sales'                  
  set @vch_remarks= '  GC No: '+cast(@lr_id as varchar(20)) +' DelBranch:'+ @To_branchname +'  ;';       
        
  set @debitLedgerrowid =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')      
  --isnull((select  link.debitledger from TBL_BRANCH_LINKING link where                  
  --link.branch_rowid = @tobranchrowid ) ,0)                  
                
end                
              
                  
              
                   
 declare @vchrowid int                   
 select @vchrowid = (select top 1 row_id from tbl_vmaster where             
 _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and vch_doc_type2app_elm = @chltyperowid )                 
  --and vmaster2vouchertype= @vmaster2vouchertype )                  
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                       
   begin                   
     delete from TBL_VOUCHER_DETAIL where                    
     exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = 20 and                  
  _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                    
  and voucherdetail2vmaster =v.row_id and v.row_id >0)                  
                  
    delete   from tbl_vmaster where  _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                   
  and  row_id >0                 
                  
  end                  
              
if @LRpaytype in (@PAIDpaytype,@TOPAYtype)                   
                  
begin                  
VoucherPosting:              
              
          
  DECLARE @series_id VARCHAR(20);    
     
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output     
  
  
 declare  @vmaster_row_id  as [int]                      
 ----SQL Script to generate VMaster Row Id                                              
 --select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                           
 --      update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                       
 --      select @vmaster_row_id = POWER(2,28)*1 + isnull(@vmaster_row_id,1)                                              
                 
  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output             
            
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,                  
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,                  
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                   
    ,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                              
     values (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@lr_id,@vmaster2vouchertype,                          
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,                  
    @vch_status2app_elm,@series_id,@chltyperowid,0,                          
    @sAddedGCRowIds,20,0)                          
                     
    declare @vdetails_row_id    as [int]                                                                                                                               
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                             
     --  update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                           
     --  select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                   
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                       
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
     values (@vdetails_row_id,@BookingAmount,@vmaster_row_id, @debitLedgerrowid,@Debit_RowID,'Debit')                                              
                     
 declare @lrc_ledgerwise as table                   
  (lrrowid int,                     
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )                  
   delete from @lrc_ledgerwise            
            
   declare @PostingChargeheadwise as int = (select def_value from TBL_APP_CONFIG_VAR with (nolock) where var_name ='ChargeHeadWisePosting')            
             
   if @PostingChargeheadwise =1             
   begin            
            
   insert into @lrc_ledgerwise                   
    select tlrc.lrrowid ,                 
    sum(tlrc.lrchrgamt) as amt, isnull(tlrc.LedgerRowid,0)                  
    from @lrc tlrc                  
    group by  tlrc.lrrowid, isnull(tlrc.LedgerRowid,0)               
   end            
   else            
              
              
  begin             
            
    declare @CRLedger as int             
    if  @LRpaytype in (@PAIDpaytype)             
     begin            
     set @CRLedger =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='PAID_INCOME_LEDGER')            
     end            
    if @LRpaytype in ( @TOPAYtype )            
     begin            
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='TOPAY_INCOME_LEDGER')            
     end            
             
   insert into @lrc_ledgerwise                   
      select tlrc.lrrowid ,                 
      sum(tlrc.lrchrgamt) as amt,    @CRLedger            
      from @lrc tlrc                  
      group by  tlrc.lrrowid              
                
   end            
            
   set @cntlrc =0               
   set @startcnt =1                  
   set @cntlrc = (select count(*) from @lrc_ledgerwise)                  
    
  while @startcnt<= @cntlrc                    
  begin                  
                     
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                             
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                           
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                   
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output            
               
      declare @creditLedgerrowid as int =0, @cramt as float                   
      set @cramt =0                  
      select  @creditLedgerrowid =  LedgerRowid,@cramt = tlrc.lrchrgamt                  
     from  @lrc_ledgerwise tlrc   where   tlrc.lrrowid = @sAddedGCRowIds                   
     and tlrc.rowindex = @startcnt                  
                      
                  
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
    values (@vdetails_row_id,@cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                              
                   
 set @startcnt =@startcnt+1                  
end                  
end                  
              
   NoPosting:          
   END TRY                                                                                                                      
  BEGIN CATCH                                                                                 
    PRINT ERROR_MESSAGE();                                                                                                       
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                                                                          
   DECLARE @ErrorSeverity INT;                                                                                                                
   DECLARE @ErrorState INT;                                                                                                                                                                            
   DECLARE @Errornumber1 INT;             
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                         
   DECLARE @loguserid nvarchar(120);                                                                                      
                                                                                                  
 SELECT                                                                                                                                                                             
  @ErrorMessage = ERROR_MESSAGE(),                                                                                                                     
  @ErrorSeverity = ERROR_SEVERITY(),                                                                                                                                
  @ErrorState = ERROR_STATE(),                
  @Errornumber1 =  ERROR_NUMBER() ,                                                                                                                                                                            
  @ErrorSP=ERROR_PROCEDURE(),                                                                                                                                                                       
  @Errorline=ERROR_LINE(),                                                                                                                             
  @loguserid=11                                          
    
  INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',257,'POST','POST'                                        
                                                  
                                                                                                                                                         
  END CATCH                 
 end     
  
  
 --DELETE FROM ddddddd  
   --SELECT * FROM ddddddd  
    go

   --select * from vmaster_log
         
/*      declare @valid as int        
   exec   [lgt_sp_AccountPostingValidations]  273467822  , @valid  output          
  select @valid         
    */      
        
        
CREATE Proc [dbo].[lgt_sp_AccountPostingValidations]                      
(@Vmaster_Row_id int  , @Rout varchar(150) output   )           
              
as          
        
Begin         
 -- set    @Vmaster_Row_id = 273467822      
   --check dr amount <> cr amount        
 set @Rout = ''        
 declare  @Dramount float,@Cramount float,@LedgerRowids varchar(max)   ,@remark as varchar(250)
        
    set @Dramount = isnull((select sum(amount) from tbl_voucher_detail s  with (nolock)        
       where voucherdetail2vmaster = @Vmaster_Row_id and vch_amt_type2app_elm=268435687 ),0)        
    set @Cramount =isnull( (select sum(amount) from tbl_voucher_detail s  with (nolock)        
       where voucherdetail2vmaster = @Vmaster_Row_id and vch_amt_type2app_elm =268435634 ),0) 
	   set @remark = (select vch_remarks from tbl_vmaster where row_id =@Vmaster_Row_id)

       --create table vmaster_valid (vmasterrowid int , dramount float, cramount float ,vchrmarks varchar(250) )
  insert    into vmaster_valid   values( @Vmaster_Row_id  ,@Dramount  ,@cramount  ,@remark)      
          set @Rout =''       
 --if @Dramount <> @cramount     
 --begin          
 --  set @Rout =' Dr CR amount not matching , save process aborted'         
 --  goto ExitProc           
 --end--dr not equal to cR     
   
  
 --     declare @Ledgerchk int    
 --     set @Ledgerchk = isnull((select top 1 voucherdetail2ledgers from tbl_voucher_detail s  with (nolock)        
 --      where voucherdetail2vmaster = @Vmaster_Row_id  and  not exists         
 --      (select l.row_id from tbl_ledgers l   with (nolock)  where voucherdetail2ledgers = l.row_id)),0)        
         
        
 --if @Ledgerchk >=0         
 --   begin         
 -- set @Rout = ' Ledger not set Properly, save process aborted'        
 --       goto ExitProc           
 -- end -- ledger not found        
        
        
 ExitProc:        
       
           
End        
        
     --insert    into vmm1709   values( @Vmaster_Row_id  ,@Dramount  ,@cramount  )         
     --insert    into vmm1709   values( @Vmaster_Row_id  ,@Rout  ,@cramount  )        
  --delete from vmm1709        
  --select * from vmm1709 
   go
 --   select * from tbl_branch where branch_name like 'beed%'          
CREATE Procedure                                                                                                                                                                           
 [dbo].[lgt_sp_ds_Report_Temp]                                                                       
 --'01/27/2025','01/28/2025',536872822,'DELIVERY'                                                    
 @FromDate DATETIME2,                                                                                                                                                                                
 @ToDate DATETIME2,                                                                                                                                                            
 @FrombranchId VARCHAR(MAX),                                                                                                                  
 --@Godown  NVARCHAR(MAX)=null ,                                                                                                                                                     
 @BookingDelivery VARCHAR(20)                                                                                                         
-- @GodownBranch nvarchar(100)                                                                                                                    
                                                                                                                                                     
 AS                    
                  
 IF OBJECT_ID('tempdb..#FromBranch_ds') IS NOT NULL                                                                                                                                                                   
 DROP TABLE #FromBranch_ds                                    
 select * into #FromBranch_ds from                                                                         
 [dbo].[Split] ( @frombranchId  ,',')                   
  
  print getdate ()     
  
  declare  @SettledLR TABLE                                                                                                                                                                    
 (challen2challen_head INT )                                                                                                                                                                    


SELECT DISTINCT  lr_id,                   
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                        
        isnull(CHHD.title,'-') END as title ,                   
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                   
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                  
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                  
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                  
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount ,0 as DEDAMT,                       
CHS.challen_id as csno, br.branch_name as CSbranch ,                    
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                  
 else 0 end as bookingamt,                  
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                   
                   
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                  
 old_inv_date ,              
                 
              
  aprec.name   as  RecStatus , chs.create_dt ,0 as old_dtdiff  ,0 as currentdt,                  
 ce.billing_party_gst_no                   
   ,'' AS setstats               
   ,'' as setchlst           
                 
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                   
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                    
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                   
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                   
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                   
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                  
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                   
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                   
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                   
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                  
 #FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch       
  -- inner join                
  --tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status              
   -- inner join    TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID               
   --inner join     tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm  and   payment_status2app_elm  <> 268435634              
              
               
 where --  chs.challen_id ='75000000063'                
 --ISNULL(CHS._F_ROW_ID,0) = 0 and       
  CHS._F_ROW_ID is   null   and          
  ((CONVERT(DATE ,CHS.create_dt)   BETWEEN @FromDate AND @ToDate) )                                                       
          and CHS.chal_sale_sub_type in ( 'CS')  
	 

union all

SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                  
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                        
        isnull(CHHD.title,'-') END as title ,                   
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                   
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                  
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,          
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                  
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount ,   --TSD.Deduction as DEDAMT,                     
    
    
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN     
     
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,     
    
    
    
CHS.challen_id as csno, br.branch_name as CSbranch ,                    
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                  
 else 0 end as bookingamt,                  
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                   
                   
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                  
 old_inv_date ,              
 case when aprec.ELM_REF ='CREDIT'  AND     TsdApp.elm_ref='CREDIT' THEN               
 'CREDIT'              
  WHEN   aprec.ELM_REF ='CREDIT'  AND  TsdApp.elm_ref <> 'CREDIT'  THEN               
   'SETTLED BALANCE LR ' + TsdApp.NAME    
  ELSE              
              
  aprec.name END as  RecStatus , 
  TSH.create_dt ,0 as old_dtdiff  ,0 as currentdt,                  
 ce.billing_party_gst_no                   
   ,TsdApp.ELM_rEF AS setstats               
   ,TsdApp.elm_Ref as setchlst              
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                   
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                    
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                   
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                   
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                  
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                  
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                   
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                   
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                   
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                  
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     inner join           
 --tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join              
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN           
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join            
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    
 
where           
 CHS._F_ROW_ID is  not  null   and     
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )                                                  
          and CHS.chal_sale_sub_type in ( 'CS')  
		       
 go



CREATE Procedure [dbo].[lgt_sp_TestApplyContract](
   @sLhsno varchar(30)
)   
as
begin 
   declare @nVehicleNoRowId int = 0, @nVehicleVendorRowId int = 0, @sLhsDate varchar(10) = '';
   declare @nFromBranchRowId int = 0,  @nToBranchRowId int = 0;
   
	select 
		@nVehicleNoRowId = veh_no2vehicle_master, @nVehicleVendorRowId = lhs_veh_vendor2bus_cust,
		@nFromBranchRowId = lhs_org_br2branch, @nToBranchRowId = lhs_final_br2branch, @sLhsDate = cast(create_dt as varchar(10))
	from tbl_lhs_head
	where lhs_no = @sLhsno; 
   
	exec lgt_sp_ApplyLhsPurchaseContract
		@nCallingContext = 0, @sLoadTypeRefText = 'REGULAR_GDM', @nVehicleNoRowId = @nVehicleNoRowId, @nLhsDate = @sLhsDate,
		@nVehicleVendorRowId = @nVehicleVendorRowId, @nFromBranchRowId = @nFromBranchRowId, @nToBranchRowId = @nToBranchRowId,   
		@nFromCityRowId = 0,   @nToCityRowId = 0,  @nLhsDistance = 0, @nLhsWeight = 0.0;
end;

 go

 --   select * from tbl_branch where branch_name like 'deewan%'            
CREATE Procedure                                                                                                                                                                             
 [dbo].[lgt_sp_ds_Report_bkup_31012025]                                                                         
  --'12/26/2024','12/26/2024',268436480,'DELIVERY'                                                      
 @FromDate DATETIME2,                                                                                                                                                                                  
 @ToDate DATETIME2,                                                                                                                                                              
 @FrombranchId VARCHAR(MAX),                                                                                                                    
 --@Godown  NVARCHAR(MAX)=null ,                                                                                                                                                       
 @BookingDelivery VARCHAR(20)                                                                                                           
-- @GodownBranch nvarchar(100)                                                                                                                      
                                                                                                                                                       
 AS                      
                    
 IF OBJECT_ID('tempdb..#FromBranch_ds') IS NOT NULL                                                                                                                                                                     
 DROP TABLE #FromBranch_ds                                      
 select * into #FromBranch_ds from                                                                           
 [dbo].[Split] ( @frombranchId  ,',')                     
           
           
 if object_id ('tempdb..#SettledLR') is not null                    
drop table #SettledLR              
select  challen2challen_head  into  #SettledLR from tbl_settlement_detail std with (nolock) inner join           
tbl_App_list_elm Ap with (nolock) on ap.row_id = std.payment_status2app_elm           
where ap.elm_ref <> 'CREDIT'          
          
           
            
            
 IF OBJECT_ID('tempdb..#CreditCS') IS NOT NULL                
                                                                                                                                                                  
 DROP TABLE #CreditCS              
                    
SELECT  DISTINCT  CHS.row_id  as CreditChallanRowid  into #CreditCS             
            
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                      
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join               
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN             
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join              
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  = 268435634                
where             
ISNULL(CHS._F_ROW_ID,0) <>  0 and               
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )             
and TsdApp.elm_ref ='CREDIT'  AND             
 CHS.chal_sale_sub_type in ( 'CS')            
            
            
            
            
            
 IF OBJECT_ID('tempdb..#UnSettledCreditCS') IS NOT NULL                
                                                                                                                                                                  
 DROP TABLE #UnSettledCreditCS              
                    
SELECT  DISTINCT  CHS.row_id  as UnSettledChallanRowid  into #UnSettledCreditCS             
            
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                      
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join               
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN             
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join              
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  = 268435634                
where             
ISNULL(CHS._F_ROW_ID,0) <>  0 and               
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )             
and TsdApp.elm_ref <> 'CREDIT'  AND             
 CHS.chal_sale_sub_type in ( 'CS')            
            
            
            
            
                    
                    
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                    
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                          
        isnull(CHHD.title,'-') END as title ,                     
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                     
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                    
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                    
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                    
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount ,--TSD.Deduction as DEDAMT,                    
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN       
       
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,       
      
CHS.challen_id as csno, br.branch_name as CSbranch ,                      
CASE WHEN apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                    
 else 0 end as bookingamt,                    
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                     
                     
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                    
 old_inv_date ,                
 case when aprec.ELM_REF ='CREDIT'  AND     TsdApp.ROW_ID IS NULL THEN                 
  'CREDIT'                
  WHEN   aprec.ELM_REF ='CREDIT'  AND  TsdApp.ROW_ID IS NOT NULL THEN                 
 'SETTLED BALANCE LR ' + TsdApp.NAME                 
  ELSE                
                
  aprec.name END as  RecStatus , TSH.create_dt ,0 as old_dtdiff  ,0 as currentdt,                    
 ce.billing_party_gst_no                     
   ,TsdApp.ELM_rEF AS setstats                 
   ,chlst.elm_Ref as setchlst                 
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
               
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN             
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join  
#FromBranch_ds frb  with (nolock) on frb.items=TSH.set_createdby2branch     inner join            
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                
--inner join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id             
left outer join #CreditCS crdcs with (nolock) on crdcs.CreditChallanRowid = CHS.row_id             
where             
 ISNULL(CHS._F_ROW_ID,0) <>  0 and               
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )             
and CHS.chal_sale_sub_type in ( 'CS')  and crdcs.CreditChallanRowid is null             
and TsdApp.elm_ref <> 'CREDIT'   
            
union all            
            
            
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                    
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                          
        isnull(CHHD.title,'-') END as title ,                   
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                     
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                    
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,            
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                    
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount ,   --TSD.Deduction as DEDAMT,                       
      
      
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN       
       
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,       
      
      
      
CHS.challen_id as csno, br.branch_name as CSbranch ,                      
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                    
 else 0 end as bookingamt,                    
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                     
                     
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                    
 old_inv_date ,                
 case when aprec.ELM_REF ='CREDIT'  AND     TsdApp.ROW_ID IS NULL THEN                 
 'CREDIT'                
  WHEN   aprec.ELM_REF ='CREDIT'  AND  TsdApp.ROW_ID IS NOT NULL THEN                 
   'SETTLED BALANCE LR ' + TsdApp.NAME                 
  ELSE                
                
  aprec.name END as  RecStatus , TSH.create_dt ,0 as old_dtdiff  ,0 as currentdt,                    
 ce.billing_party_gst_no                     
   ,TsdApp.ELM_rEF AS setstats                 
   ,chlst.elm_Ref as setchlst                
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                      
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
               
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN             
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join 
#FromBranch_ds frb  with (nolock) on frb.items=tsh.set_createdby2branch     inner join             
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                
INNER join #CreditCS crdcs with (nolock) on crdcs.CreditChallanRowid = CHS.row_id             
--left outer join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id             
where             
 ISNULL(CHS._F_ROW_ID,0) <>  0 and               
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )             
and CHS.chal_sale_sub_type in ( 'CS')  ---and crdcs.CreditChallanRowid is null                    
 and TsdApp.elm_ref <> 'CREDIT'            
            
union all              
              
                  
SELECT DISTINCT  lr_id,                     
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                          
        isnull(CHHD.title,'-') END as title ,                     
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                     
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                    
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                    
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                    
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount ,  --0 as DEDAMT,                         
(CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN       
       
 isnull(CHS.Deduction, 0) ELSE 0 END) as DEDAMT, 

CHS.challen_id as csno, br.branch_name as CSbranch ,                      
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                    
 else 0 end as bookingamt,                    
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                     
                     
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                    
 old_inv_date ,                
                   
                
  aprec.name   as  RecStatus , chs.create_dt ,0 as old_dtdiff  ,0 as currentdt,                    
 ce.billing_party_gst_no                     
   ,'' AS setstats                 
   ,'' as setchlst             
                   
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                      
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                     
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
  #FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch                  
  -- inner join                  
  --tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status                
   -- inner join    TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID                 
   --inner join     tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm  and   payment_status2app_elm  <> 268435634                
                
     
 where --  chs.challen_id ='75000000063'                  
 ISNULL(CHS._F_ROW_ID,0) = 0 and                
  ((CONVERT(DATE ,CHS.create_dt)  BETWEEN @FromDate AND @ToDate) )                                                  
          and CHS.chal_sale_sub_type in ( 'CS')           
          
          
          
    union all          
          
          
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                    
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING' ELSE                                                                                                          
    isnull(CHHD.title,'-') END as title ,                     
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                     
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                    
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                    
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                    
apChrgBp.name as Processtitle, chrg.charges_amount as Processamount , --TSD.Deduction as DEDAMT,                     
      
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN       
       
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,       
      
CHS.challen_id as csno, br.branch_name as CSbranch ,                      
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)                                                                    
 else 0 end as bookingamt,                    
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                     
                     
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                    
 old_inv_date ,           
           
                 
  TsdApp.NAME                 
    as  RecStatus ,           
            
  TSH.create_dt ,      
        
  0 as old_dtdiff  ,0 as currentdt,                    
 ce.billing_party_gst_no                     
   ,TsdApp.ELM_rEF AS setstats                 
   ,chlst.elm_Ref as setchlst                 
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN                     
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                     
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                      
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                     
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                    
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                     
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                     
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                     
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                    
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join               
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN             
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join              
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                
left outer join #SettledLR setlr with (nolock) on setlr.challen2challen_head =TSD.challen2challen_head           
--left outer join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id             
where             
      setlr.challen2challen_head is null and          
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )             
and CHS.chal_sale_sub_type in ( 'CS')  ---and crdcs.CreditChallanRowid is null                    
 and TsdApp.elm_ref = 'CREDIT' 
  go



CREATE Procedure [dbo].[lgt_sp_migrateBranchToNewLhsNoScheme](
	@nLoginBranchRowId int
)	
as
begin try
	declare @nLhsCurrentCounter int = 0, @sErrorMsg varchar(5000) = '';
	
	if not exists (select 1 from s_lhs_num_scheme where branch_row_id = @nLoginBranchRowId) begin
		if exists (
				select 1 from tbl_num_sch_forlhs 
				where des_row_id = @nLoginBranchRowId 
				and rel_nm = 'lhs_org_br2branch'
				and   src_tbl_id = 46
				and   des_tbl_id = 10			
			) begin
			begin transaction;

			select @nLhsCurrentCounter = cntr
			from tbl_num_sch_forlhs with (updlock) 
			where des_row_id = @nLoginBranchRowId 
			and rel_nm = 'lhs_org_br2branch'
			and   src_tbl_id = 46
			and   des_tbl_id = 10;		

			insert into s_lhs_num_scheme
				(branch_row_id, lhs_counter)
			values
				(@nLoginBranchRowId,@nLhsCurrentCounter);

			commit transaction;
		end;	
	end;
end try
begin catch
	set @sErrorMsg = concat('SQL error in lgt_sp_migrateBranchToNewLhsNoScheme : ', ERROR_MESSAGE());
	if @@trancount > 0 rollback transaction;
	throw 50001, @sErrorMsg, 1;
end catch;

 go
 --   select * from tbl_branch where branch_name like 'barsi%'              
CREATE Procedure                                                                                                                                                                               
 [dbo].[lgt_sp_ds_Report]                                                                           
 --'02/04/2025','02/04/2025',268436845,'DELIVERY'                                                        
 @FromDate DATETIME2,                                                                                                                                                                                    
 @ToDate DATETIME2,                                                                                                                                                                
 @FrombranchId VARCHAR(MAX),                                                                                                                      
 --@Godown  NVARCHAR(MAX)=null ,                                                                                                                                                         
 @BookingDelivery VARCHAR(20)                                                                                                             
-- @GodownBranch nvarchar(100)                                                                                                                        
                                                                                                                                                         
 AS                        
                      
 IF OBJECT_ID('tempdb..#FromBranch_ds') IS NOT NULL                                                                                                                                                                       
 DROP TABLE #FromBranch_ds                                        
 select * into #FromBranch_ds from                                                                             
 [dbo].[Split] ( @frombranchId  ,',')                       
             
             
 if object_id ('tempdb..#SettledLR') is not null                      
drop table #SettledLR                
select  challen2challen_head  into  #SettledLR from tbl_settlement_detail std with (nolock) inner join             
tbl_App_list_elm Ap with (nolock) on ap.row_id = std.payment_status2app_elm             
where ap.elm_ref <> 'CREDIT'            
            
             
              
              
 IF OBJECT_ID('tempdb..#CreditCS') IS NOT NULL                  
                                                                                                                                                                    
 DROP TABLE #CreditCS                
                      
SELECT  DISTINCT  CHS.row_id  as CreditChallanRowid  into #CreditCS               
              
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN      
-- TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id  left outer join                   
--TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = LR.ROW_ID  INNER JOIN                       
--TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CHRG.chal_for2chal_head  INNER JOIN                        
--TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  inner join                       
--tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                       
--tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  inner join   
  TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join           
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head LEFT OUTER join   
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  LEFT OUTER join   
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  LEFT OUTER join                                          
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join   
                     
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                      
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join                 
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                  
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN               
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join                
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  = 268435634                  
where               
ISNULL(CHS._F_ROW_ID,0) <>  0 and                 
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )               
and TsdApp.elm_ref ='CREDIT'  AND               
 CHS.chal_sale_sub_type in ( 'CS')              
              
              
              
              
              
 IF OBJECT_ID('tempdb..#UnSettledCreditCS') IS NOT NULL                  
                                                                                                                                                                    
 DROP TABLE #UnSettledCreditCS                
                      
SELECT  DISTINCT  CHS.row_id  as UnSettledChallanRowid  into #UnSettledCreditCS               
              
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN     
  TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head LEFT OUTER join                     
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  LEFT OUTER join  
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  LEFT OUTER join                              
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                       
  
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                      
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join                 
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                  
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN               
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join        
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  = 268435634                  
where               
ISNULL(CHS._F_ROW_ID,0) <>  0 and                 
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )               
and TsdApp.elm_ref <> 'CREDIT'  AND               
 CHS.chal_sale_sub_type in ( 'CS')              
              
              
              
              
                      
                      
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                      
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING'   
    when apChrgBp.elm_ref is null then 'HAMALI D'   
  
     ELSE                                                                                                            
        isnull(CHHD.title,'-') END as title ,                       
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                       
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                      
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                      
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,      
CASE WHEN  apChrgBp.name IS NULL THEN   
       'Billing'  
    else          
apChrgBp.name END as Processtitle,   
case when chrg.charges_amount  is null then   
 0  
 else   
chrg.charges_amount end as Processamount ,--TSD.Deduction as DEDAMT,                      
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN         
         
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,         
        
CHS.challen_id as csno, br.branch_name as CSbranch ,                        
CASE WHEN apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)   
WHEN apChrgBp.elm_ref IS NULL THEN 0                                                                     
 else 0 end as bookingamt,                      
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                       
                       
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                      
 old_inv_date ,                  
 case when aprec.ELM_REF ='CREDIT'  AND     TsdApp.ROW_ID IS NULL THEN                   
  'CREDIT'                  
  WHEN   aprec.ELM_REF ='CREDIT'  AND  TsdApp.ROW_ID IS NOT NULL THEN                   
 'SETTLED BALANCE LR ' + TsdApp.NAME                   
  ELSE                  
                  
  aprec.name END as  RecStatus , TSH.create_dt ,0 as old_dtdiff  ,0 as currentdt,                      
 ce.billing_party_gst_no                       
   ,TsdApp.ELM_rEF AS setstats                   
   ,chlst.elm_Ref as setchlst                   
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN  
  TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head LEFT OUTER join   
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head  LEFT OUTER join   
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm  LEFT OUTER join                                          
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                      
  
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch and lr.lr_frm2branch <> CHS.chal_createdby2branch   left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust   left outer join                      
                 
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                  
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN               
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join    
#FromBranch_ds frb  with (nolock) on frb.items=TSH.set_createdby2branch     inner join              
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                  
--inner join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id               
left outer join #CreditCS crdcs with (nolock) on crdcs.CreditChallanRowid = CHS.row_id               
where               
 ISNULL(CHS._F_ROW_ID,0) <>  0 and                 
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )               
and CHS.chal_sale_sub_type in ( 'CS')  and crdcs.CreditChallanRowid is null               
and TsdApp.elm_ref <> 'CREDIT'     
             
union all              
              
              
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                      
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING'  
    WHEN apChrgBp.elm_ref  IS NULL THEN 'HAMALI D'  
     ELSE                                                                                                            
        isnull(CHHD.title,'-') END as title ,                     
         isnull((CHRG.charges_amount),0)    as amount ,    
    'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                       
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                      
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,              
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                      
  
CASE WHEN  apChrgBp.name IS NULL THEN   
       'Billing'  
    else          
apChrgBp.name END as Processtitle,   
case when chrg.charges_amount  is null then   
 0  
 else   
chrg.charges_amount end as Processamount  
  
,   --TSD.Deduction as DEDAMT,                         
        
        
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN         
         
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,         
        
        
        
CHS.challen_id as csno, br.branch_name as CSbranch ,                        
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)           
WHEN  apChrgBp.elm_ref  IS NULL  THEN  0                                                             
 else 0 end as bookingamt,                      
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                       
                       
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                      
 old_inv_date ,                  
 case when aprec.ELM_REF ='CREDIT'  AND     TsdApp.ROW_ID IS NULL THEN                   
 'CREDIT'                  
  WHEN   aprec.ELM_REF ='CREDIT'  AND  TsdApp.ROW_ID IS NOT NULL THEN                   
   'SETTLED BALANCE LR ' + TsdApp.NAME                   
  ELSE                  
         
  aprec.name END as  RecStatus , TSH.create_dt ,0 as old_dtdiff  ,0 as currentdt,                      
 ce.billing_party_gst_no                       
   ,TsdApp.ELM_rEF AS setstats                   
   ,chlst.elm_Ref as setchlst                  
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN    
 TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head  LEFT OUTER join     
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head   LEFT OUTER join     
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm   LEFT OUTER join                                            
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                       
  
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch and lr.lr_frm2branch <> CHS.chal_createdby2branch   left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  left outer join                      
                 
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                  
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN               
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join   
#FromBranch_ds frb  with (nolock) on frb.items=tsh.set_createdby2branch     inner join               
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                  
INNER join #CreditCS crdcs with (nolock) on crdcs.CreditChallanRowid = CHS.row_id               
--left outer join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id               
where               
 ISNULL(CHS._F_ROW_ID,0) <>  0 and                 
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )               
and CHS.chal_sale_sub_type in ( 'CS')  ---and crdcs.CreditChallanRowid is null                      
 and TsdApp.elm_ref <> 'CREDIT'              
            
union all                
                
                    
SELECT DISTINCT  lr_id,                       
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING'   
     WHEN apChrgBp.elm_ref  IS NULL THEN 'HAMALI D'  
    ELSE                                                                                                            
        isnull(CHHD.title,'-') END as title ,                       
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                       
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                      
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                      
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                      
--apChrgBp.name as Processtitle, chrg.charges_amount as Processamount   
CASE WHEN  apChrgBp.name IS NULL THEN   
       'Billing'  
    else          
apChrgBp.name END as Processtitle,   
case when chrg.charges_amount  is null then   
 0  
 else   
chrg.charges_amount end as Processamount  
,  --0 as DEDAMT,                
(CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN         
         
 isnull(CHS.Deduction, 0) ELSE 0 END) as DEDAMT,   
  
CHS.challen_id as csno, br.branch_name as CSbranch ,                        
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)  
WHEN  apChrgBp.elm_ref  IS NULL  THEN  0                                                                      
 else 0 end as bookingamt,                      
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                       
                       
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                      
 old_inv_date ,                  
                     
                  
  aprec.name   as  RecStatus , chs.create_dt ,0 as old_dtdiff  ,0 as currentdt,                      
 ce.billing_party_gst_no                       
   ,'' AS setstats                   
   ,'' as setchlst               
                     
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN       
  TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head  LEFT OUTER join  
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head   LEFT OUTER join  
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm   LEFT OUTER join  
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                       
                    
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch and lr.lr_frm2branch <> CHS.chal_createdby2branch   left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                      
  #FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch                    
  -- inner join                    
  --tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status                  
   -- inner join    TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID                   
   --inner join     tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm  and   payment_status2app_elm  <> 268435634                  
                  
                   
 where --  chs.challen_id ='75000000063'                    
 ISNULL(CHS._F_ROW_ID,0) = 0 and                  
  ((CONVERT(DATE ,CHS.create_dt)  BETWEEN @FromDate AND @ToDate) )                                                    
          and CHS.chal_sale_sub_type in ( 'CS')             
             
            
    union all            
            
            
SELECT DISTINCT  lr_id, --title , chrg.charges_amount as amount ,                      
          case when apChrgBp.elm_ref ='BOOKING_BP'   then 'BOOKING'  
     WHEN apChrgBp.elm_ref  IS NULL THEN 'HAMALI D'  
     ELSE                                                                                                            
    isnull(CHHD.title,'-') END as title ,                       
         isnull((CHRG.charges_amount),0)    as amount ,   'BOOKING_BP FRIGHT' as BP_TITLE, 0 as BOOKING_BP_FRIGHT                       
,LR.ROW_ID AS   lr_chrg_item2lr_head, lr_del_typ2app_elm,                   
DelTp.NAME AS DeliveryType, lr_payment_type2app_elm , PayTp.name as PayType,                      
ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id ) as Row_numbe, NULL  as   Octroiamt,                      
--apChrgBp.name as Processtitle, chrg.charges_amount as Processamount  
CASE WHEN  apChrgBp.name IS NULL THEN   
       'Billing'  
    else          
apChrgBp.name END as Processtitle,   
case when chrg.charges_amount  is null then   
 0  
 else   
chrg.charges_amount end as Processamount  
 , --TSD.Deduction as DEDAMT,                       
        
 (CASE WHEN ROW_NUMBER() OVER (PARTITION BY lr.row_id ORDER BY lr.row_id) = 1 THEN         
         
 isnull(TSD.Deduction, 0) ELSE 0 END) as DEDAMT,         
        
CHS.challen_id as csno, br.branch_name as CSbranch ,                        
CASE WHEN  apChrgBp.elm_ref ='BOOKING_BP'  then ROUND( chrg.charges_amount    ,0)   
WHEN  apChrgBp.elm_ref  IS NULL  THEN  0                                                                    
 else 0 end as bookingamt,                      
 lr_total_qty, lr_total_weight,CHAL_NOTE, 0 as  servtax,   ISNULL(gd.row_id,0) as godown_row, gd.branch_name,                       
                       
 ce.cust_name as Consignee , null as party_name ,'DELIVERY_DONE' as Name ,                      
 old_inv_date ,             
             
                   
  TsdApp.NAME                   
    as  RecStatus ,             
              
  TSH.create_dt ,        
          
  0 as old_dtdiff  ,0 as currentdt,                      
 ce.billing_party_gst_no                       
   ,TsdApp.ELM_rEF AS setstats                   
   ,chlst.elm_Ref as setchlst                   
 FROM TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN     
TBL_CHALLEN_DETAILS_SALES CDSl with (nolock) on CDSl.chal_for2challr_head = lr.row_id   INNER JOIN                    
TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDSl.chal_for2chal_head  LEFT OUTER join                   
TBL_CHALLEN_CHARGES_SALES CHRG WITH (NOLOCK) ON CHRG.chal_for2challr_head = CDSl.chal_for2challr_head AND CHS.ROW_ID= CHRG.chal_for2chal_head  LEFT OUTER join  
TBL_CHRG_HEAD CHHD WITH (NOLOCK) ON CHHD.ROW_ID = CHRG.chal_charges2charg_head   LEFT OUTER join  
tbl_app_list_elm apChrgBp with (nolock) on apChrgBp.row_id = CHRG.chal_chrg_bp2app_elm   LEFT OUTER join  
tbl_app_list_elm aprec with (nolock) on aprec.row_id = chs.receiptmode2AppElm inner join                       
  
tbl_app_list_elm PayTp with (nolock) on PayTp.row_id = LR.lr_payment_type2app_elm  inner join                      
tbl_app_list_elm DelTp with (nolock) on DelTp.row_id = LR.lr_del_typ2app_elm  inner join                       
tbl_branch br with (nolock) on  br.row_id = chs.chal_createdby2branch and lr.lr_frm2branch <> CHS.chal_createdby2branch   left outer join                       
TBL_BRANCH gd with (nolock)  on gd.row_id =CHS.challen_god2godown  left outer join                       
tbl_bus_cust ce with (nolock) on ce.row_id = Lr.lr_con2bc_cust  inner join                      
#FromBranch_ds frb  with (nolock) on frb.items=CHS.chal_createdby2branch     left outer join                 
tbl_app_list_elm chlst with (nolock) on chlst.row_id =chal_status    inner join                  
TBL_settlement_detail TSD WITH (NOLOCK) ON TSD.lr2lr_head = LR.ROW_ID  INNER JOIN               
TBL_SETTLEMENT_HEAD TSH WITH (NOLOCK) ON TSH.ROW_ID =   TSD.set_for2st_head   inner join                
tbl_app_list_elm TsdApp with (nolock) on TsdApp.row_id =TSD.payment_status2app_elm    --and   TSD.payment_status2app_elm  <> 268435634                  
left outer join #SettledLR setlr with (nolock) on setlr.challen2challen_head =TSD.challen2challen_head             
--left outer join #UnSettledCreditCS unsetCs with (nolock) on unsetCs.UnSettledChallanRowid = CHS.row_id               
where               
      setlr.challen2challen_head is null and            
 ((CONVERT(DATE ,TSH.create_dt)  BETWEEN @FromDate AND @ToDate) )               
and CHS.chal_sale_sub_type in ( 'CS')  ---and crdcs.CreditChallanRowid is null                      
 and TsdApp.elm_ref = 'CREDIT'   
  
   go


--lgt_sp_GetSettlementNumber 268435724              
CREATE Proc [dbo].[lgt_sp_GetBillingRecieptNumber]              
@LoginBrachID int, @BillRecieptNo varchar(15) output              
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20),@tableId int;    
set @tableId=131;    
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
              
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'              
              
if(@BranchWise='0')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='SETTLED'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,CAST(@tableId as varchar(150)),@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
declare @nsrln int              
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+1              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else               
begin              
Declare @BranchCode varchar(20);Declare @Bcntr int;              
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,CAST(@tableId as varchar(150)),@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)              
Declare @Bncntr int; set @Bncntr=@Bcntr+1;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end              
set @BillRecieptNo= @InvNum              
end 
 go


  
  
  
     --lgt_sp_SelectChallenHeadForSettlement  
       
 --lgt_sp_SelectChallenHeadForSettlement 200,'%2480000012%','','','268436378',''             
 --[lgt_sp_SelectChallenHeadLRForSettlement] '2480000012','268436378'            
  --lgt_sp_SelectChallenHeadForSettlement 200,'%','','','268436378','268863594'                 
CREATE Procedure [dbo].[lgt_sp_SelectChallenHeadLRForSettlement] (                      
 @sChallenID varchar(30),                      
 @sLoginBranchRowId int               
            
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
    declare @Paymentstatus int;              
              
 select top 1 @Paymentstatus=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='CREDIT'              
 select                      
  CH.row_id as Code,CH.challen_id+'|'+ LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                 
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                
  ,COALESCE(isnull(CH.transaction_id,0),0) as transaction_id,CH.transaction_date,                  
  isnull(CHD.CSAmount,0) +isnull(CHD.CGST,0)+ISNULL(CHD.IGST,0)+isnull(CHD.SGST,0) as total_amount,(isnull(CHD.CSAmount,0) +isnull(CHD.CGST,0)+ISNULL(CHD.IGST,0)+isnull(CHD.SGST,0))-(isnull(CHD.TDS,0)+isnull(CHD.Deduction,0)) as Total_Received_Amount,CHD.

  
    
      
        
TDS,CHD.Deduction,'' as DeductionReason,                    
  isnull(L.sub_name,'') as BankName_Text,                  
  case                  
  when   l.row_id=null then -1                  
  when    l.row_id=0 then -1                  
  when   l.row_id > 0 then   l.row_id                  
  end  as BankName_Code,isnull(CHD.CGST,0) as CGST,ISNULL(CHD.IGST,0) as IGST,isnull(CHD.SGST,0) as SGST,            
  isnull(CHD.CSAmount,0) as WithoutGSTtotal_amount  ,        
  LH.lr_total_qty as LrQuantity,  
  (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = LH.row_id) as LrTotalWeight,  
  (select cust_name from TBL_BUS_CUST  with(nolock)  where LH.lr_con2bc_cust = row_id) as Consignee,  
  
   (select elm_ref from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,  
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType  
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock) inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                   
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                  
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger                    
 where                   
 CH.receiptmode2AppElm =@Paymentstatus                  
 and         
 CH.challen_id =  @sChallenID                  
               
 order by  CH.row_id                  
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;       
 go


CREATE Proc [dbo].[lgt_sp_GetChallenHeadNumber]                  
@LoginBrachID int   ,@InvNum varchar(20)   ='' output                
as                  
begin                  
Declare  @serlen varchar(20), @BranchWise varchar(20)--,@InvNum varchar(20)                  
--set @LoginBrachID=268435724                  
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                  
                  
select @BranchWise=ISNULL(ISNULL(def_value,0),0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                  
                  
if((@BranchWise)='0')                  
begin                  
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                  
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='Temposheet'                  
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)                  
begin                  
declare @max_row_id int;declare @new_row_id int;                  
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                  
set @new_row_id=@max_row_id +1;                  
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'122',@des_row_id_central,'33',0)                  
end                  
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                  
declare @nsrln int                  
set @nsrln=@serlen-LEN(@centralCode)                  
declare @Ccntr int ;set @Ccntr=@cntr+1                  
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                  
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                  
end                  
else                   
begin                  
Declare @BranchCode varchar(20);Declare @Bcntr int;                  
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;                  
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)                  
begin                  
declare @max_row_id1 int;declare @new_row_id1 int;                  
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                  
set @new_row_id1=@max_row_id1 +1;                  
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'122',@LoginBrachID,'12');                  
end                  
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                  
declare @nsrln1 int                  
set @nsrln1=@serlen-LEN(@BranchCode)                  
Declare @Bncntr int; set @Bncntr=@Bcntr+1;                  
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                  
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                  
end                  
select @InvNum as InvoiceNumber                  
end 
 go

  
          
                    
                                                            
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableFor_delivery]                            
(                               
@nTopRows int=200,                                                                              
 @sUserSearchText varchar(30),                                                                              
 @sUmbrellaSearchText varchar(30),                                                                              
 @sExcludeRowIds varchar(2000),                                                                              
 @sLoginBranchRowId varchar(15),                                                                          
 @sCustRowId varchar(15)     =''                           
                                                                      
                                                                               
)                                                                               
as                             
 --declare                                
 -- @nTopRows int=100000,                                                                              
 --@sUserSearchText varchar(30)='%',                                                                              
 --@sUmbrellaSearchText varchar(30),                                                                              
 --@sExcludeRowIds varchar(2000),                                                                              
 --@sLoginBranchRowId varchar(15)=268436139,                                                                          
 --@sCustRowId varchar(15)   =''                                                                   
            
            
if @sUserSearchText ='%' begin  set @nTopRows =10000 end          
SET NOCOUNT ON;                           
begin try                                            
                      
  declare                                      
  @nTopRows_Sniff int=@nTopRows,                                                                              
  @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                                              
  @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                                              
  @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                                              
  @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                                                          
  @sCustRowId_Sniff varchar(15)=@sCustRowId                                                        
                                          
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                                                
   declare @fromdate as datetime = '04/01/2018'                          
   --declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int                                             
   --select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'                                            
   --select top 1 @GODOWNDELIVERY= row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='GODOWN_DELIVERY'                                 
    
	--declare @GC_WEIGHT_FOR_TEMPOSHEET  int                                                                        
 --   select  @GC_WEIGHT_FOR_TEMPOSHEET = def_value from tbl_app_config_var  with(nolock)   where var_name='GC_WEIGHT_FOR_TEMPOSHEET'                                                                        
           
			
   declare @ControllingBrWiseLR  int                                                            
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                        
      --select @ControllingBrWiseLR                 
  declare @LoginBranchControlingbranch  varchar(15)                                                                 
 set @LoginBranchControlingbranch='';                            
 if @ControllingBrWiseLR ='1'                                                                
  begin                                                           
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where                           
    row_id = @sLoginBranchRowId_Sniff                                                                
                                       
  end                                                                
  else    --@ControllingBrWiseLR ='0'                                                               
   begin                   
    set @LoginBranchControlingbranch ='1'                                                                
   end                                                                
                               
       --select * from tbl_app_list_elm where  list_elm2app_list = 805306569      
       --select * from tbl_app_list where row_id= 805306569      
 declare @UNLOADED_Row_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');                
 declare @CROSSING_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');          
 declare @RETURN_ROW_ID int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');          
           
 --SELECT * FROM TBL_BUS_CUST WHERE CUST_NAME ='RAJENDRA CLOTH STORES`'          
                    
  declare @lrrowid as table (lrrowid int)                          
  --delete from @lrrowid                           
 declare @cnt as int =isnull((select count(lrrowid) from @lrrowid),0)          
  if isnull(@cnt,0) >0 begin   delete from @lrrowid  end                       
                       
      
  if @ControllingBrWiseLR =0       
  begin                           
  --insert into @lrrowid                           
                    
 select  top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                                         
  cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                 
  f.cust_name as LrConsignee,a.grand_total as GCamount  from tbl_lr_head a with (nolock)       
  inner join tbl_bus_cust f  with(nolock) on A.lr_con2bc_cust = f.row_id                             
  where --lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)                          
  a.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID)          
  --and lr_total_weight < @GC_WEIGHT_FOR_TEMPOSHEET        
  and   1 = case                
  when @sUserSearchText = '%' then 1                
  when a.lr_id like @sUserSearchText then 1                
  else 0                
  end      and a.lr_to2branch = a.lr_current_br2site                          
  and convert (Date,a.creation_dt)>=@fromdate                          
  and a.lr_current_br2site = @sLoginBranchRowId      
      
  --and  a.lr_con2bc_cust = case  when (@sCustRowId_Sniff <>'') then @sCustRowId_Sniff  end                             
             
   --and 1= case  when @LR_IrrespectiveOfDelType='1'  then 1                                           
   --    when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                                          
   --  else 0                                            
   --  end                               
                          
 end                  
                          
 ELSE                          
 BEGIN                                      
  select  top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                                         
  cast(a.creation_dt as varchar(10)) as LrCreatedDate,                
  f.cust_name as LrConsignee,a.grand_total as GCamount from tbl_lr_head A with (nolock)                          
  inner join  tbl_branch d  with(nolock) on d.row_id = A.lr_to2branch                          
  inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id             
             
  inner join tbl_bus_cust f  with(nolock) on A.lr_con2bc_cust = f.row_id          
  where--  lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)                          
  A.lr_ops_status2app_elm IN (@UNLOADED_Row_ID,@RETURN_ROW_ID,@CROSSING_ROW_ID)  
   --and lr_total_weight < @GC_WEIGHT_FOR_TEMPOSHEET 
  and   1 = case                
  when @sUserSearchText = '%' then 1      
  --when   len(@sUserSearchText) >=7 and A.lr_id = @sUserSearchText then 1  
  when     A.lr_id like @sUserSearchText then 1                
  else 0                
  end                 
  and d.rep_branch2branch=CB.rep_branch2branch                          
  --and convert (Date,lr.creation_dt)>=@fromdate                          
  and CB.rep_branch2branch = @LoginBranchControlingbranch--lr should not accpet in other controlling branch                          
  --and 1 = case when @LR_IrrespectiveOfDelType='1'  then 1                                           
  --   when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                                          
  --  else 0                                            
  --  end      
   --and  a.lr_con2bc_cust = case  when (@sCustRowId_Sniff <>'') then @sCustRowId_Sniff  end                             
      
 END                            
            
 SET NOCOUNT off;                                                                            
 goto Normal_Exit;                                                  
                                                  
 Custom_Error_Exit:                              
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                                  
                                                  
 Normal_Exit:                                                  
                                                  
 end try                                                      
 begin catch                                                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                                  
 end catch;   
  go



          
      
                
----lgt_checkDispatch_LHS_GDM 268436304,807246890,0    
--DECLARE @get VARCHAR(20);        
        
--EXEC lgt_checkDispatch_LHS_GDM        
--  268436108,807246890,        
-- @get output        
        
--SELECT @get         
    
    
CREATE Proc [dbo].[lgt_checkDispatch_LHS_GDM]     
@LoginBranch int,    
@LHSId int,    
@IsOk int output    
as    
begin    
declare @IsOkK int    
set @IsOkK=0;      
 declare @countAddLHSBranch int,@countAddLHSBranchindex int;      
     declare @aBranchRowIds table (                                
      SeqIndexNo int,                            
   row_id int primary key,                                
      linked_dt datetime2,    
   seq_no int,    
   eta datetime2,    
   eta_hours_mins varchar(250),    
   lhs_route2lhs_head int,    
   RouteAddressBranch_Code int,    
   RouteAddressBranch_Text varchar(50),    
     RouteViaBranch_Code int,    
  RouteViaBranch_Text varchar(50),    
   RouteStatus_Code int,    
   RouteStatus_Text varchar(50),    
   parked_datetime datetime2, dispatched_datetime datetime2, actual_distance_traveled float, distance float, isfinalbr int    
    
   );                             
                            
    insert into @aBranchRowIds (SeqIndexNo ,                            
   row_id ,                                
      linked_dt ,    
   seq_no ,    
   eta ,    
   eta_hours_mins ,    
   lhs_route2lhs_head ,    
   RouteAddressBranch_Code ,    
   RouteAddressBranch_Text,    
     RouteViaBranch_Code ,    
  RouteViaBranch_Text ,    
   RouteStatus_Code ,    
   RouteStatus_Text ,    
   parked_datetime , dispatched_datetime , actual_distance_traveled , distance , isfinalbr )        
    
select     
                cast(row_number() over(order by a.seq_no) as int)-1 as SeqIndexNo,    
                a.row_id, a.linked_dt, a.seq_no, a.eta, a.eta_hours_mins, a.lhs_route2lhs_head,     
                a.lhs_route_add2branch as RouteAddressBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_route_add2branch) as RouteAddressBranch_Text,    
                a.lhs_via_br_2branches as RouteViaBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_via_br_2branches) as RouteViaBranch_Text,    
                a.lhs_route_status2app_list_elm as RouteStatus_Code, (select name from tbl_app_list_elm where row_id = a.lhs_route_status2app_list_elm) as RouteStatus_Text,    
                a.parked_datetime, a.dispatched_datetime, a.actual_distance_traveled, a.distance, a.isfinalbr     
        from tbl_lhs_route_seq a    
        where a.lhs_route2lhs_head = @LHSId;    
  set @countAddLHSBranch = @@rowcount;      
  declare @seqLBranch int,@originBranch int    
  select @seqLBranch=SeqIndexNo,@originBranch=RouteAddressBranch_Code from @aBranchRowIds where RouteViaBranch_Code=@LoginBranch    
  if @seqLBranch=1    
  begin    
   set @IsOkK=1;    
  end    
  else    
  begin    
   if not exists (select top 1 row_id from @aBranchRowIds where  dispatched_datetime is not null and SeqIndexNo < @seqLBranch)    
   begin    
    set @countAddLHSBranchindex = 1;      
   end    
   else    
   begin    
   select top 1 @countAddLHSBranchindex = SeqIndexNo from @aBranchRowIds where  dispatched_datetime is not null and SeqIndexNo <@seqLBranch order by SeqIndexNo desc    
    set @countAddLHSBranchindex=@countAddLHSBranchindex+1    
   end    
   declare @isloop bit    
   set @isloop=1;  
    if exists (select top 1 row_id from @aBranchRowIds where SeqIndexNo > @countAddLHSBranchindex and dispatched_datetime is not null)   
  begin  
  set @isloop=0;    
  end  
  else  
  begin  
    
 --set @countAddLHSBranchindex = @seqLBranch;                         
     while (@countAddLHSBranchindex < @seqLBranch)                          
     begin     
        if @isloop=1     
       begin 
          declare @lastsBranchID int;    
          select top 1 @lastsBranchID=RouteViaBranch_Code from @aBranchRowIds where SeqIndexNo=@countAddLHSBranchindex    
          if exists (select top 1 row_id from @aBranchRowIds where SeqIndexNo=@countAddLHSBranchindex and dispatched_datetime is null)    
         begin    
         if not exists(select top 1 GH.row_id from TBL_LHS_DET LD with(nolock) inner join TBL_GDM_HEAD GH with(nolock) on GH.row_id=LD.lhs_gdm2gdm_head    
         where LD.lhs_det2lhs_head=@LHSId and GH.gdm_to_br2branch =@lastsBranchID)    
         begin    
          --set @isloop=1;    
          print 'ok'    
         end    
         else    
         begin    
          set @isloop=0;    
         end    
         end    
         else    
         begin    
          set @isloop=0;    
         end    
       end    
      set @countAddLHSBranchindex=@countAddLHSBranchindex+1                        
      end     
  
  end  
    
      if @isloop=0    
      begin    
      set @IsOkK=0    
      end    
      else    
      begin    
      set @IsOkK=1    
      end    
    end    
    
      
  set @IsOk=@IsOkK    
    
  end    
   go




CREATE Proc [dbo].[lgt_sp_CheckUserAdmin]  
@UserId int,  
@IsAdmin int output  
as  
begin  
set @IsAdmin=0;  
select @IsAdmin=isNull(c.def_value,0) from TBL_APP_CONFIG_VAR v, TBL_CONFIG_VAR_ACCESS_CLS c ,  
tbl_user u   
where v.row_id = c.shared_var2app_cfg_var  and v.var_name ='chargesedit'  
and u.user2access_cls =c.shared2access_cls    
and u.row_id =@UserId  
  
end
 go



          
CREATE Proc [dbo].[lgt_sp_getGDMLARData]    
(@GDMID varchar(250),    
@isExist int output,    
@DBGDMRowID int output,    
@LHSID int output,    
@LARID int output    
)    
as    
begin    
set @isExist=0    
set @DBGDMRowID=0    
set @LHSID=0    
 set @LARID=0    
select @DBGDMRowID=row_id from TBL_GDM_HEAD with(nolock) where gdm_id= @GDMID    
select top 1 @LHSID=lhs_det2lhs_head from tbl_lhs_det with(nolock) where lhs_gdm2gdm_head=@DBGDMRowID    
if exists (select top 1 row_id from TBL_LAR_HEAD with(nolock) where lar_gdm2gdm=@DBGDMRowID)    
begin    
set @isExist=1;    
select @LARID=row_id from TBL_LAR_HEAD with(nolock) where lar_gdm2gdm=@DBGDMRowID    
end    
end    

 go








CREATE Proc [dbo].[lgt_sp_CheckLrStatusBilled]    
@LrJson varchar(max),    
@IsValid int output,        
@InvalidLrs varchar(500) output      
as    
begin    
set @IsValid=1;    
set @InvalidLrs='';    
 declare @BILL_CLOSED_Row_ID int  
 select @BILL_CLOSED_Row_ID =dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','BILL_CLOSED')  
     
  
if exists (select top 1 row_id from TBL_LR_HEAD with(nolock) where row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@LrJson,',')) AND lr_ops_status2app_elm=@BILL_CLOSED_Row_ID)    
begin    
set @IsValid=0;    
    
select  @InvalidLrs=COALESCE(@InvalidLrs + ', ', '') + LH.lr_id from                               
     TBL_LR_HEAD LH with(nolock) where row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@LrJson,',')) AND lr_ops_status2app_elm=@BILL_CLOSED_Row_ID    
    
end    
end
 go


--lgt_sp_get_Gdm_Details 971569994        
CREATE Proc [dbo].[lgt_sp_get_Gdm_Details]        
@GDM_ROW_ID int        
as        
begin        
select GD.row_id as GDMDt_rowId,LH.lr_id,LD.row_id as LD_rowId,GD.lr_itm_qty as item_qty,LD.item_act_wt,ld.item_charged_wt,LD.invoice_no,LD.lr_pkg_type2app_elm as PackageType_Code,b.name as PackageType_Text ,        
LD.lr_items2app_elm as Item_Code,a.name as Item_Text ,GH.reporting_date,GH.create_date       
from TBL_GDM_DETAILS GD        
inner join TBL_GDM_HEAD  GH on Gd.gdm_det2gdm_head=GH.row_id    
inner join TBL_LR_HEAD LH on Gd.lr_dispatched2lr_head=LH.row_id        
inner join TBL_LR_DETAILS LD on LH.row_id=LD.lr_details2lr_head and GD.gdm_ref2lr_details=LD.row_id       
inner join TBL_APP_LIST_ELM a on a.row_id=Ld.lr_items2app_elm        
inner join TBL_APP_LIST_ELM b on b.row_id=Ld.lr_pkg_type2app_elm        
where gdm_det2gdm_head=@GDM_ROW_ID        
end 


 go


CREATE Proc [dbo].[lgt_sp_CheckHoBranch]      
@LoginBranchId int,      
@BiilingStateId int output,      
@BiilingStateName varchar(200) output      
as      
begin      
declare @HoBranchId int,@BSID int,@statname varchar(200);      
set @statname='';    
select @HoBranchId=def_value from TBL_APP_CONFIG_VAR with(nolock) WHERE var_name like '%Ho_Branch_row_id'      
if @HoBranchId=@LoginBranchId      
begin      
set @BSID=0;      
end      
else      
begin      
select @BSID=ISNULL(a.address2state,0) from TBL_BRANCH b with(nolock) inner join TBL_ADDRESS a with(nolock) on b.br_primary_add2address=a.row_id      
where b.row_id=@LoginBranchId      
      
end      
 if  @BSID <> 0    
 begin    
 select @statname=state_name from TBL_STATE with(nolock) where row_id=@BSID    
 end    
set @BiilingStateId=@BSID      
set @BiilingStateName=@statname     
      
end
 go



          
      
                
CREATE Proc [dbo].[lgt_CheckLHSGDMClosed]    
(@LoginBranchID int,@LHSID int ,@IsOk int output)    
as begin    
set @IsOk=0;    
Declare @GDM_OPS_STATUS_CLOSED int;     
select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list        
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'      
    
Declare @LHS_STATUS_PARKED int;        
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'        
    
if not exists( select top 1 GH.gdm_id from TBL_LHS_HEAD LH inner join TBL_LHS_DET LD on LH.row_id=LD.lhs_det2lhs_head    
inner join TBL_GDM_HEAD GH on GH.row_id=LD.lhs_gdm2gdm_head    
where LH.row_id=@LHSID and GH.gdm_to_br2branch=@LoginBranchID    
and GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED)    
begin    
set @IsOk=1;    
end    
    
end

 go


  
CREATE Procedure [dbo].[lgt_sp_SelectCreditInvoicePartyList] (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000),                  
 @sLoginBranchRowId int                  
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @tStatus int;                
    
         
select top(@nTopRows) a.cust_name as Text,a.row_id as Code from tbl_bus_cust a  with(nolock) inner join tbl_app_list_elm d with(nolock)  on  a.bc_type2app_elm = d.row_id  where  1 = (CASE    
 when isnull(billing_station2branch,0)=1 then 1    
           when billing_station2branch = @sLoginBranchRowId then 1    
            else 0    
          end )   
    and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')    
      and   1 = case                  
     when @sUserSearchText = '%' then 1                  
     when a.cust_name like @sUserSearchText then 1        
   when a.row_id like @sUserSearchText then 1        
     else 0                  
    end            
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;       
 go



CREATE Procedure [dbo].[lgt_sp_migrateBranchToNewGdmIdScheme](
	@nLoginBranchRowId int
)	
as
begin try
	declare @nGdmCurrentCounter int = 0, @sErrorMsg varchar(5000) = '';
	
	if not exists (select 1 from s_gdm_num_scheme where branch_row_id = @nLoginBranchRowId) begin
		if exists (
				select 1 from tbl_num_sch_forgdm 
				where des_row_id = @nLoginBranchRowId 
				and rel_nm = 'gdm_from_br2branch'
				and   src_tbl_id = 42
				and   des_tbl_id = 12			
			) begin
			begin transaction;

			select @nGdmCurrentCounter = cntr
			from tbl_num_sch_forgdm with (updlock) 		
			where des_row_id = @nLoginBranchRowId
			and   rel_nm = 'gdm_from_br2branch'
			and   src_tbl_id = 42
			and   des_tbl_id = 12;

			insert into s_gdm_num_scheme
				(branch_row_id, gdm_counter)
			values
				(@nLoginBranchRowId,@nGdmCurrentCounter);

			commit transaction;
		end;	
	end;
end try
begin catch
	set @sErrorMsg = concat('SQL error in lgt_sp_migrateBranchToNewGdmIdScheme : ', ERROR_MESSAGE());
	if @@trancount > 0 rollback transaction;
	throw 50001, @sErrorMsg, 1;
end catch; 

 go


CREATE Procedure [dbo].[lgt_sp_SelectCreditInvoiceBillingStateList]     
(    
    @nTopRows INT,    
    @sUserSearchText VARCHAR(30),    
    @sUmbrellaSearchText VARCHAR(30),    
    @sExcludeRowIds VARCHAR(2000),    
    @sLoginBranchRowId INT    
)                      
AS                          
BEGIN TRY    
    DECLARE @sErrMsg AS NVARCHAR(1000),     
            @nErrServ AS SMALLINT,     
            @nErrState AS SMALLINT,     
            @sCustomErrMsg VARCHAR(255) = '';                      
    DECLARE @tStatus INT;    
    
    
SELECT TOP (@nTopRows) state_name AS Text, row_id AS Code  FROM TBL_STATE WITH (NOLOCK)     
where   state_name like @sUserSearchText    
 order by state_name;      
goto Normal_Exit;             
    
Custom_Error_Exit:                      
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                      
    
Normal_Exit:                      
                      
END TRY                          
BEGIN CATCH                           
    SELECT @sErrMsg = ERROR_MESSAGE(),     
           @nErrServ = ERROR_SEVERITY(),     
           @nErrState = ERROR_STATE();                      
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;                      
END CATCH;     
 go

  
CREATE Proc [dbo].[lgt_sp_GetCashSeriesNumber]              
@LoginBrachID int              
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)              
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
              
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'              
              
if(@BranchWise='0')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'133',@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
declare @nsrln int              
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+1              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else               
begin              
Declare @BranchCode varchar(5);Declare @Bcntr int;              
select top 1 @BranchCode=substring(branch_id,1,5) from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'133',@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)              
Declare @Bncntr int; set @Bncntr=@Bcntr+1;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end              
select @InvNum as InvoiceNumber              
end   
 go




  
CREATE Proc [dbo].[lgt_sp_RevertCreditInvoiceEntity]       
(@ChHDID int,@LoginBranchID int)  
as  
begin  
  
Declare @f_obj_id int,@f_row_id int  
set @f_obj_id=1001;                                  
set @f_row_id =@ChHDID;    
Declare @Debit_RowID int,@Credit_RowID int,@AGAINSTREFERENCE int,@series_id varchar(150);     
 declare @vmaster_row_id  as [int] ,@reference_row_id int,@vch_doc_type2app_elm INT,@vmaster2vouchertype int   
declare @vdetails_row_id int, @siteid int   ;  
set @siteid =1       
--set @Debit_RowID=268435687; set @Credit_RowID=268435634;            
EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output              
EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output    
EXEC [Usp_Getapp_list_elm] 'AGAINSTREFERENCE', 'REFERNCE_TYPE' ,@AGAINSTREFERENCE output     
  
select @vmaster2vouchertype=row_id from TBL_VOUCHERTYPE  where vt_name ='Credit Note'  
  
if exists (SELECT TOP 1 row_id FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id)  
BEGIN  
declare @oldVmasterId int,  
@vch_date datetime2,@vch_remarks varchar(max),@create_date datetime2,@doc_num varchar(100),@vmaster2branch int,@vmaster2busdept int,@vch_createdfor2bus_acc int,@vch_createdby2user int,  
@vch_belongs2fin_year int,@vch_status2app_elm int,@is_edit int, @APIEntry int  
SELECT TOP 1 @oldVmasterId=row_id,@vch_date=vch_date,@vch_remarks=vch_remarks,@create_date=create_date,@doc_num=doc_num,@vch_createdfor2bus_acc=vch_createdfor2bus_acc,  
@vch_doc_type2app_elm=vch_doc_type2app_elm,@vmaster2branch=vmaster2branch,@vmaster2busdept=vmaster2busdept,@vch_createdby2user=vch_createdby2user,  
@vch_belongs2fin_year=vch_belongs2fin_year,@vch_status2app_elm=vch_status2app_elm,@is_edit=is_edit,@APIEntry=APIEntry  
FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id  
     DECLARE @getSeriesId VARCHAR(20);                      
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output                      
  set @series_id=@getSeriesId      
  --SQL Script to generate VMaster Row Id                                  
 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                 
     update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                           
     select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)    
  
   insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,  
   vch_doc_type2app_elm,  is_edit,_f_row_id,_f_obj_id,APIEntry)    
 values(@vmaster_row_id,@vch_date,@vch_remarks,@create_date,@doc_num,@vmaster2vouchertype,@vmaster2branch,@vmaster2busdept,@vch_createdfor2bus_acc,@vch_createdby2user,@vch_belongs2fin_year,@vch_status2app_elm,  
 @series_id,@vch_doc_type2app_elm,@is_edit,@f_row_id,@f_obj_id,@APIEntry)  
 --select @vmaster_row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,@getSeriesId,  
 --@vch_doc_type2app_elm,is_edit,_f_row_id,_f_obj_id,APIEntry FROM TBL_VMASTER with(nolock) WHERE _f_row_id=@f_row_id AND _f_obj_id=@f_obj_id  
  
 if exists (SELECT TOP 1 row_id FROM TBL_VOUCHER_DETAIL with(nolock) WHERE voucherdetail2vmaster=@oldVmasterId)  
 begin  
   declare @nchrgCounts int = 0, @nchrgIndex int = 0                                  
                               
    declare @aChrgeRowIds table (                                      
    chrg_index int,                                  
    row_id int primary key,  
    amount float,voucherdetail2vmaster int  
    ,voucherdetail2ledgers int,vch_amt_type2app_elm int,narration varchar(500)          
    );        
      
    insert into @aChrgeRowIds (chrg_index,row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers ,vch_amt_type2app_elm ,narration)                                    
    select row_number() over(order by ccS.row_id asc) as row_num,ccS.row_id,ccS.amount,ccS.voucherdetail2vmaster,ccS.voucherdetail2ledgers ,ccS.vch_amt_type2app_elm ,ccS.narration                                    
  from TBL_VOUCHER_DETAIL  ccS with(nolock)                                  
                              
 where ccS.voucherdetail2vmaster=@oldVmasterId                                  
   set @nchrgCounts = @@rowcount;                                    
    set @nchrgIndex = 1;                                  
      while (@nchrgIndex <= @nchrgCounts)                                   
    begin   
    declare @row_id int ,@amount float,@voucherdetail2vmaster int,@voucherdetail2ledgers int ,@vch_amt_type2app_elm int ,@narration varchar(500)  
     select @row_id=row_id,@amount= amount,@voucherdetail2vmaster =voucherdetail2vmaster,@voucherdetail2ledgers =voucherdetail2ledgers ,  
  @vch_amt_type2app_elm =vch_amt_type2app_elm ,@narration=narration from  @aChrgeRowIds where chrg_index=@nchrgIndex  
  if @vch_amt_type2app_elm=@Debit_RowID  
  begin  
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                      
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)    
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)  
   values(@vdetails_row_id,@amount,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')  
  
  
  if exists(Select top 1 ref_vch_no2voucherdetail FROM [TBL_REFERENCE ] with(nolock) where  amt_type2app_elm=@Debit_RowID and ref_vch_no2voucherdetail=@row_id)  
  begin  
        select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                                                 
    update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                          
    select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)      
  
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                            
    values (@reference_row_id,@doc_num,@amount,@vdetails_row_id,@vmaster2branch,@AGAINSTREFERENCE,@Debit_RowID,@vch_date)   
  end  
  
  
  
  
  end  
  else if @vch_amt_type2app_elm=@Credit_RowID  
  begin  
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                      
     select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)    
  
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)  
   values(@vdetails_row_id,@amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')  
  
    
  
 end  
  set @nchrgIndex=@nchrgIndex+1;   
    end  
  
 end  
  
    
END  
  
update LH set LH.lr_ops_status2app_elm=SD.last_lr_ops_status2app_elm         
 from TBL_CHALLEN_DETAILS_SALES SD        inner join  tbl_lr_head LH on LH.row_id=SD.chal_for2challr_head       
 where SD.chal_for2chal_head=@ChHDID   
  
declare @Revert int        
select @Revert=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_BILLING_STATUS' and elm_ref = 'REVERT'        
update tbl_challen_head_Sales set chal_status = @Revert where row_id= @ChHDID        
end  
  
   go

  
  
CREATE Procedure [dbo].[lgt_sp_getGdmEntityGraph_t](  
 @nEntityRowId int  
)   
as  
begin  
 select    
  a.row_id, a.gdm_id,   
  entry_date, cast(a.reporting_date as varchar(10)) as reporting_date, cast(a.create_date as varchar(10))as create_date,  
  a.load_type2app_list_elm as GdmType_Code,(select name from tbl_app_list_elm with(nolock) where a.load_type2app_list_elm = row_id) as GdmType_Text,    
  a.gdm_vm_type2app_elm as VmType_Code,(select name from tbl_app_list_elm with(nolock) where a.gdm_vm_type2app_elm = row_id) as VmType_Text,  
  a.gdm_status2app_elm as GdmStatus_Code,(select name from tbl_app_list_elm with(nolock) where a.gdm_status2app_elm = row_id) as GdmStatus_Text,  
  a.gdm_state2app_elm as GdmState_Code,(select name from tbl_app_list_elm with(nolock) where a.gdm_state2app_elm = row_id) as GdmState_Text,  
  a.gdm_create2branch as CreatedByBranch_Code,(select branch_name from tbl_branch with(nolock) where a.gdm_create2branch = row_id) as CreatedByBranch_Text,  
  a.gdm_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc with(nolock) where a.gdm_created2bus_acc = row_id) as CreatedForAccount_Text,  
  a.gdm_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept with(nolock) where a.gdm_created2bus_dept = row_id) as CreatedByDept_Text,  
  a.gdm_from_br2branch as FromBranch_Code,(select branch_name from tbl_branch with(nolock) where a.gdm_from_br2branch = row_id) as FromBranch_Text,    
  a.gdm_to_br2branch as ToBranch_Code,(select branch_name from tbl_branch with(nolock) where a.gdm_to_br2branch = row_id) as ToBranch_Text,  
  a.loader2contact as Loader_Code,(select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.loader2contact = row_id) as Loader_Text,    
  a.gdm_loader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where a.gdm_loader2bus_cust = row_id) as Supervisor_Text,  
  a.gdm_city2city as ToCity_Code,(select city_name from tbl_city with(nolock) where a.gdm_city2city = row_id) as ToCity_Text,      
  --a.vehile_no, a.veh_cell_no, a.driver_name,  
  a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master with(nolock) where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,  
  a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type with(nolock) where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,  
  a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm with(nolock) where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,    
  a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust with(nolock) where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,      
  a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,  
  a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user with(nolock) where a.gdm_create2user = row_id) as CreatedByUser_Text,  
  --(select case when elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS') then 1 else 0 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify  
  (select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm with(nolock) where row_id = a.gdm_status2app_elm) as IsDisableModify  
 from tbl_gdm_head a  with(nolock)
 where row_id = @nEntityRowId;  
   
 /*   
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object   
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.  
 */  
 select cast(row_number() over (order by a.row_id) as int) as row_id, @nEntityRowId as gdm_det2gdm_head,   
  a.row_id as DispatchedLr_Code, a.lr_id as DispatchedLr_Text,  
  a.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm with(nolock) where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
  format(a.creation_dt, 'dd-MM-yyyy') as LrDate, a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount, a.lr_total_qty  as LrQuantity, a.lr_total_weight as LrWeight,  
  (select sum(item_charged_wt) from tbl_lr_details with(nolock) where lr_details2lr_head = a.row_id) as LrChargedWeight,  
  (select sum(item_act_wt) from tbl_lr_details with(nolock) where lr_details2lr_head = a.row_id) as LrActualWeight,    
  (select cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as LrConsignor,  
  (select cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as LrConsignee,  
  (select name from tbl_area with(nolock) where a.lr_del_area2area = row_id) as LrDeliveryArea,  
  (select branch_name from tbl_branch with(nolock) where a.lr_to2branch = row_id) as LrToBranch,  
  (select name from tbl_app_list_elm with(nolock) where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,  
  cast(0 as float) as LrOrginalQuantity, 0 as DirectDelivery  
 from tbl_lr_head a with(nolock), (   
  select distinct lr_dispatched2lr_head as lr_row_id  
  from tbl_gdm_details  with(nolock)
  where gdm_det2gdm_head = @nEntityRowId  
 ) b  
 where a.row_id = b.lr_row_id;  
end;  
  
   go




CREATE Proc [dbo].[lgt_sp_getGST]        
as        
begin        
select cgst_reg as CGST,sgst_reg as SGST,igst_reg as IGST,ugst_reg as UGST,* from TBL_GST_TAX_DTLS with(nolock)        
end   
  
   
   go
                
                  
CREATE Procedure [dbo].[lgt_sp_generateBranchNumScheme](                        
 @Branch_rowid int                        
)                         
as                        
begin
		declare @NewBr int  
		set @NewBr =0  
		select @NewBr =   branch_row_id  from s_gdm_num_scheme WITH (NOLOCK) where branch_row_id =@Branch_rowid  
		if @NewBr = 0     
		begin  
		insert into s_gdm_num_scheme values ( @Branch_rowid ,1 )  
		end  
  
		set @NewBr =0  
		select @NewBr =   branch_row_id  from s_lhs_num_scheme WITH (NOLOCK) where branch_row_id =@Branch_rowid  
		if @NewBr = 0     
		begin  
		insert into s_lhs_num_scheme values ( @Branch_rowid ,1 )  
		end  
 END
  

  go
      
CREATE Proc [dbo].[lgt_sp_GetCreditInvoiceNumber]              
@LoginBrachID int , @CashInvoiceNumber varchar(15) output               
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)              
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
              
  
  
select top 1 @BranchWise=ISNULL(InvoiceNumberSchema,3) from TBL_BUS_ACC with(nolock)   
           
if(@BranchWise='1')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CREDITINVOICE'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'1001',@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
declare @nsrln int              
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+1              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else if(@BranchWise='2')                 
begin              
Declare @BranchCode varchar(20);Declare @Bcntr int;              
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'1001',@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)              
Declare @Bncntr int; set @Bncntr=@Bcntr+1;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end         
  
else if(@BranchWise='3')                 
begin              
    
  
Declare @StateCode varchar(20);Declare @Scntr int,@StRwID int;              
select top 1 @StateCode=State_code,@StRwID=S.row_id from TBL_BRANCH b with(nolock)  
inner join TBL_ADDRESS ad on ad.row_id=b.br_primary_add2address  
inner join TBL_STATE S on s.row_id=ad.address2state  
where b.row_id=@LoginBrachID;     
           
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9)              
begin              
declare @max_row_id2 int;declare @new_row_id2 int;              
select top 1 @max_row_id2=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id2=@max_row_id2 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id2,'1001',@StRwID,'9');              
end              
SELECT @Scntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9              
declare @nsrln2 int              
set @nsrln2=@serlen-LEN(@StateCode)              
Declare @Sncntr int; set @Sncntr=@Scntr+1;              
set @InvNum=@StateCode+REPLICATE('0', @nsrln2 - LEN(@Sncntr)) + CAST(@Sncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Sncntr WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9     
             
end     
set @CashInvoiceNumber= @InvNum          
end       
 go


CREATE Procedure [dbo].[lgt_sp_getGstCalculationData](
	@nVendorRowId int,
	@nFromBranchRowId int,
	@nToBranchRowId int
)	
as
begin
	declare @nPurchaseStateGstCompare int = (	
			select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'PURCHASE_GST_STATE_COMPARE'
		);
		
	declare @nVendorState int = 0, @nFromBranchState int = 0, @nToBranchState int = 0, @nAppVarBillingState int = 0;
	declare @nTypeOfGstTax int = 0;
	
	set @nVendorState = (
		select address.address2state
		from tbl_bus_cust bus_cust, tbl_address address
		where bus_cust.bc2primary_addr = address.row_id
		and   bus_cust.row_id = @nVendorRowId
	);
	set @nVendorState = isnull(@nFromBranchState,-1);
	
	set @nFromBranchState = (
		select address.address2state
		from tbl_branch from_branch, tbl_address address
		where from_branch.br_primary_add2address = address.row_id
		and   from_branch.row_id = @nFromBranchRowId
	);
	set @nFromBranchState = isnull(@nFromBranchState,-1);
	
	set @nToBranchState = (
		select address.address2state
		from tbl_branch to_branch, tbl_address address
		where to_branch.br_primary_add2address = address.row_id
		and   to_branch.row_id = @nToBranchRowId
	);	
	set @nToBranchState = isnull(@nToBranchState,-1);	
	
	set @nAppVarBillingState = (	
			select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'JWF-BUS-ACC-STATE'
		);	
	set @nAppVarBillingState = isnull(@nAppVarBillingState, -1);
	
	if (@nPurchaseStateGstCompare = 1) 
		select @nTypeOfGstTax = case when @nFromBranchState = @nToBranchState then 1 else 2 end;

	if (@nPurchaseStateGstCompare = 2) 
		select @nTypeOfGstTax = case when @nVendorState = @nFromBranchState then 1 else 2 end;

	if (@nPurchaseStateGstCompare = 3) 
		select @nTypeOfGstTax = case when @nVendorState = @nAppVarBillingState then 1 else 2 end;
	
	select top 1
		row_id, cgst_reg, igst_reg, ugst_reg, sgst_reg, effective_date, active, @nTypeOfGstTax as type_of_gst_tax 
	from tbl_gst_tax_dtls
	where active = 1;
end;

  go


  
 
CREATE Procedure [dbo].[lgt_sp_getCreditInvoiceList]                          
 @nLoginBranch int,                          
 @sUmbrellaSearchText varchar(30),                          
 @lIsShowOpenCreditInvoiceList bit                           
as                          
begin       
Declare @CREDITINVOICE int       
 select @CREDITINVOICE=row_id from tbl_app_list_elm where elm_ref='CREDITINVOICE'      
 select top 1000                          
  a.row_id as RowId, a.challen_id as InvoiceNo, format(a.create_dt, 'dd/MM/yyyy') as CreateDate,                          
                
  case                       
  when a.chal_for2bus_cust is not null then (select cust_name from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)                      
  else ''                      
  End as CustomerName,                          
  c.name as Status ,  
  c.elm_ref as StatusRef    
      
 from TBL_CHALLEN_HEAD_SALES a with(nolock) --, TBL_BUS_CUST c                        
          
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id           
 where                        
 --and   a.chal_for2bus_cust = c.row_id                          
   a.chal_createdby2branch = @nLoginBranch       
   and a.chal_type2app_elm=@CREDITINVOICE      
 --and   1 = case                           
 --  when (@lIsShowOpenCashMemoList > 0) and (c.elm_ref <> 'GDM_STATUS_CLOSED') then 1                          
 --  when (@lIsShowOpenCashMemoList < 1) and (c.elm_ref = 'GDM_STATUS_CLOSED') then 1                          
 --  else 0                          
 -- end                          
 and  1 = case                          
   when @sUmbrellaSearchText ='%' then 1                          
   when a.challen_id like @sUmbrellaSearchText then 1                          
                           
   else 0                          
  end                             
 -- and _f_row_id is null and _f_obj_id is null                  
 order by a.challen_id desc;                  
                 
end; 
 go


CREATE Procedure [dbo].[lgt_sp_SelectCommonOtherVendor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, c.name as Account
	from tbl_bus_cust a, tbl_app_list_elm b, tbl_bus_acc c
	where a.bc_type2app_elm = b.row_id
	and   a.cust_belongs2bus_ac = c.row_id
	and   b.elm_ref = 'OTHER_VENDOR'
	and   a.cust_name like @sUserSearchText
	order by a.cust_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
 go



CREATE Proc [dbo].[lgt_sp_getChargesListForCreditInvoice]                
as                
begin            
declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)            
select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BILLING_BP';            
            
            
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as ChargeType_Code,               
@ChrgeTypeBPText as ChargeType_Text,cast(0 as float) as chrg_value             
from TBL_CHRG_TMPL_DET a                 
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head                
where tml_id ='LRCS'                
End       
 go


CREATE Procedure [dbo].[lgt_sp_getControllingReportingBranches](
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sContext varchar(3),
	@sLoginBranchRowId varchar(15),
	@sControllingBranchRowId varchar(15)	
)   
as
begin
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
			@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'); 
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int), @nControllingBranchRowId int = cast(@sControllingBranchRowId as int);
   
   -- Called combo framework from GDM page controlling to Branch Combo control
   if (upper(@sContext) = 'RWF') begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   b.row_id = @nControllingBranchTypeRowId
		order by a.branch_name;   
   -- Called from GDM page ASAP combo select controlling branch this SP gets called to get child branches
   end else begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   a.rep_branch2branch = @nControllingBranchRowId
		order by a.branch_name;
   end;             
end;

 go



CREATE Proc [dbo].[lgt_sp_DeleteCreditInvoice]                          
@nEntityRowId int,@CancelNote varchar(50)                    
as                          
begin                          
Declare @Retval int,@f_obj_id int        
set @f_obj_id=1001        
set @Retval=0                        
if exists (select top 1 row_id from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId)                      
begin          
if exists (select top 1 row_id from TBL_CHALLEN_DETAILS_SALES   where chal_for2chal_head=@nEntityRowId)                      
begin         
    
 update LH set LH.lr_ops_status2app_elm=CDS.last_lr_ops_status2app_elm              
 FROM TBL_CHALLEN_DETAILS_SALES CDS            
 inner join tbl_lr_head LH on LH.row_id= CDS.chal_for2challr_head            
 WHERE CDS.chal_for2chal_head IN  (@nEntityRowId)       
   
IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_DETAILS_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_DETAILS_SALES_LOG select * from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId   
END  
    
delete from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId         
end     
  
IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_HEAD_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_HEAD_SALES_LOG select * from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId   
  
END  
  
if exists (select top 1 row_id from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId)                      
begin    
  
IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_CHARGES_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_CHARGES_SALES_LOG select * from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId   
  
END  
  
delete from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId        
end        
if exists(select top 1 row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id)                          
begin           
declare @vmaster_row_id int        
select @vmaster_row_id=row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id                          
                       
if exists(select top 1 row_id from TBL_VOUCHER_DETAIL  where voucherdetail2vmaster=@vmaster_row_id)                             
begin                            
delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id                                    
end    
declare @challen_id varchar(500)  
select top 1 @challen_id=challen_id from tbl_challen_head_Sales with(nolock) where row_id=@nEntityRowId  
if exists(select top 1 row_id from [TBL_REFERENCE ]  where referenceid=@challen_id)                             
begin                            
delete from [TBL_REFERENCE ] where referenceid=@challen_id                                    
end    
  
delete from  TBL_VMASTER  where row_id= @vmaster_row_id            
end          
declare @CANCELLED int        
select @CANCELLED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_BILLING_STATUS' and elm_ref = 'CANCEL_BILL'        
update tbl_challen_head_Sales set chal_status = @CANCELLED,reserv2=@CancelNote where row_id= @nEntityRowId        
        
set @Retval=1        
end                          
                         
                         
end       
    
     go


CREATE Procedure [dbo].[lgt_sp_updateVehicleStatus](
   @sContext varchar(5),
   @nGdmRowId int,
   @nLhsRowId int
)   
as
begin
   declare @nVehicleStatusRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','VEH_IN_TRANSIT_DSBOARD');
   declare @nCurrentBranchRowId int = 0, @dTransitionDate datetime2 = null, @sTransitionStatus varchar(50) ='';  
   declare @nVehicleRowId int = 0;
   
   -- Called from GDM post save only for new GDM
   if (upper(@sContext) = 'GDM') begin
      select 
         @nCurrentBranchRowId = gdm_create2branch, @dTransitionDate = create_date, @nVehicleRowId = gdm_vehicle2vehicle,
         @sTransitionStatus = (select name from tbl_app_list_elm where row_id = @nVehicleStatusRowId)
      from tbl_gdm_head 
      where row_id = @nGdmRowId;
      
      /* To be confirmed - where veh_status2app_list_elm = 'ReadyForLoading' or veh_status2app_list_elm <> 'VEH_IN_TRANSIT_DSBOARD' */
      update tbl_vehicle_master 
      set 
        vehicle2branch = @nCurrentBranchRowId, 
        transitstatusdate = @dTransitionDate, 
        transitstatus = @sTransitionStatus, 
        veh_status2app_list_elm = @nVehicleStatusRowId 
      where row_id = @nVehicleRowId;      
   
   -- Called from LHS post save only for new LHS
   end else begin
      /* To be confirmed - a) Except 'row_id2lhs_head' no other field updateed from LHS b) where row_id2lhs_head <> @nLhsRowId */
      select 
         @nCurrentBranchRowId = lhs_curr_br2branch, @dTransitionDate = create_dt,
         @sTransitionStatus = (select name from tbl_app_list_elm where row_id = @nVehicleStatusRowId),
         @nVehicleRowId = veh_no2vehicle_master
      from tbl_lhs_head 
      where row_id = @nLhsRowId;
      
      update tbl_vehicle_master 
      set row_id2lhs_head = @nLhsRowId
      where row_id = @nVehicleRowId;      
   end;             
end;

 go





CREATE Proc [dbo].[lgt_sp_CheckHoBranchForGenerateBill]      
@LoginBranchId int,      
@BiilingStateId int output,      
@BiilingStateName varchar(200) output      
as      
begin      
declare @HoBranchId int,@BSID int,@statname varchar(200);      
set @statname='';    
select @BSID=ISNULL(a.address2state,0) from TBL_BRANCH b with(nolock) inner join TBL_ADDRESS a with(nolock) on b.br_primary_add2address=a.row_id      
where b.row_id=@LoginBranchId         
 if  @BSID <> 0    
 begin    
 select @statname=state_name from TBL_STATE with(nolock) where row_id=@BSID    
 end    
set @BiilingStateId=@BSID      
set @BiilingStateName=@statname     
      
end
 go







CREATE Procedure [dbo].[lgt_sp_SelectPendingForBillPartyList] (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000),                  
 @sLoginBranchRowId int                  
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @tStatus int;                
    
         
select top(@nTopRows) a.cust_name as Text,a.row_id as Code from tbl_bus_cust a with(nolock) inner join tbl_app_list_elm d with(nolock)  on  a.bc_type2app_elm = d.row_id        
where  1 = (CASE    
 when isnull(billing_station2branch,0)=1 then 1    
           when billing_station2branch = @sLoginBranchRowId then 1    
            else 0    
          end )   
      
     and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')    
      and   1 = case                  
     when @sUserSearchText = '%' then 1                  
     when a.cust_name like @sUserSearchText then 1        
   when a.row_id like @sUserSearchText then 1        
     else 0                  
    end                        
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;       
 go

CREATE Proc [dbo].[lgt_getLR_data] 
@sAddedGCRowIds int-- =812421947                 
as    
 
 begin
	select isnull(lr_chrg2chrg_tmpl ,0) lr_chrg2chrg_tmpl from tbl_lr_head where row_id = @sAddedGCRowIds
 end
  go



CREATE Proc [dbo].[lgt_sp_getChargesListPendingForBilling]   
@lr_row_id int  
as                
begin      
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;               
   select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'            
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'           
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'          
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'   
declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)            
select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BOOKING_BP';            
  
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as ChargeType_Code,               
@ChrgeTypeBPText as ChargeType_Text,cast( isnull(LC.amount,0) as float) as chrg_value             
from TBL_CHRG_TMPL_DET a                 
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head     
left outer join TBL_LR_CHARGES lc on c.row_id=LC.lr_chrg_hd2chrg_hd   
where tml_id ='LR' and  
lr_chrg_hd2chrg_hd not in                   
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   
  
and LC.lr_chrg_item2lr_head =@lr_row_id    
 union all           
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as ChargeType_Code,               
@ChrgeTypeBPText as Charge_TypeText,cast(0 as float) as chrg_value             
from TBL_CHRG_TMPL_DET a                 
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head                
where tml_id ='LR'       
and c.row_id not in                   
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   
and c.row_id not in(select lr_chrg_hd2chrg_hd from TBL_LR_CHARGES with(nolock) WHERE lr_chrg_item2lr_head=@lr_row_id)  
End       
 go

    --SELECT * FROM ddddddd     
 --delete from ddddddd  
CREATE Proc [dbo].[lgt_sp_GetSeriesNumber]   --    268436502,''             
@LoginBrachID int , @SeriesNumber varchar(15) output                     
as                      
begin   
  
--create table  ddddddd (Loginbr int,SeriesNumber varchar(30))  
--insert into  ddddddd select  @LoginBrachID as Loginbr,1 as sss   
  
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)                      
--set @LoginBrachID=268435724                      
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                      
                      
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                      
                      
if(@BranchWise='0')                      
begin                      
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                      
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'                      
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)                      
begin                      
declare @max_row_id int;declare @new_row_id int;                      
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                      
set @new_row_id=@max_row_id +1;                      
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'133',@des_row_id_central,'33',0)                      
end                      
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                      
declare @nsrln int                      
set @nsrln=@serlen-LEN(@centralCode)                      
declare @Ccntr int ;set @Ccntr=@cntr+1                      
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                      
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 133 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                      
end                      
else                       
begin                      
Declare @BranchCode varchar(20);Declare @Bcntr int;                      
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;                      
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)                      
begin                      
declare @max_row_id1 int;declare @new_row_id1 int;                      
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                      
set @new_row_id1=@max_row_id1 +1;                      
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'133',@LoginBrachID,'12');                      
end                      
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                      
declare @nsrln1 int                      
set @nsrln1=@serlen-LEN(@BranchCode)                      
Declare @Bncntr int; set @Bncntr=@Bcntr+1;                      
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                      
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 133 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                      
end                      
set @SeriesNumber= @InvNum    
--select @SeriesNumber  
end 
 go
 
  
CREATE Procedure [dbo].[lgt_sp_SelectSubmissionSentViaList]   
(  
    @nTopRows INT,  
    @sUserSearchText VARCHAR(30),  
    @sUmbrellaSearchText VARCHAR(30),  
    @sExcludeRowIds VARCHAR(2000),  
    @sLoginBranchRowId INT  
)                    
AS                        
BEGIN TRY  
    DECLARE @sErrMsg AS NVARCHAR(1000),   
            @nErrServ AS SMALLINT,   
            @nErrState AS SMALLINT,   
            @sCustomErrMsg VARCHAR(255) = '';                    
    DECLARE @tStatus INT;  
  
  
SELECT TOP (@nTopRows) b.row_id as Code, b.name as Text, b.elm_ref as Elm_Ref_Text FROM tbl_app_list a with(nolock) JOIN tbl_app_list_elm b with(nolock) ON b.list_elm2app_list = a.row_id  
 WHERE a.list_ref = 'BILL_SENT_THROUGH'  
and b.name like @sUserSearchText                      
goto Normal_Exit;           
  
Custom_Error_Exit:                    
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    
  
Normal_Exit:                    
                    
END TRY                        
BEGIN CATCH                         
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();                    
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;                    
END CATCH;   
 go

CREATE Procedure [dbo].[lgt_sp_SelectProject] (                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000)               
 ,@sLoginBranchRowId int   =0             
)                    
as                        
begin try    
--select * from TBL_city
                 
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
   
 select top (@nTopRows)                    
  row_id as Code, name as Text   from tbl_project       
  where       
   
     name like @sUserSearchText          
  order by name        
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch; 

--exec lgt_sp_SelectProject
-- @nTopRows =100,                    
-- @sUserSearchText ='%',                    
-- @sUmbrellaSearchText ='%',                    
-- @sExcludeRowIds =0              
-- ,@sLoginBranchRowId    =0
 go
CREATE Procedure [dbo].[lgt_sp_SelectSubmissionSenderList] (    
 @nTopRows int,    
 @sUserSearchText varchar(30),    
 @sUmbrellaSearchText varchar(30),    
 @sExcludeRowIds varchar(2000),    
 @sLoginBranchRowId varchar(15)      
)    
as        
begin try        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';    
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);     
     
  
 select coreqry.* from     
 (    
 select top (@nTopRows)    
   c.salutation + ' ' + c.fname + ' ' + c.lname as Text, c.row_id as Code from tbl_contact c with(nolock)  inner join  TBL_APP_LIST_ELM a with(nolock)   
on a.row_id=c.contact_role2app_elm  
where a.elm_ref='EMPLOYEE'   
 ) coreqry    
 where coreqry.Text like @sUserSearchText    
 order by coreqry.Text    
     
goto Normal_Exit;    
    
Custom_Error_Exit:    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;    
    
Normal_Exit:    
    
end try        
begin catch         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;    
end catch;    
 go


                     
CREATE Procedure [dbo].[lgt_sp_SelectSubmissionPartyList] (                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000),                    
 @sLoginBranchRowId int                    
)                        
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
      declare @tStatus int;                  
                   
             
                  
select top(@nTopRows) a.cust_name as Text,a.row_id as Code from tbl_bus_cust a  with(nolock) inner join tbl_app_list_elm d with(nolock) on  a.bc_type2app_elm = d.row_id  where    
   
isnull(a.iscreditallowed,0) =1     and   
     (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')      
      and   1 = case                    
     when @sUserSearchText = '%' then 1                    
     when a.cust_name like @sUserSearchText then 1          
   when a.row_id like @sUserSearchText then 1          
     else 0                    
    end                           
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch; 
 go
        
        
CREATE Procedure [dbo].[lgt_sp_SelectInvoiceForSubmission] (          
 @nTopRows int,          
 @sUserSearchText varchar(30),          
 @sUmbrellaSearchText varchar(30),          
 @sExcludeRowIds varchar(2000),          
 @sLoginBranchRowId varchar(15),        
 @sCustRowId varchar(30)        
)          
as              
begin try              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';           
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);          
         
   declare @Revert_Row_ID int,@Cancel_Row_ID int, @CREDITINVOICE_Row_ID int      
 select @Revert_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','REVERT')        
 select @Cancel_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','CANCEL_BILL')        
  select @CREDITINVOICE_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'CHALLEN_TYPE','CREDITINVOICE')        
        
select top (@nTopRows) row_id as Code,challen_id as Text,create_dt as InvoiceDate,grand_Total as InvoiceAmount         
from TBL_CHALLEN_HEAD_SALES with(nolock) where chal_type2app_elm=@CREDITINVOICE_Row_ID and chal_sale_sub_type='CR'        
and chal_createdby2branch=@sLoginBranchRowId and ISNULL(chal_status,0) not in (@Revert_Row_ID,@Cancel_Row_ID)        
and chal_for2bus_cust=@sCustRowId and ISNULL(isSubmitted,0)<>1  and ISNULL(isFinal,0)=1     
        
goto Normal_Exit;          
          
Custom_Error_Exit:          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
          
Normal_Exit:          
          
end try              
begin catch               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch; 
 go



   
               
CREATE Procedure [dbo].[lgt_sp_CreateRowID]                    
(                    
@site_id int,                    
@tbl_id INT,                        --Input parameter ,  Studentid of the student                    
@row_id BIGINT  OUT        -- Out parameter declared with the help of OUT keyword                    
)                    
AS                    
BEGIN                    
 if @tbl_id in (133,134,136)          
  begin          
    SELECT @row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=@tbl_id                                    
    update tbl_vm_rowid --with(rowlock)       
    set offset=offset+1 where tbl_id=@tbl_id                                    
    Select @row_id=cast(POWER(2,29)*3+@row_id   as int)       
   end     
 else        
  begin       
        SET @site_id =1  
        SELECT @row_id= offset FROM tbl_rowids WITH (updlock) WHERE tbl_id=@tbl_id                      
        update tbl_rowids-- with(rowlock) --commented on 1705_23    
        set offset=offset+1 where tbl_id=@tbl_id                      
        Select @row_id=cast(POWER(2,28)*@site_id+@row_id as int)       
    end         
       
END 
 go
            
CREATE Proc [dbo].[lgt_sp_GetSubmissionNumber]                
@LoginBrachID int , @SubmissionNumber varchar(15) output                 
as                
begin                
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)                
--set @LoginBrachID=268435724                
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                
                
    
    
select top 1 @BranchWise=ISNULL(InvoiceNumberSchema,3) from TBL_BUS_ACC with(nolock)     
             
if(@BranchWise='1')                
begin                
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='BILLSUBMISSION'                
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)                
begin                
declare @max_row_id int;declare @new_row_id int;                
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                
set @new_row_id=@max_row_id +1;                
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'172',@des_row_id_central,'33',0)                
end                
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                
declare @nsrln int                
set @nsrln=@serlen-LEN(@centralCode)                
declare @Ccntr int ;set @Ccntr=@cntr+1                
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 172 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                
end                
else if(@BranchWise='2')                   
begin                
Declare @BranchCode varchar(20);Declare @Bcntr int;                
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;                
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)                
begin                
declare @max_row_id1 int;declare @new_row_id1 int;                
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                
set @new_row_id1=@max_row_id1 +1;                
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'172',@LoginBrachID,'12');                
end                
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                
declare @nsrln1 int                
set @nsrln1=@serlen-LEN(@BranchCode)                
Declare @Bncntr int; set @Bncntr=@Bcntr+1;                
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 172 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                
end           
    
else if(@BranchWise='3')                   
begin                
      
    
Declare @StateCode varchar(20);Declare @Scntr int,@StRwID int;                
select top 1 @StateCode=State_code,@StRwID=S.row_id from TBL_BRANCH b with(nolock)    
inner join TBL_ADDRESS ad on ad.row_id=b.br_primary_add2address    
inner join TBL_STATE S on s.row_id=ad.address2state    
where b.row_id=@LoginBrachID;       
             
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@StRwID  AND des_tbl_id = 9)                
begin                
declare @max_row_id2 int;declare @new_row_id2 int;                
select top 1 @max_row_id2=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                
set @new_row_id2=@max_row_id2 +1;                
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id2,'172',@StRwID,'9');                
end                
SELECT @Scntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 172 AND des_row_id=@StRwID  AND des_tbl_id = 9                
declare @nsrln2 int                
set @nsrln2=@serlen-LEN(@StateCode)                
Declare @Sncntr int; set @Sncntr=@Scntr+1;                
set @InvNum=@StateCode+REPLICATE('0', @nsrln2 - LEN(@Sncntr)) + CAST(@Sncntr as VARCHAR);                
update TBL_NUM_SCH set cntr= @Sncntr WHERE src_tbl_id = 172 AND des_row_id=@StRwID  AND des_tbl_id = 9       
               
end       
set @SubmissionNumber= @InvNum            
end 
 go




          
      
CREATE Proc [dbo].[lgt_sp_check_lr_valid]      
(@lrID varchar(100),      
@invoiceNo varchar (100)      
)      
as      
begin      
  Declare  @isExist int;    
set @isExist=0;      
if(@lrID <> '')      
begin      
if exists (select top 1 row_id from TBL_LR_HEAD with(nolock) where lr_id=@lrID)      
begin      
set @isExist=1;    
select top 1 row_id as LD_rowId,lr_id as lr_id,@invoiceNo as invoice_no, @isExist as isExists from TBL_LR_HEAD with(nolock) where lr_id=@lrID     
end      
end      
else if(@invoiceNo <> '')      
begin      
if exists (select top 1 row_id from TBL_LR_DETAILS with(nolock) where invoice_no=@invoiceNo)      
begin      
set @isExist=1;    
select top 1 0 as LD_rowId,'' as lr_id,@invoiceNo as invoice_no, @isExist as isExists     
    
end     
    
end      
      
  if @isExist=0    
begin    
select 0 as LD_rowId,@lrID as lr_id,@invoiceNo as invoice_no,@isExist as isExists    
end    
end      
   
      

 go
  CREATE Procedure [dbo].[lgt_sp_SelectChallenHeadForSettlement] (                                  
 @nTopRows int,                                  
 @sUserSearchText varchar(30),                                  
 @sUmbrellaSearchText varchar(30),                                  
 @sExcludeRowIds varchar(2000),                              
 @sLoginBranchRowId int,                            
 @sCustRowId varchar(15)=''                                                          
)                                  
as            
--declare    
--@nTopRows int=200,                                  
-- @sUserSearchText varchar(30)='BWD00234890',                                  
-- @sUmbrellaSearchText varchar(30),                                  
-- @sExcludeRowIds varchar(2000),                              
-- @sLoginBranchRowId int=268437029,                            
-- @sCustRowId varchar(15)=''    
    
begin try         
        
if @sUserSearchText ='%' begin  set @nTopRows =6000 end          
        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                  
                     
 declare @Paymentstatus int,@SETTLED int;                 
  select top 1 @Paymentstatus=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='CREDIT'                         
               
 --EXEC [Usp_Getapp_list_elm] 'SETTLED', 'TEMPO_SHEET_STATUS',@SETTLED output              
 select @SETTLED=dbo.rwf_fn_getAppListElmRowId ('TEMPO_SHEET_STATUS','SETTLED' )              
            
          
          
  declare @ControllingBrWiseLR  int                                                                          
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                          
                     
  declare @LoginBranchControlingbranch  varchar(15)                                                                   
 set @LoginBranchControlingbranch='';                              
 if @ControllingBrWiseLR ='1'                                                                  
  begin                                                                  
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where                             
    row_id = @sLoginBranchRowId                                                                  
                                         
  end                                                                  
  else    --@ControllingBrWiseLR ='0'                                                                 
   begin                     
    set @LoginBranchControlingbranch ='1'                                                                  
   end           
             
          
          
         
 --declare @settlr as table (lrrowid int)    
 --insert into @settlr     
 -- select top (@nTopRows) row_id from tbl_lr_head lh with (nolock)    
 -- where LH.lr_id like  @sUserSearchText  and   exists (    
 -- select lr2lr_head from TBL_settlement_detail td with (nolock) inner join TBL_APP_LIST_ELM elm on     
 -- elm.row_id =td.payment_status2app_elm and lr2lr_head =lh.row_id   
 -- where elm.elm_ref  in ('CARDSWAP','CASH','CHEQUE' ))    
 -- group by row_id    
     
          
                                 
    declare @aChallenRowIds table (                                                    
                                                 
                                                     
      Code int,              
   Text varchar(max),              
   ModeOfPayment_Code int,              
   ModeOfPayment_Text varchar(200),              
   InvoiceNo varchar(200),              
   LRRowID int,              
   transaction_id varchar(200),              
   transaction_date datetime2,      
   total_amount float,              
   Total_Received_Amount float,              
   TDS float,              
   Deduction float,              
   DeductionReason varchar(2),              
   BankName_Text varchar(200),              
   lrid varchar(200),              
   BankName_Code int,              
   CGST float,              
   IGST float,              
   SGST float,              
   WithoutGSTtotal_amount float,              
   _f_row_id int, _f_obj_id int              
   );                 
        
    
     
             
if @ControllingBrWiseLR =0            
 begin          
  insert into @aChallenRowIds ( Code,              
   Text,              
   ModeOfPayment_Code,              
   ModeOfPayment_Text,              
   InvoiceNo,              
   LRRowID,              
   transaction_id,              
   transaction_date,              
   total_amount,              
   Total_Received_Amount,              
   TDS,              
   Deduction,              
   DeductionReason,              
   BankName_Text,              
   lrid,              
   BankName_Code,              
   CGST,              
   IGST,              
   SGST,              
   WithoutGSTtotal_amount,  _f_row_id , _f_obj_id  )           
            
          
          
 select                                 
  CH.row_id as Code,LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                             
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                            
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                            
  ,CH.transaction_id,CH.transaction_date,                              
  isnull(CH.total_amount,0) +isnull(CH.CGST,0)+ISNULL(CH.IGST,0)+isnull(CH.SGST,0) as total_amount,isnull(CH.Total_Received_Amount,0) as Total_Received_Amount,CH.TDS,CH.Deduction,'' as DeductionReason,                                
  isnull(L.sub_name,'') as BankName_Text,LH.lr_id as lrid,                              
  case                              
  when   l.row_id=null then -1                              
  when    l.row_id=0 then -1                              
  when   l.row_id > 0 then   l.row_id                              
  end  as BankName_Code,isnull(CH.CGST,0) as CGST,ISNULL(CH.IGST,0) as IGST,isnull(CH.SGST,0) as SGST,                        
  isnull(CH.total_amount,0) as WithoutGSTtotal_amount, ch._f_row_id , ch._f_obj_id                                
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock)               
 inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                               
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                              
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger     
   --left outer join @settlr stt on stt.lrrowid = lh.row_id     
  where     --  isnull(stt.lrrowid,0)=0 and     
       isnull(ch.isfinal,0)=1 and                            
 (CH.receiptmode2AppElm =@Paymentstatus) and                         
 isnull(CH.chal_status,0) <> @SETTLED and                      
 (LH.lr_id like  @sUserSearchText                              
 --or CH.challen_id like  @sUserSearchText      
 )                              
   and   1 = case                                                               
     when @sCustRowId ='' then 1                           
   when isnull( CH.chal_for2bus_cust,lh.lr_con2bc_cust)=@sCustRowId then 1                                                   
                                                               
     else 0                                                               
    end           
           
 and lh.lr_current_br2site= @sLoginBranchRowId          
                                
 order by CH.row_id              
               
          
end          
else          
          
begin          
  insert into @aChallenRowIds ( Code,              
   Text,              
   ModeOfPayment_Code,              
   ModeOfPayment_Text,              
   InvoiceNo,              
   LRRowID,              
   transaction_id,              
   transaction_date,              
   total_amount,              
   Total_Received_Amount,              
   TDS,              
   Deduction,              
   DeductionReason,              
   BankName_Text,              
   lrid,              
   BankName_Code,              
   CGST,       
   IGST,              
   SGST,              
   WithoutGSTtotal_amount,  _f_row_id , _f_obj_id  )           
             
          
          
 select                                 
  CH.row_id as Code, LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                             
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                            
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                            
  ,CH.transaction_id,CH.transaction_date,                              
  isnull(CH.total_amount,0) +isnull(CH.CGST,0)+ISNULL(CH.IGST,0)+isnull(CH.SGST,0) as total_amount,isnull(CH.Total_Received_Amount,0) as Total_Received_Amount,CH.TDS,CH.Deduction,'' as DeductionReason,                                
  isnull(L.sub_name,'') as BankName_Text,LH.lr_id as lrid,                              
  case                              
  when   l.row_id=null then -1                              
  when    l.row_id=0 then -1                              
  when   l.row_id > 0 then   l.row_id                              
  end  as BankName_Code,isnull(CH.CGST,0) as CGST,ISNULL(CH.IGST,0) as IGST,isnull(CH.SGST,0) as SGST,                        
  isnull(CH.total_amount,0) as WithoutGSTtotal_amount, ch._f_row_id , ch._f_obj_id                                
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock)               
 inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                               
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                              
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger              
           
 inner join  tbl_branch d  with(nolock) on d.row_id = lh.lr_to2branch                            
  inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id       
  --left outer join @settlr stt on stt.lrrowid = lh.row_id     
  where     --  isnull(stt.lrrowid,0)=0 and                        
 (CH.receiptmode2AppElm =@Paymentstatus)  and    isnull(ch.isfinal,0)=1 and                       
 isnull(CH.chal_status,0) <> @SETTLED and                      
 (LH.lr_id like  @sUserSearchText                              
 --or CH.challen_id like  @sUserSearchText      
 )                              
   and   1 = case                                                               
     when @sCustRowId ='' then 1                           
   when isnull( CH.chal_for2bus_cust,lh.lr_con2bc_cust)=@sCustRowId then 1                                                   
                                                               
     else 0                                                               
    end           
           
  and d.rep_branch2branch=CB.rep_branch2branch                           
  and CB.rep_branch2branch = @LoginBranchControlingbranch           
          
 order by  CH.row_id              
               
          
end          
           
          
 --select * from @aChrgeRowIds              
              
 select distinct top (@nTopRows) t1.Code,t1.Text as Text             
 ,t1.ModeOfPayment_Code,t1.ModeOfPayment_Text,t1.InvoiceNo,              
 t1.transaction_id,t1.transaction_date,              
                
   t1.total_amount,              
   t1.Total_Received_Amount,              
   t1.TDS,              
   t1.Deduction,              
   t1.DeductionReason,              
   t1.BankName_Text,              
--   t1.lrid,              
   t1.BankName_Code,              
   t1.CGST,              
   t1.IGST,              
   t1.SGST,              
   t1.WithoutGSTtotal_amount,              
  STUFF(              
         (SELECT ', ' + cast(t2.lrid  as varchar)              
          FROM @aChallenRowIds t2              
          where t1.Code = t2.Code              
          FOR XML PATH (''))              
          , 1, 1, '')  AS lrid,              
    (select temposheet_no from TBL_TEMPOSHEET_HEAD where row_id = t1._f_row_id and t1._f_obj_id =269) drsno              
from @aChallenRowIds t1;                    
                      
                              
goto Normal_Exit;                                  
                                  
Custom_Error_Exit:                                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                  
                                  
Normal_Exit:                                  
                                  
end try                                      
begin catch                                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                  
end catch; 
 go




CREATE Proc [dbo].[lgt_GetReason]  
as  
begin  
select -1 as Code, 'Please Select' as Text  
union  
select rm.row_id as Code,rm.reason as Text from TBL_REASON_DETAILS a  with (nolock) 
inner join TBL_REASON_MASTER rm with (nolock) on rm.row_id=a.reason_det2reasonhead  
inner join TBL_DOCUMENT_TYPES doc with (nolock)  on doc.doc_type ='CASHINVOICE' 
and reason_det2doctype = doc.row_id
  
end
 go




CREATE Procedure [dbo].[lgt_getDRSPendingForSettlement]
As
Begin
select top 100 * from TBL_TEMPOSHEET_HEAD 

select top 5 * from tbl_lr_head 
end
 go
CREATE Procedure [dbo].[lgt_sp_SelectFleetBillingParty] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows) 
		a.row_id Code, a.cust_name as Text, b.elm_ref as Type
	from tbl_bus_cust a, tbl_app_list_elm b, tbl_app_list_elm c
	where a.bc_type2app_elm = b.row_id
	and   a.bc_status2app_elm = c.row_id
	and   a.cust_name like @sUserSearchText
	and   b.elm_ref = 'CORPORATE_CUSTOMER'
	and   c.elm_ref = 'ACTIVE'
	order by a.cust_name desc;

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
  go



          
  
  
CREATE Proc [dbo].[lgt_UpdateParkLHS]         
(@LoginBranch int, @LHSId int)         
as begin          
        
declare @PreviousParkedBranch2Branch int,@ActualParkSequence int;         
set @PreviousParkedBranch2Branch=null;     
declare @DistanceBranch varchar(100);
if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch)         
begin          
   
select  top 1 @PreviousParkedBranch2Branch=lhs_via_br_2branches,@ActualParkSequence=ActualParkSequence from        
 tbl_LHS_route_seq  where lhs_route2lhs_head=@LHSId and parked_datetime is not null order by parked_datetime desc    
 
if(isnull(@PreviousParkedBranch2Branch,0)=0)         
begin       
    
select top 1 @PreviousParkedBranch2Branch=lhs_org_br2branch from tbl_lhs_head where row_id=@LHSId     
end 

 select  top 1 @DistanceBranch=Replace(Replace(cast(isnull(Distance,0) as varchar(100)),'m',''),'k','')  from Googel_dis_records_branchwise with(nolock) where         
Brfrow_id = @PreviousParkedBranch2Branch and Brtorow_id = @LoginBranch  

         
 update tbl_LHS_route_seq set PreviousParkedBranch2Branch=@PreviousParkedBranch2Branch,         
 ActualParkSequence=isnull(@ActualParkSequence,0)+1,parked_datetime=GETDATE(),actual_distance_traveled=CAST(isnull(@DistanceBranch,0) as float)        
 where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch         
end         
else         
begin          
select  top 1 @PreviousParkedBranch2Branch=lhs_via_br_2branches,@ActualParkSequence=ActualParkSequence         
from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and parked_datetime is not null order by parked_datetime desc         
      
 declare @TBL_LHS_ROUTE_SEQ_ID int;                             
SELECT @TBL_LHS_ROUTE_SEQ_ID=NEXT VALUE FOR seq_lhs_route_seq;     
    
if(isnull(@PreviousParkedBranch2Branch,0)=0)         
begin       
    
select top 1 @PreviousParkedBranch2Branch=lhs_org_br2branch from tbl_lhs_head where row_id=@LHSId     
end          
    
select  top 1 @DistanceBranch=Replace(Replace(cast(isnull(Distance,0) as varchar(100)),'m',''),'k','')  from Googel_dis_records_branchwise with(nolock) where         
Brfrow_id = @PreviousParkedBranch2Branch and Brtorow_id = @LoginBranch         
--lhs_route_add2branch last park branch if null them lhs head from branch         
insert into TBL_LHS_ROUTE_SEQ (row_id,linked_dt,seq_no,eta,lhs_route2lhs_head,lhs_route_add2branch,lhs_via_br_2branches,actual_distance_traveled,         
PreviousParkedBranch2Branch,ActualParkSequence,parked_datetime)         
values (@TBL_LHS_ROUTE_SEQ_ID,getdate(),isnull(@ActualParkSequence,0) +1,GETDATE(),@LHSId,        
@PreviousParkedBranch2Branch,@LoginBranch,CAST(isnull(@DistanceBranch,0) as float),@PreviousParkedBranch2Branch,isnull(@ActualParkSequence,0) +1        
,GETDATE())         
end          
Declare @LHS_STATUS_DISPATCHED int;          
select @LHS_STATUS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'          
Declare @LHS_STATUS_PARKED int;          
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'          
update TBL_LHS_HEAD set lhs_state2app_elm=@LHS_STATUS_DISPATCHED,lhs_status2app_elm=@LHS_STATUS_PARKED,lhs_curr_br2branch=@LoginBranch        
where row_id=@LHSId  

 declare @lhs_final_br2branch int,  @veh_no2vehicle_master int          
   select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@LHSId

  Declare @VehicleStatusVEHICLE_DASHBOARD_PARKED int;    
   Declare @VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt varchar(50);    
  select top 1 @VehicleStatusVEHICLE_DASHBOARD_PARKED=e.row_id,@VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='VEHICLE_DASHBOARD_PARKED';     
    
 update TBL_VEHICLE_MASTER set     
                               
 TransitStatus=@VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt,                            
 veh_status2app_list_elm=@VehicleStatusVEHICLE_DASHBOARD_PARKED ,
 vehicle2branch=@LoginBranch
 where ROW_ID = @veh_no2vehicle_master 
    
    
    
end 

 go
CREATE Procedure [dbo].[lgt_sp_SelectFleetArea] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	
	select top (@nTopRows) 
		row_id as Code, name as Text, pincode As Pincode, city_id as City_Code, city_name as City_Text, state_name as State
	from vw_view_area 
	where len(ltrim(rtrim(name))) > 0
	and   name like @sUserSearchText
	order by name, pincode, city_name;

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go






          
      
                
CREATE Procedure [dbo].[lgt_sp_getLAREntityGraph](                      
 @LARID int                      
)        
as         
begin        
declare @nEntityRowId int    
set @nEntityRowId=@LARID    
select row_id,lar_numer,gdm_eta,create_dt,PlannedTransitDays,unloaddate,UnloadingComplete,lar_gdm2gdm as Lar_gdm2gdm_Code,      
 (select gdm_id from TBL_GDM_HEAD where row_id=lar_gdm2gdm) as Lar_gdm2gdm_Text, lar_status2app_elm as lar_status2app_elm_Code,                    
  (select name from TBL_APP_LIST_ELM where row_id=lar_status2app_elm) as lar_status2app_elm_Text,TransitDelay,     
    (select create_date from TBL_GDM_HEAD where row_id=lar_gdm2gdm) as GDMCreate,     
  lar_unloaded2branch as lar_unloaded2branch_Code,                    
  (select branch_name from TBL_BRANCH where lar_unloaded2branch = row_id) as lar_unloaded2branch_Text,                     
        
          
    lar_created2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where lar_created2branch = row_id) as CreatedByBranch_Text,                     
    lar_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where lar_created2bus_acc = row_id) as CreatedForAccount_Text,                    
   lar_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where lar_created2bus_dept = row_id) as CreatedByDept_Text,         
   lar_created2user as CreatedByUser_Code,(select login_id from tbl_user where lar_created2user = row_id) as CreatedByUser_Text,    
   lar_lhs2lhs_head,transit_days,ISNULL(is_edit,0) as is_edit,remarks,    
    lar_unloader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=lar_unloader2bus_cust) as Supervisor_Text,    
     lar_unloader2contact as Unloader_Code,  (select salutation + ' ' + fname + ' ' + lname from tbl_contact where row_id=lar_unloader2contact)     as Unloader_Text,    
          lar_godown2branch as lar_godown2branch_Code,(select branch_name from tbl_branch where lar_godown2branch = row_id) as lar_godown2branch_Text,    
          ISNULL(lr_with_error,0) as lr_with_error,ISNULL(PenalityAmt ,0) as PenalityAmt     
from TBL_LAR_HEAD where row_id=@nEntityRowId        
      
select a.row_id,a.qty_disp,a.good_qty_rec,a.bad_qty_rec    
,        
a.lar_details2gdm_head as lar_details2gdm_head_Code,      
 (select gdm_id from TBL_GDM_HEAD where row_id=a.lar_details2gdm_head) as lar_details2gdm_head_Text,a.lar_details2gdm_details,a.lar_details2lar_head,                     
 a.lar_item_status2app_elm as lar_item_status2app_elm_Code,                    
  ( select status  from CaseStatus with(nolock) where statusID=a.lar_item_status2app_elm ) as lar_item_status2app_elm_Text,     
  a.lar_details_del_type2app_elm as lar_details_del_type2app_elm_Code,                    
  (select name from tbl_app_list_elm where a.lar_details_del_type2app_elm = row_id) as lar_details_del_type2app_elm_Text,upload_path,    
  (select lr_id from TBL_LR_HEAD LRH inner join TBL_GDM_DETAILS GDS on GDS.lr_dispatched2lr_head=LRH.row_id where GDS.row_id=a.lar_details2gdm_details) as LRNO,    
    (select  invoice_no from TBL_LR_DETAILS LRD inner join TBL_GDM_DETAILS GDMD on GDMD.gdm_ref2lr_details=LRD.row_id  where GDMD.row_id=a.lar_details2gdm_details) as InvoiceNo,    
        (select  LD.lr_items2app_elm from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id    
where GD.row_id=a.lar_details2gdm_details) as Item_Code,    
    
   (select  c.name from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id inner join TBL_APP_LIST_ELM c on c.row_id=LD.lr_items2app_elm    
where GD.row_id=a.lar_details2gdm_details) as Item_Text,    
    
(select   LD.lr_pkg_type2app_elm from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id    
where GD.row_id=a.lar_details2gdm_details) as PackageType_Code,    
    
   (select  c.name from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id inner join TBL_APP_LIST_ELM c on c.row_id=LD.lr_pkg_type2app_elm    
where GD.row_id=a.lar_details2gdm_details) as PackageType_Text,    
 (select gdm_id from TBL_GDM_HEAD where row_id=a.lar_details2gdm_head) as GDMNO,    
 a.ShortQuantity,ISNULL(a.IsImageUpload,0) as IsImageUpload ,ISNULL(a.IsPodUpload,0) as IsPodUpload    
    
    
from TBL_LAR_DETAILS a where a.lar_details2lar_head=@nEntityRowId       
    
select a.row_id,a.invoice_no,a.lar_extra2lr_head,a.lar_extra2lar_head,a.extra_damqty,a.extra_qty,a.lar_extra2gdm_head,    
a.lar_extraitem2app_elm as lar_extraitem2app_elm_Code,    
( select name  from TBL_APP_LIST_ELM with(nolock) where row_id=a.lar_extraitem2app_elm )  as lar_extraitem2app_elm_Text,    
a.lar_extrapkgtype2app_elm as lar_extrapkgtype2app_elm_Code,    
(select name from TBL_APP_LIST_ELM where row_id=a.lar_extrapkgtype2app_elm) as lar_extrapkgtype2app_elm_Text,    
a.remarks,a.upload_path, (select lr_id from TBL_LR_HEAD where row_id=a.lar_extra2lr_head) as LRNO,    
(select gdm_id from TBL_GDM_HEAD where row_id=a.lar_extra2gdm_head) as GDMNO,    
a.lar_extraitem_status2app_elm as lar_extraitem_status2app_elm_Code,    
    
  ( select Status  from CaseStatus with(nolock) where StatusId=a.lar_extraitem_status2app_elm ) as lar_extraitem_status2app_elm_Text,ISNULL(a.IsImageUpload,0) as IsImageUpload       
from TBL_LAR_EXTRA_DETAILS a where a.lar_extra2lar_head=@nEntityRowId       
    
    
    
    
end 

 go


CREATE Procedure [dbo].[lgt_sp_postSaveFleetLhsEntity](
   @nFleetLhsHeadRowId int,
   @lIsNewLhsEntry bit,
	@nFleetGdmHeadRowId int,   
	@nFleetLrHeadRowId int,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sFleetLhsJsonEntity varchar(max)
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';
   declare @sNewLhsNo varchar(20) = '', @sNewGdmId varchar(20) = '',
		@nLhsHeadExists int = (select count(*) from tbl_lhs_head where row_id = @nFleetLhsHeadRowId);  
   
   if (@nLhsHeadExists < 1) begin
      set @sCustomErrMsg = replace('Fleet Lhs entity with row id ''{0}'' does not exists post save process aborted','{0}',cast(@nFleetLhsHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   

	/*
   exec lgt_sp_extended_postSaveFleetLhsEntity 
      @nLhsHeadRowId = @nLhsHeadRowId,
      @lIsNewLhsEntry = @lIsNewLhsEntry ,   
      @nLoginBranchRowId = @nLoginBranchRowId,  
      @sFinancialYear = @sFinancialYear,   
      @sLhsJsonEntity = @sLhsJsonEntity;
   */
   if (@lIsNewLhsEntry > 0) begin
      exec lgt_sp_getNewLhsNo 
         @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear,
         @sNewLhsNo = @sNewLhsNo output;         
      update tbl_lhs_head set lhs_no = @sNewLhsNo, lhs_chrg_tmp2charg_tmpl = 1 where row_id = @nFleetLhsHeadRowId;
		
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;
		update tbl_gdm_head set gdm_id = @sNewGdmId where row_id = @nFleetGdmHeadRowId;	

		-- LR id also need to be replaced from random value to actual value before commit	
   end;      
   
   goto Normal_Exit;

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

 go



--select * from tbl_lar_head where lar_numer='75000023834'
-- lgt_sp_generateCase 268718024, 'LAR', 'SHORT'
CREATE Proc [dbo].[lgt_sp_generateCase]        
( @nDocRowId int,              
 @sDocType varchar(30),
 @sCaseType varchar(30)
 )            
        
as        
begin   
declare @sCaseTitle varchar(8000), @sCaseDescription varchar(8000),@nCaseDef int, 
		@nUser int, @nBranch int, @sBranch varchar(50),  @nObjId int, @sDocNo varchar(50);
if (@sDocType ='LAR' and @sCaseType='Short')
	declare @nShortQuantity int, @sLrId varchar(500), @nIsFinal int;
	select  @nCaseDef=24, @nObjId=119;

	select @sDocNo=lar_numer, @nBranch =lar_created2branch, @nUser= lar_created2user, @nIsFinal=is_edit from tbl_lar_head where row_id =@nDocRowId;
	select @nShortQuantity= sum(ShortQuantity) from tbl_lar_details where lar_details2lar_head= @nDocRowId;

	--select caseId from [Cases] where case2casedefinition=@nCaseDef and doc_foc_row_id = @nDocRowId and doc_obj_id=@nObjId

	IF @nIsFinal>0 and @nShortQuantity >0 and not exists (select caseId from [Cases] where case2casedefinition=@nCaseDef and doc_foc_row_id = @nDocRowId and doc_obj_id=@nObjId)
	BEGIN 
		
		select @sBranch = branch_name from tbl_branch where row_id = @nBranch;

		set @sCaseTitle='Short Quantity Received Number: '+ cast (@nShortQuantity as varchar)+' in '+@sBranch+' and LAR NOs ' + @sDocNo;
		set @sCaseDescription= @sCaseTitle; --'against user name: anwar1	Short Quantity Received Number:  1   in branch: WALUJ ,  against user name: anwar1, against LAR no:  15WLJ000677 and LR No:  15250017447';
		
		insert into [cases] (Title,    [Description],     CategoryId, PriorityId, SLA,StatusId,  
							 CreateDate,CreatedBy,ActionRequired, ActionInput, LockType, DocType,
							 UserId, BranchId, case2casedefinition, doc_foc_row_id, doc_obj_id
							 )
					values(	@sCaseTitle ,@sCaseDescription	,2	,     2	,          2 ,    1	,
						getdate()	,@nUser  ,2	,2	,'Lock'	,'LAR'	,
						 @nUser	, @nBranch ,@nCaseDef	, @nDocRowId	,	@nObjId 
						)
		declare @nCaseRowId int = @@identity;
		insert into tbl_impacted_docs (foc_row_id,  foc_obj_id, impacteddoc2case,  doc_no)
								values(@nDocRowId, @nObjId,   @nCaseRowId,        @sDocNo )
	END
end    
  
   go

/*
	TRANSPORT_MODE,SURFACE
*/
CREATE Procedure [dbo].[lgt_sp_getFleetLhsDefaultData]	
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
                                     
                                    
CREATE Proc [dbo].[lgt_sp_postSaveSettlementEntity]                                     
(@settHead int,@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@LoginBranchID int,                                    
@LoginDeptID int,@LoginAccountID int,@LoginUserID int,@finYearID int,@isNew int,@LoginGodownId int=null)                                    
as                                    
begin                       
Declare @settlement_no varchar(50),@entry_date datetime2,@financialyer2finyear int,@settlement_by int,            
@remark varchar(150),@isFinal int,@payment_status2app_elm int,@bank2Ledger int,@set_for2bus_cust int,                                    
 @siteid int,@vmaster2vouchertype int,                                    
  @BILLRECEIPTStblID int,@BILLRECEIPTSdettblID int,                                    
@ChallenHeadSalestblID int,@tblVoucharDetailstblID int,@tblVmastertblID int ,            
@settheadpayment_status2app_elm int,@set_for2ts_head int;                                    
          
        
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');             
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');            
 declare @RECEIPT_rowID int = dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT');            
 declare @TO_PAY_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');              
 declare @PAID_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');              
 declare @LRdeliverStatusId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');              
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');              
 declare @vch_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','CASHINVOICE');              
            
                        
set @ChallenHeadSalestblID=1001;                                    
set @tblVoucharDetailstblID=134;                                    
set @BILLRECEIPTStblID=131;                                    
set @BILLRECEIPTSdettblID=126;             
set @tblVmastertblID=133;                         
              
            
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                                     
  set @siteid =1;                                 
if @isNew = 1                                    
begin                                    
                                    
EXEC lgt_sp_GetSettlementNumber @LoginBranchID,@settlement_no output                                    
                                    
update tbl_settlement_head set settlement_no=@settlement_no,savethrangularpage =1 where row_id=@settHead                                    
                                    
end                                    
                                    
                                    
select top 1 @settlement_no=settlement_no,@entry_date=entry_date, @financialyer2finyear=financialyer2finyear,                                    
@settlement_by=settlement_by,@remark=remark,@isFinal=isFinal,@payment_status2app_elm=payment_status2app_elm,                                    
@bank2Ledger=bank2Ledger,@set_for2bus_cust=set_for2bus_cust, @settheadpayment_status2app_elm=isnull(payment_status2app_elm,0),@set_for2ts_head=set_for2ts_head                                      
from tbl_settlement_head with(nolock) where row_id=@settHead                                    
                                    
declare @branches2ledgers int;                                      
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                      
      
           
             
 declare @SETTLED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED');            
 declare @CREATED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','CREATED');            
 declare @CREDIT int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');            
 declare @CASH int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');            
 declare @DELIVERY_DONE int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','DELIVERY_DONE');            
            
 declare @RETURN_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');            
 declare @RTO_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RTO_T');            
           
                                    
 if(@sAddedGCRowIds<>'')                                                  
 begin                                    
                                    
		update TBL_CHALLEN_HEAD_SALES set chal_status=@SETTLED,isFinal=1 where row_id in  
		(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                    
                             
		update TBL_LR_HEAD set lr_ops_status2app_elm=@LRdeliverStatusId where row_id in (                                                  
				select CDS.chal_for2challr_head 
					from TBL_CHALLEN_DETAILS_SALES  CDS with(nolock)                                         
						 inner join  TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.chal_for2challr_head 
					where CDS.chal_for2chal_head IN (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,',')))                                     
  
		update LH set LH.ToPayPaymentStatus2App_Elm=SD.payment_status2app_elm                 
				from TBL_settlement_detail SD inner join TBL_LR_HEAD LH  on LH.row_id=SD.lr2lr_head             
				where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item                 
				from dbo.SplitString(@sAddedGCRowIds,','))                
				and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0) not in (@RTO_T,@RETURN_T)                 
				and lh.lr_payment_type2app_elm=@TO_PAY_row_id                
                
		update LH set LH.PaidPaymentStatus2App_Elm=SD.payment_status2app_elm                 
				from TBL_settlement_detail SD inner join TBL_LR_HEAD LH                
				on LH.row_id=SD.lr2lr_head                
				where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                    
				and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0)           
				not in (@RTO_T,@RETURN_T) and lh.lr_payment_type2app_elm=@PAID_row_id                
                                    
 end                                    
                                    
 if(@sDeletedGcRowIds <>'')    ------------------------------------------------------------------------------                 
 begin                                    
		 update TBL_CHALLEN_HEAD_SALES set chal_status=null where row_id in             
		 (select cast( isnull(item,0) as int)              
		 as item from dbo.SplitString(@sDeletedGcRowIds,','))                                    
                 
		 update LH set LH.lr_ops_status2app_elm=CDS.last_lr_ops_status2app_elm                  
		 FROM TBL_CHALLEN_DETAILS_SALES CDS                
		 inner join tbl_lr_head LH on LH.row_id= CDS.chal_for2challr_head                
		 WHERE CDS.chal_for2chal_head IN                
		 (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                          
                               
                                    
		if @settlement_by =1                                    
		  begin                                    
			  declare @temposheetIds varchar(max)                                    
			  select distinct @temposheetIds=COALESCE(@temposheetIds + ', ', '') + set_for2ts_head  from TBL_settlement_detail where challen2challen_head in  (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                
   
                
			  update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@CREATED where row_id in (select cast( isnull(item,0) as bigint) as item from dbo.SplitString(@temposheetIds,','))                                    
		 end                                    
                                    
 end                                    
 --Change status @sDeletedGcRowIds to null for TBL_CHALLEN_HEAD_SALES End ---                                    
 -----------------------------------------------------------------------------------------------------------                                   
-- if settlement type is temposheet Start--- --################################################################################                                      
if @settlement_by =1                                  
begin                                    
                
			-- change status temposheet to SETTLED Start ----                                    
		 update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@SETTLED where row_id=@set_for2ts_head                                    
			-- change status temposheet to SETTLED End ----                    
                 
		 update TBL_CHALLEN_HEAD_SALES set receiptmode2AppElm = @CREDIT,chal_status=null      ,isFinal=@isFinal       
		 where row_id in                 
		 ( select challen2challen_head from TBL_settlement_detail with(nolock) where             
		 set_for2st_head=@settHead and payment_status2app_elm=@CREDIT                 
		 and ops_status2app_elm=@DELIVERY_DONE)                
                 
		 update CHS set CHS.TDS=SD.TDS,CHS.Deduction=SD.Deduction,CHS.Total_Received_Amount=            
		 SD.Total_Received_Amount,                
		 CHS.receiptmode2AppElm=SD.payment_status2app_elm,CHS.bank2Ledger=SD.bank2Ledger                
		 from TBL_settlement_detail SD                 
		 inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                
		 where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                 
		 and SD.ops_status2app_elm=@DELIVERY_DONE                
                
		 update CDS set CDS.TDS=SD.TDS,CDS.Deduction=SD.Deduction                
		 from TBL_settlement_detail SD                 
		 inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                
		 inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                
		 where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                 
		 and SD.ops_status2app_elm=@DELIVERY_DONE                
                                   
end                                    
-- if settlement type is temposheet End---        
else      
begin      
		update TBL_CHALLEN_HEAD_SALES set receiptmode2AppElm = @CREDIT,chal_status=null ,isFinal=@isFinal    where row_id in           
		( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           
		)       
end      
--Posting process if IsFinal is =1 Start---                                    
--############################################################################################################                                   
if @isFinal=1  --$$$$$$$$$$$ FINAL  $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$                                  
begin                  
                
                
		-- if settlement type is temposheet Start---                                    
		if @settlement_by =1                     
		begin             
           
				 update TBL_CHALLEN_HEAD_SALES set chal_status=null,receiptmode2AppElm=@CREDIT  ,isFinal=@isFinal    where row_id in           
				 ( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           
				 and ops_status2app_elm=@DELIVERY_DONE)           
      
				 update LH set LH.lr_ops_status2app_elm=SD.ops_status2app_elm                 
				 from TBL_settlement_detail SD                 
				 inner join  tbl_lr_head LH on LH.row_id=SD.lr2lr_head                
				 where SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0) in (@RETURN_T,@RTO_T)                
                    
                
				   delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in          
				   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead           
				   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                  
            
				  delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in          
				   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead           
				   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                    
             
				   delete from TBL_CHALLEN_HEAD_SALES where row_id in           
				   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead          
				   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                         
             
				   update TBL_settlement_detail set challen2challen_head=null where row_id in           
				   (select row_id from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and           
				   isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                       
                
                                   
		end           
		else      
		begin      
				 update TBL_CHALLEN_HEAD_SALES set chal_status=null,receiptmode2AppElm=@CREDIT ,isFinal=@isFinal    where row_id in           
				 ( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           
				 )        
		end      
                
		 --posting part Start---                                    
		 declare @tblchallenpost table (chal_index int primary key,challen_head int,CGST float,SGST float,IGST float,CSAMOUNT float,                                    
								TDS float,Deduction float,payment_status2app_elm int,Total_Received_Amount float,CSBankID int,set_for2ts_head int,                                    
								transaction_date date,transaction_id varchar(150))                                    
		 declare @nchalCounts int = 0, @nchalIndex int = 0    
		 
		  insert into @tblchallenpost (chal_index ,challen_head,CGST,SGST,IGST,CSAMOUNT,TDS,Deduction,                                    
		  payment_status2app_elm,CSBankID,set_for2ts_head,transaction_date,transaction_id,Total_Received_Amount)                                    
		  select ROW_NUMBER() over(order by challen2challen_head asc) ,challen2challen_head,SUM(isnull(CGST,0)) as CGST,SUM(isnull(SGST,0)) as SGST,                                     
		  SUM(isnull(IGST,0)) as IGST, SUM(isnull(CSAMOUNT,0)) as CSAMOUNT,SUM(isnull(TDS,0)) as TDS                                    
		  ,SUM(isnull(Deduction,0)) as Deduction, max(isnull(payment_status2app_elm,0)) as payment_status2app_elm,                                    
		  MAX(isnull(bank2Ledger,0)) as CSBankID,                                    
		  max(isnull(set_for2ts_head,0)) as set_for2ts_head,max(transaction_date) as transaction_date,                                    
		  max(isnull(transaction_id,0)) as transaction_id,sum(ISNULL(Total_Received_Amount,0)) as Total_Received_Amount                                    
		  from TBL_settlement_detail where set_for2st_head=@settHead                                     
		  and challen2challen_head is not null                                    
		  and payment_status2app_elm <> (@CREDIT)                                    
		  and isnull(ops_status2app_elm,0) not in (@RETURN_T,@RTO_T)                                    
		  group by challen2challen_head       
      
    
		   set @nchalCounts = @@rowcount;                                                    
		   set @nchalIndex = 1;                                     
              
		 while (@nchalIndex <= @nchalCounts)                                      
		   begin                                    
		   declare @challen_head int,@CGST float,@SGST float,@IGST float,@CSAMOUNT float,@TDS float,@Deduction float,                                    
		   @MOP varchar(150),@receiptmode2AppElm int,@Total_Received_Amount float,@CSBankID int,                                    
		   @set_for2ts_headBill int,@transaction_date date,@transaction_id varchar(150)                                    
			select top 1 @challen_head=challen_head,@CGST=CGST,@SGST=SGST,@IGST=IGST,@CSAMOUNT=CSAMOUNT,@TDS=tds,                                     
			@Deduction=Deduction,@receiptmode2AppElm=payment_status2app_elm,@Total_Received_Amount=Total_Received_Amount,                                    
			@CSBankID=CSBankID,@set_for2ts_headBill =set_for2ts_head,@transaction_date=transaction_date,@transaction_id=transaction_id                                    
			from  @tblchallenpost where chal_index=@nchalIndex                                       
                  
		  select @MOP=elm.elm_ref from TBL_APP_LIST_ELM elm with(nolock), TBL_APP_LIST e with(nolock)            
		   where elm.row_id=@receiptmode2AppElm     
		   and e.row_id = elm.list_elm2app_list and e.list_ref ='BILL_RECEIPT_TYPES'                                   
                  
		  declare @f_row_id int,@f_obj_id int;                                    
                                    
			--tbl_bill_receipts Start                                    
		  declare @BILLRECEIPTS_row_id    as [int]                                                                                                                 
		  select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                                 
		  update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID             
              
		  select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                                     
		  declare @bill_number varchar(150);                                    
		  EXEC lgt_sp_GetBillingRecieptNumber @LoginBranchID,@bill_number output                                    
		  print @bill_number                                    
		  declare @BankName varchar(250);                                    
		  select top 1 @BankName=sub_name from TBL_LEDGERS with(nolock) where row_id=@CSBankID                                    
		  print @BILLRECEIPTS_row_id                                    
		  insert into TBL_BILL_RECEIPTS (row_id,billdate,receipt_type,chq_dt,chq_no,chq_bank,bill_number,                                    
		  receipt_type2app_elm,bill_for2bus_cust,bill_type2app_elm,bill_createdfor2bus_acc,                                    
		  bill_createdfor2bus_dept,bill_createdby2user,total_inv_rec_amt,chq_bank2ledgers,is_edit,                                    
		  bill_recfor2branch,_f_row_id,_f_obj_id,chqamount,bill_remarks)                                    
			  values(@BILLRECEIPTS_row_id,@entry_date,'REC',@transaction_date,@transaction_id,@BankName,@bill_number,                 
			  @receiptmode2AppElm,@set_for2bus_cust,@RECEIPT_rowID,@LoginAccountID,@LoginDeptID,@LoginUserID,@CSAMOUNT,                                    
			  @CSBankID,1,@LoginBranchID,@challen_head,@ChallenHeadSalestblID,@CSAMOUNT,@remark)                                    
                                    
			  declare @BILLRECEIPTS_det_row_id    as [int]                                                                                                                                   
			 select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                                                 
			   update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                               
			   select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                                     
                                    
                                    
			  insert into TBL_BILL_CHALLANS_DET (row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,balance,tds,recd_amt,_f_row_id,_f_obj_id)                                    
			  values (@BILLRECEIPTS_det_row_id,@CSAMOUNT,@BILLRECEIPTS_row_id,@challen_head,0,@TDS,@Total_Received_Amount,@challen_head,@ChallenHeadSalestblID)                                    
			 --tbl_bill_receipts End                                    
                                    
			   -- debit part start                                                  
		   --------------------------------------------------------                                                  
		   -----SQL Script to generate voucher datsil row_id                                                  
			 declare @vdetails_row_id    as [int]                                                                                                    
			 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                 
			   update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                               
			   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
			declare @voucherdetail2ledgers int                     
               
			select @MOP=elm.elm_ref from TBL_APP_LIST_ELM elm with(nolock), TBL_APP_LIST e with(nolock)            
		  where elm.row_id=@receiptmode2AppElm  and e.row_id = elm.list_elm2app_list           
		  and e.list_ref ='BILL_RECEIPT_TYPES'                                   
              
			--select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm              
              
			if(@MOP='CASH')                                                  
			begin                                                  
			 set @voucherdetail2ledgers=@branches2ledgers                                                  
			end                                                  
			else                                        
			begin                                                  
			set @voucherdetail2ledgers=@CSBankID                                                  
			end                                    
			declare @vch_remarks varchar(max)                                    
			if(@settlement_by=1)        --drswise                            
			begin                          
			DECLARE @TGCno VARCHAR(MAX)                          
			set @TGCno='';                        
			select  @TGCno=COALESCE(@TGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                    
			inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
			where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                         
			declare @tempoNo varchar(150);                                    
			select @tempoNo=temposheet_no from TBL_TEMPOSHEET_HEAD where row_id=@set_for2ts_headBill                                    
			set @vch_remarks= 'Settlement Number: ' +@settlement_no+' ; Temposheet No: '+cast(@tempoNo as varchar(20))+' ; GC No: '+cast(@TGCno as varchar(max))+';';                                     
			end                                    
		else if(@settlement_by=2)      --gcwise                              
			begin                                    
                                    
			DECLARE @GCno VARCHAR(MAX)                         
		  set @GCno='';                        
			select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                    
			inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
			where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                            
                                    
			set @vch_remarks= 'Settlement Number: ' +@settlement_no+' ; GC No: '+cast(@GCno as varchar(max))+';';                                     
			end                                    
		else if(@settlement_by=3)       --party                             
			begin                                    
               
			DECLARE @PGCno VARCHAR(MAX)                         
			set @PGCno='';                        
			select  @PGCno=COALESCE(@PGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                     
			inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
			where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                                    
			Declare @PartyName varchar(150);                                    
			select top 1 @PartyName=cust_name from TBL_BUS_CUST with(nolock) where row_id=@set_for2bus_cust                                    
                                    
			set @vch_remarks= 'Settlement Number: ' +@settlement_no+'; '+@PartyName+' ; GC No: '+cast(@PGCno as varchar(max))+';';                                     
                                        
			end                                    
                                    
			 declare @vmaster_row_id int;                                    
			--SQL Script to generate VMaster Row Id                                  
			 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVmastertblID                                                               
			 update tbl_rowids  set offset = offset +1  where tbl_id = @tblVmastertblID                                                                           
			 select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                  
               
			 Declare @tblseries_id table(InvoiceNumber varchar(50) )                                     
			 declare @series_id varchar(150)                                    
		  DECLARE @getSeriesId VARCHAR(20);                                    
		  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output                                    
		  set @series_id=@getSeriesId              
              
		  insert into TBL_VMASTER (row_id,vch_date,vch_remarks,chqno,create_date,chqdate,doc_num,vmaster2vouchertype,vmaster2branch,                    
		  vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,            
		  vch_status2app_elm,series_id,vch_doc_type2app_elm, is_edit,_f_row_id,_f_obj_id,APIEntry)                          
		  values (@vmaster_row_id,@entry_date,@vch_remarks,@transaction_id,GETDATE(),            
		  @transaction_date,@settlement_no,@vmaster2vouchertype,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm                
		  ,  0,@BILLRECEIPTS_row_id,@BILLRECEIPTStblID,0)              
               
                   
		   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
			 values (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
                                    
			if(@TDS <> 0)                                    
			 begin                                                  
                                                                                                                                      
			  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
				update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
				select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
			 select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@TDS'                                                  
                                                       
                                    
			 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
			 values (@vdetails_row_id,@TDS,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
			 end                                                  
                                                  
			if(@Deduction <> 0)                                        
			 begin                                                  
                                                                                                        
			  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                        
				update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                
				select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
			 select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DED'                                                  
                                                       
                                                  
			 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
			 values (@vdetails_row_id,@Deduction,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
			 end                                                  
			 -- debit part end                              
                            
                          
			 --credit part start                             
			if @CGST <> 0                                                  
		   begin                                                  
		  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
		  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                           
		  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
		  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                                  
                                                  
		  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
		  values (@vdetails_row_id,@CGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                               
			end                                                  
                                                  
			  if @SGST <> 0                                                  
			begin                                                  
		  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
		  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
		  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
		  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                                  
                                                  
		  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
		  values (@vdetails_row_id,@SGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
			end                                                  
                                                  
			 if @IGST <> 0                                                  
			begin                                  
		  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                    
		  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                      
		  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                       
		  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                                  
                                             
		  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
		  values (@vdetails_row_id,@IGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
			end                                                  
                                                  
		   --charge insert start                                        
			--charge insert start                                                  
                                                  
			declare @nchrgCounts int = 0, @nchrgIndex int = 0                                                  
                                           
			declare @aChrgeRowIds table (                                                    
		  chrg_index int  ,                                                  
		  chrg_row_id int primary key,                                                      
		  chrg_amt float                      
		   );                 
                 
		   delete from  @aChrgeRowIds                 
		   --select '@aChrgeRowIds' as aChrgeRowIds ,* from @aChrgeRowIds              
		   declare  @Addlr_payment_type2app_elm int;                                    
                                
		--EXEC [Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS',@booking_bp output                 
               
		 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');      
     
		   declare @olddata as int    
			 select @Addlr_payment_type2app_elm =lr.lr_payment_type2app_elm ,     
		  @olddata =isnull(lr_chrg2chrg_tmpl,0) from tbl_lr_head lr , TBL_CHALLEN_DETAILS_SALES cd               
		   where cd.chal_for2challr_head = lr.row_id and cd.chal_for2chal_head =@challen_head               
				  ---if @olddata =1 then old data, if 0 then new entry    
		 --select   @Addlr_payment_type2app_elm , @TO_PAY_row_id              
              
		if @Addlr_payment_type2app_elm = @TO_PAY_row_id --if topay__login branch debit ledger topay amt andcredit to chargheads              
		  begin    
		  if @olddata = 1     
		   begin              
		  insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
		   select  row_number() over(order by isnull(b.debitledger,0) asc) as row_num,              
			 isnull(b.debitledger,0) ,sum(charges_amount)                  
			 from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock) inner join TBL_CHALLEN_HEAD_SALES s               
			 on s.row_id = ccs.chal_for2chal_head inner join TBL_BRANCH_LINKING b  on b.branch_rowid =               
			 s.chal_createdby2branch                        
			 where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp              
			 group by  isnull(b.debitledger,0)              
			end    
		 else ---new gc   
		  begin    
			declare @CRLedger as int    
			set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')          
          
			insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
			 select  row_number() over(order by @CRLedger asc) as row_num,              
			   @CRLedger ,sum(charges_amount)                  
			   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)     
			   where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp              
          
		   end    
    
			 set @nchrgCounts = isnull((select count(*) from @aChrgeRowIds),0);               
              
			 insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
			select  row_number() over(order by crgh.chrg_income2ledger asc) +@nchrgCounts as row_num,              
			crgh.chrg_income2ledger ,              
			sum(charges_amount)                                             
			from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                  
			inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                  
			where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm not in ( @booking_bp)              
			group by crgh.chrg_income2ledger               
                
                
			set @nchrgCounts = (select count(*) from @aChrgeRowIds);               
              
			--select * from @aChrgeRowIds              
			--select @nchrgCounts              
		   end              
		 else          --paid    
              
		   begin               
               
		   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                        
			 select  row_number() over(order by crgh.chrg_income2ledger asc) as row_num,              
			 crgh.chrg_income2ledger ,sum(charges_amount)                                             
			 from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                  
			 inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                  
			 where ccS.chal_for2chal_head=@challen_head group by crgh.chrg_income2ledger               
            
         
		  set @nchrgCounts = @@rowcount;               
		   end              
              
                 
                
              
                                                   
		   set @nchrgIndex = 1;                                                  
              
		while (@nchrgIndex <= @nchrgCounts)                                                   
		   begin                                                    
			Declare @chrgAmtvd float;                                                  
                     
		   --select @nchrgIndex,@nchrgCounts,1111 as ttt              
			select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                
			 update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
			 select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                             
			  set @chrgAmtvd =0               
			  set @voucherdetail2ledgers =0              
              
		   select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds               
		   where chrg_index=@nchrgIndex                       
                 
		   if(@chrgAmtvd > 0)                                          
			 begin                                          
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
			values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
                  
			end              
				 set @nchrgIndex=@nchrgIndex+1;                
			--select 'vv' as vv ,@vmaster_row_id               
		   end                                                  
                                                  
			--charge insert end                                                  
                                                  
		   --credit part end                            
                                    
			 set @nchalIndex=@nchalIndex+1;                                     
		   end                                    
                                    
                                        
                                    
		 --Psting part End---           
         
            
		 exec lgt_sp_extended_postSaveSettlementEntity             
			 @settHead = @settHead,            
			 @isNew = @isNew ,               
			 @LoginBranchID = @LoginBranchID,              
			 @finYearID = @finYearID,         
			 @sJsonEntity = '';            
             
        
end                                    
 --$$$$$$$$$$$ FINAL  $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$                             
end                 
              
    go
     
create proc [dbo].[lgt_drs_CashinvoicePosting_revert]                          
                       
@sAddedGCRowIds int-- =812421947                     
as                        
begin                       
        begin try              
DECLARE                       
@LoginBranchID int ,                      
@tdate datetime,                      
@LoginAccountID int,                      
@BookingAmount float=0,                   
@LRpaytype int,                      
@LoginDeptID int ,                      
@LoginUserID int ,                      
@_f_object_id int =20  ,                      
@vmaster2vouchertype int ,                      
@lr_id varchar(20),                        
@debitLedgerrowid int,                    
@vch_remarks   varchar(200)   ,                                                        
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int       ,@lrfmcust  int        
                  
                      
 select @tdate = creation_dt,@LoginBranchID = lr_frm2branch,@LoginAccountID = lr_created_for2account                      
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                      
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch  
	, @lrfmcust = lr_franchise2bus_cust                
 , @olddata =isnull( lr_chrg2chrg_tmpl,0) -- 0 for new data.. 1 for old (before migrtion) data               
 from tbl_lr_head  where row_id = @sAddedGCRowIds                        
                
  if @olddata =1 -- for old data logic              
  begin              
 goto NoPosting              
  end              
      
           
   Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)        
        
              
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');                   
 declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                    
 declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                    
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                    
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                   
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                   
                      
 select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                      
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                      
                       
          
 begin                      
       
	
              
  declare @chrowid int                       
 select @chrowid = ( select top 1 chal_for2chal_head from TBL_CHALLEN_DETAILS_SALES   with(nolock) 
			  where chal_for2challr_head = @sAddedGCRowIds group by chal_for2chal_head)
			                        
 if    @chrowid >0                                           
   begin                    
    delete from TBL_CHALLEN_HEAD_SALES where row_id = @chrowid   and row_id >0                    
    delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head = @chrowid  and row_id >0                    
    delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head = @chrowid and row_id >0                     
  end                
  end
  
   NoPosting:              
   END TRY                                                                                                                          
  BEGIN CATCH                                                                                     
    PRINT ERROR_MESSAGE();                                                                                                           
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                                                                              
   DECLARE @ErrorSeverity INT;                                                                                                                    
   DECLARE @ErrorState INT;                                                                                                                                                                                
   DECLARE @Errornumber1 INT;                 
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                             
   DECLARE @loguserid nvarchar(120);                                                                                          
                                                                                                      
 SELECT                                                                                                                                                                                 
  @ErrorMessage = ERROR_MESSAGE(),                                                                                                                         
  @ErrorSeverity = ERROR_SEVERITY(),                                                                                                                                    
  @ErrorState = ERROR_STATE(),                    
  @Errornumber1 =  ERROR_NUMBER() ,                                                                                           
  @ErrorSP=ERROR_PROCEDURE(),                                                                                                                                                                           
  @Errorline=ERROR_LINE(),                                                                                                                                 
  @loguserid=11                                              
        
  INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',257,'POST','POST'                                            
                                                      
                                                                                                                                                             
  END CATCH                     
 end 
  go



          
      
CREATE Proc [dbo].[lgt_sp_postSaveLAREntity]                                    
( @LARHeadID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int)                                  
            
              
               
as                                      
Begin               
 declare @lar_numer varchar(250)          
    declare @GDMDELIVERY int;          
 select @GDMDELIVERY=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='DELIVERY_TYPE' and b.elm_ref='DIRECT_DELIVERY'          
          
 Declare @Lr_Ops_UNLOADED int,@Lr_Ops_CROSSING int,@Lr_Ops_DELIVERED int          
select @Lr_Ops_UNLOADED=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='LR_OPS_STATUS' and b.elm_ref='UNLOADED'          
          
          
          
 select @Lr_Ops_CROSSING =b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='LR_OPS_STATUS' and b.elm_ref='CROSSING'          
          
  select @Lr_Ops_DELIVERED=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='LR_OPS_STATUS' and b.elm_ref='DELIVERED'          
          
 Declare @GDM_Ops_GDM_STATUS_CLOSED int,@GDM_Ops_UNLOADING int          
select @GDM_Ops_UNLOADING=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='GDM_OPS_STATUS' and b.elm_ref='UNLOADING'          
          
 select @GDM_Ops_GDM_STATUS_CLOSED=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='GDM_OPS_STATUS' and b.elm_ref='GDM_STATUS_CLOSED'          
        
 print @GDM_Ops_GDM_STATUS_CLOSED        
 print @GDM_Ops_UNLOADING        
          
 Declare @LHS_DISPATCHED int,@LHS_STATUS_CLOSED int          
select @LHS_DISPATCHED=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='LHS_STATUS' and b.elm_ref='LHS_DISPATCHED'          
          
 select @LHS_STATUS_CLOSED=b.row_id from tbl_app_list a inner join TBL_APP_LIST_ELM b on a.row_id=b.list_elm2app_list          
 and a.list_ref='LHS_STATUS' and b.elm_ref='LHS_STATUS_CLOSED'          
          
declare @lar_lhs2lhs_head int,@lar_gdm2gdm int,@is_edit int;          
          
select @lar_lhs2lhs_head=lar_lhs2lhs_head,@lar_gdm2gdm=lar_gdm2gdm,@is_edit=is_edit from tbl_lar_head where row_id=@LARHeadID          
     
 declare @lhs_final_br2branch int,  @veh_no2vehicle_master int          
   select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@lar_lhs2lhs_head     
    
  if @isNew=1          
  begin          
           
  EXEC lgt_sp_GetLARNumber @LoginBranchID,@lar_numer output                    
                    
update tbl_lar_head set lar_numer=@lar_numer , SaveThrAngularPage =1 where row_id=@LARHeadID            
          
 declare @LRTable table(                              
Id int primary key,                              
Gdm_det_rowId int,          
lr_del_type2app_elm int          
                             
)            
declare @nnnLRCounts int = 0, @nnnLRIndex int = 0           
insert into @LRTable (Id,Gdm_det_rowId,lr_del_type2app_elm)                              
select ROW_NUMBER() over( order by lar_details2lar_head asc) AS Id,lar_details2gdm_details ,lar_details_del_type2app_elm                             
from TBL_LAR_DETAILS where lar_details2lar_head=@LARHeadID          
       
set @nnnLRCounts=@@rowcount;                              
set @nnnLRIndex = 1;            
          
 while (@nnnLRIndex <= @nnnLRCounts)      
   begin           
   declare @lr_head int;    
    declare @Gdm_det_rowId int;    
   declare @lr_del_type2app_elm int;          
     declare @lr_to2branch int;          
   select @Gdm_det_rowId=Gdm_det_rowId,@lr_del_type2app_elm=lr_del_type2app_elm from @LRTable where Id=@nnnLRIndex      
       
   select @lr_head= lr_dispatched2lr_head from TBL_GDM_DETAILS where row_id=@Gdm_det_rowId    
           
   select top 1 @lr_to2branch=lr_to2branch from TBL_LR_HEAD where row_id=@lr_head          
   if(@GDMDELIVERY=@lr_del_type2app_elm)          
   begin          
   update TBL_LR_HEAD set lr_ops_status2app_elm=@Lr_Ops_DELIVERED , lr_current_br2site = @LoginBranchID
     where row_id=@lr_head          
   end          
   else if(@lr_to2branch=@LoginBranchID)          
   begin          
   update TBL_LR_HEAD set lr_ops_status2app_elm=@Lr_Ops_UNLOADED, lr_current_br2site = @LoginBranchID where row_id=@lr_head          
   end          
   else          
   begin          
   update TBL_LR_HEAD set lr_ops_status2app_elm=@Lr_Ops_CROSSING, lr_current_br2site = @LoginBranchID where row_id=@lr_head          
   end   
   


          
   set @nnnLRIndex=@nnnLRIndex+1;             
   end          
          
   update TBL_GDM_HEAD set gdm_status2app_elm=@GDM_Ops_UNLOADING where row_id=@lar_gdm2gdm          
   if  not exists (select top 1 a.row_id from TBL_LHS_DET a          
   inner join TBL_GDM_HEAD b on a.lhs_gdm2gdm_head=b.row_id          
   inner join TBL_APP_LIST_ELM c on c.row_id=b.gdm_status2app_elm          
   where a.lhs_det2lhs_head=@lar_lhs2lhs_head and b.gdm_to_br2branch=@LoginBranchID
   and c.row_id not in (@GDM_Ops_UNLOADING,@GDM_Ops_GDM_STATUS_CLOSED))          
   begin          
   update TBL_LHS_HEAD set lhs_status2app_elm=@LHS_DISPATCHED where row_id=@lar_lhs2lhs_head 
   if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID)     
begin
 if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID and dispatched_datetime is null)  
 begin
update tbl_LHS_route_seq set dispatched_datetime=GETDATE() where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID 

declare   @veh_no2vehicle_masterdisp int          
   select top 1 @veh_no2vehicle_masterdisp=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@lar_lhs2lhs_head

  Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARD int;    
   Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt varchar(50);    
  select top 1 @VehicleStatusVEH_IN_TRANSIT_DSBOARD=e.row_id,@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='VEH_IN_TRANSIT_DSBOARD';     
    
 update TBL_VEHICLE_MASTER set     
                               
                               
 TransitStatus=@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt,                            
 veh_status2app_list_elm=@VehicleStatusVEH_IN_TRANSIT_DSBOARD 
 where ROW_ID = @veh_no2vehicle_masterdisp 
 end
end  
          
   end        
        
     
   if  not exists (select top 1 a.row_id from TBL_LHS_DET a          
   inner join TBL_GDM_HEAD b on a.lhs_gdm2gdm_head=b.row_id          
   inner join TBL_APP_LIST_ELM c on c.row_id=b.gdm_status2app_elm          
   where a.lhs_det2lhs_head=@lar_lhs2lhs_head  and c.row_id not in (@GDM_Ops_UNLOADING,@GDM_Ops_GDM_STATUS_CLOSED))          
   begin     
       Declare @lhs_status2app_elm int;       
     select top 1  @lhs_status2app_elm=lhs_status2app_elm from  TBL_LHS_HEAD  where row_id=@lar_lhs2lhs_head     
  if @lhs_status2app_elm <> @LHS_STATUS_CLOSED    
  begin    
    update TBL_LHS_HEAD set lhs_status2app_elm=@LHS_STATUS_CLOSED where row_id=@lar_lhs2lhs_head     
  Declare @VehicleStatusReadyForLoading int;    
   Declare @VehicleStatusReadyForLoadingtxt varchar(50);    
  select top 1 @VehicleStatusReadyForLoading=e.row_id,@VehicleStatusReadyForLoadingtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='ReadyForLoading';     
    
 update TBL_VEHICLE_MASTER set     
 VecicleBranch2lhs_Head=null,                                
 vehicledriver2contact=null,                                
 row_id2lhs_Head= null,                                
 TransitStatusDate=null,                                
 TransitStatus=@VehicleStatusReadyForLoadingtxt,                            
 veh_status2app_list_elm=@VehicleStatusReadyForLoading ,
  vehicle2branch=null
 where ROW_ID = @veh_no2vehicle_master      
 end      
   end    
    
 end         
       
      

 declare @LRPODTable table(                              
Id int primary key,                              
Gdm_det_rowId int,          
lr_del_type2app_elm int          
                             
)            
declare @nnnPODLRCounts int = 0, @nnnPODLRIndex int = 0           
insert into @LRPODTable (Id,Gdm_det_rowId,lr_del_type2app_elm)                              
select ROW_NUMBER() over( order by lar_details2lar_head asc) AS Id,lar_details2gdm_details ,lar_details_del_type2app_elm                             
from TBL_LAR_DETAILS where lar_details2lar_head=@LARHeadID and IsPodUpload=1        
       
set @nnnPODLRCounts=@@rowcount;                              
set @nnnPODLRIndex = 1;            
          
 while (@nnnPODLRIndex <= @nnnPODLRCounts)                                           
   begin           
   declare @PODlr_head int;    
    declare @PODGdm_det_rowId int;    
   declare @PODlr_del_type2app_elm int;          
              
   select @PODGdm_det_rowId=Gdm_det_rowId,@PODlr_del_type2app_elm=lr_del_type2app_elm from @LRPODTable where Id=@nnnPODLRIndex      
       
   select @PODlr_head= lr_dispatched2lr_head from TBL_GDM_DETAILS where row_id=@PODGdm_det_rowId  
   
   if exists (select top 1 row_id from TBL_LR_HEAD where ISNULL(is_pod_upload,0)=0 and row_id=@PODlr_head)
   begin
    update TBL_LR_HEAD set is_pod_upload=1 ,pod_upload_dt=GETDATE() where  row_id=@PODlr_head
	Declare @POD_Details_Status int
	select @POD_Details_Status=a.row_id from tbl_app_list_elm a with(nolock)
	join tbl_app_list b with(nolock) on a.list_elm2app_list=b.row_id
	where elm_ref ='RECEIVED' and	list_ref=	'POD_STATUS'

	declare @ds_numer varchar(250)
	EXEC lgt_sp_GetDSNumber @LoginBranchID,@ds_numer output  
	
	declare @Ds_head_RowId int                          
	SELECT @Ds_head_RowId=NEXT VALUE FOR seq_ds_head; 
	declare @POD_DETAILS_RowId int                          
	SELECT @POD_DETAILS_RowId=NEXT VALUE FOR seq_pod_details; 
	insert into TBL_DS_HEAD (row_id,ds_date,ds_id,ds_head2branch,ds_head2bus_acc,ds_head2bus_dept)
	values(@Ds_head_RowId,GETDATE(),@ds_numer,@LoginBranchID ,@LoginAccountID,@LoginDeptID)
	insert into TBL_POD_DETAILS (row_id,pod_lr2lr_head,pod_status2app_elm,pod_details2ds_head,pod_date,is_settled)
	values(@POD_DETAILS_RowId,@PODlr_head,@POD_Details_Status,@Ds_head_RowId ,GETDATE(),1)

	

   end
           
   

          
   set @nnnPODLRIndex=@nnnPODLRIndex+1;             
   end 

      
	  update TBL_LAR_DETAILS  set lar_details2gdm_head = (select  gdm_det2gdm_head from TBL_GDM_DETAILS where row_id = lar_details2gdm_details
	  )where  lar_details2lar_head =@LARHeadID --- as lar_details2gdm_head not updating from framework . for now updating from save sp.

	   


 if @is_edit=1          
 begin          
    update TBL_GDM_HEAD set gdm_status2app_elm=@GDM_Ops_GDM_STATUS_CLOSED where row_id=@lar_gdm2gdm          
 end    
 --Generate Case for short qty
 exec lgt_sp_generateCase @LARHeadID, 'LAR', 'SHORT'
       
End 

 go


          
      
 -- [lgt_sp_SelectedGcForCashInvoice]   2684809
              
          
CREATE Procedure [dbo].[lgt_sp_SelectedGcForCashInvoice](                                                  
 @LRID int                                           
)                                                   
as                                                  
begin try                          
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                    
   Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                
                                           
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'              
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'             
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'            
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'          
				   declare @lr_chrg_bp2app_elm int;                            
	select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                             
	 Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;                
                                            
         select top 1 @TO_PAY_Row_ID=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'            
   select top 1 @PAID_Row_Id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='PAID'        
             
  select top (1)                                                  
   a.row_id as Code, a.lr_id as Text,                             
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                            
   b.elm_ref as LrStatus,                           
   a.lr_ops_status2app_elm as LrStatusID,                           
   d.branch_name as LrToBranch,                             
   e.cust_name as LrConsignee, f.cust_name as LrConsinor,                                                  
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                                   
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                                  
   '0' as LrDeliveryArea,                                                  
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                                   
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                                  
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                                  
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                              
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                              
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                                    
                                
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then 
			(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock)
															where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)             
															and lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                              
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then 
			(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) 
															where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 
																and lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                              
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                            
  else 0                            
  end as 'BookingAmount' ,                                 
                             
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                                  
  0 as BillingPartyStateID,j.branch_name as LrFromBranch,cast(0 as float) as Deduction,cast(0 as float) as TDS                     
  FROM tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , 
		tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , 
		tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock),tbl_branch CB  with(nolock)     
  where a.lr_ops_status2app_elm = b.row_id                                                  
  and   a.lr_to2branch = d.row_id                                                   
  and   a.lr_con2bc_cust = e.row_id                                                  
  and   a.lr_cor2bc_cust = f.row_id                                   
  and   a.lr_frm2branch = j.row_id                   
  and a.lr_current_br2site=CB.row_id                
  and a.row_id=@LRID          
              
              
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch; 
 go




          
  -- [lgt_sp_getLARList] '268436477'   , '%', 1
CREATE Proc [dbo].[lgt_sp_getLARList]              
( @nLoginBranch int,                    
 @sUmbrellaSearchText varchar(30),                    
 @lIsShowOpenLARList bit)              
as              
begin              
              
select top 1000 TH.row_id as RowId,TH.lar_numer as LARNo,TH.create_dt as CreateDate,        
isnull(UNL.fname+' '+UNL.lname,'Not Available')   as Unloader, GH.gdm_id as GDMNo,        
isnull(TBC.cust_name,'Not Available')   as Supervisor ,
(select Lhs_no from TBL_LHS_HEAD where row_id = th.lar_lhs2lhs_head) LhsNo,
(select rto_no from TBL_VEHICLE_MASTER where row_id = gh.gdm_vehicle2vehicle) VehicleNo
from TBL_LAR_HEAD TH with(nolock)   

inner join TBL_GDM_HEAD GH on GH.row_id=TH.lar_gdm2gdm        
   left outer join TBL_CONTACT UNL with(nolock) on TH.lar_unloader2contact=UNL.row_id           
left outer join TBL_BUS_CUST TBC with(nolock) on TH.lar_unloader2bus_cust=TBC.row_id            
where  isnull(savethrangularpage,0) =1  and TH.lar_created2branch=@nLoginBranch            
and  1 = case                    
   when @sUmbrellaSearchText ='%' then 1                    
   when TH.lar_numer like @sUmbrellaSearchText then 1                    
   else 0                    
  end              
   order by TH.create_dt desc;               
end 

 go

--[lgt_sp_getBookingChargesListByLR] 813285714
CREATE Proc [dbo].[lgt_sp_getBookingChargesListByLR]              
(@lr_row_id int)              
as              
begin            
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int            
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;           
   select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'        
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'       
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'      
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'      
 declare @lr_chrg_bp2app_elm int,@lr_chrg_bp2app_elm_text  varchar(150);                
select @lr_chrg_bp2app_elm=row_id,@lr_chrg_bp2app_elm_text=name from tbl_app_list_elm where elm_ref = 'BOOKING_BP'               
select c.title, c.chrg_code, c.row_id,ISNULL(LC.amount,0) as chrg_value,
@lr_chrg_bp2app_elm as Charge_Type_Code,                   
@lr_chrg_bp2app_elm_text as Charge_Type_Text  from TBL_LR_CHARGES lc with(nolock)           
          
inner join tbl_chrg_head c with(nolock) on c.row_id=LC.lr_chrg_hd2chrg_hd              
 where lr_chrg_hd2chrg_hd not in               
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)               
and LC.lr_chrg_item2lr_head =@lr_row_id              
--and lr_chrg_item2lr_head =a.row_id               
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm              
end 
 go



--lgt_sp_getDRSEntityGraph 1122334514                
--lgt_sp_getDRSEntityGraph 1122334514                  
CREATE Proc [dbo].[lgt_sp_getDRSEntityGraph]                      
(@DRSID int)                      
as                      
begin                      
                      
--select top 1 row_id as RowId,temposheet_no as DRSNo,drivername as drivername,createdatetime as EntryDate,tdate,ttime,remarks as Remark,contactno as DriverNumber,                      
--vendor2bus_Cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=vendor2bus_Cust) as VehicleVendor_Text,                      
--ts_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master with(nolock) where row_id=ts_vehicle2vehicle) as VehicleRtoNo_Text,                      
--ts_from2branch as CreatedByBranch_Code ,(select branch_name from tbl_branch with(nolock) where ts_from2branch = row_id) as CreatedByBranch_Text,                      
--ts_status2app_elm as DRSStatus_Code,(select name from TBL_APP_LIST_ELM with(nolock) where row_id=ts_status2app_elm) DRSStatus_Text,                      
--temposheet_superviser2contact as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=temposheet_superviser2contact) as Supervisor_Text,                      
--temposheet_loader2contact as Loader_Code,(select salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id=temposheet_loader2contact) as Loader_Text                      
                      
--from TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSID                      
                      
select top 1 row_id ,temposheet_no ,drivername ,createdatetime ,tdate,ttime,remarks ,contactno ,                      
vendor2bus_Cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=vendor2bus_Cust) as VehicleVendor_Text,                      
ts_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master with(nolock) where row_id=ts_vehicle2vehicle) as VehicleRtoNo_Text,                      
ts_from2branch as CreatedByBranch_Code ,(select branch_name from tbl_branch with(nolock) where ts_from2branch = row_id) as CreatedByBranch_Text,                      
ts_status2app_elm as DRSStatus_Code,(select name from TBL_APP_LIST_ELM with(nolock) where row_id=ts_status2app_elm) DRSStatus_Text,                      
temposheet_superviser2contact as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=temposheet_superviser2contact) as Supervisor_Text,                      
temposheet_loader2contact as Loader_Code,(select salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id=temposheet_loader2contact) as Loader_Text                      
,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills
from TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSID                      
                      
                      
--select row_id,ts_det2ts_head,ts_det2lr_head,linked_dt,walkin_partyname,ts_challen2challen_head,                      
--LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
--(select name from TBL_APP_LIST_ELM with(nolock) where row_id=LR_OPS_STATUS2APP_ELM) DocumentStatus_Text                      
--from TBL_TEMPOSHEET_DET with(nolock) where ts_det2ts_head=@DRSID                  
                  
select a.row_id,a.ts_det2ts_head,a.ts_det2lr_head,a.linked_dt,a.walkin_partyname,a.ts_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
CDS.BookingAmount as BookingAmount,CDS.AdditionalCharges,CDS.CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
ISNULL(CDS.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm,l.lr_id as LrText      
                 
from TBL_TEMPOSHEET_DET a with(nolock)                  
inner join TBL_TEMPOSHEET_HEAD TH on TH.row_id= a.ts_det2ts_head              
inner join tbl_lr_head l  with(nolock) on a.ts_det2lr_head=l.row_id                   
--inner join TBL_CHALLEN_HEAD_SALES CHS on CHS._f_row_id=a.ts_det2ts_head                  
--and CHS._f_obj_id=269                  
inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2challr_head=a.ts_det2lr_head              
--inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2chal_head=CHS.row_id              
inner join TBL_CHALLEN_HEAD_SALES CHS on CHS.row_id=CDS.chal_for2chal_head               
and CHS._f_row_id= @DRSID                 
and CHS._f_obj_id=269              
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.ts_det2ts_head=@DRSID                  
union            
select a.row_id,a.ts_det2ts_head,a.ts_det2lr_head,a.linked_dt,a.walkin_partyname,a.ts_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
0 as BookingAmount,0 as AdditionalCharges,0 as CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
0 as last_lr_ops_status2app_elm,l.lr_id as LrText                       
from TBL_TEMPOSHEET_DET a with(nolock)                  
inner join TBL_TEMPOSHEET_HEAD TH on TH.row_id= a.ts_det2ts_head              
inner join tbl_lr_head l  with(nolock) on a.ts_det2lr_head=l.row_id                   
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.ts_det2ts_head=@DRSID            
and not exists(select top 1 * from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=a.ts_challen2challen_head)            
                      
                       
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head,_f_row_id           
from TBL_CHALLEN_CHARGES_SALES with(nolock) where Exists (select row_id from TBL_CHALLEN_HEAD_SALES with(nolock)           
where _f_row_id=@DRSID and _f_obj_id='269' and TBL_CHALLEN_CHARGES_SALES.chal_for2chal_head=TBL_CHALLEN_HEAD_SALES.row_id)           
order by chal_for2challr_head asc                     
                      
select row_id,amount,ts_purchase_chrg2ts_head,ts_purchase_chrg2chrg_head from TBL_TS_PURCHASE_CHARGES with(nolock)           
where ts_purchase_chrg2ts_head=@DRSID                      
                      
End     
 go

  
  -- lgt_sp_GetSettlementList '268437109','%',0    
CREATE Procedure [dbo].[lgt_sp_GetSettlementList]        
 @nLoginBranch int,        
 @sUmbrellaSearchText varchar(30),        
 @lIsShowOpenSetList bit         
as        
begin        
 select top 200        
  a.row_id as RowId, a.settlement_no as SettlementNo, format(a.create_dt, 'dd/MM/yyyy') as CreateDate,
        
 case       
 when settlement_by=1 then 'Temposheet'      
 when settlement_by=2 then 'GC Wise'      
 when settlement_by=3 then 'Party Wise'      
 else ''      
 end as SettlementBy      
 ,( case when  isnull(isFinal,0)=0 then 'No' else 'Yes' end) as isfinal   
 ,b.temposheet_no as drsno   
 
 from tbl_Settlement_Head a       
       left join TBL_TEMPOSHEET_HEAD b on a.set_for2ts_head=b.row_id
 where      a.SaveThrAngularPage =1 and
 a.set_createdby2branch=@nLoginBranch    
 and 1 = case        
			when @sUmbrellaSearchText ='%' then 1        
			when a.settlement_no like @sUmbrellaSearchText then 1        
			when b.temposheet_no like @sUmbrellaSearchText then 1        
         
			else 0        
			end   
  and 1= (case when  @lIsShowOpenSetList = 1 and isnull(isFinal,0)=0 then 1
			   when @lIsShowOpenSetList = 0 and   isFinal=1 then 1 else 0 
		  end)
 order by a.row_id desc;        
end;        
 go



-- lgt_sp_getDRSList 268436480, '%',0
CREATE Proc [dbo].[lgt_sp_getDRSList]        
( @nLoginBranch int,              
 @sUmbrellaSearchText varchar(30),              
 @lIsShowOpenDRSList bit)        
as        
begin        
        declare @nSettlled int =0;
		select @nSettlled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS',  'SETTLED' )

select top 200 TH.row_id as RowId,TH.temposheet_no as TemposheetNumber, 
format(TH.createdatetime, 'dd/MM/yyyy')  as CreateDate,
VM.rto_no as RTONO, isnull(TBC.cust_name,'Not Available')   as Supervisor  
,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills
from TBL_TEMPOSHEET_HEAD TH with(nolock)        
inner join tbl_vehicle_master VM with(nolock) on th.ts_vehicle2vehicle=VM.row_id        
left outer join TBL_BUS_CUST TBC with(nolock) on TH.vendor2bus_Cust=TBC.row_id      
where TH.ts_from2branch=@nLoginBranch        AND isnull(Savethrangularpage,0)=1  
and  1 = case              
   when @sUmbrellaSearchText ='%' then 1              
   when TH.temposheet_no like @sUmbrellaSearchText then 1              
   else 0              
  end     
and 1 = case when @lIsShowOpenDRSList = 1 and th.ts_status2app_elm <> @nSettlled then 1
					when @lIsShowOpenDRSList = 0 and th.ts_status2app_elm = @nSettlled then 1
					else 0 end
   order by th.row_id  desc;         
end    
   go
 

CREATE Procedure [dbo].[lgt_sp_IsApplyContractToSettlement] (
	@nDrsRowId int
)
as    
begin
	declare @dFreightAmount float = 0.0, @lRetValue bit = 0;
	declare @lApplyContractAsPerAppVar bit = (
		select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'ISCOMPUSORYTSHAMALIANDDOORDEL'
		);
	set @lApplyContractAsPerAppVar = isnull(@lApplyContractAsPerAppVar,1);

	set @dFreightAmount = (
	select top 1 b.amount
	from tbl_ts_purchase_charges b, tbl_temposheet_head a, tbl_chrg_head c
	where ts_purchase_chrg2ts_head = a.row_id
	and   b.ts_purchase_chrg2chrg_head = c.row_id
	and   a.row_id = @nDrsRowId
	and   c.chrg_code = '@FRT'
	);

	set @dFreightAmount = isnull(@dFreightAmount,0);
	set @lRetValue = (select case when @dFreightAmount = 0 then 1 when @dFreightAmount > 0 then @lApplyContractAsPerAppVar else 1 end);

	select case when @lRetValue = 1 then 'true' else 'false' end as ApplySettlementContract;
end;

 go



  
--lgt_sp_GetTemposheet 1122334489,'268435724'          
          
CREATE Procedure [dbo].[lgt_sp_GetTemposheet]                 
( @TemposheetId int,@sLoginBranchRowId int)              
as              
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);              
              
 select                
  CH.row_id,CH.challen_id, (isnull(CH.total_amount,0) +ISNULL(CH.CGST,0)+ISNULL(CH.SGST,0)+ISNULL(CH.IGST,0)) as TotalAmount,LH.lr_id,          
  (select elm_ref from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,
  LH.row_id as lr_head,    
  ISNULL(CH.total_amount,0) as WithoutGSTtotal_amount,ISNULL(CH.CGST,0) as CGST,ISNULL(CH.SGST,0) as SGST,ISNULL(CH.IGST,0) as IGST,
   (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = TD.chal_for2challr_head) as LrTotalWeight
 ,LH.lr_total_qty as LrQuantity,(select cust_name from tbl_bus_cust where row_id = LH.lr_con2bc_cust) as Consignee,
 (select name from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType
 from TBL_TEMPOSHEET_HEAD a with(nolock) 
	inner join TBL_CHALLEN_HEAD_SALES CH with(nolock)  on a.row_id=CH._f_row_id and CH._f_obj_id='269'          
	inner join TBL_CHALLEN_DETAILS_SALES TD with(nolock)   on TD.chal_for2chal_head=ch.row_id           
	inner join TBL_LR_HEAD LH with(nolock)   on LH.row_id=TD.chal_for2challr_head                        
 where a.row_id=@TemposheetId  and a.ts_from2branch =@nLoginBranchRowId;            
              
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;   
 go



 
      
-- --exec lgt_sp_SelectGcListAvailableForDRS_check 200,'%','','','268436378',''                                                
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForDRS_check_optimised]  
(                                                    
        
  @nTopRows int=200,                                                    
 @sUserSearchText varchar(30),                                                    
 @sUmbrellaSearchText varchar(30),                                                    
 @sExcludeRowIds varchar(2000),                                                    
 @sLoginBranchRowId varchar(15),                                                
 @sCustRowId varchar(15)                                            
                                                     
)                                                     
as   
 --declare      
 -- @nTopRows int=200,                                                    
 --@sUserSearchText varchar(30)='15%',                                                    
 --@sUmbrellaSearchText varchar(30),                                                    
 --@sExcludeRowIds varchar(2000),                                                    
 --@sLoginBranchRowId varchar(15)=268437109,                                                
 --@sCustRowId varchar(15)   =''                                         
                                                           
SET NOCOUNT ON; 
begin try                  
  
  
  declare            
  @nTopRows_Sniff int=@nTopRows,                                                    
 @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                    
 @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                    
 @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                    
 @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                                
 @sCustRowId_Sniff varchar(15)=@sCustRowId                              
                
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                      
   declare @fromdate as datetime = '04/01/2018'
  declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int                   
   select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'                  
   
   declare @ControllingBrWiseLR  int                                              
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                              
  
  declare @DELIVERED_Row_ID int,@CANCELLED_Row_ID int ,@DELIVERY_PLANNED_Row_ID int

 EXEC [Usp_Getapp_list_elm] 'GODOWN_DELIVERY', 'DELIVERY_TYPE',@GODOWNDELIVERY output
 EXEC [Usp_Getapp_list_elm] 'DELIVERED', 'LR_OPS_STATUS',@DELIVERED_Row_ID output
 EXEC [Usp_Getapp_list_elm] 'CANCELLED', 'LR_OPS_STATUS',@CANCELLED_Row_ID output
 EXEC [Usp_Getapp_list_elm] 'DELIVERY_PLANNED', 'LR_OPS_STATUS',@DELIVERY_PLANNED_Row_ID output
        

  declare @lrrowid as table (lrrowid int)
  delete from @lrrowid 

  if @ControllingBrWiseLR =0 

  begin 
	 insert into @lrrowid 
	  select  top (@nTopRows)    row_id from tbl_lr_head lr with (nolock) 
	  where lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)
	  and lr.lr_id like @sUserSearchText and lr.lr_to2branch = lr.lr_current_br2site
	  and convert (Date,lr.creation_dt)>=@fromdate

	    and 1= case                  
				 when @LR_IrrespectiveOfDelType='1'  then 1                 
				 when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                
				 else 0                  
				 end     

	end

 ELSE
 BEGIN
 
 insert into @lrrowid 
	  select  top (@nTopRows)    lr.row_id from tbl_lr_head lr with (nolock)
	  inner join  tbl_branch d  with(nolock) on d.row_id = lr.lr_to2branch
	  inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id
	  
	  where  lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)
	   and lr.lr_id like @sUserSearchText and d.rep_branch2branch=CB.rep_branch2branch
	     and convert (Date,lr.creation_dt)>=@fromdate
		 and 1= case                  
				 when @LR_IrrespectiveOfDelType='1'  then 1                 
				 when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                
				 else 0                  
				 end     
 END

 --select * from @lrrowid

if(@sCustRowId_Sniff='')              
begin              
                                             
  select    a.row_id as Code, a.lr_id as Text,                               
			cast(a.creation_dt as varchar(10)) as LrCreatedDate                              
			,f.cust_name as LrConsignee                         
            from tbl_lr_head a  with(nolock) 
			  inner join tbl_bus_cust f  with(nolock) on a.lr_con2bc_cust = f.row_id
			  inner join @lrrowid lrt    on lrt.lrrowid = a.row_id      
                                         
end              
else              
begin              
select top (@nTopRows)                                                    
   a.row_id as Code, a.lr_id as Text,                               
   f.cust_name as LrConsignee                                                    
                               
                                
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), 
  tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock)
  ,tbl_branch CB  with(nolock)   ,@lrrowid lrt  
                           
  where lrt.lrrowid = a.row_id and a.lr_ops_status2app_elm = b.row_id                                                    
  and   a.lr_payable2app_elm = c.row_id      
  and   a.lr_to2branch = d.row_id                                                     
  and   a.lr_con2bc_cust = e.row_id                                                    
  and   a.lr_cor2bc_cust = f.row_id                                     
  and   a.lr_frm2branch = j.row_id                  
  and a.lr_current_br2site=CB.row_id                
                 
      
              
  --and   1 = case                                                    
  --   when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                       
  
  --   when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                                                
  --   else 0                                                    
  --  end                   
--and 1= case                  
-- when @LR_IrrespectiveOfDelType='1'  then 1                 
-- when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                
-- else 0                  
-- end                  
--  and a.lr_id like @sUserSearchText_Sniff               
  and a.lr_cor2bc_cust=@sCustRowId_Sniff              
end              
                                                
SET NOCOUNT off;                                                  
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                    
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch; 
 go



          
      
  
            
        
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForCashInvoice_Check](                                                    
 @nTopRows int,                                                    
 @sUserSearchText varchar(30),                                                    
 @sUmbrellaSearchText varchar(30),                                                    
 @sExcludeRowIds varchar(2000),                                                    
 @sLoginBranchRowId varchar(15),                                                
 @sCustRowId varchar(15)                                                
                                                     
)                                                     
as                                                    
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                      
                                                    
  declare @LoginBranchControlingbranch  varchar(15)                                               
 set @LoginBranchControlingbranch='';                                              
 declare @ControllingBrWiseLR  varchar(15)                                               
  select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                              
  if @ControllingBrWiseLR ='1'                                              
  begin                                              
   select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                              
   print @LoginBranchControlingbranch;                                              
  end                                              
  else                                              
  begin                                              
  set @LoginBranchControlingbranch ='1'                                              
  end                                              
                             
               declare @lr_chrg_bp2app_elm int;                              
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                               
 --Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;                  
  --set @PAID_Row_Id=268435464;  set @TO_PAY_Row_ID=268435463;             
          
 declare @PAID_Row_Id int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_PAYMENT_TYPES'          
  and   b.elm_ref = 'PAID'          
 );          
          
 declare @TO_PAY_Row_ID int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_PAYMENT_TYPES'          
  and   b.elm_ref = 'TO_PAY'          
 );          
          
 declare @DELIVERED_Row_ID int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_OPS_STATUS'          
  and   b.elm_ref = 'DELIVERED'          
 );          
          
 declare @CANCELLED_Row_ID int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_OPS_STATUS'          
  and   b.elm_ref = 'CANCELLED'          
 );          
         
   declare @DELIVERY_PLANNED_Row_ID int = (        
  select b.row_id        
  from tbl_app_list_elm b, tbl_app_list a        
  where b.list_elm2app_list = a.row_id        
and   a.list_ref = 'LR_OPS_STATUS'        
  and   b.elm_ref = 'DELIVERY_PLANNED'        
 );    
          
  if(@sCustRowId ='')                
  begin                
  select top (@nTopRows)                                                    
     a.row_id as Code, a.lr_id as Text,                                     
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                    
    f.cust_name as LrConsignee
	,a.grand_total as GCamount                                    
 from tbl_lr_head a  with(nolock) , TBL_BRANCH j  with(nolock)            
   , tbl_branch d  with(nolock) ,  tbl_bus_cust f  with(nolock)  ,tbl_branch CB  with(nolock)                
  where                                                    
     a.lr_to2branch = d.row_id                                         
  and   a.lr_con2bc_cust = f.row_id                                     
  and   a.lr_frm2branch = j.row_id                 and a.lr_current_br2site=CB.row_id                  
  --and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')            
  and a.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)          
  and 1= case                  
  when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='0' and (a.lr_frm2branch = a.lr_current_br2site) then 1                  
     when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='1' and (j.rep_branch2branch=CB.rep_branch2branch) then 1                  
  when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1                  
     when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1                  
 else 0                  
 end                  
                  
 and   1 = case                                                    
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch with(nolock) where rep_branch2branch=@sLoginBranchRowId) or a.lr_current_br2site = @sLoginBranchRowId) then 1                                        


           
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId  then 1                                                
     else 0                                                    
    end                   
 and a.lr_id like @sUserSearchText                  
  end                 
  else                
  begin                
   select top (@nTopRows)                                                    
 a.row_id as Code, a.lr_id as Text,                                     
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                    
    f.cust_name as LrConsignee,a.grand_total as GCamount                                    
 from tbl_lr_head a  with(nolock) , TBL_BRANCH j  with(nolock),            
  tbl_app_list_elm b  with(nolock) , tbl_branch d  with(nolock) ,  
  tbl_bus_cust f  with(nolock)  ,tbl_branch CB  with(nolock)                
                              
  where a.lr_ops_status2app_elm = b.row_id                                                    
                                                  
  and   a.lr_to2branch = d.row_id                                                     
                                                   
  and   a.lr_con2bc_cust = f.row_id                                     
  and   a.lr_frm2branch = j.row_id                     
  and a.lr_current_br2site=CB.row_id                  
        and a.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)              
    --and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')                   
  and 1= case                  
  when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='0' and (a.lr_frm2branch = a.lr_current_br2site) then 1                  
     when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='1' and (j.rep_branch2branch=CB.rep_branch2branch) then 1                  
  when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1                  
     when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1                  
 else 0                  
 end                  
                  
 and   1 = case                                                    
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch with(nolock) where rep_branch2branch=@sLoginBranchRowId) or a.lr_current_br2site = @sLoginBranchRowId) then 1                                         

  
    
      
        
          
           
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId  then 1                                                
     else 0                                                    
    end                   
 and a.lr_id like @sUserSearchText                 
 and a.lr_con2bc_cust=@sCustRowId                
  end                
                
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;   
 go

 CREATE Proc [dbo].[lgt_sp_DeleteCashInvoice]                    
@nEntityRowId int,@CancelNote varchar(50) , @ReturnVal int output                   
as                    
begin                    
Declare @Retval int,@f_obj_id int  
set @f_obj_id=1001  
set @Retval=0                  
if exists (select top 1 row_id from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId)                
begin    
if exists (select top 1 row_id from TBL_CHALLEN_DETAILS_SALES   where chal_for2chal_head=@nEntityRowId)                
begin   
declare @UNLOADED int  
select @UNLOADED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_OPS_STATUS' and elm_ref = 'UNLOADED'  
update tbl_lr_head set lr_ops_status2app_elm = @UNLOADED where row_id in (select  chal_for2challr_head from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head=@nEntityRowId)  
delete from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId   
end  
if exists (select top 1 row_id from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId)                
begin  
delete from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId  
end  
if exists(select top 1 row_id from TBL_VMASTER   where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id)                    
begin     
declare @vmaster_row_id int  
select @vmaster_row_id=row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id                    
                 
if exists(select top 1 row_id from TBL_VOUCHER_DETAIL  where voucherdetail2vmaster=@vmaster_row_id)                       
begin                      
delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id                              
end  
delete from  TBL_VMASTER  where row_id= @vmaster_row_id      
end    
declare @CANCELLED int  
select @CANCELLED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_OPS_STATUS' and elm_ref = 'CANCELLED'  
update tbl_challen_head_Sales set chal_status = @CANCELLED,reserv2=@CancelNote where row_id= @nEntityRowId  
  
set @Retval=1  
end                    
                   
set @ReturnVal= @Retval                    
end 
 go


 CREATE Procedure [dbo].[lgt_sp_postSaveUserEntity](    
   @nRowId int,    
   @lIsNewEntry bit,       
   @nLoginBranchRowId int,      
   @sFinancialYear varchar(4),       
   @sAddedRowIds varchar(3000),      
   @sDeletedRowIds varchar(3000),    
   @sJsonEntity varchar(max)    
)       
as    
begin     
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';    
   declare @sNewLhsNo varchar(20) = '';    
    
    
  select user_id from tbl_user1 where row_id =   @nRowId    
       
   goto Normal_Exit;    
    
Custom_Error_Exit:    
   throw 50001, @sCustomErrMsg, 0;    
    
Normal_Exit:    
    
end;    
 go






          
      
                
CREATE Proc [dbo].[lgt_sp_getCaseStatus]    
as    
begin    
select statusID as Code,status as Text from CaseStatus with(nolock)    
end

 go


CREATE Procedure [dbo].[lgt_sp_postSaveProduct](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
  
  
  select product_id from tbl_thead where row_id =   @nRowId  
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  
   go



  
           
CREATE Proc [dbo].[lgt_sp_GetCashInvoiceNumber_ex]              
@LoginBrachID int , @nCount int, @CashInvoiceNumber varchar(15) output  ,  
@nBaseCounter int output,  @nserlen   int output, @sPrefix varchar(10)   output      
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)              
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
set @nserlen = cast(  @serlen as int)  ;  
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'              
              
if(@BranchWise='0')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +@nCount;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'1001',@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
set @nBaseCounter = @cntr;  
set @sPrefix = @centralCode;  
declare @nsrln int      
  
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+@nCount              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else               
begin              
Declare @BranchCode varchar(20);Declare @Bcntr int;              
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +@nCount;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'1001',@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)   
  
set @nBaseCounter = @Bcntr;  
set @sPrefix = @BranchCode;  
  
Declare @Bncntr int; set @Bncntr=@Bcntr+@nCount;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end              
set @CashInvoiceNumber= @InvNum     
  
  
end     

go



  

CREATE Procedure [dbo].[lgt_sp_postSavePreCntrEntity](  
   @nPreCntrHeadRowId int,  
   @lIsNewPreCntrEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(max),    
   @sDeletedRowIds varchar(max) 
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @Maxpre_contract_no varchar(20) = ''; 


      Set @Maxpre_contract_no=(Select  Max(pre_contract_no) from tbl_pre_Contract_head Where Convert(nvarchar(10),Format(created_date,'yyMM'))=Convert(nvarchar(10),Format(Getdate(),'yyMM')) )

	  if isnull(@Maxpre_contract_no,'') =''
		 begin
		 Set @Maxpre_contract_no=  Convert(nvarchar(10),Format(Getdate(),'yyMM')+'0001')
		 end
		 else
		 begin
		 set @Maxpre_contract_no=@Maxpre_contract_no+1
		 end

        Update  tbl_pre_Contract_head Set pre_contract_no =  @Maxpre_contract_no Where Row_Id=@nPreCntrHeadRowId And isnull(pre_contract_no,0)=0
		
		 goto Normal_Exit;  
  
  If(Select Count(*) from  tbl_pre_Contract_head Where row_id=@nPreCntrHeadRowId And Isnull(IsApproved,0)=1 ) >0
  begin
  Exec Sp_CreateCntrFromPreCntr  @nPreCntrHeadRowId
  end
   --print 'Updated GC counts - Added, Updated = ' + cast(@nAddedGcUpdated as varchar) + ' , ' + cast(@nDeletedGcUpdated as varchar);  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  
   go




CREATE Procedure [dbo].[lgt_sp_getCashMemoContractCharges](
   @sGcRowIds varchar(15),
   @nLoginBranchRowId int,
   @nPartyRowId int
)   
as
begin 
	declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @nContractTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_TYPES','SALES');
	declare @nFinalizedRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_STATUS','CONTRACT_FINALIZED');
	declare @sTodayDate varchar(10) = format(getdate(), 'yyyy/MM/dd');
	declare @nBranchToBranchRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_GEOGRAPHY','BRANCH_TO_BRANCHES');

	-- not used right now as only one GC send from top as parameter, to process and search contract charges/rates
	declare @aGcRowIds table (row_id int primary key);    
	
	declare @aContracts table (row_id int primary key, self_contract bit);
	declare @aGcItemPackingTypes table (row_id_combination varchar(50));
	declare @aGeoScopes_Initial table (cntr_row_id int, geo_scope_row_id int, mat_item2app_elm int, mat_pkg_type2app_elm int);
	
	--print 'Debug 01 ' + FORMAT(getdate(), 'HH:mm:ss.fff');		
	
	-- Qry#1 - Filter/limit contrat geo scopes linked to passed GC item and packing types only
	insert into @aGcItemPackingTypes
		select concat(cast(coreqry.item_row_id as varchar),'-',cast(coreqry.pkg_row_id as varchar))
		from (
		select distinct 
			b.lr_items2app_elm as item_row_id, b.lr_pkg_type2app_elm as pkg_row_id
		from tbl_lr_details b, tbl_lr_head a
		where b.lr_details2lr_head = a.row_id
		and   a.row_id = cast(@sGcRowIds as int)
		--and   a.row_id in (select row_id from @aGcRowIds)
		) coreqry;
	
	--select @nActiveRowId as ActiveRowId, @nContractTypeRowId as ContractTypeRowId, @nFinalizedRowId as FinalizedRowId, @sTodayDate as TodayDate;
	-- Qry#2 - limit geo scopes to activce self contracts
	if (@nPartyRowId > -1) 
		insert into @aContracts
			select distinct
				a.row_id, cast(0 as bit) as self_contract
			from tbl_cntr_head a, tbl_bus_cust b 
			where a.cntr_party2bus_cust = b.row_id 
			and   a.cntr_validstatus2app_elm = @nActiveRowId
			and   a.cntr_status2app_elm = @nFinalizedRowId
			and   a.cntr_type2app_elm = @nContractTypeRowId
			and  @sTodayDate between a.eff_dt and a.end_dt;
	else
		insert into @aContracts
			select distinct
				a.row_id, cast(isnull(self_contract, 0) as bit)
			from tbl_cntr_head a
			where a.cntr_validstatus2app_elm = @nActiveRowId
			and   a.cntr_status2app_elm = @nFinalizedRowId
			and   a.cntr_type2app_elm = @nContractTypeRowId
			and   isnull(self_contract, 0) = 1
			and  @sTodayDate between a.eff_dt and a.end_dt;	
	
	-- Qry#3 - Get geo scopes for logged in branch, item and packing types found on passed GC item details lines
	insert into  @aGeoScopes_Initial
		select 
			a.row_id as cntr_row_id, b.row_id as geo_scope_row_id, b.mat_item2app_elm, b.mat_pkg_type2app_elm
		from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
		where b.cntr_geo2cntr_head = a.row_id
		and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
		and   b.from_br2branch = @nLoginBranchRowId
		and   b.cntr_geo_type2app_elm = @nBranchToBranchRowId
		and   concat(cast(b.mat_item2app_elm as varchar),'-',cast(b.mat_pkg_type2app_elm as varchar)) in
				(select row_id_combination from @aGcItemPackingTypes);
					
	--select @@rowcount as geo_scopes_count;
	--print 'Debug 02 ' + FORMAT(getdate(), 'HH:mm:ss.fff');	
	
	-- Qry#4 - Get standard fields (from contract charges applicable to all 3 pages) linked to filtered geo scopes and charge tmpl
	select CoreQry.* from (
		select 
				b.row_id, a.geo_scope_row_id, a.mat_item2app_elm, a.mat_pkg_type2app_elm, right(c.chrg_code, 3) as chrg_code,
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
			and   b.chrg2chrg_head in (
				select c.row_id
				from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
				where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
				and   b.chrg_tmpl_det2chrg_head = c.row_id
				and   a.tml_id = 'LRCS')
		) CoreQry		 
		order by CoreQry.chrg_code, CoreQry.ChargeScopeTypeAsInt, CoreQry.input1;
		
		--print 'Debug 03 ' + FORMAT(getdate(), 'HH:mm:ss.fff');	
Normal_Exit:

end;

 go

CREATE Procedure [dbo].[lgt_sp_postSavePocEntity](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
  
  
  select doc_id from tbl_head where row_id =   @nRowId  
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  
   go


                
                  
CREATE Procedure [dbo].[lgt_sp_getCashMemoEntityGraph](                        
 @nEntityRowId int                        
)                         
as                        
begin                        
 select                          
  top 1 row_id,challen_id,create_dt,chal_for2bus_cust as Customer_Code,                      
  (select cust_name from TBL_BUS_CUST where row_id=a.chal_for2bus_cust) as Customer_Text,                      
  receiptmode2AppElm as ModeOfPayment_Code,                      
  (select name from tbl_app_list_elm where a.receiptmode2AppElm = row_id) as ModeOfPayment_Text,                       
  a.bank2ledger as Bank_Code,                      
  (select sub_name from tbl_ledgers where row_id=a.bank2ledger) as Bank_Text,                      
  transaction_id,transaction_date,chal_note,total_amount,CGST,SGST,IGST,UGST,TDS,Deduction,Total_Received_Amount,                      
  a.chal_createdby2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.chal_createdby2branch = row_id) as CreatedByBranch_Text,                       
    a.chal_createdfor2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.chal_createdfor2bus_acc = row_id) as CreatedForAccount_Text,                      
   a.chal_createdfor2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.chal_createdfor2bus_dept = row_id) as CreatedByDept_Text,                       
    a.chal_createdby2user as CreatedByUser_Code,(select login_id from tbl_user where a.chal_createdby2user = row_id) as CreatedByUser_Text,a.CGST,a.SGST,a.IGST,a.UGST,            
 a.chal_type2app_elm as CashType_Code,(select name from TBL_APP_LIST_ELM where row_id=a.chal_type2app_elm) as CashType_Text ,          
 ISNULL(isFinal,0) as isFinal          
 from TBL_CHALLEN_HEAD_SALES a                        
 where row_id = @nEntityRowId;                        
                         
 /*                         
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object                         
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.                        
 */                        
select a.row_id,a.chal_for2chal_head,a.chal_for2challr_head,cast(l.creation_dt as varchar(10)) as LrDate,                      
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                      
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                      
 l.lr_payment_type2app_elm as LrPaymentType_Code, l.lr_id as LrText,                     
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                      
BookingAmount,AdditionalCharges,CSAmount,RecievedAmount,TDS,Deduction,Receiver,ISNULL(a.CGST,0) as CGST,ISNULL(a.SGST,0) as SGST,ISNULL(a.IGST,0) as IGST, ISNULL(a.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm                     
from TBL_CHALLEN_DETAILS_SALES a                       
inner join tbl_lr_head l on a.chal_for2challr_head=l.row_id                      
where chal_for2chal_head=@nEntityRowId                      
                      
                      
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head  from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@nEntityRowId                      
                      
                      
                      
end;   

 go

CREATE Procedure [dbo].[lgt_sp_postSaveEmployeeEntity](  
    @nRowId INT,  
    @lIsNewEntry BIT,  
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),  
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),  
    @sJsonEntity VARCHAR(MAX)  
)  
AS  
BEGIN  
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';  
    DECLARE @sNewLhsNo VARCHAR(20) = '';  
  
    SELECT   
        Emp_Id   
    FROM   
        Employee   
    WHERE   
        Row_Id = @nRowId;  
  
    -- Add any specific post-save logic for the Employee entity here  
  
    GOTO Normal_Exit;  
  
Custom_Error_Exit:  
    THROW 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
    RETURN;  
END;
 go

CREATE Proc [dbo].[lgt_sp_getChargesList]            
as            
begin        
declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)        
select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BILLING_BP';        
        
        
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as Charge_Type_Code,           
@ChrgeTypeBPText as Charge_Type_Text,cast(0 as float) as chrg_value         
from TBL_CHRG_TMPL_DET a             
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id             
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head            
where tml_id ='LRCS'            
End   

 go

CREATE Procedure [dbo].[lgt_sp_getStockList]
    @nLoginBranch NVARCHAR(50),
    @sUmbrellaSearchText NVARCHAR(100),
    @lIsShowOpenStockList BIT
AS
BEGIN
    SET NOCOUNT ON;

    -- Mock data example
    SELECT
        1 AS RowId,
        'S001' AS StockId,
        'John Doe' AS Consignee,
        'Jane Smith' AS Consignor,
        'Warehouse A' AS [From],  
        'Store B' AS [To],        
        500.0 AS Weight,
        100 AS Quantity
    UNION ALL
    SELECT
        2 AS RowId,
        'S002' AS StockId,
        'Alice Brown' AS Consignee,
        'Bob Johnson' AS Consignor,
        'Factory X' AS [From],   
        'Retail Shop Y' AS [To], 
        750.0 AS Weight,
        150 AS Quantity;

    -- Adjust conditions and mock data as per your specific requirements
END
 go



CREATE Procedure [dbo].[lgt_sp_getDrsContractCharges](
   @sGcRowIds varchar(15),
   @nLoginBranchRowId int,
   @nPartyRowId int
)   
as
begin 
   declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
   declare @nContractTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_TYPES','SALES');
   declare @nFinalizedRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_STATUS','CONTRACT_FINALIZED');
   declare @sTodayDate varchar(10) = format(getdate(), 'yyyy/MM/dd');
   declare @nBranchToBranchRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_GEOGRAPHY','BRANCH_TO_BRANCHES');

   -- not used right now as only one GC send from top as parameter, to process and search contract charges/rates
   declare @aGcRowIds table (row_id int primary key);    
   
   declare @aContracts table (row_id int primary key, self_contract bit);
   declare @aGcItemPackingTypes table (row_id_combination varchar(50));
   
   --declare @aGeoScopes table (cntr_row_id int, geo_scope_row_id int, mat_item2app_elm int, mat_pkg_type2app_elm int);   
   declare @aGeoScopes table (
         cntr_row_id int, geo_scope_row_id int, 
         item_type_row_id int, item_type_text varchar(100),
         packing_type_row_id int, packing_type_text varchar(100)
      );
   
   --print 'Debug 01 ' + FORMAT(getdate(), 'HH:mm:ss.fff');    
   
   -- Qry#1 - Filter/limit contrat geo scopes linked to passed GC item and packing types only
   insert into @aGcItemPackingTypes
      select concat(cast(coreqry.item_row_id as varchar),'-',cast(coreqry.pkg_row_id as varchar))
      from (
      select distinct 
         b.lr_items2app_elm as item_row_id, b.lr_pkg_type2app_elm as pkg_row_id
      from tbl_lr_details b, tbl_lr_head a
      where b.lr_details2lr_head = a.row_id
      and   a.row_id = cast(@sGcRowIds as int)
      --and   a.row_id in (select row_id from @aGcRowIds)
      ) coreqry;
   
   --select @nActiveRowId as ActiveRowId, @nContractTypeRowId as ContractTypeRowId, @nFinalizedRowId as FinalizedRowId, @sTodayDate as TodayDate;
   -- Qry#2 - limit geo scopes to activce self contracts
   if (@nPartyRowId > -1) 
      insert into @aContracts
         select distinct
            a.row_id, cast(0 as bit) as self_contract
         from tbl_cntr_head a, tbl_bus_cust b 
         where a.cntr_party2bus_cust = b.row_id 
         and   a.cntr_validstatus2app_elm = @nActiveRowId
         and   a.cntr_status2app_elm = @nFinalizedRowId
         and   a.cntr_type2app_elm = @nContractTypeRowId
         and  @sTodayDate between a.eff_dt and a.end_dt;
   else
      insert into @aContracts
         select distinct
            a.row_id, cast(isnull(self_contract, 0) as bit)
         from tbl_cntr_head a
         where a.cntr_validstatus2app_elm = @nActiveRowId
         and   a.cntr_status2app_elm = @nFinalizedRowId
         and   a.cntr_type2app_elm = @nContractTypeRowId
         and   isnull(self_contract, 0) = 1
         and  @sTodayDate between a.eff_dt and a.end_dt; 
   
   -- Qry#3 - Get geo scopes for logged in branch, item and packing types found on passed GC item details lines
   insert into  @aGeoScopes
      select 
         a.row_id as cntr_row_id, b.row_id as geo_scope_row_id, 
         b.mat_item2app_elm as item_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_item2app_elm = row_id) as item_type_text,
         b.mat_pkg_type2app_elm as packing_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_pkg_type2app_elm = row_id) as packing_type_text         
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
      and   b.from_br2branch = @nLoginBranchRowId
      and   b.cntr_geo_type2app_elm = @nBranchToBranchRowId
      -- Pradeep 15-10-2024 any type will never come from GC item and packing type so any type contract geo scopes 
      -- will never get selected so removed this filter which is more coding optoimization then business logic
      --and   concat(cast(b.mat_item2app_elm as varchar),'-',cast(b.mat_pkg_type2app_elm as varchar)) in
      --      (select row_id_combination from @aGcItemPackingTypes);      

   --select @@rowcount as geo_scopes_count;
   --print 'Debug 02 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
   
   -- Qry#4 - Get standard fields (from contract charges applicable to all 3 pages) linked to filtered geo scopes and charge tmpl
   select CoreQry.* from (
      select 
            b.row_id, a.geo_scope_row_id, right(c.chrg_code, 3) as chrg_code,
            a.item_type_row_id as ItemType_Code, a.item_type_text as ItemType_Text, 
            a.packing_type_row_id as PackingType_Code, a.packing_type_text as PackingType_Text,
            case 
               when (a.item_type_text <> 'ANY_ITEM') and (a.packing_type_text <> 'ANY_PCK') then 1
               when (a.item_type_text = 'ANY_ITEM') and (a.packing_type_text <> 'ANY_PCK') then 2
               when (a.item_type_text <> 'ANY_ITEM') and (a.packing_type_text = 'ANY_PCK') then 3
               when (a.item_type_text = 'ANY_ITEM') and (a.packing_type_text = 'ANY_PCK') then 4
            end as item_packing_condition,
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
         from @aGeoScopes a, tbl_cntr_charge_scope_details b, tbl_chrg_head c   
         where b.cntr_chrge_det2cntr_geo_scope = a.geo_scope_row_id
         and   b.chrg2chrg_head = c.row_id
         and   b.chrg2chrg_head in (
            select c.row_id
            from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
            where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
            and   b.chrg_tmpl_det2chrg_head = c.row_id
            and   a.tml_id = 'LRCS')
      ) CoreQry       
      order by CoreQry.chrg_code, CoreQry.item_packing_condition, CoreQry.ChargeScopeTypeAsInt, CoreQry.input1;
      
      --print 'Debug 03 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
Normal_Exit:

end;

 go


CREATE Procedure [dbo].[lgt_sp_getProductList]      
 @nLoginBranch int=0,      
 @sUmbrellaSearchText varchar(30)='%',      
 @lIsShowOpenList bit  =1     
as      
begin 
 select top 1000      
  a.row_id,  
format(a.created_date, 'dd/MM/yyyy') as CreateDate,  
a.product_id,  
a.product_name,  
a.description,  
a.price,  
a.created_date,  
--a.modified_date ,
format(a.modified_date, 'dd/MM/yyyy') as ModifyDate,  

 --b.row_id,
		b.headId,
		b.OrderNumber,
		b.Remark 
 from  tbl_thead a left join tbl_tdetail b on a.row_id=b.headId     
 where     
   1 = case      
   when @sUmbrellaSearchText ='%' then 1      
   when a.product_id like @sUmbrellaSearchText then 1      
   else 0      
  end         
 order by a.created_date desc;      
end;      
 go



CREATE Procedure [dbo].[lgt_sp_getDrsSettlementContractCharges](
   @nDrsRowId int,
   @nLoginBranchRowId int
)   
as
begin 
   declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
   declare @nContractTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_TYPES','PURCHASE');
   declare @nFinalizedRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_STATUS','CONTRACT_FINALIZED');
   declare @sTodayDate varchar(10) = format(getdate(), 'yyyy/MM/dd');
   declare @nBranchToBranchRowId int = dbo.rwf_fn_getAppListElmRowId('CONTRACT_GEOGRAPHY','BRANCH_TO_BRANCHES');

   declare @aContracts table (row_id int primary key, self_contract bit);
   declare @aGcConsignees table (consignee_row_id int);
   declare @aGeoScopes table (
         cntr_row_id int, geo_scope_row_id int, 
         item_type_row_id int, item_type_text varchar(100),
         packing_type_row_id int, packing_type_text varchar(100)
      );
   declare @aDrsSettleChargeRowIds table (charge_row_id int);
   
   --print 'Debug 01 ' + FORMAT(getdate(), 'HH:mm:ss.fff');    
   
   -- Qry#1 - get Hamali and door delivery charge row ids
   insert into @aDrsSettleChargeRowIds
      select row_id from tbl_chrg_head 
      where chrg_code in ('@DDR','@HML'); 
   
   -- Qry#2 - Get cosignee list to Filter/limit contrat charges 
   insert into @aGcConsignees
      select distinct 
         c.lr_con2bc_cust
      from tbl_temposheet_head a, tbl_temposheet_det b, tbl_lr_head c
      where b.ts_det2ts_head = a.row_id
      and   b.ts_det2lr_head = c.row_id
      and   a.row_id = @nDrsRowId;     
   
   -- Qry#3 - limit geo scopes to activce self contracts
   insert into @aContracts
      select distinct
         a.row_id, cast(isnull(self_contract, 0) as bit)
      from tbl_cntr_head a
      where a.cntr_validstatus2app_elm = @nActiveRowId
      and   a.cntr_status2app_elm = @nFinalizedRowId
      and   a.cntr_type2app_elm = @nContractTypeRowId
      and   isnull(self_contract, 0) = 1
      and  @sTodayDate between a.eff_dt and a.end_dt; 

   -- Qry#4 - geo scopes linked to login branch and branch to branch geo scopes only
   insert into @aGeoScopes
      select 
         a.row_id as cntr_row_id, b.row_id as geo_scope_row_id,
         b.mat_item2app_elm as item_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_item2app_elm = row_id) as item_type_text,
         b.mat_pkg_type2app_elm as packing_type_row_id, 
            (select elm_ref from tbl_app_list_elm where b.mat_pkg_type2app_elm = row_id) as packing_type_text         
      from @aContracts a, tbl_cntr_geo_scope b, tbl_cntr_geo_scope_details c
      where b.cntr_geo2cntr_head = a.row_id
      and   c.cntr_geo_scp_det2cntr_geo_scp = b.row_id
      and   b.from_br2branch = @nLoginBranchRowId
      and   b.cntr_geo_type2app_elm = @nBranchToBranchRowId;
   
   -- Qry#5 - Get standard fields (from contract charges applicable to all 3 pages) linked to filtered geo scopes and charge tmpl
   select CoreQry.* from (
      select 
            b.row_id, a.geo_scope_row_id, right(c.chrg_code, 3) as chrg_code, d.cntr_cone2bus_cust as consignee_row_id,
            a.item_type_row_id as ItemType_Code, a.item_type_text as ItemType_Text, 
            a.packing_type_row_id as PackingType_Code, a.packing_type_text as PackingType_Text,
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
         from @aGeoScopes a, tbl_cntr_charge_scope_details b, tbl_chrg_head c, tbl_cntr_consgnee_det d   
         where b.cntr_chrge_det2cntr_geo_scope = a.geo_scope_row_id
         and   b.chrg2chrg_head = c.row_id
         and   d.cntr_consgnee_det2cntr_chrge_det = b.row_id
         and   d.cntr_cone2bus_cust in (select consignee_row_id from @aGcConsignees)
         and   b.chrg2chrg_head in (select charge_row_id from @aDrsSettleChargeRowIds)
      ) CoreQry       
      order by CoreQry.chrg_code, CoreQry.ChargeScopeTypeAsInt, CoreQry.ItemType_Code, CoreQry.PackingType_Code, CoreQry.input1;

      --print 'Debug 03 ' + FORMAT(getdate(), 'HH:mm:ss.fff'); 
Normal_Exit:

end;

 go
-- lgt_sp_getpocEntityGraph 44
CREATE Procedure [dbo].[lgt_sp_getProductEntityGraph](  
 @nEntityRowId int  
)   
as  
begin  
 select    
  row_id,
created_date,
product_id,
product_name,
description,
price,
modified_date
   
    --a.branchId as BranchId_Code,(select branch_name from tbl_branch where  row_id=a.branchid) as BranchId_Text   
 --   '1001' as BranchId_Code,(select branch_name from tbl_branch where  row_id=1001) as BranchId_Text   
   from tbl_thead a  
 where row_id = @nEntityRowId;  
   
 /*   
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object   
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.  
 */  
 select b.row_id,
		b.headId,
		b.OrderNumber,
		b.Remark 
 from tbl_thead a join tbl_tdetail b on a.row_id=b.headId
 where a.row_id =@nEntityRowId;
end;  
  
   go



          
      
CREATE Proc [dbo].[lgt_sp_GetDSNumber]            
@LoginBrachID int, @DSNumber varchar(15) output             
as            
begin            
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20),@tableId int           
--set @LoginBrachID=268435724    
set @tableId=235;
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'            
            
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'            
            
if(@BranchWise='0')            
begin            
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;            
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='LAR'            
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)            
begin            
declare @max_row_id int;declare @new_row_id int;            
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id=@max_row_id +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,@tableId,@des_row_id_central,'33',0)            
end            
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
declare @nsrln int            
set @nsrln=@serlen-LEN(@centralCode)            
declare @Ccntr int ;set @Ccntr=@cntr+1            
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = @tableId AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
end            
else             
begin            
Declare @BranchCode varchar(20);Declare @Bcntr int;            
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;            
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)            
begin            
declare @max_row_id1 int;declare @new_row_id1 int;            
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id1=@max_row_id1 +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,@tableId,@LoginBrachID,'12');            
end            
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
declare @nsrln1 int            
set @nsrln1=@serlen-LEN(@BranchCode)            
Declare @Bncntr int; set @Bncntr=@Bcntr+1;            
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = @tableId AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
end            
set @DSNumber= @InvNum            
end 

 go


  
  
CREATE Procedure [dbo].[lgt_sp_getPreCntrList]   
 @nLoginBranch int,  
 @sUmbrellaSearchText varchar(30),  
 @lIsShowOpenPreCntrList bit   
as  
begin  
declare @livedate as date ='07/16/2024'

--- format(a.create_date, 'dd/MM/yyyy')

 SELECT top 1000   a.row_id, a.pre_contract_no, a.customer_gst_no, a.customer_id, a.customer_name,
 a.customer_address, 
  format(a.cntr_start_date, 'dd/MM/yyyy') as cntr_start_date,
  format(a.cntr_end_date, 'dd/MM/yyyy') as cntr_end_date ,
  format(a.cntr_effective_date, 'dd/MM/yyyy') as cntr_effective_date ,
 a.cntr_status2app_elm as CntrStatus2AppElm_Code ,(select name from tbl_app_list_elm where a.cntr_status2app_elm = row_id) as CntrStatus2AppElm_Text,
 a.cntr_Remark, a.cntr_created2bus_acc as CntrCreated2BusAcc_Code,(select name from TBL_BUS_ACC where a.cntr_created2bus_acc = row_id)  CntrCreated2BusAcc_Text,
 a.cntr_created2branch CntrCreated2Branch_Code,(select branch_name from TBL_BRANCH where a.cntr_created2branch = row_id) CntrCreated2Branch_Text,
 a.cntr_created2bus_dept as CntrCreated2BusDept_Code,(select name from TBL_BUS_DEPT where a.cntr_created2bus_dept = row_id) CntrCreated2BusDept_Text,
 a.created_date, a.createdby, a.modify_date, a.modifyby, a.approved_date, a.approvedby, a.approved_remark,IsApproved 
 FROM Tbl_Pre_Contract_Head as a  
   Where  a.cntr_created2branch = @nLoginBranch   
 and convert(date, a.created_date) >@livedate  
 And  (1 = Case When isnull(IsApproved,0)=1 And isnull(@lIsShowOpenPreCntrList,0)=0 then 1   When isnull(IsApproved,0)=0 And isnull(@lIsShowOpenPreCntrList,0)=1 then 1 end)

  
 --and  1 = case when @sUmbrellaSearchText ='%' then 1    when a.pre_contract_no like @sUmbrellaSearchText then 1 else 0   end     
 order by a.pre_contract_no desc;  
end;  
  
   go



          
      
CREATE Proc [dbo].[lgt_sp_GetLARNumber]            
@LoginBrachID int, @LARNumber varchar(15) output             
as            
begin            
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)            
--set @LoginBrachID=268435724            
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'            
            
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'            
            
if(@BranchWise='0')            
begin            
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;            
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='LAR'            
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)            
begin            
declare @max_row_id int;declare @new_row_id int;            
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id=@max_row_id +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'269',@des_row_id_central,'33',0)            
end            
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
declare @nsrln int            
set @nsrln=@serlen-LEN(@centralCode)            
declare @Ccntr int ;set @Ccntr=@cntr+1            
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
end            
else             
begin            
Declare @BranchCode varchar(20);Declare @Bcntr int;            
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;            
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)            
begin            
declare @max_row_id1 int;declare @new_row_id1 int;            
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id1=@max_row_id1 +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'269',@LoginBrachID,'12');            
end            
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
declare @nsrln1 int            
set @nsrln1=@serlen-LEN(@BranchCode)            
Declare @Bncntr int; set @Bncntr=@Bcntr+1;            
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
end            
set @LARNumber= @InvNum            
end 

 go



  CREATE Procedure  
  [dbo].[lgt_sp_getPreCntrEntityGraph]    
 @nEntityRowId int
as  
begin  

 SELECT a.row_id, a.pre_contract_no, a.customer_gst_no , a.customer_id CustomerId_Code,customer_gst_no  CustomerId_Text, a.customer_name,
 a.customer_address, 
  Convert(nvarchar(20),format(a.cntr_start_date, 'yyyy-MM-dd')) as cntr_start_date,
   Convert(nvarchar(20),Format(a.cntr_end_date, 'yyyy-MM-dd')) as cntr_end_date ,
   Convert(nvarchar(20),format(a.cntr_effective_date, 'yyyy-MM-dd')) as cntr_effective_date ,
 a.cntr_status2app_elm as CntrStatus2AppElm_Code ,(select name from tbl_app_list_elm where a.cntr_status2app_elm = row_id) as CntrStatus2AppElm_Text,
 a.cntr_Remark, a.cntr_created2bus_acc as CntrCreated2BusAcc_Code,(select name from TBL_BUS_ACC where a.cntr_created2bus_acc = row_id)  CntrCreated2BusAcc_Text,
 a.cntr_created2branch CntrCreated2Branch_Code,(select cust_name from TBL_BUS_CUST where a.cntr_created2branch = row_id) CntrCreated2Branch_Text,
 a.cntr_created2bus_dept as CntrCreated2BusDept_Code,(select name from TBL_BUS_DEPT where a.cntr_created2bus_dept = row_id) CntrCreated2BusDept_Text,
 a.created_date as created_date , a.createdby, a.modify_date, a.modifyby, a.approved_date, a.approvedby, a.approved_remark,Convert(int,isnull(IsApproved,0))  IsApproved
  
 FROM Tbl_Pre_Contract_Head as a  where row_id = @nEntityRowId;  
   
   Select row_id, cntr_det2cntr_head,
        frmbr2branch  FrmBr2Branch_Code,(Select  b.branch_name From TBL_BRANCH b Where row_id=frmbr2branch)FrmBr2Branch_Text,
        tobr2branch  ToBr2Branch_Code, (Select  b.branch_name From TBL_BRANCH b Where row_id=tobr2branch) ToBr2Branch_Text,
        units2app_elm Units2AppElm_Code,(select name from tbl_app_list_elm where a.units2app_elm = row_id) Units2AppElm_Text, 
		items2app_elm  Items2AppElm_Code,(select name from tbl_app_list_elm where a.items2app_elm = row_id) Items2AppElm_Text,
		pkg_type2app_elm PkgType2AppAlm_Code,(select name from tbl_app_list_elm where a.pkg_type2app_elm = row_id) PkgType2AppAlm_Text  ,FromKM ,ToKM,
		freight_rate,hamali_rate,door_delivery_rate,
		cone2bus_cust  Cone2BusCust_Code,(Select  b.cust_name From TBL_BUS_CUST b Where row_id=cone2bus_cust) Cone2BusCust_Text,
		vehi_type2app_elm VehiType2AppElm_Code,(select Convert(  nvarchar(20),type_id) from tbl_vehicle_type where a.vehi_type2app_elm = row_id) VehiType2AppElm_Text,
		created_date,createdby,modify_date,modifyby
		From  tbl_pre_contract_details a

 where a.cntr_det2cntr_head = @nEntityRowId;  
end;  
  

   go




CREATE Procedure [dbo].[lgt_sp_getLrDetailsAndChrgTmpl](
   @nLrHeadRowId int,
   @sChrgTmplId varchar(30)
)   
as
begin 
   select 
      a.row_id, a.lr_details2lr_head, a.item_qty, a.item_act_wt, a.item_charged_wt, isnull(distance,0) as distance,  
      isnull(item_length,0) as item_length, isnull(item_height,0) as item_height, isnull(item_width,0) as item_width,
      a.lr_items2app_elm as ItemType_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_items2app_elm) as ItemType_Text,
      a.lr_pkg_type2app_elm as PackingType_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_pkg_type2app_elm) as PackingType_Text,
      a.lr_gen_units2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = a.lr_gen_units2app_elm) as GeneralUnits_Text
   from tbl_lr_details a
   where a.lr_details2lr_head = @nLrHeadRowId;
   
   select  
      c.row_id, cast(row_number() over(order by b.rank) as int)-1 as chrg_index, 
      b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,
      c.chrg_code, cast(0 as float) as applied_amount, -1 as chrg_dtls_row_id
   from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
   where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
   and   b.chrg_tmpl_det2chrg_head = c.row_id
   and   a.tml_id = @sChrgTmplId;   
end;
 go


CREATE Procedure [dbo].[lgt_sp_getPocList]    
  
 @sUmbrellaSearchText varchar(30)='%' , 
 @lIsShowOpenList bit  =1  ,
  @nLoginBranch int=0,  
  @nLoginUser int=0  
   
as    
begin    
 select top 1000    
  row_id RowId,
format(a.create_date, 'dd/MM/yyyy') as CreateDate,
doc_id,
[name],
remark   
 from tbl_head a   
 where   
   1 = case    
   when @sUmbrellaSearchText ='%' then 1    
   when a.doc_id like @sUmbrellaSearchText then 1    
   else 0    
  end       
 order by a.create_date desc;    
end;    
 go




CREATE Procedure [dbo].[lgt_sp_getLrDetailsForSettlementCharges](
   @nDrsRowId int
)   
as
begin 
	select coreqry.* from (
	select b.row_id as lr_head_row_id, c.row_id as lr_dtl_row_id, b.lr_con2bc_cust,
		cast(row_number() over (PARTITION BY b.row_id order by b.row_id, c.row_id) as int) as dtl_line_no,
		c.item_qty, c.item_act_wt, c.item_charged_wt, 
		c.lr_items2app_elm as ItemType_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_items2app_elm) as ItemType_Text,
		c.lr_pkg_type2app_elm as PackingType_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_items2app_elm) as PackingType_Text,
		c.lr_gen_units2app_elm as GeneralUnits_Code, (select elm_ref from tbl_app_list_elm where row_id = c.lr_gen_units2app_elm) as GeneralUnits_Text
	from tbl_temposheet_det a, tbl_lr_head b, tbl_lr_details c
	where a.ts_det2lr_head = b.row_id	
	and   c.lr_details2lr_head = b.row_id
	and   a.ts_det2ts_head = @nDrsRowId
	) coreqry
	where coreqry.dtl_line_no = 1;
end;

 go


-- lgt_sp_getpocEntityGraph 44
CREATE Procedure [dbo].[lgt_sp_getpocEntityGraph](  
 @nEntityRowId int  
)   
as  
begin  
 select    
  row_id,
create_date,
doc_id,
[name],
remark,
   
    --a.branchId as BranchId_Code,(select branch_name from tbl_branch where  row_id=a.branchid) as BranchId_Text   
    '1001' as BranchId_Code,(select branch_name from tbl_branch where  row_id=1001) as BranchId_Text   
   from tbl_head a  
 where row_id = @nEntityRowId;  
   
 /*   
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object   
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.  
 */  
 select b.row_id,
		b.headId,
		b.item,
		b.remark 
 from tbl_head a join tbl_detail b on a.row_id=b.headId
 where a.row_id =@nEntityRowId;
end;  
   go
   


   
  
CREATE Proc [dbo].[lgt_sp_getPurchaseChargesList]                
as                
begin            
           
select c.title, c.chrg_code, c.row_id, 0 as Charge_Type_Code,               
'' as Charge_Type_Text              
from TBL_CHRG_TMPL_DET a  with(nolock)               
join TBL_CHRG_TMPL_DEF b with(nolock) on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head                
where tml_id ='TS'                
End   
  
   go


CREATE Procedure [dbo].[lgt_sp_getEmployeeList]  
(  
    @nLoginBranch INT = 0,  
    @sUmbrellaSearchText VARCHAR(30) = '%',  
    @lIsShowOpenList BIT = 1  
)  
AS  
BEGIN  
    SELECT TOP 1000  
        Row_Id,  
        Emp_Id,  
        Name,  
        Address  
    FROM   
        Employee  
    WHERE  
        1 = CASE  
            WHEN @sUmbrellaSearchText = '%' THEN 1  
            WHEN Emp_Id LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END  
    ORDER BY   
        Row_Id DESC;  
END;
 go




CREATE Proc [dbo].[lgt_sp_GetReason]    
as    
begin    
select -1 as Code, 'Please Select' as Text    
union    
select rm.row_id as Code,rm.reason as Text from TBL_REASON_DETAILS a  with (nolock)  inner join TBL_REASON_MASTER rm with (nolock) on rm.row_id=a.reason_det2reasonhead   inner join TBL_DOCUMENT_TYPES doc with (nolock)  on doc.doc_type ='CASHINVOICE'  and 

reason_det2doctype = doc.row_id  
    
end
 go


 CREATE Procedure [dbo].[lgt_sp_getEmployeeEntityGraph]
 (    
    @nEntityRowId INT    
)    
AS    
BEGIN    
    SELECT     
        row_id,    
        Emp_Id,    
        Name,    
        Address    
    FROM     
        Employee    
    WHERE     
        row_id = @nEntityRowId;  
		
		select e2.row_id,
		e2.parent_row_id,
		e2.dname,
		e2.remark 
 from employee e join EmployeeDetails e2 on e.row_id=e2.parent_row_id
 where e.row_id =@nEntityRowId;
END;
 go




    
CREATE Proc [dbo].[lgt_sp_GetReturnReason]        
as        
begin        
select -1 as Code, 'Please Select' as Text        
union        
select rm.row_id as Code,rm.reason as Text from TBL_REASON_DETAILS a  with (nolock)  inner join TBL_REASON_MASTER rm with (nolock) on rm.row_id=a.reason_det2reasonhead   inner join TBL_DOCUMENT_TYPES doc with (nolock)  on doc.doc_type ='SET'  and   
    
reason_det2doctype = doc.row_id      
        
end 
 go



-- lgt_sp_getStockList '','',0
CREATE Procedure [dbo].[lgt_sp_dashboard_mystock]
    @nLoginBranch NVARCHAR(50),
    @sUmbrellaSearchText NVARCHAR(100),
    @lIsShowOpenStockList BIT
AS
BEGIN
    SET NOCOUNT ON;

    -- Mock data example
    SELECT
        1 AS RowId,
        'John Doe' AS Consignee,
        'Jane Smith' AS Consignor,
        'Warehouse A' AS [From],  
        'Store B' AS [To],        
        500.0 AS Weight,
        100 AS Quantity
    UNION ALL
    SELECT
        2 AS RowId,
        'Alice Brown' AS Consignee,
        'Bob Johnson' AS Consignor,
        'Factory X' AS [From],   
        'Retail Shop Y' AS [To], 
        750.0 AS Weight,
        150 AS Quantity;

    -- Adjust conditions and mock data as per your specific requirements
END
 go




  
  
    
--DECLARE @get VARCHAR(20);    
    
--EXEC lgt_sp_GetSettlementNumber    
--  268435724,    
-- @get output    
    
--SELECT @get     
--lgt_sp_GetSettlementNumber 268435724              
CREATE Proc [dbo].[lgt_sp_GetSettlementNumber]              
@LoginBrachID int, @settlementNo varchar(15) output              
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)              
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
              
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'              
              
if(@BranchWise='0')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='SETTLED'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1003 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'1003',@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1003 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
declare @nsrln int              
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+1              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 1003 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else               
begin              
Declare @BranchCode varchar(20);Declare @Bcntr int;              
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1003 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'1003',@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1003 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)              
Declare @Bncntr int; set @Bncntr=@Bcntr+1;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 1003 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end              
set @settlementNo= @InvNum              
end  
go



 
CREATE Procedure [dbo].[lgt_sp_GetTemposheet1]  
(  
    @TemposheetId int,  
    @nLoginBranchRowId int  
)  
as  
begin try  
    declare @sErrMsg as nvarchar(1000),  
            @nErrServ as smallint,  
            @nErrState as smallint,  
            @sCustomErrMsg varchar(255) = '';  
  
    select cast(row_number() over(order by a.row_id) as int) as row_id, 
    		  concat('CHD-', cast(b.row_id as varchar)) as challen_id, cast(30 as float) as TotalAmount, LH.lr_id,    
           LH.lr_payment_type2app_elm as LrPaymentType_Code, (  
               select name from tbl_app_list_elm 
               where LH.lr_payment_type2app_elm = row_id  
           ) as LrPaymentType_Text, LH.row_id as lr_head,  
           cast(0 as float) as WithoutGSTtotal_amount, cast(0 as float) as CGST, cast(0 as float) as SGST, cast(0 as float) as IGST  
    from TBL_TEMPOSHEET_HEAD a, tbl_TEMPOSHEET_det b, TBL_LR_HEAD LH  
    where b.ts_det2ts_head = a.row_id  
    and   b.ts_det2lr_head = lh.row_id  
    and   a.row_id = @TemposheetId  
    and   a.ts_from2branch = @nLoginBranchRowId  
  
    goto Normal_Exit;  
  
Custom_Error_Exit:  
    raiserror(@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try  
begin catch  
    select @sErrMsg = error_message(),  
           @nErrServ = error_severity(),  
           @nErrState = error_state();  
    raiserror(@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  

 go




  
    
    
      
--DECLARE @get VARCHAR(20);      
      
--EXEC lgt_sp_GetSettlementNumber      
--  268435724,      
-- @get output      
      
--SELECT @get      
--lgt_sp_GetTemposheetNumber 268435724            
CREATE Proc [dbo].[lgt_sp_GetTemposheetNumber]            
@LoginBrachID int, @TemposheetNumber varchar(15) output             
as            
begin            
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)            
--set @LoginBrachID=268435724            
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'            
            
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'            
            
if(@BranchWise='0')            
begin            
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;            
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='Temposheet'            
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)            
begin            
declare @max_row_id int;declare @new_row_id int;            
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id=@max_row_id +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'269',@des_row_id_central,'33',0)            
end            
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
declare @nsrln int            
set @nsrln=@serlen-LEN(@centralCode)            
declare @Ccntr int ;set @Ccntr=@cntr+1            
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 269 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33            
end            
else             
begin            
Declare @BranchCode varchar(20);Declare @Bcntr int;            
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;            
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)            
begin            
declare @max_row_id1 int;declare @new_row_id1 int;            
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc            
set @new_row_id1=@max_row_id1 +1;            
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'269',@LoginBrachID,'12');            
end            
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
declare @nsrln1 int            
set @nsrln1=@serlen-LEN(@BranchCode)            
Declare @Bncntr int; set @Bncntr=@Bcntr+1;            
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);            
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 269 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12            
end            
set @TemposheetNumber= @InvNum            
end   
  
   go



-- lgt_sp_getpocEntityGraph 44
CREATE Procedure [dbo].[lgt_sp_getUserEntityGraph](  
 @nEntityRowId int  
)   
as  
begin  
 select    
row_id,  
        user_id,  
        username,  
        email,  
        created_date,  
        is_active  
    FROM   
        tbl_user1 a 
  
 where row_id = @nEntityRowId;  
   
 /*   
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object   
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.  
 */  
 select b.row_id,
		b.userId,
		b.login_date,
		b.remark 
 from tbl_user1 a join UserDetail b on a.row_id=b.userId
 where a.row_id =@nEntityRowId;
end;  
  
   go




--select * from tbl_user1;
--select * from UserDetail;


CREATE Procedure [dbo].[lgt_sp_getUserList]      
AS      
BEGIN      
    -- Selecting all users    
    SELECT        
        a.row_id,    
        a.user_id,    
        a.username,    
        a.email,    
        format (a.created_date, 'dd/mm/yyyy') as CreatedDate ,  
        a.is_active,
		d.Remark  
   		                -- The Remark column from UserDetail
    FROM 
        tbl_user1 AS a
    LEFT JOIN 
        UserDetail AS d ON a.row_id = d.userId
    -- You can add filtering or other logic here if needed    
END;
 go


--lgt_sp_getSettlementEntityGraph 846435077  
    
-- lgt_sp_getSettlementEntityGraph 846434987        
--lgt_sp_getSettlementEntityGraph 846434961      
        --lgt_sp_getSettlementEntityGraph 846434961    
      
--lgt_sp_getSettlementEntityGraph 268623676          
create Procedure [dbo].[lgt_sp_getSettlementEntityGraph](                        
 @nEntityRowId int                        
)          
as           
begin          
select row_id,settlement_no,create_dt,financialyer2finyear,entry_date,settlement_by,remark,          
_f_row_id,_f_obj_id,isFinal,transaction_id,          
transaction_date,set_for2bus_cust,          
set_for2bus_cust as Customer_Code,                      
  (select cust_name from TBL_BUS_CUST where row_id=set_for2bus_cust) as Customer_Text,          
  payment_status2app_elm as ModeOfPayment_Code,                      
  (select name from tbl_app_list_elm where payment_status2app_elm = row_id) as ModeOfPayment_Text,                       
  bank2ledger as Bank_Code,                      
  (select sub_name from tbl_ledgers where row_id=bank2ledger) as Bank_Text,          
            
    set_createdby2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where set_createdby2branch = row_id) as CreatedByBranch_Text,                       
    set_createdfor2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where set_createdfor2bus_acc = row_id) as CreatedForAccount_Text,                      
   set_createdfor2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where set_createdfor2bus_dept = row_id) as CreatedByDept_Text,           
   set_createdby2user as CreatedByUser_Code,(select login_id from tbl_user where set_createdby2user = row_id) as CreatedByUser_Text          
             
,set_for2ts_head as Temposheet_Code,                      
  (select temposheet_no from TBL_TEMPOSHEET_HEAD where row_id=set_for2ts_head) as Temposheet_Text          
from TBL_Settlement_Head where row_id=@nEntityRowId          
          
select a.row_id,set_for2st_head,challen2challen_head,lr2lr_head,          
ops_status2app_elm as ops_status2app_elm_Code,          
 (select name from tbl_app_list_elm where ops_status2app_elm = row_id) as ops_status2app_elm_Text,                       
payment_status2app_elm as ModeOfPayment_Code,                      
  (select name from tbl_app_list_elm where payment_status2app_elm = row_id) as ModeOfPayment_Text,                       
transaction_id,cast(transaction_date as datetime) as transaction_date,          
 bank2ledger as Bank_Code,                      
  (select sub_name from tbl_ledgers where row_id=bank2ledger) as Bank_Text,          
  Total_Received_Amount,          
createdate,TDS,Deduction,CGST,SGST,IGST,CSAMOUNT,set_for2ts_head,          
CSAMOUNT+IGST+SGST+CGST as TotalAmount,          
(select top 1 challen_id from TBL_CHALLEN_HEAD_SALES where row_id=challen2challen_head) as InvoiceNo,          
(select top 1 lr_id from TBL_LR_HEAD where row_id=lr2lr_head) as LRId,          
(select top 1 reason from TBL_REASON_MASTER where row_id=DeductionReason) as DeductionReason_Text,          
DeductionReason as DeductionReason_Code,  
(select cust_name from TBL_BUS_CUST  with(nolock)  where LH.lr_con2bc_cust = row_id) as Consignee, 
(select sum(isnull(item_act_wt,0)) from tbl_lr_details where lr_details2lr_head =  a.lr2lr_head) as LrTotalWeight,
(select name from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,  
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType,  

   		
		     
		a.hamali_amount, a.ddr_amount, a.chrg_dtls_row_id,
		lh.lr_total_qty as LrQuantity


from TBL_settlement_detail a left join tbl_lr_head lh on a.lr2lr_head = lh.row_id where set_for2st_head=@nEntityRowId          
end          
 go




CREATE Procedure [dbo].[lgt_sp_postSaveDisanceEntity](  
   @Flag  int,  
   @nRowId int,      
   @lIsNewEntry bit,         
   @nLoginBranchRowId int,        
   @sFinancialYear varchar(4),         
   @sAddedRowIds varchar(3000),        
   @sDeletedRowIds varchar(3000),      
   @sJsonEntity varchar(max)      
)         
as      
begin       
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';      
   declare @sNewLhsNo varchar(20) = '';      
      
     IF @Flag = 0 
	    BEGIN   
          select row_id from tbl_BranchToBranch where row_id =   @nRowId 
       END		       
     ELSE IF @Flag = 1 
         BEGIN		  
		 select row_id from tbl_BranchToArea where row_id =   @nRowId  
	  END	     
	  ELSE IF @Flag = 2 
	     BEGIN
	    select row_id from tbl_PincodeToPincode where row_id =   @nRowId 
		END     
   
   goto Normal_Exit;      
      
Custom_Error_Exit:      
   throw 50001, @sCustomErrMsg, 0;      
      
Normal_Exit:      
      
end;
 go

 
  
                
CREATE Procedure [dbo].[lgt_sp_SelectBranch] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @branch_type2app_elm int;          
             
          
          
    
 select top (@nTopRows)                
  row_id as Code, branch_name as Text  from TBL_BRANCH     
  where     
     branch_name like @sUserSearchText      
  order by branch_name    
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 
 go





          
      
                
      
                
CREATE Procedure [dbo].[lgt_sp_SelectBranchGodown] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @branch_type2app_elm int;          
           
   select @branch_type2app_elm=a.row_id from TBL_APP_LIST_ELM a with(nolock)        
inner join TBL_APP_LIST b with(nolock) on a.list_elm2app_list=b.row_id        
where b.list_ref='BRANCH_TYPES' and a.elm_ref='GODOWN_ONLY'        
          
          
    
 select top (@nTopRows)                
  row_id as Code, branch_name as Text  from TBL_BRANCH     
  where branch_type2app_elm=@branch_type2app_elm     
  and rep_branch2branch = @sLoginBranchRowId    
  and   branch_name like @sUserSearchText      
  order by branch_name    
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 
 go

  
-- exec lgt_sp_getBillReceiptEntityGraph 268435457  
CREATE Procedure [dbo].[lgt_sp_getBillReceiptEntityGraph](  
 @nEntityRowId int  
)   
as  
begin  
 select    
  a.row_id, a.bill_number,   
  entry_date, cast(a.billdate as varchar(10))as billdate,receipt_type,chq_dt,chq_no,chq_bank,  
  a.[status] as Status_Code, (select top 1 name from tbl_app_list_elm where a.[status] = row_id) as Status_Text,    
  a.receipt_type2app_elm as ReceiptTypeObj_Code, (select top 1 name from tbl_app_list_elm where a.receipt_type2app_elm = row_id) as ReceiptTypeObj_Text,    
  a.bill_for2bus_cust as Customer_Code, (select cust_name from tbl_bus_cust where a.bill_for2bus_cust = row_id) as Customer_Text,    
  a.bill_type2app_elm as BillType_Code, (select top 1 name from tbl_app_list_elm where a.bill_type2app_elm = row_id) as BillType_Text,    
  a.bill_createdfor2bus_acc as BusAccount_Code, (select name from TBL_BUS_ACC where row_id= a.bill_createdfor2bus_acc ) as BusAccount_Text,    
  a.bill_createdby2user as BillCreatedBy_Code, (select login_id from tbl_user where row_id= a.bill_createdby2user ) as BillCreatedBy_Text,    
  trans_against,trans_nature,total_inv_rec_amt,total_inv_est_amt,note,is_edit,  
  a.chq_bank2ledgers as ChequeBankLedger_Code, (select sub_name from TBL_LEDGERS where row_id= a.chq_bank2ledgers ) as ChequeBankLedger_Text,    
  a.bill_recfor2branch as BillRecForBranch_Code, (select branch_name from TBL_BRANCH where row_id= a.bill_recfor2branch ) as BillRecForBranch_Text,    
  _f_row_id,_f_obj_id,deposit_slip, cast(a.slip_date as varchar(10)) slip_date,payment_advise, cast(a.slip_date as varchar(10))  slip_date,  
  trans_no,pos_id,chqamount,bill_remarks,bankchrgamt  
 from tbl_bill_receipts a  
 where row_id = @nEntityRowId;  
   
 --Bill receipt Details  
 select a.row_id, a.amount, a.bill_chal_det2bill_receipt,a.bill_chal2challan,  
   a.balance,a.tds,deduction,a.excess_amt,a.recd_amt,bill_rec2trip_head,bill_rec2trip_close,  
   pay_type2app_elm,_f_row_id,f_obj_id,_f_obj_id  
    
 from tbl_bill_challans_det a where bill_chal_det2bill_receipt=@nEntityRowId;  
  
    
end;  
  
   go




CREATE Procedure [dbo].[lgt_sp_SelectCommonBank]     
(    
 @nTopRows int,            
 @sUserSearchText varchar(30),            
 @sUmbrellaSearchText varchar(30),            
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId varchar(15)    
)    
as         
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);        
     
  select coreqry.* from      
(      
  select        
 top (@nTopRows)           
        
  row_id  as Code, sub_name as Text       
  from tbl_ledgers where ledgers2maingroup in (      
select row_id from TBL_MAINGROUP       
 where groupname like 'bank%')     
 and   1 = case                
     when @sUserSearchText = '%' then 1                
     when sub_name like @sUserSearchText then 1      
   when row_id like @sUserSearchText then 1      
     else 0                
    end           
 ) coreqry      
 order by coreqry.Text        
       
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;     
 go





--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'  
  
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'    
CREATE Procedure [dbo].[lgt_sp_SelectCommoncustomer]     
(          
 @nTopRows int,          
 @sUserSearchText varchar(30),          
 @sUmbrellaSearchText varchar(30),          
 @sExcludeRowIds varchar(2000),          
 @sLoginBranchRowId varchar(15)            
)          
as              
begin try              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';          
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);           
           
 select coreqry.* from           
 (          
 select top (@nTopRows)          
  a.row_id as Code, a.cust_name as Text      
 from TBL_BUS_CUST a, tbl_app_list_elm d          
 where       
 --a.row_id = c.wrkng_cntact2contact          
 --and   c.wrk_branch2branch = b.row_id          
   a.bc_type2app_elm = d.row_id          
 and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')         
  and   1 = case              
     when @sUserSearchText = '%' then 1              
     when a.cust_name like @sUserSearchText then 1    
   when a.row_id like @sUserSearchText then 1    
     else 0              
    end          
 ) coreqry          
 --where coreqry.Text like @sUserSearchText          
 order by coreqry.Text          
           
goto Normal_Exit;          
          
Custom_Error_Exit:          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
          
Normal_Exit:          
          
end try              
begin catch               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;     
 go




  
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'    
    
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'      
CREATE Procedure [dbo].[lgt_sp_SelectCommoncustomer_PreCntr]       
(            
 @nTopRows int,            
 @sUserSearchText varchar(30),            
 @sUmbrellaSearchText varchar(30),            
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId varchar(15)              
)            
as                
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);             
             
 select coreqry.* from             
 (            
 select top (@nTopRows)            
  a.row_id as Code, a.cust_name as Text        
 from TBL_BUS_CUST a, tbl_app_list_elm d            
 where         
 --a.row_id = c.wrkng_cntact2contact            
 --and   c.wrk_branch2branch = b.row_id            
   a.bc_type2app_elm = d.row_id            
 and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')           
  and   1 = case                
     when @sUserSearchText = '%' then 1                
     when a.cust_name like @sUserSearchText then 1      
   when a.row_id like @sUserSearchText then 1      
     else 0                
    end            
 ) coreqry            
 --where coreqry.Text like @sUserSearchText            
 order by coreqry.Text            
             
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;       
 go
create Procedure [dbo].[lgt_sp_extended_postSaveSettlementEntity]  -- 846435099,1,268436477,'2024',''       
  (      
 --declare
 @settHead int    ,                        
 @isNew bit,                           
 @LoginBranchID int  ,                          
 @finYearID varchar(4)=null,--='2024' ,                           
 @sJsonEntity varchar(max)   )                    
   as                
begin              
        
  DECLARE @HAMALIAMT AS FLOAT=0, @DDRAMOUNT AS FLOAT=0      
        
 SELECT @HAMALIAMT =SUM( ISNULL( hamali_amount,0)) ,@DDRAMOUNT = SUM(ISNULL( ddr_amount,0))       
 FROM TBL_settlement_detail C WITH (NOLOCK) --  ISNULL( hamali_amount,0) + ISNULL( ddr_amount,0)<>0      
 WHERE set_for2st_head =@settHead         
         
         --select @HAMALIAMT,@DDRAMOUNT,(@HAMALIAMT + @DDRAMOUNT)
        
  declare @sCustomErrMsg varchar(500) = '',@doc_typerowid  as int,@vmaster2vouchertype as  int  ,@_f_obj_id int =273      
   set @doc_typerowid =( select row_id from TBL_DOCUMENT_TYPES with (nolock)  where doc_type ='set')      
  set @vmaster2vouchertype =(select row_id from TBL_VOUCHERTYPE with (nolock)  where vt_name='Payment')      
         
        
 declare @vchrowid int             
 select @vchrowid = (select top 1 row_id from tbl_vmaster with (nolock) where             
 _f_obj_id = @_f_obj_id and _f_row_id =@settHead and vch_doc_type2app_elm = @doc_typerowid            
  and vmaster2vouchertype= @vmaster2vouchertype )         
        
		--select @vchrowid
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                 
   begin       
     --select 'delete'    
     delete from TBL_VOUCHER_DETAIL where              
    exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = @_f_obj_id and  _f_row_id =@settHead             
    and vch_doc_type2app_elm = @doc_typerowid and vmaster2vouchertype= @vmaster2vouchertype              
    and voucherdetail2vmaster =v.row_id and v.row_id >0)            
            
    delete   from tbl_vmaster where  _f_obj_id = @_f_obj_id and _f_row_id =@settHead             
  and vch_doc_type2app_elm = @doc_typerowid and vmaster2vouchertype= @vmaster2vouchertype             
  and  row_id >0           
            
  end            
       
	  
 IF  (@HAMALIAMT + @DDRAMOUNT) <> 0       
     
 BEGIN       
        
 VoucherPosting:           
 DECLARE @TGCno VARCHAR(MAX)                        
    set @TGCno='';                      
    select  @TGCno=COALESCE(@TGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                  
    inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                  
    where  CDS.set_for2st_head=@settHead    and ( ISNULL( hamali_amount,0)  <>0      
 or ISNULL( ddr_amount,0)<>0)      
      
	 
            
  DECLARE @series_id VARCHAR(20);                          
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output               
             
 declare  @vmaster_row_id  as [int]                
 --SQL Script to generate VMaster Row Id                                        
           
 --SELECT @vmaster_row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=133                                                
 --   update tbl_vm_rowid --with(rowlock)                   
 --   set offset=offset+1 where tbl_id=133                                                
 --   Select @vmaster_row_id=cast(POWER(2,29)*3+@vmaster_row_id          as int)                   
      exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                    
         
   DECLARE     @tdate datetime,  @BookingAmount float=0, @debitLedgerrowid int, @vch_remarks   varchar(200)  ,      
   @LoginDeptID as int ,@LoginUserID int,@LoginAccountID int,@settlementno as varchar(20)       
         
   declare @creditLedgerrowid as int =0, @cramt as float       
       
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');        
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');         
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');         
      
 select @tdate = create_dt,@LoginBranchID = set_createdby2branch ,@LoginAccountID = set_createdfor2bus_acc            
   , @LoginDeptID =set_createdfor2bus_dept,@LoginUserID = set_createdby2user ,@settlementno = settlement_no       
 from TBL_Settlement_Head  where row_id = @settHead         
      
 set @vch_remarks = ' Settlement no ' + @settlementno + ' Lrno : ' +@TGCno      
      
insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,            
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,            
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm ,        
   is_edit,_f_row_id,_f_obj_id,APIEntry)         
         
     values       
       
 (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@settlementno,@vmaster2vouchertype,                    
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,            
    @vch_status2app_elm,@series_id,@doc_typerowid,0,                    
    @settHead,@_f_obj_id,0)                    
        
 --select @series_id       
      
    declare @vdetails_row_id    as [int]                                                                                                                         
          
        
 IF @HAMALIAMT > 0       
 BEGIN      
         
  --set @vdetails_row_id =0                                                                                                                 
  --     select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
  --     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                     
  --     select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)        
        
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output        
      
  DECLARE @HamaliLedgerrowid as int       
  set @HamaliLedgerrowid =(select top 1 chrg_expenses2ledger from tbl_chrg_head with(nolock)  where chrg_code in ('@HAM','@HML') )     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                        
  values (@vdetails_row_id,@HAMALIAMT,@vmaster_row_id, @HamaliLedgerrowid,@Debit_RowID,'Debit')                                        
         
  END                                    
  IF @DDRAMOUNT > 0       
 BEGIN      
 set @vdetails_row_id =0      
  --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                       
  --     update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                     
  --     select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)        
       exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output      
      
  DECLARE @ddrLedgerrowid as int       
  set @ddrLedgerrowid =(select chrg_expenses2ledger from tbl_chrg_head  with(nolock) where chrg_code ='@DDR')      
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                        
  values (@vdetails_row_id,@DDRAMOUNT,@vmaster_row_id, @ddrLedgerrowid,@Debit_RowID,'Debit')                                        
         
  END   
      
               
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                        
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                     
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)            
   exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output      
      
   set @creditLedgerrowid =            
   isnull((select  branches2ledgers from tbl_branch with (nolock) where row_id = @LoginBranchID ) ,0)      
         
   set @cramt =sum(@DDRAMOUNT+@HAMALIAMT)       
      
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                        
   values (@vdetails_row_id, @cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                        
          
end            
            
end      
 
  go




  
CREATE Procedure [dbo].[lgt_sp_SelectCommonGenUnit] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId varchar(15)  
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);  

  
 select   
  top (@nTopRows)  ILE.row_id as Code ,ILE.name as Text,ILE.elm_ref as ElmRef
from TBL_APP_LIST_ELM ILE
Inner join  TBL_APP_LIST IL on IL.row_id=ILE.list_elm2app_list And ltrim(rtrim(IL.list_ref))='GEN_UNITS'
Where ILE.active=1  And ILE.name like @sUserSearchText
Order by ILE.name

goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  
   go
  
  
CREATE PROCedure [dbo].[lgt_sp_getLhsList]  
 @nLoginBranch int,  
 @sUmbrellaSearchText varchar(30),  
 @lIsShowOpenLhsList bit   
as  
begin  
 select top 200  
  a.row_id, a.lhs_no, format(a.create_dt,'dd-MM-yyyy') as create_dt,   
  --a.lhs_org_br2branch as OriginalBranch_Code, b.branch_name as OriginalBranch_Text,  
  a.lhs_type2app_list_elm as LhsType_Code, (select name from tbl_app_list_elm where row_id = a.lhs_type2app_list_elm) as LhsType_Text,  
  a.lhs_curr_br2branch as CurrentBranch_Code, b.branch_name as CurrentBranch_Text,  
  a.lhs_final_br2branch as FinalBranch_Code,  c.branch_name as FinalBranch_Text,  
  a.lhs_status2app_elm as Status_Code, e.name as Status_Text,  
  a.load_type2app_list_elm as LoadType_Code, (select name from tbl_app_list_elm where row_id = a.load_type2app_list_elm) as LoadType_Text,  
  a.veh_no2vehicle_master as VehicleRtoNo_Code, d.rto_no as VehicleRtoNo_Text,  
  a.lhs_veh_type2vehicle_type as VehicleType_Code, (select type_id from tbl_vehicle_type where row_id = a.lhs_veh_type2vehicle_type) as VehicleType_Text,  
  a.lhs_veh_vendor2bus_cust as VehicleVendor_Code, (select cust_name from tbl_bus_cust where row_id = a.lhs_veh_vendor2bus_cust) as VehicleVendor_Text  
 from   
  tbl_lhs_head a, tbl_branch b, tbl_branch c, tbl_vehicle_master d, tbl_app_list_elm e  
 where a.lhs_curr_br2branch = b.row_id  
 and   a.lhs_final_br2branch = c.row_id  
 and   a.veh_no2vehicle_master = d.row_id  
 and   a.lhs_status2app_elm = e.row_id  
 and   a.lhs_org_br2branch = @nLoginBranch  
 and   1 = case   
   when (@lIsShowOpenLhsList < 1) and (e.elm_ref in ('PARKED','LHS_STATUS_CLOSED')) then 1  
   when (@lIsShowOpenLhsList > 0) then 1  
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





  
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'    
    
--lgt_sp_SelectCommoncustomer '200','%WEST END ENGINEERS__%','','','268435724'      
CREATE Procedure [dbo].[lgt_sp_SelectCommonGSTcustomer_PreCntr]       
(            
 @nTopRows int,            
 @sUserSearchText varchar(30),            
 @sUmbrellaSearchText varchar(30),            
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId varchar(15)              
)            
as                
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);             
             
 select coreqry.* from             
 (            
 select top (@nTopRows)            
  a.row_id as Code,a.billing_party_gst_no As Text, a.cust_name as cust_name,Concat(gst_address1,gst_pincode) CustAdd        
 from TBL_BUS_CUST a, tbl_app_list_elm d            
 where         
 --a.row_id = c.wrkng_cntact2contact            
 --and   c.wrk_branch2branch = b.row_id            
   a.bc_type2app_elm = d.row_id            
 and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')           
  and   1 = case                
     when @sUserSearchText = '%' then 1                
     when a.cust_name like @sUserSearchText then 1      
    when a.billing_party_gst_no like @sUserSearchText then 1      
     else 0                
    end            
 ) coreqry            
 --where coreqry.Text like @sUserSearchText            
 order by coreqry.Text            
             
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;       
 go




          
      
      
                
CREATE Procedure [dbo].[lgt_sp_SelectCommonItemList] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @tStatus int;          
           
      
          
          
select top(@nTopRows) a.name as Text,a.row_id as Code from TBL_APP_LIST_ELM a inner join TBL_APP_LIST b on a.list_elm2app_list=b.row_id    
where b.list_ref='ITEM_LIST' and     
a.name like @sUserSearchText                 
                 
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 


 go





          
      
                
      
                
CREATE Procedure [dbo].[lgt_sp_SelectCommonPkgList] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @tStatus int;          
           
      
          
          
select top(@nTopRows) a.name as Text,a.row_id as Code from TBL_APP_LIST_ELM a inner join TBL_APP_LIST b on a.list_elm2app_list=b.row_id    
where b.list_ref='PACKAGING_TYPES' and     
a.name like @sUserSearchText                 
                 
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 


 go




  
CREATE Procedure [dbo].[lgt_sp_SelectCommonVehicleType_PreCntr] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000) ,  
 @sLoginBranchRowId varchar(15) 
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
  
 select top (@nTopRows)  a.row_id as Code, a.type_id as Text, carry_capacity as Capacity  
 from tbl_vehicle_type a, tbl_app_list_elm b  
 where a.vehicle_status2app_elm = b.row_id  
 and   b.elm_ref = 'ACTIVE'   
 and   a.type_id like @sUserSearchText  
 order by a.type_id;  
   
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  
   go





 --lgt_sp_SelectGcListAvailableForCashInvoice 200,'15%','','268435458,268435461','268435724',''                                  
  
 --lgt_sp_SelectGcListAvailableForCashInvoice 200,'15%','','268435458,268435461','268435724',''                                    
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForCashInvoice](                                        
 @nTopRows int,                                        
 @sUserSearchText varchar(30),                                        
 @sUmbrellaSearchText varchar(30),                                        
 @sExcludeRowIds varchar(2000),                                        
 @sLoginBranchRowId varchar(15),                                    
 @sCustRowId varchar(15)                                    
                                         
)                                         
as                                        
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                          
   Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int      
  set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;                                      
  declare @LoginBranchControlingbranch  varchar(15)                                   
 set @LoginBranchControlingbranch='';                                  
 declare @ControllingBrWiseLR  varchar(15)                                   
  select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                  
  if @ControllingBrWiseLR ='1'                                  
  begin                                  
   select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                  
   print @LoginBranchControlingbranch;                                  
  end                                  
  else                                  
  begin                                  
  set @LoginBranchControlingbranch ='1'                                  
  end                                  
                 
               declare @lr_chrg_bp2app_elm int;                  
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                   
 Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;      
  set @PAID_Row_Id=268435464;  set @TO_PAY_Row_ID=268435463;                                 
    
  if(@sCustRowId ='')    
  begin    
  select top (@nTopRows)                                        
   a.row_id as Code, a.lr_id as Text,                   
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                  
   b.elm_ref as LrStatus,                 
   a.lr_ops_status2app_elm as LrStatusID,                 
   d.branch_name as LrToBranch,                   
   e.cust_name as LrConsinor, f.cust_name as LrConsignee,                                        
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                         
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                        
   '0' as LrDeliveryArea,                                        
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                         
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                        
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                        
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                    
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                          
  f.row_id,                   
  --a.grand_total as 'BookingAmount',                       
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   
  and lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                    
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)

   
and     
lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                    
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                  
  else 0                  
  end as 'BookingAmount' ,                       
                   
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                        
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                      
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock),tbl_branch CB  with(nolock)     

  
    
                    
  where a.lr_ops_status2app_elm = b.row_id                                        
  and   a.lr_payable2app_elm = c.row_id                                      
  and   a.lr_to2branch = d.row_id                                         
  and   a.lr_con2bc_cust = e.row_id                                        
  and   a.lr_cor2bc_cust = f.row_id                         
  and   a.lr_frm2branch = j.row_id         
  and a.lr_current_br2site=CB.row_id      
      
    and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')       
  and 1= case      
  when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='0' and (a.lr_frm2branch = a.lr_current_br2site) then 1      
     when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='1' and (j.rep_branch2branch=CB.rep_branch2branch) then 1      
  when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1      
     when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1      
 else 0      
 end      
      
 and   1 = case                                        
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch with(nolock) where rep_branch2branch=@sLoginBranchRowId) or a.lr_current_br2site = @sLoginBranchRowId) then 1                                        


     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId  then 1                                    
     else 0                                        
    end       
 and a.lr_id like @sUserSearchText      
  end     
  else    
  begin    
   select top (@nTopRows)                                        
   a.row_id as Code, a.lr_id as Text,                   
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                  
   b.elm_ref as LrStatus,                 
   a.lr_ops_status2app_elm as LrStatusID,                 
   d.branch_name as LrToBranch,                   
   e.cust_name as LrConsinor, f.cust_name as LrConsignee,                                        
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                         
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                        
   '0' as LrDeliveryArea,                                        
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                         
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                             
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                        
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                    
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                    
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                          
  f.row_id,                   
  --a.grand_total as 'BookingAmount',                       
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and lr_chrg_item2lr_head =a.row_id  

 
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                    
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 

  
and     
lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                    
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                  
  else 0                  
  end as 'BookingAmount' ,                       
                   
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                        
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                      
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock),tbl_branch CB  with(nolock)     

  
    
                    
  where a.lr_ops_status2app_elm = b.row_id                                        
  and   a.lr_payable2app_elm = c.row_id                                      
  and   a.lr_to2branch = d.row_id                                         
  and   a.lr_con2bc_cust = e.row_id                                        
  and   a.lr_cor2bc_cust = f.row_id                         
  and   a.lr_frm2branch = j.row_id         
  and a.lr_current_br2site=CB.row_id      
      
    and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')       
  and 1= case      
  when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='0' and (a.lr_frm2branch = a.lr_current_br2site) then 1      
     when a.lr_payment_type2app_elm=@PAID_Row_Id and @ControllingBrWiseLR ='1' and (j.rep_branch2branch=CB.rep_branch2branch) then 1      
  when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1      
     when a.lr_payment_type2app_elm=@TO_PAY_Row_ID and @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1      
 else 0      
 end      
      
 and   1 = case                                        
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch with(nolock) where rep_branch2branch=@sLoginBranchRowId) or a.lr_current_br2site = @sLoginBranchRowId) then 1                                        


     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId  then 1                                    
     else 0                                        
    end       
 and a.lr_id like @sUserSearchText     
 and a.lr_cor2bc_cust=@sCustRowId    
  end    
    
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;   
 go




           
 --exec lgt_sp_SelectGcListAvailableForDRS_alim 200,'1%','','268435458,268435461','268435724',''                                        
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForDRS](                                            
 --declare    
  @nTopRows int=200,                                            
 @sUserSearchText varchar(30)='1%',                                            
 @sUmbrellaSearchText varchar(30)='',                                            
 @sExcludeRowIds varchar(2000)='',                                            
 @sLoginBranchRowId varchar(15)='268435724',                                        
 @sCustRowId varchar(15)=''                                        
                                             
)                                             
as                                            
begin try          
       declare    
  @nTopRows_Sniff int=@nTopRows,                                            
 @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                            
 @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                            
 @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                            
 @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                        
 @sCustRowId_Sniff varchar(15)=@sCustRowId                      
        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                              
   declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int           
   select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'          
   select top 1 @GODOWNDELIVERY= row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='GODOWN_DELIVERY'          
 declare @LoginBranchControlingbranch  varchar(15)                                       
 set @LoginBranchControlingbranch='';                                      
 declare @ControllingBrWiseLR  varchar(15)                                       
  select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                      
  if @ControllingBrWiseLR ='1'                                      
  begin                                      
   select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId_Sniff                                      
   print @LoginBranchControlingbranch;                                      
  end                                      
  else                                      
  begin                                      
  set @LoginBranchControlingbranch ='1'                                      
  end                                      
   Print @LoginBranchControlingbranch              
   Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;        
         
 set @PAID_Row_Id=268435464;  set @TO_PAY_Row_ID=268435463;       
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int        
  set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;      
               declare @lr_chrg_bp2app_elm int;                      
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                       
if(@sCustRowId_Sniff='')      
begin      
                                      
  select top (@nTopRows)                                            
   a.row_id as Code, a.lr_id as Text,                       
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                      
   b.elm_ref as LrStatus,                     
   a.lr_ops_status2app_elm as LrStatusID,                     
   d.branch_name as LrToBranch,                       
   f.cust_name as LrConsinor, e.cust_name as LrConsignee,                                            
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                            
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                            
   '0' as LrDeliveryArea,                                            
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                             
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                            
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                            
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                        
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                        
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                              
  f.row_id,                       
  --a.grand_total as 'BookingAmount',                           
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and lr_chrg_item2lr_head =a.row_id  

 
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 

  
    
and       
lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                      
  else 0                      
  end as 'BookingAmount' ,                           
                       
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                            
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                          
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock) ,tbl_branch CB  with(nolock)    

  
    
      
                       
  where a.lr_ops_status2app_elm = b.row_id                                            
  and   a.lr_payable2app_elm = c.row_id                                          
  and   a.lr_to2branch = d.row_id                                             
  and   a.lr_con2bc_cust = e.row_id                                            
  and   a.lr_cor2bc_cust = f.row_id                             
  and   a.lr_frm2branch = j.row_id          
  and a.lr_current_br2site=CB.row_id        
         
  and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')          
      
  and 1= case        
  when @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1        
    when @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1        
 else 0        
 end        
      
  and   1 = case                                            
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                          

  
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                  
     else 0                                            
    end           
and 1= case          
 when @LR_IrrespectiveOfDelType='1'  then 1         
 when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1        
 else 0          
 end          
  and a.lr_id like @sUserSearchText_Sniff        
end      
else      
begin      
select top (@nTopRows)                                            
   a.row_id as Code, a.lr_id as Text,                       
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                      
   b.elm_ref as LrStatus,                     
   a.lr_ops_status2app_elm as LrStatusID,                     
   d.branch_name as LrToBranch,                       
   f.cust_name as LrConsinor, e.cust_name as LrConsignee,                                            
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                             
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                            
   '0' as LrDeliveryArea,                                      
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                             
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                            
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                            
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                        
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                        
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                              
  f.row_id,                       
  --a.grand_total as 'BookingAmount',                           
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and lr_chrg_item2lr_head =a.row_id 


   
   
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 

  
    
and       
lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                      
  else 0                      
  end as 'BookingAmount' ,                           
                       
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                            
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                          
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock) ,tbl_branch CB  with(nolock)    

  
    
      
                       
  where a.lr_ops_status2app_elm = b.row_id                                            
  and   a.lr_payable2app_elm = c.row_id                  
  and   a.lr_to2branch = d.row_id                                             
  and   a.lr_con2bc_cust = e.row_id                                            
  and   a.lr_cor2bc_cust = f.row_id                             
  and   a.lr_frm2branch = j.row_id          
  and a.lr_current_br2site=CB.row_id        
         
  and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')          
      
  and 1= case        
  when @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1        
    when @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1        
 else 0        
 end        
      
  and   1 = case                                            
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                         
 
 
   
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                                        
     else 0                                            
    end           
and 1= case          
 when @LR_IrrespectiveOfDelType='1'  then 1         
 when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1        
 else 0          
 end          
  and a.lr_id like @sUserSearchText_Sniff       
  and a.lr_cor2bc_cust=@sCustRowId_Sniff      
end      
                                              
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch;   
 go




--sp_helptext lgt_sp_SelectGcListAvailableForDRS_check

  
            
        
            
 --exec lgt_sp_SelectGcListAvailableForDRS_check 200,'%','','','268436378',''                                                  
--USE [WEBTRANS_BATCOTEST]      
--GO      
--/****** Object:  StoredProcedure [dbo].[lgt_sp_SelectGcListAvailableForDRS_check]    Script Date: 8/7/2024 4:13:29 PM ******/      
--SET ANSI_NULLS ON      
--GO      
--SET QUOTED_IDENTIFIER ON      
--GO      
       
       
               --select * from tbl_branch where branch_name like 'aur%'                                          
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForDRS_check]        
(           
@nTopRows int=200,                                                          
 @sUserSearchText varchar(30),                                                          
 @sUmbrellaSearchText varchar(30),                                                          
 @sExcludeRowIds varchar(2000),                                                          
 @sLoginBranchRowId varchar(15),                                                      
 @sCustRowId varchar(15)     =''       
        
--declare              
 -- @nTopRows int=200,                                                          
 --@sUserSearchText varchar(30)='15010030063',                                                          
 --@sUmbrellaSearchText varchar(30)='15010030063',                                                          
 --@sExcludeRowIds varchar(2000),                                                          
 --@sLoginBranchRowId varchar(15)=268437037,                                                      
 --@sCustRowId varchar(15)     =''                                              
                                                           
)                                                           
as         
 --declare            
 -- @nTopRows int=200,                                                          
 --@sUserSearchText varchar(30)='15%',                                                          
 --@sUmbrellaSearchText varchar(30),                                                          
 --@sExcludeRowIds varchar(2000),                                                          
 --@sLoginBranchRowId varchar(15)=268437109,                                                      
 --@sCustRowId varchar(15)   =''                                               
                                                                 
SET NOCOUNT ON;       
begin try                        
        
        
  declare                  
  @nTopRows_Sniff int=@nTopRows,                                                          
 @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                          
 @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                          
 @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                          
 @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                                      
 @sCustRowId_Sniff varchar(15)=@sCustRowId                                    
                      
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                            
   declare @fromdate as datetime = '04/01/2018'      
   declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int                         
   select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'                        
   select top 1 @GODOWNDELIVERY= row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='GODOWN_DELIVERY'             
        
   declare @ControllingBrWiseLR  int                                                    
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                    
   
  declare @LoginBranchControlingbranch  varchar(15)                                             
 set @LoginBranchControlingbranch='';        
 if @ControllingBrWiseLR ='1'                                            
  begin                                            
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where       
    row_id = @sLoginBranchRowId_Sniff                                            
    print @LoginBranchControlingbranch;                                            
  end                                            
  else                                            
  begin                                            
   set @LoginBranchControlingbranch ='1'                                            
  end                                            
    Print @LoginBranchControlingbranch        
      
declare @DELIVERED_Row_ID int = (            
  select b.row_id             
  from tbl_app_list_elm b, tbl_app_list a            
  where b.list_elm2app_list = a.row_id            
  and   a.list_ref = 'LR_OPS_STATUS'            
  and   b.elm_ref = 'DELIVERED'            
 );            
            
 declare @CANCELLED_Row_ID int = (            
  select b.row_id             
  from tbl_app_list_elm b, tbl_app_list a            
  where b.list_elm2app_list = a.row_id            
  and   a.list_ref = 'LR_OPS_STATUS'            
  and   b.elm_ref = 'CANCELLED'            
 );         
         
 declare @DELIVERY_PLANNED_Row_ID int = (            
  select b.row_id            
  from tbl_app_list_elm b, tbl_app_list a            
  where b.list_elm2app_list = a.row_id            
  and   a.list_ref = 'LR_OPS_STATUS'            
  and   b.elm_ref = 'DELIVERY_PLANNED'            
 );    
 
  

                     
  declare @lrrowid as table (lrrowid int)      
  delete from @lrrowid       
      
  if @ControllingBrWiseLR =0       
      
  begin       
  insert into @lrrowid       
   select  top (@nTopRows)    row_id from tbl_lr_head lr with (nolock)       
   where lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)      
   and lr.lr_id like @sUserSearchText and lr.lr_to2branch = lr.lr_current_br2site      
   and convert (Date,lr.creation_dt)>=@fromdate      
   and lr.lr_current_br2site = @sLoginBranchRowId      
     and 1= case                        
     when @LR_IrrespectiveOfDelType='1'  then 1                       
     when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                      
     else 0                        
     end           
      
 end      
      
 ELSE      
 BEGIN      
       
 insert into @lrrowid       
   select  top (@nTopRows)    lr.row_id from tbl_lr_head lr with (nolock)      
   inner join  tbl_branch d  with(nolock) on d.row_id = lr.lr_to2branch      
   inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id      
    where  lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)      
    and lr.lr_id like @sUserSearchText and d.rep_branch2branch=CB.rep_branch2branch      
      and convert (Date,lr.creation_dt)>=@fromdate      
   and CB.rep_branch2branch = @LoginBranchControlingbranch--lr should not accpet in other controlling branch      
   and 1= case                        
     when @LR_IrrespectiveOfDelType='1'  then 1                       
     when @LR_IrrespectiveOfDelType='0' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                      
     else 0                        
     end           
 END      
      
 --select * from @lrrowid      
      
if(@sCustRowId_Sniff='')                    
begin  
select top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                     
     cast(a.creation_dt as varchar(10)) as LrCreatedDate,             
      f.cust_name as LrConsignee,a.grand_total as GCamount                              
              from tbl_lr_head a  with(nolock)       
     inner join tbl_bus_cust f  with(nolock) on a.lr_con2bc_cust = f.row_id      
     inner join @lrrowid lrt    on lrt.lrrowid = a.row_id            
             
end                    
else                    
begin     


select top (@nTopRows)    a.row_id as Code, a.lr_id as Text,                                     
     cast(a.creation_dt as varchar(10)) as LrCreatedDate,             
      f.cust_name as LrConsignee,a.grand_total as GCamount                              
              from tbl_lr_head a  with(nolock)       
     inner join tbl_bus_cust f  with(nolock) on a.lr_con2bc_cust = f.row_id      
     inner join @lrrowid lrt    on lrt.lrrowid = a.row_id        
	 
  where a.lr_con2bc_cust=@sCustRowId_Sniff    
  
end                    
                                                      
SET NOCOUNT off;                                                        
goto Normal_Exit;                              
                              
Custom_Error_Exit:                              
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                              
                              
Normal_Exit:                              
                              
end try                                  
begin catch                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                              
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                              
end catch;   
 go



  


  
CREATE Procedure [dbo].[lgt_sp_SelectPreCntrFromBranch] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId varchar(15)  
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);  

 declare @nBranchActiveRowId int = (  
   select b.row_id   
   from tbl_app_list_elm b, tbl_app_list a   
   where b.list_elm2app_list = a.row_id  
   and   a.list_ref = 'OBJECT_STATUS'  
   and   upper(b.elm_ref) = 'ACTIVE'  
  );  
  
 select   
  top (@nTopRows)  
  a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType  
 from tbl_branch a, tbl_app_list_elm b   
 where a.branch_type2app_elm = b.row_id  
 and   a.branch_status2app_elm = @nBranchActiveRowId  
 --and   a.row_id <> @nLoginBranchRowId  
 and   b.elm_ref in ('LOCATION', 'OWN_FRIANCHISE', 'THIRD_PARTY_FRIANCHISE')  
 and   a.branch_name like @sUserSearchText   
 order by a.branch_name;  
   
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  
   go
        
         
 CREATE PROC [dbo].[lgt_sp_postSaveDRSEntity]                                                                
( @DRSHeadID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,                        
@sLRLastStatusIDs varchar(max),@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),                        
@JsonData varchar(max),@finYearID int,                            
@sUpdatedGCRowIds varchar(max),@LoginGodownId int)                                                      
                                          
as                  
Begin                     
                  
declare @sCustomErrMsg varchar(500);                  
-- Validate added LR if valid for delivery                  
   declare @sInvalidLrId varchar(8000);                   
   exec dbo.lgt_sp_validateLrForDelivery @DRSHeadID,@sAddedGCRowIds,@sInvalidLrId OUTPUT;                   
   if len( @sInvalidLrId ) > 0                  
 begin                   
  set @sCustomErrMsg = 'LR already delivered or delivery planned LrIds:'+@sInvalidLrId                  
   goto Custom_Error_Exit;                   
 end                  
                                    
Declare @VehicleVendor int ;                                              
  Declare @temposheetNo varchar(150);                                         
 if(@isNew = 1)                                                                
 begin                                                  
 DECLARE @getTempno VARCHAR(20);                                                
                                            
EXEC lgt_sp_GetTemposheetNumber @LoginBranchID, @getTempno output                                                
                                              
 update TBL_TEMPOSHEET_HEAD set temposheet_no=@getTempno,savethrangularpage=1  where row_id=@DRSHeadID                                              
 set @temposheetNo=@getTempno;                                         
 End                                        
                                        
--Declare @Debit_RowID int,@Credit_RowID int ;                                          
--EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                                
--EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output                   
   declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                   
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                   
                   
                  
Declare @_f_row_id  int,@_f_object_id int;                                          
set @_f_row_id=@DRSHeadID;                                          
select top 1 @_f_object_id=tbl_id from tbl_nms with(nolock) where name ='TEMPOSHEET_HEAD'                                            
                        
--EXEC [Usp_Getapp_list_elm] 'DELIVERY_PLANNED', 'LR_OPS_STATUS',@DELIVERY_PLANNED output                                
--EXEC [Usp_Getapp_list_elm] 'AGAINSTREFERENCE', 'REFERNCE_TYPE' ,@AGAINSTREFERENCE output                  
--EXEC [Usp_Getapp_list_elm] 'NEWREFERENCE', 'REFERNCE_TYPE' ,@NEWREFERENCE output                            
                    
--EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS' ,@vch_status2app_elm output                              
--EXEC [Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS',@BOOKING_BP output                  
                
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');                 
 declare @DELIVERY_PLANNED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');                  
 declare @AGAINSTREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');                 
 declare @NEWREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');                  
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                
                 
declare @tdate as datetime                      
                      
select top 1 @VehicleVendor= ISNULL(vendor2bus_Cust,0),@temposheetNo=temposheet_no,@tdate =tdate from             
TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSHeadID;                
 if @VehicleVendor =0   
 begin   
 set @VehicleVendor =(select v.veh_vendor2account from TBL_VEHICLE_MASTER v, tbl_temposheet_head h where h.ts_vehicle2vehicle = v.row_id  
 and h.row_id = @DRSHeadID)  
 end  
  
                  
  declare @Topay_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                    
 declare @PAID_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                  
                
--select top 1 @Topay_rowID=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'                                    
--select top 1 @PAID_rowID=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='PAID'                                    
Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                                              
                                    
select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                      
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                     
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                    
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'                               
                            
  --New challen Logic Start                                                
                                               
Declare @JWF_GST_STATE_COMPARE int,@JWF_BUS_ACC_STATE int,@JWF_APPLY_GST int                                                       
select top 1 @JWF_GST_STATE_COMPARE= isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF_GST_STATE_COMPARE'                                                      
select top 1 @JWF_BUS_ACC_STATE=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF-BUS-ACC-STATE'                              
select top 1 @JWF_APPLY_GST=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where  var_name ='JWF-APPLY-GST'                            
                            
                                                      
declare @lr_chrg_bp2app_elm int=@booking_bp;                                                                
--select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP';                                                        
                                  
                
 declare @BILLING_BP int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BILLING_BP');                 
                 
--select @BILLING_BP=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BILLING_BP';                         
                                          
-- Insert Start @sAddedGCRowIds                                                        
                                                        
if(@sAddedGCRowIds<>'')                                                         
begin                                                        
declare @tmposheet_det table(                                                        
Id int primary key,                                                        
ts_det2lr_head int,                                                        
ts_det2ts_head int,                                                        
walkin_partyname varchar(100)                           
)                                      
                                    
declare @nnnLRCounts int = 0, @nnnLRIndex int = 0                                                        
insert into @tmposheet_det (Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname)                                                        
select ROW_NUMBER() over( order by ts_det2lr_head asc) AS Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname                                                
from TBL_TEMPOSHEET_DET where ts_det2ts_head=@DRSHeadID and ts_det2lr_head in                                
(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                                        
                                 
set @nnnLRCounts=@@rowcount;                                                        
set @nnnLRIndex = 1;                            
DECLARE @ChallenInvoice_No VARCHAR(150)          
,@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                              
                        
 EXEC [dbo].[lgt_sp_GetCashInvoiceNumber] @LoginBranchID,@LoginGodownId,@ChallenInvoice_No output-- ,@LoginGodownId                           
          
                           
while (@nnnLRIndex <= @nnnLRCounts)                                                                     
   begin       
   

   
   Declare @ts_det2lr_head int,                                                        
@ts_det2ts_head int,                                                        
@walkin_partyname varchar(100)                                                        
                                                
 select @ts_det2lr_head=ts_det2lr_head,@ts_det2ts_head=ts_det2ts_head,@walkin_partyname=walkin_partyname from @tmposheet_det where Id=@nnnLRIndex                                                        
                                         --@BookingAmount Start                                                        
                                              
declare @BookingAmount float;                               
--@ChallenCharges Start                                   
                                  
declare @ChallenCharges float;                                                          
select @ChallenCharges= isnull(sum(charges_amount),0)                             
,@BookingAmount= sum(case when chal_chrg_bp2app_elm=@lr_chrg_bp2app_elm then isnull(charges_amount,0) else 0 end)                                                    
from TBL_CHALLEN_CHARGES_SALES with(nolock)  where chal_for2challr_head=@ts_det2lr_head and _f_row_id=@ts_det2ts_head and _f_obj_id=@_f_object_id                             
                                                   
--@ChallenCharges End                          
----@BookingAmount End                          
                                                        
--@CSAmount start                                                        
Declare @CSAmount float;                                                        
set @CSAmount= ISNULL(@ChallenCharges,0)                                             
--@CSAmount End                                                        
                                                        
--calulate gst start                              
Declare @CGST int,@SGST int,@IGST int,@UGST int                             
if(@JWF_APPLY_GST = 1)                            
begin                            
declare @LRIDCSAmount Varchar(200)                                                        
set @LRIDCSAmount= CAST(@ts_det2lr_head as varchar(50)) +':'+cast(@CSAmount as varchar(50))                                                         
                                                       
                                           
Declare @GSTData table(            
lrID int,                                           
CGST float,                                                        
SGST float,                                                        
IGST float,                                                        
UGST float                                                        
)                                                        
insert into @GSTData (lrID,CGST,SGST,IGST,UGST)                                                        
exec lgt_sp_CalculateGSTLRWise @JWF_GST_STATE_COMPARE,@JWF_BUS_ACC_STATE,@LRIDCSAmount;                                                         
                                                       
select @CGST=CGST,@SGST=SGST,@IGST=IGST,@UGST=UGST from @GSTData                              
end                         
else                            
begin                            
set @CGST=0;set @SGST=0;set @IGST=0;set @UGST=0                            
end                            
--calulate gst end                                                        
--Get TBL_CHALLEN_HEAD_SALES invoiceNo start                                                        
                                      
--DECLARE @ChallenInvoiceNo VARCHAR(150);                                              
                         
--select  @ChallenInvoiceNo=dbo.lgt_fn_generate_id (@nBaseCounter, @nnnLRIndex, @nserlen, @sPrefix)                          
                    
      DECLARE @ChallenInvoice_No1 VARCHAR(150)                                             
                        
 EXEC [dbo].[lgt_sp_GetCashInvoiceNumber] @LoginBranchID,@LoginGodownId,@ChallenInvoice_No1 output-- ,@LoginGodownId                           
                                      
           
--Get TBL_CHALLEN_HEAD_SALES invoiceNo End                                                        
--Total Total_Received_Amount start                                                        
Declare @Total_Received_Amount float                                                        
set @Total_Received_Amount=@CSAmount+@IGST+@CGST+@SGST+@UGST                                                        
--Total Total_Received_Amount start                                                        
                                                      
--Insert in TBL_CHALLEN_HEAD_SALES Start                                                        
declare @nChallenHead_RowId int                    
                  
  declare @ChlnType as varchar(20),@chltyperowid as int                  
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                   
  where e.row_id = elm.list_elm2app_list                   
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                   
  --select @ChlnType,@chltyperowid                  
                     
                  
SELECT @nChallenHead_RowId=NEXT VALUE FOR seq_CHALLEN_HEAD_SALES;                                                         
INSERT INTO [dbo].[TBL_CHALLEN_HEAD_SALES]                                                        
([row_id],[challen_id],[create_dt],[total_amount],[CGST],[SGST],[IGST],[UGST],[chal_createdby2branch],[chal_createdfor2bus_acc]                  
,[chal_createdfor2bus_dept],[chal_createdby2user],[_f_row_id] ,[_f_obj_id],isFinal,chal_sale_sub_type,chal_type2app_elm,chal_for2bus_cust,challen_god2godown)                                                        
values(@nChallenHead_RowId,@ChallenInvoice_No1,@tdate,@CSAmount,@CGST,@SGST,@IGST,@UGST,@LoginBranchID,@LoginAccountID                  
,@LoginDeptID,@LoginUserID,@DRSHeadID,@_f_object_id,0,@ChlnType,@chltyperowid,@VehicleVendor,@LoginGodownId)                                                        
--Insert in TBL_CHALLEN_HEAD_SALES End                                                        
                                    
--Insert in TBL_CHALLEN_DETAILS_SALES Start                                                        
declare @ChallenDetail_RowId int,@last_lr_ops_status2app_elm int                                                         
SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES;                                                        
select top 1 @last_lr_ops_status2app_elm=lr_ops_status2app_elm from TBL_LR_HEAD with(nolock) where row_id=@ts_det2lr_head                                                        
                                                        
INSERT INTO [dbo].[TBL_CHALLEN_DETAILS_SALES]                                                    
([row_id],[chal_for2chal_head],[chal_for2challr_head],[BookingAmount],[AdditionalCharges],[CSAmount],[Receiver],[createdate],[CGST],[SGST],[IGST],[last_lr_ops_status2app_elm])                                                        
values (@ChallenDetail_RowId,@nChallenHead_RowId,@ts_det2lr_head,@BookingAmount,@ChallenCharges,@CSAmount,@walkin_partyname,GETDATE(),@CGST,@SGST,@IGST,@last_lr_ops_status2app_elm)                                                        
--Insert in TBL_CHALLEN_DETAILS_SALES End                                                        
--Update in TBL_CHALLEN_CHARGES_SALES Start  

 -----------------INSERT ZERO FRT IF NO CHARGE HEAD FOUND----------------------  
   
 If not exists (select row_id from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@nChallenHead_RowId)  
 Begin  
  declare @nChargeRowId int, @nLrRowId int  ;  
  SELECT @nChargeRowId= NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;  
    
  select @nLrRowId=@ts_det2lr_head
  
  insert into TBL_CHALLEN_CHARGES_SALES (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)  
  values (@nChargeRowId, 0, (select row_id from tbl_chrg_head where chrg_code ='@FRT'), @nChallenHead_RowId,@billing_bp,@nLrRowId, getdate(), getdate(),@ts_det2ts_head,@_f_object_id)  
  
 end  
 -----------------------------------------------------------------------------------  


update TBL_CHALLEN_CHARGES_SALES set chal_for2chal_head=@nChallenHead_RowId                                                         
where chal_for2challr_head=@ts_det2lr_head and _f_row_id=@ts_det2ts_head and _f_obj_id=@_f_object_id                                                         
--Insert in TBL_CHALLEN_CHARGES_SALES End                                                        
                                                      
--Update in TBL_TEMPOSHEET_DET Start                                           
update TBL_TEMPOSHEET_DET set ts_challen2challen_head=@nChallenHead_RowId                                                         
where ts_det2lr_head=@ts_det2lr_head and ts_det2ts_head=@ts_det2ts_head                                                         
--update in TBL_TEMPOSHEET_DET End                  
--print 'update in TBL_TEMPOSHEET_DET End ';                                                    
set @nnnLRIndex=@nnnLRIndex+1;                                                     
                                           
end                                                         
End                        
                  
-- Insert End @sAddedGCRowIds                                                        
                                                         
-- Delete Start @sDeletedGcRowIds                                                        
                                                           
if(@sDeletedGcRowIds<>'')                                                         
Begin                                            
   delete from TBL_CHALLEN_HEAD_SALES where row_id in ( select chal_for2chal_head from TBL_CHALLEN_DETAILS_SALES where chal_for2challr_head in (                             
select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,',')))                            
                            
delete from TBL_CHALLEN_CHARGES_SALES where  chal_for2challr_head in (                             
select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                                                       
   delete from TBL_CHALLEN_DETAILS_SALES where  chal_for2challr_head in (                             
select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                              
                                  
                                                                                        
End                                                        
                                                        
-- Delete End @sDeletedGcRowIds                           
                                                     
--New challen Logic End                                                        
                               
                              
-- Update Start @sUpdatedGCRowIds                                                        
                                                           
if(@sUpdatedGCRowIds<>'')                                         
Begin                                              
                            
                        
                            
update CCS set CCs.chal_for2chal_head=CDS.chal_for2chal_head                                  
from TBL_CHALLEN_CHARGES_SALES CCS                             
inner join  TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2challr_head=CCS.chal_for2challr_head                            
where CCS._f_row_id=@DRSHeadID and CCS._f_obj_id=@_f_object_id and CCS.chal_for2challr_head in                                          
(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                             
                            
                        
update CDS set CDS.AdditionalCharges= A.AdditionalCharges,CDS.CSAmount=isnull(A.AdditionalCharges,0)+isnull(cds.BookingAmount,0) ,-- isnull(bkamt ,0),                          
CDS.[SGST]=A.SGST    ,                          
CDS.[CGST]=A.CGST     ,                          
CDS.[IGST]=A.IGST                          
from                           
TBL_CHALLEN_DETAILS_SALES CDS                           
inner join                          
(select ccs.chal_for2challr_head as chal_for2challr_head,         
sum(isnull(CCS.charges_amount,0)) as AdditionalCharges        
,(sum(isnull(CCS.charges_amount,0))) as CSAmount,         +sum(isnull(TCDS.BookingAmount,0))      as bkamt   ,        
(select SGST from  dbo.[lgt_fn_CalculateGSTLRWise]                             
(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),                            
@JWF_APPLY_GST))  as SGST   ,                          
(select CGST from  dbo.[lgt_fn_CalculateGSTLRWise]                             
(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),                            
@JWF_APPLY_GST)) as [CGST]    ,                          
(select IGST from  dbo.[lgt_fn_CalculateGSTLRWise]                             
(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),               
@JWF_APPLY_GST))  as IGST                   from TBL_CHALLEN_CHARGES_SALES CCS                           
inner join                          
TBL_CHALLEN_DETAILS_SALES TCDS on CCS.chal_for2challr_head=TCDS.chal_for2challr_head                          
where CCS.chal_for2challr_head in                      
(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                            
and  CCS.chal_chrg_bp2app_elm=@BILLING_BP                           
group by ccs.chal_for2challr_head) as A                          
on A.chal_for2challr_head=CDS.chal_for2challr_head                          
                          
                          
                          
                            
                        
                            
update CHS set CHS.[total_amount]=CDS.CSAmount,CHS.[CGST]=CDS.CGST,CHS.[SGST]=CDS.SGST,CHS.[IGST]=CDS.IGST                            
from TBL_CHALLEN_HEAD_SALES CHS inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                            
where  CDS.chal_for2challr_head in                                          
(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                             
                            
                            
                            
End                                                        
                                    
                              
                            
-- Update End @sUpdatedGCRowIds                              
                                                        
               
                                                        
 declare @TotalPCAmount float;                                                                
 declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10),@challen_id varchar(50),@siteid float,@vch_remarks varchar(150);                                                                        
 set @siteid =1                                                                 
 set @vch_remarks='Temposheet Number: '+cast(@temposheetNo as varchar(150))+' ; '                                                                
 set @chal_type2app_elm=268435627;set @chal_sale_sub_type='PR';                                         
                                                                 
                                              
 declare @bus_cust_ledger2ledgers int;                                 
 declare @AdvPCAmount float;                                                                
 -- get vendor ledger @bc_type2app_elm Start                     
            
   begin             
  select top 1  @bus_cust_ledger2ledgers=bus_cust_ledger2ledgers from tbl_bus_cust with(nolock) where row_id=@VehicleVendor                                                                
  -- get vendor ledger @bc_type2app_elm End                                                                
 end              
             
                   
 declare @chal_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');                   
                 
 --select top 1 @chal_doc_type2app_elm=row_id from tbl_app_list_elm with(nolock) where ELM_REF='TEMPOSHEET'                                                                
 --Total Amount without adv and balance Start                   
                 
 select @TotalPCAmount= isnull(SUM(amount),0) from TBL_TS_PURCHASE_CHARGES with(nolock)                 
      where ts_purchase_chrg2ts_head=@DRSHeadID                                           
     and ts_purchase_chrg2chrg_head not in                
     (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                
 --Total Amount without adv and balance End                                               
                                                   
 --Advance Amount Start                                                                
 select @AdvPCAmount= isnull(SUM(amount),0) from TBL_TS_PURCHASE_CHARGES with(nolock)                
    where ts_purchase_chrg2ts_head=@DRSHeadID                                                                 
    and ts_purchase_chrg2chrg_head in                  
    (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@Adv'))                                                                
 --Advance Amount End                                                         
                                         
                                               
                                           
                         
  declare @challenhead_row_id int                                                   
                                                        
 if(@isNew = 1)                                                                
 begin                                                  
                                              
                                             
  -- Cahllen Head record insert Start                                                                
                                                           
  --Challen head challen_id generate Start                                                     
                                                  
DECLARE @getChallenNo VARCHAR(20);                                              
EXEC lgt_sp_GetChallenHeadNumber @LoginBranchID, @getChallenNo output            
--exec [lgt_sp_GetCashInvoiceNumber] @LoginBranchID, @LoginGodownId,@getChallenNo output--  ,@LoginGodownId          
   set @challen_id=@getChallenNo                                             
 --Challen head challen_id generate End                                                    
                                                  
                                                                                                
  select @challenhead_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 122                                                                                                                                                     
  update tbl_rowids  set offset = offset +1  where tbl_id = 122                             
 select @challenhead_row_id = POWER(2,28)*@siteid + isnull(@challenhead_row_id,1)                                                                  
                                                                 
  insert into tbl_challen_head (row_id,challen_id,create_dt,total_amount,chal_createdby2branch,chal_createdfor2bus_acc,                                                                
  chal_createdby2user,chal_createdfor2bus_dept,chal_type2app_elm,chal_doc_type2app_elm,chal_sale_sub_type,            
  _f_row_id,_f_obj_id,chal_for2bus_cust,challen_god2godown)                                                                
  values(@challenhead_row_id,@challen_id,@tdate,@TotalPCAmount,@LoginBranchID,@LoginAccountID,@LoginUserID,@LoginDeptID,                                  
  @chal_type2app_elm,@chal_doc_type2app_elm,@chal_sale_sub_type,@_f_row_id,@_f_object_id,@VehicleVendor,@LoginGodownId)                                                                
  -- Cahllen Head record insert End                                                     
       
              
            
  end                                                                
 else                                                         
 begin                                                
                                                                                               
  if exists (select top 1 row_id from tbl_challen_head with(nolock) where _f_row_id=@DRSHeadID and _f_obj_id=@_f_object_id)                                                                
  begin                                                                
  select @challenhead_row_id=row_id from tbl_challen_head with(nolock) where _f_row_id=@DRSHeadID and _f_obj_id=@_f_object_id;            
              
  update tbl_challen_head set total_amount =@TotalPCAmount,chal_for2bus_cust=@VehicleVendor where row_id=@challenhead_row_id                                                   
                                                                  
  if exists(select top 1  row_id from TBL_CHALLEN_DETAILS with(nolock)  where document_id =CAST(@DRSHeadID as varchar(100)))                                                                
   begin                                                               
    delete from TBL_CHALLEN_DETAILS  where document_id =CAST(@DRSHeadID as varchar(100))            
    delete from TBL_CHALLEN_DOCUMENTS where _f_row_id = @DRSHeadID and _f_obj_id = @_f_object_id            
   end                                                                
                                                                
  end                                                  
                                                                  
  if exists (select top 1  row_id from TBL_VMASTER with(nolock) where                
    _f_row_id =@DRSHeadID and _f_obj_id=@_f_object_id)                            
  begin                                                                
                     
 if exists (select top 1 row_id from [TBL_REFERENCE ] with(nolock) where                
 referenceid = cast(@DRSHeadID as varchar(100)))                                                                
  begin                         
                      
    delete from [TBL_REFERENCE ]  where  exists (select r.row_id from                    
     TBL_VOUCHER_DETAIL r where ref_vch_no2voucherdetail = r.row_id and voucherdetail2vmaster in                     
    (select v.row_id from TBL_VMASTER  v with(nolock) where _f_row_id =@DRSHeadID and _f_obj_id=@_f_object_id and row_id >0)   )                    
                    
                    
    end                                                                
                                                                  
    delete from TBL_VMASTER  where _f_row_id =@DRSHeadID     and _f_obj_id  = @_f_object_id    and row_id >0                       
                        
    delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in                     
    (select row_id from TBL_VMASTER with(nolock) where _f_row_id =@DRSHeadID and _f_obj_id=@_f_object_id and row_id >0)                                                                
                                                                                                  
                      
  end             
 end                                                                
                                                      
                                                             
 --Check if purchase added then only process for next step                                                                 
 if exists (select top 1 row_id from TBL_TS_PURCHASE_CHARGES with(nolock) where ts_purchase_chrg2ts_head=@DRSHeadID)                                           
 begin                                                     
                                                        
                                        
 declare @vmaster_row_id int,@vmaster2vouchertype int,@series_id varchar(150);                                                    
      exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output         
--select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                                                     
--       update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                          
--       select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                               
 --Check if Payment amount greater than 0 without adv and bal                                                                
                                                    
 if(@TotalPCAmount > 0)                                           
 begin                                                      
 -- Purchase entry for Vmaster table start                              
               
               
    declare @ChallenDOCUMENTS_RowId int                                  
    --SELECT @ChallenDOCUMENTS_RowId=NEXT VALUE FOR seq_CHALLEN_DOCUMENTS;                                
      select @ChallenDOCUMENTS_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 124                                                                                                    
   update tbl_rowids  set offset = offset +1  where tbl_id = 124                                                                     
   select @ChallenDOCUMENTS_RowId = POWER(2,28)*@siteid + isnull(@ChallenDOCUMENTS_RowId,1)                                
                                    
   insert  into TBL_CHALLEN_DOCUMENTS (row_id, document_id, document_fld, chal_docs2chal_head ,_f_row_id ,_f_obj_id )                              
  values(@ChallenDOCUMENTS_RowId,@temposheetNo,@DRSHeadID,@challenhead_row_id,@DRSHeadID,@_f_object_id)                              
                   
              
            
   select @vmaster2vouchertype=row_id from  TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'                                                                
                                        
                                     
  DECLARE @getSeriesId VARCHAR(20);                                              
  EXEC lgt_sp_GetSeriesNumber @LoginBranchID,@getSeriesId output                                              
  set @series_id=@getSeriesId                                            
                                                          
 insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,                                     

  
    
      
        
          
            
  is_edit,_f_row_id,_f_obj_id,APIEntry)                                                                        
      values (@vmaster_row_id,@tdate,@vch_remarks,GETDATE(),@DRSHeadID,@vmaster2vouchertype,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,0,@_f_row_id,@_f_object_id,0)                                   

  
    
      
        
          
            
              
                
                       
                           
   -- Purchase entry for Vmaster table End                                                                
                                                                
 -- Purchase entry in  TBL_CHALLEN_DETAILS Start                                                                
                
   --update challenID in TBL_TS_PURCHASE_CHARGES for charges Start                                                                
 update TBL_TS_PURCHASE_CHARGES set ts_purchase_chrg2challen_head=@challenhead_row_id where ts_purchase_chrg2ts_head=@DRSHeadID                                                                
 --update challenID in TBL_TS_PURCHASE_CHARGES for charges End                                                                
                                                                          
   declare @nchrgCounts int = 0, @nchrgIndex int = 0                                              
   declare @aChrgeRowIds table ( chrg_index int,chrg_row_id int primary key,chrg_amt float );                                                                 
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                          
   select row_number() over(order by ts_purchase_chrg2chrg_head asc) as row_num, ts_purchase_chrg2chrg_head ,amount                                                                          
   from TBL_TS_PURCHASE_CHARGES with(nolock) where ts_purchase_chrg2ts_head=@DRSHeadID                      
   and ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                                
                                                                
   set @nchrgCounts = @@rowcount;                            
   set @nchrgIndex = 1;                                                                        
   while (@nchrgIndex <= @nchrgCounts)                                                                         
   begin                                                                   
     declare @Chargedetails_row_id int ;                                                                
     Declare @chrgAmtvd float;Declare @chrgID int;                                                          
     select @Chargedetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 123                                                    
     update tbl_rowids  set offset = offset +1  where tbl_id = 123                                                                        
     select @Chargedetails_row_id = POWER(2,28)*@siteid + isnull(@Chargedetails_row_id,1)              
                                                                        
 select top 1 @chrgID=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds where chrg_index=@nchrgIndex                                                                        
    if(@chrgAmtvd > 0)                                                
    begin                                                                
    insert into TBL_CHALLEN_DETAILS (row_id,charges_amount,chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,document_id,createdate)                                                                        
    values (@Chargedetails_row_id,@chrgAmtvd,@chrgID,@challenhead_row_id,@BOOKING_BP,@DRSHeadID,GETDATE())                                                                     
    set @nchrgIndex=@nchrgIndex+1;                                                                
    end                                                                
    end                                                                
                                         
 -- Purchase entry in  TBL_CHALLEN_DETAILS End                                                    
                                                     
                                                               
 --Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for debit Start                                                                        
                                                                    
  declare @nchrgVDCounts int = 0, @nchrgVDIndex int = 0,@vdetails_row_id int,@reference_row_id int;                                                                        
  declare @aChrgeVDRowIds table ( chrg_index int,chrg_row_id int primary key,chrg_amt float);                                       
  declare @voucherdetail2ledgers int=0;                                                     
              
  set @voucherdetail2ledgers =isnull((select top 1  isnull(def_value ,0) from TBL_APP_CONFIG_VAR with(nolock)  where var_name='DRSPostingLEDGER') ,0)            
 ---DRSPostingLEDGER if drs posting shoudl go to other ledger instead vehicle vendor             
  if @voucherdetail2ledgers =0             
  begin             
   insert into @aChrgeVDRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                          
   select row_number() over(order by TCH.chrg_expenses2ledger asc) as row_num, TCH.chrg_expenses2ledger ,sum(TSC.amount)                                                                         
   from TBL_TS_PURCHASE_CHARGES TSC with(nolock)                                                                 
   inner join TBL_CHRG_HEAD TCH with(nolock) on TCH.row_id=TSC.ts_purchase_chrg2chrg_head where TSC.ts_purchase_chrg2ts_head=@DRSHeadID                                                                 
   and TSC.ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                                 
   group by TCH.chrg_expenses2ledger               
 end            
else            
begin            
  insert into @aChrgeVDRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                          
   select row_number() over(order by @voucherdetail2ledgers asc) as row_num, @voucherdetail2ledgers ,sum(TSC.amount)                                                                         
   from TBL_TS_PURCHASE_CHARGES TSC with(nolock)                                                                 
   inner join TBL_CHRG_HEAD TCH with(nolock) on TCH.row_id=TSC.ts_purchase_chrg2chrg_head where TSC.ts_purchase_chrg2ts_head=@DRSHeadID                                                                 
   and TSC.ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                                 
   --group by TCH.chrg_expenses2ledger            
end            
            
  set @nchrgVDCounts = @@rowcount;                                                                          
  set @nchrgVDIndex = 1;                                                    
     
  while (@nchrgVDIndex <= @nchrgVDCounts)                                                                         
    begin                            
    Declare @chrgVDAmt float;                                                       
    select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgVDAmt=ISNULL(chrg_amt,0) from @aChrgeVDRowIds where chrg_index=@nchrgVDIndex                                                                        
    if(@chrgVDAmt > 0)                                       
                      
 begin                                                           
   -- select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                                             
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                   
   --select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                                
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                               
   --select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136    --unnecessary call                                                                                                                                              

   
   
      
        
          
           
   --update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                        
   --select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                                
                                                
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                        
   values (@vdetails_row_id,@chrgVDAmt,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                      
                                                                
  end                                                                
    set @nchrgVDIndex=@nchrgVDIndex+1;                                                                        
    end                                         
                                                                   
                                                                
 --Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit End                                                                
                                                                
 --Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit Start                                                                
                                                            
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                          
     --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                                            
     --select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                              
        exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                          
                                                       
     insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                        
   values (@vdetails_row_id,@TotalPCAmount,@vmaster_row_id,@bus_cust_ledger2ledgers,@Credit_RowID,'Credit')                                                                   
        exec  lgt_sp_CreateRowID 1, 136,@reference_row_id output                 
    --select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                              
    -- update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                                            
    -- select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                                
                                                  
     insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,                      
     amt_type2app_elm,referencedate)                                                                        
     values (@reference_row_id,@DRSHeadID,@TotalPCAmount,@vdetails_row_id,@LoginBranchID,@NEWREFERENCE,@Credit_RowID,@tdate)                                                           
                                                                
                                                             
  --Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit End                                                                
                                              
                                                                
 --Purchase advance charge Operation end if advance > 0 Start                                                   
                                                  
   end                                                                
                                                                
                                                                
  if(@AdvPCAmount > 0)              
              
 begin    
    --insert advc amt in billreceipts               
            
  declare @BILLRECEIPTS_row_id    as [int] =0 ,@BILLRECEIPTStblID int  =131               
      set @BILLRECEIPTS_row_id =0               
               
    set @BILLRECEIPTS_row_id =isnull( (select top 1 row_id from TBL_BILL_RECEIPTS with (nolock)               
   where _f_obj_id = @_f_object_id and _f_row_id = @DRSHeadID),0)                      
                      
  if @BILLRECEIPTS_row_id >0                       
  begin                      
   delete from tbl_bill_Challans_Det where bill_chal_det2bill_receipt in                       
   (select row_id from TBL_BILL_RECEIPTS where                  
   _f_obj_id =  @_f_object_id and _f_row_id = @DRSHeadID)                      
   delete from TBL_BILL_RECEIPTS where row_id in (select row_id from TBL_BILL_RECEIPTS                      
   where _f_obj_id = @_f_object_id and _f_row_id = @DRSHeadID)                      
  end                      
  set @BILLRECEIPTS_row_id =0               
            
         select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                               
    --   select @BILLRECEIPTS_row_id                            
    --select * from TBL_BILL_RECEIPTS where row_id = @BILLRECEIPTS_row_id                            
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID                                                             
      select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                                   
                                     
      declare @bill_number varchar(20)                               
      EXEC lgt_sp_GetBillingRecieptNumber @LoginBranchID,@bill_number output                                 
    --select top 10 * from tbl_bill_receipts                       
                              
    insert into tbl_bill_receipts (                              
    row_id, billdate ,receipt_type,   bill_number, [status],                              
    receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm, bill_createdfor2bus_acc,                               
    bill_createdfor2bus_dept, bill_createdby2user  ,total_inv_rec_amt, total_inv_est_amt, note,                               
    chq_bank2ledgers ,is_edit ,bill_recfor2branch, _f_row_id, _f_obj_id                              
     )                              
   values                               
    (@BILLRECEIPTS_row_id,@tdate,'PAY'  ,@bill_number,0,                     
    268435632, @VehicleVendor  ,(268435631)                              
    ,@LoginAccountID,@LoginDeptID, @LoginUserID,@AdvPCAmount,@AdvPCAmount,'',                              
    '',0,@LoginBranchID,@_f_row_id,@_f_object_id )                              
               
                
      declare @BILLRECEIPTS_det_row_id    as [int] =0 ,@BILLRECEIPTSdettblID int=126                                                                                                                                 
      select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                             
      select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                                   
                                  
     insert into tbl_bill_Challans_Det (row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,                              
     balance, tds ,excess_amt ,recd_amt )       
     values     (@BILLRECEIPTS_det_row_id,@AdvPCAmount,@BILLRECEIPTS_row_id,@challenhead_row_id  ,@AdvPCAmount,0,0,@AdvPCAmount)                              
                       
  end                              
            
            
  begin                                                                
   declare @vmaster2vouchertypePay int;                                                                
   select @vmaster2vouchertypePay=row_id from  TBL_VOUCHERTYPE with(nolock) where vt_name='payment'               
 --Purchase advance charge insert TBL_VMASTER  Start                                                     
            exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                          
   --select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                                                     
   --update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                                                 
   --select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                                  
                                      
  DECLARE @getSeriesIds VARCHAR(20);                                              
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesIds output                                              
  set @series_id=@getSeriesIds                                            
                                                    
   insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,                                   
 
 
   
   vch_doc_type2app_elm,is_edit,_f_row_id,_f_obj_id,APIEntry)            
   values (@vmaster_row_id,@tdate,@vch_remarks,GETDATE(),@DRSHeadID,@vmaster2vouchertypePay,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@chal_doc_type2app_elm,0,@_f_row_id,@_f_object_id,0)           


   
   
       
       
           
           
              
                
                                               
 --Purchase advance charge insert TBL_VMASTER  End                                                                
                                                                
 --Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit Start                                                                
                                                  
            exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                            
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                   
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                                            
   --select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)             
                            
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                        
   values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@bus_cust_ledger2ledgers,@Debit_RowID,'Debit')                                               
                      
   --   select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                   
   --update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                 
   --select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                                
       exec  lgt_sp_CreateRowID 1, 136,@reference_row_id output                                                          
                                                               
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                   
   values (@reference_row_id,@DRSHeadID,@AdvPCAmount,@vdetails_row_id,@LoginBranchID,@AGAINSTREFERENCE,@Debit_RowID,@tdate)                                                                  
                        
                                                               
 --Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit End                                                                
                                                                
 --Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit Start                                                
                          
                       
declare @branches2ledgers int;                                    
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                        
       exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                
    --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                      
    --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                       
    --select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                                 
                                                                
    --select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                         
    --update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                               
    --select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                                
                                                                
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                                        
    values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@branches2ledgers,@Credit_RowID,'Credit')                                                                   
                                                                   
                                                    
 --Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit End                                                                
                          
  end                                                                
                                                                
 --Purchase advance charge Operation end if advance > 0 End                                                                
                                                                
  end                                                              
                                                              
   if(@sAddedGCRowIds<>'')                                                                          
   begin                                                                          
    -- LR status update delivery planned start                                                             
                                                            
                                                            
  update TBL_LR_HEAD set lr_ops_status2app_elm=@DELIVERY_PLANNED where row_id in (                    
  -- select ts_det2lr_head from TBL_TEMPOSHEET_DET CDS with(nolock) where CDS.ts_det2ts_head=@DRSHeadID                                                               
  --and CDS.ts_det2lr_head in                    
  (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                         
  )                                                                          
    -- LR status update delivery planned end                                                                          
    end                                                                  
                                                                 
if(@JsonData <> '')                                                                
 begin                                                                
    -- delete LR status reverse start                                                                
                                              
  DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                                              
                                              
  INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction)                 
  SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                                      
                  
                      
                      
                                              
  update a  set a.lr_ops_status2app_elm=b.StatusRowId  from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                                              
                  
   -- delete LR status reverse End                                                                
 end                                                              
                      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
   throw 50001, @sCustomErrMsg, 0;                  
                  
Normal_Exit:                    
                                                                
End 
 go






  
CREATE Procedure [dbo].[lgt_sp_SelectPreCntrToBranch] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId varchar(15)  
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);  

 declare @nBranchActiveRowId int = (  
   select b.row_id   
   from tbl_app_list_elm b, tbl_app_list a   
   where b.list_elm2app_list = a.row_id  
   and   a.list_ref = 'OBJECT_STATUS'  
   and   upper(b.elm_ref) = 'ACTIVE'  
  );  
  
 select   
  top (@nTopRows)  
  a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType  
 from tbl_branch a, tbl_app_list_elm b   
 where a.branch_type2app_elm = b.row_id  
 and   a.branch_status2app_elm = @nBranchActiveRowId  
 --and   a.row_id <> @nLoginBranchRowId  
 and   b.elm_ref in ('LOCATION', 'OWN_FRIANCHISE', 'THIRD_PARTY_FRIANCHISE')  
 and   a.branch_name like @sUserSearchText   
 order by a.branch_name;  
   
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  
   go

  
              
CREATE PROC [dbo].[lgt_sp_postSaveCashInvoiceEntity]                                         
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,    
@sLRLastStatusIDs varchar(max),@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@JsonData varchar(max),@finYearID int    
, @LoginGodownId int=null)                                 
       
as                                          
begin          
      
 -----------------INSERT ZERO FRT IF NO CHARGE HEAD FOUND----------------------      
       
 If not exists (select row_id from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@ChHDID)      
 Begin      
  declare @nChargeRowId int, @nLrRowId int, @billing_bp int ;      
  SELECT @nChargeRowId= NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;      
                
  EXEC [Usp_Getapp_list_elm] 'BILLING_BP', 'LR_BUSINESS_PROCESS',@billing_bp output       
        
  select @nLrRowId=cast( isnull(item,0) as int) from dbo.SplitString(@sAddedGCRowIds,',')      
      
  insert into TBL_CHALLEN_CHARGES_SALES (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)      
  values (@nChargeRowId, 0, (select row_id from tbl_chrg_head where chrg_code ='@FRT'), @ChHDID,@billing_bp,@nLrRowId, getdate(), getdate(),0,0)      
      
 end      
 -----------------------------------------------------------------------------------      
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');               
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');               
              
--Declare @Debit_RowID int,@Credit_RowID int;                        
----set @Debit_RowID=268435687; set @Credit_RowID=268435634;                    
--EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                      
--EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output                        
Declare @CSAmount float ,@CSNumber varchar(50),@ChequeNumber varchar(50),@ChequeDate datetime2,                                          
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,                                          
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSTDS float,@CSDeduction float,                                          
@receiptmode2AppElm int,@MOP varchar(150),@CSBankID int,@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int                                          
set @siteid =1                                
declare @branches2ledgers int;                              
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                              
                                       
set @f_obj_id=1001                                          
set @f_row_id =@ChHDID                                          
--set @vch_status2app_elm=268435547                          
--EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output                 
            
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');              
            
 declare @ChlnType as varchar(20),@chltyperowid as int              
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e               
  where e.row_id = elm.list_elm2app_list               
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                     
                          
  --DECLARE @getSeriesId VARCHAR(20);                            
  ----EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output      
  -- EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID     ,@LoginGodownId         ,@getSeriesId output     
  --set @series_id=@getSeriesId                          
                
 set  @vch_doc_type2app_elm = @chltyperowid            
--select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CASHINVOICE'                                          
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                           
                                         
   IF(@sAddedGCRowIds<>'')                                          
   BEGIN                                          
  declare @DELIVERED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');             
             
  update TBL_LR_HEAD set lr_ops_status2app_elm=@DELIVERED , OPS_STATUS=@DELIVERED    
  where row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                          
    END                                          
                                         
                            
if(@isNew=1)                                          
begin                                          
DECLARE @getCashNumber VARCHAR(150);                            
EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID,@LoginGodownId, @getCashNumber output                           
update TBL_CHALLEN_HEAD_SALES set challen_id=@getCashNumber,             
chal_type2app_elm=@chltyperowid, chal_sale_sub_type=@ChlnType, challen_god2godown=@LoginGodownId  where row_id=@ChHDID;                          
end                          
                          
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSBankID=ISNULL(bank2Ledger,0),@receiptmode2AppElm=receiptmode2AppElm,@CSTDS=ISNULL(TDS,0),@CSDeduction=ISNULL(Deduction,0),@Total_Received_Amount=Total_Received_Amount,         

  
   
     
@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                      
@ChequeNumber=transaction_id,@ChequeDate=transaction_date,@IsFinal=isnull(isFinal,0) from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID                  
--set @vch_remarks= 'CS Number: ' +@CSNumber+' ; CS Amount: '+cast(@CSAmount as varchar(20))+';';                                          
select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm           
    
   --arc-2-2-25         
  update TBL_CHALLEN_HEAD_SALES set isFinal = @IsFinal where row_id = @ChHDID        
  update TBL_settlement_detail set settlement_by = @receiptmode2AppElm where challen2challen_head = @ChHDID          
  --arc-2-2-25        
   --   update TBL_CHALLEN_DETAILS_SALES set CSAmount = isnull( BookingAmount,0) +isnull(AdditionalCharges,0) 
			--, RecievedAmount =isnull( BookingAmount,0) +isnull(AdditionalCharges,0) - isnull(Deduction,0)
			--where  chal_for2chal_head = @ChHDID and CSAmount <>isnull( BookingAmount,0) +isnull(AdditionalCharges,0)
   
     
if(@MOP <> 'CREDIT')                                          
begin                                          
                 
 --Is Final Start                
                
 if @IsFinal=1                
 begin                
                
    DECLARE @GCno VARCHAR(MAX)                         
  set @GCno='';                        
    select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id from TBL_CHALLEN_DETAILS_SALES CDS with(nolock)                                    
    inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.chal_for2challr_head                                    
    where CDS.chal_for2chal_head=@ChHDID                            
                                    
    set @vch_remarks= 'CS Number: ' +@CSNumber+' ; CS Amount: '+cast(@CSAmount as varchar(20))+' ; GC No: '+cast(@GCno as varchar(max))+';';                
                
                
 declare  @vmaster_row_id  as [int]              
 --SQL Script to generate VMaster Row Id                                          
--select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                       
--       update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                   
--       select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)        
                      
      exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                                                    
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks,chqno,create_date,chqdate,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm

   
    
      
       
           
            
              
               
,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                          
     values (@vmaster_row_id,@csDate,@vch_remarks,@ChequeNumber,GETDATE(),@ChequeDate,@CSNumber,@vmaster2vouchertype,                      
   @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm,0,                      
   @f_row_id,@f_obj_id,0)                                          
                                       
                      
                                          
      -- debit part start                                          
--------------------------------------------------------                                          
-----SQL Script to generate voucher datsil row_id                                 
  declare @vdetails_row_id    as [int]              
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                        
            
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                         
     --  update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                       
     --  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
    declare @voucherdetail2ledgers int                                          
    if(@MOP='CASH')                                          
    begin                                          
   set @voucherdetail2ledgers=@branches2ledgers                                          
    end                                          
    else                                          
    begin                                          
     set @voucherdetail2ledgers=@CSBankID                                          
    end                                          
                    
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
    values (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                          
                                             
   if(@CSTDS <> 0)                                          
    begin                  
          exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                                                                                    
                                          
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@TDS'                                          
                                               
                         
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
   values (@vdetails_row_id,@CSTDS,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                          
    end                                      
                                          
    if(@CSDeduction <> 0)                                          
    begin                                          
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                                                         
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DCT'                                          
                                               
                                          
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
    values (@vdetails_row_id,@CSDeduction,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                          
    end                                          
    -- debit part end                                          
                                          
    --credit part start                                          
    if @CSCGST <> 0                                          
    begin               
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output            
      
  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                          
                                          
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)            
    values (@vdetails_row_id,@CSCGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
    end                                          
                                          
      if @CSSGST <> 0                                          
  begin                
   exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output            
   select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                          
                                          
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
   values (@vdetails_row_id,@CSSGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                                          
                                          
     if @CSIGST <> 0                                          
  begin                                          
                                            
   exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                 
   select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                          
                                          
     insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
     values (@vdetails_row_id,@CSIGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                                          
                                          
    --charge insert start                                          
               
    declare @nchrgCounts int = 0, @nchrgIndex int = 0                                          
                                          
      declare @aChrgeRowIds table (                                              
           chrg_index int,                                          
           chrg_row_id int primary key,                                              
           chrg_amt float                                           
           );                                           
                       
       declare @booking_bp as  int,@Addlr_payment_type2app_elm int                 
       EXEC [Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS',@booking_bp output                   
                  
     --select top 1 @TO_PAY_row_id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'                   
      declare @TO_PAY_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');            
             
    declare @olddata as int          
  select @olddata =isnull( lr_chrg2chrg_tmpl,0) ,---@olddata =0 is new entry, 1 is old entry          
  @Addlr_payment_type2app_elm = lr.lr_payment_type2app_elm from tbl_lr_head lr ,                 
  TBL_CHALLEN_DETAILS_SALES cd                 
  where cd.chal_for2challr_head = lr.row_id and cd.chal_for2chal_head =@ChHDID                
              
          
           
          
 if @TO_PAY_row_id =@Addlr_payment_type2app_elm                 
 begin                
  if @olddata = 1 --before migration gc entry          
 begin          
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                      
  select  row_number() over(order by isnull(b.debitledger,0) asc) as row_num,                
    isnull(b.debitledger,0) ,sum(charges_amount)                                               
    from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock) inner join TBL_CHALLEN_HEAD_SALES s                 
    on s.row_id = ccs.chal_for2chal_head inner join TBL_BRANCH_LINKING b  on b.branch_rowid =                 
    s.chal_createdby2branch                          
    where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm = @booking_bp                
    group by  isnull(b.debitledger,0)                
  end          
  else          
  begin ---for new gc entry          
   declare @CRLedger as int          
    set @CRLedger =         
 (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')        
 --(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='TOPAY_INCOME_LEDGER')                
                
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                      
    select  row_number() over(order by @CRLedger asc) as row_num,                
    @CRLedger ,sum(charges_amount)                                               
    from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)            
    where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm = @booking_bp                
               
  end          
  -------------------          
          
   set @nchrgCounts = isnull((select count(*) from @aChrgeRowIds),0);                 
                
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                      
      select  row_number() over(order by crgh.chrg_income2ledger asc) +@nchrgCounts as row_num,                
     crgh.chrg_income2ledger ,                
     sum(charges_amount)                                               
   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                    
   inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                    
   where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm not in ( @booking_bp)                
   group by crgh.chrg_income2ledger                 
                  
                  
    set @nchrgCounts = (select count(*) from @aChrgeRowIds);                 
                
 end                
 else      --if Paid credit to charge heads , no change for old/new entries          
           
 begin              
  insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                            
   select row_number() over(order by crgh.chrg_income2ledger asc) as row_num, crgh.chrg_income2ledger ,sum(charges_amount)                                            
   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                          
   inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                          
   where ccS.chal_for2chal_head=@ChHDID group by crgh.chrg_income2ledger                                           
   set @nchrgCounts = @@rowcount;                                            
   set @nchrgIndex = 1;                       
  end                
                 
 while (@nchrgIndex <= @nchrgCounts)                                           
  begin                                            
  Declare @chrgAmtvd float;                                          
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output              
   set @chrgAmtvd =0                 
   set @voucherdetail2ledgers =0                
              
 select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds where chrg_index=@nchrgIndex                                          
  if(@chrgAmtvd > 0)                                  
  begin              
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
   values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                          
  end                 
                  
  set @nchrgIndex=@nchrgIndex+1;                    
                
   end                                          
                                          
    --charge insert end                                          
                                          
    --credit part end                  
                
                
 end                
            
  skip_posting:          
            
 --is Final End                
                
                          
                                 
if(@sDeletedGcRowIds <> '')                                
 begin                                
  -- delete LR status reverse start                      
                          
 if(@JsonData <> '')                                              
  begin                                              
   -- delete LR status reverse start                                              
                            
 DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                            
                            
 INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction) SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                       


   
    
                            
 update a  set a.lr_ops_status2app_elm=b.StatusRowId  from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                            
                                     
  -- delete LR status reverse End                                              
  end                                 
                                
 -- delete LR status reverse End                       
 end                                
                                
end                                          
end                                          
---end proc 
 go
    
    
    
              
          
                    
CREATE procedure [dbo].[lgt_sp_SelectTemposheet] (                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000),                
 @sLoginBranchRowId int                
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
      declare @tStatus int;              
               
   select @tStatus=a.row_id from TBL_APP_LIST_ELM a with(nolock)            
inner join TBL_APP_LIST b with(nolock) on a.list_elm2app_list=b.row_id            
where b.list_ref='TEMPO_SHEET_STATUS' and a.elm_ref='CREATED'            
              
              
 select top (@nTopRows)                    
  a.row_id as Code, a.temposheet_no as Text,b.rto_no                  
 from TBL_TEMPOSHEET_HEAD a with(nolock)          
 inner join tbl_vehicle_master b with(nolock)          
 on a.ts_vehicle2vehicle=b.row_id        
 where   a.temposheet_no like @sUserSearchText                 
 and a.ts_from2branch =@sLoginBranchRowId                
 and a.ts_status2app_elm=@tStatus     
 and not exists (select set_for2ts_head from TBL_Settlement_Head where set_for2ts_head = a.row_id )  

 and not exists (select ts_set_det2ts_head from TBL_TS_SETTLEMENT_DET with (nolock) where ts_set_det2ts_head = a.row_id )  
 and isnull(SaveThrAngularPage ,0)=1
  
 order by a.temposheet_no;                    
                     
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch; 
 go



-- declare @sInvalidLrId varchar(8000); exec lgt_sp_validateLrForDelivery 001,'3684377260,368438853',@sInvalidLrId OUTPUT; select @sInvalidLrId 

CREATE Procedure [dbo].[lgt_sp_validateLrForDelivery](
   @nDrsRowId int,
   @sAddedGcRowIds  varchar(8000),   
  @sInvalidLrId varchar(8000) OUTPUT
)   
as
begin 
	set @sInvalidLrId= '';
	declare @DELIVERY_PLANNED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');	 
	declare @DELIVERED int=dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');
 
--select top 10 * from tbl_lr_head where lr_ops_status2app_elm in (@DELIVERY_PLANNED, @DELIVERED)
	select	@sInvalidLrId =@sInvalidLrId + ',' +a.lr_id--, c.temposheet_no
	from tbl_lr_head a 
		left join tbl_temposheet_det b on a.row_id = b.ts_det2lr_head 
		left join tbl_temposheet_head c on b.ts_det2ts_head = c.row_id
	where 
		  isnull( c.row_id,0) <> @nDrsRowId and
		   a.lr_ops_status2app_elm in (@DELIVERY_PLANNED, @DELIVERED)
		and   a.row_id in  (select  val from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1));

		if len(@sInvalidLrId) > 2
	set  @sInvalidLrId = SUBSTRING(@sInvalidLrId,2 , len(@sInvalidLrId)-1);

	 
END
 go




          
      
CREATE Proc [dbo].[lgt_UpdateDISPATCHEDLHS] (@LoginBranch int, @LHSId int) as begin      
--declare @LoginBranch int, @LHSId int; --set @LoginBranch=268436473; --set @LHSId=268530918;       
if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch)     
begin       
update tbl_LHS_route_seq set dispatched_datetime=GETDATE() where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch     
end       
Declare @LHS_STATUS_DISPATCHED int;      
select @LHS_STATUS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'  Declare @LHS_STATUS_PARKED int;      
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'     
update TBL_LHS_HEAD set lhs_state2app_elm=@LHS_STATUS_DISPATCHED,lhs_status2app_elm=@LHS_STATUS_DISPATCHED,lhs_curr_br2branch=@LoginBranch     
where row_id=@LHSId    

declare @lhs_final_br2branch int,  @veh_no2vehicle_master int          
   select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@LHSId

  Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARD int;    
   Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt varchar(50);    
  select top 1 @VehicleStatusVEH_IN_TRANSIT_DSBOARD=e.row_id,@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='VEH_IN_TRANSIT_DSBOARD';     
    
 update TBL_VEHICLE_MASTER set     
                               
                               
 TransitStatus=@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt,                            
 veh_status2app_list_elm=@VehicleStatusVEH_IN_TRANSIT_DSBOARD 
 where ROW_ID = @veh_no2vehicle_master 

end 


 go

CREATE Procedure [dbo].[lgt_sp_postSaveRoute](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
  
  
  select route_id from tbl_route_master where row_id =   @nRowId  
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
   go
  
CREATE Procedure [dbo].[lgt_sp_getNewGdmId](  
 @nLoginBranchRowId int,  
 @sFinancialYear varchar(4),  
 @sNewGdmId varchar(15) output  
)   
as  
begin  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_GDM_NUM_SCHEME_PADSIZE');  
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nGdmNewCounter int = 0, @sGdmNewCounter varchar(15) = '', @sBranchId varchar(2) = '';  
   
 select @nGdmNewCounter = gdm_counter,   
  @sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)  
 from s_gdm_num_scheme with (updlock, index(unique_gdm_num_scheme))  
 where branch_row_id = @nLoginBranchRowId;  
  
 update s_gdm_num_scheme   
 set gdm_counter = gdm_counter + 1   
 where branch_row_id = @nLoginBranchRowId;  
  
 set @sGdmNewCounter = format(@nGdmNewCounter, @sPadZeros);    
 set @sNewGdmId = concat(25, @sBranchId, @sGdmNewCounter);   
end;  
 go


CREATE Procedure [dbo].[lgt_sp_getRoutetList]      
 @nLoginBranch int = 0,      
 @sUmbrellaSearchText varchar(30) = '%',      
 @lIsShowOpenList bit = 1     
as      
begin 
 select top 200 
    a.row_id,   
    a.route_id,  
    a.route_name,  
    a.length_route,  
    a.frombr2site,  
    fromBranch.branch_name as from_branch_name,
    a.tobr2site,  
    toBranch.branch_name as to_branch_name
    --a.frombr2area,
    --a.tobr2area,
    --a.chkwtlose,
    --a.wtlose_per,
    --a.arrival_time,
    --a.departure_time,
    --b.row_id,
    --b.sequenceid,
    --b.dist_km,
    --b.visitingbr2site,
    --b.visitingbr2area,
    --b.routedetails2routehead
 from  TBL_ROUTE_MASTER
  a 
 --left join tbl_route_details b on a.row_id = b.routedetails2routehead
 left join TBL_BRANCH fromBranch on a.frombr2site = fromBranch.row_id
 left join TBL_BRANCH toBranch on a.tobr2site = toBranch.row_id
 where 
   (@sUmbrellaSearchText = '%' OR 
    a.route_name like @sUmbrellaSearchText OR
    fromBranch.branch_name like @sUmbrellaSearchText OR
    toBranch.branch_name like @sUmbrellaSearchText 
	
	)
 order by a.row_id desc;      
end;
 go



CREATE Procedure [dbo].[lgt_sp_getNewLhsNo](
	@nLoginBranchRowId int,
	@sFinancialYear varchar(4),
	@sNewLhsNo varchar(15) output
)	
as
begin
	declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_LHS_NUM_SCHEME_PADSIZE');
	declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nLhsNewCounter int = 0, @sLhsNewCounter varchar(15) = '', @sBranchId varchar(6) = '';
	
	select @nLhsNewCounter = lhs_counter, 
		@sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)
	from s_lhs_num_scheme with (updlock, index(unique_lhs_num_scheme))
	where branch_row_id = @nLoginBranchRowId;

	update s_lhs_num_scheme 
	set lhs_counter = lhs_counter + 1 
	where branch_row_id = @nLoginBranchRowId;

	set @sLhsNewCounter = format(@nLhsNewCounter, @sPadZeros);		
	set @sNewLhsNo = concat(@sFinancialYear, @sBranchId, @sLhsNewCounter); 
end;

 go


CREATE Procedure [dbo].[lgt_sp_SelectBranch_Master] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int   =0           
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   
 go



CREATE Procedure [dbo].[lgt_sp_getGdmList]
	@nLoginBranch int,
	@sUmbrellaSearchText varchar(30),
	@lIsShowOpenGdmList bit	
as
begin
	select top 1000
		a.row_id as RowId, a.gdm_id as GdmId, format(a.create_date, 'dd/MM/yyyy') as CreateDate,
		b.name as GdmType, c.name as GdmStatus, d.rto_no as GdmVehicleNo
	from tbl_gdm_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_vehicle_master d
	where a.load_type2app_list_elm = b.row_id
	and   a.gdm_status2app_elm = c.row_id
	and   a.gdm_vehicle2vehicle = d.row_id
	and 	a.gdm_create2branch = @nLoginBranch	
	and   1 = case 
			when (@lIsShowOpenGdmList > 0) and (c.elm_ref not in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS')) then 1
			when (@lIsShowOpenGdmList < 1) and (c.elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS')) then 1
			else 0
		end
	and  1 = case
			when @sUmbrellaSearchText ='%' then 1
			when a.gdm_id like @sUmbrellaSearchText then 1
			when d.rto_no like @sUmbrellaSearchText then 1
			else 0
		end			
	order by a.create_date desc;
end;
 go




  --EXEC lgt_sp_getRouteEntityGraph @nEntityRowId = 2074;


  CREATE Procedure [dbo].[lgt_sp_getRouteEntityGraph](
    @nEntityRowId INT
)
AS
BEGIN
    -- Fetch route master details
    SELECT 
        a.row_id, 
        a.route_id, 
        a.route_name, 
        a.length_route, 
        a.frombr2site AS FromBranch_Code,
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.frombr2site) AS FromBranch_Text,
        a.tobr2site AS ToBranch_Code,
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.tobr2site) AS ToBranch_Text,
        a.frombr2area AS FromArea_Code,
        (SELECT name FROM tbl_area WHERE row_id = a.frombr2area) AS FromArea_Text,
        a.tobr2area AS ToArea_Code,
        (SELECT name FROM tbl_area WHERE row_id = a.tobr2area) AS ToArea_Text,
        a.chkwtlose,
        a.wtlose_per,
        CAST(a.arrival_time AS VARCHAR(5)) AS ArrivalTime,
        CAST(a.departure_time AS VARCHAR(5)) AS DepartureTime
    FROM tbl_route_master a
    WHERE a.row_id = @nEntityRowId;

    -- Fetch route details
    SELECT 
        ROW_NUMBER() OVER (ORDER BY b.sequenceid) AS RowId, 
        @nEntityRowId AS RouteMasterId,
        b.row_id AS RouteDetailRowId,
        b.sequenceid AS SequenceId,
        b.dist_km AS DistanceKm,
        b.visitingbr2site AS VisitingBranch_Code,
        (SELECT branch_name FROM tbl_branch WHERE row_id = b.visitingbr2site) AS VisitingBranch_Text,
        b.visitingbr2area AS VisitingArea_Code,
        (SELECT name FROM tbl_area WHERE row_id = b.visitingbr2area) AS VisitingArea_Text,
        b.routedetails2routehead AS RouteDetails2RouteHead
    FROM tbl_route_master a
    JOIN tbl_route_details b ON a.row_id = b.routedetails2routehead
    WHERE a.row_id = @nEntityRowId;
END;
 go


CREATE Procedure [dbo].[lgt_sp_getGdmEntityGraph](
	@nEntityRowId int
)	
as
begin
	select  
		a.row_id, a.gdm_id, 
		entry_date, cast(a.reporting_date as varchar(10)) as reporting_date, cast(a.create_date as varchar(10))as create_date,
		a.load_type2app_list_elm as GdmType_Code,(select name from tbl_app_list_elm where a.load_type2app_list_elm = row_id) as GdmType_Text,		
		a.gdm_vm_type2app_elm as VmType_Code,(select name from tbl_app_list_elm where a.gdm_vm_type2app_elm = row_id) as VmType_Text,
		a.gdm_status2app_elm as GdmStatus_Code,(select name from tbl_app_list_elm where a.gdm_status2app_elm = row_id) as GdmStatus_Text,
		a.gdm_state2app_elm as GdmState_Code,(select name from tbl_app_list_elm where a.gdm_state2app_elm = row_id) as GdmState_Text,
		a.gdm_create2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.gdm_create2branch = row_id) as CreatedByBranch_Text,
		a.gdm_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.gdm_created2bus_acc = row_id) as CreatedForAccount_Text,
		a.gdm_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.gdm_created2bus_dept = row_id) as CreatedByDept_Text,
		a.gdm_from_br2branch as FromBranch_Code,(select branch_name from tbl_branch where a.gdm_from_br2branch = row_id) as FromBranch_Text,		
		a.gdm_to_br2branch as ToBranch_Code,(select branch_name from tbl_branch where a.gdm_to_br2branch = row_id) as ToBranch_Text,
		a.loader2contact as Loader_Code,(select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.loader2contact = row_id) as Loader_Text,		
		a.gdm_loader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust where a.gdm_loader2bus_cust = row_id) as Supervisor_Text,
		a.gdm_city2city as ToCity_Code,(select city_name from tbl_city where a.gdm_city2city = row_id) as ToCity_Text,				
		--a.vehile_no, a.veh_cell_no, a.driver_name,
		a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,
		a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,
		a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,		
		a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,				
		a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,
		a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user where a.gdm_create2user = row_id) as CreatedByUser_Text,
		--(select case when elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS') then 1 else 0 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
		(select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
	from tbl_gdm_head a
	where row_id = @nEntityRowId;
	
	/* 
		Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object 
		load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.
	*/
	select cast(row_number() over (order by a.row_id) as int) as row_id, @nEntityRowId as gdm_det2gdm_head, 
		a.row_id as DispatchedLr_Code, a.lr_id as DispatchedLr_Text,
		a.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,		
		format(a.creation_dt, 'dd-MM-yyyy') as LrDate, a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount, a.lr_total_qty  as LrQuantity, a.lr_total_weight as LrWeight,
		(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight,
		(select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,		
		(select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as LrConsignor,
		(select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsignee,
		(select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,
		(select branch_name from tbl_branch where a.lr_to2branch = row_id) as LrToBranch,
		(select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,
		cast(0 as float) as LrOrginalQuantity, 0 as DirectDelivery
	from tbl_lr_head a, ( 
		select distinct lr_dispatched2lr_head as lr_row_id
		from tbl_gdm_details
		where gdm_det2gdm_head = @nEntityRowId
	) b
	where a.row_id = b.lr_row_id;
end;

 go

-- lgt_sp_getvehicletatEntityGraph

CREATE Procedure [dbo].[lgt_sp_getVehicleTatEntityGraph] 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT 
        d.row_id,
        d.from_branch2branch AS FromBranch_Code,
        fb.branch_name AS FromBranch_Text,
        d.to_branch2branch AS ToBranch_Code,
        tb.branch_name AS ToBranch_Text,
        d.from_city2city AS FromCity_Code,
        fc.city_name AS FromCity_Text,
        d.to_city2city AS ToCity_Code,
        tc.city_name AS ToCity_Text,
        d.from_km,
        d.to_km,
        d.customer2bus_cust AS Customer_Code,
        cust.cust_name AS Customer_Text,
        d.vehicle_type2vehicle_type as VehicleType_Code,
		vt.type_id AS VehicleType_Text,
        d.tatdays_internal,
        d.tatdays_customer
    FROM 
        tbl_vehicle_tat d
		inner join tbl_branch fb with (nolock) on fb.row_id = d.from_branch2branch
		inner join tbl_branch tb with (nolock) on tb.row_id = d.to_branch2branch
		inner join tbl_city fc with (nolock) on fc.row_id = d.from_city2city
		inner join tbl_city tc with (nolock) on tc.row_id = d.to_city2city
		inner join tbl_bus_cust cust with (nolock) on cust.row_id = d.customer2bus_cust
		inner join tbl_vehicle_type vt with (nolock) on vt.row_id = d.vehicle_type2vehicle_type
    WHERE 
        d.row_id = @nEntityRowId;
END



 go


CREATE Procedure [dbo].[lgt_sp_getRouteConfigToBranchList](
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





CREATE Procedure [dbo].[lgt_sp_SelectBranch_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   
 go



CREATE Procedure [dbo].[lgt_sp_populateGdmDetailPocoList](
	 @nGdmHeadRowId int,
	 @sDeletedGcRowIds varchar(max),
	 @sAddedGcRowIds  varchar(max)
)	
as
begin
	declare @aAddedGcRowIds table (  
		 gc_row_id int primary key  
	);
	declare @aDeletedGcRowIds table (  
		 gc_row_id int primary key  
	);

	insert into @aDeletedGcRowIds (gc_row_id)
	select val 
	from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);

	insert into @aAddedGcRowIds (gc_row_id)
	select val 
	from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);

	select 
		row_id, lr_itm_qty, gdm_det2gdm_head, lr_dispatched2lr_head, 
		gdm_ref2lr_details, cast(3 as int) as DbAction
	from tbl_gdm_details
	where gdm_det2gdm_head = @nGdmHeadRowId
	and   lr_dispatched2lr_head in (select gc_row_id from @aDeletedGcRowIds)
	union all
	-- To be added GDM details which does not exists in DB
	select 
		cast(row_number() over(order by row_id asc) as int) as row_id,  
		item_qty as lr_itm_qty, @nGdmHeadRowId as gdm_det2gdm_head, 
		lr_details2lr_head as lr_dispatched2lr_head, 
		row_id as gdm_ref2lr_details, cast(0 as int) as DbAction
	from tbl_lr_details
	where lr_details2lr_head in (select gc_row_id from @aAddedGcRowIds);
end;
 go





CREATE Procedure [dbo].[lgt_sp_getTransactionDateLockEntityGraph]   
(  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    PRINT 'Starting procedure execution with @nEntityRowId = ' + CAST(@nEntityRowId AS VARCHAR(10));

    SELECT   
        t.row_id,  
        t.role2access_class AS Role_Code,  
        a.title AS Role_Text,  
        t.branch2branch AS Branch_Code,  
        b.branch_name AS Branch_Text,  
        t.lock_date,  
        t.document_type2document_types AS DocumentType_Code,  
        d.doc_type AS DocumentType_Text         
    FROM   
        tbl_transaction_date_lock t  
  inner join tbl_access_class a with (nolock) on a.row_id = t.role2access_class  
  inner join tbl_branch b with (nolock) on b.row_id = t.branch2branch  
  inner join TBL_document_types d with (nolock) on d.row_id = t.document_type2document_types  
  
    WHERE   
        t.row_id = @nEntityRowId;

  PRINT 'Query execution completed. Number of rows affected: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
END




 go

CREATE Procedure [dbo].[lgt_sp_saveGdmEntityGraph](
	@sGdmEntityGraphAsJson nvarchar(max),
	@lIsNewGdmEntry bit,
	@sFinancialYear varchar(4),
   @sAddedGcRowIds varchar(3000),  
   @sDeletedGcRowIds varchar(3000),  	
	@nLoginBranchRowId int,  
	@nLhsHeadRowId int	
)	
as
begin try
	declare @sErrMsg as varchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nGdmEntityRowId int = cast(json_value(@sGdmEntityGraphAsJson,'$.gdmHead.RowId') as int), @sNewGdmId varchar(20) = '';
	declare @nNewGdmDtlRowId int = 0, @nGcIndex int = 0, @nGcHeadRowId int = 0, @nGcCounts int = 0;
	declare @nGcLinesCount int = 0, @nGcLineIndex int = 0;  
	
	declare @aGcRowIds table (  
      gc_row_id int primary key,  
      gc_index int  
   );
   
	declare @aGcLineDetails table (  
      gc_line_row_id int primary key,  
      gc_line_index int  
   );
   
	/*
		1) If new GDM get Gdm Id and Header Row id (row id gets lost if save fail but Gdm Id counter cannot have gaps)
		2) If new gdm then insert else update Gdm Head 	
		
		3) Add GC nos using Add GC row ids parameter (due to row id generation while loop needed, though complex 
		   json reading not needed, just GC no list enough to insert) 
		4) Delete GC nos using Delete GC row ids parameter (hope can be done in single SQL - no need to use complex JSON 
		   reading or while loop also not needed, just GC no list enough to delete) 
		   
		5) Pass parameters to post save SP and for 3 items (a) GC status change, (b) LHS No link (c) vehicle status change 
		   out of 3 (c) pending (a) & (b) already done
	*/   
   
	
	/* Root or main transaction for all child stored procedures called */
	begin transaction;
	
	if (@lIsNewGdmEntry > 0) begin
		exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_gdm_head', @nNewRowId = @nGdmEntityRowId output;
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;				
	
		insert into tbl_gdm_head
			(
				row_id,	gdm_id,
				gdm_vm_type2app_elm,
				gdm_status2app_elm,
				gdm_state2app_elm,
				gdm_create2branch,
				gdm_created2bus_acc,
				gdm_created2bus_dept,
				gdm_from_br2branch,
				gdm_to_br2branch,
				loader2contact,
				gdm_loader2bus_cust,
				gdm_veh2bus_cust,
				gdm_vehicle2vehicle,
				gdm_vehicletype2vehicle_type,
				gdm_veh_own2app_elm,
				gdm_city2city,
				vehile_no,
				note,
				gdm_weight,
				remarks,
				veh_cell_no,
				user_weight,
				driver_name,
				driver_amount,
				cons_eway_bill_no,
				entry_date, reporting_date, create_date,
				gdm_create2user
			)
		values
			(
				@nGdmEntityRowId, @sNewGdmId, 
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VasuliMemoType.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmStatus.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmState.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedForAccount.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByDept.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.FromBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ToBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Loader.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Supervisor.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleVendor.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleType.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleNature.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmToCity.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Text'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Note'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmWeight'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Remarks'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleCellNo'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.UserWeight'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverName'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverAmount'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ConsolidatedEwayBillNo'),
				getdate(), getdate(), getdate(),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByUser.Code')				
			);					
	end else begin
		update tbl_gdm_head
		set 
			gdm_vm_type2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VasuliMemoType.Code'),
			gdm_status2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmStatus.Code'),
			gdm_state2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmState.Code'),
			gdm_create2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByBranch.Code'),
			gdm_created2bus_acc = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedForAccount.Code'),
			gdm_created2bus_dept = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByDept.Code'),
			gdm_from_br2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.FromBranch.Code'),
			gdm_to_br2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ToBranch.Code'),
			loader2contact = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Loader.Code'),
			gdm_loader2bus_cust = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Supervisor.Code'),
			gdm_veh2bus_cust = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleVendor.Code'),
			gdm_vehicle2vehicle = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Code'),
			gdm_vehicletype2vehicle_type = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleType.Code'),
			gdm_veh_own2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleNature.Code'),
			gdm_city2city = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmToCity.Code'),
			vehile_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Text'),
			note = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Note'),
			gdm_weight = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmWeight'),
			remarks = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Remarks'),
			veh_cell_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleCellNo'),
			user_weight = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.UserWeight'),
			driver_name = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverName'),
			driver_amount = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverAmount'),
			cons_eway_bill_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ConsolidatedEwayBillNo')
		where row_id = @nGdmEntityRowId;	
	end;
	
   /* Process added GC nos for insert into gdm details */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select cast(row_number() over(order by val asc) as int) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;
   
   while (@nGcIndex <= @nGcCounts) begin
   	select @nGcHeadRowId = gc_row_id from @aGcRowIds where gc_index = @nGcIndex; 
   	
		delete from @aGcLineDetails;
		insert into @aGcLineDetails (gc_line_row_id,gc_line_index)
			select row_id, cast(row_number() over(order by row_id asc) as int) as row_num 
			from tbl_lr_details where lr_details2lr_head = @nGcHeadRowId;   		
		set @nGcLinesCount = @@rowcount;
   	set @nGcLineIndex = 1;

   	while (@nGcLineIndex <= @nGcLinesCount) begin
			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_gdm_details', @nNewRowId = @nNewGdmDtlRowId output;

			insert into tbl_gdm_details 
				(row_id, gdm_det2gdm_head, lr_dispatched2lr_head, gdm_ref2lr_details) 
			select @nNewGdmDtlRowId, @nGdmEntityRowId, @nGcHeadRowId, gc_line_row_id 
			from @aGcLineDetails 
			where gc_line_index = @nGcLineIndex;
			
			set @nGcLineIndex = @nGcLineIndex + 1;
   	end;
      
      set @nGcIndex = @nGcIndex + 1;
   end;
   
   /* Process deleted GC nos for delete from gdm details */
   delete from @aGcRowIds;
   insert into @aGcRowIds (gc_index,gc_row_id)
   select cast(row_number() over(order by val asc) as int) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   if (@nGcCounts > 0) begin
		delete from tbl_gdm_details
		where lr_dispatched2lr_head in (select gc_row_id from @aGcRowIds);
   end;
	
	commit transaction;
	select @nGdmEntityRowId as GdmEntityRowId;   -- send to C# to re-fetch new or updated GDM, to send to UI	
end try
begin catch
	 select @sErrMsg = concat('SQL error in GDM Save Block : ', error_message()), @nErrServ = error_severity(), @nErrState = error_state();
	 if @@trancount > 0 rollback transaction;
	 throw 50001, @sErrMsg, @nErrState;
end catch;   

 go





CREATE Procedure [dbo].[lgt_sp_getTransactionDateLockList]
    (
        @sUmbrellaSearchText VARCHAR(30)
    )
AS
BEGIN
    SELECT TOP 1000
        t.row_id,
        a.title AS Role,
        b.branch_name AS Branch,
        t.lock_date,
        d.doc_type AS DocumentType
    FROM tbl_transaction_date_lock t
    INNER JOIN tbl_access_class a WITH (NOLOCK) ON a.row_id = t.role2access_class
    INNER JOIN tbl_branch b WITH (NOLOCK) ON b.row_id = t.branch2branch
    INNER JOIN TBL_document_types d WITH (NOLOCK) ON d.row_id = t.document_type2document_types
    WHERE (a.title LIKE '%' + @sUmbrellaSearchText + '%')
        OR (b.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (d.doc_type LIKE '%' + @sUmbrellaSearchText + '%')
    ORDER BY t.row_id DESC;
	  
    PRINT 'Query executed successfully: SELECT TOP 1000 ...';
END;
 go





CREATE Procedure [dbo].[lgt_sp_postSaveTransactionDateLockEntity]
    (
        @nRowId INT,
        @lIsNewEntry BIT,
        @nLoginBranchRowId INT,
        @sFinancialYear VARCHAR(4),
        @sAddedRowIds VARCHAR(3000),
        @sDeletedRowIds VARCHAR(3000),
        @sJsonEntity VARCHAR(MAX)
    )
AS
BEGIN
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';
    DECLARE @sNewLhsNo VARCHAR(20) = '';

    SELECT row_id 
    FROM tbl_transaction_date_lock 
    WHERE row_id = @nRowId;
    
    PRINT 'Query executed successfully: SELECT row_id FROM tbl_transaction_date_lock WHERE row_id = @nRowId';

    GOTO Normal_Exit;

Custom_Error_Exit:
    THROW 50001, @sCustomErrMsg, 0;

Normal_Exit:
    RETURN;
END;
 go

CREATE Procedure [dbo].[lgt_sp_IsVehicleInTransit] (
	@nVehicleRowId int
)
as    
begin
	declare @VehicleInTranEffDate varchar(10) = (
			select format(convert(datetime, def_value, 103),'yyyy/MM/dd') 
			from tbl_app_config_var 
			where upper(var_name) = 'VEH_INTRANSIT_EFFDATE'
		);

	declare @nNeedTransitCheck int = (
		select count(*)
		from tbl_vehicle_master a, tbl_app_list_elm b
		where a.veh_status2app_list_elm = b.row_id
		and   upper(b.elm_ref) <> 'READYFORLOADING'
		and   a.row_id = @nVehicleRowId
	);

	if (@nNeedTransitCheck < 1) 
		select '' as GdmId, '' as BranchName where 1 = 0;
	else 
		select top 1
			a.gdm_id as GdmId, b.branch_name as BranchName 
		from vw_LHSwithGDMLAR a, tbl_branch b
		where a.veh_no2vehicle_master = @nVehicleRowId
		and   a.create_dt > @VehicleInTranEffDate
		and   a.gdm_to_br2branch = b.row_id;
	end;

	select case when @nNeedTransitCheck > 0 then 'true' else 'false' end as IsVehicleInTransitStatus; 
	 go




CREATE Procedure [dbo].[lgt_sp_SelectDocumentType_Transaction_Date_Lock]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @document_type2document_types2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, doc_type as Text from TBL_DOCUMENT_TYPES        
  where       
     doc_type like @sUserSearchText        
  order by doc_type      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;  


 go


CREATE Procedure [dbo].[lgt_sp_getLhsNoToLinkGdm](
	@nVehicleNoRowId int,
	@nLoginBranchRowId int	
)	
as
begin
		select top 1
			cast(a.row_id as varchar) as Code, a.lhs_no as Text 
		from tbl_lhs_head a, tbl_vehicle_master b, tbl_app_list_elm c 
		where b.row_id2lhs_Head = a.row_id
		and   a.lhs_status2app_elm = c.row_id		
		and   b.vehicle2branch = @nLoginBranchRowId
		and   a.lhs_curr_br2branch = @nLoginBranchRowId  -- take care of org and curr both branches
		and   b.row_id = @nVehicleNoRowId
		and   c.elm_ref in ('INITIATED','LHS_DISPATCHED','PARKED');
end;

 go




CREATE Procedure [dbo].[lgt_sp_SelectRole_Transaction_Date_Lock]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @role2access_class2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, title as Text  from tbl_access_class       
  where       
     title like @sUserSearchText        
  order by title      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;  
 go



CREATE Procedure [dbo].[lgt_sp_ApplyLhsPurchaseContract](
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
CREATE Procedure [dbo].[lgt_sp_getDistanceMasterEntityGraph]    -- lgt_sp_getDistanceMasterEntityGraph 1, 2017  
    @Flag INT,             -- 0 for BranchToBranch, 1 for BranchToArea, 2 for PincodeToPincode    
    @nEntityRowId INT      -- Define the data type of @nEntityRowId    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    IF @Flag = 0    
    BEGIN    
        -- Fetch data from tbl_BranchToBranch    
        SELECT 
		    B2B.row_id,    
           B2B.From_branch2branch as FromBranch_Code,    
           fr.branch_name AS FromBranch_Text,    
           B2B.To_branch2branch as ToBranch_Code,    
           tb.branch_name AS ToBranch_Text,  
           B2B.Distance AS distance    
        FROM    
            tbl_BranchToBranch B2B
			 inner join tbl_branch fr with (nolock) on B2B.From_branch2branch=fr.row_id  
             inner join TBL_BRANCH tb with (nolock) on B2B.To_branch2branch =tb.row_id    
        WHERE     
           B2B.row_id = @nEntityRowId;    
     END    
    ELSE IF @Flag = 1    
     BEGIN    
        -- Fetch data from tbl_BranchToArea 
		SELECT 
		    B2A.row_id,    
           B2A.From_branch2branch as FromBranch_Code,    
           fr.branch_name AS FromBranch_Text,    
           B2A.To_area2area as ToArea_Code,    
           tb.[name] AS ToArea_Text,  
            B2A.Is_Oda AS is_Oda,  
           B2A.Distance AS distance    
        FROM    
            tbl_BranchToArea B2A
			 inner join tbl_branch fr with (nolock) on B2A.From_branch2branch= fr.row_id  
             inner join TBL_AREA tb with (nolock) on B2A.To_area2area = tb.row_id    
        WHERE     
           B2A.row_id = @nEntityRowId;   
     
    END    
    ELSE IF @Flag = 2    
    BEGIN   
	
	    SELECT 
		    P2P.row_id,    
           P2P.From_pincode2area as FromPincode_Code,    
           fr.[name] AS FromPincode_Text,    
           P2P.To_pincode2area as ToArea_Code,    
           tb.[name] AS ToArea_Text,  
            P2P.Is_Oda AS is_Oda , 
           P2P.Distance AS distance    
        FROM    
            tbl_PincodeToPincode P2P
			 inner join tbl_area fr with (nolock) on P2P.From_pincode2area= fr.row_id  
             inner join TBL_AREA tb with (nolock) on P2P.To_pincode2area = tb.row_id    
        WHERE     
           P2P.row_id = @nEntityRowId;   
     
    END     
         
    BEGIN    
        -- Handle invalid flag value    
        RAISERROR('Invalid flag value. Please use 0, 1, or 2.', 16, 1);    
        RETURN;    
    END    
END
  go
      
CREATE Procedure [dbo].[lgt_sp_SelectGdmVehicleByCombo] (      
 @nTopRows int,      
 @sUserSearchText varchar(30),      
 @sUmbrellaSearchText varchar(30),      
 @sExcludeRowIds varchar(2000),      
 @sLoginBranchRowId varchar(15)  =null    
)      
as          
begin try          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';      
 declare @nVehicleActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');        
 declare @nVehicleReadyRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','READYFORLOADING');      
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);      
      
 select top (@nTopRows)      
  a.row_id as Code, a.rto_no as Text, b.row_id as VehicleType_Code, b.type_id as VehicleType_Text,         
  c.row_id as VehicleNature_Code, c.name as VehicleNature_Text,      
  a.veh_status2app_list_elm as VehicleStatus_Code,       
   (select name from tbl_app_list_elm where row_id = a.veh_status2app_list_elm) as VehicleStatus_Text,      
  d.row_id as VehicleVendor_Code, d.cust_name as VehicleVendor_Text      
 from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d      
 where a.vehicle2vehicle_type = b.row_id       
 and   a.vehicle_ownership2app_elm = c.row_id      
 and   a.veh_vendor2account = d.row_id      
 and   a.veh_cond_status2app_elm = @nVehicleActiveRowId      
 --and  1 = case       
 --  when a.veh_status2app_list_elm = @nVehicleReadyRowId     
   --and isnull(vehicle2branch,0) <> @nLoginBranchRowId then 1      
   --when vehicle2branch = @nLoginBranchRowId then 1      
   --else 0      
  --end      
 and   a.rto_no like @sUserSearchText;      
goto Normal_Exit;      
      
Custom_Error_Exit:      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;      
      
Normal_Exit:      
      
end try          
begin catch           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;      
end catch; 
 go






CREATE Procedure [dbo].[lgt_sp_getDistanceViewList]    
    @Flag INT, -- 0 for BranchToBranch, 1 for BranchToArea, 2 for PincodeToPincode    
   @sUmbrellaSearchText varchar(30) = '%'   
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    IF @Flag = 0    
    BEGIN    
        -- Fetch data from tbl_BranchToBranch    
        SELECT    
             TBB.row_id,    
            FR.branch_name AS [From Branch] ,    
            TB.branch_name AS  [To Branch],  
            TBB.Distance AS Distance    
        FROM    
            tbl_BranchToBranch  TBB 
			INNER JOIN TBL_BRANCH FR on TBB.From_branch2branch = FR.row_id
			INNER JOIN TBL_BRANCH TB on TBB.To_branch2branch = TB.row_id
   where        
    (FR.branch_name LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.branch_name LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by TBB.row_id desc;           
    END  
	      
    ELSE IF @Flag = 1    
    BEGIN    
        -- Fetch data from tbl_BranchToArea    
        SELECT    
             TBA.row_id,    
            FR.branch_name AS [From Branch] ,    
            TB.[name] AS  [To Area],  
            TBA.Distance AS Distance,
			TBA.Is_Oda AS [Is ODA]    
        FROM    
            tbl_BranchToArea  TBA 
			INNER JOIN TBL_BRANCH FR on TBA.From_branch2branch= FR.row_id
			INNER JOIN TBL_AREA TB on TBA.To_area2area = TB.row_id
   where        
    (FR.branch_name LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.[name] LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by TBA.row_id desc; 
							 
  END    
    ELSE IF @Flag = 2    
    BEGIN    
        -- Fetch data from tbl_PincodeToPincode    
        SELECT    
             P2P.row_id,    
            FR.pincode AS [From Pincode] ,    
            TB.pincode AS  [To Pincode],  
            P2P.Distance AS Distance,
			P2P.Is_Oda AS [Is ODA]    
        FROM    
            tbl_PincodeToPincode  P2P 
			INNER JOIN TBL_AREA FR on P2P.From_pincode2area = FR.row_id
			INNER JOIN TBL_AREA TB on P2P.To_pincode2area = TB.row_id
   where        
    (FR.pincode LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.pincode LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by P2P.row_id desc; 
							 
 END    
    ELSE    
    BEGIN    
        -- Handle invalid flag value    
        RAISERROR('Invalid flag value. Please use 0, 1, or 2.', 16, 1);    
        RETURN;    
    END    
END
 go


CREATE Procedure [dbo].[lgt_sp_SelectGdmToCity] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.city_name as Text, b.district_name as District
	from tbl_city a, tbl_district b
	where a.city2district= b.row_id
	and   a.city_name like @sUserSearchText	
	order by a.city_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go


CREATE Procedure [dbo].[lgt_sp_postSaveDistanceEntity](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(3000),    
   @sDeletedRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';  
   declare @sNewLhsNo varchar(20) = '';  
  
  
  SELECT * FROM tbl_BranchToBranch WHERE row_id = @nRowId

     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  
   go




CREATE Procedure [dbo].[lgt_sp_SelectGdmToBranch] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);
	declare @nBranchActiveRowId int = (
			select b.row_id 
			from tbl_app_list_elm b, tbl_app_list a 
			where b.list_elm2app_list = a.row_id
			and   a.list_ref = 'OBJECT_STATUS'
			and  	upper(b.elm_ref) = 'ACTIVE'
		);

	select 
		top (@nTopRows)
		a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
	from tbl_branch a, tbl_app_list_elm b 
	where a.branch_type2app_elm = b.row_id
	and   a.branch_status2app_elm = @nBranchActiveRowId
	and   a.row_id <> @nLoginBranchRowId
	and   b.elm_ref in ('LOCATION', 'OWN_FRIANCHISE', 'THIRD_PARTY_FRIANCHISE')
	and   a.branch_name like @sUserSearchText	
	order by a.branch_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
 go



CREATE Procedure [dbo].[lgt_sp_SelectAreaB2A] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30) ,
  @sExcludeRowIds varchar(2000)          
             
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, [name] as Text  from TBL_AREA       
  where       
     [name] like @sUserSearchText        
  order by [name]      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   

 go



CREATE Procedure [dbo].[lgt_sp_SelectCommonVehicleVendor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, c.name as Account, isnull(a.gst_cust_wise,0) as IsGstApplicable
	from tbl_bus_cust a, tbl_app_list_elm b, tbl_bus_acc c
	where a.bc_type2app_elm = b.row_id
	and   a.cust_belongs2bus_ac = c.row_id
	and   b.elm_ref = 'VEHICLE_AGENT'
	and   a.cust_name like @sUserSearchText
	order by a.cust_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
 go




CREATE Procedure [dbo].[lgt_sp_SelectBranch_Docket_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)           
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
 declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   





 go
  
  
      
CREATE Procedure [dbo].[lgt_sp_SelectGcListAvailableForGdm](        
 --declare @nTopRows int =100,        
 --@sUserSearchText varchar(30)='15391628477',        
 --@sUmbrellaSearchText varchar(30),        
 --@sExcludeRowIds varchar(2000),        
 --@sLoginBranchRowId varchar(15)=268436333,        
 --@sGdmFromBranchRowId varchar(15)=268436333,        
 --@sGdmToBranchRowId varchar(15),        
 --@sGdmTypeRefText varchar(30)='REGULAR_GDM',        
 --@sScannedGcNos varchar(8000)='15391628477'        
 @nTopRows int,          
 @sUserSearchText varchar(30),          
 @sUmbrellaSearchText varchar(30),          
 @sExcludeRowIds varchar(2000),          
 @sLoginBranchRowId varchar(15),          
 @sGdmFromBranchRowId varchar(15),          
 @sGdmToBranchRowId varchar(15),          
 @sGdmTypeRefText varchar(30)='REGULAR_GDM',          
 @sScannedGcNos varchar(8000),    
 @sReportingBranchRowIds varchar(max)    
)         
as        
begin        
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int),         
  @nGdmFromBranchRowId int = cast(@sGdmFromBranchRowId as int), @nGdmToBranchRowId int         
  = cast(@sGdmToBranchRowId as int);        
 declare @oAllowedGcToBranches table (gc_to_branch_row_id int primary key);        
 declare @nIsUseToBranchFilter int = (         
   select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISALLOWROUTEFILECONFIGURATION'        
  );        
 declare @oAllowedGcTypes table (gc_type_row_id int);        
 declare @nLocalColTypeRowId int = 0, @nLocalColDoneRowId int = 0, @lCheckLocalColCondOnGc bit = 0;        
         
 /* Pradeep 22-05-2024 changes for GDM scanned GC no requirement 0 - regular combo or dialog call > 0 - scanner based call  */        
 declare @nScannedGcCount int = -1;        
 declare @aGcNos table (ScannedGcId varchar(100) primary key);         
         
 insert into @aGcNos (ScannedGcId)        
 select val from dbo.fn_String_To_Table(@sScannedGcNos,',',1);        
 select @nScannedGcCount = @@rowcount;         
    
 /* Pradeep 08-08-2024 changes for controlling branch filter on GC selection  */          
 declare @nReportingBranchCount int = -1;        
 insert into @oAllowedGcToBranches (gc_to_branch_row_id)        
  select cast(val as int) from dbo.fn_String_To_Table(@sReportingBranchRowIds,',',1);        
 select @nReportingBranchCount = @@rowcount;    
        
 /* Populate allowed gc to branches to use as join in main query for regular GDM only */    
 if (@nReportingBranchCount > 0) begin    
  set @nIsUseToBranchFilter = 1;    
 end else begin       
 set @nIsUseToBranchFilter = isnull(@nIsUseToBranchFilter,0);     
 if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin        
  insert into @oAllowedGcToBranches exec lgt_sp_getRouteConfigToBranchList @nGdmFromBranchRowId = @nGdmFromBranchRowId, @nGdmToBranchRowId = @nGdmToBranchRowId;        
  if (@@rowcount < 1) set @nIsUseToBranchFilter = 0;        
 end;        
  end;    
         
 /* Populate GC types in temp table to use as in clause in main query */        
 if (@sGdmTypeRefText = 'FTL_GDM')         
  insert into @oAllowedGcTypes        
   select b.row_id        
   from tbl_app_list a, tbl_app_list_elm b        
   where b.list_elm2app_list = a.row_id        
   and   a.list_ref = 'LR_TYPES'        
   and   b.elm_ref = 'FTL_1'          
 else         
  insert into @oAllowedGcTypes        
   select b.row_id        
   from tbl_app_list a, tbl_app_list_elm b        
   where b.list_elm2app_list = a.row_id        
   and   a.list_ref = 'LR_TYPES'        
   and   b.elm_ref <> 'FTL_1';          
         
 /* Populate smart flag for LCM done condition for local collection GC by pass it for FTL */        
 set @nLocalColTypeRowId = (        
  select b.row_id        
  from tbl_app_list_elm b, TBL_APP_LIST a         
  where b.list_elm2app_list = a.row_id        
  and   a.list_ref = 'COLLECTION_TYPE'        
  and   b.elm_ref = 'LOCAL_COLLECTION'        
 );        
        
 set @nLocalColDoneRowId = (        
 select b.row_id        
  from tbl_app_list_elm b, TBL_APP_LIST a         
  where b.list_elm2app_list = a.row_id        
  and   a.list_ref = 'LR_COLLECTION_STATUS'        
  and   b.elm_ref = 'COLLECTION_DONE'        
 );         
         
 /* Except FTL GDM rest need to check local collection completed before GC can be added to GDM */        
 set @lCheckLocalColCondOnGc = (        
  select case        
   when (@sGdmTypeRefText = 'FTL_GDM') then 0        
   when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1         
 else 0        
  end        
 );         
         
 /* main if FOR REGULAR COMBO AND DIALOG call */        
 if (@nScannedGcCount < 1) begin        
          
  if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin        
          
   --print 'using with route select GC list ..';        
   select top (@nTopRows)        
    a.lr_id as ScannedGcId, 1 as IsVerified,        
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,         
    d.branch_name as LrToBranch, e.cust_name as LrConsignor, f.cust_name as LrConsignee,        
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,         
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,        
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,        
    a.lr_payment_type2app_elm as LrPaymentType_Code,         
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,        
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,        
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,        
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,        
    (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight           
   ,a.reference_no as Referenceid    
   from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f, @oAllowedGcToBranches g        
   where a.lr_ops_status2app_elm = b.row_id        
   and   a.lr_payable2app_elm = c.row_id        
   and   a.lr_to2branch = d.row_id         
   and   a.lr_con2bc_cust = f.row_id        
   and   a.lr_cor2bc_cust = e.row_id        
   and   a.lr_to2branch = g.gc_to_branch_row_id        
   and   a.lr_current_br2site = @nLoginBranchRowId         
   and   isnull(a.is_pod_created,0) <> 1        
   and   b.elm_ref in ('CROSSING','BOOKING')    
   and  a.creation_Dt >='04/01/2024'       
   and    isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)        
   and   1 = case         
      when @lCheckLocalColCondOnGc < 1 then 1        
      when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1         
      when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0         
      else 1         
     end         
   and   a.lr_to2branch <> @nLoginBranchRowId        
   and   1 = case        
      when @sUserSearchText = '%' then 1        
      when a.lr_id like @sUserSearchText then 1        
      else 0        
     end        
   order by a.lr_id;        
          
  end else begin        
          
   --print 'using with no route select GC list ..';        
   select top (@nTopRows)        
    a.lr_id as ScannedGcId, 1 as IsVerified,        
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,         
    d.branch_name as LrToBranch, e.cust_name as LrConsignor, f.cust_name as LrConsignee,        
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,         
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,        
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,        
    a.lr_payment_type2app_elm as LrPaymentType_Code,         
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,        
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,        
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,        
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,        
    (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight          
  ,a.reference_no as Referenceid    
  from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f        
   where a.lr_ops_status2app_elm = b.row_id        
   and   a.lr_payable2app_elm = c.row_id        
   and   a.lr_to2branch = d.row_id         
   and   a.lr_con2bc_cust = f.row_id        
   and   a.lr_cor2bc_cust = e.row_id        
   and   a.lr_current_br2site = @nLoginBranchRowId         
   and  isnull( a.is_pod_created ,0) <> 1          
   and   b.elm_ref in ('CROSSING','BOOKING')   
   and a.creation_Dt >='04/01/2024'        
   and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)        
   and   1 = case         
      when @lCheckLocalColCondOnGc < 1 then 1        
      when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1         
      when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0         
      else 1         
     end         
   and   a.lr_to2branch <> @nLoginBranchRowId      
   and A.lr_current_br2site<>A.lr_to2branch      
   and   1 = case        
      when @sUserSearchText = '%' then 1        
      when a.lr_id like @sUserSearchText then 1        
      else 0        
     end        
   order by a.lr_id;        
  end         
         
 /* else of [main if FOR REGULAR COMBO AND DIALOG call] else part is for scanned GCs */        
 end else begin        
  --select elm.elm_ref, * from @oAllowedGcTypes f , TBL_APP_LIST_ELM elm where elm.row_id = f.gc_type_row_id        
        
   select b.ScannedGcId, case when coreqry.Code is null then 0 else 1 end as IsVerified, coreqry.*        
   from (        
    select top (@nTopRows)        
     a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,         
     d.branch_name as LrToBranch, e.cust_name as LrConsignor, f.cust_name as LrConsignee,        
     a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,         
     a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,        
     (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,        
     a.lr_payment_type2app_elm as LrPaymentType_Code,         
       (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,        
     (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,        
     (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,        
     (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,        
     (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight          
    ,a.reference_no as Referenceid    
 from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f        
    where a.lr_ops_status2app_elm = b.row_id        
    and   a.lr_payable2app_elm = c.row_id        
    and   a.lr_to2branch = d.row_id         
    and   a.lr_con2bc_cust = f.row_id        
    and   a.lr_cor2bc_cust = e.row_id        
    and   a.lr_current_br2site = @nLoginBranchRowId         
    and isnull(  a.is_pod_created,0) <> 1          
    and   b.elm_ref in ('CROSSING','BOOKING')    
 and a.creation_Dt >='04/01/2024'       
    and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)        
    and   1 = case         
       when @lCheckLocalColCondOnGc < 1 then 1        
       when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1         
       when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and         
       (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0         
       else 1         
      end         
    and   a.lr_to2branch <> @nLoginBranchRowId        
 and A.lr_current_br2site<>A.lr_to2branch      
    and   1 = case        
       when @sUserSearchText = '%' then 1        
       when a.lr_id like @sUserSearchText then 1        
       else 0        
      end        
   ) coreqry         
   right outer join @aGcNos b on coreqry.Text = b.ScannedGcId        
   order by coreqry.Text;        
        
 end;        
         
end;        
 go



CREATE Procedure [dbo].[lgt_sp_SelectBranchB2B] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30) ,
 @sExcludeRowIds varchar(2000)  
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   
-------------------------------------------------------------------------------------
 go

CREATE Procedure [dbo].[lgt_sp_SelectCommonVehicleType] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.type_id as Text, carry_capacity as Capacity
	from tbl_vehicle_type a, tbl_app_list_elm b
	where a.vehicle_status2app_elm = b.row_id
	and   b.elm_ref = 'ACTIVE'	
	and   a.type_id like @sUserSearchText
	order by a.type_id;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go
create procedure lgt_sp_SelectGcListAvailableForGdmByScan (    
   @nTopRows int,      
   @sUserSearchText varchar(30),      
   @sUmbrellaSearchText varchar(30),      
   @sExcludeRowIds varchar(2000),      
   @sLoginBranchRowId varchar(15),      
   @sGdmFromBranchRowId varchar(15),      
   @sGdmToBranchRowId varchar(15),      
   @sGdmTypeRefText varchar(30),      
   @sScannedGcNos varchar(max),
   @sReportingBranchRowIds varchar(max)
)     
as    
begin    
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int),  @nGdmFromBranchRowId int = cast(@sGdmFromBranchRowId as int);
   declare @nGdmToBranchRowId int = cast(@sGdmToBranchRowId as int);
 
   /* Do all Donkey and mechanical stuff */
   declare @aAllowedGcToBranches table (gc_to_branch_row_id int primary key);
   declare @aAllowedGcTypes table (gc_type_row_id int);
   declare @nReportingBranchCount int = -1;
   
   declare @nIsUseToBranchFilter int = (
      select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISALLOWROUTEFILECONFIGURATION'
      );    
 
   declare @nLocalColTypeRowId int = dbo.rwf_fn_getAppListElmRowId('COLLECTION_TYPE','LOCAL_COLLECTION');
   declare @nLocalColDoneRowId int = dbo.rwf_fn_getAppListElmRowId('LR_COLLECTION_STATUS','COLLECTION_DONE');
   declare @nLrCrossingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');
   declare @nLrBookingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
   declare @nLrPartLoadRowId int = dbo.rwf_fn_getAppListElmRowId('LR_TYPES','P-_PART_LOAD');
   
   declare @lCheckLocalColCondOnGc bit = (     
      select case    
         when (@sGdmTypeRefText = 'FTL_GDM') then 0    
         when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
         else 0    
      end    
   );     
   
   declare @nScannedGcCount int = -1;
   declare @aGcNos table (
      Code int primary key,
      Text varchar(100), 
      ScannedGcId varchar(100),
      IsVerified int,
      LrCreatedDate varchar(10),
      LrStatus varchar(100),
      LrToBranch varchar(200),
      LrConsignor varchar(200),
      LrConsignee varchar(200),
      LrInvoiceValue float,
      LrAmount float,
      LrTotalQuantity float,
      LrTotalWeight float,
      LrDeliveryArea varchar(200),
      LrPaymentType_Code int, 
      LrPaymentType_Text varchar(100),
      LrDeliveryType varchar(100),
      LrActualWeight float,
      LrOrginalQuantity float,
      LrChargedWeight float,
      Referenceid varchar(100),
      x_is_lr_pod_created bit,
      x_lr_current_branch_row_id int,
      x_lr_status_row_id int,
      x_lr_type_row_id int,
      x_lr_collection_status_row_id int,
      x_lr_collection_type_row_id int,
      x_lr_to_branch_row_id int     
   );
   
   /* Except FTL GDM rest need to check local collection completed before GC can be added to GDM */    
   set @lCheckLocalColCondOnGc = (    
      select case    
         when (@sGdmTypeRefText = 'FTL_GDM') then 0    
         when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
         else 0    
      end    
   );
   
   -- print 'Debug 01 ' + cast(SYSDATETIME() as varchar);   
   
   -- all 'x_' columns are to verify valid GC or not i.e. update valid flag, to add to GDM, not needed for UI
   insert into @aGcNos
   select 
      b.row_id as Code, a.Val as Text, a.Val as ScannedGcId, 
      0 as IsVerified,
      cast(b.creation_dt as varchar(10)) as LrCreatedDate,
      (select name from tbl_app_list_elm where b.lr_ops_status2app_elm = row_id) as LrStatus,
      (select branch_name from tbl_branch where b.lr_to2branch = row_id) as LrToBranch,
      (select cust_name from tbl_bus_cust where b.lr_con2bc_cust = row_id) as LrConsignee,
      (select cust_name from tbl_bus_cust where b.lr_cor2bc_cust = row_id) as LrConsignor,    
      b.invoice_value as LrInvoiceValue, b.grand_total as LrAmount,     
      b.lr_total_qty as LrTotalQuantity, b.lr_total_weight as LrTotalWeight,    
      (select name from tbl_area where b.lr_del_area2area = row_id) as LrDeliveryArea, 
      b.lr_payment_type2app_elm as LrPaymentType_Code,     
         (select name from tbl_app_list_elm where b.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,         
      (select name from tbl_app_list_elm where b.lr_del_typ2app_elm = row_id) as LrDeliveryType,      
      (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrActualWeight,    
      (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrOrginalQuantity,    
      (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrChargedWeight,
      b.reference_no as Referenceid,
      cast(isnull(is_pod_created,0) as bit) as x_is_lr_pod_created,
      b.lr_current_br2site as x_lr_current_branch_row_id,
      b.lr_ops_status2app_elm as x_lr_status_row_id,
      b.lr_type2app_elm as x_lr_type_row_id,
      b.lr_coll_status2app_elm as x_lr_collection_status_row_id,
      b.lr_coll_typ2coll_typ as x_lr_collection_type_row_id,
      b.lr_to2branch as x_lr_to_branch_row_id
   from dbo.fn_String_To_Table(@sScannedGcNos,',',1) a, tbl_lr_head b
   where a.Val = b.lr_id;
   
   update @aGcNos
      set IsVerified = 1
   where x_lr_current_branch_row_id = @nLoginBranchRowId
   and   x_lr_to_branch_row_id <> @nLoginBranchRowId 
   and   x_is_lr_pod_created < 1
  -- and   isnull(x_lr_type_row_id,@nLrPartLoadRowId) = @nLrPartLoadRowId
   and   x_lr_status_row_id in (@nLrCrossingRowId, @nLrBookingRowId)
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (x_lr_collection_type_row_id <> @nLocalColTypeRowId) then 1     
      when ((x_lr_collection_type_row_id = @nLocalColTypeRowId) and (x_lr_collection_status_row_id <> @nLocalColDoneRowId)) then 0     
      else 1     
   end;
   
   select  
      ScannedGcId, Code, Text, IsVerified, LrCreatedDate, LrStatus, LrToBranch,
      LrConsignor, LrConsignee,
      LrInvoiceValue, LrAmount, LrTotalQuantity, LrTotalWeight, LrActualWeight, LrOrginalQuantity, LrChargedWeight,
      LrDeliveryArea, LrPaymentType_Code, LrPaymentType_Text, LrDeliveryType, Referenceid
   from @aGcNos;
   
   -- print 'Debug 02 ' + cast(SYSDATETIME() as varchar);
end;    
 go




CREATE Procedure [dbo].[lgt_sp_SelectCity_Docket_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)             
 -- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @city_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, city_name as Text  from TBL_CITY      
  where       
     city_name like @sUserSearchText        
  order by city_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   


 go


CREATE Procedure [dbo].[lgt_sp_SelectCommonSupervisor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)	
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';	
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);
	
	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, d.branch_name as Branch
	from tbl_bus_cust a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d 
	where a.bc_type2app_elm = b.row_id
	and   a.bc_status2app_elm = c.row_id
	and   a.bus_cust_belongs2branch = d.row_id
	and   d.row_id = @nLoginBranchRowId
	and   b.elm_ref = 'OTHER_VENDOR'
	and   c.elm_ref = 'ACTIVE'
	and   a.cust_name like @sUserSearchText
	order by a.cust_name;		
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go



CREATE Procedure [dbo].[lgt_sp_SelectPincodeP2P] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30) , 
 @sExcludeRowIds varchar(2000)  =''
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, pincode as [Text], 
  [name] as area
  from TBL_AREA   
  
  where       
     pincode like @sUserSearchText        
  order by pincode      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   

--------------------------------------------------------------------------------------------------------------------
 go


CREATE Procedure [dbo].[lgt_sp_SelectCommonContact] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)		
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);	
	
	select coreqry.* from 
	(
	select top (@nTopRows)
		a.row_id as Code, a.salutation + ' ' + a.fname + ' ' + a.lname as Text, b.branch_name as Branch
	from tbl_contact a, tbl_branch b, tbl_cntct_wrkng_brnch c, tbl_app_list_elm d
	where a.row_id = c.wrkng_cntact2contact
	and   c.wrk_branch2branch = b.row_id
	and   a.contact_role2app_elm = d.row_id
	and   d.elm_ref = 'LOADER'
	and   b.row_id = @nLoginBranchRowId
	) coreqry
	where coreqry.Text like @sUserSearchText
	order by coreqry.Text
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

 go


-- lgt_sp_getVehicleTatList


CREATE Procedure [dbo].[lgt_sp_getVehicleTatList] (
  @sUmbrellaSearchText varchar(30)
)
AS
BEGIN
  SELECT TOP 1000
    vt.row_id AS RowId,
    b1.branch_name AS FromBranch,
    b2.branch_name AS ToBranch,
    c1.city_name AS FromCity,
    c2.city_name AS ToCity,
    vt.from_km,
    vt.to_km,
    cus.cust_name AS Customer,
    v.type_id AS VehicleType,
    vt.tatdays_internal,
    vt.tatdays_customer
  FROM tbl_vehicle_tat vt
  INNER JOIN TBL_BRANCH b1 ON vt.from_branch2branch = b1.row_id
  INNER JOIN TBL_BRANCH b2 ON vt.to_branch2branch = b2.row_id
  INNER JOIN TBL_CITY c1 ON vt.from_city2city = c1.row_id
  INNER JOIN TBL_CITY c2 ON vt.to_city2city = c2.row_id
  INNER JOIN TBL_BUS_CUST cus ON vt.customer2bus_cust = cus.row_id
  INNER JOIN TBL_VEHICLE_TYPE v ON vt.vehicle_type2vehicle_type = v.row_id
  WHERE (cus.cust_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (b1.branch_name LIKE '%' + @sUmbrellaSearchText + '%') 
		OR (b2.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (c1.city_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (c2.city_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR(v.type_id LIKE '%' + @sUmbrellaSearchText + '%')-- Assuming type_id is the correct column
  ORDER BY vt.row_id DESC;
END;


 go



CREATE Procedure [dbo].[lgt_sp_getLhsEntityGraph](
	@nEntityRowId int,
	@nLoginBranchRowId int
)	
as
begin
	declare @nLhsBookingBpRowId int = 0;
	declare @fTotalAdvance float = 0, @fTdsAmount float = 0, @fTotalExpense float = 0, @fBalanceAmount float = 0;
	declare @nAdvChrgRowId int = 0, @nBalChrgRowId int = 0, @nTdsChrgRowId int = 0;
	
	select @nLhsBookingBpRowId = b.row_id
		from tbl_app_list a, tbl_app_list_elm b
		where b.list_elm2app_list = a.row_id
		and   a.list_ref = 'LHS_BUSINESS_PROCESS'
		and   b.elm_ref = 'LHS_BOOKING';	

	select 
		@nAdvChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@ADV'),
		@nBalChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@BAL'),
		@nTdsChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@TDS');
	
	select  
		@fTotalAdvance = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nAdvChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId),
		@fBalanceAmount = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nBalChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId),
		@fTdsAmount = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nTdsChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId);	
	
	if (@nEntityRowId < 0) begin		
		select 
			cast(row_number() over(order by c.row_id) as int) as row_id,
			cast(0 as float) as amount, cast(0 as float) as contractual_amount, -1 as applied_charge2cntr_charge_scope, 0 as lhs_chrg_det2lhs_head, 			
			cast(row_number() over(order by c.row_id) as int)-1 as ChargeIndexNo, 
			cast(c.row_id as varchar) as ChargeHead_Code, c.title as ChargeHead_Text, substring(c.chrg_code,2,len(c.chrg_code)) as ChargeCode,			
			'-1' as ChargeToPaidByAcc_Code, null as ChargeToPaidByAcc_Text,
			@nLoginBranchRowId as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = @nLoginBranchRowId) as BusProcessOwnerBranch_Text,
			@nLhsBookingBpRowId as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = @nLhsBookingBpRowId) as BusProcessName_Text,
			-1 as ChallanId_Code, null as ChallanId_Text
		from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
		where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id    
		and   b.chrg_tmpl_det2chrg_head = c.row_id    
		and   a.tml_id = 'LHS'
		order by b.rank;	
		
		goto exit_proc;
	end;
	
	select 
		a.row_id, a.lhs_no,		
		a.lhs_state2app_elm as State_Code, (select name from tbl_app_list_elm where row_id = a.lhs_state2app_elm) as State_Text,
		a.lhs_status2app_elm as Status_Code, (select name from tbl_app_list_elm where row_id = a.lhs_status2app_elm) as Status_Text, 
		a.applied_contract_id, 0 as applied_contract_count, 
		a.applied_contract2cntr_head as  AppliedContract_Code, (select cntr_id from tbl_cntr_head where row_id = a.applied_contract2cntr_head) as AppliedContract_Text,
		a.load_type2app_list_elm as LoadType_Code, (select name from tbl_app_list_elm where a.load_type2app_list_elm = row_id) as LoadType_Text,
		a.veh_no, a.create_dt, a.entry_date, a.lhs_weight, 
		a.petrol_pump_vendor2bus_cust as PetrolPumpVendor_Code, (select cust_name from tbl_bus_cust where a.petrol_pump_vendor2bus_cust = row_id) as PetrolPumpVendor_Text,
		a.lhs_org_br2branch as OriginalBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_org_br2branch) as OriginalBranch_Text,
		a.lhs_final_br2branch as FinalBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_final_br2branch) as FinalBranch_Text,
		--a.lhs_head2touching_branch as TouchingBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_head2touching_branch) as TouchingBranch_Text,
		a.lhs_curr_br2branch as CurrentBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_curr_br2branch) as CurrentBranch_Text,
		a.from_city2city as FromCity_Code, (select city_name from tbl_city where a.from_city2city  = row_id) as FromCity_Text,
		a.lhs_city2city as DestinationCity_Code, (select city_name from tbl_city where a.lhs_city2city = row_id) as DestinationCity_Text,		
		a.lhs_create2user as CreatedByUser_Code, (select login_id from tbl_user where a.lhs_create2user = row_id) as CreatedByUser_Text,
		a.lhs_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.lhs_created2bus_acc = row_id) as CreatedForAccount_Text,
		a.lhs_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.lhs_created2bus_dept = row_id) as CreatedByDept_Text,	
		a.veh_no2vehicle_master as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.veh_no2vehicle_master = row_id) as VehicleRtoNo_Text,		
		a.lhs_veh_owner_type2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.lhs_veh_owner_type2app_elm = row_id) as VehicleNature_Text,		
		a.lhs_veh_vendor2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.lhs_veh_vendor2bus_cust = row_id) as VehicleVendor_Text,				
		a.lhs_veh_type2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.lhs_veh_type2vehicle_type = row_id) as VehicleType_Text,		
		a.driver_contact, a.vehicle_contact, a.driver_name, isnull(a.tds_percentage,0) as tds_percentage,
		--a.lhs_driver2contact as DriverName_Code, (select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.lhs_driver2contact = row_id) as DriverName_Text,
		a.bal_payableat2branch as BalancePayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.bal_payableat2branch) as BalancePayableAtBranch_Text,		
		a.adv_payableat2branch as AdvancePayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.bal_payableat2branch) as AdvancePayableAtBranch_Text,
		a.std_freight, a.diesel, a.std_diesel, a.demand_amount, a.demand_approved_amount, cast(a.demand_approved_date as varchar(10)) as demand_approved_date, 
		a.demand_status2app_list_elm as DemandStatus_Code, (select name from tbl_app_list_elm where a.demand_status2app_list_elm = row_id) as DemandStatus_Text,
		a.demand_approved_user2user as DemandApprovedBy_Code, (select login_id from tbl_user where row_id = a.demand_approved_user2user) as DemandApprovedBy_Text,
   	@fTotalAdvance as TotalAdvance, @fBalanceAmount as BalanceAmount, @fTdsAmount as TdsAmount,   
		(
			select sum(amount) from 
			tbl_lhs_charges 
			where lhs_chrg_det2lhs_head = @nEntityRowId 
			and lhs_chrg_hd2chrg_hd not in (@nAdvChrgRowId,@nBalChrgRowId,@nTdsChrgRowId)
		) as TotalExpense,		
		a.eway_bill_no, a.remarks,
		(select 
			case 
				when (elm_ref not in ('LHS_STATUS_CLOSED', 'PARKED')) and (a.lhs_org_br2branch = @nLoginBranchRowId) then 0
				when a.lhs_org_br2branch <> @nLoginBranchRowId then 1  			
				when elm_ref = 'LHS_STATUS_CLOSED' then 1			
				else 1 
			end 
		from tbl_app_list_elm 
		where row_id = a.lhs_status2app_elm) as IsDisableModify		
	from tbl_lhs_head a
	where a.row_id = @nEntityRowId;	
	
	select a.row_id, a.linked_dt, a.lhs_det2lhs_head, 
		a.lhs_gdm2gdm_head as LinkedGdmId_Code, b.gdm_id as LinkedGdmId_Text,
		a.lhs_linking_br2branch as LinkingBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_linking_br2branch) as LinkingBranch_Text,
		a.lhs_linked_usr2user as LinkingUser_Code, (select login_id from tbl_user where row_id = a.lhs_linked_usr2user) as LinkingUser_Text,		
		--a.gdm_eta, a.driver_amount
		b.gdm_weight as GdmWeight, cast((select sum(lr_itm_qty) from tbl_gdm_details where gdm_det2gdm_head = b.row_id) as float) as GdmQuantity, 		
		b.gdm_from_br2branch as GdmFromBranch_Code, (select branch_name from tbl_branch where row_id = b.gdm_from_br2branch) as GdmFromBranch_Text,
		b.gdm_to_br2branch as GdmToBranch_Code, (select branch_name from tbl_branch where row_id = b.gdm_to_br2branch) as GdmToBranch_Text
	from tbl_lhs_det a, tbl_gdm_head b
	where a.lhs_gdm2gdm_head = b.row_id
	and   a.lhs_det2lhs_head = @nEntityRowId;

	select (coreqry.rank - 1) as ChargeIndexNo, coreqry.* 
	from (
		select a.row_id, a.amount, a.contractual_amount, a.lhs_chrg_det2lhs_head, 
			a.lhs_chrg_hd2chrg_hd as ChargeHead_Code, b.title as ChargeHead_Text, substring(b.chrg_code,2,len(b.chrg_code)) as ChargeCode,
			isnull(applied_charge2cntr_charge_scope,-1) as applied_charge2cntr_charge_scope, b.rank,
			a.lhs_chrg_to_be_paidby2acc as ChargeToPaidByAcc_Code, (select name from tbl_bus_acc where row_id = a.lhs_chrg_to_be_paidby2acc) as ChargeToPaidByAcc_Text,
			a.lhs_chrg_bp_owner2branch as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_chrg_bp_owner2branch) as BusProcessOwnerBranch_Text,
			a.lhs_chrg_bp2app_elm as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = a.lhs_chrg_bp2app_elm) as BusProcessName_Text,
			a.lhs_chrg2challan_head as ChallanId_Code, (select challen_id from tbl_challen_head where row_id = a.lhs_chrg2challan_head) as ChallanId_Text
		from tbl_lhs_charges a, (
				select tmpl_def.tml_id, chrg_head.row_id as chrg_row_id, chrg_head.chrg_code, chrg_head.title, tmpl_det.rank
				from tbl_chrg_tmpl_def tmpl_def, tbl_chrg_tmpl_det tmpl_det, tbl_chrg_head chrg_head
				where tmpl_det.chrg_tmpl_det2chrg_tmpl_def = tmpl_def.row_id    
				and   tmpl_det.chrg_tmpl_det2chrg_head = chrg_head.row_id    
				and   tmpl_def.tml_id = 'LHS'
			) b
		where a.lhs_chrg_hd2chrg_hd = b.chrg_row_id
		and   a.lhs_chrg_det2lhs_head = @nEntityRowId
		union all	
		select 
			(b.rank * -1) as row_id, cast(0 as float) as amount, cast(0 as float) as contractual_amount, @nEntityRowId as lhs_chrg_det2lhs_head, 
			cast(c.row_id as varchar) as ChargeHead_Code, c.title as ChargeHead_Text, substring(c.chrg_code,2,len(c.chrg_code)) as ChargeCode,
			-1 as applied_charge2cntr_charge_scope, b.rank,
			'-1' as ChargeToPaidByAcc_Code, null as ChargeToPaidByAcc_Text,
			@nLoginBranchRowId as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = @nLoginBranchRowId) as BusProcessOwnerBranch_Text,
			@nLhsBookingBpRowId as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = @nLhsBookingBpRowId) as BusProcessName_Text,
			-1 as ChallanId_Code, null as ChallanId_Text
		from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
		where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id    
		and   b.chrg_tmpl_det2chrg_head = c.row_id    
		and   a.tml_id = 'LHS'
		and   c.row_id not in (select lhs_chrg_hd2chrg_hd from tbl_lhs_charges where lhs_chrg_det2lhs_head = @nEntityRowId)
	) coreqry
	order by coreqry.rank;	
	
	select 
		a.row_id, cast(row_number() over(order by a.row_id) as int)-1 as AdvanceIndexNo, a.lhs_advance2lhs_head, a.amount, 
		a.pay_mode2app_list_elm as PayMode_Code,(select name from tbl_app_list_elm where a.pay_mode2app_list_elm = row_id) as PayMode_Text,
		a.payable_at2branch as PayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.payable_at2branch) as PayableAtBranch_Text,
		a.bank_name2ledger as BankName_Code, (select distinct sub_name from vw_getledgerswithpayreconlyselectedbanks where ledger_row_id = a.bank_name2ledger) as BankName_Text,
		--cast(a.pay_date as varchar(10)) as pay_date, cast(a.cheque_or_trans_date as varchar(10)) as cheque_or_trans_date
		format(a.pay_date, 'yyyy/MM/dd') as PayDate_SqlValue, format(a.cheque_or_trans_date, 'yyyy/MM/dd') as ChequeOrTransactionDate_SqlValue, 
		a.cheque_or_trans_id, a.remark		
	from tbl_lhs_advance a
	where a.lhs_advance2lhs_head = @nEntityRowId;	
	
	select 
		a.row_id, a.linked_dt, a.seq_no, a.eta, a.eta_hours_mins, a.lhs_route2lhs_head, 
		a.lhs_route_add2branch as RouteAddressBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_route_add2branch) as RouteAddressBranch_Text,
		a.lhs_via_br_2branches as RouteViaBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_via_br_2branches) as RouteViaBranch_Text,
		a.lhs_route_status2app_list_elm as RouteStatus_Code, (select name from tbl_app_list_elm where row_id = a.lhs_route_status2app_list_elm) as RouteStatus_Text,
		a.parked_datetime, a.dispatched_datetime, a.actual_distance_traveled, a.distance, a.isfinalbr 
	from tbl_lhs_route_seq a
	where a.lhs_route2lhs_head = @nEntityRowId;		

	exit_proc:
end;

 go
create procedure lgt_sp_postSaveGdmEntity(
   @nGdmHeadRowId int,
   @lIsNewGdmEntry bit,   
   @nLoginBranchRowId int,  
	@sFinancialYear varchar(4),   
   @sAddedGcRowIds varchar(max),  
   @sDeletedGcRowIds varchar(max),  
   @nLhsHeadRowId int,
	@lIsAdminUser bit 
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sGdmSaveFailedMsg varchar(500) = '';
   declare @nGdmHeadExists int = (select count(*) from tbl_gdm_head where row_id = @nGdmHeadRowId);  
   declare @nGcCounts int = 0, @nGcIndex int = 0, @nDeletedGcStatusRowId int = 0, @nGcBeingProcessRowId int = 0;  
   declare @nGcCurrentBranchRowId int = 0, @nGcCreatedBranchRowId int = 0, @sNewGdmId varchar(20) = '';
   declare @nNewLhsDetRowId int = 0;
   
   /* Multi tab sceanrio 6 GDM and be edited even if link to lhs or any later stages */
	declare @nGdmStatusRowId int = (select gdm_status2app_elm from tbl_gdm_head where row_id = @nGdmHeadRowId);
	
	/* Get all possible statuses for LR and GDM to be changed/used for add and delete from GDM */  
	declare @nGdmLoadingRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING');	
	declare @nLinkToGdmRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM');
	declare @nBookingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
   declare @nCrossingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');
   
   declare @nGdmLinktoLhsRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LINK_TO_LHS');

   /* For unit testing from SQL window */  
   declare @nAddedGcUpdated int = 0, @nDeletedGcUpdated int = 0;   
   set @nGdmStatusRowId = isnull(@nGdmStatusRowId,-2);
   
   declare @aGcRowIds table (  
      gc_row_id int primary key,  
      gc_index int  
   );      
   
   if (@nGdmHeadExists < 1) begin
      set @sCustomErrMsg = replace('Gdm entity with row id ''{0}'' does not exists','{0}',cast(@nGdmHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   

   if (@nGdmStatusRowId <> @nGdmLoadingRowId) begin
      set @sCustomErrMsg = 'Inconsistent Gdm status, entry cannot be edited/saved as it is not in Loading status';
      goto Custom_Error_Exit;
   end;      
   
   /* Process added GC nos for status update to link to gdm */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;
   
   while (@nGcIndex <= @nGcCounts) begin
		if (@lIsAdminUser > 0)                -- Pradeep 14-04-2025 tactical solution fix for 
			set @sGdmSaveFailedMsg = '';       -- re-dispatch GC via different GDM from Same branch
		else 
			select @sGdmSaveFailedMsg = 
				concat('Gdm save failed, cannot add GC entry ''', coreqry.lr_id, ''' also getting dispatched via Gdm Id ''', coreqry.gdm_id, ''' created by logged in branch')   	  
			from (
			select distinct top 1 
				a.lr_id, c.gdm_id
			from tbl_lr_head a, tbl_gdm_details b, tbl_gdm_head c
			where b.lr_dispatched2lr_head = a.row_id
			and   b.gdm_det2gdm_head = c.row_id
			and   b.lr_dispatched2lr_head = a.row_id 	   
			and   c.gdm_from_br2branch = @nLoginBranchRowId
			and   c.row_id <> @nGdmHeadRowId
			and   a.row_id = (select gc_row_id from @aGcRowIds where gc_index = @nGcIndex)
			) coreqry;
		
		set @sGdmSaveFailedMsg = isnull(@sGdmSaveFailedMsg,'');
		if (len(@sGdmSaveFailedMsg) > 0) break; 
		
      update tbl_lr_head 
      set lr_ops_status2app_elm = @nLinkToGdmRowId
      where row_id = (select gc_row_id from @aGcRowIds where gc_index = @nGcIndex)      
      and lr_ops_status2app_elm <> @nLinkToGdmRowId;
      
      set @nAddedGcUpdated = @nAddedGcUpdated + @@rowcount;      
      set @nGcIndex = @nGcIndex + 1;
   end;
   
   /* Ig Via multi tab user add same GC added to other GDM or two differ user already added GC to other GDM */
	if (len(@sGdmSaveFailedMsg) > 0) begin
		set @sCustomErrMsg = @sGdmSaveFailedMsg;
		goto Custom_Error_Exit;
	end;
   
   /* empty temp table for getting deleted row ids */
   delete from @aGcRowIds;
   
   /* Process deleted GC nos for status reset to booking or crossing */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;
   
   while (@nGcIndex <= @nGcCounts) begin
      set @nGcBeingProcessRowId = (select gc_row_id from @aGcRowIds where gc_index = @nGcIndex);
      select @nGcCurrentBranchRowId = lr_current_br2site, @nGcCreatedBranchRowId = lr_created_at2branch from tbl_lr_head where row_id = @nGcBeingProcessRowId;
      
      --print 'Branch row ids = ' + cast(@nGcBeingProcessRowId as varchar) + ' , ' + cast(@nGcCurrentBranchRowId as varchar) + ' , ' + cast(@nGcCreatedBranchRowId as varchar);
      
      set @nDeletedGcStatusRowId = (
         select case 
            when (@nGcCurrentBranchRowId = @nGcCreatedBranchRowId) then @nBookingRowId
            else @nCrossingRowId
         end);
         
      --print 'Status row id = ' + cast(@nDeletedGcStatusRowId as varchar);         
      
      update tbl_lr_head 
      set lr_ops_status2app_elm = @nDeletedGcStatusRowId
      where row_id = @nGcBeingProcessRowId;                  

      set @nDeletedGcUpdated = @nDeletedGcUpdated + @@rowcount;
      set @nGcIndex = @nGcIndex + 1;
   end;
   
   if ( (@nLhsHeadRowId > 0) and (@lIsNewGdmEntry > 0) ) begin
		if not exists (select 1 from tbl_lhs_head where row_id = @nLhsHeadRowId) begin
			set @sCustomErrMsg = replace('Lhs entity with row id ''{0}'' does not exists','{0}',cast(@nLhsHeadRowId as varchar));	
			goto Custom_Error_Exit;   
		end;   
		
		set @nNewLhsDetRowId = next value for seq_lhs_det;				
		insert into tbl_lhs_det
			(row_id, linked_dt, lhs_det2lhs_head, lhs_linking_br2branch, lhs_linked_usr2user, lhs_gdm2gdm_head, gdm_eta)
		select 
			@nNewLhsDetRowId, getdate(), @nLhsHeadRowId, @nLoginBranchRowId, gdm_create2user, @nGdmHeadRowId, reporting_date
		from tbl_gdm_head
		where row_id = @nGdmHeadRowId;
		
		update tbl_lhs_head 
		set lhs_weight = (
			select sum(gdm_head.gdm_weight)
			from tbl_lhs_det lhs_det, tbl_gdm_head gdm_head
			where lhs_det.lhs_gdm2gdm_head = gdm_head.row_id
			and   lhs_det.lhs_det2lhs_head = @nLhsHeadRowId
			group by lhs_det.lhs_det2lhs_head
		)
		where row_id = @nLhsHeadRowId;
		
		update tbl_gdm_head set gdm_status2app_elm = @nGdmLinktoLhsRowId where row_id = @nGdmHeadRowId;
	end;
	
	if (@lIsNewGdmEntry > 0) begin
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;
		update tbl_gdm_head set gdm_id = @sNewGdmId where row_id = @nGdmHeadRowId;
		exec lgt_sp_updateVehicleStatus @sContext = 'GDM', @nGdmRowId = @nGdmHeadRowId, @nLhsRowId = -1;
	end;		
   
   goto Normal_Exit;

   --print 'Updated GC counts - Added, Updated = ' + cast(@nAddedGcUpdated as varchar) + ' , ' + cast(@nDeletedGcUpdated as varchar);

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

 go



--   lgt_sp_postSaveVehicleTatEntity

CREATE Proc [dbo].[lgt_sp_postSaveVehicleTatEntity](
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS    
BEGIN    
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewLhsNo VARCHAR(20) = '';   

select row_id from tbl_vehicle_tat where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END; 


 go


CREATE Procedure [dbo].[lgt_sp_getNewLhsEntryRouteData](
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



CREATE Procedure [dbo].[lgt_sp_SelectCity_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)              
 -- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @city_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, city_name as Text  from TBL_CITY      
  where       
     city_name like @sUserSearchText        
  order by city_name      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   
 go
       
CREATE Procedure [dbo].[lgt_sp_extended_postSaveLhsEntity] (                      
             
  @nLhsHeadRowId int ,--=268699487,                      
 @lIsNewLhsEntry bit,--=0,                         
 @nLoginBranchRowId int ,--=268436457,                        
 @sFinancialYear varchar(4),--='2024' ,                         
 @sLhsJsonEntity varchar(max)                     
 )                  
as                      
begin                       
  declare @sCustomErrMsg varchar(500) = ''                       
  declare @chlnrowid as int, @chaln_id as varchar(20)                      
                         
  set @chaln_id = cast(json_value(@sLhsJsonEntity,'$.lhsCharges.Challanid')                     
  as int) ;                    
                       
                      
  declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10)  ,@siteid float,@vch_remarks varchar(450);                                    
  set @siteid =1                         
   --start for challen_head,challan_details,challan_documents                         
                        
  declare @chlndate as datetime, @total_amount float   , @colldelamt float                     
   ,@chal_createdby2branch int ,@chal_createdfor2bus_acc int, @chal_createdfor2bus_dept int,                       
   @chal_createdby2user int ,                      
   @chal_for2bus_cust int, @vehicle_no  varchar(200),@lhsno varchar(20), @frombr varchar(250), @tobranch varchar(250)                      
                      
  select @lhsno = Lhs_no, @chlndate = create_dt,@chal_createdby2branch = lhs_org_br2branch,                      
    @chal_createdfor2bus_acc = lhs_created2bus_acc                      
    ,@chal_createdfor2bus_dept = lhs_created2bus_dept , @chal_createdby2user = lhs_create2user,                      
    @vehicle_no = VEh_NO,@chal_for2bus_cust = lhs_veh_vendor2bus_cust                      
   from tbl_lhs_head WITH (NOLOCK) where row_id= @nLhsHeadRowId                      
                    
                      
   declare  @voucherdetail2ledgers as int=0,@Vendorledger as int=0                      
   select @Vendorledger = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                      
        where row_id =  @chal_for2bus_cust ),0)                      
                         
   if @Vendorledger =0                      
   begin                      
  set @sCustomErrMsg = replace('Lhs Vendor not linked with the Ledger , save process aborted','{0}',                      
  @lhsno);                      
   goto Custom_Error_Exit;                      
   end                      
                      
   declare @lhscharges as table (rowseq int  , amount float, lhs_Charge_headrowid int,ledgerrowid int)                      
   delete from @lhscharges                      
  insert into @lhscharges select  ROW_NUMBER() OVER (ORDER BY l.row_id) as rowseq ,                      
         amount,lhs_chrg_hd2chrg_hd ,isnull( c.chrg_expenses2ledger ,0)                      
   from TBL_LHS_CHARGES l with (nolock) , tbl_chrg_head c with (nolock)                       
   where c.row_id = l.lhs_chrg_hd2chrg_hd and lhs_chrg_hd2chrg_hd                      
   NOT IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code IN ('@ADV','@BAL')) AND                      
   lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                       
   in (select row_id from tbl_App_list_elm  with (nolock) where elm_ref ='LHS_BOOKING')                                     
    declare @ledgerDebitamt as table (voucherdetail2ledgers int, debitamt   float,debseq  int  )                      
      insert into @ledgerDebitamt select ledgerrowid,sum(amount) as amount ,                      
      ROW_NUMBER() OVER (ORDER BY ledgerrowid) as rowseq from @lhscharges  group by ledgerrowid       
                      
  declare @ledgerNotlinkToChargehead as varchar(50)='ALLLINKED'                      
  set @ledgerNotlinkToChargehead = isnull((select top 1 c.title                       
    from @lhscharges l, tbl_chrg_head c  where l.ledgerrowid =0                       
    and c.row_id = lhs_Charge_headrowid),'ALLLINKED')                      
                      
   if @ledgerNotlinkToChargehead <>'ALLLINKED'                      
    begin                      
   set @sCustomErrMsg = replace('ChargeHead' +@ledgerNotlinkToChargehead + ' not linked with the Ledger                      
   , save process aborted','{0}', @lhsno);                      
    goto Custom_Error_Exit;                      
    end                      
                      
  select @frombr = (select branch_name  from tbl_Branch b with (nolock) where exists                      
    (select  lhs_org_br2branch from tbl_lhs_head l with (nolock)                      
     where l.row_id = @nLhsHeadRowId and b.row_id =  l.lhs_org_br2branch))                      
                      
  select @tobranch = (select branch_name  from tbl_Branch b with (nolock)  where exists                       
    (select  lhs_final_br2branch from tbl_lhs_head l with (nolock)                       
     where l.row_id = @nLhsHeadRowId and b.row_id =  l.lhs_final_br2branch))                      
                      
  declare @totalchrgcount as int =0 , @startnumber as int =1                       
  declare @bpProc_rowid as int              
  set @bpProc_rowid =  dbo.rwf_fn_getAppListElmRowId ('LHS_BUSINESS_PROCESS','LHS_BOOKING')              
                
                        
  select @total_amount = sum(isnull(amount,0)),@totalchrgcount = count(*) from TBL_LHS_CHARGES WITH (NOLOCK)                       
     where lhs_chrg_hd2chrg_hd  NOT IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code                        
     IN ('@ADV','@BAL')) AND lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)                      
                      
                      
                         
Declare @Debit_RowID int,@Credit_RowID int                      
declare  @NEWREFERENCE as int=268435682, @againstREFERENCE as int =268435683                    
set @Debit_RowID=268435687; set @Credit_RowID=268435634;                     
         
         
 if @lIsNewLhsEntry =1             
         
        
 begin                     
                      
  --Challen head challen_id generate Start                      
  exec lgt_sp_GetChallenHeadNumber @nLoginBranchRowId    , @chaln_id output                      
                       
   select @chlnrowid =  offset from tbl_rowids  with (updlock) where tbl_id = 122                                                                                                                 
   update tbl_rowids  set offset = offset +1  where tbl_id = 122                                                             
   select @chlnrowid = POWER(2,28)*@siteid + isnull(@chlnrowid,1)                        
                            
  insert  into tbl_challen_head (row_id, challen_id, create_dt, total_amount, chal_note                       
    ,chal_createdby2branch ,chal_createdfor2bus_acc, chal_createdfor2bus_dept, chal_createdby2user                      
    ,chal_type2app_elm , chal_for2bus_cust ,chal_doc_type2app_elm ,chal_sale_sub_type,                        
    inv_tot_amt ,vehicle_no, inv_type2app_elm,  is_edit,  _f_row_id,_f_obj_id)                      
                      
   VALUES  ( @chlnrowid,@chaln_id, @chlndate ,@total_amount , 'LHS_Challan'                      
    ,@chal_createdby2branch  ,@chal_createdfor2bus_acc  , @chal_createdfor2bus_dept  ,                       
  @chal_createdby2user ,268435627, @chal_for2bus_cust  ,268435627, 'PR',@total_amount,@vehicle_no,268435647,                      
   0,@nLhsHeadRowId,  46 )                      
                  
    declare @ChallenDOCUMENTS_RowId int                              
    --SELECT @ChallenDOCUMENTS_RowId=NEXT VALUE FOR seq_CHALLEN_DOCUMENTS;                        
      select @ChallenDOCUMENTS_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 124                                                                                            
   update tbl_rowids  set offset = offset +1  where tbl_id = 124                                                             
   select @ChallenDOCUMENTS_RowId = POWER(2,28)*@siteid + isnull(@ChallenDOCUMENTS_RowId,1)                        
                            
   insert  into TBL_CHALLEN_DOCUMENTS (row_id, document_id, document_fld, chal_docs2chal_head ,_f_row_id ,_f_obj_id )                      
    values(@ChallenDOCUMENTS_RowId,@lhsno,@nLhsHeadRowId,@chlnrowid,@nLhsHeadRowId,46)                      
                       
 while @startnumber <= @totalchrgcount                      
 begin                      
     declare @chrgamt float , @chrg_head_Rowid int                      
     select @chrgamt =isnull( amount,0),@chrg_head_Rowid = lhs_Charge_headrowid from @lhscharges where                       
     rowseq = @startnumber                      
     declare @ChallenDetail_RowId int   =0                           
     --SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_details;                        
                       
     select @ChallenDetail_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 123                                                                                                                 
     update tbl_rowids  set offset = offset +1  where tbl_id = 123                                                             
     select @ChallenDetail_RowId = POWER(2,28)*@siteid + isnull(@ChallenDetail_RowId,1)                        
                    
    insert  into TBL_CHALLEN_DETAILS (                      
   row_id, charges_amount,  chal_charges2charg_head, chal_for2chal_head,                      
   chal_chrg_bp2app_elm ,document_id, createdate)                      
   values (@ChallenDetail_RowId ,@chrgamt  ,@chrg_head_Rowid,@chlnrowid,268435635,@nLhsHeadRowId,getdate())                      
                        
     set @startnumber = @startnumber +1              
   end              
                  
                         
  --end for challen_head,challan_details,challan_documents                       
                       
  --update gdm ,lhscharges                      
  update tbl_gdm_head set gdm_status2app_elm =268435489 ,gdm_state2app_elm=268435486 where                       
    exists (select lhs_gdm2gdm_head from TBL_LHS_DET  with (nolock) where lhs_det2lhs_head =@nLhsHeadRowId                       
    and tbl_gdm_head.row_id = lhs_gdm2gdm_head )                      
                          
   update TBL_LHS_CHARGES set lhs_chrg2challan_head = @chlnrowid                       
  where lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
   in (@bpProc_rowid)                      
   --end update gdm ,lhscharges                        
   end----   if @lIsNewLhsEntry =1                    
 else              
   begin               
     set  @chlnrowid = (select top 1 lhs_chrg2challan_head from TBL_LHS_CHARGES where              
   lhs_chrg_det2lhs_head= @nLhsHeadRowId   and lhs_chrg_bp2app_elm    in (@bpProc_rowid)              
   group by lhs_chrg2challan_head)              
               
   if isnull( @chlnrowid,0) =0 begin --arc_05_08_2024        
   set  @chlnrowid = (select top 1 row_id from tbl_challen_head where _f_row_id= @nLhsHeadRowId   and _f_obj_id =46  )          
   end         
   update tbl_challen_head set total_amount = @total_amount where row_id = @chlnrowid              
            update TBL_LHS_CHARGES set lhs_chrg2challan_head = @chlnrowid          
     where lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)         
        
   end              
                    
                    
 -- ---start Purchase posting---     
   set @startnumber =1                         
   declare  @vmaster_row_id  as [int] =0,@vmaster2vouchertype as int =0                      
   ,@vch_doc_type2app_elm as int=0 ,@finYearID as int   =0  ,@reference_row_id int                          
                        
                        
   select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'LHS'    AND                         
  list_elm2app_list IN (SELECT ROW_ID FROM TBL_APP_LIST  with (nolock)  WHERE LIST_REF ='CHALLAN_DOC_TYPE')                      
                      
   select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'                        
                        
   select  top 1 @finYearID=row_id from TBL_FIN_YEAR with(nolock) where (YEAR(year1))= YEAR(@chlndate)-1                       
   and (YEAR(year2))= YEAR(@chlndate)                       
                         
               
    declare @gdmIds varchar(max)                                
     select   @gdmIds=COALESCE(@gdmIds + ', ', '')          
     + gdm_id  from tbl_lhs_head lhs , TBL_GDM_head hd  , tbl_lhs_det ld           
     where lhs.row_id = @nLhsHeadRowId and lhs.row_id = ld.lhs_det2lhs_head           
     and ld.lhs_gdm2gdm_head =hd.row_id                       
                        
   set @vch_remarks=' LHS NO.- ' + @lhsno +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +@frombr +'   TO  '+ @tobranch    + ' GDM NO: '+ @gdmIds          
           
   --set @vch_remarks=' LHS NO.- ' + @lhsno +' VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +@frombr +'   TO  '+ @tobranch                                    
                       
   set @vmaster_row_id =0                      
   select top 1 @vmaster_row_id=row_id from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0 --Purchase                      
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin                            
    delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0                            
    delete from tbl_vmaster where row_id =@vmaster_row_id        and row_id >0              
  end                      
                      
      set @vmaster_row_id =0                      
   select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
   declare @series_id as varchar(50)                      
   Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
                                 
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
         values                      
      (@vmaster_row_id,@chlndate ,@vch_remarks,getdate(),@lhsno,@vmaster2vouchertype,                      
      @chal_createdby2branch   , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc,                       
      @chal_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nLhsHeadRowId,46 )                      
                      
      declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
  ---credit to vendor ledger                      
                           
                     
  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@total_amount,@vmaster_row_id,@Vendorledger,@Credit_RowID,'Credit')                                    
                         
  select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
  ref_type2app_elm,amt_type2app_elm)                                                    
     values (@reference_row_id,@lhsno,@total_amount,@chlndate, @vdetails_row_id,@chal_createdby2branch,@NEWREFERENCE,@Credit_RowID)                                               
                        
                    
                           
   --loop for debit charges head wise                            
   declare @totaldebitrecords as int =isnull( (select count(*) from @ledgerDebitamt),0)                      
                         
  while @startnumber <= @totaldebitrecords--charge head wise debit                      
  begin                      
       set @vdetails_row_id =0                      
                           
                             
        select @total_amount =  isnull( debitamt,0), @voucherdetail2ledgers =                      
       isnull( voucherdetail2ledgers,0)  from @ledgerDebitamt where debseq = @startnumber                       
                          
    if @total_amount <>0                       
     begin                        
        select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
        update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
        select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                                    
    values (@vdetails_row_id,@total_amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'DEBIT')                        
                      
     end                      
                      
       set @startnumber =@startnumber +1                      
   end--reference insert pending                      
 --end purchase posting                      
                      
                      
                      
 --start advance posting                      
  select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Payment'                                    
  set @vmaster_row_id =0                      
  select top 1 @vmaster_row_id=  row_id from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46         
   and vmaster2vouchertype =@vmaster2vouchertype    and row_id >0                  
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin  ----need to check for multiple advances                         
    delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (select row_id                     
    from TBL_VMASTER with(nolock) where _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0  )                    
  delete from tbl_vmaster where   _f_row_id=@nLhsHeadRowId and _f_obj_id=46                          
    and vmaster2vouchertype =@vmaster2vouchertype   and row_id >0                 
  end                       
                   
                     
  select @colldelamt = isnull(sum(isnull(amount,0)),0)  from TBL_LHS_CHARGES WITH (NOLOCK)                       
     where lhs_chrg_hd2chrg_hd    IN (SELECT ROW_ID FROM TBL_CHRG_HEAD with (nolock)  WHERE chrg_code                        
     IN ('@DED','@DEC')) AND lhs_chrg_det2lhs_head= @nLhsHeadRowId and lhs_chrg_bp2app_elm                      
    in (@bpProc_rowid)             
            
             
 DECLARE @Payrowid as int =  dbo.rwf_fn_getAppListElmRowId  ('BILL_RECEIPT_TYPES' ,'CASH')                
 declare @rcpttype as int = dbo.rwf_fn_getAppListElmRowId ('BILL_TYPE','RECEIPT')              
            
   declare @advanceamt as table ([lhs_advance2lhs_head] int,[amount] float                      
     ,[pay_mode2app_list_elm] int  ,[pay_date] datetime ,[payable_at2branch] int                      
     ,[cheque_or_trans_id] varchar(200) ,[cheque_or_trans_date] datetime                       
     ,[bank_name2ledger] int  ,[remark] varchar(250),rowseq   int)                      
                              
   insert into @advanceamt            
                         
  select[lhs_advance2lhs_head] ,      
    --CASE WHEN @Payrowid = [pay_mode2app_list_elm] THEN                
  --[amount] +@colldelamt ELSE [amount] END AS [amount],          
  [amount],          
  [pay_mode2app_list_elm] ,[pay_date]                          
  ,[payable_at2branch] ,[cheque_or_trans_id] ,[cheque_or_trans_date]                          
  ,[bank_name2ledger] ,[remark],ROW_NUMBER() OVER (ORDER BY [lhs_advance2lhs_head]) as rowseq                          
  from [tbl_lhs_advance] WITH (NOLOCK)  where [lhs_advance2lhs_head]= @nLhsHeadRowId                            
                                
                  
             
 declare @totaladvcrecords as int  =isnull( (select count(*) from @advanceamt ) ,0)                 
        declare @rowseq_cash as int           
 set   @rowseq_cash = (select top 1 rowseq from @advanceamt a  where          
    [lhs_advance2lhs_head] = @nLhsHeadRowId  and [pay_mode2app_list_elm] = @Payrowid   )          
          
 update @advanceamt set [amount] =[amount] + @colldelamt where           
    [lhs_advance2lhs_head] in (select   [lhs_advance2lhs_head] from @advanceamt a  where          
    [lhs_advance2lhs_head] = @nLhsHeadRowId  and [pay_mode2app_list_elm] = @Payrowid  )          
     and rowseq=@rowseq_cash        
      
 declare @totalCashrecords as int =                
  isnull((select count(*) from @advanceamt where [pay_mode2app_list_elm] =                
    @Payrowid),0)                
                
    declare @branches2ledgers int,@bankledgers int,@pay_mode2app_list_elm int                      
    declare @advamt   float,@payable_at2branch int,@paymode varchar(20)                      
    declare @pay_date datetime,@cheque_or_trans_id varchar(20) ,@cheque_or_trans_date datetime                      
                      
    set @startnumber = 1                    
                             
                     
   --select  @colldelamt as 'coll' , @totaladvcrecords as 'advc',@paymode as paymode  ,@totalCashrecords                
                  
  if @totalCashrecords =0 and @colldelamt >0                 
  begin                 
   insert into @advanceamt                       
   select @nLhsHeadRowId ,@colldelamt ,@Payrowid ,@chlndate                      
   ,@chal_createdby2branch ,'' ,null                      
   ,null ,null,@totaladvcrecords +1 as rowseq                     
   set @totaladvcrecords    =isnull( (select count(*) from @advanceamt ) ,0)                 
                  
   end                
            
   set @colldelamt =0 ---AS  already added in amount if cash __3_jul_24            
                    
  declare @BILLRECEIPTS_row_id    as [int] =0 ,@BILLRECEIPTStblID int  =131                                                                                                                 
  set @BILLRECEIPTS_row_id =isnull( (select top 1 row_id from TBL_BILL_RECEIPTS with (nolock)               
   where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId),0)              
              
  if @BILLRECEIPTS_row_id >0               
  begin              
   delete from tbl_bill_Challans_Det where bill_chal_det2bill_receipt in               
   (select row_id from TBL_BILL_RECEIPTS where            
   _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId)              
   delete from TBL_BILL_RECEIPTS where row_id in (select row_id from TBL_BILL_RECEIPTS              
   where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId)              
  end              
  set @BILLRECEIPTS_row_id =0              
              
  while @startnumber <= @totaladvcrecords                      
  begin                       
                          
     delete from @tblseries_id                      
     insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
     SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
             
   declare  @vehvenodr as varchar(50)          
             
   select @vehvenodr = isnull((select cust_name from tbl_bus_cust  with(nolock)                        
        where row_id =  @chal_for2bus_cust ),'')           
           
        
    --set @vch_remarks='ADV PAY LHS NO.- ' + @lhsno                     
                        
    select @advamt = isnull(amount,0) ,@payable_at2branch = @chal_createdby2branch ,                      
      @paymode=  (select elm_ref from tbl_app_list_elm with(nolock)                       
      where row_id = [pay_mode2app_list_elm])                       
      ,@bankledgers = [bank_name2ledger],@pay_date = pay_date,@cheque_or_trans_id =                      
      cheque_or_trans_id ,@cheque_or_trans_date =cheque_or_trans_date,                      
      @pay_mode2app_list_elm =[pay_mode2app_list_elm] from @advanceamt                       
      where rowseq =@startnumber                       
         
   set @vch_remarks =''      
    --set @vch_remarks=  'LHS NO.-' + @lhsno +' ADVANCE PAID TO ' + @vehvenodr + ' FOR VEH NO.- ' + @vehicle_no       
  set @vch_remarks=' LHS NO.- ' + @lhsno +'  ADVANCE PAID TO VEH NO.- ' + isnull(@vehicle_no,'') +' , FROM ' +@frombr +'   TO  '+ @tobranch    + ' GDM NO: '+ @gdmIds          
        
       
   --set @vch_remarks='ADV PAY LHS NO.- ' + @lhsno  + ' ' + @paymode-- + ' ' + @bankledgers                     
                    
    set @vmaster_row_id =0                      
   if @advamt+@colldelamt > 0                       
   begin                      
    select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                 
    update tbl_rowids  set offset = offset +1  where tbl_id = 133                                     
    select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                                 
                      
    insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks, rdate ,infavour, chqno ,create_date, chqdate,                      
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id, voucher_no ,                      
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id                      
      )                      
                      
     values                      
      (@vmaster_row_id,@pay_date ,@vch_remarks,null,'',@cheque_or_trans_id,getdate(),@cheque_or_trans_date,                      
      @lhsno,@vmaster2vouchertype,@chal_createdby2branch                      
     , @chal_createdfor2bus_dept,@chal_createdfor2bus_acc, @chal_createdby2user,@finYearID ,                      
      268435647 ,@series_id,0,                        
      @vch_doc_type2app_elm,0,@nLhsHeadRowId,46)                      
                        
      set @vdetails_row_id =0                      
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                        
      set @branches2ledgers =0                      
                      
   if @paymode ='CASH' --credit posting cash                       
     begin                      
    select  @branches2ledgers=branches2ledgers from tbl_branch with (nolock)                      
    where row_id =@payable_at2branch                       
                      
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
     ,vch_amt_type2app_elm,narration)                                    
     values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@branches2ledgers,@Credit_RowID,'credit')                       
   end                      
   else  --credit posting bank                       
  begin                    
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
   ,vch_amt_type2app_elm,narration)                                    
   values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@bankledgers,@Credit_RowID,'credit')                                    
  end                      
                       
   set @vdetails_row_id =0                      
   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
   update tbl_rowids  set offset = offset +1  where tbl_id = 134                              
   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                            
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
   ,vch_amt_type2app_elm,narration)                                    
   values (@vdetails_row_id,@advamt+@colldelamt,@vmaster_row_id,@Vendorledger,@Debit_RowID,'debit')                                    
                            
   select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
   update tbl_rowids  set offset = offset +1  where tbl_id = 136                           
   select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate,ref_vch_no2voucherdetail,ref_branch2branch,          ref_type2app_elm,amt_type2app_elm)                                                    
   values (@reference_row_id,@lhsno,@advamt+@colldelamt,@chlndate,                     
   @vdetails_row_id,@chal_createdby2branch,@againstREFERENCE,@Debit_RowID)                 
                 
   if @paymode ='CASH'               
    begin               
     set @colldelamt =0 --not to post to other types              
    end              
 end                     
                      
                    
                       
   --if @lIsNewLhsEntry =1                    
 begin                    
    --insert advc amt in billreceipts                  
  set @BILLRECEIPTS_row_id =0              
         select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                       
    --   select @BILLRECEIPTS_row_id                    
    --select * from TBL_BILL_RECEIPTS where row_id = @BILLRECEIPTS_row_id                    
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID                                                     
      select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                           
                             
      declare @bill_number varchar(20)                       
      EXEC lgt_sp_GetBillingRecieptNumber @chal_createdby2branch,@bill_number output                         
    --select top 10 * from tbl_bill_receipts                 
                      
    insert into tbl_bill_receipts (                      
    row_id, billdate ,receipt_type, chq_dt, chq_no, chq_bank, bill_number, [status],                      
    receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm, bill_createdfor2bus_acc,                       
    bill_createdfor2bus_dept, bill_createdby2user  ,total_inv_rec_amt, total_inv_est_amt, note,                       
    chq_bank2ledgers ,is_edit ,bill_recfor2branch, _f_row_id, _f_obj_id                      
     )                      
   values                       
    (@BILLRECEIPTS_row_id,@pay_date,'REC',@cheque_or_trans_date,@cheque_or_trans_id,'',@bill_number,0,                      
    @pay_mode2app_list_elm, @chal_for2bus_cust  ,(@rcpttype)                      
    ,@chal_createdfor2bus_acc,@chal_createdfor2bus_dept, @chal_createdby2user,@advamt,@advamt,@paymode,                      
    @bankledgers,0,@chal_createdby2branch,@nLhsHeadRowId,46 )                      
                         
      declare @BILLRECEIPTS_det_row_id    as [int] =0 ,@BILLRECEIPTSdettblID int=126                                                                                                                         
      select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                     
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                     
      select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                           
                          
     insert into tbl_bill_Challans_Det (row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,                      
     balance, tds ,excess_amt ,recd_amt )                      
     values     (@BILLRECEIPTS_det_row_id,@advamt,@BILLRECEIPTS_row_id,@chlnrowid  ,0,0,0,@advamt)                      
               
  end                     
                
   set @startnumber = @startnumber +1                      
  end                       
                  
                  
       
  ---                  
    declare @validmessage as varchar(150)            
   exec [lgt_sp_AccountPostingValidations] @vmaster_row_id,  @validmessage output             
    if len(@validmessage)>1                         
  begin                          
      set @sCustomErrMsg = replace(@validmessage,'{0}',   @lhsno);                          
    goto Custom_Error_Exit;                          
    end                                
  --end advance posting                      
  set @sCustomErrMsg =' LHS Save successfully in Voucher : ' + @series_id                      
                        
   goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
   throw 50001, @sCustomErrMsg, 0;                      
                       
Normal_Exit:                      
                      
 end;       
  