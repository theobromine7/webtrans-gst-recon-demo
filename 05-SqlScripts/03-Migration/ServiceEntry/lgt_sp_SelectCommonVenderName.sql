  
create or alter procedure [dbo].[lgt_sp_SelectCommonVenderName]  (  
 @nTopRows int,  
 @sUserSearchText varchar(30)=null,  
 @sUmbrellaSearchText varchar(30)=null,  
 @sExcludeRowIds varchar(2000)=null  
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
  
 
 declare @nActiveStatusRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @nVehicleAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','OTHER_VENDOR');
	
	select top (@nTopRows)  
	cast(a.row_id as varchar) as Code, a.cust_name as Text
	from tbl_bus_cust a
	where a.bc_type2app_elm = @nVehicleAgentRowId
	and a.bc_status2app_elm = @nActiveStatusRowId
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
  