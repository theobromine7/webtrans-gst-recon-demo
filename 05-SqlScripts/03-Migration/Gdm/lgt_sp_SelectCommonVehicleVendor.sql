if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonVehicleVendor') and type = 'P')
	drop procedure lgt_sp_SelectCommonVehicleVendor;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonVehicleVendor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, c.name as Account, isnull(a.is_gst_applicable,0) as IsGstApplicable,
		
		--isnull(a.tds2tds_mastr,0) as TdsPercentage
				isnull((select taxrate from tbl_tds_master tds where tds.row_id=a.tds2tds_mastr ),0) as TdsPercentage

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

/*
exec lgt_sp_SelectCommonVehicleVendor @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/