if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonSupervisor') and type = 'P')
	drop procedure lgt_sp_SelectCommonSupervisor;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonSupervisor] (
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

/*
exec lgt_sp_SelectCommonSupervisor @nTopRows = 400, @sLoginBranchRowId = '', @sUserSearchText = '%pa%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/