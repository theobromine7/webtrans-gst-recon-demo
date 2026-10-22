-- lgt_sp_SelectVehicleType 100,'%','%%','',268436333
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectVehicleType' and type = 'P')
begin
   drop procedure lgt_sp_SelectVehicleType;
end

go
CREATE procedure lgt_sp_SelectVehicleType (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000)                 
 ,@sLoginBranchRowId int   =0               
)                      
as                          
begin try      
                   
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @vehicle_status2app_elm int;      
 select top (@nTopRows)                      
  row_id as Code, type_id as Text  from TBL_VEHICLE_TYPE         
  where           
     type_id like @sUserSearchText            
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