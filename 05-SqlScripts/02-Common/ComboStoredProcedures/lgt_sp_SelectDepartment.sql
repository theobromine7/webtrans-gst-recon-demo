if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectDepartment') and type = 'P')
begin
   drop procedure lgt_sp_SelectDepartment;
end

go

Create procedure [dbo].lgt_sp_SelectDepartment (                          
 @nTopRows int,                          
 @sUserSearchText varchar(30),                          
 @sUmbrellaSearchText varchar(30),                          
 @sExcludeRowIds varchar(2000) ,  
-- @BrRowid varchar(20),  
 @sLoginBranchRowId int   =0                   
)                          
as                              
begin try          
                       
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                          
      declare @vehicle_status2app_elm int;          
 select top (@nTopRows)                          
  row_id as Code, name as Text  from TBL_BUS_DEPT             
  where               
     name like @sUserSearchText   
  --and  row_id = @BrRowid  
  
  order by name              
goto Normal_Exit;                          
                          
Custom_Error_Exit:                          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                          
                          
Normal_Exit:                          
                          
end try                              
begin catch                               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                          
end catch;     




