-- lgt_sp_SelectItemsCn 500,'%','','',''       
  
CREATE or Alter PROCEDURE lgt_sp_SelectItemsCn        
  @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int =null      
AS        
                   
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      
 select top (@nTopRows)                  
  applst.row_id as Code, applst.name as Text  
  from TBL_APP_LIST_ELM applst         
  where      
     applst.name like @sUserSearchText 
	 And applst.list_elm2app_list = 268435480
  order by applst.name    
      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;      
        