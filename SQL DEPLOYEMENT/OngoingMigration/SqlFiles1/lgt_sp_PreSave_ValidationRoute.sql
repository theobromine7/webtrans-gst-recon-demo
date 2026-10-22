IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_ValidationRoute') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_ValidationRoute;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_ValidationRoute
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId           NVARCHAR(50),
        @RouteName       NVARCHAR(200),
        @FromBranchCode    NVARCHAR(50),
        @ToBranchCode      NVARCHAR(50),
        @DbRouteName     NVARCHAR(200),
        @DbFromBranchCode  NVARCHAR(50),
        @DbToBranchCode    NVARCHAR(50),
        @FromBranchName    NVARCHAR(200),
        @ToBranchName      NVARCHAR(200),
        @ErrorMessage    NVARCHAR(500);

   
    SELECT
        @RowId         = JSON_VALUE(@JsonData, '$.routeMaster.RowId'),
        @RouteName     = JSON_VALUE(@JsonData, '$.routeMaster.RouteName'),
        @FromBranchCode  = JSON_VALUE(@JsonData, '$.routeMaster.FromBranch.Code'),
        @ToBranchCode    = JSON_VALUE(@JsonData, '$.routeMaster.ToBranch.Code');

    
    IF (@RowId IS NULL OR @RowId = '' OR @RowId = '-1')
        SET @RowId = NULL;

    
    IF @RowId IS NOT NULL
       AND EXISTS (SELECT 1 FROM tbl_route_master WHERE row_id = @RowId)
    BEGIN
      
        SELECT
            @DbRouteName    = route_name,
            @DbFromBranchCode = frombr2site,
            @DbToBranchCode   = tobr2site
        FROM tbl_route_master
        WHERE row_id = @RowId;
     
        IF (@DbRouteName = @RouteName AND @DbFromBranchCode = @FromBranchCode AND @DbToBranchCode = @ToBranchCode)
        BEGIN
            SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM tbl_route_master WHERE route_name = @RouteName AND row_id <> @RowId)
        BEGIN
            SELECT 0 AS IsValid, 'Route Name already exists.' AS [Message];
            RETURN;
        END

     -- Route combination duplicate (excluding self)

        IF EXISTS (SELECT 1 FROM tbl_route_master WHERE frombr2site = @FromBranchCode AND tobr2site = @ToBranchCode AND row_id <> @RowId )
        BEGIN
            SELECT @FromBranchName = branch_name FROM TBL_BRANCH WHERE row_id = @FromBranchCode;
            SELECT @ToBranchName   = branch_name FROM TBL_BRANCH WHERE row_id = @ToBranchCode;

            SET @ErrorMessage =
                'Route already exists between ' +
                ISNULL(@FromBranchName, 'Unknown') +
                ' and ' +
                ISNULL(@ToBranchName, 'Unknown') + '.';

            SELECT 0 AS IsValid, @ErrorMessage AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
        IF EXISTS ( SELECT 1 FROM tbl_route_master WHERE route_name = @RouteName)
        BEGIN
            SELECT 0 AS IsValid, 'Route Name already exists.' AS [Message];
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM tbl_route_master WHERE frombr2site = @FromBranchCode AND tobr2site = @ToBranchCode )
        BEGIN
            SELECT @FromBranchName = branch_name FROM TBL_BRANCH WHERE row_id = @FromBranchCode;
            SELECT @ToBranchName   = branch_name FROM TBL_BRANCH WHERE row_id = @ToBranchCode;

            SET @ErrorMessage =
                'Route already exists between ' +
                ISNULL(@FromBranchName, 'Unknown') +
                ' and ' +
                ISNULL(@ToBranchName, 'Unknown') + '.';

            SELECT 0 AS IsValid, @ErrorMessage AS [Message];
            RETURN;
        END
    END
	
    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];
END
GO




