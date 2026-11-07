IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_fetch_own_vehicle' 
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_fetch_own_vehicle;
GO
create PROCEDURE dbo.lgt_sp_fetch_own_vehicle
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ownvehicle INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE','OWNED');

    SELECT row_id AS Code,
           rto_no AS Text
      FROM dbo.TBL_VEHICLE_MASTER
     WHERE vehicle_ownership2app_elm = @ownvehicle
       AND NULLIF(LTRIM(RTRIM(rto_no)), '') IS NOT NULL;
END
GO