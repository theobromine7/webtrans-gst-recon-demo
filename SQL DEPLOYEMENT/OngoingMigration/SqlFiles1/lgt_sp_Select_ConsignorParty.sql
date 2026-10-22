IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Select_ConsignorParty') AND type = 'P')  
BEGIN  
    DROP PROCEDURE lgt_sp_Select_ConsignorParty;  
END  
go 
 -- lgt_sp_Select_ConsignorParty    200 ,'%','%%','','',268436333,268435457  
CREATE procedure lgt_sp_Select_ConsignorParty                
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
            Text varchar(max),  
            OrderText varchar(10),  
            CustType varchar(50),  
            AddressCode int,  
            AddressText varchar(max),  
            AreaText varchar(max),  
            AreaCode int,  
            CityText varchar(100),  
            CityCode int,  
            BillingStationCode int,  
            IsCreditAllowed bit,  
            ServiceTaxByCode int,  
            BillingPartyGstNo varchar(50)  ,
			PhoneNo varchar(50)  
        );  
  
        insert into #aResultData  
        (  
            Code,Text,OrderText,CustType,AddressCode,AddressText,AreaCode,AreaText,CityCode,CityText,  
            BillingStationCode,  
            IsCreditAllowed,  
            ServiceTaxByCode,  
            BillingPartyGstNo ,
			PhoneNo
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
    bc.billing_party_gst_no      ,
	bc.phone_nos
        from tbl_bus_cust bc  
  inner join TBL_APP_LIST_ELM a on bc.bc_type2app_elm=a.row_id  
        where bc.bc_status2app_elm = @nActiveRowId  
          and bc.cust_belongs2bus_ac = @nLoggedInBusAccRowId  
          and ( @sUserSearchText is null  or @sUserSearchText = '' or bc.cust_name LIKE @sUserSearchText + '%')  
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
  
  
        select  *
            --Code,  
            --Text,  
            --OrderText,  
            --CustType,  
            --AddressCode,  
            --AddressText,  
            --AreaText,  
            --AreaCode,  
            --CityText,  
            --CityCode,  
            --BillingStationCode,  
            --IsCreditAllowed,  
            --ServiceTaxByCode,  
            --BillingPartyGstNo  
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
  
