

CREATE OR ALTER PROCEDURE dbo.lgt_sp_drs_register_summary_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX)='',  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN
    SET NOCOUNT ON;


    CREATE TABLE #branch (
        branch_row_id INT PRIMARY KEY
    );

    INSERT INTO #branch
    SELECT CAST([val] AS INT)
    FROM dbo.fn_String_To_Table(@sFromBranches, ',', 1);

  
    CREATE TABLE #ts_ids (
        ts_head_id INT PRIMARY KEY
    );

    INSERT INTO #ts_ids (ts_head_id)
    SELECT DISTINCT th.row_id
    FROM dbo.TBL_TEMPOSHEET_HEAD th
	
    WHERE th.tdate >= @sFromDate
      AND th.tdate < DATEADD(DAY,1,@sToDate)
     
	 and (exists (select 1 from #branch b where b.branch_row_id=th.ts_from2branch) or @sFromBranches='')
  
    CREATE TABLE #final (
        ts_head_id INT PRIMARY KEY,
        ts_no VARCHAR(50),
        ts_date DATE,
        branch VARCHAR(100),

        gc_count INT default 0,
        gc_total_wt DECIMAL(18,3) default 0,

        user_name VARCHAR(100) ,
        ts_settlement_no VARCHAR(500) ,
        remarks VARCHAR(500)  ,
        vehicle_no VARCHAR(50) ,
        vehicle_vendor VARCHAR(200) ,

        ts_freight DECIMAL(18,2) default 0,
        ts_advance DECIMAL(18,2) default 0,
        ts_balance DECIMAL(18,2) default 0,
        ts_total DECIMAL(18,2) default 0
    );

   
    INSERT INTO #final (
        ts_head_id, ts_no, ts_date, branch,
        user_name, ts_settlement_no, remarks,
        vehicle_no, vehicle_vendor
    )
    SELECT distinct
        th.row_id,
        th.temposheet_no,
        th.tdate,
        br.branch_name,
        u.login_id,
        settlement_data.settlement_nos,
        th.remarks,
        vm.rto_no,
        ven.cust_name
    FROM #ts_ids ids
    INNER JOIN dbo.TBL_TEMPOSHEET_HEAD th
        ON th.row_id = ids.ts_head_id
    INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON th.row_id = td.ts_det2ts_head
    LEFT JOIN dbo.TBL_BRANCH br
        ON br.row_id = th.ts_from2branch
    LEFT JOIN dbo.TBL_USER u
        ON u.row_id = th.ts_create2user
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vm
        ON vm.row_id = th.ts_vehicle2vehicle
    LEFT JOIN dbo.TBL_BUS_CUST ven
        ON ven.row_id = vm.veh_vendor2account
    OUTER APPLY
    (
        SELECT STRING_AGG(x.settlement_no, ', ') AS settlement_nos
        FROM
        (
            SELECT DISTINCT CONVERT(VARCHAR(50), sh.settlement_no) AS settlement_no
            FROM dbo.TBL_settlement_detail sd
            INNER JOIN dbo.TBL_Settlement_Head sh
                ON sh.row_id = sd.set_for2st_head
            WHERE sd.set_for2ts_head = th.row_id
              AND NULLIF(LTRIM(RTRIM(sh.settlement_no)), '') IS NOT NULL
        ) x
    ) settlement_data;

    CREATE NONCLUSTERED INDEX IX_final_ts_head
        ON #final (ts_head_id);

  
    UPDATE f
    SET
        f.gc_count = x.gc_count,
        f.gc_total_wt = x.gc_total_wt
    FROM #final f
    INNER JOIN (
        SELECT
            td.ts_det2ts_head AS ts_head_id,
            COUNT(lr.lr_id) AS gc_count,
            SUM(ISNULL(lr.lr_total_weight,0)) AS gc_total_wt
        FROM dbo.TBL_TEMPOSHEET_DET td
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.ts_det2ts_head
        LEFT JOIN dbo.TBL_LR_HEAD lr
            ON lr.row_id = td.ts_det2lr_head
        GROUP BY td.ts_det2ts_head
    ) x ON x.ts_head_id = f.ts_head_id;

 
    UPDATE f
    SET
        f.ts_freight = c.freight,
        f.ts_advance = c.advance,
        f.ts_balance = c.balance
    FROM #final f
    INNER JOIN (
        SELECT
            pc.ts_purchase_chrg2ts_head,
            SUM(CASE WHEN ch.title = 'Freight' THEN pc.amount ELSE 0 END) AS freight,
            SUM(CASE WHEN ch.title = 'Advance' THEN pc.amount ELSE 0 END) AS advance,
            SUM(CASE WHEN ch.title = 'Balance' THEN pc.amount ELSE 0 END) AS balance
        FROM dbo.TBL_TS_PURCHASE_CHARGES pc
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = pc.ts_purchase_chrg2ts_head
        INNER JOIN dbo.TBL_CHRG_HEAD ch
            ON ch.row_id = pc.ts_purchase_chrg2chrg_head
        WHERE pc.amount <> 0
        GROUP BY pc.ts_purchase_chrg2ts_head
    ) c ON c.ts_purchase_chrg2ts_head = f.ts_head_id;

  
    UPDATE f
    SET f.ts_total = ISNULL(TRY_CONVERT(DECIMAL(18,2), g.gcamt), 0) 
    FROM #final f
    INNER JOIN (
        SELECT
            td.ts_det2ts_head AS ts_head_id,
            SUM(lc.amount) AS gcamt
        FROM dbo.TBL_TEMPOSHEET_DET td
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.ts_det2ts_head
        INNER JOIN dbo.TBL_LR_CHARGES lc
            ON lc.lr_chrg_item2lr_head = td.ts_det2lr_head
        WHERE lc.amount <> 0
          AND lc.lr_chrg_bp2app_elm <> '268435654'
        GROUP BY td.ts_det2ts_head
    ) g ON g.ts_head_id = f.ts_head_id;

	 declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT'); 
    
    SELECT 
	   ts_no ,
        format(ts_date,@sRwfDateFormat)  as ts_date ,
        branch ,

        gc_count ,
        gc_total_wt ,

        user_name  ,
        isnull(ts_settlement_no,'') as ts_settlement_no  ,
        isnull(remarks,'')  as remarks  ,
        vehicle_no  ,
        vehicle_vendor  ,

        ts_freight ,
        ts_advance ,
        ts_balance ,
       ts_freight as ts_total 
    FROM #final
    ORDER BY ts_no

END
GO

