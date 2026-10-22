-- lgt_sp_SelectVehicleTypeReport 100,'%','%%','',268436333
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectVehicleTypeReport' and type = 'P')
begin
   drop procedure lgt_sp_SelectVehicleTypeReport;
end

go
create procedure [dbo].lgt_sp_SelectVehicleTypeReport (                      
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
  row_id as Code, rto_no as Text    from TBL_VEHICLE_MASTER         
  where           
     rto_no like @sUserSearchText            
  order by rto_no          
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch; 