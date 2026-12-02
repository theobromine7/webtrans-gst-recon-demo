SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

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

    CREATE TABLE #AvailableLr
    (
        ScannedGcId varchar(100) NULL,
        IsVerified int NULL,
        Code int NULL,
        Text varchar(100) NULL,
        LrCreatedDate varchar(30) NULL,
        LrStatus varchar(50) NULL,
        LrToBranch varchar(255) NULL,
        LrToCity varchar(255) NULL,
        Lrvehicle varchar(100) NULL,
        ReportingBranch varchar(255) NULL,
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
        LrDetail int NULL,
        LrChargedWeight decimal(18, 3) NULL,
        Referenceid varchar(200) NULL
    );

    INSERT INTO #AvailableLr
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
        available.*,
        ISNULL(vehicle.row_id, -1) AS VehicleRtoNo_Code,
        ISNULL(vehicle.rto_no, '') AS VehicleRtoNo_Text,
        ISNULL(vehicleType.row_id, -1) AS VehicleType_Code,
        ISNULL(vehicleType.type_id, '') AS VehicleType_Text,
        ISNULL(vendor.row_id, -1) AS VehicleVendor_Code,
        ISNULL(vendor.cust_name, '') AS VehicleVendor_Text,
        ISNULL(vehicleNature.row_id, -1) AS VehicleNature_Code,
        ISNULL(vehicleNature.elm_ref, '') AS VehicleNature_Text,
        ISNULL(driver.row_id, -1) AS Driver_Code,
        ISNULL(driver.name, '') AS Driver_Text,
        ISNULL(driver.mobile, '') AS DriverNumber,
        ISNULL(destinationCity.row_id, -1) AS DestinationCity_Code,
        ISNULL(destinationCity.city_name, '') AS DestinationCity_Text,
        CAST(lr.grand_total AS decimal(18, 2)) AS LrGrandTotal,
        ISNULL(vendor.gst_cust_wise, 0) AS IsGstApplicable,
        ISNULL(tds.taxrate, 0) AS TdsPercentage
    FROM #AvailableLr available
    INNER JOIN dbo.tbl_lr_head lr WITH (NOLOCK)
        ON lr.row_id = available.Code
    LEFT JOIN dbo.tbl_vehicle_master vehicle WITH (NOLOCK)
        ON vehicle.row_id = lr.lr_vehicle2vehicle
    LEFT JOIN dbo.tbl_vehicle_type vehicleType WITH (NOLOCK)
        ON vehicleType.row_id = vehicle.vehicle2vehicle_type
    LEFT JOIN dbo.tbl_bus_cust vendor WITH (NOLOCK)
        ON vendor.row_id = vehicle.veh_vendor2account
    LEFT JOIN dbo.tbl_app_list_elm vehicleNature WITH (NOLOCK)
        ON vehicleNature.row_id = vehicle.vehicle_ownership2app_elm
    LEFT JOIN dbo.tbl_employee_master driver WITH (NOLOCK)
        ON driver.row_id = vehicle.driver2drivermaster
    LEFT JOIN dbo.tbl_city destinationCity WITH (NOLOCK)
        ON destinationCity.row_id = COALESCE(lr.lr_tocity, lr.lr_city2city)
    LEFT JOIN dbo.tbl_tds_master tds WITH (NOLOCK)
        ON tds.row_id = vendor.tds2tds_mastr
    ORDER BY available.Text;
END;
GO
