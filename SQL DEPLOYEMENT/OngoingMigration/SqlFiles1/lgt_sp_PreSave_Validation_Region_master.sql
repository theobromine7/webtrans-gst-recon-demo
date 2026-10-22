
IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Region_master') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Region_master;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Region_master
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @Title        NVARCHAR(200),  
        @DbTitle      NVARCHAR(200)   
  

    SELECT
        @RowId      = JSON_VALUE(@JsonData, '$.RegionHead.RowId'),
        @Title      = JSON_VALUE(@JsonData, '$.RegionHead.Title')		

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;


     --     EDIT MODE VALIDATION
    

    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM tbl_region_head WHERE row_id = @RowId)
    BEGIN
        -- Get existing values
        SELECT
            @DbTitle = title
        FROM tbl_region_head
        WHERE row_id = @RowId;

        -- If nothing changed → allow save
        IF (@DbTitle = @Title)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate TITLE check (excluding self)
        IF EXISTS ( SELECT 1 FROM tbl_region_head WHERE title = @Title AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END
    
    END
    ELSE
    BEGIN
   
        --    NEW MODE VALIDATION
        

        IF EXISTS ( SELECT 1 FROM tbl_region_head WHERE title = @Title )
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END
       
    END



    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO



