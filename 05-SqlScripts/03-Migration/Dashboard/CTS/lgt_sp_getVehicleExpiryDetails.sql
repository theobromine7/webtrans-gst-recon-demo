IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_getVehicleExpiryDetails')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getVehicleExpiryDetails;
END
GO

CREATE PROCEDURE lgt_sp_getVehicleExpiryDetails
(
    @FilterType VARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ServiceFilter VARCHAR(50) = 'Service',
            @NormalizedFilterType VARCHAR(50) = LOWER(REPLACE(ISNULL(@FilterType, ''), ' ', ''));

    ;WITH LatestDocs AS (
        SELECT
            VD.*,
            ROW_NUMBER() OVER (
                PARTITION BY VD.rowid2vehiclemstr, VD.doctype2applist
                ORDER BY VD.validupto DESC, VD.row_id DESC
            ) AS rn
        FROM TBL_VEHICLE_DOCUMENTS VD WITH (NOLOCK)
    )
    SELECT
        V.row_id,
        V.row_id AS VehicleRowId,
        0 AS JobCardRowId,
        '' AS JobNumber,
        ISNULL(V.rto_no, '') AS [Vehicle/Horse Number/Trailer],
        ISNULL(elm_cat.[name], '') AS [Vehicle Category],
        ISNULL(VT.[type_id], '') AS VehicleType,
        ISNULL(CONVERT(VARCHAR(20), V.[year]), '') AS [Year],
        ISNULL(V.make, '') AS Make,
        ISNULL(V.model, '') AS Model,
        ISNULL(V.chasis_no, '') AS ChasisNumber,
        ISNULL(DT.[name], '') AS DocumentType,
        ISNULL(DT.elm_ref, '') AS DocumentTypeRef,
        ISNULL(FORMAT(LD.validupto, 'dd/MM/yyyy'), '') AS Document_Expiry,
        '' AS Service_Due,
        CASE
            WHEN LD.validupto < GETDATE() THEN 'Expired'
            ELSE 'Valid'
        END AS Document_Status
    FROM TBL_VEHICLE_MASTER V WITH (NOLOCK)
    INNER JOIN LatestDocs LD
        ON LD.rowid2vehiclemstr = V.row_id
       AND LD.rn = 1
     -- AND LD.validupto < GETDATE()
	 AND CAST(LD.validupto AS DATE) <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
    INNER JOIN TBL_APP_LIST_ELM DT WITH (NOLOCK)
        ON DT.row_id = LD.doctype2applist
       AND DT.list_elm2app_list = (
            SELECT TOP 1 row_id
            FROM TBL_APP_LIST WITH (NOLOCK)
            WHERE list_ref = 'VEHICLE_DOCUMENT_TYPE'
       )
    LEFT JOIN TBL_VEHICLE_TYPE VT WITH (NOLOCK)
        ON V.vehicle2vehicle_type = VT.row_id
    LEFT JOIN TBL_APP_LIST_ELM elm_cat WITH (NOLOCK)
        ON V.veh_category2app_elm = elm_cat.row_id
    WHERE
        @NormalizedFilterType NOT IN ('service', 'servicedue')
        AND (
            LOWER(DT.elm_ref) = LOWER(@FilterType)
            OR LOWER(DT.[name]) = LOWER(@FilterType)
        )

    UNION ALL

    SELECT
        V.row_id,
        V.row_id AS VehicleRowId,
        ISNULL(SD.row_id, 0) AS JobCardRowId,
        ISNULL(SD.job_no, '') AS JobNumber,
        ISNULL(V.rto_no, '') AS [Vehicle/Horse Number/Trailer],
        ISNULL(elm_cat.[name], '') AS [Vehicle Category],
        ISNULL(VT.[type_id], '') AS VehicleType,
        ISNULL(CONVERT(VARCHAR(20), V.[year]), '') AS [Year],
        ISNULL(V.make, '') AS Make,
        ISNULL(V.model, '') AS Model,
        ISNULL(V.chasis_no, '') AS ChasisNumber,
        @ServiceFilter AS DocumentType,
        @ServiceFilter AS DocumentTypeRef,
        '' AS Document_Expiry,
        ISNULL(FORMAT(SD.next_service_datetime, 'dd/MM/yyyy HH:mm'), '') AS Service_Due,
        'Due' AS Document_Status
    FROM (
        SELECT
            H.*,
            ROW_NUMBER() OVER (
                PARTITION BY H.vehicle2vehicle
                ORDER BY H.next_service_datetime DESC, H.row_id DESC
            ) AS rn
        FROM TBL_JOBCARD_HEAD H WITH (NOLOCK)
        WHERE H.next_service_datetime IS NOT NULL
          AND H.next_service_datetime <= GETDATE()
          AND H.vehicle2vehicle IS NOT NULL
    ) SD
    INNER JOIN TBL_VEHICLE_MASTER V WITH (NOLOCK)
        ON V.row_id = SD.vehicle2vehicle
    LEFT JOIN TBL_VEHICLE_TYPE VT WITH (NOLOCK)
        ON V.vehicle2vehicle_type = VT.row_id
    LEFT JOIN TBL_APP_LIST_ELM elm_cat WITH (NOLOCK)
        ON V.veh_category2app_elm = elm_cat.row_id
    WHERE
        @NormalizedFilterType IN ('service', 'servicedue')
        AND SD.rn = 1
    ORDER BY row_id DESC;
END
GO
