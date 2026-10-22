
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_App_Variable')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_App_Variable;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_App_Variable
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @VariableName  NVARCHAR(50),
        @DbVariableName  NVARCHAR(50);

 

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.appVar.RowId'),
        @VariableName = JSON_VALUE(@JsonData, '$.appVar.VariableName');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM TBL_APP_CONFIG_VAR WHERE row_id = @RowId)
    BEGIN
        -- Get existing VariableName
        SELECT
            @DbVariableName = var_name
        FROM TBL_APP_CONFIG_VAR
        WHERE row_id = @RowId;

        -- If VariableName not changed → allow save
        IF (@DbVariableName = @VariableName)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate VariableName check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_APP_CONFIG_VAR WHERE var_name = @VariableName AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Variable Name already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM TBL_APP_CONFIG_VAR WHERE var_name = @VariableName )
        BEGIN
            SELECT 0 AS IsValid, 'Variable Name already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
