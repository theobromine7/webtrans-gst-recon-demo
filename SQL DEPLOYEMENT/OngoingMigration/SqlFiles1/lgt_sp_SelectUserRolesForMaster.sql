
  
    if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectUserRolesForMaster') and type = 'P')
	drop procedure lgt_sp_SelectUserRolesForMaster;

go	 
  
--lgt_sp_SelectUserRolesForMaster 100,'%','',0
CREATE procedure [dbo].[lgt_sp_SelectUserRolesForMaster]            
(          
 @nTopRows int,    
 @sUserSearchText varchar(30) = '',     
 @sUmbrellaSearchText varchar(30) = '',    
 @sExcludeRowIds varchar(2000) = ''    
 
         
)               
as            
begin try          
      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                  
   declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;             
               
       select top (@nTopRows)  UR.row_id as Code, UR.title as Text         
      from TBL_ACCESS_CLASS UR 
       where       
         UR.title like @sUserSearchText    

  
goto Normal_Exit;                                             
Custom_Error_Exit:                  
raiserror (@sCustomErrMsg, 0, 0) with nowait;      
Normal_Exit:              
end try         
begin catch                           
select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();           
raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;              
end catch;