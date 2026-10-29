
CREATE OR ALTER PROCEDURE dbo.lgt_sp_ensureTripClosingTripId
    @nRowId INT,
    @nLoginBranchRowId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISNULL(@nRowId, 0) <= 0
        RETURN;

    BEGIN TRANSACTION;

    DECLARE @BranchRowId INT = @nLoginBranchRowId;
    DECLARE @GeneratedTripNo VARCHAR(30) = '';

    SELECT @BranchRowId = ISNULL(@BranchRowId, trip_create2branch)
    FROM dbo.tbl_trip WITH (UPDLOCK, HOLDLOCK)
    WHERE row_id = @nRowId;

    IF NOT EXISTS (SELECT 1 FROM dbo.tbl_trip WHERE row_id = @nRowId)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51010, 'Trip row id was not found.', 1;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.tbl_trip WITH (UPDLOCK, HOLDLOCK)
        WHERE row_id = @nRowId
          AND NULLIF(LTRIM(RTRIM(ISNULL(trip_id, ''))), '') IS NULL
    )
    BEGIN
        EXEC dbo.lgt_sp_getNextUniqueTripId
            @DepartmentRowId = NULL,
            @BranchRowId = @BranchRowId,
            @State = NULL,
            @TripCategory = NULL,
            @ComponentName = 'TRIP',
            @GeneratedSeriesNumber = @GeneratedTripNo OUTPUT;

        IF NULLIF(LTRIM(RTRIM(@GeneratedTripNo)), '') IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            THROW 51011, 'Trip number generation returned an empty value.', 1;
        END;

        UPDATE dbo.tbl_trip
        SET trip_id = @GeneratedTripNo
        WHERE row_id = @nRowId
          AND NULLIF(LTRIM(RTRIM(ISNULL(trip_id, ''))), '') IS NULL;
    END;

    COMMIT TRANSACTION;
END;
GO
