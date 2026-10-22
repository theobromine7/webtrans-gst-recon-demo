if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_poc_combo_sp_2') and type = 'P')
	drop procedure lgt_sp_poc_combo_sp_2;	
	
go	

create procedure [dbo].[lgt_sp_poc_combo_sp_2] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)	
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nActiveRowId int = (
		select a.row_id
		from tbl_app_list_elm a, tbl_app_list b
		where a.list_elm2app_list = b.row_id
		and   b.list_ref = 'OBJECT_STATUS'
		and   a.elm_ref ='ACTIVE'
	);

	select 
		top (@nTopRows)
	a.row_id as Code, a.cust_name as Text, d.elm_ref as CustType, b.row_id AddressCode, b.address as AddressText                                   
	from tbl_bus_cust a, jwf_vw_address b, tbl_app_list_elm c,  tbl_app_list_elm d                                  
	where a.bc2primary_addr = b.row_id                                  
	and   a.bc_status2app_elm = c.row_id                                  
	and   a.bc_type2app_elm = d.row_id
	and   c.row_id = @nActiveRowId                                  
	and   a.cust_name like @sUserSearchText                                  
	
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

exec lgt_sp_poc_combo_sp_2 @nTopRows = 200, @sUserSearchText = 'CO%';
