if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonContact') and type = 'P')
	drop procedure lgt_sp_SelectCommonContact;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonContact] (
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

/*
exec lgt_sp_SelectCommonContact @nTopRows = 400, @sLoginBranchRowId = '', @sUserSearchText = '%pa%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/