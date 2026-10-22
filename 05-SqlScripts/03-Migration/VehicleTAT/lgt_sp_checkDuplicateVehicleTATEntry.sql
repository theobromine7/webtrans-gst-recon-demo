-- select * from tbl_vehicle_tat


IF EXISTS ( SELECT 1   FROM sys.objects     WHERE name = 'lgt_sp_checkDuplicateVehicleTATEntry'   AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateVehicleTATEntry;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_checkDuplicateVehicleTATEntry]
(
    @flag INT,
    @RowId INT,
    @Customer INT = NULL,
    @FromBranch INT = NULL,
    @ToBranch INT = NULL,
    @FromCity INT = NULL,   
    @ToCity INT = NULL,     
    @FromKM FLOAT = NULL,
    @ToKM FLOAT = NULL   
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DuplicateCount INT = 0;
	IF (@Customer = -1)    SET @Customer = NULL;


    ---------------------------------------------------------
    -- FLAG = 0  Branch Level Duplicate Check
    ---------------------------------------------------------
    IF (@flag = 0)
    BEGIN
        SELECT @DuplicateCount = COUNT(1)
        FROM tbl_vehicle_tat
        WHERE dktFlag = 0
          AND from_branch2branch = @FromBranch
          AND to_branch2branch = @ToBranch
          AND 
          (
              (@Customer IS NULL AND customer2bus_cust IS NULL)
              OR
              (@Customer IS NOT NULL AND customer2bus_cust = @Customer)
          )
          AND ISNULL(row_id,0) <> ISNULL(@RowId,0);
    END

    ---------------------------------------------------------
    -- FLAG = 1 City Level Duplicate Check
    ---------------------------------------------------------
    ELSE IF (@flag = 1)
    BEGIN
        SELECT @DuplicateCount = COUNT(1)
        FROM tbl_vehicle_tat
        WHERE dktFlag = 1
          AND from_city2city = @FromCity
          AND to_city2city = @ToCity
          AND 
          (
              (@Customer IS NULL AND customer2bus_cust IS NULL)
              OR
              (@Customer IS NOT NULL AND customer2bus_cust = @Customer)
          )
          AND ISNULL(row_id,0) <> ISNULL(@RowId,0);
    END

    ---------------------------------------------------------
    -- FLAG = 2   KM Range Duplicate Check
    ---------------------------------------------------------
    ELSE IF (@flag = 2)
    BEGIN
        SELECT @DuplicateCount = COUNT(1)
        FROM tbl_vehicle_tat
        WHERE dktFlag = 2
          AND from_km = @FromKM
          AND to_km = @ToKM
          AND 
          (
              (@Customer IS NULL AND customer2bus_cust IS NULL)
              OR
              (@Customer IS NOT NULL AND customer2bus_cust = @Customer)
          )
          AND ISNULL(row_id,0) <> ISNULL(@RowId,0);
    END

    SELECT @DuplicateCount;
END
GO
