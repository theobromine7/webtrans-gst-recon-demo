SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_checkDispatch_LHS_GDM
    @LoginBranch int,
    @LHSId int,
    @IsOk int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @IsOk = 0;

    DECLARE @targetSequence int;
    SELECT @targetSequence = MIN(seq_no)
    FROM dbo.tbl_lhs_route_seq
    WHERE lhs_route2lhs_head = @LHSId
      AND lhs_via_br_2branches = @LoginBranch
      AND dispatched_datetime IS NULL;

    IF @targetSequence IS NULL
        RETURN;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.tbl_lhs_route_seq earlier
        WHERE earlier.lhs_route2lhs_head = @LHSId
          AND earlier.seq_no < @targetSequence
          AND earlier.dispatched_datetime IS NULL
          AND EXISTS
          (
              SELECT 1
              FROM dbo.tbl_lhs_det d
              INNER JOIN dbo.tbl_gdm_head g ON g.row_id = d.lhs_gdm2gdm_head
              WHERE d.lhs_det2lhs_head = @LHSId
                AND g.gdm_to_br2branch = earlier.lhs_via_br_2branches
          )
    )
        SET @IsOk = 1;
END;

GO
