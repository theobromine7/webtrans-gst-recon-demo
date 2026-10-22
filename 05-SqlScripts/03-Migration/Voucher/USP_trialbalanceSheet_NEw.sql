  
alter PROCEDURE [dbo].[USP_trialbalanceSheet_NEw]                                                               
@BranchID AS nVARCHAR(MAX),
@Fromdate AS datetime,
@Todate DATETIME,
@MAINGROUP AS nVARCHAR(MAX)                            
,@GODOWNID AS nVARCHAR(MAX)=null                                                              
                                                              
as                             
BEGIN                            
                            
                            
DECLARE @tempmainlr as table(                            
maingroup int,                            
ledgerrow_id int,                            
openingCR float,                            
OpeningDR float,                            
transCR float,                            
transDR float                            
)                            
                            
DECLARE @tempvmaster as table(                         
ledgerrow_id int,                            
vchno varchar(20),                            
vchbranch varchar(20),                            
vchdate varchar(20)                        
)                            
                            
          DECLARE @ICOUNT AS INT                  
          SELECT @ICOUNT=COUNT(ROW_ID)  FROM TBL_BRANCHLEDGER_OPENINIG WHERE BRANCH_LEDGER2BRANCH=@BRANCHID                  
          if @ICOUNT>0                  
          begin                  
          SET @BranchID=@BranchID                  
          end                  
          else                  
          begin                   
          SET @BranchID=''                  
          end                  
                            
                            
if @BranchID!=''                                
BEGIN                             
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,openingCR )                              
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,  sum(isnull(amount,0))   
 from TBL_BRANCHLEDGER_OPENINIG v                              
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2app_elm                            
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                             
AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                               
 AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.branch_ledger2branch  )                               
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger                            
                                
    INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR )                              
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,  sum(isnull(amount,0))  
  from TBL_BRANCHLEDGER_OPENINIG v                              
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2app_elm                            
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                             
AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                               
 AND  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@BranchID ,',',1) WHERE [Val]=v.branch_ledger2branch )                                
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger                            
                                
END                             
ELSE                                
BEGIN                                
   INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,openingCR )                              
    select ledgers2maingroup,row_id, SUM( isnull(sub_openbal,0)) from TBL_LEDGERS                             
    where  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )            
    AND TBL_LEDGERS.ledgers_obj_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                     
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,TBL_LEDGERS.row_id                             
               
     INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR )                              
    select ledgers2maingroup,row_id,  sum(isnull(sub_openbal,0)) from TBL_LEDGERS                             
    where  EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
    AND TBL_LEDGERS.ledgers_obj_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                             
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,row_id                               
END                              
                            
                            
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningDR )                          
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                   
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) < @Fromdate                                                                      
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                                
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                           
                        
                        
                           
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                            
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name    FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                   
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                                    
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                                
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                        
                                             
                                                
                                                
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,OpeningcR )                            
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                           
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                             
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                     
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) < @Fromdate and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                          
                        
      
                                              
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                            
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name FROM                                   
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                             
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                     
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                            
                            
                            
                            
INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transDR )                       
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                   
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                               
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                                
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                         
                        
                        
                           
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                             
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                              
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate                                                               
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                                
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                            
                                                   
                                                
                                 
 INSERT INTO  @tempmainlr (maingroup ,ledgerrow_id ,transCR  )                            
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                           
  dbo.TBL_VOUCHER_DETAIL AS l                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                             
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                     
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    
   convert(date , vch_date)<= @todate  and vch_amt_type2app_elm =  
    (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                        
                        
                         
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch )                    
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name  FROM                                           
  dbo.TBL_VOUCHER_DETAIL AS l                             
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                             
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                             
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers                                                     
where EXISTS (SELECT [Val] FROM dbo.fn_String_To_Table (@MAINGROUP ,',',1) WHERE [Val]=TBL_LEDGERS.ledgers2maingroup  )                            
 and convert(date , vch_date) >=@Fromdate   AND    convert(date , vch_date)<= @todate  and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name                        
                        
                        
 SELECT groupname,maingroup,0 as parentmaingroup,SUM(opdr) as opdr,SUM(opcr) as opcr,sum(transcr) as transcr,sum(transdr)as transdr,sum(closedr) as closedr,sum(closeCR) as closeCR FROM (                         
SELECT TBL_MAINGROUP.groupname,t.maingroup,t.ledgerrow_id,        
isnull(CASE WHEN ( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0)))>0 then                         
( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0))) end,0) as opdr                       
,isnull(ABS( CASE WHEN ( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0)))<0 then                         
( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0))) end),0) as opcr        
      
,sum(ISNULL( t.transCR,0)) as transcr,sum(ISNULL( t.transDR,0)) as transdr        
                   
,isnull(CASE WHEN ( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0))))>0 then                       
( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0)))) end,0) as closedr                     
,isnull(ABS( CASE WHEN ( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0))))<0 then                       
(  (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0)))-(sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))) end),0) as closeCR                          
 FROM @tempmainlr t       
INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id=t.maingroup                           
Group by TBL_MAINGROUP.groupname,t.maingroup,t.ledgerrow_id      
) as tmp  group by groupname,maingroup      
      
      
      
                          
                     
                            
SELECT TBL_LEDGERS.sub_name,t.ledgerrow_id, t.maingroup  ,                
isnull(CASE WHEN ( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0)))>0 then                         
( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0))) end,0) as opdr                       
,isnull(ABS( CASE WHEN ( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0)))<0 then                         
( sum(ISNULL( t.OpeningDR,0))- sum(ISNULL( t.openingCR ,0))) end),0) as opcr       
,sum(ISNULL( t.transCR,0)) as transcr,sum(ISNULL( t.transDR,0)) as transdr                     
,isnull(CASE WHEN ( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0))))>0 then                       
( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0)))) end,0) as closedr                     
,isnull(ABS( CASE WHEN ( sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0))- sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0)))<0 then                       
( (sum(ISNULL( t.OpeningDR,0))+ sum(ISNULL( t.transDR,0)))- (sum(ISNULL( t.openingCR ,0))+ sum(ISNULL( t.transCR,0)))) end),0) as closeCR                      
 FROM @tempmainlr t                       
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id =t.ledgerrow_id         
Group by TBL_LEDGERS.sub_name,t.ledgerrow_id, t.maingroup                               
                        
SELECT   v.ledgerrow_id  , v.vchno  ,  v.vchbranch  , v.vchdate
                  FROM @tempvmaster v            
   group by ledgerrow_id  , vchno  ,  vchbranch  , vchdate                        
            
            
                            
                            
END   