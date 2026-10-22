IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_getPartyMasterList')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getPartyMasterList;
END
GO

--     EXEC lgt_sp_getPartyMasterList  @sParty = NULL, @sCity = NULL, @sGstNo = NULL, @sACCOUNT_TYPES = 268435516

--      EXEC lgt_sp_getPartyMasterList @sParty = 'new party Walk-In-Customer';
--      EXEC lgt_sp_getPartyMasterList @sCity = 1;
--      EXEC lgt_sp_getPartyMasterList @sGstNo = '27';
--      EXEC lgt_sp_getPartyMasterList @sACCOUNT_TYPES = 268435516;

CREATE PROCEDURE lgt_sp_getPartyMasterList
(
    @sParty VARCHAR(100) = NULL,
    @sCity VARCHAR(50) = NULL,
    @sGstNo VARCHAR(50) = NULL,
    @sACCOUNT_TYPES INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nAccountType INT;
    DECLARE @nCity INT;
    DECLARE @sPartyText VARCHAR(100);
    DECLARE @sGstText VARCHAR(50);
    DECLARE @sCityText VARCHAR(50);

    SET @sPartyText = NULLIF(LTRIM(RTRIM(@sParty)), '');
    SET @sGstText = NULLIF(LTRIM(RTRIM(@sGstNo)), '');
    SET @sCityText = NULLIF(LTRIM(RTRIM(@sCity)), '');

    -- Default to Corporate Customer when no explicit account type is passed.
    IF @sACCOUNT_TYPES IS NULL OR @sACCOUNT_TYPES = -1 OR @sACCOUNT_TYPES = 0
        SET @nAccountType = 268435515;
    ELSE
        SET @nAccountType = @sACCOUNT_TYPES;

    -- Normalize city filter so a blank / -1 / 0 value behaves like no filter.
    IF TRY_CONVERT(INT, @sCityText) IS NOT NULL
        AND TRY_CONVERT(INT, @sCityText) > 0
        SET @nCity = TRY_CONVERT(INT, @sCityText);
    ELSE
        SET @nCity = NULL;

    SELECT TOP 1000
           b.row_id AS RowId,
           b.cust_name AS PartyName,
           bctype.name AS PartyType,
           ISNULL(b.user_def_id, '') AS [PartyCode],
           ISNULL(ads.line1, '') AS Line1,
           ISNULL(ads.line2, '') AS Line2,
           ISNULL(ar.[name], '') AS Area,
           ISNULL(cty.city_name, '') AS City,
           ISNULL(dt.district_name, '') AS District,
           ISNULL(rgn.regionname, '') AS Region,
           ISNULL(ct.country_name, '') AS Country,
           ISNULL(st.state_name, '') AS [State],
           ISNULL(b.email_id, '') AS EmailId,
           ISNULL(b.phone_nos, '') AS MobileNumber,
           ISNULL(b.billing_party_gst_no, '') AS Gst,
           ISNULL(ld.sub_name, '') AS [Ledger],
           bcStat.name AS [Status]
    FROM TBL_BUS_CUST b
    LEFT JOIN tbl_app_list_elm bctype WITH (NOLOCK) ON bctype.row_id = b.bc_type2app_elm
    LEFT JOIN tbl_app_list_elm bcStat WITH (NOLOCK) ON bcStat.row_id = b.bc_status2app_elm
    LEFT JOIN tbl_branch tb4 WITH (NOLOCK) ON tb4.row_id = b.bus_cust_belongs2branch
    LEFT JOIN TBL_LEDGERS ld WITH (NOLOCK) ON b.bus_cust_ledger2ledgers = ld.row_id
    OUTER APPLY (
        SELECT TOP 1 *
        FROM TBL_ADDRESS A
        WHERE A.address2bus_cust = b.row_id
        ORDER BY A.row_id
    ) ads
    LEFT JOIN TBL_AREA ar WITH (NOLOCK) ON ads.address2area = ar.row_id
    LEFT JOIN TBL_CITY cty WITH (NOLOCK) ON ads.address2city = cty.row_id
    LEFT JOIN TBL_DISTRICT dt WITH (NOLOCK) ON ads.address2district = dt.row_id
    LEFT JOIN TBL_STATE st WITH (NOLOCK) ON ads.address2state = st.row_id
    LEFT JOIN TBL_REGION rgn WITH (NOLOCK) ON ads.address2region = rgn.row_id
    LEFT JOIN TBL_COUNTRY ct WITH (NOLOCK) ON ads.address2country = ct.row_id
    LEFT JOIN TBL_BUS_CUST SL WITH (NOLOCK) ON SL.row_id = b.party_belongsto_customer
    WHERE b.bc_type2app_elm IN (268435515, 268435516)
      AND b.bc_type2app_elm = @nAccountType
      AND (@sPartyText IS NULL OR b.cust_name LIKE '%' + @sPartyText + '%')
      AND (@nCity IS NULL OR ads.address2city = @nCity)
      AND (@sGstText IS NULL OR b.billing_party_gst_no LIKE '%' + @sGstText + '%')
    ORDER BY b.row_id ASC;
END
GO
