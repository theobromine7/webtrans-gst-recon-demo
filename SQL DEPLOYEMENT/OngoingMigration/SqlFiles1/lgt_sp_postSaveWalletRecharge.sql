  
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveWalletRecharge') and type = 'P')
  begin
   drop procedure lgt_sp_postSaveWalletRecharge;
  end
  go

   create proc lgt_sp_postSaveWalletRecharge
	 (     
	 @nRowId INT,        
	 @lIsNewEntry BIT,         
	 @nLoginBranchRowId INT,      
	 @sFinancialYear VARCHAR(4),     
	 @sAddedRowIds VARCHAR(3000),     
	 @sDeletedRowIds VARCHAR(3000),           
     @sJsonEntity VARCHAR(MAX)  
	 ) 

	 AS     
	 BEGIN        
	 DECLARE @sCustomErrMsg VARCHAR(500) = '';  
	 
	 select row_id from TBL_WALLET_RECHARGE where row_id = @nRowId;    
	 GOTO Normal_Exit;           
	 Custom_Error_Exit:       

	 THROW 50001, @sCustomErrMsg, 0;    Normal_Exit:     
	 RETURN;     
	 END;