IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_lcm_register_detail_grid'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_lcm_register_detail_grid;
GO
-- lgt_sp_lcm_register_detail_grid '2025-06-01','2026-06-24','-1','-1','0'
CREATE PROCEDURE lgt_sp_lcm_register_detail_grid
(
    @sFromDate      DATE,
    @sToDate        DATE,
    @sFromBranches  VARCHAR(MAX)='',
    @sFromAreas     VARCHAR(MAX)='',
    @sUseAllData    VARCHAR(10) = '0'
)
AS
BEGIN
    SET NOCOUNT ON;

    /*============================================
      STEP 0 : TEMP TABLE
    ============================================*/
    IF OBJECT_ID('tempdb..#LCM_Register') IS NOT NULL
        DROP TABLE #LCM_Register;

    CREATE TABLE #LCM_Register
    (
        coll_row_id        INT ,
		lr_row_id int PRIMARY KEY (coll_row_id, lr_row_id),

        lcm_no             VARCHAR(50),
        lcm_date           DATE,
        entry_time         DATETIME,
        from_branch        VARCHAR(150),
		
        cn_no              VARCHAR(50),
        cn_date            DATE,
        consignor          VARCHAR(200),
        consignee          VARCHAR(200),

        pincode            VARCHAR(10),
        coll_address       VARCHAR(300),
        coll_area          VARCHAR(150),

        distance           DECIMAL(10,2),

        vehicle_type       VARCHAR(100),
        vehilce_no         VARCHAR(50),
        vehilce_vendor     VARCHAR(200),
        driver             VARCHAR(150),

        total_wt           DECIMAL(18,3),

        std_frt            DECIMAL(18,2),
        basic_frt          DECIMAL(18,2),
        total_pur_chrg     DECIMAL(18,2),
        total_frt          DECIMAL(18,2),
        advance            DECIMAL(18,2),
        bal_frt            DECIMAL(18,2)
    );

    /*============================================
      STEP 1 : INSERT ONLY ROW IDS (FILTER ONCE)
    ============================================*/
    INSERT INTO #LCM_Register (coll_row_id,lr_row_id)
    SELECT DISTINCT ch.row_id, cd.ts_det2lr_head
    FROM dbo.TBL_FIRSTMILE_HEAD ch WITH (NOLOCK)
	inner join TBL_FIRSTMILE_DET   cd on cd.ts_det2ts_head=ch.row_id
    
    WHERE
        CONVERT(DATE, ch.tdate) BETWEEN @sFromDate AND @sToDate
        AND ( EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromBranches, ',', 1)
            WHERE val = ts_from2branch
        ) or @sFromBranches='' or @sFromBranches='-1')
        AND ( EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromAreas, ',', 1)
            WHERE val = ch.temofrom2area
        ) or @sFromAreas='' or @sFromAreas='-1');

    /*============================================
      STEP 2 : BASIC LCM + BRANCH DATA
    ============================================*/
    UPDATE L
    SET
        L.lcm_no      = ch.firstmile_no,
        L.lcm_date    = CONVERT(DATE, ch.tdate),
        L.entry_time  = ch.ttime,
        L.from_branch = br.branch_name
        
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_FIRSTMILE_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    left JOIN dbo.TBL_BRANCH br WITH (NOLOCK)
        ON ch.ts_from2branch = br.row_id;

    /*============================================
      STEP 3 : LR + PARTY DATA
    ============================================*/
    UPDATE L
    SET
        L.cn_no     = lr.lr_id,
        L.cn_date   = CONVERT(DATE, lr.creation_dt),

        L.consignor = CASE
                          WHEN bc2.cust_name = 'WALK IN'
                          THEN wp.walkinconsignor
                          ELSE bc2.cust_name
                      END,

        L.consignee = CASE
                          WHEN bc1.cust_name = 'WALK IN'
                          THEN wp.walkinconsignee
                          ELSE bc1.cust_name
                      END
    FROM #LCM_Register L
    
    left JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = l.lr_row_id
    left JOIN dbo.TBL_BUS_CUST bc1 WITH (NOLOCK)
        ON lr.lr_con2bc_cust = bc1.row_id
    left JOIN dbo.TBL_BUS_CUST bc2 WITH (NOLOCK)
        ON lr.lr_cor2bc_cust = bc2.row_id
    LEFT JOIN dbo.TBL_WALKIN_PARTY wp WITH (NOLOCK)
        ON wp._f_row_id = lr.row_id;

    /*============================================
      STEP 4 : ADDRESS + AREA
    ============================================*/
    UPDATE L
    SET
        L.pincode      = ar.pincode,
        L.coll_address = ad.line1 + ISNULL(' ' + ad.line2,''),
        L.coll_area    = ar.name
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_FIRSTMILE_DET cd WITH (NOLOCK)
        ON cd.ts_det2ts_head = L.coll_row_id
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = cd.ts_det2lr_head
    LEFT JOIN dbo.TBL_ADDRESS ad WITH (NOLOCK)
        ON lr.lr_del_addr2address = ad.row_id
    LEFT JOIN dbo.TBL_AREA ar WITH (NOLOCK)
        ON ad.address2area = ar.row_id;

    /*============================================
      STEP 5 : VEHICLE + DRIVER
    ============================================*/
    UPDATE L
    SET
        L.vehicle_type    = vt.type_id,
        L.vehilce_no      = v.rto_no ,
        L.vehilce_vendor  = bc.cust_name,
        L.driver          = ch.drivername
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_FIRSTMILE_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    INNER JOIN dbo.TBL_VEHICLE_MASTER v WITH (NOLOCK)
        ON ch.ts_vehicle2vehicle = v.row_id
		inner join TBL_VEHICLE_TYPE vt with (nolock) on vt.row_id=v.vehicle2vehicle_type
    INNER JOIN dbo.TBL_BUS_CUST bc WITH (NOLOCK)
        ON ch.vendor2bus_Cust = bc.row_id;

    /*============================================
      STEP 6 : WEIGHT (LR DETAILS)
    ============================================*/
    UPDATE L
    SET L.total_wt = d.actwt
    FROM #LCM_Register L
    INNER JOIN (
        SELECT cd.ts_det2ts_head,
               SUM(ld.item_act_wt) actwt
        FROM dbo.TBL_FIRSTMILE_DET cd
        INNER JOIN dbo.tbl_lr_details ld
            ON ld.lr_details2lr_head = cd.ts_det2lr_head
        GROUP BY cd.ts_det2ts_head
    ) d ON d.ts_det2ts_head = L.coll_row_id;

    /*============================================
      STEP 7 : CHARGES
    ============================================*/
    UPDATE L
    SET
        L.basic_frt      = c.freight,
        L.advance        = c.advance,
        L.total_pur_chrg= c.other_charges,
        L.total_frt      = ISNULL(L.std_frt,0) + ISNULL(c.freight,0),
        L.bal_frt        = (ISNULL(L.std_frt,0) + ISNULL(c.freight,0)-c.advance),
         L.std_frt     = c.freight
    FROM #LCM_Register L
    LEFT JOIN (
        SELECT
            ts_purchase_chrg2ts_head,
            SUM(CASE WHEN title = 'Freight' THEN amount ELSE 0 END) AS freight,
            SUM(CASE WHEN title = 'Advance' THEN amount ELSE 0 END) AS advance,
            SUM(CASE WHEN title NOT IN ('Advance','Balance','Freight') THEN amount ELSE 0 END) AS other_charges
        FROM dbo.TBL_FIRSTMILE_CHARGES  WITH (NOLOCK) inner join TBL_CHRG_HEAD ch on ch.row_id=ts_purchase_chrg2chrg_head
        GROUP BY ts_purchase_chrg2ts_head
    ) c ON c.ts_purchase_chrg2ts_head = L.coll_row_id;

    /*============================================
      FINAL OUTPUT
    ============================================*/

	 declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');

    SELECT
    ISNULL(lcm_no,'')                                      AS lcm_no,
    isnull(format(lcm_date,@sRwfDateFormat),'')      AS lcm_date,
   ISNULL(FORMAT(entry_time, 'hh:mm tt'), '') AS entry_time,   -- only time

    ISNULL(from_branch,'')                                AS from_branch,

    ISNULL(cn_no,'')                                      AS cn_no,
     isnull(format(cn_date,@sRwfDateFormat),'')          AS cn_date,

    ISNULL(consignor,'')                                  AS consignor,
    ISNULL(consignee,'')                                  AS consignee,

    ISNULL(pincode,'')                                    AS pincode,
    ISNULL(coll_address,'')                               AS coll_address,
    ISNULL(coll_area,'')                                  AS coll_area,

    ISNULL(distance,0)                                    AS distance,

    ISNULL(vehicle_type,'')                               AS vehicle_type,
    ISNULL(vehilce_no,'')                                 AS vehilce_no,
    ISNULL(vehilce_vendor,'')                             AS vehilce_vendor,
    ISNULL(driver,'')                                     AS driver,

    ISNULL(total_wt,0)                                    AS total_wt,

    ISNULL(std_frt,0)                                     AS std_frt,
    ISNULL(basic_frt,0)                                   AS basic_frt,
    ISNULL(std_frt,0)                              AS total_pur_chrg,
    ISNULL(total_frt,0)                                   AS total_frt,
    ISNULL(advance,0)                                     AS advance,
    ISNULL(bal_frt,0)                                     AS bal_frt
FROM #LCM_Register
ORDER BY
    lcm_date,
    lcm_no,
    cn_no;


END
GO

