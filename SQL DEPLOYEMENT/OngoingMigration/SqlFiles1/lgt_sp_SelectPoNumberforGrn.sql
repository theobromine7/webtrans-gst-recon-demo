IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_SelectPoNumberforGrn' ----EXEC lgt_sp_SelectPoNumberforGrn 100, '', '', 2303;
      AND type = 'P'
)
    DROP PROCEDURE lgt_sp_SelectPoNumberforGrn;
GO
CREATE PROCEDURE lgt_sp_SelectPoNumberforGrn
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @nPoHeadRowId INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH cte_po_details AS
    (
        SELECT
            PH.row_id AS PoHeadRowId,
            PD.row_id AS PODetailRowId,
            PD.row_id2item_master AS ItemId_Code,
            IM.ITEM_NAME AS ItemId_Text,
            PD.unit2app_list_elm AS UnitId_Code,
            U.name AS UnitId_Text,
            PD.cost_center AS CostCenterId_Code,
            CC.name AS CostCenterId_Text,
            PD.quantity AS Poqty,
            PD.rate AS PORate,
            PD.amount AS POAmount,
            PD.discount AS PODiscount,
            PD.taxable_Amount AS POTaxableAmount,
            PD.cgst AS POCGST,
            PD.sgst AS POSGST,
            PD.igst AS POIGST,
            PD.ugst AS POUGST,
            PD.net_Amount AS PONetAmount,
            PD.PerCGST As POPerCGST,
            PD.PerSGST As POPerSGST,
            PD.PerIGST as POPerIGST,
            PD.PerUGST as POPerUGST,
            isnull(PD.hsn,'') AS POHSN,
            PH.po_status2app_list_elm,
		
			pd.row_id as row_id2po_details,
            PH.item_nature2app_elm,
            PH.po_number
        FROM TBL_PURCHASE_ORDER_HEAD PH WITH (NOLOCK)
        INNER JOIN Tbl_Purchase_Order_Details PD WITH (NOLOCK)
            ON PH.row_id = PD.row_id2purchase_order_head
        LEFT JOIN TBL_ITEM_PURCHASE IM WITH (NOLOCK)
            ON IM.row_id = PD.row_id2item_master
        LEFT JOIN TBL_APP_LIST_ELM U WITH (NOLOCK)
            ON U.row_id = PD.unit2app_list_elm
        LEFT JOIN TBL_COST_CENTERS CC WITH (NOLOCK)
            ON CC.row_id = PD.cost_center
        WHERE
            PH.po_status2app_list_elm = 999539051
            AND PH.item_nature2app_elm IN (999539043, 999539044)   -- Goods & Capital
            AND (@nPoHeadRowId IS NULL OR PH.row_id = @nPoHeadRowId)
            AND (
                @sUserSearchText = ''
                OR PH.po_number LIKE '%' + @sUserSearchText + '%'
            )
    ),
    cte_grn_qty AS
    (
        SELECT
            sm.row_id2po_head,
            sd.stock_det2item_master,
            sd.stock_det2unitapp_list,
            SUM(sd.quantity) AS stock_quantity
        FROM TBL_GRN_HEAD sm
        INNER JOIN TBL_GRN_DETAIL sd
            ON sd.stock_det2stock_head = sm.row_id
        WHERE sm.stock_status2app_list_elm <> 999539049
        GROUP BY
            sm.row_id2po_head,
            sd.stock_det2item_master,
            sd.stock_det2unitapp_list
    ),
    cte_final AS
    (
        SELECT
            p.*,
            ISNULL(p.Poqty, 0) - ISNULL(g.stock_quantity, 0) AS RecQuantity,
            ISNULL(p.Poqty, 0) - ISNULL(g.stock_quantity, 0) AS BalancePoqty
        FROM cte_po_details p
        LEFT JOIN cte_grn_qty g
            ON g.row_id2po_head = p.PoHeadRowId
           AND g.stock_det2item_master = p.ItemId_Code
           AND g.stock_det2unitapp_list = p.UnitId_Code
    )
    SELECT TOP (@nTopRows) *
    FROM cte_final
    WHERE RecQuantity > 0
      AND (
            @sExcludeRowIds = ''
            OR PODetailRowId NOT IN (
                SELECT TRY_CAST(value AS INT)
                FROM STRING_SPLIT(@sExcludeRowIds, ',')
            )
          )
    ORDER BY PODetailRowId DESC;
END;
GO




