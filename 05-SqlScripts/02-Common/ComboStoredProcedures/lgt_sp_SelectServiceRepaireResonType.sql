
  
    
  -- lgt_sp_SelectSubType 500,'%','%%',''  
CREATE or alter procedure lgt_sp_SelectServiceRepaireResonType      
(                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000),    
 @sLoginBranchRowId int =null ,  
 @nJobTypeRowId INT=null  
)                      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
          
 select top (@nTopRows)                      
   
   a.row_id as Code, a.reason_name as Text    
 from TBL_SERVICE_REPAIR_REASON_TYPE a   
   
 where a.reason_name like @sUserSearchText    
 order by a.row_id;  
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;