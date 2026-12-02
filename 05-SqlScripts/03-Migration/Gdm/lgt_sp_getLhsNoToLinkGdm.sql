SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_getLhsNoToLinkGdm
    @nVehicleNoRowId int,
    @nLoginBranchRowId int,
    @GdmBranchRowId int = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IsRoute int =
        ISNULL((SELECT TOP (1) def_value FROM dbo.tbl_app_config_var WHERE var_name = 'IsRouteComp'), 0);

    SELECT CAST(h.row_id AS varchar(20)) AS Code,
           h.lhs_no AS Text
    FROM dbo.tbl_lhs_head h
    INNER JOIN dbo.tbl_vehicle_master v ON v.row_id2lhs_Head = h.row_id
    INNER JOIN dbo.tbl_app_list_elm s ON s.row_id = h.lhs_status2app_elm
    WHERE v.vehicle2branch = @nLoginBranchRowId
      AND h.lhs_curr_br2branch = @nLoginBranchRowId
      AND v.row_id = @nVehicleNoRowId
      AND s.elm_ref IN ('INITIATED', 'LHS_DISPATCHED', 'PARKED')
      AND
      (
          @IsRoute NOT IN (1, 2)
          OR EXISTS
             (
                 SELECT 1
                 FROM dbo.tbl_lhs_route_seq r
                 WHERE r.lhs_route2lhs_head = h.row_id
                   AND r.lhs_via_br_2branches = @GdmBranchRowId
             )
      );
END;

GO
