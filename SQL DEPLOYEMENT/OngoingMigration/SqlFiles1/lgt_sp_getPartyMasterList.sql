if exists (select 1 from sys.objects where LOWER(name) = LOWER('lgt_sp_getPartyMasterList') and type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getPartyMasterList;
END
GO
--   lgt_sp_getPartyMasterList '' ,-1
CREATE PROCEDURE lgt_sp_getPartyMasterList
(
    @sParty VARCHAR(50) = NULL,
    @sACCOUNT_TYPES INT = NULL
)
as
BEGIN
    SET NOCOUNT on;
   SELECT TOP 2000
           b.row_id as RowId,
           b.cust_name as PartyName,
           bctype.name as PartyType,  
           ISNULL(b.user_def_id, '') as [PartyCode],
           --ISNULL(b.cat_vendor_code,'') as CatVendorCode,
           ISNULL(ads.line1,'') as Line1,
           ISNULL(ads.line2,'') as Line2,
           ISNULL(ar.[name], '') as Area,
           ISNULL(cty.city_name, '') as City, 
           ISNULL(dt.district_name, '') as District,
           ISNULL(rgn.regionname, '') as Region,  
           ISNULL(ct.country_name , '') as Country,
           ISNULL(st.state_name, '') as [State],
           ISNULL(b.email_id,'') as EmailId,
           ISNULL(b.phone_nos,'') as MobileNumber,
           ISNULL(bd.name, '') as Department, 
           ISNULL(b.gst_cust_wise, '') as Gst,      
           ISNULL(ld.sub_name,'') as [Ledger],
           ISNULL(r.route_description,'') as Rout,
           bcStat.name as [Status]
       FROM 
           TBL_BUS_CUST b
       left join tbl_app_list_elm bctype with (nolock) on bctype.row_id = b.bc_type2app_elm
       left join tbl_app_list_elm bcStat with (nolock) on bcStat.row_id = b.bc_status2app_elm 
       left join tbl_branch tb4 with (nolock) on tb4.row_id = b.bus_cust_belongs2branch
       left join TBL_LEDGERS ld with (nolock) on b.bus_cust_ledger2ledgers = ld.row_id    
       left join TBL_ROUTE_MasTER_SUPPLIER r with (nolock) on r.row_id = b.bus_cust_rout2rout_mst
       left join TBL_ADDRESS ads with (nolock) on ads.address2bus_cust = b.row_id 
       left join TBL_AREA ar with (nolock) on ads.address2area = ar.row_id    
       left join TBL_CITY cty with (nolock) on ads.address2city = cty.row_id 
       left join TBL_DISTRICT dt with (nolock) on ads.address2district = dt.row_id
       left join TBL_STATE st with (nolock) on ads.address2state = st.row_id  
       left join TBL_REGIon rgn with (nolock) on ads.address2region = rgn.row_id
       left join TBL_COUNTRY ct with (nolock) on ads.address2country = ct.row_id
       left join TBL_BUS_CUST SL with (nolock) on SL.row_id = b.party_belongsto_customer
	   left join tbl_bus_cust_dept bcd with (nolock) on bcd.party2bus_cust = b.row_id
       left join TBL_BUS_DEPT bd with (nolock) on bd.row_id = bcd.dept2bus_dept
       

     WHERE 
    b.bc_type2app_elm IN (268435515, 268435516)
    AND ( @sACCOUNT_TYPES IS NULL OR @sACCOUNT_TYPES = -1 OR b.bc_type2app_elm = @sACCOUNT_TYPES)
    AND ( @sParty IS NULL  OR LTRIM(RTRIM(@sParty)) = ''  OR b.cust_name LIKE '%' + LTRIM(RTRIM(@sParty)) + '%')   

       ORDER BY b.row_id DESC;

END
GO