
CREATE OR ALTER PROCEDURE dbo.lgt_sp_SelectGcListAvailableForFtlLhs
    @nTopRows int,
    @sUserSearchText varchar(30),
    @sUmbrellaSearchText varchar(30),
    @sExcludeRowIds varchar(2000),
    @sLoginBranchRowId varchar(15),
    @sGdmFromBranchRowId varchar(15),
    @sGdmToBranchRowId varchar(15),
    @sGdmTypeRefText varchar(30) = 'FTL_GDM',
    @sScannedGcNos varchar(8000),
    @sReportingBranchRowIds varchar(max)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ScannedCount int =
    (
        SELECT COUNT(*)
        FROM dbo.fn_String_To_Table(ISNULL(@sScannedGcNos, ''), ',', 1)
    );

    DECLARE @ReportingCount int =
    (
        SELECT COUNT(*)
        FROM dbo.fn_String_To_Table(ISNULL(@sReportingBranchRowIds, ''), ',', 1)
    );

    DECLARE @RouteConfig int =
    (
        SELECT ISNULL(TRY_CAST(def_value AS int), 0)
        FROM dbo.TBL_APP_CONFIG_VAR
        WHERE UPPER(var_name) = 'ISALLOWROUTEFILECONFIGURATION'
    );

    DECLARE @RouteColumnOrder bit =
        CASE WHEN ISNULL(@ScannedCount, 0) = 0
                   AND (ISNULL(@ReportingCount, 0) > 0 OR ISNULL(@RouteConfig, 0) > 0)
             THEN 1 ELSE 0 END;

    CREATE TABLE #AvailableLr
    (
        ScannedGcId varchar(100) NULL,
        IsVerified int NULL,
        Code int NULL,
        Text varchar(100) NULL,
        LrCreatedDate varchar(30) NULL,
        LrStatus varchar(50) NULL,
        LrToBranch varchar(255) NULL,
        LrConsignor varchar(500) NULL,
        LrConsignee varchar(500) NULL,
        LrInvoiceValue decimal(18, 2) NULL,
        LrAmount decimal(18, 2) NULL,
        LrTotalQuantity decimal(18, 3) NULL,
        LrTotalWeight decimal(18, 3) NULL,
        LrDeliveryArea varchar(500) NULL,
        LrPaymentType_Code int NULL,
        LrPaymentType_Text varchar(100) NULL,
        LrDeliveryType varchar(100) NULL,
        LrActualWeight decimal(18, 3) NULL,
        LrOrginalQuantity decimal(18, 3) NULL,
        ResultValue20 decimal(18, 3) NULL,
        ResultValue21 decimal(18, 3) NULL,
        Referenceid varchar(200) NULL
    );

    INSERT INTO #AvailableLr
    (
        ScannedGcId, IsVerified, Code, Text, LrCreatedDate, LrStatus,
        LrToBranch, LrConsignor, LrConsignee, LrInvoiceValue, LrAmount,
        LrTotalQuantity, LrTotalWeight, LrDeliveryArea,
        LrPaymentType_Code, LrPaymentType_Text, LrDeliveryType,
        LrActualWeight, LrOrginalQuantity, ResultValue20,
        ResultValue21, Referenceid
    )
    EXEC dbo.lgt_sp_SelectGcListAvailableForGdm
        @nTopRows = @nTopRows,
        @sUserSearchText = @sUserSearchText,
        @sUmbrellaSearchText = @sUmbrellaSearchText,
        @sExcludeRowIds = @sExcludeRowIds,
        @sLoginBranchRowId = @sLoginBranchRowId,
        @sGdmFromBranchRowId = @sGdmFromBranchRowId,
        @sGdmToBranchRowId = @sGdmToBranchRowId,
        @sGdmTypeRefText = @sGdmTypeRefText,
        @sScannedGcNos = @sScannedGcNos,
        @sReportingBranchRowIds = @sReportingBranchRowIds;

    SELECT
        available.ScannedGcId,
        available.IsVerified,
        available.Code,
        available.Text,
        available.LrCreatedDate,
        available.LrStatus,
        available.LrToBranch,
        ISNULL(destinationCity.city_name, '') AS LrToCity,
        ISNULL(vehicle.rto_no, '') AS Lrvehicle,
        ISNULL(reportingBranch.branch_name, '') AS ReportingBranch,
        available.LrConsignor,
        available.LrConsignee,
        available.LrInvoiceValue,
        available.LrAmount,
        available.LrTotalQuantity,
        available.LrTotalWeight,
        available.LrDeliveryArea,
        available.LrPaymentType_Code,
        available.LrPaymentType_Text,
        available.LrDeliveryType,
        available.LrActualWeight,
        available.LrOrginalQuantity,
        TRY_CONVERT(int, CASE WHEN @RouteColumnOrder = 1
                             THEN available.ResultValue21 ELSE available.ResultValue20 END) AS LrDetail,
        CASE WHEN @RouteColumnOrder = 1
             THEN available.ResultValue20 ELSE available.ResultValue21 END AS LrChargedWeight,
        available.Referenceid,
        ISNULL(vehicle.row_id, -1) AS VehicleRtoNo_Code,
        ISNULL(vehicle.rto_no, '') AS VehicleRtoNo_Text,
        ISNULL(vehicleType.row_id, -1) AS VehicleType_Code,
        ISNULL(vehicleType.type_id, '') AS VehicleType_Text,
        ISNULL(vendor.row_id, -1) AS VehicleVendor_Code,
        ISNULL(vendor.cust_name, '') AS VehicleVendor_Text,
        ISNULL(vehicleNature.row_id, -1) AS VehicleNature_Code,
        ISNULL(vehicleNature.elm_ref, '') AS VehicleNature_Text,
        ISNULL(destinationCity.row_id, -1) AS DestinationCity_Code,
        ISNULL(destinationCity.city_name, '') AS DestinationCity_Text,
        CAST(lr.grand_total AS decimal(18, 2)) AS LrGrandTotal,
        ISNULL(vendor.gst_cust_wise, 0) AS IsGstApplicable,
        ISNULL(tds.taxrate, 0) AS TdsPercentage
    FROM #AvailableLr available
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = available.Code
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vehicle WITH (NOLOCK)
        ON vehicle.row_id = lr.lr_vehicle2vehicle
    LEFT JOIN dbo.TBL_VEHICLE_TYPE vehicleType WITH (NOLOCK)
        ON vehicleType.row_id = vehicle.vehicle2vehicle_type
    LEFT JOIN dbo.TBL_BUS_CUST vendor WITH (NOLOCK)
        ON vendor.row_id = vehicle.veh_vendor2account
    LEFT JOIN dbo.TBL_APP_LIST_ELM vehicleNature WITH (NOLOCK)
        ON vehicleNature.row_id = vehicle.vehicle_ownership2app_elm
    LEFT JOIN dbo.TBL_CITY destinationCity WITH (NOLOCK)
        ON destinationCity.row_id = COALESCE(lr.lr_tocity, lr.lr_city2city)
    LEFT JOIN dbo.TBL_BRANCH toBranch WITH (NOLOCK)
        ON toBranch.row_id = lr.lr_to2branch
    LEFT JOIN dbo.TBL_BRANCH reportingBranch WITH (NOLOCK)
        ON reportingBranch.row_id = toBranch.rep_branch2branch
    LEFT JOIN dbo.TBL_TDS_MASTER tds WITH (NOLOCK)
        ON tds.row_id = vendor.tds2tds_mastr
    ORDER BY available.Text;
END;
GO
