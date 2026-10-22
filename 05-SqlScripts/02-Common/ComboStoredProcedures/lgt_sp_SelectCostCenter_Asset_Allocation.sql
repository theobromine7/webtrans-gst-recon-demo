IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectCostCenter_Asset_Allocation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectCostCenter_Asset_Allocation;
END
GO

 --    lgt_sp_SelectCostCenter_Asset_Allocation 100,'','',''


CREATE PROCEDURE [dbo].[lgt_sp_SelectCostCenter_Asset_Allocation]
(                                
    @nTopRows INT,                                 
    @sUserSearchText VARCHAR(30) = '%%', -- Set default value here
    @sUmbrellaSearchText VARCHAR(30) = '%%', -- Set default value here
    @sExcludeRowIds VARCHAR(2000)                             
    -- @sLoginBranchRowId INT                                 
)        
AS                                 
BEGIN TRY                          
    DECLARE @sErrMsg AS NVARCHAR(1000), @nErrServ AS SMALLINT, @nErrState AS SMALLINT, @sCustomErrMsg VARCHAR(255) = '';        
    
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
        cnt.row_id AS Code,
        cnt.name AS Text
    FROM TBL_COST_CENTERS cnt
    INNER JOIN TBL_COST_CATEGORY cat ON cat.row_id = cnt.center2cost_category -- Use explicit JOIN
    WHERE                                 
        cat.category LIKE '%branch%' -- Keep this specific filter for 'branch' category
        AND cnt.name LIKE @sUserSearchText -- Apply user search to cost center name
        AND cnt.name LIKE @sUmbrellaSearchText -- Apply umbrella search to cost center name
        AND cnt.row_id NOT IN (SELECT ExcludedId FROM @ExcludeIdsTable WHERE ExcludedId IS NOT NULL) -- Apply exclusion filter
    ORDER BY cnt.name;
    
    -- Normal exit point for the stored procedure
    RETURN;
END TRY                          
BEGIN CATCH                          
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();            
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;            
END CATCH;
GO