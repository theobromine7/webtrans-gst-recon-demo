IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_SP_CheckTemposheetAlredyInUsed') 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_SP_CheckTemposheetAlredyInUsed;
END
GO

CREATE PROCEDURE [dbo].[lgt_SP_CheckTemposheetAlredyInUsed]
(
@TemposheetNo int
)
AS
BEGIN
    DECLARE @SettledStatusId INT = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED');

    SELECT temposheet_no
    FROM TBL_TEMPOSHEET_HEAD
    WHERE row_id = @TemposheetNo
      AND ts_status2app_elm = @SettledStatusId
END