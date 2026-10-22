IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_lcm_register_detail_grid'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_lcm_register_detail_grid;
GO

CREATE PROCEDURE lgt_sp_lcm_register_detail_grid
(
    @sFromDate      DATE,
    @sToDate        DATE,
    @sFromBranches  VARCHAR(MAX),
    @sFromAreas     VARCHAR(MAX),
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
        coll_row_id        INT PRIMARY KEY,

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
    INSERT INTO #LCM_Register (coll_row_id)
    SELECT DISTINCT ch.row_id
    FROM dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
    INNER JOIN dbo.TBL_BRANCH br WITH (NOLOCK)
        ON ch.coll_from_br2site = br.row_id
    WHERE
        CONVERT(DATE, ch.create_dt) BETWEEN @sFromDate AND @sToDate
        AND EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromBranches, ',', 1)
            WHERE val = br.row_id
        )
        AND EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromAreas, ',', 1)
            WHERE val = ch.coll_to2area
        );

    /*============================================
      STEP 2 : BASIC LCM + BRANCH DATA
    ============================================*/
    UPDATE L
    SET
        L.lcm_no      = ch.coll_no,
        L.lcm_date    = CONVERT(DATE, ch.entry_date),
        L.entry_time  = ch.entry_date,
        L.from_branch = br.branch_name,
        L.std_frt     = ISNULL(ch.std_freight,0)
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    INNER JOIN dbo.TBL_BRANCH br WITH (NOLOCK)
        ON ch.coll_from_br2site = br.row_id;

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
    INNER JOIN dbo.TBL_COLL_DIRECT_DETAILS cd WITH (NOLOCK)
        ON cd.coll_details2coll_head = L.coll_row_id
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = cd.coll_lnk2lr_head
    INNER JOIN dbo.TBL_BUS_CUST bc1 WITH (NOLOCK)
        ON lr.lr_con2bc_cust = bc1.row_id
    INNER JOIN dbo.TBL_BUS_CUST bc2 WITH (NOLOCK)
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
    INNER JOIN dbo.TBL_COLL_DIRECT_DETAILS cd WITH (NOLOCK)
        ON cd.coll_details2coll_head = L.coll_row_id
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = cd.coll_lnk2lr_head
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
        L.vehilce_no      = ch.veh_no,
        L.vehilce_vendor  = bc.cust_name,
        L.driver          = ch.driver_name
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    INNER JOIN dbo.TBL_VEHICLE_TYPE vt WITH (NOLOCK)
        ON ch.coll_veh_type2vehicle_type = vt.row_id
    INNER JOIN dbo.TBL_BUS_CUST bc WITH (NOLOCK)
        ON ch.coll_vendor2bus_cust = bc.row_id;

    /*============================================
      STEP 6 : WEIGHT (LR DETAILS)
    ============================================*/
    UPDATE L
    SET L.total_wt = d.actwt
    FROM #LCM_Register L
    INNER JOIN (
        SELECT cd.coll_details2coll_head,
               SUM(ld.item_act_wt) actwt
        FROM dbo.TBL_COLL_DIRECT_DETAILS cd
        INNER JOIN dbo.tbl_lr_details ld
            ON ld.lr_details2lr_head = cd.coll_lnk2lr_head
        GROUP BY cd.coll_details2coll_head
    ) d ON d.coll_details2coll_head = L.coll_row_id;

    /*============================================
      STEP 7 : CHARGES
    ============================================*/
    UPDATE L
    SET
        L.basic_frt      = c.freight,
        L.advance        = c.advance,
        L.total_pur_chrg= c.other_charges,
        L.total_frt      = ISNULL(L.std_frt,0) + ISNULL(c.freight,0),
        L.bal_frt        = (ISNULL(L.std_frt,0) + ISNULL(c.freight,0))
                            - ISNULL(c.advance,0)
    FROM #LCM_Register L
    LEFT JOIN (
        SELECT
            coll_chrg_item2coll_head,
            SUM(CASE WHEN title = 'Freight' THEN amount ELSE 0 END) AS freight,
            SUM(CASE WHEN title = 'Advance' THEN amount ELSE 0 END) AS advance,
            SUM(CASE WHEN title NOT IN ('Advance','Balance','Freight') THEN amount ELSE 0 END) AS other_charges
        FROM dbo.vrpt_CollectionCharges WITH (NOLOCK)
        GROUP BY coll_chrg_item2coll_head
    ) c ON c.coll_chrg_item2coll_head = L.coll_row_id;

    /*============================================
      FINAL OUTPUT
    ============================================*/
    SELECT
    ISNULL(lcm_no,'')                                      AS lcm_no,
    ISNULL(CONVERT(VARCHAR(10), lcm_date, 120),'')        AS lcm_date,
    ISNULL(CONVERT(VARCHAR(8), entry_time, 108),'')       AS entry_time,   -- only time

    ISNULL(from_branch,'')                                AS from_branch,

    ISNULL(cn_no,'')                                      AS cn_no,
    ISNULL(CONVERT(VARCHAR(10), cn_date, 120),'')         AS cn_date,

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
    ISNULL(total_pur_chrg,0)                              AS total_pur_chrg,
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

