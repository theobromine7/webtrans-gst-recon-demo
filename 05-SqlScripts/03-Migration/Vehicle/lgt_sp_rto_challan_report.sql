SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.lgt_sp_rto_challan_report', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_rto_challan_report AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE dbo.lgt_sp_rto_challan_report
    @sFromDate VARCHAR(20) = NULL,
    @sToDate VARCHAR(20) = NULL,
    @sVehicleRowIds VARCHAR(MAX) = '-1',
    @sStatus VARCHAR(50) = NULL,
    @sSearchText NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @dFromDate DATE = TRY_CONVERT(DATE, NULLIF(@sFromDate, ''));
    DECLARE @dToDate DATE = TRY_CONVERT(DATE, NULLIF(@sToDate, ''));
    DECLARE @sCleanStatus VARCHAR(50) = NULLIF(LTRIM(RTRIM(@sStatus)), '');
    DECLARE @sCleanSearch NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@sSearchText)), '');
    DECLARE @lAllVehicles BIT = CASE WHEN ISNULL(NULLIF(@sVehicleRowIds, ''), '-1') = '-1' THEN 1 ELSE 0 END;

    SELECT
       -- challan.row_id AS RowId,
        ISNULL(challan.rto_no, '') AS VehicleNo,
        ISNULL(challan.challan_no, '') AS ChallanNo,
        challan.challan_date AS ChallanDate,
        ISNULL(challan.challan_amount, 0) AS ChallanAmount,
        ISNULL(challan.status, '') AS Status,
        ISNULL(challan.state, '') AS State,
        CASE WHEN ISJSON(challan.challan_for) = 1 THEN ISNULL(COALESCE(
            JSON_VALUE(challan.challan_for, '$.Text'), JSON_VALUE(challan.challan_for, '$.text'),
            JSON_VALUE(challan.challan_for, '$.Name'), JSON_VALUE(challan.challan_for, '$.name'),
            JSON_VALUE(challan.challan_for, '$.Value'), JSON_VALUE(challan.challan_for, '$.value'),
            JSON_VALUE(challan.challan_for, '$.description'), JSON_VALUE(challan.challan_for, '$.offence')
        ), '') ELSE ISNULL(challan.challan_for, '') END AS ChallanFor,
        ISNULL(challan.violator_name, '') AS ViolatorName,
        ISNULL(challan.owner_name, '') AS OwnerName,
        ISNULL(challan.dl_rc_number, '') AS DlRcNumber,
        ISNULL(challan.rto_name, '') AS RtoName,
        ISNULL(challan.challan_location, '') AS ChallanLocation,
        ISNULL(challan.long_lat, '') AS MapCoordinates,
        CASE WHEN ISJSON(challan.investigate_under) = 1 THEN ISNULL(COALESCE(
            JSON_VALUE(challan.investigate_under, '$.Text'), JSON_VALUE(challan.investigate_under, '$.text'),
            JSON_VALUE(challan.investigate_under, '$.Name'), JSON_VALUE(challan.investigate_under, '$.name'),
            JSON_VALUE(challan.investigate_under, '$.description'), JSON_VALUE(challan.investigate_under, '$.offence')
        ), '') ELSE ISNULL(challan.investigate_under, '') END AS ViolationDetails,
        ISNULL(challan.court_status, '') AS CourtStatus,
        ISNULL(challan.court_name, '') AS CourtName,
        ISNULL(challan.payment_source, '') AS PaymentSource,
        challan.payment_date AS PaymentDate,
        ISNULL(challan.transaction_id, '') AS TransactionId,
        ISNULL(challan.receipt_no, '') AS ReceiptNo,
        ISNULL(challan.vehicle_class, '') AS VehicleClass,
        ISNULL(challan.vehicle_type, '') AS VehicleType,
        ISNULL(challan.challan_remark, '') AS Remark,
        challan.createdt AS CreatedOn,
        challan.updatedt AS UpdatedOn
    FROM dbo.tbl_rto_challen_data challan
    WHERE (@dFromDate IS NULL OR challan.challan_date >= @dFromDate)
      AND (@dToDate IS NULL OR challan.challan_date < DATEADD(DAY, 1, @dToDate))
      AND (
            @lAllVehicles = 1
            OR challan.vehicle_row_id IN
               (
                   SELECT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
                   FROM STRING_SPLIT(@sVehicleRowIds, ',')
                   WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL
               )
          )
      AND (@sCleanStatus IS NULL OR challan.status = @sCleanStatus)
      AND (
            @sCleanSearch IS NULL
            OR challan.challan_no LIKE '%' + @sCleanSearch + '%'
            OR challan.rto_no LIKE '%' + @sCleanSearch + '%'
            OR challan.owner_name LIKE '%' + @sCleanSearch + '%'
            OR challan.violator_name LIKE '%' + @sCleanSearch + '%'
            OR challan.challan_location LIKE '%' + @sCleanSearch + '%'
            OR challan.rto_name LIKE '%' + @sCleanSearch + '%'
          )
    ORDER BY challan.challan_date DESC, challan.row_id DESC;
END
GO

-- Example:
-- EXEC dbo.lgt_sp_rto_challan_report
--      @sFromDate = '2026-01-01', @sToDate = '2026-12-31',
--      @sVehicleRowIds = '-1', @sStatus = NULL, @sSearchText = NULL;
