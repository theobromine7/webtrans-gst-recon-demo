IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_dcs_register_summary_grid'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_dcs_register_summary_grid;
GO
-- lgt_sp_dcs_register_summary_grid '2026-02-01','2026-06-23','','0'
CREATE PROCEDURE lgt_sp_dcs_register_summary_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX)='',  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  

    DECLARE @nDebitRowId  INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='debit');
    DECLARE @nCreditRowId INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='credit');

    CREATE TABLE #Branches (branch_row_id INT PRIMARY KEY);

    INSERT INTO #Branches
    SELECT CAST(value AS INT)
    FROM STRING_SPLIT(@sFromBranches, ',');

    CREATE TABLE #Summary
    (
        ledger_row_id INT PRIMARY KEY,
        ledger_name   VARCHAR(200),
        opening_amt   DECIMAL(18,2) DEFAULT 0,
        debit         DECIMAL(18,2) DEFAULT 0,
        credit        DECIMAL(18,2) DEFAULT 0,
        closing_amt   DECIMAL(18,2) DEFAULT 0
    );

   
    INSERT INTO #Summary (ledger_row_id, ledger_name)
    SELECT DISTINCT
        l.row_id,
        l.sub_name
    FROM TBL_LEDGERS l
    JOIN tbl_branch br ON br.branches2ledgers = l.row_id
    JOIN #Branches b ON b.branch_row_id = br.row_id;

   
    UPDATE s
    SET s.opening_amt = ROUND(
            ISNULL(led.sub_openbal,0)
          + ISNULL(od.debit,0)
          - ISNULL(oc.credit,0),2)
    FROM #Summary s
    JOIN TBL_LEDGERS led ON led.row_id = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) debit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date < @sFromDate
          AND l.vch_amt_type2app_elm = @nDebitRowId
        GROUP BY l.voucherdetail2ledgers
    ) od ON od.voucherdetail2ledgers = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) credit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date < @sFromDate
          AND l.vch_amt_type2app_elm = @nCreditRowId
        GROUP BY l.voucherdetail2ledgers
    ) oc ON oc.voucherdetail2ledgers = s.ledger_row_id;

  
    UPDATE s
    SET
        s.debit  = ISNULL(d.debit,0),
        s.credit = ISNULL(c.credit,0)
    FROM #Summary s
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) debit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
       WHERE v.vch_date >= @sFromDate
  AND v.vch_date < DATEADD(DAY, 1, @sToDate)
          AND l.vch_amt_type2app_elm = @nDebitRowId
        GROUP BY l.voucherdetail2ledgers
    ) d ON d.voucherdetail2ledgers = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) credit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date >= @sFromDate
  AND v.vch_date < DATEADD(DAY, 1, @sToDate)
          AND l.vch_amt_type2app_elm = @nCreditRowId
        GROUP BY l.voucherdetail2ledgers
    ) c ON c.voucherdetail2ledgers = s.ledger_row_id;

    UPDATE #Summary
    SET closing_amt = ROUND(opening_amt + debit - credit,2);


    SELECT
    ledger_name AS ledger,

  
    CASE 
        WHEN opening_amt > 0 THEN opening_amt 
        ELSE 0 
    END AS opening_debit,

    CASE 
        WHEN opening_amt < 0 THEN ABS(opening_amt) 
        ELSE 0 
    END AS opening_credit,

    
    debit  AS transaction_debit,
    credit AS transaction_credit,

    CASE 
        WHEN closing_amt > 0 THEN closing_amt 
        ELSE 0 
    END AS closing_debit,

    CASE 
        WHEN closing_amt < 0 THEN ABS(closing_amt) 
        ELSE 0 
    END AS closing_credit

FROM #Summary
	where opening_amt <>0 or closing_amt<> 0
    ORDER BY ledger_name;

END
GO

/*
DECLARE @sFromBranches NVARCHAR(MAX);



SELECT @sFromBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch where branch_name='CHINCHWAD'      
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');





EXEC lgt_sp_dcs_register_summary_grid
      @sFromDate       = '01-23-2026',  
	   @sToDate       = '01-23-2026',  
      @sFromBranches  = @sFromBranches,      
      @sUseAllData    = '0';
	  */
