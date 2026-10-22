  
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveAreaEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveAreaEntity;
end

go
create procedure lgt_sp_postSaveAreaEntity(      
   @nRowId int,      
   @lIsNewEntry bit,         
   @nLoginBranchRowId int,        
   @sFinancialYear varchar(4),         
   @sAddedRowIds varchar(3000),        
   @sDeletedRowIds varchar(3000),      
   @sJsonEntity varchar(max)      
)         
as      
begin       
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';      
   declare @sNewLhsNo varchar(20) = '';      
      
      
  select name AS name from TBL_AREA where row_id =   @nRowId      
    
         
   goto Normal_Exit;      
      
Custom_Error_Exit:      
   throw 50001, @sCustomErrMsg, 0;      
      
Normal_Exit:      
      
end; 