
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectServiceTypeForRfq') and type = 'P')
begin
   drop procedure lgt_sp_SelectServiceTypeForRfq;
end
go

create procedure [dbo].lgt_sp_SelectServiceTypeForRfq (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000)                 
 ,@sLoginBranchRowId int   =0               
)                      
as                          
begin try      
                   
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
   
  select distinct el.row_id Code,el.name as Text  from TBL_APP_LIST_ELM el 
Inner Join TBL_APP_LIST E  on EL.list_elm2app_list=E.row_id   And E.list_ref='LR_TYPES'
  where  el.name like @sUserSearchText            
  order by el.name
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch; 