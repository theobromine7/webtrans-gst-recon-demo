
IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Charge_Head') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Charge_Head;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Charge_Head
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @Title        NVARCHAR(200),
        @ChargeCode   NVARCHAR(50),
        @DbTitle      NVARCHAR(200),
        @DbChargeCode NVARCHAR(50);
  

    SELECT
        @RowId      = JSON_VALUE(@JsonData, '$.chargeHead.RowId'),
        @Title      = JSON_VALUE(@JsonData, '$.chargeHead.Title'),
        @ChargeCode = JSON_VALUE(@JsonData, '$.chargeHead.ChargeCode');
		

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;


     --     EDIT MODE VALIDATION
    

    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM TBL_CHRG_HEAD WHERE row_id = @RowId)
    BEGIN
        -- Get existing values
        SELECT
            @DbTitle      = title,
            @DbChargeCode = chrg_code
        FROM TBL_CHRG_HEAD
        WHERE row_id = @RowId;

        -- If nothing changed → allow save
        IF (@DbTitle = @Title AND @DbChargeCode = @ChargeCode)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate TITLE check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_CHRG_HEAD WHERE title = @Title AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END

        -- Duplicate CHARGE CODE check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_CHRG_HEAD WHERE chrg_code = @ChargeCode AND row_id <> @RowId )
        BEGIN
            SELECT 0 AS IsValid, 'Charge Code already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
   
        --    NEW MODE VALIDATION
        

        IF EXISTS ( SELECT 1 FROM TBL_CHRG_HEAD WHERE title = @Title )
        BEGIN
            SELECT 0 AS IsValid, 'Title already exists.' AS [Message];
            RETURN;
        END

        IF EXISTS ( SELECT 1 FROM TBL_CHRG_HEAD WHERE chrg_code = @ChargeCode )
        BEGIN
            SELECT 0 AS IsValid, 'Charge Code already exists.' AS [Message];
            RETURN;
        END
    END



    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
