
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_selectLhsForTripExpense') and type = 'P')
	drop procedure lgt_sp_selectLhsForTripExpense;	
	
go	

create procedure [dbo].[lgt_sp_selectLhsForTripExpense] (
	 @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0 
	,@rtoNo VARCHAR(2000) = ''
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select --top (@nTopRows)
		a.row_id as Code, a.lhs_no as Text
	from TBL_LHS_HEAD a--, tbl_app_list_elm b 
	,TBL_VEHICLE_MASTER vm  
	where   a.lhs_no like @sUserSearchText
	and a.veh_no2vehicle_master=vm.row_id
			and vm.rto_no=@rtoNo
	order by a.row_id;
	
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