
 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_general_ledger' and type = 'P')
begin
   drop procedure lgt_sp_general_ledger;
end

go   
-- lgt_sp_general_ledger '2025-06-01','2026-06-24','',''
Create PROCEDURE lgt_sp_general_ledger      
(      
    @sFromDate DATE,      
    @sToDate DATE,      
    @sBranch VARCHAR(MAX)='',      
    @sLedger INT      
)      
AS      
BEGIN      
      
SET NOCOUNT ON;      
      
----------------------------------------------------      
-- Preload values      
----------------------------------------------------      
      
DECLARE @CreditElm INT      
DECLARE @DebitElm INT      
      
SELECT @CreditElm = row_id FROM TBL_APP_LIST_ELM WHERE elm_ref='Credit'  and row_id=268435634     
SELECT @DebitElm = row_id FROM TBL_APP_LIST_ELM WHERE elm_ref='debit'    and row_id=268435687    
 
----------------------------------------------------      
-- Branch List      
----------------------------------------------------      
      
DECLARE @Branch TABLE(branchid INT)      
  DECLARE @LedgerNature VARCHAR(50);    
INSERT INTO @Branch      
SELECT val FROM dbo.fn_String_To_Table(@sBranch,',',1)      
 
 
 SELECT @LedgerNature = g.pnature
FROM TBL_LEDGERS l
JOIN TBL_MAINGROUP g ON l.ledgers2maingroup = g.row_id
WHERE l.row_id = @sLedger;
  
DECLARE @FYStart DATE=@sFromDate;


SET @FYStart = 
    CASE 
        WHEN MONTH(@sFromDate) >= 4 
        THEN DATEFROMPARTS(YEAR(@sFromDate),4,1)
        ELSE DATEFROMPARTS(YEAR(@sFromDate)-1,4,1)
    END;
	
      
----------------------------------------------------      
-- Opening Calculation      
----------------------------------------------------      
      
DECLARE       
@openingamt DECIMAL(18,2)=0,      
@OpeningCredit DECIMAL(18,2)=0,      
@OpeningDebit DECIMAL(18,2)=0;      
 
     
SELECT       
@openingamt = ISNULL(sub_openbal,0)      
FROM TBL_LEDGERS      
WHERE row_id=@sLedger;      
      
SELECT       
@openingamt = @openingamt + ISNULL(SUM(amount),0)      
FROM TBL_BRANCHLEDGER_OPENINIG      
WHERE branch_ledger2ledger=@sLedger;      
      
SELECT       
@OpeningDebit = ISNULL(SUM(amount),0)      
FROM TBL_VOUCHER_DETAIL l      
JOIN TBL_VMASTER v ON l.voucherdetail2vmaster=v.row_id      
WHERE l.voucherdetail2ledgers=@sLedger      
AND CONVERT(date,v.vch_date) < @sFromDate 
AND (
        @LedgerNature NOT IN ('I','E') 
        OR v.vch_date >= @FYStart
    )
AND ( EXISTS (SELECT 1 FROM @Branch b WHERE b.branchid=v.vmaster2branch)   or @sBranch='')  
AND vch_amt_type2app_elm=@DebitElm;      
      
SELECT       
@OpeningCredit = ISNULL(SUM(amount),0)      
FROM TBL_VOUCHER_DETAIL l      
JOIN TBL_VMASTER v ON l.voucherdetail2vmaster=v.row_id      
WHERE l.voucherdetail2ledgers=@sLedger      
AND CONVERT(date,v.vch_date) < @sFromDate
AND (
        @LedgerNature NOT IN ('I','E') 
        OR v.vch_date >= @FYStart
    )       
AND  ( EXISTS (SELECT 1 FROM @Branch b WHERE b.branchid=v.vmaster2branch)   or @sBranch='')       
AND vch_amt_type2app_elm=@CreditElm;      
      
SET @openingamt=@openingamt+@OpeningDebit-@OpeningCredit;      
      
----------------------------------------------------      
-- Transaction Temp Table      
----------------------------------------------------      
      
CREATE TABLE #TotalTable      
(      
row_id INT,      
vchdate DATETIME,      
vchno VARCHAR(max),      
vchtype VARCHAR(max),      
remarks VARCHAR(max),      
doc_num VARCHAR(max),      
branch VARCHAR(max),      
particular VARCHAR(max),      
opening DECIMAL(18,2) default 0,      
credit DECIMAL(18,2) default 0,      
debit DECIMAL(18,2) default 0,      
closing DECIMAL(18,2) default 0,      
oppsitLedName VARCHAR(max),      
username VARCHAR(max),      
transactionno VARCHAR(max)      
);      
      
----------------------------------------------------      
-- Insert Transactions      
----------------------------------------------------      
      
INSERT INTO #TotalTable      
SELECT      
v.row_id,      
v.vch_date,      
v.series_id,      
VT.vt_name,      
v.vch_remarks,      
v.doc_num,      
Br.Branch_Name,      
led.sub_name,      
0,      
      
isnull(CASE WHEN vch_amt_type2app_elm=@CreditElm      
THEN l.amount ELSE 0 END,0),      
      
isnull(CASE WHEN vch_amt_type2app_elm=@DebitElm      
THEN l.amount ELSE 0 END,0),      
      
0,      
      
(      
SELECT TOP 1 led2.sub_name      
FROM TBL_VOUCHER_DETAIL d      
JOIN tbl_ledgers led2 ON d.voucherdetail2ledgers=led2.row_id      
WHERE d.voucherdetail2vmaster=l.voucherdetail2vmaster      
AND d.voucherdetail2ledgers<>l.voucherdetail2ledgers      
),      
      
u.login_id,      
ISNULL(v.chqno,'')      
      
FROM TBL_VOUCHER_DETAIL l      
JOIN TBL_VMASTER v ON l.voucherdetail2vmaster=v.row_id      
JOIN TBL_LEDGERS led ON l.voucherdetail2ledgers=led.row_id      
JOIN TBL_VOUCHERTYPE VT ON v.vmaster2vouchertype=VT.row_id      
JOIN TBL_BRANCH Br ON v.vmaster2branch=Br.row_id      
LEFT JOIN TBL_USER u ON v.vch_createdby2user=u.row_id      
      
WHERE l.voucherdetail2ledgers=@sLedger      
AND CONVERT(date,v.vch_date) BETWEEN @sFromDate AND @sToDate      
AND ( EXISTS (SELECT 1 FROM @Branch b WHERE b.branchid=v.vmaster2branch)   or @sBranch='')  ;      
      
----------------------------------------------------      
-- Running Balance       
----------------------------------------------------      
      
;WITH CTE AS      
(      
SELECT *,      
SUM(debit-credit) OVER(ORDER BY vchdate,row_id) AS runningbal      
FROM #TotalTable      
)      
      
UPDATE t      
SET closing=@openingamt + runningbal      
FROM CTE t      
JOIN #TotalTable x ON x.row_id=t.row_id;      
      
----------------------------------------------------      
-- Final Output      
----------------------------------------------------      
 DECLARE @FinalClosing DECIMAL(18,2);  
  
SELECT @FinalClosing = @openingamt + ISNULL(SUM(debit - credit),0)  
FROM #TotalTable;  
 SELECT *
FROM
(
    -- Opening Row
    SELECT       
    '' vch_row_id,'' date,'' voucherno,'' type,'' remarks,'' doc_num,'' branch,      
    'Opening' particular,      
    0 opening,      
    CASE WHEN @openingamt<0 THEN ABS(@openingamt) ELSE 0 END credit,      
    CASE WHEN @openingamt>0 THEN ABS(@openingamt) ELSE 0 END debit,      
    0 closing,      
    '' oppsitLedName,      
    '' clsosebalance,      
    '' balance,      
    '' billno,      
    '' transactionno,      
    '' username,
    NULL vchdate,
    NULL vchno,
    0 sortorder

    UNION ALL      

    -- Transaction Rows
    SELECT      
    CAST(row_id AS VARCHAR),      
    CONVERT(VARCHAR(10),vchdate,105),      
    vchno,      
    vchtype,      
    isnull(remarks,''),      
    doc_num,      
    branch,      
    oppsitLedName as particular,      
    opening,      
    credit,      
    debit,      
    closing,      
    oppsitLedName,      
    CAST(ABS(closing) AS VARCHAR),      
    CAST(ABS(closing) AS VARCHAR)+' '+CASE WHEN closing>=0 THEN 'Dr.' ELSE 'Cr' END,      
    '',      
   isnull( transactionno,''),      
    ISNULL(username,''),  
    vchdate,
    vchno,
    1

    FROM #TotalTable      

    UNION ALL  

    -- Transaction Total Row
    SELECT      
    '','','','','','','',      
    'Transaction Total',      
    0,      
    isnull(SUM(credit),0),      
    isnull(SUM(debit),0),      
    0,      
    '','','','','','',  
    NULL,
    NULL,
    2
    FROM #TotalTable      

    UNION ALL      

    -- Closing Row
    SELECT      
    '','','','','','','',      
    'Closing',      
    0,      
    isnull(CASE WHEN @FinalClosing < 0 THEN ABS(@FinalClosing) ELSE 0 END,0),      
    isnull(CASE WHEN @FinalClosing > 0 THEN ABS(@FinalClosing) ELSE 0 END,0),      
    0,      
    '','','','','','',  
    NULL,
    NULL,
    3

) A

ORDER BY 
    sortorder,
    vchdate,
    vch_row_id; 
      
END 