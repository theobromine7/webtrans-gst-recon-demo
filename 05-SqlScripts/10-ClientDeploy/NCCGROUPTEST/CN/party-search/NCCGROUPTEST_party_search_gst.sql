/* NCCGROUPTEST (WEBTRANS_NCCGROUPTEST) - consignor / consignee lookups search by GSTIN as well as by name (2026-10-27; NCC 2026-10-27).
   Generated from this database's live definitions; only the search and one output column change:
   - a search text with 4+ characters and a digit also matches the party's GSTIN, in
     tbl_bus_cust.billing_party_gst_no or any TBL_BUS_CUST_GST_STATUS.gstcust_no (state-wise GSTINs);
   - new column GstNo = the matched GSTIN, else billing_party_gst_no, else the first state GSTIN
     (shown under the party name in the app). BillingPartyGstNo is unchanged.
   Run with sqlcmd -I. Safe to re-run (ALTER). */
set quoted_identifier on;
set ansi_nulls on;
go
-- lgt_sp_Select_ConsignorParty    200 ,'%','%%','','',268436333,268435457
ALTER PROCEDURE lgt_sp_Select_ConsignorParty              
(            
    @nTopRows int ,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as      
set NoCount on;
begin try  
if @nTopRows <=0  set @nTopRows= 1000;
    -- Search by GSTIN (2026-10-27): the typed text without % / spaces, used as a GSTIN fragment only
    -- when it has 4+ characters and a digit, so plain name searches behave exactly as before.
    declare @sGstTerm varchar(30) = upper(replace(replace(replace(isnull(@sUserSearchText, ''), '%', ''), ' ', ''), nchar(160), ''));
    if len(@sGstTerm) < 4 or @sGstTerm not like '%[0-9]%' set @sGstTerm = '';

    Declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
	Declare @nCorporateRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');
    Declare @nWalkInRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');
    --Declare @nCustRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');

    Declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    Declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    Declare @nAreaRowId int = 0, @nDistrictRowId int = 0; 

   Create table #aResultData 
        (
            Code int primary key,
            Text varchar(200),
            OrderText varchar(10),
            CustType varchar(50),
            AddressCode int,
            AddressText varchar(400),
            AreaText varchar(100),
            AreaCode int,
            CityText varchar(100),
            CityCode int,
            BillingStationCode int,
            IsCreditAllowed bit,
            ServiceTaxByCode int,
            BillingPartyGstNo varchar(50),
            GstNo varchar(50)
        );

        insert into #aResultData
        (
            Code,Text,OrderText,CustType,AddressCode,AddressText,AreaCode,AreaText,CityCode,CityText,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo	
        )
        select top (2000)
				bc.row_id,                     
				bc.cust_name,                  
				left(bc.cust_name, 3),         
				a.name,            
				bc.bc2primary_addr,            -- AddressCode
				NULL,                          -- AddressText
				NULL,                          -- AreaCode
				NULL,                          -- AreaText
				NULL,                          -- CityCode
				NULL,                          -- CityText
				bc.billing_station2branch,     
				bc.iscreditallowed,            
				isnull(bc.stax_app_to2app_elm,0), 
				bc.billing_party_gst_no        
        from tbl_bus_cust bc
		inner join TBL_APP_LIST_ELM a on bc.bc_type2app_elm=a.row_id
        where bc.bc_status2app_elm = @nActiveRowId
          and bc.cust_belongs2bus_ac = @nLoggedInBusAccRowId
          and ( @sUserSearchText is null  or @sUserSearchText = '' or bc.cust_name LIKE @sUserSearchText + '%'
               or (@sGstTerm <> '' and (upper(replace(isnull(bc.billing_party_gst_no, ''), nchar(160), '')) like '%' + @sGstTerm + '%'
                 or exists (select 1 from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = bc.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%'))))
        order by bc.cust_name;

		

						update r
							set
								AddressText = isnull(a.line1, '') + isnull(a.line2, ''),
								AreaCode    = a.address2area,
								AreaText    = ar.name,
								CityCode    = a.address2city,
								CityText    = c.city_name
							from #aResultData r
							inner join tbl_address a
								on a.row_id = r.AddressCode
							left join tbl_area ar
								on ar.row_id = a.address2area
							left join tbl_city c
								on c.row_id = a.address2city;
        update r set GstNo = coalesce(
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where @sGstTerm <> '' and g.gst_no2buscust = bc.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%' order by g.row_id),
            nullif(ltrim(rtrim(bc.billing_party_gst_no)), ''),
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = bc.row_id and len(ltrim(rtrim(g.gstcust_no))) = 15 order by g.row_id))
        from #aResultData r join tbl_bus_cust bc on bc.row_id = r.Code;



        select
            Code,
            Text,
            OrderText,
            CustType,
            AddressCode,
            AddressText,
            AreaText,
            AreaCode,
            CityText,
            CityCode,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo,
            GstNo
        from #aResultData
        order by Text;
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;  

 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectConsignorParty') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectConsignorParty;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
-- lgt_sp_SelectConsigneeParty 2000,'%','%%','','',268437317,268435482
ALTER PROCEDURE lgt_sp_SelectConsigneeParty              
(            
    @nTopRows int,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as              
begin try
    -- Search by GSTIN (2026-10-27): the typed text without % / spaces, used as a GSTIN fragment only
    -- when it has 4+ characters and a digit, so plain name searches behave exactly as before.
    declare @sGstTerm varchar(30) = upper(replace(replace(replace(isnull(@sUserSearchText, ''), '%', ''), ' ', ''), nchar(160), ''));
    if len(@sGstTerm) < 4 or @sGstTerm not like '%[0-9]%' set @sGstTerm = '';            
        
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    declare @nAreaRowId int = 0, @nDistrictRowId int = 0;              
    declare @nActiveRowId int = (
        select TOP 1 b.row_id
        from tbl_app_list_elm b
        where b.elm_ref = 'ACTIVE'
    );                             
  
    declare @aCustTypes table (RowId int, CustType varchar(1));                 
        
    insert into @aCustTypes (RowId, CustType)    
    select row_id,
       CASE WHEN elm_ref = 'CORPORATE_CUSTOMER' THEN 'C'
            WHEN elm_ref = 'WALK-IN_ENQ.' THEN 'W'
       END
from tbl_app_list_elm
where elm_ref in ('WALK-IN_ENQ.','CORPORATE_CUSTOMER');                  
              
      ;WITH CustTypeLookup AS
    (
        SELECT CustType,
               MIN(RowId) AS RowId      -- guarantees only ONE RowId per type
        FROM @aCustTypes
        GROUP BY CustType
    )
    select top (2000)     
        a.row_id as Code,   
        a.cust_name as Text,     
        left(a.cust_name,3) as OrderText,             
        case               
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'C')) then 'Corporate'              
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'W')) then 'Walk In'              
        end as CustType,                       
        b.row_id as AddressCode,   
       -- b.line1 as AddressText,   
     RTRIM(
    COALESCE(b.line1, '') +
    CASE WHEN b.line1 IS NOT NULL AND b.line2 IS NOT NULL THEN ', ' ELSE '' END +
    COALESCE(b.line2, '')
) AS AddressText
,  
  area.name AS AreaText,   
  area.row_id AS AreaCode,   
  city.city_name as CityText,  
  city.row_id as CityCode,  
  
        a.billing_station2branch as BillingStationCode,   
        a.iscreditallowed as IsCreditAllowed,   
        isnull(a.stax_app_to2app_elm,0) as ServiceTaxByCode,              
        a.billing_party_gst_no as BillingPartyGstNo,
        coalesce(
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where @sGstTerm <> '' and g.gst_no2buscust = a.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%' order by g.row_id),
            nullif(ltrim(rtrim(a.billing_party_gst_no)), ''),
            (select top 1 g.gstcust_no from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = a.row_id and len(ltrim(rtrim(g.gstcust_no))) = 15 order by g.row_id)) as GstNo,              
        (select top 1 isnull(d.name,'')   
         from tbl_app_list_elm d   
         where d.row_id = a.buss_type2app_list_elm) as PartyBusinessType,              
        a.bus_cust_belongs2branch as Branch_code,  
  branch.branch_name as Branch_Text  
  FROM tbl_bus_cust a  
    LEFT JOIN TBL_ADDRESS b ON b.address2bus_cust = a.row_id  -- Join with address based on party2bus_cust  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area -- Join to fetch Area Address  
 LEFT JOIN TBL_CITY city ON city.row_id = b.address2city  
 LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch  
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id                
    where isnull(a.is_sbp, 0) < 1              
      and c.row_id = @nActiveRowId    
   --AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  -- Show all data if @nCustomer is 0  
      and a.cust_belongs2bus_ac = @nLoggedInBusAccRowId    
   and a.bc_type2app_elm in (select RowId from @aCustTypes where CustType in ('W', 'C'))  
      and (a.cust_name like @sUserSearchText
           or (@sGstTerm <> '' and (upper(replace(isnull(a.billing_party_gst_no, ''), nchar(160), '')) like '%' + @sGstTerm + '%'
                 or exists (select 1 from TBL_BUS_CUST_GST_STATUS g where g.gst_no2buscust = a.row_id and upper(g.gstcust_no) like '%' + @sGstTerm + '%'))));            
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go

