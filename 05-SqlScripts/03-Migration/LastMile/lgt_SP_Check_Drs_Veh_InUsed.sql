if exists(select 1 from sys.objects where lower(name) = lower('lgt_SP_Check_Drs_Veh_InUsed') and type = 'P')
begin
   drop procedure lgt_SP_Check_Drs_Veh_InUsed;
end

go
CREATE  PROCEDURE dbo.lgt_SP_Check_Drs_Veh_InUsed
(
    @VehRowId VARCHAR(MAX),
    @VehicleNo VARCHAR(100)
)
AS
BEGIN
    SET NOCOUNT ON;
	set @VehRowId=CAST(@VehRowId as int)
    DECLARE @isApplyCondition INT = 0;
    DECLARE @settledStatus INT =
        dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS', 'SETTLED');

    SELECT @isApplyCondition = ISNULL(def_value, 0)
    FROM TBL_APP_CONFIG_VAR
    WHERE var_name = 'LGT_IS_COM_VEHICLE_TRAN';

    IF (@isApplyCondition = 1)
    BEGIN
        DECLARE @TempoSheetNos VARCHAR(MAX);

        SELECT @TempoSheetNos =
            STRING_AGG(temposheet_no, ', ')
        FROM TBL_TEMPOSHEET_HEAD
        WHERE ts_vehicle2vehicle = @VehRowId
          AND ISNULL(ts_status2app_elm, 0) <> @settledStatus;

        IF ISNULL(@TempoSheetNos, '') <> ''
        BEGIN
            SELECT
                'Vehicle No. ' + @VehicleNo +
                ' is already used in Tempo Sheet(s): ' +
                @TempoSheetNos +
                '. Please settle the Tempo Sheet(s) before using this vehicle.'
                AS ErrorMessage;
        END
    END
END