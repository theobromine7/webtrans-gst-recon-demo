
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_selectTripForTripExpense') and type = 'P')
	drop procedure lgt_sp_selectTripForTripExpense;	
	
go	

create procedure [dbo].[lgt_sp_selectTripForTripExpense] (
	 @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0  
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.tripid as Text
	from TBL_TRIP_HEAD a--, tbl_app_list_elm b
	where   a.tripid like @sUserSearchText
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