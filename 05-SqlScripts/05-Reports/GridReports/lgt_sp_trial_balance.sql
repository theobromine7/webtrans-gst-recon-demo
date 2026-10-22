
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_trial_balance' and type = 'P')
begin
   drop procedure lgt_sp_trial_balance;
end

go

      
 create procedure lgt_sp_trial_balance(      
      
      
    @sFromDate DATE,      
    @sToDate DATE,      
    @sBranch VARCHAR(MAX)='',      
    @sGroup  VARCHAR(MAX)=''      
)      
AS      
BEGIN      
SET NOCOUNT ON;      
      
      
      
DECLARE @tempvoucher TABLE      
(      
    maingroup INT,      
    ledgerrow_id INT,      
    OpeningCR decimal(18,2),      
    OpeningDR decimal(18,2),      
    TransCR decimal(18,2),      
    TransDR decimal(18,2)      
)      
      
DECLARE @tempvmaster TABLE      
(      
    ledgerrow_id INT,      
    vchno VARCHAR(100),      
    vchbranch VARCHAR(500),      
    vchdate VARCHAR(20),      
    vch_row_id INT      
)      
      
      
      
IF OBJECT_ID('tempdb..#FinalTrialBalance') IS NOT NULL      
DROP TABLE #FinalTrialBalance      
      
CREATE TABLE #FinalTrialBalance      
(      
    particulars VARCHAR(500),      
    openingdebit decimal(18,2) DEFAULT 0,      
    openingcredit decimal(18,2) DEFAULT 0,      
    transctioncredit decimal(18,2) DEFAULT 0,      
    transctiondebit decimal(18,2) DEFAULT 0,      
    closingdebit decimal(18,2) DEFAULT 0,      
    closingcredit decimal(18,2) DEFAULT 0,      
    Level INT,      
    ParentLevel1 INT,      
    ParentLevel2 INT,      
    ledgername VARCHAR(500),      
    voucherno VARCHAR(100),      
    vch_row_id INT      
)      
      
      
      
      
DECLARE @GroupFilter TABLE(id INT);      
INSERT INTO @GroupFilter      
SELECT Val FROM dbo.fn_String_To_Table(@sGroup, ',', 1);      
      
DECLARE @BranchFilter TABLE(id INT);      
INSERT INTO @BranchFilter      
SELECT Val FROM dbo.fn_String_To_Table(@sBranch, ',', 1);      
      
      
      
         
                                  
                                   
INSERT INTO @tempvoucher (maingroup ,ledgerrow_id ,openingCR)                                    
SELECT   
    TBL_LEDGERS.ledgers2maingroup,  
    v.branch_ledger2ledger,  
    SUM(ISNULL(amount,0))   
FROM TBL_BRANCHLEDGER_OPENINIG v                                    
INNER JOIN TBL_LEDGERS   
    ON TBL_LEDGERS.row_id = v.branch_ledger2ledger     
    
WHERE v.branch_ledger2app_elm IN   
    (SELECT row_id FROM tbl_app_list_elm WHERE elm_ref='CREDIT') 
	AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id = v.branch_ledger2branch) or @sBranch='')

 
GROUP BY   
    TBL_LEDGERS.ledgers2maingroup,  
    v.branch_ledger2ledger                                  
                                      
    INSERT INTO @tempvoucher (maingroup ,ledgerrow_id ,OpeningDR)                                    
SELECT   
    TBL_LEDGERS.ledgers2maingroup,  
    v.branch_ledger2ledger,  
    SUM(ISNULL(amount,0))   
FROM TBL_BRANCHLEDGER_OPENINIG v                                    
INNER JOIN TBL_LEDGERS   
    ON TBL_LEDGERS.row_id = v.branch_ledger2ledger     
     
WHERE v.branch_ledger2app_elm IN   
    (SELECT row_id FROM tbl_app_list_elm WHERE elm_ref='DEBIT') 
	
	AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id = v.branch_ledger2branch) or @sBranch='')
GROUP BY   
    TBL_LEDGERS.ledgers2maingroup,  
    v.branch_ledger2ledger                                  
                                    
                                  
                                  
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,OpeningDR )                                
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                                       
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                    
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers        
  
where                      
  convert(date , vch_date) < @sFromDate  

	AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                   
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                                 
                              
                              
                                 
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                  
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id    FROM                                                       
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                    
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers       
  
where  convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate 
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                       
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                             
                                                   
                                                      
                                                      
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,OpeningcR )                                  
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers         
  
where  convert(date , vch_date) < @sFromDate 
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                     
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                                
                              
            
                  
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                  
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id FROM                                         
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers        
   
where                                   
  convert(date , vch_date) >=@sFromDate 
  AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
  AND    convert(date , vch_date)<= @sToDate and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                     
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id            
                                  
                                  
                                  
INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,transDR )                             
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                 
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                    
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers       
   
where convert(date , vch_date) >=@sFromDate 
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
AND    convert(date , vch_date)<= @sToDate                                                                     
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                      
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                               
                              
                              
                                 
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                   
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id FROM                                                       
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                    
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers       
   
where convert(date , vch_date) >=@sFromDate
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
AND    convert(date , vch_date)<= @sToDate                                                                     
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                      
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                                 
                                                         
                                                      
                                                      
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,transCR  )                                  
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                       
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers       
    
where convert(date , vch_date) >=@sFromDate 
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
AND    convert(date , vch_date)<= @sToDate  and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                     
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers                              
                              
                               
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                          
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id FROM                                                 
  dbo.TBL_VOUCHER_DETAIL AS l                                   
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                   
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                   
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers        
   
where convert(date , vch_date) >=@sFromDate  
AND ( EXISTS (
    SELECT 1 
    FROM @GroupFilter g
    WHERE g.id = TBL_LEDGERS.ledgers2maingroup )or @sGroup='')


AND ( EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id =br.row_id) or @sBranch='')
AND    convert(date , vch_date)<= @sToDate  and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                    
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                             
        
      
-- LEVEL 1 : MAIN GROUP      
INSERT INTO #FinalTrialBalance      
(      
    particulars,      
    Level,      
    ParentLevel1,      
    ParentLevel2,      
    ledgername,      
    voucherno,      
    vch_row_id      
)      
SELECT      
    m.groupname,      
    1,      
    m.row_id,      
    NULL,      
    '',      
    '',      
    -1      
FROM TBL_MAINGROUP m      
WHERE EXISTS (      
    SELECT 1      
    FROM @tempvoucher t      
    WHERE t.maingroup = m.row_id      
)      
      
------------------------------------------------------------      
-- LEVEL 2 : LEDGER      
------------------------------------------------------------      
      
INSERT INTO #FinalTrialBalance      
(      
    particulars,      
    Level,      
    ParentLevel1,      
    ParentLevel2,      
    ledgername,      
    voucherno,      
    vch_row_id      
)      
SELECT      
    '',      
    2,      
    m.row_id,      
    l.row_id,      
    l.sub_name,      
    '',      
    -1      
FROM @tempvoucher t      
JOIN TBL_LEDGERS l ON l.row_id = t.ledgerrow_id      
JOIN TBL_MAINGROUP m ON m.row_id = t.maingroup      
GROUP BY m.row_id, l.row_id, l.sub_name      
      
------------------------------------------------------------      
-- LEVEL 3 : VOUCHERS      
------------------------------------------------------------      
      
INSERT INTO #FinalTrialBalance      
(      
    particulars,      
    Level,      
    ParentLevel1,      
    ParentLevel2,      
    ledgername,      
    voucherno,      
    vch_row_id      
)      
SELECT      
    '',      
    3,      
    l.ledgers2maingroup,      
    l.row_id,      
    '',      
    isnull(v.vchno,''),      
    v.vch_row_id      
FROM @tempvmaster v      
JOIN TBL_LEDGERS l ON l.row_id = v.ledgerrow_id      
      
      
      
    
UPDATE f    
SET    
    f.transctiondebit  = ISNULL(x.TransDR,0),    
    f.transctioncredit = ISNULL(x.TransCR,0)    
FROM #FinalTrialBalance f    
JOIN    
(    
    SELECT     
        v.row_id AS vch_row_id,    
        l.voucherdetail2ledgers,    
    
        SUM(CASE     
                WHEN a.elm_ref = 'DEBIT'    
                THEN ISNULL(l.amount,0)     
                ELSE 0     
            END) AS TransDR,    
    
        SUM(CASE     
                WHEN a.elm_ref = 'CREDIT'    
                THEN ISNULL(l.amount,0)     
                ELSE 0     
            END) AS TransCR    
    
    FROM TBL_VOUCHER_DETAIL l    
    INNER JOIN TBL_VMASTER v     
        ON l.voucherdetail2vmaster = v.row_id    
    
    INNER JOIN TBL_LEDGERS lg     
        ON lg.row_id = l.voucherdetail2ledgers    
    
    INNER JOIN @GroupFilter g     
        ON g.id = lg.ledgers2maingroup    
    
        
    INNER JOIN tbl_app_list_elm a     
        ON a.row_id = l.vch_amt_type2app_elm    
    
    WHERE CONVERT(date, v.vch_date) >= @sFromDate    
      AND CONVERT(date, v.vch_date) <= @sToDate    
    
    GROUP BY v.row_id, l.voucherdetail2ledgers    
) x    
ON f.vch_row_id = x.vch_row_id    
AND f.ParentLevel2 = x.voucherdetail2ledgers    
WHERE f.Level = 3    
  
-- UPDATE LEDGER LEVEL      
UPDATE f      
SET      
  
  
f.openingdebit = CASE   
    WHEN (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) > 0  
    THEN ABS(ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0))  
    ELSE 0   
END,  
  
f.openingcredit = CASE   
    WHEN (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) < 0  
    THEN ABS(ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0))  
    ELSE 0   
END,  
  
  
f.transctioncredit = ISNULL(x.TransCR,0),      
f.transctiondebit  = ISNULL(x.TransDR,0),      
  
  
f.closingdebit = CASE   
    WHEN (  
        (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) +  
        (ISNULL(x.TransDR,0) - ISNULL(x.TransCR,0))  
    ) > 0  
    THEN ABS(  
        (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) +  
        (ISNULL(x.TransDR,0) - ISNULL(x.TransCR,0))  
    )  
    ELSE 0   
END,  
  
f.closingcredit = CASE   
    WHEN (  
        (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) +  
        (ISNULL(x.TransDR,0) - ISNULL(x.TransCR,0))  
    ) < 0  
    THEN ABS(  
        (ISNULL(x.OpeningDR,0) - ISNULL(x.OpeningCR,0)) +  
        (ISNULL(x.TransDR,0) - ISNULL(x.TransCR,0))  
    )  
    ELSE 0   
END  
  
FROM #FinalTrialBalance f      
JOIN      
(      
    SELECT      
        maingroup,      
        ledgerrow_id,      
        SUM(ISNULL(OpeningDR,0)) OpeningDR,      
        SUM(ISNULL(OpeningCR,0)) OpeningCR,      
        SUM(ISNULL(TransCR,0)) TransCR,      
        SUM(ISNULL(TransDR,0)) TransDR      
    FROM @tempvoucher      
    GROUP BY maingroup, ledgerrow_id      
) x      
ON f.ParentLevel1 = x.maingroup      
AND f.ParentLevel2 = x.ledgerrow_id      
WHERE f.Level = 2        
      
      
      
------------------------------------------------------------      
-- UPDATE MAIN GROUP TOTALS      
------------------------------------------------------------      
      
UPDATE f      
SET      
    f.openingdebit = CASE     
                    WHEN (ISNULL(x.openingdebit,0) - ISNULL(x.openingcredit,0)) > 0     
                    THEN ABS(ISNULL(x.openingdebit,0) - ISNULL(x.openingcredit,0))     
                    ELSE 0     
                 END,    
    
f.openingcredit = CASE     
                    WHEN (ISNULL(x.openingdebit,0) - ISNULL(x.openingcredit,0)) < 0     
                    THEN ABS(ISNULL(x.openingdebit,0) - ISNULL(x.openingcredit,0))     
                    ELSE 0     
                  END,      
    f.transctioncredit = x.transctioncredit,      
    f.transctiondebit = x.transctiondebit,      
   f.closingdebit = CASE     
    WHEN (ISNULL(x.closingdebit,0) - ISNULL(x.closingcredit,0)) > 0    
    THEN ABS(ISNULL(x.closingdebit,0) - ISNULL(x.closingcredit,0))    
    ELSE 0     
END,    
    
f.closingcredit = CASE     
    WHEN (ISNULL(x.closingdebit,0) - ISNULL(x.closingcredit,0)) < 0    
    THEN ABS(ISNULL(x.closingdebit,0) - ISNULL(x.closingcredit,0))    
    ELSE 0     
END     
FROM #FinalTrialBalance f      
JOIN      
(      
    SELECT      
        ParentLevel1,      
        SUM(openingdebit) openingdebit,      
        SUM(openingcredit) openingcredit,      
        SUM(transctioncredit) transctioncredit,      
        SUM(transctiondebit) transctiondebit,      
        SUM(closingdebit) closingdebit,      
        SUM(closingcredit) closingcredit      
    FROM #FinalTrialBalance      
    WHERE Level = 2      
    GROUP BY ParentLevel1      
) x      
ON f.ParentLevel1 = x.ParentLevel1      
WHERE f.Level = 1      
      
      
      
------------------------------------------------------------      
-- STEP 5 : FINAL SELECT      
------------------------------------------------------------      
      
SELECT distinct *    
FROM #FinalTrialBalance      
ORDER BY      
    ParentLevel1,      
    ParentLevel2,      
    Level DESC      
      
END