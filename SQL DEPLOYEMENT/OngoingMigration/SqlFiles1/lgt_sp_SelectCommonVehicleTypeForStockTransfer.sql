if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonVehicleTypeForStockTransfer') and type = 'P')
	drop procedure lgt_sp_SelectCommonVehicleTypeForStockTransfer;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonVehicleTypeForStockTransfer] (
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

/*
exec lgt_sp_SelectCommonVehicleTypeForStockTransfer @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/