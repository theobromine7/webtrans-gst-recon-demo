
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_MainGroup')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_MainGroup;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_MainGroup
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @GroupName        NVARCHAR(50),
        @DbGroupName     NVARCHAR(50);

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.mainGroup.RowId'),
        @GroupName = JSON_VALUE(@JsonData, '$.mainGroup.GroupName');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM tbl_maingroup WHERE row_id = @RowId)
    BEGIN
        -- Get existing HSN
        SELECT
            @DbGroupName = groupname
        FROM tbl_maingroup
        WHERE row_id = @RowId;

        -- If HSN not changed → allow save
        IF (@DbGroupName = @GroupName)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate Group Name check (excluding self)
        IF EXISTS ( SELECT 1 FROM tbl_maingroup WHERE groupname = @GroupName AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Group Name already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM tbl_maingroup WHERE groupname = @GroupName )
        BEGIN
            SELECT 0 AS IsValid, 'Group Name already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
