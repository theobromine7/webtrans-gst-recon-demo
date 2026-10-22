--exec lgt_sp_SelectVendorForVehicle                 
-- @nTopRows =200,                  
-- @sUserSearchText='%b%',                  
-- @sUmbrellaSearchText='%b%', 
-- @sExcludeRowIds = ''
-------------------------------------------------------------------------

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectVendorForVehicle') and type = 'P')
begin
   drop procedure lgt_sp_SelectVendorForVehicle;
end

go
--Vehicle Vendor
create procedure [dbo].lgt_sp_SelectVendorForVehicle (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30) ,
 @sExcludeRowIds varchar(2000)  
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  

 select top (@nTopRows)                  
   row_id as Code, cust_name as Text  from TBL_BUS_CUST       
  where       
     cust_name like @sUserSearchText  and bc_type2app_elm=( select row_id from TBL_APP_LIST_ELM where [name] = 'Vehicle Agent'  )
  order by cust_name                     
goto Normal_Exit;
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   

