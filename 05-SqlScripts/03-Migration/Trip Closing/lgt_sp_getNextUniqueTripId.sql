CREATE OR ALTER PROCEDURE dbo.lgt_sp_getNextUniqueTripId
    @DepartmentRowId INT = NULL,
    @BranchRowId INT = NULL,
    @State INT = NULL,
    @TripCategory INT = NULL,
    @ComponentName VARCHAR(20),
    @GeneratedSeriesNumber VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF UPPER(ISNULL(@ComponentName, '')) <> 'TRIP'
        THROW 51020, 'This procedure may only generate TRIP numbers.', 1;

    DECLARE @MaxExistingSequence BIGINT;
    DECLARE @Attempt INT = 0;

    /* The existing Trip IDs are the source of truth.  If the number-scheme
       table was restored/reset, start from the highest existing numeric ID. */
    SELECT @MaxExistingSequence = MAX(TRY_CONVERT(BIGINT, NULLIF(LTRIM(RTRIM(trip_id)), '')))
    FROM dbo.tbl_trip WITH (UPDLOCK, HOLDLOCK);

    IF @MaxExistingSequence IS NOT NULL
    BEGIN
        UPDATE dbo.TBL_NUM_SCHEME_TRIP WITH (UPDLOCK, HOLDLOCK)
        SET LastSequence = @MaxExistingSequence
        WHERE UPPER(ISNULL(ComponentName, '')) = 'TRIP'
          AND ISNULL(LastSequence, 0) < @MaxExistingSequence;
    END;

    WHILE @Attempt < 1000
    BEGIN
        SET @GeneratedSeriesNumber = '';
        EXEC dbo.lgt_sp_generate_doc_SeriesNumber
            @DepartmentRowId = @DepartmentRowId,
            @BranchRowId = @BranchRowId,
            @State = @State,
            @TripCategory = @TripCategory,
            @ComponentName = 'TRIP',
            @GeneratedSeriesNumber = @GeneratedSeriesNumber OUTPUT;

        IF NULLIF(LTRIM(RTRIM(@GeneratedSeriesNumber)), '') IS NULL
            THROW 51021, 'Trip number generation returned an empty value.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.tbl_trip WITH (UPDLOCK, HOLDLOCK)
            WHERE trip_id = @GeneratedSeriesNumber
        )
            RETURN;

        SET @Attempt += 1;
    END;

    THROW 51022, 'Unable to generate a unique Trip ID after 1000 attempts.', 1;
END;
GO
