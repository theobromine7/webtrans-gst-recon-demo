if exists (select 1 from sys.objects where name = 'lgt_sp_getVendorMasterList' and type = 'P')
DROP PROCEDURE lgt_sp_getVendorMasterList;
GO
-- lgt_sp_getVendorMasterList null,null
CREATE PROCEDURE lgt_sp_getVendorMasterList 
(
    @sParty VARCHAR(50) = NULL,
    @sACCOUNT_TYPES INT = NULL         
)
AS
BEGIN
    SET NOCOUNT ON;
    
    select top 2000
        b.row_id AS RowId,
        b.cust_name AS PartyName,
        bctype.name AS PartyType,  
        ISNULL(b.user_def_id, '') AS [Sap/ReferenceCode],
        ISNULL(b.cat_vendor_code,'') AS CatVendorCode,
        ISNULL(ads.line1,'') AS Line1,
        ISNULL(ads.line2,'') AS Line2,
        ISNULL(ar.name, '') AS Area,
        ISNULL(cty.city_name, '') AS City, 
        ISNULL(dt.district_name, '') AS District,
        ISNULL(rgn.regionname, '') AS Region,  
        ISNULL(ct.country_name , '') AS Country,
        ISNULL(st.state_name, '') AS State,
        ISNULL(b.email_id,'') AS EmailId,
        ISNULL(b.cell_no,'') AS MobileNumber,
        ISNULL(bd.name, '') as Department, 
        ISNULL(b.gst_cust_wise, '') AS Gst,      
        ISNULL(ld.sub_name,'') AS Ledger,
        ISNULL(r.route_description,'') AS Rout,

        bcStat.name AS Status

    from TBL_BUS_CUST b
    left join TBL_ADDRESS ads ON ads.address2bus_cust = b.row_id
    left join TBL_AREA ar ON ads.address2area = ar.row_id    
    left join TBL_CITY cty ON ads.address2city = cty.row_id 
    left join TBL_DISTRICT dt ON ads.address2district = dt.row_id
    left join TBL_STATE st ON ads.address2state = st.row_id  
    left join TBL_REGION rgn ON ads.address2region = rgn.row_id
    left join TBL_COUNTRY ct ON ads.address2country = ct.row_id
    left join tbl_app_list_elm bctype ON bctype.row_id = b.bc_type2app_elm
    left join tbl_app_list_elm bcStat ON bcStat.row_id = b.bc_status2app_elm 
    left join TBL_LEDGERS ld ON b.bus_cust_ledger2ledgers = ld.row_id    
    left join TBL_ROUTE_MASTER_SUPPLIER r ON r.row_id = b.bus_cust_rout2rout_mst
    left join tbl_bus_cust_dept bcd with (nolock) on bcd.party2bus_cust = b.row_id
    left join TBL_BUS_DEPT bd with (nolock) on bd.row_id = bcd.dept2bus_dept

	WHERE 
    b.bc_type2app_elm IN (268435514, 268435669,268435670,999539124,999539125)
     And( @sACCOUNT_TYPES IS NULL OR @sACCOUNT_TYPES = -1 OR b.bc_type2app_elm = @sACCOUNT_TYPES)
    AND ( @sParty IS NULL  OR LTRIM(RTRIM(@sParty)) = ''  OR b.cust_name LIKE '%' + LTRIM(RTRIM(@sParty)) + '%')

    ORDER BY b.row_id DESC;

END
GO