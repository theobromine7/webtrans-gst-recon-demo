
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_ReasonMaster')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_ReasonMaster;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_ReasonMaster
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId  NVARCHAR(50),
        @Title  NVARCHAR(50),
        @DbTitle NVARCHAR(50);

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.reasonHead.RowId'),
        @Title = JSON_VALUE(@JsonData, '$.reasonHead.Title');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM tbl_reason_head WHERE row_id = @RowId)
    BEGIN
        -- Get existing HSN
        SELECT
            @Title = title
        FROM tbl_reason_head
        WHERE row_id = @RowId;

        -- If HSN not changed  allow save

        IF (@DbTitle = @Title)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate Template Name check (excluding self)

        IF EXISTS ( SELECT 1 FROM tbl_reason_head WHERE title = @Title AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM tbl_reason_head WHERE title = @Title )
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO


