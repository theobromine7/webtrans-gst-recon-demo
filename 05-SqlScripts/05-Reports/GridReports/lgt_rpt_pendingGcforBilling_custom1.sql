ALTER PROCEDURE [dbo].[lgt_rpt_pendingGcforBilling_custom1] --lgt_rpt_pendingGcforBilling_custom1 '06-01-2026','06-30-2026'
    @FromDate      DATETIME,
    @ToDate        DATETIME,
    @PayType       VARCHAR(MAX) = '',
    @billing_party VARCHAR(MAX) = '',
    @tobranch      VARCHAR(MAX) = ''
AS
BEGIN
    SET NOCOUNT ON;

    ------------------------------------------------------------------
    -- 1. Declarations
    ------------------------------------------------------------------
    DECLARE @startproc  DATETIME = GETDATE();
    DECLARE @endproc    DATETIME;
    DECLARE @time       INT;
    DECLARE @todaydate  DATETIME = GETDATE();
    DECLARE @Sp_Name    VARCHAR(100) = 'GCPendingFor Billing-lgt_rpt_pendingGcforBilling"';

    -- Pre-compute date range as DATETIME once (avoids per-row CONVERT)
    DECLARE @StartDt DATETIME = CAST(@FromDate AS DATE);
    DECLARE @EndDt   DATETIME = DATEADD(DAY, 1, CAST(@ToDate AS DATE));

    -- Pre-compute empty-string flags (avoids repeated ISNULL per row)
    DECLARE @AllBranches      BIT = CASE WHEN ISNULL(@tobranch,      '') = '' THEN 1 ELSE 0 END;
    DECLARE @AllPayTypes      BIT = CASE WHEN ISNULL(@PayType,       '') = '' OR @PayType       = '0' THEN 1 ELSE 0 END;
    DECLARE @AllBillingParty  BIT = CASE WHEN ISNULL(@billing_party, '') = '' OR @billing_party = '0' THEN 1 ELSE 0 END;

    ------------------------------------------------------------------
    -- 2. Pre-materialise filter lists into indexed temp tables
    --    (replaces per-row fn_String_To_Table EXISTS subqueries)
    ------------------------------------------------------------------
    CREATE TABLE #branch (branch_row_id INT PRIMARY KEY);
    IF @AllBranches = 0
        INSERT INTO #branch
        SELECT CAST([val] AS INT)
        FROM dbo.fn_String_To_Table(@tobranch, ',', 1);

    CREATE TABLE #paytype (elm_ref VARCHAR(100) PRIMARY KEY);
    IF @AllPayTypes = 0
        INSERT INTO #paytype
        SELECT [val]
        FROM dbo.fn_String_To_Table(@PayType, ',', 1);

    CREATE TABLE #billingparty (bc_cust_id INT PRIMARY KEY);
    IF @AllBillingParty = 0
        INSERT INTO #billingparty
        SELECT CAST([val] AS INT)
        FROM dbo.fn_String_To_Table(@billing_party, ',', 1);

    ------------------------------------------------------------------
    -- 3. LRs pending GC billing
    --    Collapsed UNION ALL + outer GROUP BY into single INSERT with
    --    IGNORE_DUP_KEY to avoid expensive sort/distinct pass
    ------------------------------------------------------------------
    CREATE TABLE #gcpendbilling (lrrowid INT PRIMARY KEY WITH (IGNORE_DUP_KEY = ON));

    -- Leg A: has non-zero BOOKING_BP charge, not yet challaned
    INSERT INTO #gcpendbilling
    SELECT lrh.row_id
    FROM dbo.TBL_LR_HEAD lrh WITH (NOLOCK)
    INNER JOIN dbo.TBL_LR_CHARGES lc WITH (NOLOCK)
        ON lrh.row_id = lc.lr_chrg_item2lr_head
    LEFT OUTER JOIN TBL_APP_LIST_ELM al WITH (NOLOCK)
        ON al.row_id = lc.lr_chrg_bp2app_elm
    LEFT OUTER JOIN TBL_CHALLEN_details_SALES chd WITH (NOLOCK)
        ON chd.chal_for2challr_head = lrh.row_id
    WHERE ISNULL(lc.lr_chrg_challan2challen, 0) = 0
      AND chd.chal_for2challr_head IS NULL
      AND lc.amount <> 0
      AND ISNULL(al.elm_ref, 'BOOKING_BP') = 'BOOKING_BP';

    -- Leg B: TBB payment type, no BOOKING_BP charge row at all, not challaned
    INSERT INTO #gcpendbilling
    SELECT lrh.row_id
    FROM dbo.TBL_LR_HEAD lrh WITH (NOLOCK)
    LEFT OUTER JOIN TBL_CHALLEN_details_SALES chd WITH (NOLOCK)
        ON chd.chal_for2challr_head = lrh.row_id
    WHERE chd.chal_for2challr_head IS NULL
      AND lrh.lr_payment_type2app_elm IN (268435462)
      AND NOT EXISTS (
          SELECT 1
          FROM TBL_LR_CHARGES lc WITH (NOLOCK)
          INNER JOIN TBL_APP_LIST_ELM al WITH (NOLOCK)
              ON al.row_id = lc.lr_chrg_bp2app_elm
          WHERE al.elm_ref = 'BOOKING_BP'
            AND lc.lr_chrg_item2lr_head = lrh.row_id
      );
    -- IGNORE_DUP_KEY silently skips rows already inserted by Leg A
    -- so no DISTINCT/GROUP BY needed

    ------------------------------------------------------------------
    -- 4. Core LR set — filtered, with all required joins
    --    ROW_NUMBER replaces DISTINCT to pick one row per LR
    --    when GDM/LHS joins produce multiple rows per LR
    ------------------------------------------------------------------
    CREATE TABLE #tlrbilling (
        lrrowid      INT PRIMARY KEY,
        lr_id        NVARCHAR(20),
        creation_dt  DATE,
        grand_total  FLOAT,
        party        NVARCHAR(200),
        supplier     NVARCHAR(200),
        sms_no1      NVARCHAR(50),
        sms_no2      NVARCHAR(50),
        Vehicle      NVARCHAR(50),
        frombr       NVARCHAR(100),
        tobr         NVARCHAR(100),
        productname  NVARCHAR(100)
    );

    INSERT INTO #tlrbilling
    SELECT
        lrh.row_id,
        lrh.LR_ID,
        lrh.creation_dt,
        lrh.grand_total,
        billparty.cust_name,
        supplier.cust_name,
        supplier.phone_nos,
        supplier.cell_no,
        vm.rto_no,
        OriginArea.name,
        tocity.city_name,
        vt.type_id
    FROM (
        -- ROW_NUMBER deduplicates the LHS/GDM fan-out before joining
        -- so the outer query sees exactly one row per LR
        SELECT
            lrh.row_id,
            lrh.LR_ID,
            CAST(lrh.creation_dt AS DATE) as creation_dt,
            lrh.grand_total,
            lrh.lr_billingparty2bc_cust,
            lrh.lr_vehicle2vehicle,
            lrh.lr_vehicle_type2app_elm,
            lrh.lr_tocity,
            lrh.lr_colled_at2area,
            lrh.lr_frm2branch,
            lrh.lr_payment_type2app_elm,
            gdmd.gdm_det2gdm_head,
            lhsh.lhs_veh_vendor2bus_cust,
            ROW_NUMBER() OVER (
                PARTITION BY lrh.row_id
                ORDER BY lhsh.row_id DESC   -- prefer latest LHS if multiple
            ) AS rn
        FROM tbl_lr_head lrh WITH (NOLOCK)
        INNER JOIN #gcpendbilling pend ON pend.lrrowid = lrh.row_id
        INNER JOIN TBL_APP_LIST_ELM pay WITH (NOLOCK)
            ON pay.row_id = lrh.lr_payment_type2app_elm
        LEFT JOIN TBL_GDM_DETAILS gdmd  WITH (NOLOCK) ON gdmd.lr_dispatched2lr_head = lrh.row_id
        LEFT JOIN TBL_LHS_DET lhsdet    WITH (NOLOCK) ON lhsdet.lhs_gdm2gdm_head = gdmd.gdm_det2gdm_head
        LEFT JOIN TBL_LHS_HEAD lhsh     WITH (NOLOCK) ON lhsh.row_id = lhsdet.lhs_det2lhs_head
        WHERE lrh.creation_dt >= @StartDt      -- index-seekable range
          AND lrh.creation_dt <  @EndDt
          AND (@AllBranches = 1 OR EXISTS (
                SELECT 1 FROM #branch b WHERE b.branch_row_id = lrh.lr_frm2branch))
          AND (@AllPayTypes = 1 OR EXISTS (
                SELECT 1 FROM #paytype pt WHERE pt.elm_ref = pay.elm_ref))
          AND (@AllBillingParty = 1 OR EXISTS (
                SELECT 1 FROM #billingparty bp WHERE bp.bc_cust_id = lrh.lr_billingparty2bc_cust))
    ) lrh
    -- all lookup joins happen AFTER dedup — much less work
    LEFT JOIN TBL_BUS_CUST billparty  WITH (NOLOCK) ON billparty.row_id = lrh.lr_billingparty2bc_cust
    LEFT JOIN TBL_VEHICLE_MASTER vm   WITH (NOLOCK) ON lrh.lr_vehicle2vehicle = vm.row_id
    LEFT JOIN TBL_VEHICLE_TYPE vt     WITH (NOLOCK) ON lrh.lr_vehicle_type2app_elm = vt.row_id
    LEFT JOIN TBL_CITY tocity         WITH (NOLOCK) ON lrh.lr_tocity = tocity.row_id
    LEFT JOIN TBL_AREA OriginArea     WITH (NOLOCK) ON lrh.lr_colled_at2area = OriginArea.row_id
    LEFT JOIN TBL_BUS_CUST supplier   WITH (NOLOCK) ON lrh.lhs_veh_vendor2bus_cust = supplier.row_id
    WHERE lrh.rn = 1;   -- keep only one row per LR

    ------------------------------------------------------------------
    -- 5. Final result set
    ------------------------------------------------------------------
    SELECT
        ISNULL(lrrowid,     0)  AS lrrowid,
        ISNULL(lr_id,      '')  AS lr_id,
		ISNULL(CONVERT(VARCHAR(10), creation_dt, 105), '')  AS lr_date,
        ISNULL(party,      '')  AS party,
        ISNULL(supplier,   '')  AS supplier,
        ISNULL(sms_no1,    '')  AS sms_no1,
        ISNULL(sms_no2,    '')  AS sms_no2,
        ISNULL(Vehicle,    '')  AS Vehicle,
        ISNULL(frombr,     '')  AS frombr,
        ISNULL(tobr,       '')  AS tobr,
        ISNULL(productname,'')  AS productname,
        ISNULL(grand_total, 0)  AS frieght,
        0                       AS addamt,
        ISNULL(grand_total, 0)  AS netvalue
    FROM #tlrbilling 
	ORDER BY creation_dt;

    ------------------------------------------------------------------
    -- 6. Cleanup
    ------------------------------------------------------------------
    DROP TABLE #branch;
    DROP TABLE #paytype;
    DROP TABLE #billingparty;
    DROP TABLE #gcpendbilling;
    DROP TABLE #tlrbilling;

    SET NOCOUNT OFF;

    SELECT @endproc = GETDATE();
    SELECT @time = DATEDIFF(SECOND, @startproc, @endproc);
    INSERT INTO storeprocedure_time VALUES (@Sp_Name, @startproc, @endproc, @todaydate, @time);
END
GO