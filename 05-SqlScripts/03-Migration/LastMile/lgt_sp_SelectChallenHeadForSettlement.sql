if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChallenHeadForSettlement') and type = 'P')
begin
   drop procedure lgt_sp_SelectChallenHeadForSettlement;
end

go       
  -- lgt_sp_SelectChallenHeadForSettlement 200,'%0100000009%','%%','',536872878,'',-1
 /*
   Performance-only version of lgt_sp_SelectChallenHeadForSettlement.
   The LR and branch filters are materialized first. This prevents the
   partial-settlement checks from being evaluated for unrelated challans.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_SelectChallenHeadForSettlement
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @sLoginBranchRowId INT,
    @sCustRowId VARCHAR(15) = '',
    @AssigneeRowid INT = -1
)
AS
BEGIN TRY
    SET NOCOUNT ON;

    IF @sUserSearchText = '%'
        SET @nTopRows = 6000;

    DECLARE
        @sErrMsg NVARCHAR(1000),
        @nErrServ SMALLINT,
        @nErrState SMALLINT,
        @Paymentstatus INT,
        @SETTLED INT,
        @LGT_IS_PARTIAL_CS INT = 0,
        @ControllingBrWiseLR INT,
        @PartialCsBaseSettlementRowId INT = 0,
        @LoginBranchControlingbranch VARCHAR(15) = '',
        @ExactLrId VARCHAR(30) = NULL,
        @UseExactLrSearch BIT = 0;

    /*
       The combo sends a full LR search as '%<LR number>%'.  For that common
       case, use an equality predicate so SQL Server can seek the LR-ID index.
       Inputs containing an internal LIKE wildcard stay on the original LIKE
       behavior, so partial searches continue to work.
    */
    IF LEN(@sUserSearchText) > 2
       AND LEFT(@sUserSearchText, 1) = '%'
       AND RIGHT(@sUserSearchText, 1) = '%'
       AND CHARINDEX('%', SUBSTRING(@sUserSearchText, 2, LEN(@sUserSearchText) - 2)) = 0
       AND CHARINDEX('_', SUBSTRING(@sUserSearchText, 2, LEN(@sUserSearchText) - 2)) = 0
       AND CHARINDEX('[', SUBSTRING(@sUserSearchText, 2, LEN(@sUserSearchText) - 2)) = 0
    BEGIN
        SET @ExactLrId = SUBSTRING(@sUserSearchText, 2, LEN(@sUserSearchText) - 2);
        SET @UseExactLrSearch = 1;
    END;

    SELECT @LGT_IS_PARTIAL_CS = ISNULL(TRY_CONVERT(INT, def_value), 0)
    FROM dbo.TBL_APP_CONFIG_VAR WITH (NOLOCK)
    WHERE var_name = 'LGT_IS_PARTIAL_CS';

    SELECT TOP (1) @Paymentstatus = row_id
    FROM dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
    WHERE elm_ref = 'CREDIT';

    SELECT @SETTLED = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS', 'SETTLED');

    SELECT @ControllingBrWiseLR = TRY_CONVERT(INT, def_value)
    FROM dbo.tbl_app_config_var WITH (NOLOCK)
    WHERE var_name = 'ControllingBrWiseLR_inCS';

    /* Read once instead of once per challan inside the correlated predicate. */
    SELECT TOP (1) @PartialCsBaseSettlementRowId = ISNULL(TRY_CONVERT(INT, def_value), 0)
    FROM dbo.TBL_APP_CONFIG_VAR WITH (NOLOCK)
    WHERE var_name = 'LGT_PARTIAL_CS_BASE_SETTLEMENT_ROWID';

    IF @ControllingBrWiseLR = 1
    BEGIN
        SELECT @LoginBranchControlingbranch = rep_branch2branch
        FROM dbo.tbl_branch WITH (NOLOCK)
        WHERE row_id = @sLoginBranchRowId;
    END
    ELSE
        SET @LoginBranchControlingbranch = '1';

    /*
       The prior query joined challans first.  SQL Server could therefore run
       dbo.lgt_fn_challan_lr_pending_amount for many non-matching challans.
       Restricting LR rows here retains the same LIKE search behavior,
       including searches such as '%2610900003%'.
    */
    CREATE TABLE #EligibleLr
    (
        lr_row_id INT NOT NULL PRIMARY KEY,
        lr_id VARCHAR(200) NULL,
        lr_con2bc_cust INT NULL
    );

    IF @ControllingBrWiseLR = 0
    BEGIN
        INSERT INTO #EligibleLr (lr_row_id, lr_id, lr_con2bc_cust)
        SELECT LH.row_id, LH.lr_id, LH.lr_con2bc_cust
        FROM dbo.tbl_lr_head AS LH WITH (NOLOCK)
        WHERE
            (
                (@UseExactLrSearch = 1 AND LH.lr_id = @ExactLrId)
                OR
                (@UseExactLrSearch = 0 AND LH.lr_id LIKE @sUserSearchText)
            )
          AND LH.lr_current_br2site = @sLoginBranchRowId
        OPTION (RECOMPILE);
    END
    ELSE
    BEGIN
        INSERT INTO #EligibleLr (lr_row_id, lr_id, lr_con2bc_cust)
        SELECT LH.row_id, LH.lr_id, LH.lr_con2bc_cust
        FROM dbo.tbl_lr_head AS LH WITH (NOLOCK)
        INNER JOIN dbo.tbl_branch AS D WITH (NOLOCK)
            ON D.row_id = LH.lr_to2branch
        INNER JOIN dbo.tbl_branch AS CB WITH (NOLOCK)
            ON CB.row_id = LH.lr_current_br2site
        WHERE
            (
                (@UseExactLrSearch = 1 AND LH.lr_id = @ExactLrId)
                OR
                (@UseExactLrSearch = 0 AND LH.lr_id LIKE @sUserSearchText)
            )
          AND D.rep_branch2branch = CB.rep_branch2branch
          AND CB.rep_branch2branch = @LoginBranchControlingbranch
        OPTION (RECOMPILE);
    END;

    /* First identify only challans that satisfy the non-settlement filters. */
    CREATE TABLE #CandidateChallan
    (
        Code INT NOT NULL PRIMARY KEY
    );

    INSERT INTO #CandidateChallan (Code)
    SELECT DISTINCT CH.row_id
    FROM #EligibleLr AS EL
    INNER JOIN dbo.TBL_CHALLEN_DETAILS_SALES AS CHD WITH (NOLOCK)
        ON CHD.chal_for2challr_head = EL.lr_row_id
    INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS CH WITH (NOLOCK)
        ON CH.row_id = CHD.chal_for2chal_head
    WHERE ISNULL(CH.isfinal, 0) = 1
      AND CH.receiptmode2AppElm = @Paymentstatus
      AND ISNULL(CH.chal_status, 0) <> @SETTLED
      AND (@sCustRowId = '' OR ISNULL(CH.chal_for2bus_cust, EL.lr_con2bc_cust) = @sCustRowId)
      AND (@AssigneeRowid = -1 OR CH.assigne2contact = @AssigneeRowid)
    OPTION (RECOMPILE);

    CREATE TABLE #AllowedChallan
    (
        Code INT NOT NULL PRIMARY KEY
    );

    IF @LGT_IS_PARTIAL_CS = 0
    BEGIN
        INSERT INTO #AllowedChallan (Code)
        SELECT Code
        FROM #CandidateChallan;
    END
    ELSE
    BEGIN
        /*
           This is the set-based equivalent of
           dbo.lgt_fn_challan_lr_pending_amount(CH.row_id, NULL, NULL).
           It preserves the original header-level pending calculation while
           eliminating one scalar-function execution per candidate challan.
        */
        CREATE TABLE #InvoiceTotals
        (
            Code INT NOT NULL PRIMARY KEY,
            invoice_amount DECIMAL(19,4) NOT NULL
        );

        INSERT INTO #InvoiceTotals (Code, invoice_amount)
        SELECT
            CD.chal_for2chal_head,
            CONVERT(DECIMAL(19,4), SUM
            (
                ISNULL(CD.CSAmount, 0) + ISNULL(CD.CGST, 0) +
                ISNULL(CD.SGST, 0) + ISNULL(CD.IGST, 0)
            ))
        FROM dbo.TBL_CHALLEN_DETAILS_SALES AS CD WITH (NOLOCK)
        INNER JOIN #CandidateChallan AS CC
            ON CC.Code = CD.chal_for2chal_head
        GROUP BY CD.chal_for2chal_head;

        CREATE TABLE #SettlementTotals
        (
            Code INT NOT NULL PRIMARY KEY,
            settled_amount DECIMAL(19,4) NOT NULL,
            has_other_final_payment BIT NOT NULL,
            has_open_settlement BIT NOT NULL
        );

        INSERT INTO #SettlementTotals
        (
            Code,
            settled_amount,
            has_other_final_payment,
            has_open_settlement
        )
        SELECT
            CC.Code,
            CONVERT(DECIMAL(19,4), SUM(CASE
                WHEN SH.row_id > @PartialCsBaseSettlementRowId
                 AND ISNULL(SH.isFinal, 0) = 1
                 AND ISNULL(SD.is_cancel, 0) = 0
                 AND ISNULL(SD.payment_status2app_elm, 0) <> ISNULL(@Paymentstatus, -1)
                THEN ISNULL(SD.Total_Received_Amount, 0) + ISNULL(SD.TDS, 0) + ISNULL(SD.Deduction, 0)
                ELSE 0
            END)),
            CONVERT(BIT, MAX(CASE
                WHEN SH.row_id > @PartialCsBaseSettlementRowId
                 AND ISNULL(SH.isFinal, 0) = 1
                 AND ISNULL(SD.is_cancel, 0) = 0
                 AND ISNULL(SD.payment_status2app_elm, 0) <> ISNULL(@Paymentstatus, -1)
                THEN 1 ELSE 0
            END)),
            CONVERT(BIT, MAX(CASE
                WHEN SD.challen2challen_head IS NOT NULL
                 AND ISNULL(SH.isFinal, 0) = 0
                 AND ISNULL(SD.is_cancel, 0) = 0
                THEN 1 ELSE 0
            END))
        FROM #CandidateChallan AS CC
        LEFT JOIN dbo.TBL_SETTLEMENT_DETAIL AS SD
            ON SD.challen2challen_head = CC.Code
        LEFT JOIN dbo.TBL_SETTLEMENT_HEAD AS SH
            ON SH.row_id = SD.set_for2st_head
        GROUP BY CC.Code;

        INSERT INTO #AllowedChallan (Code)
        SELECT CC.Code
        FROM #CandidateChallan AS CC
        INNER JOIN #InvoiceTotals AS IT
            ON IT.Code = CC.Code
        INNER JOIN #SettlementTotals AS ST
            ON ST.Code = CC.Code
        WHERE (ST.has_other_final_payment = 0 OR IT.invoice_amount > ST.settled_amount)
          AND ST.has_open_settlement = 0;
    END;

    CREATE TABLE #aChallenRowIds
    (
        Code INT,
        Text VARCHAR(MAX),
        ModeOfPayment_Code INT,
        ModeOfPayment_Text VARCHAR(200),
        InvoiceNo VARCHAR(200),
        LRRowID INT,
        transaction_id VARCHAR(200),
        transaction_date DATETIME2,
        total_amount FLOAT,
        Total_Received_Amount FLOAT,
        TDS FLOAT,
        Deduction FLOAT,
        DeductionReason VARCHAR(2),
        BankName_Text VARCHAR(200),
        lrid VARCHAR(200),
        BankName_Code INT,
        CGST FLOAT,
        IGST FLOAT,
        SGST FLOAT,
        WithoutGSTtotal_amount FLOAT,
        _f_row_id INT,
        _f_obj_id INT,
        Assignee_Code INT,
        Assignee_Text VARCHAR(300)
    );

    INSERT INTO #aChallenRowIds
    (
        Code, Text, ModeOfPayment_Code, ModeOfPayment_Text, InvoiceNo, LRRowID,
        transaction_id, transaction_date, total_amount, Total_Received_Amount,
        TDS, Deduction, DeductionReason, BankName_Text, lrid, BankName_Code,
        CGST, IGST, SGST, WithoutGSTtotal_amount, _f_row_id, _f_obj_id,
        Assignee_Code, Assignee_Text
    )
    SELECT
        CH.row_id,
        EL.lr_id,
        CH.receiptmode2AppElm,
        PaymentMode.Name,
        CH.challen_id,
        EL.lr_row_id,
        CH.transaction_id,
        CH.transaction_date,
        ISNULL(CH.total_amount, 0) + ISNULL(CH.CGST, 0) + ISNULL(CH.IGST, 0) + ISNULL(CH.SGST, 0),
        ISNULL(CH.Total_Received_Amount, 0),
        CH.TDS,
        CH.Deduction,
        '',
        ISNULL(L.sub_name, ''),
        EL.lr_id,
        CASE
            WHEN L.row_id = NULL THEN -1
            WHEN L.row_id = 0 THEN -1
            WHEN L.row_id > 0 THEN L.row_id
        END,
        ISNULL(CH.CGST, 0),
        ISNULL(CH.IGST, 0),
        ISNULL(CH.SGST, 0),
        ISNULL(CH.total_amount, 0),
        CH._f_row_id,
        CH._f_obj_id,
        C.row_id,
        ISNULL(C.fname, '') + ' ' + ISNULL(C.lname, '')
    FROM #AllowedChallan AS AC
    INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS CH WITH (NOLOCK)
        ON CH.row_id = AC.Code
    INNER JOIN dbo.TBL_CHALLEN_DETAILS_SALES AS CHD WITH (NOLOCK)
        ON CHD.chal_for2chal_head = CH.row_id
    INNER JOIN #EligibleLr AS EL
        ON EL.lr_row_id = CHD.chal_for2challr_head
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS PaymentMode WITH (NOLOCK)
        ON PaymentMode.row_id = CH.receiptmode2AppElm
    LEFT JOIN dbo.TBL_LEDGERS AS L WITH (NOLOCK)
        ON L.row_id = CH.bank2Ledger
    LEFT JOIN dbo.TBL_CONTACT AS C WITH (NOLOCK)
        ON C.row_id = CH.assigne2contact
    OPTION (RECOMPILE);

    /* Supports the final DISTINCT and LR aggregation without rescanning a heap. */
    CREATE CLUSTERED INDEX IX_aChallenRowIds_Code_Lrid
        ON #aChallenRowIds (Code, lrid);

    ;WITH DistinctCodes AS
    (
        SELECT DISTINCT Code
        FROM #aChallenRowIds
    ),
    LrAgg AS
    (
        SELECT
            DC.Code,
            STUFF
            (
                (
                    SELECT ', ' + CAST(T2.lrid AS VARCHAR)
                    FROM #aChallenRowIds AS T2
                    WHERE T2.Code = DC.Code
                    FOR XML PATH('')
                ),
                1,
                1,
                ''
            ) AS lrid
        FROM DistinctCodes AS DC
    )
    SELECT DISTINCT TOP (@nTopRows)
        T1.Code,
        T1.Text,
        T1.ModeOfPayment_Code,
        T1.ModeOfPayment_Text,
        T1.InvoiceNo,
        T1.transaction_id,
        T1.transaction_date,
        T1.total_amount,
        T1.Total_Received_Amount,
        T1.TDS,
        T1.Deduction,
        T1.DeductionReason,
        T1.BankName_Text,
        T1.BankName_Code,
        T1.CGST,
        T1.IGST,
        T1.SGST,
        T1.WithoutGSTtotal_amount,
        T1.Assignee_Code,
        T1.Assignee_Text,
        LA.lrid,
        TS.temposheet_no AS drsno
    FROM #aChallenRowIds AS T1
    INNER JOIN LrAgg AS LA
        ON LA.Code = T1.Code
    LEFT JOIN dbo.TBL_TEMPOSHEET_HEAD AS TS WITH (NOLOCK)
        ON TS.row_id = T1._f_row_id
       AND T1._f_obj_id = 269;
END TRY
BEGIN CATCH
    SELECT
        @sErrMsg = ERROR_MESSAGE(),
        @nErrServ = ERROR_SEVERITY(),
        @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO
