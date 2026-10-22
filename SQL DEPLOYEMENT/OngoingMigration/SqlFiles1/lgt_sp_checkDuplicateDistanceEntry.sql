IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_checkDuplicateDistanceEntry') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateDistanceEntry;
END
GO

CREATE PROCEDURE lgt_sp_checkDuplicateDistanceEntry  
(
    @flag INT, 
    @RowId INT = NULL,      -- Current row id (edit mode)
    @FromBranch INT = NULL,  
    @ToBranch INT = NULL,  
    @FromBranchA INT = NULL,  
    @ToArea INT = NULL,
    @FromPincode INT = NULL,  
    @ToPincode INT = NULL  
)
AS  
BEGIN  
    SET NOCOUNT ON;  

    DECLARE @IsDuplicate BIT = 0;

    -- Branch To Branch
    IF @flag = 0  
    BEGIN  
        IF EXISTS (
            SELECT 1
            FROM tbl_BranchToBranch
            WHERE From_branch2branch = @FromBranch
              AND To_branch2branch = @ToBranch
              AND (@RowId IS NULL OR row_id <> @RowId)
        )
        BEGIN
            SET @IsDuplicate = 1;
        END
    END  

    -- Branch To Area
    ELSE IF @flag = 1  
    BEGIN  
        IF EXISTS (
            SELECT 1
            FROM dbo.tbl_BranchToArea
            WHERE From_branch2branch = @FromBranchA
              AND To_area2area = @ToArea
              AND (@RowId IS NULL OR row_id <> @RowId)
        )
        BEGIN
            SET @IsDuplicate = 1;
        END
    END  

    -- Pincode To Pincode
    ELSE IF @flag = 2  
    BEGIN  
        IF EXISTS (
            SELECT 1
            FROM tbl_PincodeToPincode
            WHERE From_pincode2area = @FromPincode
              AND To_pincode2area = @ToPincode
              AND (@RowId IS NULL OR row_id <> @RowId)
        )
        BEGIN
            SET @IsDuplicate = 1;
        END
    END  

    SELECT @IsDuplicate AS DuplicateCount;
END  
GO
