IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getAssetManagementDetails') 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_getAssetManagementDetails;
GO

CREATE PROCEDURE lgt_sp_getAssetManagementDetails
(
    @nLoginUser INT = NULL,
    @nCategoryRowId INT = NULL,
	@nItemRowId INT = NULL,
    @dCreatedDate DATETIME2(7) = NULL,
    @dToDate DATETIME2(7) = NULL,
    @nBranchRowId INT = NULL,
    @TabChoice NVARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* Inventory stock calculation */
    ;WITH StockCTE AS
    (
        SELECT 
            stock_det2Purchase_master AS ItemId,
            SUM(ISNULL(quantity,0)) - SUM(ISNULL(quantity_out,0)) AS StockQty,
            MAX(stock_status2app_list_elm) AS StockStatusId,serial_no
        FROM TBL_INVENTORY WITH (NOLOCK)
        GROUP BY stock_det2Purchase_master,serial_no
    )

    SELECT DISTINCT
        ITM.row_id AS SrNo,
        ITM.ITEM_CATEGORY_ID AS CategoryName_Code,
        CATM.category_name AS Category,
        ITM.item_name AS [Item Name],
		ITM.Unit2unit,
        ISNULL(UNIT.elm_ref,'') AS Unit,
        ISNULL(ITM.MODEL,'') AS Model,
        ISNULL(ITM.Make,'') AS Make,

        ISNULL(HSN.hsn_no,'') AS Hsn,
        ISNULL(NATURE.name,'') AS ItemNature_Text,

        /* Assignee */
        ISNULL(
        CASE
            WHEN BRN.row_id IS NOT NULL THEN BRN.branch_name
            WHEN VM.row_id IS NOT NULL THEN VM.rto_no
			WHEN EM.row_id IS NOT NULL THEN EM.name
        END,'') AS Assignee,

		ISNULL(
        CASE
            WHEN BRN.row_id IS NOT NULL THEN BRN.row_id
            WHEN VM.row_id IS NOT NULL THEN VM.row_id
			WHEN EM.row_id IS NOT NULL THEN EM.row_id
        END,'') AS Assignee_Code,
		excHed.assigneeType as assigneeType_Code,
        ISNULL(elm.elm_ref,'') AS AssigneeType,
		ISNULL(ST.StockQty,0) AS StockQty,
        /* Stock Status */
        ISNULL(
        CASE
            WHEN al.elm_ref IS NOT NULL THEN al.elm_ref
            WHEN ISNULL(ST.StockQty,0) > 0 THEN 'In Stock'
            ELSE 'Out Of Stock'
        END,'') AS StockStatus,ST.serial_no,INV.row_id AS Inventory_RowId

    FROM TBL_ITEM_PURCHASE ITM WITH (NOLOCK)

    INNER JOIN TBL_CATEGORY_MASTER CATM WITH (NOLOCK) ON CATM.row_id = ITM.ITEM_CATEGORY_ID

    LEFT JOIN TBL_APP_LIST_ELM UNIT WITH (NOLOCK) ON UNIT.row_id = ITM.Unit2unit

    LEFT JOIN TBL_HSN_HEAD HSN WITH (NOLOCK) ON HSN.row_id = ITM.HSN_CODE

    LEFT JOIN TBL_APP_LIST NATURE WITH (NOLOCK) ON NATURE.row_id = ITM.ITEM_NATURE

    LEFT JOIN TBL_EXCHANGE_HEAD excHed WITH (NOLOCK)  ON ITM.row_id = excHed.exchange_head2item_master

    LEFT JOIN TBL_BRANCH BRN WITH (NOLOCK) ON BRN.row_id = excHed.assignee

    LEFT JOIN TBL_VEHICLE_MASTER VM WITH (NOLOCK) ON VM.row_id = excHed.assignee
	LEFT JOIN tbl_employee_master EM WITH (NOLOCK) ON EM.row_id = excHed.assignee

    LEFT JOIN TBL_APP_LIST_ELM elm WITH (NOLOCK) ON elm.row_id = excHed.assigneeType

    LEFT JOIN StockCTE ST ON ITM.row_id = ST.ItemId

    LEFT JOIN TBL_APP_LIST_ELM al ON ST.StockStatusId = al.row_id
	LEFT JOIN TBL_INVENTORY INV WITH (NOLOCK)
    ON ITM.row_id = INV.stock_det2Purchase_master

    WHERE
        (@nCategoryRowId IS NULL OR CATM.row_id=@nCategoryRowId)
		AND (@nItemRowId IS NULL OR ITM.row_id=@nItemRowId)
        AND (@dCreatedDate IS NULL OR ITM.CREATED_DATE >= CAST(@dCreatedDate AS DATE))
        AND (@dToDate IS NULL  OR ITM.CREATED_DATE < DATEADD(DAY,1,CAST(@dToDate AS DATE)))
		AND ISNULL(ST.StockQty,0) > 0;


		/* Dashboard Counts */
		;WITH StockCTE AS
    (
        SELECT 
            stock_det2Purchase_master AS ItemId,
            SUM(ISNULL(quantity,0)) - SUM(ISNULL(quantity_out,0)) AS StockQty,
            MAX(stock_status2app_list_elm) AS StockStatusId,serial_no
        FROM TBL_INVENTORY WITH (NOLOCK)
        GROUP BY stock_det2Purchase_master,serial_no
    )

  SELECT 
    SUM(CASE 
            WHEN ISNULL(ST.StockQty,0) > 0 
        THEN 1 ELSE 0 END) AS InStockCount,

    SUM(CASE 
            WHEN elm.elm_ref = 'ASSIGNED'
        THEN 1 ELSE 0 END) AS AssignedCount,

    SUM(CASE 
            WHEN elm.elm_ref = 'Repair'
        THEN 1 ELSE 0 END) AS RepairCount,

    SUM(CASE 
            WHEN elm.elm_ref = 'SCRAPPED'
        THEN 1 ELSE 0 END) AS ScrapCount,

    SUM(CASE 
            WHEN elm.elm_ref = 'SOLD'
        THEN 1 ELSE 0 END) AS SoldCount

FROM TBL_INVENTORY INV
LEFT JOIN TBL_APP_LIST_ELM elm  ON elm.row_id = INV.stock_status2app_list_elm
LEFT JOIN StockCTE ST ON INV.stock_det2Purchase_master = ST.ItemId

END
GO