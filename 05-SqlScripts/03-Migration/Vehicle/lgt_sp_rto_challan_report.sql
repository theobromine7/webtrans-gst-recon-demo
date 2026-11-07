SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.lgt_sp_rto_challan_report', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_rto_challan_report AS BEGIN SET NOCOUNT ON; END');
END
GO

alter PROCEDURE [dbo].[lgt_sp_rto_challan_report]    
    @sFromDate VARCHAR(20) = NULL,    
    @sToDate VARCHAR(20) = NULL,    
    @sVehicleRowIds VARCHAR(MAX) = '-1',    
    @sStatus VARCHAR(50) = NULL,    
    @sSearchText NVARCHAR(200) = NULL    
AS    
BEGIN    
    SET NOCOUNT ON;    
     DECLARE @nOwnedVehicleType INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED'); 

    DECLARE @dFromDate DATE =    
        TRY_CONVERT(DATE, NULLIF(@sFromDate, ''));    
    
    DECLARE @dToDate DATE =    
        TRY_CONVERT(DATE, NULLIF(@sToDate, ''));    
    
    DECLARE @sCleanStatus VARCHAR(50) =    
        NULLIF(LTRIM(RTRIM(@sStatus)), '');    
    
    DECLARE @sCleanSearch NVARCHAR(200) =    
        NULLIF(LTRIM(RTRIM(@sSearchText)), '');    
    
    DECLARE @lAllVehicles BIT =    
        CASE    
            WHEN ISNULL(NULLIF(LTRIM(RTRIM(@sVehicleRowIds)), ''), '-1') = '-1'    
            THEN 1    
            ELSE 0    
        END;    
    
    SELECT    
        ISNULL(challan.rto_no, '') AS VehicleNo,    
        ISNULL(challan.challan_no, '') AS ChallanNo,    
        challan.challan_date AS ChallanDate,    
        ISNULL(challan.challan_amount, 0) AS ChallanAmount,    
        ISNULL(challan.status, '') AS Status,    
        ISNULL(challan.state, '') AS State,    
    
        --CASE    
        --    WHEN ISJSON(challan.challan_for) = 1    
        --    THEN ISNULL(    
        --        COALESCE(    
        --            JSON_VALUE(challan.challan_for, '$.Text'),    
        --            JSON_VALUE(challan.challan_for, '$.text'),    
        --            JSON_VALUE(challan.challan_for, '$.Name'),    
        --            JSON_VALUE(challan.challan_for, '$.name'),    
        --            JSON_VALUE(challan.challan_for, '$.Value'),    
        --            JSON_VALUE(challan.challan_for, '$.value'),    
        --            JSON_VALUE(challan.challan_for, '$.description'),    
        --            JSON_VALUE(challan.challan_for, '$.offence')    
        --        ),    
        --        ''    
        --    )    
        --    ELSE ISNULL(challan.challan_for, '')    
        --END AS ChallanFor,    
   -- Extract offence descriptions from violation_details_json    
        CASE    
            WHEN ISJSON(challan.violation_details_json) = 1    
            THEN ISNULL(    
                (    
                    SELECT STRING_AGG(    
                        CAST(JSON_VALUE(j.[value], '$.offence') AS NVARCHAR(MAX)),    
                        N', '    
                    )    
                    FROM OPENJSON(challan.violation_details_json) AS j    
                    WHERE JSON_VALUE(j.[value], '$.offence') IS NOT NULL    
                ),    
                ''    
            )    
            ELSE ISNULL(challan.violation_details_json, '')    
        END AS ChallanFor,  
    
        ISNULL(challan.violator_name, '') AS ViolatorName,    
        ISNULL(challan.owner_name, '') AS OwnerName,    
        ISNULL(challan.dl_rc_number, '') AS DlRcNumber,    
        ISNULL(challan.rto_name, '') AS RtoName,    
        ISNULL(challan.challan_location, '') AS ChallanLocation,    
        ISNULL(challan.long_lat, '') AS MapCoordinates,    
    
        ---- Extract offence descriptions from violation_details_json    
        --CASE    
        --    WHEN ISJSON(challan.violation_details_json) = 1    
        --    THEN ISNULL(    
        --        (    
        --            SELECT STRING_AGG(    
        --                CAST(JSON_VALUE(j.[value], '$.offence') AS NVARCHAR(MAX)),    
        --                N', '    
        --            )    
        --            FROM OPENJSON(challan.violation_details_json) AS j    
        --            WHERE JSON_VALUE(j.[value], '$.offence') IS NOT NULL    
        --        ),    
        --        ''    
        --    )    
        --    ELSE ISNULL(challan.violation_details_json, '')    
        --END AS ViolationDetails,    
    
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
    
    FROM dbo.tbl_rto_challen_data AS challan 
	inner join TBL_VEHICLE_MASTER vm on vm.row_id=challan.vehicle_row_id
	inner join TBL_APP_LIST_ELM ae on ae.row_id=vm.vehicle_ownership2app_elm
    
    WHERE    
        (@dFromDate IS NULL OR challan.challan_date >= @dFromDate)    
    and isnull(ae.row_id,0) in (@nOwnedVehicleType)
        AND (    
            @dToDate IS NULL    
            OR challan.challan_date < DATEADD(DAY, 1, @dToDate)    
        )    
    
        AND (    
            @lAllVehicles = 1    
            OR challan.vehicle_row_id IN    
            (    
                SELECT TRY_CONVERT(INT, LTRIM(RTRIM(value)))    
                FROM STRING_SPLIT(@sVehicleRowIds, ',')    
                WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL    
            )    
        )    
    
        AND (    
            @sCleanStatus IS NULL    
            OR challan.status = @sCleanStatus    
        )    
    
        AND (    
            @sCleanSearch IS NULL    
            OR challan.challan_no LIKE '%' + @sCleanSearch + '%'    
            OR challan.rto_no LIKE '%' + @sCleanSearch + '%'    
            OR challan.owner_name LIKE '%' + @sCleanSearch + '%'    
            OR challan.violator_name LIKE '%' + @sCleanSearch + '%'    
            OR challan.challan_location LIKE '%' + @sCleanSearch + '%'    
            OR challan.rto_name LIKE '%' + @sCleanSearch + '%'    
        )    
    
    ORDER BY    
        challan.challan_date DESC,    
        challan.row_id DESC;    
END;