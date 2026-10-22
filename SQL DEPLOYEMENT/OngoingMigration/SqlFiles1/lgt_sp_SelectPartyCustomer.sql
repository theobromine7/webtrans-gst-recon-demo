if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectPartyCustomer') and type = 'P')
begin
   drop procedure lgt_sp_SelectPartyCustomer;
end

go

--lgt_sp_SelectPartyCustomer 100,'%','',0,268435457
CREATE procedure [dbo].[lgt_sp_SelectPartyCustomer]          
(        
 @nTopRows int,  
 @sUserSearchText varchar(30) = '',   
 @sUmbrellaSearchText varchar(30) = '',  
 @sExcludeRowIds varchar(2000) = '',  
 @sLoginBranchRowId int = 0 ,     
 @nLoggedInBusAccRowId int = 268435457     
       
)             
as          
begin try        
    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                
   declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;           
             
 declare @nAreaRowId int = 0, @nDistrictRowId int = 0;          
 declare @nActiveRowId int = ( select b.row_id   from tbl_app_list_elm b, tbl_app_list a    where b.list_elm2app_list = a.row_id  and   b.elm_ref = 'ACTIVE');           
 declare @aPinCodes table (PinCode varchar(30));           
 declare @aCustTypes table (RowId int, CustType varchar(1));             
          
 insert into @aCustTypes  select b.row_id, left(b.elm_ref,1)  from tbl_app_list a, tbl_app_list_elm b        where b.list_elm2app_list = a.row_id          
  and   a.list_ref='ACCOUNT_TYPES' and   b.elm_ref in ('CUSTOMER');              
          
       select top (@nTopRows)  left(a.cust_name,3) as OrderText, a.row_id as Code, a.cust_name as Text,           
        'customer' as CustType,                   
       b.row_id AddressCode, b.line1 as AddressText,           
       --b.area_row_id as AreaCode, b.area_name as AreaText,          
       a.billing_station2branch as BillingStationCode, a.iscreditallowed as IsCreditAllowed, isnull(a.stax_app_to2app_elm,0) as ServiceTaxByCode,          
       a.billing_party_gst_no as BillingPartyGstNo          
      ,(select top 1 isnull(d.name,'') from tbl_app_list_elm d where d.row_id = a.buss_type2app_list_elm) as PartyBusinessType          
   --,b.city_row_id as CityCode , b.city_name as CityText        
    , a.bus_cust_belongs2branch as Branch_Code    ,
	(select top 1 branch_name  from TBL_BRANCH where row_id = a.bus_cust_belongs2branch ) as Branch_Text
      from tbl_bus_cust a --jwf_vw_address b, 
	   LEFT JOIN TBL_ADDRESS b ON b.party2bus_cust = a.row_id  -- Join with address based on party2bus_cust
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area -- Join to fetch Area Address
	LEFT JOIN TBL_CITY city ON city.row_id = b.address2city
	
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id 
	 -- tbl_app_list_elm c           
       where --a.bc2primary_addr = b.row_id  and        
          a.bc_status2app_elm = c.row_id          
       and   isnull(a.is_sbp, 0) < 1          
       and   c.row_id = @nActiveRowId          
       and   a.bc_type2app_elm in (select RowId from @aCustTypes)          
       and   a.cust_belongs2bus_ac = @nLoggedInBusAccRowId          
                 
         and   a.cust_name like @sUserSearchText  ;        
goto Normal_Exit;                                           
Custom_Error_Exit:                
raiserror (@sCustomErrMsg, 0, 0) with nowait;    
Normal_Exit:            
end try       
begin catch                         
select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;