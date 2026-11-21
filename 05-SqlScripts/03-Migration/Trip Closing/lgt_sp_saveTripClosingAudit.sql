SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/*
    Guarantees Trip Closing creation/update audit fields.
    Existing creation values are preserved; only missing legacy values are
    backfilled. Every edit records the current update user and branch.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_saveTripClosingAudit
    @nTripRowId int,
    @nLoginUserRowId int,
    @nLoginBranchRowId int,
    @lIsNewEntry bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(@nTripRowId, 0) <= 0
        THROW 51020, 'Trip row id is required to save Trip Closing audit fields.', 1;

    UPDATE dbo.tbl_trip
    SET
        createDate = ISNULL(createDate, GETDATE()),
        createdBy = CASE
            WHEN ISNULL(createdBy, 0) <= 0 AND ISNULL(@nLoginUserRowId, 0) > 0
                THEN @nLoginUserRowId ELSE createdBy END,
        trip_create2user = CASE
            WHEN ISNULL(trip_create2user, 0) <= 0
                THEN COALESCE(NULLIF(createdBy, 0), NULLIF(@nLoginUserRowId, 0), trip_create2user)
            ELSE trip_create2user END,
        trip_create2branch = CASE
            WHEN ISNULL(trip_create2branch, 0) <= 0 AND ISNULL(@nLoginBranchRowId, 0) > 0
                THEN @nLoginBranchRowId ELSE trip_create2branch END,
        updateDate = CASE WHEN ISNULL(@lIsNewEntry, 0) = 0 THEN GETDATE() ELSE updateDate END,
        updatedBy = CASE
            WHEN ISNULL(@lIsNewEntry, 0) = 0 AND ISNULL(@nLoginUserRowId, 0) > 0
                THEN @nLoginUserRowId ELSE updatedBy END,
        trip_update2branch = CASE
            WHEN ISNULL(@lIsNewEntry, 0) = 0 AND ISNULL(@nLoginBranchRowId, 0) > 0
                THEN @nLoginBranchRowId ELSE trip_update2branch END
    WHERE row_id = @nTripRowId;

	update tbl_trip set updateDate=GETDATE(),trip_update2branch=@nLoginBranchRowId
	,updatedBy=@nLoginUserRowId where row_id=@nTripRowId
END;
GO
