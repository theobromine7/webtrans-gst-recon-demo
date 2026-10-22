
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Vehicle_Type')
AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Vehicle_Type;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Vehicle_Type
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId        NVARCHAR(50),
        @VehicleType        NVARCHAR(50),
        @DbVehicleType     NVARCHAR(50);

    SELECT
        @RowId = JSON_VALUE(@JsonData, '$.VehicalType.RowId'),
        @VehicleType = JSON_VALUE(@JsonData, '$.VehicalType.type_id');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
     --     EDIT MODE VALIDATION
     

    IF @RowId IS NOT NULL  
	AND EXISTS (SELECT 1 FROM TBL_VEHICLE_TYPE WHERE row_id = @RowId)
    BEGIN
        -- Get existing HSN
        SELECT
            @DbVehicleType = type_id
        FROM TBL_VEHICLE_TYPE
        WHERE row_id = @RowId;

        -- If HSN not changed → allow save
        IF (@DbVehicleType = @VehicleType)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate Vehicle check (excluding self)
        IF EXISTS ( SELECT 1 FROM TBL_VEHICLE_TYPE WHERE type_id = @VehicleType AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Vehicle Type already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
         
     --      ADD MODE VALIDATION
       

        IF EXISTS ( SELECT 1 FROM TBL_VEHICLE_TYPE WHERE type_id = @VehicleType )
        BEGIN
            SELECT 0 AS IsValid, 'Vehicle Type already exists.' AS [Message];
            RETURN;
        END
    END

    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO
