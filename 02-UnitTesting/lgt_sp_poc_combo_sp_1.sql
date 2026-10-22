if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_poc_combo_sp_1') and type = 'P')
	drop procedure lgt_sp_poc_combo_sp_1;	
	
go	

create procedure [dbo].[lgt_sp_poc_combo_sp_1] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select 
		top (@nTopRows)
		a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
	from tbl_branch a, tbl_app_list_elm b
	where a.branch_name like @sUserSearchText
	and   a.branch_type2app_elm = b.row_id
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

exec lgt_sp_poc_combo_sp_1 @nTopRows = 100, @sUserSearchText = 'KO%';
