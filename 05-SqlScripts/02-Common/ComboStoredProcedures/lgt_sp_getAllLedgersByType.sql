alter procedure lgt_sp_getAllLedgersByType(    
 @nTopRows int,    
 @sUserSearchText varchar(30),    
 @sUmbrellaSearchText varchar(30),    
 @sExcludeRowIds varchar(2000),    
 @sLedgerType varchar(100)    =''
)       
as    
begin     
 declare @nLedgersCat  int =0  
   
  
  
   
    
 if (@sLedgerType = 'Payable')    
 begin  
 set @nLedgersCat=  (select top 1 row_id from TBL_MAINGROUP where groupname = 'Sundry Creditors' and grp_ref='Sundry Creditors')  
  end    
  if (@sLedgerType = 'Receivable')   
  begin  
   
  set @nLedgersCat= (select top 1 row_id  from TBL_MAINGROUP where groupname = 'Sundry Debtors' and grp_ref='Sundry Debators')  
  end  
  
  select    
  row_id as Code,Sub_name as Text  
from TBL_LEDGERS   
where  ( ledgers2maingroup=@nLedgersCat   or @nLedgersCat=0)
end;  