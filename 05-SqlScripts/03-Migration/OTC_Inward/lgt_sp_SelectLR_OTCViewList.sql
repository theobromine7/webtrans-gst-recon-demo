IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_SelectLR_OTCViewList' ---EXEC lgt_sp_SelectLR_OTCViewList 100, '', '', null, 2099;
      AND type = 'P'
)
    DROP PROCEDURE lgt_sp_SelectLR_OTCViewList;
GO

CREATE PROCEDURE lgt_sp_SelectLR_OTCViewList
(
    @nTopRows INT = 100,
    @sUserSearchText VARCHAR(100) = '',
    @sExcludeRowIds VARCHAR(2000) = '',
    @nLRRowId INT = NULL,
    @nInwardId INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH LR_HEAD_FILTERED AS
    (
        SELECT TOP (@nTopRows) *
        FROM TBL_LR_HEAD H WITH (NOLOCK)
        WHERE
            (@nInwardId IS NULL OR H.inward_id2inward_head = @nInwardId)
            AND (
                @sUserSearchText = ''
                OR H.lr_id LIKE '%' + @sUserSearchText + '%'
            )
            AND (
                @sExcludeRowIds = ''
                OR H.row_id NOT IN (
                    SELECT TRY_CAST(value AS INT)
                    FROM STRING_SPLIT(@sExcludeRowIds, ',')
                )
            )
    )

    SELECT
        H.row_id AS RowId,
        H.lr_id AS DocketNo,
        H.reference_no AS ReferenceNo,
        H.creation_dt AS Date,
        H.consignor_name AS Consignor,
        H.consignee_name AS Consignee,
        ISNULL(at.name, '') AS ToLocation,
        ISNULL(a.name, '') AS PayType,
        ISNULL(D.item_qty, 0) AS Qty,
        ISNULL(D.item_act_wt, 0) AS Weight,
		ISNULL(H.grand_total, 0) AS GrandTotal


    FROM LR_HEAD_FILTERED H
    LEFT JOIN TBL_LR_DETAILS D ON D.lr_details2lr_head = H.row_id
    LEFT JOIN TBL_APP_LIST_ELM a ON a.row_id = H.lr_payment_type2app_elm
    LEFT JOIN TBL_AREA at ON at.row_id = H.lr_del_area2area

    GROUP BY
        H.row_id, H.lr_id, H.reference_no, H.creation_dt,
        H.consignor_name, H.consignee_name,
        at.name, a.name ,D.item_qty,D.item_act_wt,H.grand_total

    ORDER BY H.row_id DESC;
END;
GO