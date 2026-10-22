



    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveFuelRateEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveFuelRateEntity;
end

go
create procedure [dbo].lgt_sp_postSaveFuelRateEntity(  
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
  
  
  
  select row_id from TBL_FUEL_RATE where row_id = @nRowId;
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  