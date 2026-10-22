                           
CREATE PROCEDURE [dbo].[USP_transferPLTOBL]                                                                                                     
@BranchID AS VARCHAR(MAX),@Fromdate AS datetime,@Todate DATETIME                                                                 
                                                                                                
                                                                                                    
as                                                                   
BEGIN                                                                  
                                               
                                             
                                                 
                                                                  
DECLARE @tempmainlr as table(                                                                  
maingroup int,                                                                  
ledgerrow_id int,                                                                  
openingCR float,                                                                  
OpeningDR float,                                                                  
transCR float,                                                                  
transDR float ,                                          
parentmaingroup int                                                                 
)                                                                  
                                                                  
                                                                
                                                    
                                                                 
declare @lgroup varchar(2000)                                        
select @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id )                                        
from TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='I'                                          
order by row_id                                         
                                        
                                        
SELECT @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id ) FROM TBL_MAINGROUP where maingroup2maingrp in (                                                       
               SELECT row_id  FROM TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='I' )                                        
            and pnature='I'                             
                               
             SELECT @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id ) FROM TBL_MAINGROUP where maingroup2maingrp in (                              
      SELECT row_id  FROM TBL_MAINGROUP where maingroup2maingrp in (                                                         
               SELECT row_id  FROM TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='I' )   )                                       
                 and pnature='I'                             
                                        
                                                                  
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transDR,parentmaingroup  )                                                  
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0) ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
  
    
      
       
  FROM                                                                                       
  dbo.TBL_VOUCHER_DETAIL AS l                                                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id           
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                            
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                        
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                  
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                             
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                
and  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                                                           
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                              
                                                              
                                                          
                                                                                       
                                                                                      
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transCR,parentmaingroup   )                                                                  
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                     
 
    
       
  FROM                                                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                                                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                             
   INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                            
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                  
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                               
  and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='CREDIT')                                                                                      
and  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                               
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                             
                                               
           DECLARE @Incomeamt as float=0                        
                                                             
   SELECT @Incomeamt=SUM(amount) FROM (                                                           
 SELECT                                              
 case when (sum(ISNULL( t.transCR,0)))=0 then (sum(ISNULL( t.transDR,0))) else                                    
 (sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.transDR,0))) end                                         
 AS amount                                           
 FROM @tempmainlr t                       
 INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                                    
Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id                           
 ) as tmp                                          
                                          
                             
                          
                          
                          
  -------------------------expense                        
                    
                                                     
   DELETE From @tempmainlr                        
                                                                    
declare @egroup varchar(2000)                                          
select @egroup = coalesce(@egroup + ',', '') +  convert(varchar(12),row_id )                                          
from TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='E'                                            
order by row_id                                           
                                          
                                          
SELECT @egroup = coalesce(@egroup + ',', '') +  convert(varchar(12),row_id ) FROM TBL_MAINGROUP where maingroup2maingrp in (                                                         
              SELECT row_id  FROM TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='E' )                                          
             AND pnature='E'                   
                                          
             SELECT @egroup = coalesce(@egroup + ',', '') +  convert(varchar(12),row_id ) FROM TBL_MAINGROUP where maingroup2maingrp in (                              
      SELECT row_id  FROM TBL_MAINGROUP where maingroup2maingrp in (                                                         
               SELECT row_id  FROM TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='E' )   )                                
       AND pnature='E'                              
                                                                 
                                                                    
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transDR,parentmaingroup  )                                                               
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0) ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
  
    
      
       
          
  FROM                                                                                         
  dbo.TBL_VOUCHER_DETAIL AS l                                                                     
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                     
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                      
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                              
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                          
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@egroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                    
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                                                                       
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                               
and  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                                                                                       
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                                
                            
     
                                                                   
                                                                                  
                                                                                        
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transCR,parentmaingroup   )                                                                    
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
  FROM                                                                                   
  dbo.TBL_VOUCHER_DETAIL AS l                                                                     
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                     
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                     
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                               
   INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                        
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@egroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                 
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate  and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                           
 and  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                              
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                           
                                             
                                                       
                           
                      DECLARE @Expenseamt as float=0                        
                                            
                                            
                                            
                         SELECT @Expenseamt=SUM(amount)  FROM (                                                           
 SELECT                                              
case when (sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.transCR,0))) else                                  
 (sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.transCR,0))) end    AS amount                                           
 FROM @tempmainlr t                            
 INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                                    
Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id                                       
                                          
 ) as tmp                                          
                       
       declare @Plbalnce as float = 0            
    set @plbalnce = (select round( plbalance,2)  from tbl_plbalance where year(@fromdate)=finyear )            
   
                    --update Tbl_PLBalance set PlBalance =2610534.82,finyear =2019  
                               
         DECLARE @total as float =0                          
            SET @total= ISNULL( @Incomeamt,0)- isnull(@Expenseamt  ,0) --+@plbalnce                       
                                    
            SELECT round( isnull(@total,0) ,2) as total                                 
                                  
           SELECT @Incomeamt as income     
           SELECT  @Expenseamt as excepense                      
           select @plbalnce as Plbalance       
     select  round( abs( isnull(@total,0)) - abs(@plbalnce),2) as PlClosing      
                                                 
                          
END 