
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getChargeHeadList') and type = 'P')
begin
 drop procedure lgt_sp_getChargeHeadList;
end
go

--   lgt_sp_getChargeHeadList  '%%'  
    
  create PROCEDURE lgt_sp_getChargeHeadList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
   chrg.row_id,
   isnull(chrg.title, '' )  as Title,
   isnull(chrg.chrg_code, '') as ChargeCode,
   isnull(Incmled.sub_name, '' )  as ChargeIncomeLedger,
   isnull(Expled.sub_name, '' )  as ChargeExpensesLedger 
      
    FROM TBL_CHRG_HEAD chrg	
    LEFT JOIN TBL_LEDGERS Incmled ON Incmled.row_id = chrg.chrg_income2ledger 
    LEFT JOIN TBL_LEDGERS Expled ON Expled.row_id = chrg.chrg_expenses2ledger    
    
   WHERE   
    chrg.title LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY chrg.title DESC;  
  END;    

