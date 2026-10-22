    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphChargeHead') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphChargeHead;
  end
  go
  
  --    lgt_sp_getEntityGraphChargeHead 368437602  
    
  CREATE PROCEDURE lgt_sp_getEntityGraphChargeHead  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          chrg.row_id,   
		  chrg.title,
          chrg.chrg_code,  		 
		  chrg.chrg_income2ledger AS ChargeIncomeLedger_Code,
		 ( select led.sub_name from TBL_LEDGERS led WITH (NOLOCK) WHERE led.row_id = chrg.chrg_income2ledger ) AS ChargeIncomeLedger_Text,
		  chrg.chrg_expenses2ledger AS ChargeExpensesLedger_Code,
		 ( select expler.sub_name from TBL_LEDGERS expler WITH (NOLOCK) WHERE expler.row_id = chrg.chrg_expenses2ledger ) AS ChargeExpensesLedger_Text,
		  chrg.chrg_diff_active,  
		  chrg.IsDedChrg
  
      FROM  
          TBL_CHRG_HEAD chrg WITH (NOLOCK)   
      WHERE  
          chrg.row_id = @nEntityRowId;  
  END










