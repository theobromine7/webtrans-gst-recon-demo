IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getAssetManagementDetails') 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_getAssetManagementDetails;
GO
--lgt_sp_getAssetManagementDetails 268435552,-1,-1,999539148,NULL,268436333,'Open'
CREATE PROCEDURE lgt_sp_getAssetManagementDetails
(
    @nLoginUser INT = NULL,
    @nCategoryRowId INT = NULL,
    @nItemRowId INT = NULL,
    @nStatusRowId INT = NULL,
    @dCreatedDate DATETIME2(7) = NULL,
    @nBranchRowId INT = NULL,
    @TabChoice NVARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @nCategoryRowId = NULLIF(@nCategoryRowId, -1);
    SET @nItemRowId = NULLIF(@nItemRowId, -1);
    SET @nStatusRowId = NULLIF(@nStatusRowId, -1);

    /* ===============================
       STOCK CTE
    =============================== */
    ;WITH StockCTE AS
    (
        SELECT
            stock_det2Purchase_master AS ItemId,
            serial_no,
            SUM(ISNULL(quantity,0)) - SUM(ISNULL(quantity_out,0)) AS StockQty,
            MAX(stock_status2app_list_elm) AS StockStatusId
        FROM TBL_INVENTORY WITH (NOLOCK)
        GROUP BY stock_det2Purchase_master, serial_no
    )

    /* ===============================
       MAIN DATA
    =============================== */
    SELECT
        MAX(INV.row_id) AS Item_Code,
		ITM.item_name AS [Item Name],
        ITM.row_id AS Item_rowid,
        ISNULL(ST.serial_no,'') AS SrNo,
        ITM.ITEM_CATEGORY_ID AS CategoryName_Code,
        CATM.category_name AS Category,
        ITM.Unit2unit,
        ISNULL(UNIT.elm_ref,'') AS Unit,
        --ISNULL(ITM.MODEL,'') AS Model,
        --ISNULL(ITM.Make,'') AS Make,
		ISNULL(INV.model_no,'') AS Model,
        ISNULL(INV.brand_name,'') AS Make,
        --ISNULL(HSN.hsn_no,'') AS Hsn,
        --ISNULL(NATURE.name,'') AS [Item Nature],
        /* Assignee */
        ISNULL(
            CASE
                WHEN BRN.row_id IS NOT NULL THEN BRN.branch_name
                WHEN VM.row_id IS NOT NULL THEN VM.rto_no
                WHEN EM.row_id IS NOT NULL THEN EM.name
            END,''
        ) AS Assignee,
        ISNULL(
            CASE
                WHEN BRN.row_id IS NOT NULL THEN BRN.row_id
                WHEN VM.row_id IS NOT NULL THEN VM.row_id
                WHEN EM.row_id IS NOT NULL THEN EM.row_id
            END,''
        ) AS Assignee_Code,
        --excHed.assigneeType AS assigneeType_Code,
        ISNULL(elm.elm_ref,'') AS AssigneeType,
        ISNULL(ST.StockQty,0) AS StockQty,
        /* Stock Status */
        ISNULL(
            al.elm_ref,
            CASE
                WHEN ISNULL(ST.StockQty,0) > 0 THEN 'IN_STOCK'
                ELSE 'OUT_OF_STOCK'
            END
        ) AS StockStatus
        --MAX(INV.row_id) AS Inventory_RowId
    FROM TBL_ITEM_PURCHASE ITM WITH (NOLOCK)
    INNER JOIN TBL_CATEGORY_MASTER CATM WITH (NOLOCK)
        ON CATM.row_id = ITM.ITEM_CATEGORY_ID
    LEFT JOIN TBL_APP_LIST_ELM UNIT WITH (NOLOCK)
        ON UNIT.row_id = ITM.Unit2unit
    --LEFT JOIN TBL_HSN_HEAD HSN WITH (NOLOCK)
    --    ON HSN.row_id = ITM.HSN_CODE

    --LEFT JOIN TBL_APP_LIST NATURE WITH (NOLOCK)
    --    ON NATURE.row_id = ITM.ITEM_NATURE

    --LEFT JOIN TBL_EXCHANGE_HEAD excHed WITH (NOLOCK)
    --    ON ITM.row_id = excHed.exchange_head2item_master

    --LEFT JOIN TBL_BRANCH BRN WITH (NOLOCK)
    --    ON BRN.row_id = excHed.assignee

    --LEFT JOIN TBL_VEHICLE_MASTER VM WITH (NOLOCK)
    --    ON VM.row_id = excHed.assignee

    --LEFT JOIN tbl_employee_master EM WITH (NOLOCK)
    --    ON EM.row_id = excHed.assignee

    --LEFT JOIN TBL_APP_LIST_ELM elm WITH (NOLOCK)
    --    ON elm.row_id = excHed.assigneeType

    INNER JOIN StockCTE ST
        ON ITM.row_id = ST.ItemId

    LEFT JOIN TBL_INVENTORY INV WITH (NOLOCK)
        ON INV.stock_det2Purchase_master = ST.ItemId
        AND ISNULL(INV.serial_no,'') = ISNULL(ST.serial_no,'')


		LEFT JOIN TBL_BRANCH BRN WITH (NOLOCK)
    ON BRN.row_id = INV.assignee

LEFT JOIN TBL_VEHICLE_MASTER VM WITH (NOLOCK)
    ON VM.row_id = INV.assignee

LEFT JOIN tbl_employee_master EM WITH (NOLOCK)
    ON EM.row_id = INV.assignee

LEFT JOIN TBL_APP_LIST_ELM elm WITH (NOLOCK)
    ON elm.row_id = INV.assigneeType

    LEFT JOIN TBL_APP_LIST_ELM al
        ON al.row_id = ST.StockStatusId

    WHERE
        (@nCategoryRowId IS NULL OR CATM.row_id = @nCategoryRowId)
        AND (@nItemRowId IS NULL OR ITM.row_id = @nItemRowId)
        AND (@dCreatedDate IS NULL 
             OR ITM.CREATED_DATE >= CAST(@dCreatedDate AS DATE))
        AND (@nStatusRowId IS NULL 
             OR ST.StockStatusId = @nStatusRowId)
        AND ISNULL(ST.StockQty,0) > 0

    GROUP BY
        ITM.row_id,
        ST.serial_no,
        ITM.ITEM_CATEGORY_ID,
        CATM.category_name,
        ITM.item_name,
        ITM.Unit2unit,
        UNIT.elm_ref,
        --ITM.MODEL,
        --ITM.Make,
		INV.model_no,
        INV.brand_name,
        --HSN.hsn_no,
        --NATURE.name,
        BRN.row_id,
        BRN.branch_name,
        VM.row_id,
        VM.rto_no,
        EM.row_id,
        EM.name,
        --excHed.assigneeType,
        elm.elm_ref,
        ST.StockQty,
        al.elm_ref

    ORDER BY ITM.row_id DESC;

    /* ===============================
       DASHBOARD COUNTS
    =============================== */
    ;WITH StockCTE AS
    (
        SELECT
            stock_det2Purchase_master AS ItemId,
            serial_no,
            SUM(ISNULL(quantity,0)) AS TotalQty,
            SUM(ISNULL(quantity,0)) - SUM(ISNULL(quantity_out,0)) AS StockQty,
            MAX(stock_status2app_list_elm) AS StockStatusId
        FROM TBL_INVENTORY WITH (NOLOCK)
        GROUP BY stock_det2Purchase_master, serial_no
    )

    SELECT 
        SUM(ISNULL(ST.TotalQty,0)) AS TotalQty,

        SUM(
            CASE 
                WHEN ISNULL(ST.StockQty,0) > 0 
                     AND elm.elm_ref IS NULL
                THEN 1 ELSE 0 
            END
        ) AS InStockCount,

        SUM(
            CASE 
                WHEN elm.elm_ref = 'ASSIGNED'
                THEN 1 ELSE 0 
            END
        ) AS AssignedCount,

        SUM(
            CASE 
                WHEN elm.elm_ref = 'Repair'
                THEN 1 ELSE 0 
            END
        ) AS RepairCount,

        SUM(
            CASE 
                WHEN elm.elm_ref = 'SCRAPPED'
                THEN 1 ELSE 0 
            END
        ) AS ScrapCount,

        SUM(
            CASE 
                WHEN elm.elm_ref = 'SOLD'
                THEN 1 ELSE 0 
            END
        ) AS SoldCount

    FROM StockCTE ST

    INNER JOIN TBL_ITEM_PURCHASE ITM
        ON ITM.row_id = ST.ItemId

    LEFT JOIN TBL_APP_LIST_ELM elm
        ON elm.row_id = ST.StockStatusId

    WHERE (@nCategoryRowId IS NULL 
           OR ITM.ITEM_CATEGORY_ID = @nCategoryRowId);

END
GO