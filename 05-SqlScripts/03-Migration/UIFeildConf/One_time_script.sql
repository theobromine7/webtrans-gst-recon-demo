/*
    Client-wise labels and field visibility for Angular entry pages.

    Run this once in each client database.  ComponentKey + FieldKey is the natural
    primary key; no manually maintained numeric id is required.  FieldKey matches the
    existing Angular control id/name (or data-ui-field-key for a composite section).
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @InitializeRequiredDefaults bit = 0;

IF OBJECT_ID(N'dbo.UI_FIELD_CONFIGURATION', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UI_FIELD_CONFIGURATION
    (
        ComponentKey nvarchar(100) NOT NULL,
        FieldKey     nvarchar(200) NOT NULL,
        LabelText    nvarchar(300) NULL,
        IsActive     bit NOT NULL
            CONSTRAINT DF_UI_FIELD_CONFIGURATION_IsActive DEFAULT (1),
        IsRequired   bit NOT NULL
            CONSTRAINT DF_UI_FIELD_CONFIGURATION_IsRequired DEFAULT (0),
        UpdatedDate  datetime2(0) NOT NULL
            CONSTRAINT DF_UI_FIELD_CONFIGURATION_UpdatedDate DEFAULT (sysdatetime()),
        CONSTRAINT PK_UI_FIELD_CONFIGURATION
            PRIMARY KEY CLUSTERED (ComponentKey, FieldKey)
    );
    SET @InitializeRequiredDefaults = 1;
END;

IF COL_LENGTH(N'dbo.UI_FIELD_CONFIGURATION', N'IsRequired') IS NULL
BEGIN
    ALTER TABLE dbo.UI_FIELD_CONFIGURATION
        ADD IsRequired bit NOT NULL
            CONSTRAINT DF_UI_FIELD_CONFIGURATION_IsRequired DEFAULT (0) WITH VALUES;
    SET @InitializeRequiredDefaults = 1;
END;

EXEC(N'
CREATE OR ALTER PROCEDURE dbo.lgt_sp_getUiFieldConfiguration
    @ComponentKey nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT FieldKey, LabelText, IsActive, IsRequired
    FROM dbo.UI_FIELD_CONFIGURATION WITH (NOLOCK)
    WHERE ComponentKey = @ComponentKey
    ORDER BY FieldKey;
END;
');

EXEC(N'
CREATE OR ALTER PROCEDURE dbo.lgt_sp_getUiFieldConfigurationAdmin
    @ComponentKey nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ComponentKey, FieldKey, LabelText, IsActive, IsRequired, UpdatedDate
    FROM dbo.UI_FIELD_CONFIGURATION WITH (NOLOCK)
    WHERE @ComponentKey IS NULL OR ComponentKey = @ComponentKey
    ORDER BY ComponentKey, FieldKey;
END;
');

EXEC(N'
CREATE OR ALTER PROCEDURE dbo.lgt_sp_upsertUiFieldConfiguration
    @OriginalComponentKey nvarchar(100) = NULL,
    @ConfigurationJson nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISJSON(@ConfigurationJson) <> 1
        THROW 50001, ''Configuration JSON is invalid.'', 1;

    DECLARE @ComponentKey nvarchar(100) =
        LTRIM(RTRIM(JSON_VALUE(@ConfigurationJson, ''$.ComponentKey'')));
    SET @OriginalComponentKey = NULLIF(LTRIM(RTRIM(@OriginalComponentKey)), '''');

    IF NULLIF(@ComponentKey, '''') IS NULL
        THROW 50002, ''Component Key is required.'', 1;

    IF NOT EXISTS (SELECT 1 FROM OPENJSON(@ConfigurationJson, ''$.Fields''))
        THROW 50003, ''At least one child field is required.'', 1;

    IF EXISTS
    (
        SELECT 1 AS DuplicateFieldKey
        FROM OPENJSON(@ConfigurationJson, ''$.Fields'')
        WITH (FieldKey nvarchar(200) ''$.FieldKey'')
        GROUP BY LOWER(LTRIM(RTRIM(FieldKey)))
        HAVING COUNT(*) > 1
    )
        THROW 50004, ''Duplicate Field Keys are not allowed.'', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @OriginalComponentKey IS NOT NULL AND @OriginalComponentKey <> @ComponentKey
        BEGIN
            IF EXISTS
            (
                SELECT 1 FROM dbo.UI_FIELD_CONFIGURATION WITH (UPDLOCK, HOLDLOCK)
                WHERE ComponentKey = @ComponentKey
            )
                THROW 50005, ''The new Component Key already exists.'', 1;

            UPDATE dbo.UI_FIELD_CONFIGURATION
            SET ComponentKey = @ComponentKey,
                UpdatedDate = sysdatetime()
            WHERE ComponentKey = @OriginalComponentKey;
        END;

        ;WITH SourceFields AS
        (
            SELECT
                @ComponentKey AS ComponentKey,
                LTRIM(RTRIM(FieldKey)) AS FieldKey,
                NULLIF(LTRIM(RTRIM(LabelText)), '''') AS LabelText,
                ISNULL(IsActive, 1) AS IsActive,
                ISNULL(IsRequired, 0) AS IsRequired
            FROM OPENJSON(@ConfigurationJson, ''$.Fields'')
            WITH
            (
                FieldKey nvarchar(200) ''$.FieldKey'',
                LabelText nvarchar(300) ''$.LabelText'',
                IsActive bit ''$.IsActive'',
                IsRequired bit ''$.IsRequired''
            )
        )
        MERGE dbo.UI_FIELD_CONFIGURATION WITH (HOLDLOCK) AS target
        USING SourceFields AS source
        ON target.ComponentKey = source.ComponentKey
        AND target.FieldKey = source.FieldKey
        WHEN MATCHED THEN UPDATE SET
            LabelText = source.LabelText,
            IsActive = source.IsActive,
            IsRequired = source.IsRequired,
            UpdatedDate = sysdatetime()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (ComponentKey, FieldKey, LabelText, IsActive, IsRequired, UpdatedDate)
            VALUES (source.ComponentKey, source.FieldKey, source.LabelText, source.IsActive, source.IsRequired, sysdatetime());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
');

/*
Stored procedures installed by this deployment:
  1. dbo.lgt_sp_getUiFieldConfiguration      - runtime labels/visibility for one component
  2. dbo.lgt_sp_getUiFieldConfigurationAdmin - complete administration view list
  3. dbo.lgt_sp_upsertUiFieldConfiguration   - add/update fields and rename a parent ComponentKey

Default rows use the business captions shown on the entry screens, rather than
deriving captions from the entity/property names.
*/
MERGE dbo.UI_FIELD_CONFIGURATION AS target
USING (VALUES
    (N'LGT_LR', N'lrid',                           N'CN No', 1),
    (N'LGT_LR', N'IsManualCN',                     N'Is Manual CN', 1),
    (N'LGT_LR', N'CreationDate',                   N'Created Date', 1),
    (N'LGT_LR', N'CreationTime',                   N'LR Time', 1),
    (N'LGT_LR', N'FranchiseRefNo',                 N'Ref No', 1),
    (N'LGT_LR', N'TransportMode',                  N'Transport Mode', 1),
    (N'LGT_LR', N'Bparty',                         N'Customer', 1),
    (N'LGT_LR', N'BillingPartyAddress',            N'Billing Party Address', 1),
    (N'LGT_LR', N'CustDivision',                   N'Project', 1),
    (N'LGT_LR', N'PaymentType',                    N'Billing Type', 1),
    (N'LGT_LR', N'Consignor',                      N'Consignor', 1),
    (N'LGT_LR', N'CollectionAddress',              N'Collection Address', 1),
    (N'LGT_LR', N'Consignee',                      N'Consignee', 1),
    (N'LGT_LR', N'DeliveryAddress',                N'Delivery Address', 1),
    (N'LGT_LR', N'Origin',                         N'Origin', 1),
    (N'LGT_LR', N'Destination',                    N'Destination', 1),
    (N'LGT_LR', N'Remarks',                        N'Special Remarks', 1),
    (N'LGT_LR', N'PickUpDistance',                 N'Pickup Distance', 1),
    (N'LGT_LR', N'DeliveryDistance',               N'Delivery Distance', 1),
    (N'LGT_LR', N'IsLastLR',                       N'Last LR', 1),
    (N'LGT_LR', N'ToBranchReadOnly',               N'To Branch', 1),
    (N'LGT_LR', N'ConnectingAirportReadOnly',      N'Connecting Airport', 1),
    (N'LGT_LR', N'RevisedScheduleDate',            N'Schedule Date', 1),
    (N'LGT_LR', N'InvoiceValue',                   N'Invoice Value', 1),
    (N'LGT_LR', N'ServiceTaxPayableBy',            N'Service Tax Payable By', 1),
    (N'LGT_LR', N'TotalQuantity',                  N'Total Quantity', 1),
    (N'LGT_LR', N'TotalWeight',                    N'Total Weight', 1),
    (N'LGT_LR', N'BStation',                       N'Billing Station', 1),
    (N'LGT_LR', N'PODStation',                     N'POD Station', 1),
    (N'LGT_LR', N'TarrifType',                     N'Tariff Type', 1),
    (N'LGT_LR', N'IsExpress',                      N'Is Express', 1),
    (N'LGT_LR', N'InnerQuantity',                  N'Inner Quantity', 1),
    (N'LGT_LR', N'ExpectedCollectionDate',         N'Expected Collection Date', 1),
    (N'LGT_LR', N'DriverName',                     N'Driver Name', 1),
    (N'LGT_LR', N'DriverCellNo',                   N'Driver Number', 1),
    (N'LGT_LR', N'HEwayBillNo',                    N'Eway Bill No', 1),
    (N'LGT_LR', N'PayableBy',                      N'Payable By', 1),
    (N'LGT_LR', N'LrType',                         N'GC Type', 1),
    (N'LGT_LR', N'ConsignorMobileNo',              N'Consignor Mobile No', 1),
    (N'LGT_LR', N'ConsignorGSTNo',                 N'Consignor GST No', 1),
    (N'LGT_LR', N'FromLoc',                        N'From Location', 1),
    (N'LGT_LR', N'ConsigneeMobileNo',              N'Consignee Mobile No', 1),
    (N'LGT_LR', N'ConsigneeGSTNo',                 N'Consignee GST No', 1),
    (N'LGT_LR', N'ToLoc',                          N'To Location', 1),
    (N'LGT_LR', N'DeliveryType',                   N'Delivery Type', 1),
    (N'LGT_LR', N'ToBranch',                       N'To Branch', 1),
    (N'LGT_LR', N'PaymentMode',                    N'Payment Mode', 1),
    (N'LGT_LR', N'BillingPartyGSTNo',              N'Billing Party GST No', 1),
    (N'LGT_LR', N'CollectionType',                 N'Collection Type', 1),
    (N'LGT_LR', N'VehicleNo',                      N'Vehicle No', 1),
    (N'LGT_LR', N'VehicleVendor',                  N'Vehicle Vendor', 1),
    (N'LGT_LR', N'VehicleType',                    N'Vehicle Type', 1),
    (N'LGT_LR', N'CCType',                         N'CC Type', 1),
    (N'LGT_LR', N'AppliedQuotationNo',             N'Applied Quotation No', 1),
    (N'LGT_LR', N'BankName',                       N'Bank Name', 1),
    (N'LGT_LR', N'ChequeNo',                       N'Cheque No', 1),
    (N'LGT_LR', N'ChequeDate',                     N'Cheque Date', 1),
    (N'LGT_LR', N'FreeGC',                         N'Free GC', 1),
    (N'LGT_LR', N'DirectPrint',                    N'Direct Print', 1),
    (N'LGT_LR', N'CCAttach',                       N'CC Attach', 1),
    (N'LGT_LR', N'PackingDtlPackingType',          N'Packing Type', 1),
    (N'LGT_LR', N'PackingDtlItemQty',              N'No of Box', 1),
    (N'LGT_LR', N'PackingDtlItemWeightPbox',       N'Weight/Box', 1),
    (N'LGT_LR', N'PackingDtlItemActualWeight',     N'Actual Weight', 1),
    (N'LGT_LR', N'PackingDtlVolumetricWeight',     N'Vol Weight', 1),
    (N'LGT_LR', N'FromBranch',                     N'From Branch', 1),
    (N'LGT_LR', N'RouteName',                      N'Route', 1),
    (N'LGT_LR', N'Distance',                       N'Distance', 1),
    (N'LGT_LR', N'CargoReadyDate',                 N'Cargo Readiness Date', 1),
    (N'LGT_LR', N'ActualCollectionDate',           N'Actual Collection Date', 1),
    (N'LGT_LR', N'ActualDeliveryDate',             N'Actual Delivery Date', 1),
    (N'LGT_LR', N'OtherChargeRemark',              N'Other Charge Remark', 1),
    (N'LGT_LR', N'InvoiceParts',                   N'Parts in this invoice', 1),
    (N'LGT_LR', N'ActualCBM',                      N'Actual CBM', 1),
    (N'LGT_LR', N'BranchDistance',                 N'Branch Distance', 1),
    (N'LGT_LR', N'EwayBillDate',                   N'Eway Bill Date', 1),
    (N'LGT_LR', N'EwayBillNo',                     N'Eway Bill No', 1),
    (N'LGT_LR', N'EwayBillValidupto',              N'Eway Exp Date', 1),
    (N'LGT_LR', N'InvoiceAmount',                  N'Invoice Value', 1),
    (N'LGT_LR', N'InvoiceDate',                    N'Invoice Date', 1),
    (N'LGT_LR', N'InvoiceNo',                      N'Invoice No', 1),
    (N'LGT_LR', N'ItemActualWeight',               N'Weight', 1),
    (N'LGT_LR', N'ItemChargedWeight',              N'Charged Weight', 1),
    (N'LGT_LR', N'ItemDescription',                N'Part Dsc', 1),
    (N'LGT_LR', N'ItemDistance',                   N'Distance', 1),
    (N'LGT_LR', N'ItemHeight',                     N'Height', 1),
    (N'LGT_LR', N'ItemLength',                     N'Length', 1),
    (N'LGT_LR', N'ItemQty',                        N'Package Qty', 1),
    (N'LGT_LR', N'ItemQuantity',                   N'Item Quantity', 1),
    (N'LGT_LR', N'ItemWidth',                      N'Width', 1),
    (N'LGT_LR', N'PackingType',                    N'Packing Type', 1),
    (N'LGT_LR', N'PoNo',                           N'PO No', 1),
    (N'LGT_LR', N'PVTRemarks',                     N'Reason For Cancel', 1),
    (N'LGT_LR', N'Rates',                          N'Rates', 1),
    (N'LGT_LR', N'UnitsType',                      N'Units Type', 1),
    (N'LGT_LR', N'VolumetricWeight',               N'Volumetric Weight', 1)
) AS source (ComponentKey, FieldKey, LabelText, IsActive)
ON target.ComponentKey = source.ComponentKey
AND target.FieldKey = source.FieldKey
WHEN NOT MATCHED BY TARGET THEN
    INSERT (ComponentKey, FieldKey, LabelText, IsActive)
    VALUES (source.ComponentKey, source.FieldKey, source.LabelText, source.IsActive);

/* Initialize the current screen-required fields only when IsRequired is introduced. */
IF @InitializeRequiredDefaults = 1
BEGIN
    /* Dynamic SQL lets this same batch add the column on an existing database. */
    EXEC(N'
        UPDATE configuration
        SET IsRequired = 1,
            UpdatedDate = sysdatetime()
        FROM dbo.UI_FIELD_CONFIGURATION configuration
        INNER JOIN (VALUES
            (N''LGT_LR'', N''TransportMode''),
            (N''LGT_LR'', N''lrid''),
            (N''LGT_LR'', N''PayableBy''),
            (N''LGT_LR'', N''LrType''),
            (N''LGT_LR'', N''Bparty''),
            (N''LGT_LR'', N''PaymentType''),
            (N''LGT_LR'', N''Consignor''),
            (N''LGT_LR'', N''FromLoc''),
            (N''LGT_LR'', N''Consignee''),
            (N''LGT_LR'', N''ToLoc''),
            (N''LGT_LR'', N''DeliveryType''),
            (N''LGT_LR'', N''ToBranch''),
            (N''LGT_LR'', N''PaymentMode''),
            (N''LGT_LR'', N''CollectionType''),
            (N''LGT_LR'', N''VehicleNo''),
            (N''LGT_LR'', N''VehicleType''),
            (N''LGT_LR'', N''CCType''),
            (N''LGT_LR'', N''PackingType'')
        ) requiredField (ComponentKey, FieldKey)
            ON requiredField.ComponentKey = configuration.ComponentKey
           AND requiredField.FieldKey = configuration.FieldKey;
    ');
END;

/* Add the administration page to the Master menu and grant the standard Admin role. */
IF NOT EXISTS
(
    SELECT 1 FROM dbo.TBL_COMPONENT_MASTER
    WHERE name = 'UiFieldConfigurationComponent'
)
BEGIN
    INSERT dbo.TBL_COMPONENT_MASTER (name, description, NavManuHead, IsActive, position)
    VALUES ('UiFieldConfigurationComponent', 'UI Field Configuration', 1, 1, 100);
END;

DECLARE @UiConfigComponentRowId int =
(
    SELECT TOP (1) row_id
    FROM dbo.TBL_COMPONENT_MASTER
    WHERE name = 'UiFieldConfigurationComponent'
    ORDER BY row_id
);

IF @UiConfigComponentRowId IS NOT NULL
AND NOT EXISTS
(
    SELECT 1 FROM dbo.TBL_COMPONENT_ROLE_MAPPING
    WHERE comp_rol_map2user_role = 268435456
      AND comp_rol_map2component_master = @UiConfigComponentRowId
)
BEGIN
    INSERT dbo.TBL_COMPONENT_ROLE_MAPPING
        (comp_rol_map2user_role, comp_rol_map2component_master)
    VALUES (268435456, @UiConfigComponentRowId);
END;

COMMIT TRANSACTION;

/* Examples (run separately after the migration):

-- Rename LR/GC number for this client database.
UPDATE dbo.UI_FIELD_CONFIGURATION
SET LabelText = N'Consignment Number', UpdatedDate = sysdatetime()
WHERE ComponentKey = N'LGT_LR' AND FieldKey = N'lrid';

*/

