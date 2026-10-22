
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_HsnMaster')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_HsnMaster;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_HsnMaster
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @HsnNo        NVARCHAR(50),
        @DbHsnNo      NVARCHAR(50);

 

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.hsnmaster.RowId'),
        @HsnNo = JSON_VALUE(@JsonData, '$.hsnmaster.HsnNo');

 

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM TBL_HSN_HEAD WHERE row_id = @RowId)
    BEGIN
        -- Get existing HSN
        SELECT
            @DbHsnNo = hsn_no
        FROM TBL_HSN_HEAD
        WHERE row_id = @RowId;

        -- If HSN not changed → allow save
        IF (@DbHsnNo = @HsnNo)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate HSN check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_HSN_HEAD WHERE hsn_no = @HsnNo AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'HSN No already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM TBL_HSN_HEAD WHERE hsn_no = @HsnNo )
        BEGIN
            SELECT 0 AS IsValid, 'HSN No already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
