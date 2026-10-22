  
    
  -- lgt_sp_SelectSubType 500,'%','%%',''  
CREATE or alter procedure lgt_sp_SelectServiceSubJobs      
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
   
   a.row_id as Code, a.subjob_name as Text ,b.name as JobType   
 from TBL_SERVICE_SUBJOB a    
 inner join TBL_APP_LIST_ELM b on b.row_id=a.job_type   
 where  b.row_id=@nJobTypeRowId  
 and a.subjob_name like @sUserSearchText    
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