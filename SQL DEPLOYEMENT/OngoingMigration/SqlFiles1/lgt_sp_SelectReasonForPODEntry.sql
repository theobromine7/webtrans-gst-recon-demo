
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectReasonForPODEntry' and type = 'P')
begin
   drop procedure lgt_sp_SelectReasonForPODEntry;
end

go
   --            lgt_sp_SelectReasonForPODEntry 100,'%%','',0

create procedure [dbo].[lgt_sp_SelectReasonForPODEntry]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int =0            
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  

 select top (@nTopRows)                  
  row_id as Code, reason as Text from tbl_reason_master      
  where       
     reason like @sUserSearchText        
  order by reason      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;


