SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/*
    Persists DOC-tab exclusion state on every Trip Closing save.
    The original post-save procedure processes exclusions only during Final
    Close; this procedure also supports ordinary edit saves.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_saveTripClosingDocumentExclusions
    @nTripRowId int,
    @AllLhsHead nvarchar(max) = NULL,
    @AllDrsHead nvarchar(max) = NULL,
    @ExcLhsHead nvarchar(max) = NULL,
    @ExcDrsHead nvarchar(max) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISNULL(@nTripRowId, 0) <= 0
        THROW 51001, 'Trip row id is required to save document exclusions.', 1;

    DECLARE @AllLhs TABLE (RowId int PRIMARY KEY);
    DECLARE @AllDrs TABLE (RowId int PRIMARY KEY);
    DECLARE @ExcludedLhs TABLE (RowId int PRIMARY KEY);
    DECLARE @ExcludedDrs TABLE (RowId int PRIMARY KEY);

    INSERT INTO @AllLhs (RowId)
    SELECT DISTINCT TRY_CAST(value AS int)
    FROM STRING_SPLIT(ISNULL(@AllLhsHead, ''), ',')
    WHERE TRY_CAST(value AS int) IS NOT NULL;

    INSERT INTO @AllDrs (RowId)
    SELECT DISTINCT TRY_CAST(value AS int)
    FROM STRING_SPLIT(ISNULL(@AllDrsHead, ''), ',')
    WHERE TRY_CAST(value AS int) IS NOT NULL;

    INSERT INTO @ExcludedLhs (RowId)
    SELECT DISTINCT TRY_CAST(value AS int)
    FROM STRING_SPLIT(ISNULL(@ExcLhsHead, ''), ',')
    WHERE TRY_CAST(value AS int) IS NOT NULL;

    INSERT INTO @ExcludedDrs (RowId)
    SELECT DISTINCT TRY_CAST(value AS int)
    FROM STRING_SPLIT(ISNULL(@ExcDrsHead, ''), ',')
    WHERE TRY_CAST(value AS int) IS NOT NULL;

    /*
        Exclusion is optional. A browser may hold an older/stale document ID
        while the trip is being auto-saved before opening a child entry.
        Only IDs that belong to the current displayed document list may be
        applied; unrelated IDs are ignored instead of blocking Expense/Fuel/
        FASTag/Advance entry.
    */
    DELETE e
    FROM @ExcludedLhs e
    WHERE NOT EXISTS (SELECT 1 FROM @AllLhs a WHERE a.RowId = e.RowId);

    DELETE e
    FROM @ExcludedDrs e
    WHERE NOT EXISTS (SELECT 1 FROM @AllDrs a WHERE a.RowId = e.RowId);

    UPDATE lhs
       SET lhs.IsExcluded = CASE WHEN e.RowId IS NULL THEN 0 ELSE 1 END
    FROM dbo.TBL_LHS_HEAD lhs
    INNER JOIN @AllLhs a ON a.RowId = lhs.row_id
    LEFT JOIN @ExcludedLhs e ON e.RowId = lhs.row_id;

    UPDATE drs
       SET drs.IsExcluded = CASE WHEN e.RowId IS NULL THEN 0 ELSE 1 END
    FROM dbo.TBL_TEMPOSHEET_HEAD drs
    INNER JOIN @AllDrs a ON a.RowId = drs.row_id
    LEFT JOIN @ExcludedDrs e ON e.RowId = drs.row_id;
END;
GO
