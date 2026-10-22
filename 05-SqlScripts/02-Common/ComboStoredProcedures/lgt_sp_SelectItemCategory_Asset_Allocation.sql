IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItemCategory_Asset_Allocation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItemCategory_Asset_Allocation;
END
GO

--     lgt_sp_SelectItemCategory_Asset_Allocation  1000,'','',''


CREATE PROCEDURE [dbo].[lgt_sp_SelectItemCategory_Asset_Allocation]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%%',
    @sUmbrellaSearchText VARCHAR(30) = '%%',
    @sExcludeRowIds VARCHAR(2000)
    -- @sLoginBranchRowId INT -- Commented out as it's not used in the original logic
)
AS
BEGIN TRY
    -- Declare variables for error handling
    DECLARE @sErrMsg AS NVARCHAR(1000),
            @nErrServ AS SMALLINT,
            @nErrState AS SMALLINT,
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
    
    DECLARE @ExcludeIdsTable TABLE (ExcludedId INT);
    
    IF ISNULL(@sExcludeRowIds, '') <> ''    
    BEGIN    
        INSERT INTO @ExcludeIdsTable (ExcludedId)    
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT) -- Use TRY_CAST for safer conversion, ignores invalid entries and LTRIM(RTRIM()) to clean spaces
        FROM STRING_SPLIT(@sExcludeRowIds, ',');    
    END    

    SELECT TOP (@nTopRows)
        row_id AS Code,
        category_name AS Text
    FROM TBL_CATEGORY_MASTER
    WHERE
        category_name LIKE @sUserSearchText
        AND category_name LIKE @sUmbrellaSearchText
        AND row_id NOT IN (SELECT ExcludedId FROM @ExcludeIdsTable WHERE ExcludedId IS NOT NULL)    
    ORDER BY category_name;

    -- Normal exit point for the stored procedure.
    -- Control reaches here only if no error occurred in the TRY block.
    RETURN; 

END TRY
BEGIN CATCH
    -- Capture error details in case of an exception
    SELECT @sErrMsg = ERROR_MESSAGE(),
           @nErrServ = ERROR_SEVERITY(),
           @nErrState = ERROR_STATE();

    -- Re-raise the error to the caller.
    -- No need for Custom_Error_Exit and RAISERROR outside the CATCH block here.
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO