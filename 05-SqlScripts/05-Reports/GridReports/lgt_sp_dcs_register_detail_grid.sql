 IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_dcs_register_detail_grid'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_dcs_register_detail_grid;
GO

  
CREATE PROCEDURE lgt_sp_dcs_register_detail_grid    
(    
    @sFromDate     DATE,  
    @sToDate       DATE,   
    @sFromBranches VARCHAR(MAX)='',    
    @sUseAllData   VARCHAR(1) = '0'    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
  
    --declare @nDebitRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
 --declare @nCreditRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
  
  declare @nDebitRowId int = ( SELECT TOP 1 row_id   FROM TBL_APP_LIST_ELM   WHERE elm_ref = 'debit');  
 declare @nCreditRowId int = ( SELECT TOP 1 row_id   FROM TBL_APP_LIST_ELM   WHERE elm_ref = 'Credit');    
   
    CREATE TABLE #Branches    
    (    
        branch_row_id INT PRIMARY KEY    
    );    
  
 CREATE TABLE #LedgerOpening  
(  
    ledger_row_id INT PRIMARY KEY,  
    opening_amt   DECIMAL(18,2),  
 branch nvarchar(400)  
);  
  
  
  
    INSERT INTO #Branches    
    SELECT CAST(value AS INT)    
    FROM STRING_SPLIT(@sFromBranches, ',');    
 DECLARE @opening float=0,@OpeningDebit float =0,@OpeningCredit float=0  
  
 CREATE TABLE #PeriodLedgers  
(  
    ledger_row_id INT PRIMARY KEY  
);  
  
INSERT INTO #PeriodLedgers (ledger_row_id)  
SELECT DISTINCT l.voucherdetail2ledgers  
FROM TBL_VOUCHER_DETAIL l  
JOIN TBL_VMASTER v   
    ON v.row_id = l.voucherdetail2vmaster  
JOIN tbl_branch br   
    ON br.branches2ledgers = l.voucherdetail2ledgers  
 
WHERE CAST(v.vch_date AS DATE)   
      BETWEEN @sFromDate AND @sToDate  
  and (
   (
        @sFromBranches = ''
        OR @sFromBranches = '-1'
        OR
  exists (select 1 from  #Branches b   
    where b.branch_row_id = br.row_id )
	))
  
 INSERT INTO #LedgerOpening (ledger_row_id, opening_amt)  
   
SELECT distinct  
    l.row_id,  
    ROUND(  
        ISNULL(l.sub_openbal,0)  
      + ISNULL(od.debit,0)  
      - ISNULL(oc.credit,0)  
    ,2) AS opening_amt  
FROM #PeriodLedgers pl  
JOIN TBL_LEDGERS l   
    ON l.row_id = pl.ledger_row_id  
JOIN tbl_branch br   
    ON br.branches2ledgers = l.row_id  

  
LEFT JOIN (  
    SELECT  
        l.voucherdetail2ledgers,  
        SUM(l.amount) AS debit  
    FROM TBL_VOUCHER_DETAIL l  
    JOIN TBL_VMASTER v   
        ON v.row_id = l.voucherdetail2vmaster  
    WHERE v.vch_date < @sFromDate  
      AND l.vch_amt_type2app_elm = @nDebitRowId  
    GROUP BY l.voucherdetail2ledgers  
) od   
    ON od.voucherdetail2ledgers = l.row_id  
  
LEFT JOIN (  
    SELECT  
        l.voucherdetail2ledgers,  
        SUM(l.amount) AS credit  
    FROM TBL_VOUCHER_DETAIL l  
    JOIN TBL_VMASTER v   
        ON v.row_id = l.voucherdetail2vmaster  
    WHERE v.vch_date < @sFromDate  
      AND l.vch_amt_type2app_elm = @nCreditRowId  
    GROUP BY l.voucherdetail2ledgers  
) oc   
    ON oc.voucherdetail2ledgers = l.row_id
	where   (
	 (
        @sFromBranches = ''
        OR @sFromBranches = '-1'
        OR
	exists (select 1 from  #Branches b   
    where b.branch_row_id = br.row_id )
	))
  
  
   
SELECT  
    @opening = ISNULL(SUM(ISNULL(l.sub_openbal, 0)), 0)  
FROM TBL_LEDGERS l  
INNER JOIN tbl_branch br ON br.branches2ledgers = l.row_id  
  
  where   (
   (
        @sFromBranches = ''
        OR @sFromBranches = '-1'
        OR
  exists (select 1 from  #Branches b   
    where b.branch_row_id = br.row_id ) ))
  
  
  
  
    CREATE TABLE #DCSRegister  
    (  
        vch_date        DATE,  
        vch_no           nVARCHAR(max),  
        vch_type        nVARCHAR(max),  
        remarks          nVARCHAR(max),  
        branch           nVARCHAR(max),  
        ledger_row_id   INT,  
        voucher_row_id  INT,  
        vch_amt_type_id INT,  
        amount          DECIMAL(18,2),  
        particulars     nVARCHAR(max),  
        debit           DECIMAL(18,2),  
        credit          DECIMAL(18,2),  
        closing          nVARCHAR(max),  
        infavour        nVARCHAR(max)  
    );  
  
    INSERT INTO #DCSRegister  
    (  
        vch_date,  
        vch_no,  
        vch_type,  
        remarks,  
        branch,  
        ledger_row_id,  
        voucher_row_id,  
        vch_amt_type_id,  
        amount,  
        infavour,  
        debit,  
        credit,  
        closing  
    )  
    SELECT  
        v.vch_date,  
        v.series_id,  
        vt.vt_name,  
        v.vch_remarks,  
        br.branch_name,  
        l.voucherdetail2ledgers,  
        l.voucherdetail2vmaster,  
        l.vch_amt_type2app_elm,  
        l.amount,  
        ISNULL(v.infavour,''),  
        0,  
        0,  
        0  
    FROM dbo.TBL_VOUCHER_DETAIL l  
    JOIN dbo.TBL_VMASTER v  
        ON l.voucherdetail2vmaster = v.row_id  
    JOIN dbo.TBL_LEDGERS led  
        ON l.voucherdetail2ledgers = led.row_id  
    JOIN dbo.TBL_VOUCHERTYPE vt  
        ON v.vmaster2vouchertype = vt.row_id  
    JOIN dbo.TBL_BRANCH br  
        ON led.row_id = br.branches2ledgers  
    
    WHERE CAST(v.vch_date AS DATE) BETWEEN @sFromDate AND @sToDate 
  and      (
  
   (
        @sFromBranches = ''
        OR @sFromBranches = '-1'
        OR
		exists (select 1 from  #Branches b   
    where b.branch_row_id = br.row_id ) ) )
    
    UPDATE d  
    SET  
        d.debit  = CASE WHEN d.vch_amt_type_id = @nDebitRowId  THEN d.amount ELSE 0 END,  
        d.credit = CASE WHEN d.vch_amt_type_id = @nCreditRowId THEN d.amount ELSE 0 END  
    FROM #DCSRegister d  
     
  
   
    UPDATE d  
    SET d.particulars = led2.sub_name  
    FROM #DCSRegister d  
    JOIN dbo.TBL_VOUCHER_DETAIL d2  
        ON d2.voucherdetail2vmaster = d.voucher_row_id  
       AND d2.voucherdetail2ledgers <> d.ledger_row_id  
       AND d2.vch_amt_type2app_elm <> d.vch_amt_type_id  
    JOIN dbo.TBL_LEDGERS led2  
        ON led2.row_id = d2.voucherdetail2ledgers;  
  
    
  
 ;WITH cte_running AS  
(  
    SELECT  
        d.voucher_row_id,  
        d.ledger_row_id,  
        d.vch_date,  
  
        o.opening_amt +  
        SUM(d.debit - d.credit) OVER  
        (  
            PARTITION BY d.ledger_row_id  
            ORDER BY d.vch_date, d.voucher_row_id  
            ROWS UNBOUNDED PRECEDING  
        ) AS run_balance  
    FROM #DCSRegister d  
    JOIN #LedgerOpening o  
        ON o.ledger_row_id = d.ledger_row_id  
)  
UPDATE d  
SET d.closing =  
    CASE  
        WHEN r.run_balance >= 0  
            THEN FORMAT(r.run_balance, 'N2') + ' Dr.'  
        ELSE FORMAT(ABS(r.run_balance), 'N2') + ' Cr.'  
    END  
FROM #DCSRegister d  
JOIN cte_running r  
    ON r.voucher_row_id = d.voucher_row_id  
   AND r.ledger_row_id  = d.ledger_row_id;  
  
       
update  o  
set o.branch=d.branch  
FROM #DCSRegister d    
    JOIN #LedgerOpening o    
        ON o.ledger_row_id = d.ledger_row_id   
  declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');
SELECT *  
FROM  
(  
    -- Opening row per ledger  
    SELECT  
        o.ledger_row_id,  
        0 AS sort_order,     
        '' AS vch_date,  
        '' AS vch_no,  
        '' AS vch_type,  
        '' AS remarks,  
        o.branch AS branch,  
        CASE WHEN o.opening_amt > 0 THEN o.opening_amt ELSE 0 END AS debit,  
        CASE WHEN o.opening_amt < 0 THEN ABS(o.opening_amt) ELSE 0 END AS credit,  
       '' AS closing,  
        'Opening Balance' AS particulars  
    FROM #LedgerOpening o  
  
    UNION ALL  
  
    -- Detail rows  
    SELECT  
        d.ledger_row_id,  
        1 AS sort_order,     
         isnull(format(vch_date,@sRwfDateFormat),'')   as  vch_date,  
        d.vch_no,  
        d.vch_type,  
        d.remarks,  
        d.branch,  
        d.debit,  
        d.credit,  
        d.closing,  
        d.particulars  
    FROM #DCSRegister d  
    WHERE d.debit <> 0 OR d.credit <> 0  
) X  
ORDER BY  
    ledger_row_id,  
    sort_order,  
    vch_date,  
    vch_no;  
  
  
  
END  
go
 

/*
DECLARE @sFromBranches NVARCHAR(MAX);



SELECT @sFromBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch where branch_name='BHIWANDI'      
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');





EXEC lgt_sp_dcs_register_detail_grid
      @sFromDate       = '12-01-2025',  
	   @sToDate       = '12-31-2025',  
      @sFromBranches  = @sFromBranches,      
      @sUseAllData    = '0';
	  */