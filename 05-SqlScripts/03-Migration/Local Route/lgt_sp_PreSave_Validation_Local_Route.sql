IF EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_Local_Route')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_Local_Route;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_Local_Route
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId             INT,
        @RouteName         VARCHAR(200),
        @BranchRowId       INT,
        @DbRouteName       VARCHAR(200),
        @DbBranchRowId     INT;

    SELECT
        @RowId       = JSON_VALUE(@JsonData,'$.localRoute.RowId'),
        @RouteName   = JSON_VALUE(@JsonData,'$.localRoute.RouteName'),
        @BranchRowId = JSON_VALUE(@JsonData,'$.localRoute.Branch.Code');

    IF (@RowId IS NULL OR @RowId = -1)
        SET @RowId = NULL;


    ----------------------------------------------------
    -- EDIT MODE VALIDATION
    ----------------------------------------------------
    IF @RowId IS NOT NULL
       AND EXISTS
       (
            SELECT 1
            FROM TBL_LOCAL_ROUTE
            WHERE row_id = @RowId
       )
    BEGIN

        SELECT
            @DbRouteName   = local_route_name,
            @DbBranchRowId = branch2branch
        FROM TBL_LOCAL_ROUTE
        WHERE row_id = @RowId;

        -- No change made
        IF(ISNULL(@DbRouteName,'') = ISNULL(@RouteName,'')
           AND ISNULL(@DbBranchRowId,0) = ISNULL(@BranchRowId,0))
        BEGIN
            SELECT 1 AS IsValid,
                   'Validation passed.' AS [Message];
            RETURN;
        END

        -- Duplicate check excluding self
        IF EXISTS
        (
            SELECT 1
            FROM TBL_LOCAL_ROUTE
            WHERE local_route_name = @RouteName
              AND branch2branch = @BranchRowId
              AND row_id <> @RowId
        )
        BEGIN
            SELECT 0 AS IsValid,
                   'Local Route already exists for selected Branch.' AS [Message];
            RETURN;
        END

    END
    ELSE
    BEGIN

        ----------------------------------------------------
        -- CREATE MODE VALIDATION
        ----------------------------------------------------

        IF EXISTS
        (
            SELECT 1
            FROM TBL_LOCAL_ROUTE
            WHERE local_route_name = @RouteName
              AND branch2branch = @BranchRowId
        )
        BEGIN
            SELECT 0 AS IsValid,
                   'Local Route already exists for selected Branch.' AS [Message];
            RETURN;
        END

    END

    SELECT 1 AS IsValid,
           'Validation passed.' AS [Message];

END
GO