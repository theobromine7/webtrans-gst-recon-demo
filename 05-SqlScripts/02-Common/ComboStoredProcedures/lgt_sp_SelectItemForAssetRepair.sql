

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItemForAssetRepair') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItemForAssetRepair;
END
GO
 --      [lgt_sp_SelectItemForAssetRepair]   1000,'','','',805308391
     ---    [lgt_sp_SelectItemForAssetRepair]   1000,'','','',805308385

CREATE PROCEDURE [dbo].[lgt_sp_SelectItemForAssetRepair]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%%',
    @sUmbrellaSearchText VARCHAR(30)='%%',
    @sExcludeRowIds VARCHAR(2000),
    @sSelectedCategoryId INT 
)
AS
BEGIN TRY
    -- Error handling variables
    DECLARE @sErrMsg NVARCHAR(1000),
            @nErrServ SMALLINT,
            @nErrState SMALLINT,
            @sCustomErrMsg VARCHAR(255) = '';

    -- Handle empty or whitespace-only search parameters using LTRIM(RTRIM())
    IF LTRIM(RTRIM(@sUserSearchText)) = ''
    BEGIN
        SET @sUserSearchText = '%%';
    END

    IF LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
    BEGIN
        SET @sUmbrellaSearchText = '%%';
    END
    
    -- Table to store excluded row IDs
    DECLARE @ExcludeIdsTable TABLE (ExcludedId INT);

    -- Parse and populate the exclusion list
    IF ISNULL(@sExcludeRowIds, '') <> ''
    BEGIN
        INSERT INTO @ExcludeIdsTable (ExcludedId)
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;
    END
    
    SELECT TOP (@nTopRows)
        itmstr.row_id AS Code,
        itmstr.ITEM_NAME AS Text,
        --ISNULL(SUM(inv.quantity), 0) AS AvlQuantity -- SUM the available quantity for each unique item
		ISNULL(inv.quantity, 0) AS AvlQuantity

    FROM TBL_ITEM_PURCHASE itmstr WITH (nolock)
    inner JOIN tbl_inventory inv ON itmstr.row_id = inv.stock_det2item_master
    inner JOIN TBL_CATEGORY_MASTER catmstr ON catmstr.row_id = itmstr.ITEM_CATEGORY_ID
    WHERE
        itmstr.ITEM_NAME LIKE @sUserSearchText
        AND itmstr.ITEM_NAME LIKE @sUmbrellaSearchText
        AND itmstr.row_id NOT IN (
            SELECT ExcludedId 
            FROM @ExcludeIdsTable 
            WHERE ExcludedId IS NOT NULL 
        )
AND EXISTS
(
    SELECT 1
    FROM TBL_APP_LIST_ELM ale
    WHERE ale.row_id = itmstr.ITEM_NATURE
      AND ale.ELM_REF = 'ASSET'
)      
--AND itmstr.item2category = @sSelectedCategoryId -- ADDED CONDITION HERE
	AND(@sSelectedCategoryId IS NULL OR @sSelectedCategoryId = -1 OR itmstr.ITEM_CATEGORY_ID =@sSelectedCategoryId)

    GROUP BY
        itmstr.row_id, itmstr.ITEM_NAME ,inv.quantity
    ORDER BY itmstr.ITEM_NAME;

    RETURN; -- Normal exit

END TRY
BEGIN CATCH
    -- Error capture and re-raise
    SELECT @sErrMsg = ERROR_MESSAGE(),
           @nErrServ = ERROR_SEVERITY(),
           @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO