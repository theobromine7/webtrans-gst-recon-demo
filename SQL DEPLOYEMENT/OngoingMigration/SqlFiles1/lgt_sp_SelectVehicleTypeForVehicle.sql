  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectVehicleTypeForVehicle' and type = 'P')
begin
   drop procedure lgt_sp_SelectVehicleTypeForVehicle;
end

go
-- lgt_sp_SelectVehicleTypeForVehicle 200,'%','%%',''
create procedure [dbo].lgt_sp_SelectVehicleTypeForVehicle (                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30) ,  
 @sExcludeRowIds varchar(2000)    
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
         
 select top (@nTopRows)                    
   row_id as Code, type_id as Text  from TBL_VEHICLE_type         
  where         
     type_id like @sUserSearchText   and vehicle_status2app_elm=268435547      
  order by type_id        
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;     
-------------------------------------------------------------------------------------  