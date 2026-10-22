IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_SelectItemCategoryForAssetRepair')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_SelectItemCategoryForAssetRepair;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_SelectItemCategoryForAssetRepair]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%%',
    @sUmbrellaSearchText VARCHAR(30) = '%%',
    @sExcludeRowIds VARCHAR(2000),
    @sSelectedItemId INT = NULL
)
AS
BEGIN TRY

    DECLARE @sErrMsg NVARCHAR(1000),
            @nErrServ SMALLINT,
            @nErrState SMALLINT,
            @sCustomErrMsg VARCHAR(255) = '';

    -- Handle empty search parameters
    IF LTRIM(RTRIM(ISNULL(@sUserSearchText, ''))) = ''
        SET @sUserSearchText = '%%';

    IF LTRIM(RTRIM(ISNULL(@sUmbrellaSearchText, ''))) = ''
        SET @sUmbrellaSearchText = '%%';

    -- Excluded IDs
    DECLARE @ExcludeIdsTable TABLE
    (
        ExcludedId INT
    );

    IF ISNULL(@sExcludeRowIds, '') <> ''
    BEGIN
        INSERT INTO @ExcludeIdsTable (ExcludedId)
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;
    END

    -- Get category of selected item
    DECLARE @SelectedCategoryId INT = NULL;

    IF @sSelectedItemId IS NOT NULL
    BEGIN
        SELECT @SelectedCategoryId = item2category
        FROM TBL_ITEM_MASTER
        WHERE row_id = @sSelectedItemId;
    END

    SELECT DISTINCT TOP (@nTopRows)
        CM.row_id AS Code,
        CM.category_name AS Text
    FROM TBL_CATEGORY_MASTER CM WITH (NOLOCK)

    -- LEFT JOIN allows categories without items to also appear
    LEFT JOIN TBL_ITEM_MASTER itmstr WITH (NOLOCK)
        ON CM.row_id = itmstr.item2category

    WHERE
        CM.category_name LIKE @sUserSearchText
        AND CM.category_name LIKE @sUmbrellaSearchText

        AND CM.row_id NOT IN
        (
            SELECT ExcludedId
            FROM @ExcludeIdsTable
            WHERE ExcludedId IS NOT NULL
        )

        AND
        (
            @SelectedCategoryId IS NULL
            OR CM.row_id = @SelectedCategoryId
        )

    ORDER BY CM.category_name;

    RETURN;

END TRY
BEGIN CATCH

    SELECT
        @sErrMsg = ERROR_MESSAGE(),
        @nErrServ = ERROR_SEVERITY(),
        @nErrState = ERROR_STATE();

    RAISERROR(@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;

END CATCH;
GO