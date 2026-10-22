CREATE PROCEDURE [dbo].[USP_balanceSheetAsset]-- 268436447,'04/01/2019','06/20/2019'                          
                                                                                               
@BranchID AS VARCHAR(MAX),@Fromdate AS datetime,@Todate DATETIME                        
--,@MAINGROUP AS VARCHAR(MAX)                                                            
--,@GODOWNID AS VARCHAR(MAX)=null                                                                                              
                                                                                              
as                                                             
BEGIN                               
                                                           
            
if object_id ('tempdb..#VOPening') is not null          
drop table #Vopening          
 select row_id into #vopening from tbl_vmaster v where       isnull(voucher_no,'')  not in ('999999')         
 --v.vch_remarks not like 'VOUCHER CREATED FOR REFERENCE IMPORT%' ---_for_goldmine__not to include vchposting Opening amount__arc_2201_2020                                                                
    and  EXISTS (SELECT [val] from [fn_String_To_Table](@BranchId,',',1) where [val] = vmaster2branch)                                                                                         
  and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate            
          
 create index vidx on #vopening (row_id)                                                                
DECLARE @tempmainlr as table(                                                                
maingroup int,                                                                
ledgerrow_id int,                                                                
openingCR float,                                                                
OpeningDR float,                                                                
transCR float,                                                                
transDR float ,                                        
parentmaingroup int                                                               
)                                                                
                                                                
DECLARE @tempvmaster as table(                                                             
ledgerrow_id int,                                                                
vchno varchar(20),                                                                
vchbranch varchar(20),                                                                
vchdate varchar(20)                                                            
)                                                                
                  
                                                         
          DECLARE @ICOUNT AS INT                             
          DECLARE @branchopening int=0                                                     
          SELECT @ICOUNT=COUNT(ROW_ID)  FROM TBL_BRANCHLEDGER_OPENINIG WHERE                            
          EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=BRANCH_LEDGER2BRANCH  )                               
                                                            
          if @ICOUNT>0                                                      
          begin                                                      
          SET @BranchID=@BranchID                                                      
          end                                                      
          else                                                      
          begin                                                       
          SET @branchopening=1                                                      
          end                                                      
                                                               declare @lgroup varchar(2000)                                      
--select @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id )                        
--from TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='A'                              
--order by row_id                                       
                          
select @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id )                                      
from TBL_MAINGROUP where  pnature='A'                                        
order by row_id                          
                                      
                                      
--SELECT @lgroup = coalesce(@lgroup + ',', '') +  convert(varchar(12),row_id ) FROM TBL_MAINGROUP where maingroup2maingrp in (                                                     
--               SELECT row_id  FROM TBL_MAINGROUP where isnull(maingroup2maingrp,0)=0 and pnature='A' )                                                                  
                                      
                                  
                                                     
                          
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transDR,parentmaingroup  )                         
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0) ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
 
    
      
  FROM                                                                                     
  dbo.TBL_VOUCHER_DETAIL AS l                                
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                  
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                          
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup             
     inner join #vopening vp on vp.row_id = v.row_id --arc22_01_2020                                                                                                                                                                 
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                
 --and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                                                                   
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                   
--AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                                                                              
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                            
                                                            
                                                            
                                                               
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                                                                 
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name FROM                                                                         
  dbo.TBL_VOUCHER_DETAIL AS l                                                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                           
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers           
    inner join #vopening vp on vp.row_id = v.row_id --arc22_01_2020                                                                                                             
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                               
 --and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                                                                   
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                               
--AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                                                                                  
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                                                                
                                                                                       
                                                                                    
                                                                                    
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transCR,parentmaingroup   )                                  
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
  
     
  FROM                                                                               
  dbo.TBL_VOUCHER_DETAIL AS l                                                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                     
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                           
   INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup           
     inner join #vopening vp on vp.row_id = v.row_id --arc22_01_2020                                                                                                                                
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                
 --and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                              
 and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                                                    
--AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                             
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                           
                                                            
                                                             
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                                                        
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name  FROM                                                                               
 dbo.TBL_VOUCHER_DETAIL AS l                                                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers           
    inner join #vopening vp on vp.row_id = v.row_id --arc22_01_2020                                                                                                                                              
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                
 --and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                    
 and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                                                    
--AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                             
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                          
                      
                    
                                                             
if @BranchID!=''                            
BEGIN                      
                                                               
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,openingCR,parentmaingroup  )                                                                  
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger , abs(sum(isnull(amount,0)))                                     
 ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                         
 from TBL_BRANCHLEDGER_OPENINIG v                                                                  
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2ledger                                             
INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                        
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                                 
AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                   
 AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.branch_ledger2branch  )                        
                                             
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,TBL_MAINGROUP.maingroup2maingrp                                                               
                                
    INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR,parentmaingroup )                                                                  
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger , abs(sum(isnull(amount,0))),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                 
 
     
      
       
         
  from TBL_BRANCHLEDGER_OPENINIG v                                                                  
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2ledger                                         
INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                        
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                                 
AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                   
 AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.branch_ledger2branch )                        
                                                                 
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger  ,TBL_MAINGROUP.maingroup2maingrp                                                              
                      
                               
                                                        
END                                                                 
ELSE                                                           
BEGIN                                   
                                                         
   INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,openingCR,parentmaingroup  )                                                                  
    select ledgers2maingroup,TBL_LEDGERS.row_id, SUM( isnull(sub_openbal,0)),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                         
      from TBL_LEDGERS                                         
    INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                
    where  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                                                
    AND TBL_LEDGERS.ledgers_obj_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                       
      AND    TBL_LEDGERS.row_id in (SELECT   ledgerrow_id  FROM @tempmainlr  group by ledgerrow_id)                                                                 
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,TBL_LEDGERS.row_id  ,TBL_MAINGROUP.maingroup2maingrp                                                               
                                                   
     INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR,parentmaingroup )                                                                  
    select ledgers2maingroup,TBL_LEDGERS.row_id,  sum(isnull(sub_openbal,0)) ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                         
     from TBL_LEDGERS                                          
    INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                
    where  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                                         
    AND TBL_LEDGERS.ledgers_obj_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                        
                                                                
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,TBL_LEDGERS.row_id     ,TBL_MAINGROUP.maingroup2maingrp                                               
                        
END                                                                 
                                                                
                                 
                                                                
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR,parentmaingroup  )                                                              
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0) ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                    
  
    
     
  FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                                                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                  
   INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                    
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )           
--and v.vch_remarks not like 'VOUCHER CREATED FOR REFERENCE IMPORT%' ---_for_goldmine__not to include vchposting Opening amount__arc_2201_2020                                                               
and  isnull(voucher_no,'')  not in ('999999')   and convert(date , vch_date) <@Fromdate                           
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                               
AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                         
  --AND    TBL_LEDGERS.row_id in (SELECT Distinct ledgerrow_id  FROM @tempmainlr )                             
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                                                              
                                                       
                                                            
                                                               
                                                
                                                                                 
                                                                               
                                                                                    
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningcR ,parentmaingroup )                                                                
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0),case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                     
  
   
     
 FROM                                                                               
  dbo.TBL_VOUCHER_DETAIL AS l                                                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                         
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup                                                                                         
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@lgroup ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )    
and  isnull(voucher_no,'')  not in ('999999')    
 --and v.vch_remarks not like 'VOUCHER CREATED FOR REFERENCE IMPORT%' ---_for_goldmine__not to include vchposting Opening amount__arc_2201_2020          
 and convert(date , vch_date) < @Fromdate                     
 AND  vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                
 AND EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.vmaster2branch  )                        
   --AND    TBL_LEDGERS.row_id in (SELECT Distinct ledgerrow_id  FROM @tempmainlr )                                                  
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers     ,TBL_MAINGROUP.maingroup2maingrp                                                         
                                                            
                                          
                                                       
                                              
      --mahesh 2020-01--23               
--   SELECT groupname,maingroup ,ABS(SUM(amount)) as amount ,CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype FROM (                                                     
-- SELECT TBL_MAINGROUP.groupname,t.parentmaingroup  as maingroup ,                                       
-- case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                
-- (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                     
-- AS amount                                      
-- FROM @tempmainlr t                                       
--INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                         
--Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id                                      
-- ) as tmp                                    
-- group by groupname,maingroup                                    
                             
                                   
--   SELECT groupname,maingroup ,ABS(SUM(amount)) as amount,parentmaingroup,CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype  FROM (                                                     
-- SELECT TBL_MAINGROUP.groupname,t.maingroup  as maingroup,t.parentmaingroup  ,                                       
-- case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                
-- (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                     
-- AS amount                                     
-- FROM @tempmainlr t                                       
--INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.maingroup                                                                
--Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id  ,t.maingroup                                    
-- ) as tmp                                    
-- group by groupname,maingroup  ,parentmaingroup                                  
                                      
                                      
-- select sub_name , ledgerrow_id , maingroup ,ABS(amount) as amount,CASE WHEN amount >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype from (                                     
--SELECT TBL_LEDGERS.sub_name ,  t.ledgerrow_id , t.maingroup   ,                                  
--case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                
-- (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                     
-- AS amount                                     
-- FROM @tempmainlr t                                   
-- INNER JOIN TBL_LEDGERS  on TBL_LEDGERS  .row_id=t.ledgerrow_id                                   
----INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                              
--Group by TBL_LEDGERS.sub_name,t.maingroup ,t.ledgerrow_id   ) as Temp                                   
                                                
--SELECT distinct * FROM @tempvmaster                                              
                                 
                   
-- SELECT CAST(CAST(ABS(SUM(amount)) AS decimal(24, 2)) as varchar(100))+ ' '+CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype         
--FROM (                                                     
-- SELECT TBL_MAINGROUP.groupname,t.parentmaingroup  as maingroup ,                                       
 --case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                
 --(sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                     
-- AS amount                                      
-- FROM @tempmainlr t                                       
--INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                              
--Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id                                      
-- ) as temp                                    
          --mahesh 2020-01--23                                                  
             --mahesh 2020-01--23             
  --;with cte as(        
  -- select ((isnull(t.OpeningDR,0)+isnull(t.transDR,0))-(isnull(t.openingCR,0)+isnull(t.transCR,0)))AS Amt from @tempmainlr t         
  --)select sum(amt) as amt from cte        
          
     SELECT groupname,maingroup ,ABS(SUM(amount)) as amount,CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype            
     FROM (         
      SELECT TBL_MAINGROUP.groupname,t.parentmaingroup  as maingroup ,         
       case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end          
       AS amount          
            FROM @tempmainlr t INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup         
      Where TBL_MAINGROUP.maingroup2maingrp is null                                                                   
      Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id            
      union all        
      SELECT p.groupname,TBL_MAINGROUP.maingroup2maingrp  as maingroup ,   
   --case when (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))=0 then  (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))  else (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0))) end AS amount                                            
      case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                         
       AS amount          
            FROM @tempmainlr t INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup         
      INNER JOIN TBL_MAINGROUP p on p.row_id=TBL_MAINGROUP.maingroup2maingrp        
      Where TBL_MAINGROUP.maingroup2maingrp >0                                                            
      Group by p.groupname,t.parentmaingroup ,t.ledgerrow_id   ,TBL_MAINGROUP.maingroup2maingrp                                      
          ) as tmp                                        
 group by groupname,maingroup;          
                                   
                          
   SELECT groupname,maingroup ,ABS(SUM(amount)) as amount,parentmaingroup ,CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype          
   FROM (         
          SELECT TBL_MAINGROUP.groupname,t.maingroup as maingroup,t.parentmaingroup ,  
    --case when (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))=0 then  (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))  else (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0))) end AS amount                                           
    case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                         
       AS amount          
    FROM @tempmainlr t INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.maingroup                                                                    
    Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id  ,t.maingroup             
            
    union all        
             
    SELECT TBL_MAINGROUP.groupname,t.parentmaingroup  as maingroup,TBL_MAINGROUP.maingroup2maingrp as parentmaingroup ,  
 -- case when (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))=0 then  (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))  else (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0))) end AS amount                                            
    case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                         
       AS amount          
    FROM @tempmainlr t INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup         
    Where TBL_MAINGROUP.maingroup2maingrp >0                                                                 
    Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id  ,t.maingroup  ,TBL_MAINGROUP.maingroup2maingrp          
                                       
     ) as tmp                             
   group by groupname,maingroup,parentmaingroup;        
                                       
  SELECT sub_name,ledgerrow_id,maingroup ,ABS(amount) as amount ,CASE WHEN amount >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype         
  FROM  (        
   SELECT TBL_LEDGERS.sub_name,t.ledgerrow_id, t.maingroup,        
   case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                         
       AS amount          
   FROM @tempmainlr t INNER JOIN TBL_LEDGERS  on TBL_LEDGERS  .row_id=t.ledgerrow_id --INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                                  
   Group by TBL_LEDGERS.sub_name,t.maingroup ,t.ledgerrow_id          
   )  AS TEMP;            
                                                  
  SELECT distinct * FROM @tempvmaster;        
          
 SELECT  CAST(CAST(ABS(SUM(amount)) AS decimal(24, 2)) as varchar(100))+ ' '+CASE WHEN SUM(amount) >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype            
 FROM (         
   SELECT TBL_MAINGROUP.groupname,t.parentmaingroup  as maingroup ,  
   -- case when (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))=0 then  (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))  else (sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0))) end AS amount                                            
   case when (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))=0 then -(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) else                                    
        (sum(ISNULL( t.OpeningDR,0))+sum(ISNULL( t.transDR,0)))-(sum(ISNULL( t.openingCR ,0))+sum(ISNULL( t.transCR,0))) end                                         
       AS amount          
   FROM @tempmainlr t INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.parentmaingroup                                                                  
   Group by TBL_MAINGROUP.groupname,t.parentmaingroup ,t.ledgerrow_id                           
       ) as temp;        
        
                        
END            
            