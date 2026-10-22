 
 -- exec lgt_sp_SelectTDSNatureForRepairReceive                 
 --@nTopRows =200,                  
 --@sUserSearchText='%%',                  
 --@sUmbrellaSearchText='%%', 
 --@sExcludeRowIds = ''
 -- --@sLoginBranchRowId=0

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectTDSNatureForRepairReceive') and type = 'P')
begin
   drop procedure lgt_sp_SelectTDSNatureForRepairReceive;
end
go


create procedure [dbo].[lgt_sp_SelectTDSNatureForRepairReceive]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)             
 -- @sLoginBranchRowId int              
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';              
       
 select top (@nTopRows)                  
  td.row_id as Code, td.tds_nature as Text from TBL_TDS_NATURE td    
 where       
     td.tds_nature like @sUserSearchText
	
  order by td.tds_nature      
goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;