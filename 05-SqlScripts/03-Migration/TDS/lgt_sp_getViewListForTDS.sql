IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getViewListForTDS') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getViewListForTDS;
END
GO

CREATE PROCEDURE lgt_sp_getViewListForTDS 
(   
    @nLoginBranch INT, 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT	
        TM.row_id, 
        TM.title AS Title,
        TM.effectivedate AS [Effective Date],  
        ISNULL(TM.taxrate, '') AS [Tax Rate],
        ISNULL(TM.single_threshold, '') AS [Single Threshold],
        ISNULL(TM.cumulative_threshold, '') AS [Cumulative Threshold],   
        ISNULL(TN.tds_nature, '') AS [Tds Nature],                                    
        ISNULL((SELECT name FROM TBL_APP_LIST_ELM WITH(NOLOCK) WHERE row_id = TM.tdsmaster2app_elm), '') AS [Status], 
        ISNULL(CM.category_name, '') AS Category
    FROM dbo.TBL_TDS_MASTER TM
    LEFT JOIN TBL_TDS_NATURE TN WITH (NOLOCK) ON TM.tds_master2tds_nature = TN.row_id	
    LEFT JOIN TBL_CATEGORY_MASTER CM WITH (NOLOCK) ON TM.category_id = CM.row_id
    WHERE 
        (
            @sUmbrellaSearchText IS NULL 
            OR LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
            OR TM.title LIKE '%' + LTRIM(RTRIM(@sUmbrellaSearchText)) + '%'
        )
      --  AND TM.createdby_branch = @nLoginBranch
    ORDER BY TM.row_id DESC;

    PRINT('Data fetched')
END
GO