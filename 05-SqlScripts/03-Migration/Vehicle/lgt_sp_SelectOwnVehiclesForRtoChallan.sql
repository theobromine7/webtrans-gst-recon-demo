SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.lgt_sp_SelectOwnVehiclesForRtoChallan', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_SelectOwnVehiclesForRtoChallan AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE dbo.lgt_sp_SelectOwnVehiclesForRtoChallan
    @nTopRows INT,
    @sUserSearchText VARCHAR(100),
    @sUmbrellaSearchText VARCHAR(100),
    @sExcludeRowIds VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nOwnedVehicleType INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');
    DECLARE @sSearch VARCHAR(100) = NULLIF(LTRIM(RTRIM(@sUserSearchText)), '');

    SELECT TOP (@nTopRows)
        vehicle.row_id AS Code,
        vehicle.rto_no AS Text,
        vehicleType.type_id AS VehicleType
    FROM dbo.TBL_VEHICLE_MASTER vehicle
    LEFT JOIN dbo.TBL_VEHICLE_TYPE vehicleType
        ON vehicleType.row_id = vehicle.vehicle2vehicle_type
    WHERE vehicle.vehicle_ownership2app_elm = @nOwnedVehicleType
      AND NULLIF(LTRIM(RTRIM(vehicle.rto_no)), '') IS NOT NULL
      AND (@sSearch IS NULL OR vehicle.rto_no LIKE '%' + @sSearch + '%')
      AND (
            ISNULL(NULLIF(@sExcludeRowIds, ''), '-1') = '-1'
            OR vehicle.row_id NOT IN
               (
                   SELECT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
                   FROM STRING_SPLIT(@sExcludeRowIds, ',')
                   WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL
               )
          )
    ORDER BY vehicle.rto_no;
END
GO

IF EXISTS
(
    SELECT 1
    FROM dbo.s_combo_dialog_config
    WHERE LOWER(id) = LOWER('SelectOwnVehiclesForRtoChallan')
      AND version = 0
)
BEGIN
    DELETE FROM dbo.s_combo_dialog_config
    WHERE LOWER(id) = LOWER('SelectOwnVehiclesForRtoChallan')
      AND version = 0;
END
GO

INSERT INTO dbo.s_combo_dialog_config
(
    id, combo_dialog_mode, is_dual_setup, version, active, title,
    user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
    data_view_columns, method_type, cs_method_id, sql_query
)
VALUES
(
    'SelectOwnVehiclesForRtoChallan', 1, 0, 0, 1, 'Select Own Vehicle(s)',
    1, 1, 200, 1,
    '[{ "title": "RTO Number", "data": "Text", "width": 170 },
      { "title": "Vehicle Type", "data": "VehicleType", "width": 170 }]',
    1, '', 'lgt_sp_SelectOwnVehiclesForRtoChallan'
);
GO
