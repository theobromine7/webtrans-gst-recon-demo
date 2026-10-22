 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_profit_loss' and type = 'P')
begin
   drop procedure lgt_sp_profit_loss;
end

go     
    
Create procedure lgt_sp_profit_loss(    
    
    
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
    TransDR decimal(18,2),    
     parentmaingroup int      
)    
    
DECLARE @tempvmaster TABLE    
(    
    ledgerrow_id INT,    
    vchno VARCHAR(100),    
    vchbranch VARCHAR(500),    
    vchdate VARCHAR(20),    
    vch_row_id INT    
)    
    
    
    
IF OBJECT_ID('tempdb..#FinallProfitLoss') IS NOT NULL    
DROP TABLE #FinallProfitLoss    
    
CREATE TABLE #FinallProfitLoss    
(    
    particulars VARCHAR(500),    
    amount decimal(18,2),    
    Level INT,    
    ParentLevel1 INT,    
    ParentLevel2 INT,    
    ParentLevel3 INT,    
    ledgername VARCHAR(500),    
    voucherno VARCHAR(100),    
    vch_row_id INT,
	amount_type varchar(100)
)    
    
    
    
    
DECLARE @GroupFilter TABLE(id INT);    
INSERT INTO @GroupFilter    
 select row_id from TBL_MAINGROUP where pnature=@sGroup    
    
DECLARE @BranchFilter TABLE(id INT);    
INSERT INTO @BranchFilter    
SELECT Val FROM dbo.fn_String_To_Table(@sBranch, ',', 1);    
    
                                
INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,openingCR,parentmaingroup )                                  
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,  sum(isnull(amount,0))    
 ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END      
 from TBL_BRANCHLEDGER_OPENINIG v                                  
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2app_elm      
INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup      
inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
  
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                
      and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=v.branch_ledger2branch
))
                           
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,TBL_MAINGROUP.maingroup2maingrp                               
                                    
    INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,OpeningDR,parentmaingroup )                                  
 select TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger ,  sum(isnull(amount,0))     
  ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END      
    
 from TBL_BRANCHLEDGER_OPENINIG v                                  
INNER JOIN TBL_LEDGERS on TBL_LEDGERS.row_id = v.branch_ledger2app_elm     
INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup      
inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
   
where  v.branch_ledger2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                
     and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=v.branch_ledger2branch
))                              
    GROUP BY TBL_LEDGERS.ledgers2maingroup ,v.branch_ledger2ledger                                
                                ,TBL_MAINGROUP.maingroup2maingrp    
                                
                                
                                
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,OpeningDR,parentmaingroup )                              
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)    
 ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END     
FROM                                                     
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                  
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers     
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup      
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
    
where                              
  convert(date , vch_date) < @sFromDate  
  and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                 
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers,TBL_MAINGROUP.maingroup2maingrp                               
                            
                            
                               
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id  FROM                                                     
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                  
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers     
      
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
    
where  convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate 
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                     
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                           
                                                 
                                                    
                                                    
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,OpeningcR,parentmaingroup )                                
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)    
,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END     
    
FROM                                               
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers     
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup     
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
    
where  convert(date , vch_date) < @sFromDate 
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                   
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers ,TBL_MAINGROUP.maingroup2maingrp                             
                            
          
                                                  
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id FROM                                       
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers      
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
  
where                                 
  convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate 
  and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
  and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                   
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id                                
                                
                                
                                
INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,transDR,parentmaingroup )                           
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0)    
 ,case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END     
    
FROM                                                     
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                  
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers    
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup     
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     

where convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate 
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))

and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                    
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers,TBL_MAINGROUP.maingroup2maingrp                             
                   
                            
                               
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                                 
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name,v.row_id FROM                                                     
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                  
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers     
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
    
where convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate  
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='DEBIT')                                                    
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                               
                                                       
                                                    
                                                    
 INSERT INTO  @tempvoucher (maingroup ,ledgerrow_id ,transCR,parentmaingroup  )                                
SELECT  TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers , isnull(sum(amount),0),    
 case when isnull(TBL_MAINGROUP.maingroup2maingrp,0)=0 THEN TBL_LEDGERS.ledgers2maingroup ELSE   TBL_MAINGROUP.maingroup2maingrp END                                             
    
FROM                                               
  dbo.TBL_VOUCHER_DETAIL AS l                     
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers     
  INNER JOIN TBL_MAINGROUP on TBL_MAINGROUP.row_id =TBL_LEDGERS.ledgers2maingroup     
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
   
where convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate  
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                   
group by TBL_LEDGERS.ledgers2maingroup ,l.voucherdetail2ledgers,TBL_MAINGROUP.maingroup2maingrp                            
                            
                             
 INSERT INTO  @tempvmaster (ledgerrow_id ,vchno ,vchdate ,vchbranch,vch_row_id )                        
SELECT  l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id FROM                                               
  dbo.TBL_VOUCHER_DETAIL AS l                                 
  INNER JOIN dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id                                 
  INNER JOIN dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                 
  INNER JOIN TBL_LEDGERS ON TBL_LEDGERS.row_id =l.voucherdetail2ledgers      
  inner join @GroupFilter g on g.id  = TBL_LEDGERS.ledgers2maingroup     
  
where convert(date , vch_date) >=@sFromDate   AND    convert(date , vch_date)<= @sToDate  
and (@sBranch='' or   EXISTS (
    SELECT 1 
    FROM @BranchFilter b
    WHERE b.id=br.row_id
))
and vch_amt_type2app_elm in (SELECT row_id from tbl_app_list_elm where elm_ref='CREDIT')                                                    
group by l.voucherdetail2ledgers,v.series_id,v.vch_date,br.branch_name ,v.row_id                           
      
    
-- LEVEL 1 : PARENT GROUP    
INSERT INTO #FinallProfitLoss    
(    
    particulars,    
    Level,    
    parentlevel1,    
    parentlevel2,    
    parentlevel3,    
    ledgername,    
    voucherno,    
    vch_row_id    
)    
SELECT distinct    
    m.groupname,    
    1,    
    t.parentmaingroup,    
    NULL,    
    NULL,    
    '',    
    '',    
    -1    
FROM TBL_MAINGROUP m join @tempvoucher t on t.parentmaingroup = m.row_id    
    
where m.maingroup2maingrp is null    
    
-- LEVEL 2 : MAIN GROUP    
INSERT INTO #FinallProfitLoss    
(    
    particulars,    
    Level,    
    parentlevel1,    
    parentlevel2,    
    parentlevel3,    
    ledgername,    
    voucherno,    
    vch_row_id    
)    
SELECT DISTINCT    
    m.groupname,    
    2,    
    t.parentmaingroup,    
    m.row_id,    
    NULL,    
    '',    
    '',    
    -1    
FROM @tempvoucher t    
JOIN TBL_MAINGROUP m     
ON m.row_id = t.maingroup    
    
    
    
------------------------------------------------------------    
-- LEVEL 3 : LEDGER    
------------------------------------------------------------    
    
INSERT INTO #FinallProfitLoss    
(    
    particulars,    
    Level,    
    parentlevel1,    
    parentlevel2,    
    parentlevel3,    
    ledgername,    
    voucherno,    
    vch_row_id    
)    
SELECT    
    '',    
    3,    
    t.parentmaingroup,    
    m.row_id,    
    l.row_id,    
    l.sub_name,    
    '',    
    -1    
FROM @tempvoucher t    
JOIN TBL_LEDGERS l     
ON l.row_id = t.ledgerrow_id    
JOIN TBL_MAINGROUP m     
ON m.row_id = t.maingroup    
GROUP BY    
    t.parentmaingroup,    
    m.row_id,    
    l.row_id,    
    l.sub_name    
    
    
    
------------------------------------------------------------    
-- LEVEL 4 : VOUCHERS    
------------------------------------------------------------    
    
INSERT INTO #FinallProfitLoss    
(    
    particulars,    
    Level,    
    parentlevel1,    
    parentlevel2,    
    parentlevel3,    
    ledgername,    
    voucherno,    
    vch_row_id,    
 amount 
 
)    
SELECT   distinct 
    '',    
    4,    
    m.maingroup2maingrp,    
    l.ledgers2maingroup,    
    l.row_id,    
    '',    
    ISNULL(v.vchno,''),    
    v.vch_row_id,    
 0    
FROM @tempvmaster v    
JOIN TBL_LEDGERS l     
ON l.row_id = v.ledgerrow_id    
JOIN TBL_MAINGROUP m     
ON m.row_id = l.ledgers2maingroup    
    
    
	 
------------------------------------------------------------    
-- UPDATE LEDGER AMOUNT    
------------------------------------------------------------    
 UPDATE f    
SET f.amount =ROUND(x.TransDR - x.TransCR, 2),
 f.amount_type = x.amount_type
FROM #FinallProfitLoss f    
JOIN    
(    
    SELECT        
        v.vch_row_id,
        v.ledgerrow_id,

        SUM(CASE 
                WHEN vd.vch_amt_type2app_elm = 268435687 
                THEN ISNULL(vd.amount,0) 
                ELSE 0 
            END) AS TransCR,

        SUM(CASE 
                WHEN vd.vch_amt_type2app_elm = 268435634 
                THEN ISNULL(vd.amount,0) 
                ELSE 0 
            END) AS TransDR,
			case when vd.vch_amt_type2app_elm = 268435687 then 'Dr'  else 'Cr' end as amount_type

    FROM (
       
        SELECT 
            vch_row_id, 
            ledgerrow_id
        FROM @tempvmaster
        GROUP BY 
            vch_row_id, 
            ledgerrow_id
    ) v

    INNER JOIN TBL_VOUCHER_DETAIL vd 
        ON vd.voucherdetail2vmaster = v.vch_row_id 
       AND vd.voucherdetail2ledgers = v.ledgerrow_id

    GROUP BY    
        v.vch_row_id,    
        v.ledgerrow_id ,
		vd.vch_amt_type2app_elm

) x    
ON f.vch_row_id = x.vch_row_id   
AND f.ParentLevel3 = x.ledgerrow_id  

WHERE f.Level = 4; 


------------------------------------------------------------    
-- UPDATE LEDGER AMOUNT    
------------------------------------------------------------    
    
UPDATE f    
SET    
    f.amount =    
       ROUND(    
           isnull(  (ISNULL(x.OpeningDR,0) + ISNULL(x.TransDR,0))    
          - (ISNULL(x.OpeningCR,0) + ISNULL(x.TransCR,0)),0)    
        ,2)  ,
		f.amount_type = case when ROUND(    
           isnull(  (ISNULL(x.OpeningDR,0) + ISNULL(x.TransDR,0))    
          - (ISNULL(x.OpeningCR,0) + ISNULL(x.TransCR,0)),0)    
        ,2) > 0 then 'Dr' else 'Cr' end
FROM #FinallProfitLoss f    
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
    GROUP BY    
           
        maingroup,    
        ledgerrow_id    
) x    
ON f.parentlevel3 = x.ledgerrow_id    
WHERE f.Level = 3    
    
    
    
------------------------------------------------------------    
-- UPDATE MAIN GROUP TOTAL    
------------------------------------------------------------    
    
UPDATE f    
SET f.amount = isnull(x.amount,0)  ,
f.amount_type = case when   isnull(x.amount,0) > 0 then 'Dr' else 'Cr' end
FROM #FinallProfitLoss f    
JOIN    
(    
    SELECT    
        parentlevel1,    
        parentlevel2,    
        SUM(amount) amount    
    FROM #FinallProfitLoss    
    WHERE Level = 3    
    GROUP BY    
        parentlevel1,    
        parentlevel2    
) x    
ON  f.parentlevel2 = x.parentlevel2    
AND f.parentlevel1 = x.parentlevel1    
WHERE f.Level = 2    
    
    
    
------------------------------------------------------------    
-- UPDATE PARENT GROUP TOTAL    
------------------------------------------------------------    
    
UPDATE f    
SET f.amount = isnull(x.amount,0)  ,
f.amount_type = case when   isnull(x.amount,0) > 0 then 'Dr' else 'Cr' end 
FROM #FinallProfitLoss f    
JOIN    
(    
    SELECT    
        parentlevel1,    
        SUM(amount) amount    
    FROM #FinallProfitLoss    
    WHERE Level = 2    
    GROUP BY parentlevel1    
) x    
ON f.parentlevel1 = x.parentlevel1    
WHERE f.Level = 1    
    
    
    
------------------------------------------------------------    
-- FINAL SELECT    
------------------------------------------------------------    
    
SELECT distinct 
 particulars ,    
    ABS(amount) as amount ,    
    Level ,    
    ParentLevel1 ,    
    ParentLevel2 ,    
    ParentLevel3 ,    
    ledgername ,    
    voucherno ,    
    vch_row_id ,
	amount_type 
FROM #FinallProfitLoss    
ORDER BY    
Level asc,    
    parentlevel1,    
    parentlevel2,    
    parentlevel3    
        
    
END