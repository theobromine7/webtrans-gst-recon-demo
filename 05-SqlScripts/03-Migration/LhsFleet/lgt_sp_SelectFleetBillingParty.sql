if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectFleetBillingParty') and type = 'P')
	drop procedure lgt_sp_SelectFleetBillingParty;	
	
go	

create procedure [dbo].[lgt_sp_SelectFleetBillingParty] (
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

/*
exec lgt_sp_SelectFleetBillingParty @nTopRows = 100, @sUserSearchText = 'KO%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/