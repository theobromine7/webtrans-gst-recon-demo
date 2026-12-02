IF EXISTS (SELECT 1 FROM sys.objects WHERE lower(name) = lower('USP_FLEETX_UpdateVehicleGps_ByVehicleNo') AND type = 'P')
BEGIN
    DROP PROCEDURE USP_FLEETX_UpdateVehicleGps_ByVehicleNo;
END
GO

CREATE PROCEDURE USP_FLEETX_UpdateVehicleGps_ByVehicleNo
(
    @vehicle_number VARCHAR(30),
    @gps_latitude   VARCHAR(100) = '',
    @gps_longitude  VARCHAR(100) = '',
    @speed          VARCHAR(30)  = '',
    @status         VARCHAR(100) = '',
    @current_status VARCHAR(50)  = '',
    @address        VARCHAR(500) = '',
    @last_updated_at VARCHAR(50) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @gps_datetime_converted DATETIME = NULL;

        -- FleetX sends lastUpdatedAt as epoch milliseconds (e.g. "1786089081000")
        IF ISNUMERIC(@last_updated_at) = 1 AND LEN(@last_updated_at) >= 10
        BEGIN
            SET @gps_datetime_converted = 
                DATEADD(SECOND, CAST(@last_updated_at AS BIGINT) / 1000, '1970-01-01');
        END

        UPDATE tbl_vehicle_master
        SET 
            gps_latitude    = NULLIF(@gps_latitude, ''),
            gps_longitude   = NULLIF(@gps_longitude, ''),
            speed           = NULLIF(@speed, ''),
            TransitStatus   = NULLIF(@status, ''),
            current_status  = NULLIF(@current_status, ''),
            gps_location    = NULLIF(@address, ''),
            gps_datetime    = ISNULL(@gps_datetime_converted, gps_datetime),
            TransitStatusDate = GETDATE(),
            location_source = 'FleetX',
            Tracking_Source = 'FleetX'
        WHERE rto_no = @vehicle_number;

        SELECT @@ROWCOUNT AS RowsAffected;

    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSev SMALLINT = ERROR_SEVERITY();
        DECLARE @ErrState SMALLINT = ERROR_STATE();
        RAISERROR (@ErrMsg, @ErrSev, @ErrState);
    END CATCH
END
GO