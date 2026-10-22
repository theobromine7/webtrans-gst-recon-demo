IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getVehicleExpiryDetails') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getVehicleExpiryDetails;
END
GO
CREATE PROCEDURE lgt_sp_getVehicleExpiryDetails --lgt_sp_getVehicleExpiryDetails 'Insurance'
(
    @FilterType VARCHAR(50) = NULL  -- Insurance / Fitness / Service
)
AS
BEGIN
DECLARE @InsuranceDocType BIGINT,
        @FitnessDocType BIGINT;

SET @InsuranceDocType =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_DOCUMENT_TYPE','INSURANCE');

SET @FitnessDocType =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_DOCUMENT_TYPE','FITNESS');

    ;WITH LatestDocs AS (
        SELECT *,
               ROW_NUMBER() OVER (
                   PARTITION BY rowid2vehiclemstr, doctype2applist
                   ORDER BY validupto DESC
               ) rn
        FROM TBL_VEHICLE_DOCUMENTS
    )

    SELECT 
        V.row_id,
        V.rto_no AS 'Vehicle/Horse Number/Trailer',
		isnull(elm_cat.[name],'' )AS 'Vehicle Category',
		isnull(VT.[type_id],'') AS VehicleType,
		isnull(V.year, '') As Year,
		isnull(V.make, '') As Make,
		isnull(V.model, '') As Model,
        isnull(V.chasis_no,'') AS ChasisNumber,

        ISNULL(FORMAT(INS.validupto, 'dd/MM/yyyy'), '') AS Insurance_Expiry,

ISNULL(FORMAT(FIT.validupto, 'dd/MM/yyyy'), '') AS Fitness_Expiry,

ISNULL(FORMAT(V.next_service_due, 'dd/MM/yyyy'), '') AS Service_Due,

        CASE 
            WHEN INS.validupto < GETDATE() THEN 'Expired'
            ELSE 'Valid'
        END AS Insurance_Status,

        CASE 
            WHEN FIT.validupto < GETDATE() THEN 'Expired'
            ELSE 'Valid'
        END AS Fitness_Status

    FROM TBL_VEHICLE_MASTER V

    -- Insurance Join
    LEFT JOIN LatestDocs INS 
        ON INS.rowid2vehiclemstr = V.row_id
        AND INS.rn = 1
        AND INS.doctype2applist = @InsuranceDocType  -- INSURANCE
		LEFT JOIN TBL_VEHICLE_TYPE VT WITH (NOLOCK) 
        ON V.vehicle2vehicle_type = VT.row_id
		 LEFT JOIN TBL_APP_LIST_ELM elm_cat WITH (NOLOCK) 
        ON V.veh_category2app_elm = elm_cat.row_id
    -- Fitness Join
    LEFT JOIN LatestDocs FIT 
        ON FIT.rowid2vehiclemstr = V.row_id
        AND FIT.rn = 1
        AND FIT.doctype2applist =  @FitnessDocType  -- FITNESS

    WHERE 
    (
        @FilterType = 'Insurance' AND INS.validupto < GETDATE()
    )
    OR
    (
        @FilterType = 'Fitness' AND FIT.validupto < GETDATE()
    )
    OR
    (
        @FilterType = 'Service' AND V.next_service_due <= GETDATE()
    )

    ORDER BY V.row_id DESC

END