
IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Component_Master') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Component_Master;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Component_Master
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @ComponentName  NVARCHAR(200),
        @Description   NVARCHAR(50),
        @DbComponentName NVARCHAR(200),
        @DbDescription NVARCHAR(50);
  

    SELECT
        @RowId  = JSON_VALUE(@JsonData, '$.componentmaster.RowId'),
        @ComponentName  = JSON_VALUE(@JsonData, '$.componentmaster.ComponentName'),
        @Description = JSON_VALUE(@JsonData, '$.componentmaster.Description');
		

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;


     --     EDIT MODE VALIDATION
    

    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM TBL_COMPONENT_MASTER WHERE row_id = @RowId)
    BEGIN
        -- Get existing values
        SELECT
            @DbComponentName = [name],
            @DbDescription = [description]
        FROM TBL_COMPONENT_MASTER
        WHERE row_id = @RowId;

        -- If nothing changed → allow save
        IF (@DbComponentName = @ComponentName AND @DbDescription = @Description)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate Component Name check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_COMPONENT_MASTER WHERE [name] = @ComponentName AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Component Name already exists.' AS [Message];
            RETURN;
        END

        -- Duplicate Description check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_COMPONENT_MASTER WHERE [description] = @Description AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Description already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
   
        --    NEW MODE VALIDATION
        

        IF EXISTS ( SELECT 1 FROM TBL_COMPONENT_MASTER WHERE [name] = @ComponentName )
        BEGIN
            SELECT 0 AS IsValid, 'Component Name already exists.' AS [Message];
            RETURN;
        END

        IF EXISTS ( SELECT 1 FROM TBL_COMPONENT_MASTER WHERE [description] = @Description )
        BEGIN
            SELECT 0 AS IsValid, 'Description already exists.' AS [Message];
            RETURN;
        END
    END



    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
