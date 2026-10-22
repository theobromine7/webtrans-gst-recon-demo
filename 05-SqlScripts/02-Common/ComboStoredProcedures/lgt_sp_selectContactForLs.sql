if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_selectContactForLs') and type = 'P')
	drop procedure lgt_sp_selectContactForLs;	
	
go	

create procedure [dbo].lgt_sp_selectContactForLs (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
	--,@sLoginBranch int
   
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	
	select 
	c.salutation + c.fname as Text 
	,c.row_id as Code 

	
	from TBL_CONTACT c
	where  c.salutation + c.fname like @sUserSearchText
	order by c.row_id desc
	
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
exec lgt_sp_SelectCommonOtherVendor @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/