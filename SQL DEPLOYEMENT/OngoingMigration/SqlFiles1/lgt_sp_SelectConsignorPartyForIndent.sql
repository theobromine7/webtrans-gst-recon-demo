 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectConsignorPartyForIndent') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectConsignorPartyForIndent;
END
GO
 
 -- lgt_sp_SelectConsignorParty 100,'%','%%','','',268436383,268435457
-- lgt_sp_SelectConsignorPartyForIndent 100,'%','%%','','',268436383,268435457
CREATE procedure lgt_sp_SelectConsignorPartyForIndent              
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
        
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    declare @nAreaRowId int = 0, @nDistrictRowId int = 0;              
    declare @nActiveRowId int = ( select b.row_id     
                                   from tbl_app_list_elm b  
                                   join tbl_app_list a on b.list_elm2app_list = a.row_id    
                                   where b.elm_ref = 'ACTIVE' And a.name = 'Object Status');               
  
    declare @aCustTypes table (RowId int, CustType varchar(1));                 
        
    insert into @aCustTypes    
    select b.row_id, left(b.elm_ref,1)    
    from tbl_app_list a  
    join tbl_app_list_elm b on b.list_elm2app_list = a.row_id              
    where a.name = 'Account Types'            
      and b.elm_ref in ('WALK-IN_ENQ.');                  
              
    select top (@nTopRows)     
        a.row_id as Code,   
        a.cust_name as Text,     
        left(a.cust_name,3) as OrderText,             
        case               
            --when (a.bc_type2app_elm = (select RowId from @aCustTypes where CustType = 'C')) then 'Corporate'              
            when (a.bc_type2app_elm = (select RowId from @aCustTypes where CustType = 'W')) then 'Walk In'              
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
    where
	      a.cust_name LIKE '%' + @sUserSearchText + '%'
      AND  	isnull(a.is_sbp, 0) < 1              
     and c.row_id = @nActiveRowId    
   AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  -- Show all data if @nCustomer is 0  
    and a.cust_belongs2bus_ac = @nLoggedInBusAccRowId    
   and a.bc_type2app_elm in (select RowId from @aCustTypes where CustType = 'W')         
		
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;  