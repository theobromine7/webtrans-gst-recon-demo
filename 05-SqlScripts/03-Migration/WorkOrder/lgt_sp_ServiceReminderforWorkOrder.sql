  
  -- lgt_sp_SelectServiceReminder 500,'%','%%',''
CREATE procedure lgt_sp_SelectServiceReminder    
(                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId int =null                
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
        
 select top (@nTopRows)                    
 
   a.row_id as Code, a.reminder_name as Text  
 from TBL_SERVICE_REMINDER a  
 where   a.reminder_name like @sUserSearchText  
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