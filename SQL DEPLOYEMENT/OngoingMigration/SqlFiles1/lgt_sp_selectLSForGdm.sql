if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_selectLSForGdm') and type = 'P')
	drop procedure lgt_sp_selectLSForGdm;	
	
go	

create procedure [dbo].lgt_sp_selectLSForGdm (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
	,@sLoginBranch int
	,@vehiclerowid int=null
   
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	
	select 
	ls.row_id as Code,
	ls.ls_no as Text,
	tobr.branch_name as ToBranch
	,isnull(ls.ls_remarks,'')as Remaek
	
	from TBL_LOADINGSHEET_HEAD ls
	inner join tbl_branch tobr on tobr.row_id=ls.ls_tobranch2branch
	where 
	--ls.ls_frmbr2branch=@sLoginBranch and
 ls.ls_vehicleno2vehicle=@vehiclerowid
and ls.ls_tobranch2branch=@sLoginBranch
and isnull(ls.is_gdm_create,0) <>1

	order by ls.row_id desc
	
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