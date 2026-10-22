--   Reason for Transit Delay
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_OnTimeDeliveryFailReasonMst_Lar') and type = 'P')
begin
 drop procedure lgt_sp_OnTimeDeliveryFailReasonMst_Lar;
end
go

create procedure [dbo].[lgt_sp_OnTimeDeliveryFailReasonMst_Lar]  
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
  row_id as Code, reason as Text from TBL_REASON_MASTER      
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

