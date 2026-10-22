 IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'rpt_receivable_outstanding_detail_grid_custom' 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE rpt_receivable_outstanding_detail_grid_custom;
END
go
-- rpt_receivable_outstanding_detail_grid_custom '2026-06-01','','','0'
CREATE PROCEDURE rpt_receivable_outstanding_detail_grid_custom  
(  
    @sToDate     DATE,  
    @sLedgers    VARCHAR(MAX), 
	@sBranch    VARCHAR(MAX),
    @sUseAllData VARCHAR(1) = '0'  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  IF OBJECT_ID('tempdb..#Ledgers') IS NOT NULL
    DROP TABLE #Ledgers;
    CREATE TABLE #Ledgers  
    (  
        ledger_row_id INT PRIMARY KEY  
    );  
	IF OBJECT_ID('tempdb..#Branch') IS NOT NULL
    DROP TABLE #Branch;
	 CREATE TABLE #Branch  
    (  
        branch_row_id INT PRIMARY KEY  
    );  


	declare @aNewReference int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');
	declare @aAgainstReference int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');
	declare @aOnAccount int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','ONACCOUNT');
	declare @aChallanTblId int = (select top 1 tbl_id from tbl_nms where name = 'challen_head');
	 DECLARE @nDebitRowId  INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='debit');
    DECLARE @nCreditRowId INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='credit');

	
  
    INSERT INTO #Ledgers  
    SELECT CAST(value AS INT)  
    FROM STRING_SPLIT(@sLedgers, ','); 
	
	INSERT INTO #Branch  
    SELECT CAST(value AS INT)  
    FROM STRING_SPLIT(@sBranch, ',');
  
  IF OBJECT_ID('tempdb..#PayableOutstanding') IS NOT NULL
    DROP TABLE #PayableOutstanding;
    CREATE TABLE #PayableOutstanding  
    (  
        referenceid        VARCHAR(max) COLLATE SQL_Latin1_General_CP1_CI_AS,  
        sub_name           VARCHAR(200),
		
        branch_row_id      INT,  
        ledger_row_id      INT,  
        crAmount           DECIMAL(18,2),  
        drAmount           DECIMAL(18,2),  
        group_name         VARCHAR(200),  
        pnature            VARCHAR(50),  
        credit_period      INT,  
        ref_date           DATE, 
       
		no_due           DECIMAL(18,2),
		on_account           DECIMAL(18,2),
		 branch_name        VARCHAR(200),
       
		 
       
        bill_date          DATE,  
        bill_no            VARCHAR(200),  
        ref_type           VARCHAR(200),  
       
		oucode        VARCHAR(200),
		 division        VARCHAR(200),
		 clusture        VARCHAR(200),
		  division_row_id       int,
		  zone        VARCHAR(200),
		 ledger_code           VARCHAR(200), 
    );  
  
    INSERT INTO #PayableOutstanding  
    (  
        referenceid,  
        sub_name,  
        ledger_row_id,  
        ref_date,  
        group_name,  
        pnature,  
        crAmount,  
        drAmount ,
		division_row_id
    )  
    SELECT  
        ref.referenceid,  
        l.sub_name,  
        l.row_id,  
        MIN(v.vch_date),  
        m.groupname,  
        m.pnature,  
        SUM(CASE WHEN  ref.amt_type2app_elm  = @nCreditRowId THEN ref.amount ELSE 0 END),  
        SUM(CASE WHEN ref.amt_type2app_elm  = @nDebitRowId  THEN ref.amount ELSE 0 END) ,
		v.vmaster2busdept
       
    FROM TBL_VMASTER v  
    JOIN TBL_VOUCHER_DETAIL vd  
        ON vd.voucherdetail2vmaster = v.row_id  
    JOIN TBL_LEDGERS l  
        ON l.row_id = vd.voucherdetail2ledgers  
    JOIN #Ledgers lg  
        ON lg.ledger_row_id = l.row_id  
		
    JOIN TBL_MAINGROUP m  
        ON m.row_id = l.ledgers2maingroup  
    JOIN TBL_REFERENCE ref  
        ON ref.ref_vch_no2voucherdetail = vd.row_id  
      JOIN #Branch br  
        ON br.branch_row_id = ref.ref_branch2branch  
    WHERE ref.ref_type2app_elm IN (@aNewReference,@aAgainstReference,@aOnAccount)  
      AND v.vch_date <= @sToDate  and isnull(referenceid,'') <> '' 
    GROUP BY  
        ref.referenceid,  
        l.sub_name,  
        l.row_id,  
        m.groupname,  
        m.pnature,
		v.vmaster2busdept
    HAVING  
        ABS(  
            SUM(CASE WHEN  ref.amt_type2app_elm  = @nCreditRowId THEN ref.amount ELSE 0 END) -  
            SUM(CASE WHEN  ref.amt_type2app_elm  = @nDebitRowId  THEN ref.amount ELSE 0 END)  
        ) >= 1;  
  
   
   update d
   set d.division=dept.name

   from #PayableOutstanding d join tbl_bus_dept dept on d.division_row_id=dept.row_id

    UPDATE d  
SET  
    d.credit_period = ISNULL(c.credit_period, 0),  

    d.ledger_code = c.user_def_id ,  

    d.ref_type = rt.name ,  

    

    d.bill_no = CASE 
                    WHEN v._f_obj_id = @aChallanTblId 
                    THEN ch.challen_id 
                END,  

    d.bill_date = CASE 
                      WHEN v._f_obj_id = @aChallanTblId 
                      THEN ch.create_dt 
                  END  

FROM #PayableOutstanding d  

LEFT JOIN tbl_bus_cust c  
       ON c.bus_cust_ledger2ledgers = d.ledger_row_id  

LEFT JOIN TBL_REFERENCE r  
       ON r.referenceid  
        = d.referenceid   

LEFT JOIN TBL_APP_LIST_ELM rt  
       ON rt.row_id = r.ref_type2app_elm  


LEFT JOIN TBL_VOUCHER_DETAIL vd  
       ON r.ref_vch_no2voucherdetail = vd.row_id  

LEFT JOIN TBL_VMASTER v  
       ON vd.voucherdetail2vmaster = v.row_id  

LEFT JOIN TBL_CHALLEN_HEAD ch  
       ON ch.row_id = v._f_row_id  
      AND v._f_obj_id = @aChallanTblId;
  
  
 
UPDATE d
SET 
    d.branch_name      = br.branch_name ,
	d.oucode=br.branch_id,
	d.clusture=cb.branch_name,
	d.zone=reg.regionname
FROM #PayableOutstanding d
INNER JOIN [TBL_REFERENCE] r 
    ON r.referenceid 
     = d.referenceid 
LEFT JOIN tbl_branch br  
    ON br.row_id = r.ref_branch2branch
	LEFT JOIN tbl_branch cb  
    ON cb.row_id = br.rep_branch2branch
	left join TBL_REGION reg on reg.row_id=br.branch_region2region

  
  


  ;WITH CTE_PAYABLE AS
(
    SELECT 
        ledger_row_id,
        referenceid,  
        sub_name,  
        branch_name,  
       
        drAmount,  
        crAmount,  
        group_name,  
        pnature,  
        credit_period,  

        CASE 
            WHEN ref_date = '1990-01-01' THEN ''
            ELSE CONVERT(VARCHAR(10), ref_date, 120)
        END AS ref_date,

        CASE 
            WHEN bill_date = '1990-01-01' OR bill_date IS NULL THEN ''
            ELSE CONVERT(VARCHAR(10), bill_date, 120)
        END AS bill_date,  

        ISNULL(bill_no,'') AS bill_no,  
        ref_type, 

        CASE 
            WHEN ref_type = 'OnAccount' 
            THEN ABS(crAmount - drAmount) 
            ELSE 0 
        END AS on_account,

        ledger_code,
		oucode,
		
		zone,
		clusture,
		division,
        CASE 
            WHEN DATEADD(DAY, credit_period, ref_date) = '1990-01-01' THEN ''
            ELSE CONVERT(VARCHAR(10), DATEADD(DAY, credit_period, ref_date), 120)
        END AS due_date,  

        
             crAmount-drAmount as 
            
        total_outstanding,

        

        CASE 
            WHEN bill_date IS NULL 
              OR bill_date = '1990-01-01' THEN 0
            WHEN DATEADD(DAY, credit_period, ref_date) >= @sToDate
            THEN ABS(crAmount - drAmount)
            ELSE 0
        END AS no_due,

        CASE WHEN A BETWEEN 0   AND 30  THEN ABS(crAmount - drAmount) ELSE 0 END AS age_0_30,  
        CASE WHEN A BETWEEN 31  AND 60  THEN ABS(crAmount - drAmount) ELSE 0 END AS age_31_60,  
        CASE WHEN A BETWEEN 61  AND 90  THEN ABS(crAmount - drAmount) ELSE 0 END AS age_61_90,  
        CASE WHEN A BETWEEN 91  AND 120 THEN ABS(crAmount - drAmount) ELSE 0 END AS age_91_120,  
        CASE WHEN A BETWEEN 121 AND 150 THEN ABS(crAmount - drAmount) ELSE 0 END AS age_121_150,  
        CASE WHEN A BETWEEN 151 AND 180 THEN ABS(crAmount - drAmount) ELSE 0 END AS age_151_180,  
        CASE WHEN A BETWEEN 181 AND 360 THEN ABS(crAmount - drAmount) ELSE 0 END AS age_181_360,
        CASE WHEN A >= 361              THEN ABS(crAmount - drAmount) ELSE 0 END AS plus_361  

    FROM #PayableOutstanding  
    CROSS APPLY  
    (  
        SELECT DATEDIFF
        (
            DAY,
            DATEADD(DAY, credit_period, ref_date),
            @sToDate
        )
    ) X(A)
)

SELECT *
FROM
(
    
    SELECT
        ledger_row_id,
        1 AS sort_order,
        'TOTAL' AS referenceid,
        sub_name,
        '' AS branch_name,
       
        SUM(drAmount) AS drAmount,
        SUM(crAmount) AS crAmount,
        '' AS group_name,
        '' AS pnature,
        0 AS credit_period,
        '' AS ref_date,
        '' AS bill_date,
        '' AS bill_no,
        '' AS ref_type,
        SUM(on_account) AS on_account,
        isnull(ledger_code,'') as ledger_code ,
		'' oucode,
		
		'' zone,
		'' clusture,
		'' division,
        '' AS due_date,
        SUM(total_outstanding) AS total_outstanding,
        
        SUM(no_due) AS no_due,
        SUM(age_0_30) AS age_0_30,
        SUM(age_31_60) AS age_31_60,
        SUM(age_61_90) AS age_61_90,
        SUM(age_91_120) AS age_91_120,
        SUM(age_121_150) AS age_121_150,
        SUM(age_151_180) AS age_151_180,
        SUM(age_181_360) AS age_181_360,
        SUM(plus_361) AS plus_361
    FROM CTE_PAYABLE
    GROUP BY ledger_row_id, sub_name,ledger_code

    UNION ALL

  
    SELECT
        ledger_row_id,
        0 AS sort_order,
        referenceid,
        sub_name,
        branch_name,
      
        drAmount,
        crAmount,
        group_name,
        pnature,
        credit_period,
        ref_date,
        bill_date,
        bill_no,
        ref_type,
        on_account,
        isnull(ledger_code,'') as ledger_code,
		 isnull(oucode,'') as oucode,
		
		isnull(zone,'') as zone,
		 isnull(clusture,'') as clusture ,
		 isnull(division,'') as division,
        due_date,
        total_outstanding,
       
        no_due,
        age_0_30,
        age_31_60,
        age_61_90,
        age_91_120,
        age_121_150,
        age_151_180,
        age_181_360,
        plus_361
    FROM CTE_PAYABLE
) X
ORDER BY
    ledger_row_id,
    sort_order,
    referenceid;



  
END   