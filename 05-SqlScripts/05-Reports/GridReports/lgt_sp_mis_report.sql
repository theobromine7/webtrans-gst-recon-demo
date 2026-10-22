

alter   PROCEDURE [dbo].[lgt_sp_mis_report]
    @FromDate datetime,
    @ToDate datetime,
    @PartyRowId varchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ToDateExclusive datetime = DATEADD(DAY, 1, CONVERT(date, @ToDate));

    DROP TABLE IF EXISTS
        #PartyRowId,
        #TB_tbl_lr_head,
        #LRDelDispDate,
        #TB_view_lr_detail_item_arco,
        #TB_Lr_Booking_chrges,
        #LRStatus;

    CREATE TABLE #PartyRowId
    (
        row_id bigint NOT NULL PRIMARY KEY
    );

    INSERT INTO #PartyRowId (row_id)
    SELECT DISTINCT C.row_id
    FROM dbo.fn_String_To_Table(@PartyRowId, ',', 1) AS s
    CROSS APPLY
    (
        VALUES (TRY_CONVERT(bigint, LTRIM(RTRIM(CONVERT(varchar(100), s.[val])))))
    ) AS v(row_id)
    INNER JOIN dbo.TBL_BUS_CUST AS C WITH (READUNCOMMITTED)
        ON C.row_id = v.row_id
    WHERE v.row_id IS NOT NULL;

    SELECT
        LR.row_id
    INTO #TB_tbl_lr_head
    FROM
    (
        SELECT
            L.row_id
        FROM dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
        INNER JOIN #PartyRowId AS BP
            ON BP.row_id = L.lr_con2bc_cust
        WHERE L.creation_dt >= @FromDate
          AND L.creation_dt < @ToDateExclusive

        UNION

        SELECT
            L.row_id
        FROM dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
        INNER JOIN #PartyRowId AS BP
            ON BP.row_id = L.lr_cor2bc_cust
        WHERE L.creation_dt >= @FromDate
          AND L.creation_dt < @ToDateExclusive
    ) AS LR
    OPTION (RECOMPILE);

    CREATE UNIQUE CLUSTERED INDEX CX_TB_tbl_lr_head
        ON #TB_tbl_lr_head (row_id);

    ;WITH DispatchCandidates AS
    (
        SELECT
            L.row_id,
            CHS.CREATE_DT AS DelDate,
            1 AS PriorityNo,
            CHS.row_id AS SortId
        FROM #TB_tbl_lr_head AS LRFilter
        INNER JOIN dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
            ON L.row_id = LRFilter.row_id
        INNER JOIN dbo.TBL_APP_LIST_ELM AS AP WITH (READUNCOMMITTED)
            ON AP.ROW_ID = L.lr_ops_status2app_elm
        INNER JOIN dbo.TBL_Challen_details_sales AS CDT WITH (READUNCOMMITTED)
            ON CDT.chal_for2challr_head = L.row_id
        INNER JOIN dbo.tbl_challen_head_sales AS CHS WITH (READUNCOMMITTED)
            ON CHS.row_id = CDT.chal_for2chal_head
        WHERE AP.ELM_REF = 'DELIVERED'
          AND L.lr_frm2branch <> CHS.chal_createdby2branch
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.tbl_temposheet_det AS TD WITH (READUNCOMMITTED)
              WHERE TD.ts_det2lr_head = L.row_id
          )

        UNION ALL

        SELECT
            LRFilter.row_id,
            CHS.CREATE_DT AS DelDate,
            2 AS PriorityNo,
            STD.row_id AS SortId
        FROM #TB_tbl_lr_head AS LRFilter
        INNER JOIN dbo.TBL_settlement_detail AS STD WITH (READUNCOMMITTED)
            ON STD.lr2lr_head = LRFilter.row_id
        INNER JOIN dbo.TBL_Settlement_Head AS TSHead WITH (READUNCOMMITTED)
            ON TSHead.row_id = STD.set_for2st_head
        INNER JOIN dbo.TBL_APP_LIST_ELM AS AP WITH (READUNCOMMITTED)
            ON AP.ROW_ID = STD.ops_status2app_elm
        INNER JOIN dbo.TBL_CHALLEN_HEAD_SALES AS CHS WITH (READUNCOMMITTED)
            ON CHS.ROW_ID = STD.challen2challen_head
        WHERE AP.ELM_REF = 'DELIVERY_DONE'

        UNION ALL

        SELECT
            L.row_id,
            GH.create_date AS DelDate,
            3 AS PriorityNo,
            GH.row_id AS SortId
        FROM #TB_tbl_lr_head AS LRFilter
        INNER JOIN dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
            ON L.row_id = LRFilter.row_id
        INNER JOIN dbo.TBL_APP_LIST_ELM AS LrElm WITH (READUNCOMMITTED)
            ON L.lr_ops_status2app_elm = LrElm.row_id
        INNER JOIN dbo.TBL_GDM_DETAILS AS GD WITH (READUNCOMMITTED)
            ON GD.lr_dispatched2lr_head = L.row_id
        INNER JOIN dbo.TBL_GDM_HEAD AS GH WITH (READUNCOMMITTED)
            ON GD.gdm_det2gdm_head = GH.row_id
        INNER JOIN dbo.TBL_LHS_DET AS LHSDet WITH (READUNCOMMITTED)
            ON GH.row_id = LHSDet.lhs_gdm2gdm_head
        INNER JOIN dbo.TBL_LHS_HEAD AS LHSHead WITH (READUNCOMMITTED)
            ON LHSDet.lhs_det2lhs_head = LHSHead.row_id
        WHERE LrElm.elm_ref IN ('DISPATCHED', 'LINK_TO_GDM')

        UNION ALL

        SELECT
            L.row_id,
            LAR.create_dt AS DelDate,
            4 AS PriorityNo,
            LAR.row_id AS SortId
        FROM #TB_tbl_lr_head AS LRFilter
        INNER JOIN dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
            ON L.row_id = LRFilter.row_id
        INNER JOIN dbo.TBL_APP_LIST_ELM AS LrElm WITH (READUNCOMMITTED)
            ON L.lr_ops_status2app_elm = LrElm.row_id
        INNER JOIN dbo.TBL_GDM_DETAILS AS GD WITH (READUNCOMMITTED)
            ON GD.lr_dispatched2lr_head = L.row_id
        INNER JOIN dbo.TBL_GDM_HEAD AS GH WITH (READUNCOMMITTED)
            ON GD.gdm_det2gdm_head = GH.row_id
        INNER JOIN dbo.TBL_LHS_DET AS LHSDet WITH (READUNCOMMITTED)
            ON GH.row_id = LHSDet.lhs_gdm2gdm_head
        INNER JOIN dbo.TBL_LHS_HEAD AS LHSHead WITH (READUNCOMMITTED)
            ON LHSDet.lhs_det2lhs_head = LHSHead.row_id
        INNER JOIN dbo.tbl_lar_head AS LAR WITH (READUNCOMMITTED)
            ON LAR.lar_gdm2gdm = GH.row_id
        WHERE LrElm.elm_ref IN ('CROSSING', 'UNLOADED')
    ),
    RankedDispatch AS
    (
        SELECT
            row_id,
            CONVERT(varchar(10), DelDate, 103) AS DelDate,
            ROW_NUMBER() OVER
            (
                PARTITION BY row_id
                ORDER BY PriorityNo, SortId DESC
            ) AS rn
        FROM DispatchCandidates
    )
    SELECT
        LRFilter.row_id,
        RankedDispatch.DelDate
    INTO #LRDelDispDate
    FROM #TB_tbl_lr_head AS LRFilter
    LEFT JOIN RankedDispatch
        ON RankedDispatch.row_id = LRFilter.row_id
       AND RankedDispatch.rn = 1
    OPTION (RECOMPILE);

    CREATE UNIQUE CLUSTERED INDEX CX_LRDelDispDate
        ON #LRDelDispDate (row_id);

    SELECT
        D.name,
        D.lr_details2lr_head,
        D.rate,
        D.qty,
        D.wt
    INTO #TB_view_lr_detail_item_arco
    FROM dbo.view_lr_detail_item_arco AS D WITH (READUNCOMMITTED)
    INNER JOIN #TB_tbl_lr_head AS LRFilter
        ON LRFilter.row_id = D.lr_details2lr_head;

    CREATE CLUSTERED INDEX CX_TB_view_lr_detail_item_arco
        ON #TB_view_lr_detail_item_arco (lr_details2lr_head);

    SELECT
        SUM(CASE WHEN CH.title = 'Freight' THEN ISNULL(LC.amount, 0) ELSE 0 END) AS FreightAmout,
        SUM(CASE WHEN CH.title NOT IN ('Freight', 'Advance', 'Balance') THEN ISNULL(LC.amount, 0) ELSE 0 END) AS oth_Sum,
        LC.lr_chrg_item2lr_head
    INTO #TB_Lr_Booking_chrges
    FROM dbo.TBL_LR_CHARGES AS LC WITH (READUNCOMMITTED)
    INNER JOIN dbo.TBL_CHRG_HEAD AS CH WITH (READUNCOMMITTED)
        ON LC.lr_chrg_hd2chrg_hd = CH.row_id
    INNER JOIN #TB_tbl_lr_head AS LRFilter
        ON LRFilter.row_id = LC.lr_chrg_item2lr_head
    WHERE LC.lr_chrg_bp2app_elm = 268435565
    GROUP BY LC.lr_chrg_item2lr_head;

    CREATE UNIQUE CLUSTERED INDEX CX_TB_Lr_Booking_chrges
        ON #TB_Lr_Booking_chrges (lr_chrg_item2lr_head);

    SELECT
        L.row_id,
        dbo.WebFun_LrStatus(L.lr_id) AS GCStatus
    INTO #LRStatus
    FROM #TB_tbl_lr_head AS LRFilter
    INNER JOIN dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
        ON L.row_id = LRFilter.row_id
    INNER JOIN dbo.tbl_app_list_elm AS StAp WITH (READUNCOMMITTED)
        ON StAp.row_id = L.lr_ops_status2app_elm
    WHERE StAp.elm_ref <> 'CANCELLED';

    CREATE UNIQUE CLUSTERED INDEX CX_LRStatus
        ON #LRStatus (row_id);

    ;WITH ReportRows AS
    (
        SELECT
            L.lr_id AS GCno,
            Consignor.cust_name AS ConsignorName,
            Consignee.cust_name AS ConsigneeName,
            BookingBranch.branch_name AS BookingBranchName,
            DeliveryBranch.branch_name AS DeliveryBranchName,
            GCType.name AS GCTypeName,
            PayType.name AS PayTypeName,
            L.lr_total_qty AS GCqtyValue,
            L.lr_total_weight AS GcWeightValue,
            Contact.fname + ' ' + Contact.mname + ' ' + Contact.lname AS UserNameValue,
            PartyRowId.cust_name AS BsnsCustomerValue,
            L.esugamno,
            EntryBranch.branch_name AS EntryBranchName,
            L.row_id,
            L.creation_dt,
            L.grand_total,
            CollType.name AS ColltypeName,
            DelType.name AS DelTypeName,
            LRC.FreightAmout,
            LRC.oth_Sum AS OtherValue,
            L.reference_no,
            LRD.rate,
            LRD.qty AS lr_qty,
            LRD.wt AS lr_wt,
            ISNULL(LRC.FreightAmout, 0) AS Frt_Sum,
            ISNULL(LRC.oth_Sum, 0) AS oth_Sum,
            ISNULL(L.grand_total, 0) AS grd_Sum,
            GodownBranch.branch_name AS GodownBranchName,
            LRStatus.GCStatus,
            LD.ITEM_QTY AS qty,
            CAST(LD.item_act_wt AS varchar(30)) + ' ' + 'Kg' AS item_act_wt,
            CAST(LD.item_charged_wt AS varchar(30)) + ' ' + 'Kg' AS item_charged_wt,
            ItemElm.NAME AS ItemDesc,
            PackElm.NAME AS PackType,
            DL.DelDate AS DispatchDate,
            LD.invoice_amt AS invoice_value,
            LD.invoice_no,
            L.creation_dt AS CreationDtSort,
            L.lr_id AS LRIdSort,
            LD.row_id AS DetailRowIdSort,
            ROW_NUMBER() OVER
            (
                PARTITION BY L.lr_id
                ORDER BY LD.row_id
            ) AS DetailRank
        FROM #TB_tbl_lr_head AS LRFilter
        INNER JOIN dbo.TBL_LR_HEAD AS L WITH (READUNCOMMITTED)
            ON L.row_id = LRFilter.row_id
        INNER JOIN dbo.tbl_app_list_elm AS StAp WITH (READUNCOMMITTED)
            ON StAp.row_id = L.lr_ops_status2app_elm
        INNER JOIN dbo.TBL_BUS_CUST AS PartyRowId WITH (READUNCOMMITTED)
            ON L.lr_billingparty2bc_cust = PartyRowId.row_id
        LEFT JOIN #TB_view_lr_detail_item_arco AS LRD
            ON L.row_id = LRD.lr_details2lr_head
        LEFT JOIN #TB_Lr_Booking_chrges AS LRC
            ON L.row_id = LRC.lr_chrg_item2lr_head
        LEFT JOIN dbo.TBL_BUS_CUST AS Consignor WITH (READUNCOMMITTED)
            ON L.lr_cor2bc_cust = Consignor.row_id
        LEFT JOIN dbo.TBL_BUS_CUST AS Consignee WITH (READUNCOMMITTED)
            ON L.lr_con2bc_cust = Consignee.row_id
        LEFT JOIN dbo.TBL_BRANCH AS BookingBranch WITH (READUNCOMMITTED)
            ON L.lr_frm2branch = BookingBranch.row_id
        LEFT JOIN dbo.TBL_BRANCH AS DeliveryBranch WITH (READUNCOMMITTED)
            ON L.lr_to2branch = DeliveryBranch.row_id
        LEFT JOIN dbo.TBL_BRANCH AS GodownBranch WITH (READUNCOMMITTED)
            ON L.lr_gdn2branch = GodownBranch.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS GCType WITH (READUNCOMMITTED)
            ON L.lr_type2app_elm = GCType.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS PayType WITH (READUNCOMMITTED)
            ON L.lr_payment_type2app_elm = PayType.row_id
        LEFT JOIN dbo.TBL_CONTACT AS Contact WITH (READUNCOMMITTED)
            ON L.lr_create2user = Contact.row_id
        LEFT JOIN dbo.TBL_BRANCH AS EntryBranch WITH (READUNCOMMITTED)
            ON L.lr_current_br2site = EntryBranch.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS CollType WITH (READUNCOMMITTED)
            ON L.lr_coll_typ2coll_typ = CollType.row_id
        LEFT JOIN dbo.TBL_APP_LIST_ELM AS DelType WITH (READUNCOMMITTED)
            ON L.lr_del_typ2app_elm = DelType.row_id
        LEFT JOIN dbo.TBL_LR_DETAILS AS LD WITH (READUNCOMMITTED)
            ON LD.lr_details2lr_head = LRFilter.row_id
        LEFT JOIN dbo.tbl_app_list_elm_JWFFILL_Temp AS ItemElm WITH (READUNCOMMITTED)
            ON ItemElm.ROW_ID = LD.lr_items2app_elm
        LEFT JOIN dbo.tbl_App_List_Elm AS PackElm WITH (READUNCOMMITTED)
            ON PackElm.ROW_ID = LD.lr_pkg_type2app_elm
        LEFT JOIN #LRDelDispDate AS DL
            ON DL.row_id = L.row_id
        LEFT JOIN #LRStatus AS LRStatus
            ON LRStatus.row_id = L.row_id
        WHERE StAp.elm_ref <> 'CANCELLED'
    )
    SELECT
    ISNULL(GCno, '') AS GCno,
    ISNULL(CASE WHEN DetailRank = 1 THEN ConsignorName END, '') AS Consignor_Name,
    ISNULL(CASE WHEN DetailRank = 1 THEN ConsigneeName END, '') AS Consignee_name,
    ISNULL(CASE WHEN DetailRank = 1 THEN BookingBranchName END, '') AS BookingBranch,
    ISNULL(CASE WHEN DetailRank = 1 THEN DeliveryBranchName END, '') AS DeliveryBranch,
    ISNULL(CASE WHEN DetailRank = 1 THEN GCTypeName END, '') AS GCType,
    ISNULL(CASE WHEN DetailRank = 1 THEN PayTypeName END, '') AS PayType,
    ISNULL(CASE WHEN DetailRank = 1 THEN GCqtyValue END, 0) AS GCqty,
    ISNULL(CASE WHEN DetailRank = 1 THEN GcWeightValue END, 0) AS GcWeight,
    ISNULL(CASE WHEN DetailRank = 1 THEN UserNameValue END, '') AS username,
    ISNULL(CASE WHEN DetailRank = 1 THEN BsnsCustomerValue END, '') AS BsnsCustomer,
    ISNULL(CASE WHEN DetailRank = 1 THEN esugamno END, '') AS esugamno,
    ISNULL(CASE WHEN DetailRank = 1 THEN EntryBranchName END, '') AS EntryBranch,
    ISNULL(CASE WHEN DetailRank = 1 THEN row_id END, 0) AS row_id,
    ISNULL(CASE WHEN DetailRank = 1 THEN creation_dt END, '') AS creation_dt,
    ISNULL(CASE WHEN DetailRank = 1 THEN grand_total END, 0) AS grand_total,
    ISNULL(CASE WHEN DetailRank = 1 THEN ColltypeName END, '') AS Colltype,
    ISNULL(CASE WHEN DetailRank = 1 THEN DelTypeName END, '') AS del_type,
    ISNULL(CASE WHEN DetailRank = 1 THEN FreightAmout END, 0) AS FreightAmout,
    ISNULL(CASE WHEN DetailRank = 1 THEN OtherValue END, 0) AS Other,
    ISNULL(CASE WHEN DetailRank = 1 THEN reference_no END, '') AS reference_no,
    ISNULL(CASE WHEN DetailRank = 1 THEN rate END, 0) AS rate,
    ISNULL(CASE WHEN DetailRank = 1 THEN lr_qty END, 0) AS lr_qty,
    ISNULL(CASE WHEN DetailRank = 1 THEN lr_wt END, 0) AS lr_wt,
    ISNULL(CASE WHEN DetailRank = 1 THEN Frt_Sum END, 0) AS Frt_Sum,
    ISNULL(CASE WHEN DetailRank = 1 THEN oth_Sum END, 0) AS oth_Sum,
    ISNULL(CASE WHEN DetailRank = 1 THEN grd_Sum END, 0) AS grd_Sum,
    ISNULL(CASE WHEN DetailRank = 1 THEN GodownBranchName END, '') AS godwon_branch,
    ISNULL(CASE WHEN DetailRank = 1 THEN GCStatus END, '') AS GCStatus,

    ISNULL(qty, 0) AS qty,
    ISNULL(item_act_wt, 0) AS item_act_wt,
    ISNULL(item_charged_wt, 0) AS item_charged_wt,
    ISNULL(ItemDesc, '') AS ItemDesc,
    ISNULL(PackType, '') AS PackType,
    ISNULL(DispatchDate, '') AS DispatchDate,
    ISNULL(invoice_value, 0) AS invoice_value,
    ISNULL(invoice_no, '') AS invoice_no
    FROM ReportRows
    ORDER BY
        CreationDtSort,
        LRIdSort,
        DetailRowIdSort
    OPTION (RECOMPILE);
END;

GO


