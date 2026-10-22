IF EXISTS (
    SELECT 1 
    FROM sys.all_objects 
    WHERE LOWER(name) = LOWER('lgt_sp_SelectVehicleorOtherVendor')  -- lgt_sp_SelectVehicleorOtherVendor  2000,'%%' ,'%%' ,'' 

    AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectVehicleorOtherVendor;
GO

CREATE PROCEDURE lgt_sp_SelectVehicleorOtherVendor (
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000)
)
AS
BEGIN TRY
    DECLARE 
        @sErrMsg NVARCHAR(1000), 
        @nErrServ SMALLINT, 
        @nErrState SMALLINT;
    SELECT DISTINCT TOP (@nTopRows)
        a.row_id AS Code,
        a.cust_name AS Text,
        c.name AS Account,
        ISNULL(a.billing_party_gst_no, 0) AS IsGstApplicable,
        tn.row_id AS TDSNature_Code,
        tn.tds_nature AS TDSNature_Text,
        ISNULL(tds.taxrate, 0) AS TdsPercentage
    FROM tbl_bus_cust a
    INNER JOIN tbl_app_list_elm b ON a.bc_type2app_elm = b.row_id
    INNER JOIN tbl_bus_acc c  ON a.cust_belongs2bus_ac = c.row_id
    LEFT JOIN tbl_tds_master tds ON tds.row_id = a.tds2tds_mastr
    LEFT JOIN TBL_TDS_NATURE tn ON tn.row_id = tds.tds_master2tds_nature
    WHERE 
        b.elm_ref IN ('OTHER_VENDOR', 'VEHICLE_AGENT')
        AND (
            @sUserSearchText = '' 
            OR a.cust_name LIKE @sUserSearchText
        )
        AND (
            @sExcludeRowIds = '' 
            OR a.row_id NOT IN (
                SELECT TRY_CAST(value AS BIGINT) 
                FROM STRING_SPLIT(@sExcludeRowIds, ',')
            )
        )
    ORDER BY a.cust_name;
END TRY    

BEGIN CATCH     
    DECLARE 
        @ErrMsg NVARCHAR(1000) = ERROR_MESSAGE(),
        @ErrSeverity INT = ERROR_SEVERITY(),
        @ErrState INT = ERROR_STATE();

    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState);
END CATCH;

GO