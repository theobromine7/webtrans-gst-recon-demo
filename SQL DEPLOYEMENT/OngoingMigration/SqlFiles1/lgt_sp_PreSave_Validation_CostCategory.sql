
IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_CostCategory') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_CostCategory;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_CostCategory
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @Category        NVARCHAR(200),  
        @DbCategory      NVARCHAR(200)   
  

    SELECT
        @RowId      = JSON_VALUE(@JsonData, '$.CostCategorymodel.RowId'),
        @Category      = JSON_VALUE(@JsonData, '$.CostCategorymodel.Category')		

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;


     --     EDIT MODE VALIDATION
    

    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM TBL_COST_CATEGORY WHERE row_id = @RowId)
    BEGIN
        -- Get existing values
        SELECT
            @DbCategory = category
        FROM TBL_COST_CATEGORY
        WHERE row_id = @RowId;

        -- If nothing changed  allow save
        IF (@DbCategory = @Category)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate TITLE check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_COST_CATEGORY WHERE category = @Category AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Category name already exists.' AS [Message];
            RETURN;
        END
    
    END
    ELSE
    BEGIN
   
        --    NEW MODE VALIDATION
        

        IF EXISTS ( SELECT 1 FROM TBL_COST_CATEGORY WHERE category = @Category )
        BEGIN
            SELECT 0 AS IsValid, 'Category name already exists.' AS [Message];
            RETURN;
        END
       
    END



    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO



