
--lgt_SP_GetVoucherwiseClosingBalance_ALLdetails      268444851 , '11/01/2018','11/25/2025','' , 268436691
CREATE OR ALTER PROCEDURE [dbo].[lgt_SP_GetVoucherwiseClosingBalance_ALLdetails]
(
    @LedgerRowId INT=null,
    @FromDate  DATETIME=null,
    @ToDate  DATETIME=null,
    @DepartmentRowId INT=null,
    @GodownRowId VARCHAR(MAX)='',
	@nLoginUserRowId INT=null
)
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------------------------
    -- 0. element refs
    --------------------------------------------------------------------
    DECLARE @elm_ref_debit INT, @elm_ref_credit INT;
    SELECT TOP (1) @elm_ref_debit  = row_id FROM TBL_APP_LIST_ELM WITH (NOLOCK) WHERE elm_ref = 'debit';
    SELECT TOP (1) @elm_ref_credit = row_id FROM TBL_APP_LIST_ELM WITH (NOLOCK) WHERE elm_ref = 'Credit';

    --------------------------------------------------------------------
    -- 1. build #vgrpid (maingroup set for this ledger)
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#vgrpid') IS NOT NULL DROP TABLE #vgrpid;

    SELECT DISTINCT m.row_id
    INTO #vgrpid
    FROM TBL_MAINGROUP m WITH (NOLOCK)
    JOIN TBL_LEDGERS l WITH (NOLOCK) ON l.ledgers2maingroup = m.row_id
    WHERE l.row_id = @LedgerRowId
      AND m.row_id IN (268435519,268435422,268435427,268435436,168435518,168435519);  -- keep numeric values

    IF OBJECT_ID('tempdb..#vgrpid') IS NOT NULL
        CREATE CLUSTERED INDEX IX_vgrpid_rowid ON #vgrpid(row_id);

    DECLARE @directexp INT = ISNULL((SELECT COUNT(*) FROM #vgrpid), 0);

    --------------------------------------------------------------------
    -- 2. branch list (#lrb) - branches with specific branch_type2app_elm
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#lrb') IS NOT NULL DROP TABLE #lrb;

    SELECT row_id AS brrowid
    INTO #lrb
    FROM tbl_branch WITH (NOLOCK)
    WHERE branch_type2app_elm IN (268435524,268435525);

    CREATE INDEX IX_lrb_brrowid ON #lrb(brrowid);

    --------------------------------------------------------------------
    -- 3. vmaster rows inside date range & allowed branches (#vm_ledg)
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#vm_ledg') IS NOT NULL DROP TABLE #vm_ledg;

    SELECT DISTINCT v.row_id
    INTO #vm_ledg
    FROM tbl_vmaster v WITH (NOLOCK)
    JOIN #lrb lb WITH (NOLOCK) ON lb.brrowid = v.vmaster2branch
    WHERE CONVERT(date, v.vch_date) BETWEEN CONVERT(date, @FromDate) AND CONVERT(date, @ToDate);

    CREATE INDEX IX_vm_ledg_rowid ON #vm_ledg(row_id);

    --------------------------------------------------------------------
    -- 4. compute opening amount (@openingamt)
    --------------------------------------------------------------------
    DECLARE @openingamt FLOAT = 0;
    IF ISNULL(@GodownRowId,'') <> ''
    BEGIN
        SELECT @openingamt = ISNULL(SUM(ISNULL(amount,0)),0)
        FROM TBL_BRANCHLEDGER_OPENINIG v WITH (NOLOCK)
        JOIN #lrb lb WITH (NOLOCK) ON lb.brrowid = v.branch_ledger2branch
        WHERE v.branch_ledger2ledger = @LedgerRowId
          -- optionally add GODOWNID membership check here if needed
        ;
    END
    ELSE
    BEGIN
        SELECT @openingamt = ISNULL(sub_openbal,0)
        FROM TBL_LEDGERS WITH (NOLOCK)
        WHERE row_id = @LedgerRowId;
    END

    --------------------------------------------------------------------
    -- 5. compute opening debit/credit before @FromDate (respect directexp logic)
    --------------------------------------------------------------------
    DECLARE @OpeningDebit FLOAT = 0, @OpeningCredit FLOAT = 0;

    IF @directexp > 0
    BEGIN
        -- include only > '2017-03-31' up to @FromDate-1
        SELECT
            @OpeningDebit  = ISNULL(SUM(CASE WHEN vch.vch_amt_type2app_elm = @elm_ref_debit THEN vch.amount END),0),
            @OpeningCredit = ISNULL(SUM(CASE WHEN vch.vch_amt_type2app_elm = @elm_ref_credit THEN vch.amount END),0)
        FROM dbo.TBL_VOUCHER_DETAIL vch WITH (NOLOCK)
        JOIN dbo.TBL_VMASTER vm WITH (NOLOCK) ON vm.row_id = vch.voucherdetail2vmaster
        JOIN #lrb lb WITH (NOLOCK) ON lb.brrowid = vm.vmaster2branch
        WHERE vch.voucherdetail2ledgers = @LedgerRowId
          AND CONVERT(date, vm.vch_date) < CONVERT(date, @FromDate)
          AND CONVERT(date, vm.vch_date) > '2017-03-31'
          AND vch.amount IS NOT NULL;
    END
    ELSE
    BEGIN
        SELECT
            @OpeningDebit  = ISNULL(SUM(CASE WHEN vch.vch_amt_type2app_elm = @elm_ref_debit THEN vch.amount END),0),
            @OpeningCredit = ISNULL(SUM(CASE WHEN vch.vch_amt_type2app_elm = @elm_ref_credit THEN vch.amount END),0)
        FROM dbo.TBL_VOUCHER_DETAIL vch WITH (NOLOCK)
        JOIN dbo.TBL_VMASTER vm WITH (NOLOCK) ON vm.row_id = vch.voucherdetail2vmaster
        JOIN dbo.TBL_LEDGERS led WITH (NOLOCK) ON led.row_id = vch.voucherdetail2ledgers
        JOIN #lrb lb WITH (NOLOCK) ON lb.brrowid = vm.vmaster2branch
        WHERE vch.voucherdetail2ledgers = @LedgerRowId
          AND CONVERT(date, vm.vch_date) < CONVERT(date, @FromDate)
          AND led.ledgers2maingroup NOT IN (SELECT row_id FROM #vgrpid)
          AND vch.amount IS NOT NULL;
    END

    SET @openingamt = ISNULL(@openingamt,0) + ISNULL(@OpeningDebit,0) - ISNULL(@OpeningCredit,0);

    --------------------------------------------------------------------
    -- 6. Build transactions table (#Trx) for date range (D1..D2) using #vm_ledg
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#Trx') IS NOT NULL DROP TABLE #Trx;

    SELECT
        v.row_id            AS v_row_id,
        v.vch_date          AS vch_date,
        v.series_id         AS vchno,
        VT.vt_name          AS vchtype,
        v.vch_remarks       AS vchremarks,
        v.infavour          AS infavour,
        v.chqno             AS chqno,
        v.chqdate           AS chqdate,
        v.doc_num           AS doc_num,
        Br.Branch_Name      AS BranchName,
        v.vmaster2branch,
        v.vmaster2busdept,
        v.vch_createdfor2bus_acc,
        l.voucherdetail2ledgers AS lid,
        led.sub_name        AS LedgerName,
        led.sub_openbal     AS sub_openbal,
        -- Debit / Credit as separate columns
        CASE WHEN l.vch_amt_type2app_elm = @elm_ref_debit  THEN l.amount ELSE 0 END AS Debit,
        CASE WHEN l.vch_amt_type2app_elm = @elm_ref_credit THEN l.amount ELSE 0 END AS Credit,
        -- Opposite ledger name (same approach as original)
        (
            SELECT TOP 1 led2.sub_name
            FROM TBL_VOUCHER_DETAIL d2 WITH (NOLOCK)
            JOIN TBL_LEDGERS led2 WITH (NOLOCK) ON d2.voucherdetail2ledgers = led2.row_id
            WHERE d2.voucherdetail2vmaster = l.voucherdetail2vmaster
              AND d2.voucherdetail2ledgers <> l.voucherdetail2ledgers
              AND d2.vch_amt_type2app_elm <> l.vch_amt_type2app_elm
        ) AS OppsitLedgerName,
        led.sub_name AS sub_name,
        CASE WHEN ISNULL(v.create_date,'') = '' THEN v.vch_date ELSE v.create_date END AS create_date,
        ROW_NUMBER() OVER (ORDER BY v.vch_date, v.row_id) AS SortRowId
    INTO #Trx
    FROM dbo.TBL_VMASTER v WITH (NOLOCK)
    JOIN dbo.TBL_VOUCHER_DETAIL l WITH (NOLOCK) ON v.row_id = l.voucherdetail2vmaster
    JOIN dbo.TBL_LEDGERS led WITH (NOLOCK) ON l.voucherdetail2ledgers = led.row_id
    JOIN dbo.TBL_VOUCHERTYPE VT WITH (NOLOCK) ON v.vmaster2vouchertype = VT.row_id
    JOIN dbo.TBL_BRANCH Br WITH (NOLOCK) ON v.vmaster2branch = Br.row_id
    JOIN #vm_ledg vml WITH (NOLOCK) ON vml.row_id = v.row_id
    WHERE l.voucherdetail2ledgers =@LedgerRowId
      AND l.amount <> 0
    ORDER BY l.voucherdetail2ledgers, v.vch_date, v.row_id;

    CREATE INDEX IX_Trx_lid_date ON #Trx(lid, vch_date, v_row_id);

    --------------------------------------------------------------------
    -- 7. Compute running net (Debit - Credit) and opening per row using window functions
    --    OpeningForRow = @openingamt + SUM(Debit-Credit) OVER (ROWS UNBOUNDED PRECEDING TO 1 PRECEDING)
    --    Closing = @openingamt + SUM(Debit-Credit) OVER (UNBOUNDED PRECEDING TO CURRENT ROW)
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#Result') IS NOT NULL DROP TABLE #Result;

    SELECT
        t.v_row_id     AS row_id,
        t.vch_date,
        t.vchno,
        t.vchtype,
        t.vchremarks,
        t.infavour,
        t.chqno,
        t.chqdate,
        t.doc_num,
        t.BranchName,
        t.vmaster2branch,
        t.vmaster2busdept,
        t.vch_createdfor2bus_acc,
        t.lid,
        t.LedgerName,
        -- Opening per row: opening before this row (NULL -> use @openingamt)
        ISNULL(
            ROUND(
                (@openingamt + 
                 ISNULL(
                    SUM(t.Debit - t.Credit) 
                    OVER (ORDER BY t.vch_date, t.v_row_id
                          ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
                 ,0)
                ), 2
            ), ROUND(@openingamt,2)
        ) AS opening,
        ROUND(t.Credit,2)  AS Credit,
        ROUND(t.Debit,2)   AS Debit,
        -- Closing for the row
      CAST(
    @openingamt + SUM(t.Debit - t.Credit) 
          OVER (ORDER BY t.vch_date, t.v_row_id
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)

AS NUMERIC(38,2)) AS closing,
        t.OppsitLedgerName AS oppsitLedName,
        t.sub_name,
        t.create_date,
        t.SortRowId AS sortrowid
    INTO #Result
    FROM #Trx t;

    CREATE INDEX IX_Result_lid_sort ON #Result(lid, vch_date, row_id);

    --------------------------------------------------------------------
    -- 8. Final SELECT - same columns as original @TotalTable + Closingwithtype
    --------------------------------------------------------------------
    SELECT
        row_id,
        vch_date   AS [Date],
        vchno [VchNo],
        vchtype [Type],
        vchremarks Remark,
        infavour,
        chqno,
        chqdate,
        doc_num,
        BranchName as Branch,
        vmaster2branch,
        vmaster2busdept,
        vch_createdfor2bus_acc,
        lid,
        LedgerName,
        opening,
        Credit,
        Debit,
        closing,
        oppsitLedName Particular,
        sub_name,
        create_date,
        sortrowid,
        CAST(ABS(closing) AS VARCHAR(100)) + ' ' + CASE WHEN closing >= 0 THEN 'Dr.' ELSE 'Cr' END AS Balance
    FROM #Result
    ORDER BY sortrowid;

    --------------------------------------------------------------------
    -- Cleanup
    --------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#Trx') IS NOT NULL DROP TABLE #Trx;
    IF OBJECT_ID('tempdb..#Result') IS NOT NULL DROP TABLE #Result;
    IF OBJECT_ID('tempdb..#vm_ledg') IS NOT NULL DROP TABLE #vm_ledg;
    IF OBJECT_ID('tempdb..#lrb') IS NOT NULL DROP TABLE #lrb;
    IF OBJECT_ID('tempdb..#vgrpid') IS NOT NULL DROP TABLE #vgrpid;

END
GO
