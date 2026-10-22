  
                  
  if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectDepartmentForUser') and type = 'P')
	drop procedure lgt_sp_SelectDepartmentForUser;

go	                   
 

CREATE PROCEDURE [dbo].[lgt_sp_SelectDepartmentForUser]      
  @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int = 0
AS      
                 
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
    
 select top (@nTopRows)                
  row_id as Code, name as Text  from TBL_BUS_DEPT     
  where    
     name like @sUserSearchText      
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
      
      