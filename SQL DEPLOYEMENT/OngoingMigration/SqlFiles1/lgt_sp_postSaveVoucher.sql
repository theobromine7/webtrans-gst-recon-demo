    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveVoucher') and type = 'P')
begin
   drop procedure lgt_sp_postSaveVoucher;
end

go
create procedure lgt_sp_postSaveVoucher(  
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
   declare @sCustomErrMsg varchar(500) = '', @sVoucherSaveFailedMsg varchar(500) = '';  
   declare @sNewVoucherNo varchar(20) = '';  
  
  
  select doc_num from TBL_VMASTER where row_id = @nRowId  ;
     
   goto Normal_Exit;  
  
Custom_Error_Exit:  
  -- throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  