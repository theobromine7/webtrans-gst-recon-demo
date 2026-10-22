
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Charge_Template')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Charge_Template;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Charge_Template
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @TemplateName        NVARCHAR(50),
        @DbTemplateName    NVARCHAR(50);

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.tmplHead.RowId'),
        @TemplateName = JSON_VALUE(@JsonData, '$.tmplHead.TmlId');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM TBL_CHRG_TMPL_DEF WHERE row_id = @RowId)
    BEGIN
        -- Get existing HSN
        SELECT
            @DbTemplateName = tml_id
        FROM TBL_CHRG_TMPL_DEF
        WHERE row_id = @RowId;

        -- If HSN not changed → allow save
        IF (@DbTemplateName = @TemplateName)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate Template Name check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_CHRG_TMPL_DEF WHERE tml_id = @TemplateName AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Template Name already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM TBL_CHRG_TMPL_DEF WHERE tml_id = @TemplateName )
        BEGIN
            SELECT 0 AS IsValid, 'Template Name already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO


