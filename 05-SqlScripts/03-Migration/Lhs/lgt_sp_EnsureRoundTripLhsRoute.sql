SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_EnsureRoundTripLhsRoute
    @nLhsHeadRowId int,
    @lIsNewLhsEntry bit
AS
BEGIN
    SET NOCOUNT ON;

    IF @lIsNewLhsEntry = 0
       OR NOT EXISTS
          (
              SELECT 1
              FROM dbo.tbl_lhs_head
              WHERE row_id = @nLhsHeadRowId
                AND is_round_trip = 1
          )
       OR EXISTS
          (
              SELECT 1
              FROM dbo.tbl_lhs_route_seq r
              INNER JOIN dbo.tbl_lhs_head h ON h.row_id = r.lhs_route2lhs_head
              WHERE r.lhs_route2lhs_head = @nLhsHeadRowId
                AND r.lhs_via_br_2branches = h.lhs_org_br2branch
                AND ISNULL(r.isfinalbr, 0) = 1
          )
        RETURN;

    DECLARE @maxSequence int =
        ISNULL((SELECT MAX(seq_no) FROM dbo.tbl_lhs_route_seq WHERE lhs_route2lhs_head = @nLhsHeadRowId), 0);
    IF @maxSequence = 0 RETURN;
    DECLARE @originBranch int,
            @currentFromBranch int,
            @nextReturnBranch int,
            @routeStatus int,
            @distance float,
            @returnSequence int = @maxSequence;

    SELECT @originBranch = lhs_org_br2branch
    FROM dbo.tbl_lhs_head
    WHERE row_id = @nLhsHeadRowId;

    /* The master route can contain the origin as its first row. It represents
       the already-departed starting point, not the final return arrival. */
    UPDATE dbo.tbl_lhs_route_seq
    SET parked_datetime = ISNULL(parked_datetime, ISNULL(linked_dt, GETDATE())),
        dispatched_datetime = ISNULL(dispatched_datetime, ISNULL(linked_dt, GETDATE()))
    WHERE lhs_route2lhs_head = @nLhsHeadRowId
      AND seq_no <= @maxSequence
      AND lhs_via_br_2branches = @originBranch;

    SELECT TOP (1)
           @currentFromBranch = lhs_via_br_2branches,
           @routeStatus = lhs_route_status2app_list_elm
    FROM dbo.tbl_lhs_route_seq
    WHERE lhs_route2lhs_head = @nLhsHeadRowId
      AND seq_no <= @maxSequence
    ORDER BY seq_no DESC, row_id DESC;

    DECLARE return_route CURSOR LOCAL FAST_FORWARD FOR
        SELECT lhs_via_br_2branches, distance
        FROM dbo.tbl_lhs_route_seq
        WHERE lhs_route2lhs_head = @nLhsHeadRowId
          AND seq_no < @maxSequence
          AND lhs_via_br_2branches <> @originBranch
        ORDER BY seq_no DESC, row_id DESC;

    OPEN return_route;
    FETCH NEXT FROM return_route INTO @nextReturnBranch, @distance;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @returnSequence += 1;

        INSERT dbo.tbl_lhs_route_seq
        (
            row_id, linked_dt, seq_no, lhs_route2lhs_head,
            lhs_route_add2branch, lhs_via_br_2branches,
            lhs_route_status2app_list_elm, distance, isfinalbr
        )
        VALUES
        (
            NEXT VALUE FOR dbo.seq_lhs_route_seq, GETDATE(), @returnSequence, @nLhsHeadRowId,
            @currentFromBranch, @nextReturnBranch, @routeStatus, @distance, 0
        );

        SET @currentFromBranch = @nextReturnBranch;
        FETCH NEXT FROM return_route INTO @nextReturnBranch, @distance;
    END;

    CLOSE return_route;
    DEALLOCATE return_route;

    SET @returnSequence += 1;
    INSERT dbo.tbl_lhs_route_seq
    (
        row_id, linked_dt, seq_no, lhs_route2lhs_head,
        lhs_route_add2branch, lhs_via_br_2branches,
        lhs_route_status2app_list_elm, distance, isfinalbr
    )
    VALUES
    (
        NEXT VALUE FOR dbo.seq_lhs_route_seq, GETDATE(), @returnSequence, @nLhsHeadRowId,
        @currentFromBranch, @originBranch, @routeStatus, NULL, 1
    );

    UPDATE dbo.tbl_lhs_route_seq
    SET isfinalbr = CASE WHEN seq_no = @returnSequence THEN 1 ELSE 0 END
    WHERE lhs_route2lhs_head = @nLhsHeadRowId;
END;

GO
