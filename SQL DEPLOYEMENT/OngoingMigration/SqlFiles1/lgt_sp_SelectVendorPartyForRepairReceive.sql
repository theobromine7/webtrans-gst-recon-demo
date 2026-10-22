
/*
exec lgt_sp_SelectVendorPartyForRepairReceive @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/

-- lgt_sp_SelectVendorPartyForRepairReceive  200,'%%' ,'%%' ,'' 
 --select * from TBL_APP_LIST_ELM where row_id in (268435669,268435514)

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectVendorPartyForRepairReceive') and type = 'P')
begin
   drop procedure lgt_sp_SelectVendorPartyForRepairReceive;
end
go

create procedure lgt_sp_SelectVendorPartyForRepairReceive(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
	
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code,
		a.cust_name as Text,
		c.name as Account,
		d.address2state as StateId ,              
		e.state_name as StateName           
	from tbl_bus_cust a
	join tbl_app_list_elm b on a.bc_type2app_elm = b.row_id
	join tbl_bus_acc c on a.cust_belongs2bus_ac = c.row_id
	left join tbl_address d on a.bc2primary_addr = d.row_id            
	left join tbl_state e on d.address2state = e.row_id                 
	where (b.elm_ref = 'OTHER_VENDOR' or b.elm_ref = 'VEHICLE_AGENT')
	  and a.cust_name like @sUserSearchText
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

