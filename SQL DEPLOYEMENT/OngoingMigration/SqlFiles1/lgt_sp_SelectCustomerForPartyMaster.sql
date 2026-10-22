
--lgt_sp_SelectPartyCustomer 100,'%','',0,0,268435457,268436597    
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCustomerForPartyMaster') and type = 'P')

	drop procedure lgt_sp_SelectCustomerForPartyMaster;
go	 

-- lgt_sp_SelectCustomerForPartyMaster 200,'%','%','',100001144,268435457,268435552

Create procedure [dbo].lgt_sp_SelectCustomerForPartyMaster              
(            
 @nTopRows int = 0,      
 @sUserSearchText varchar(30) = '',       
 @sUmbrellaSearchText varchar(30) = '',      
 @sExcludeRowIds varchar(2000) = '',      
 @sLoginBranchRowId int = 0 ,         
 @nLoggedInBusAccRowId int = 268435457      
 ,@LoginUserid int = 0
           
)                 
as              
begin try            
        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
   declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
                 
 declare @nAreaRowId int = 0, @nDistrictRowId int = 0;              
 declare @nActiveRowId int;
 select TOP 1 @nActiveRowId = b.row_id
from tbl_app_list_elm b
join tbl_app_list a on b.list_elm2app_list = a.row_id
where b.elm_ref = 'ACTIVE'
and a.list_ref = 'OBJECT_STATUS'
order by b.row_id;
 declare @aPinCodes table (PinCode varchar(30));               
 declare @aCustTypes table (RowId int, CustType varchar(1));                 
              
 insert into @aCustTypes  
 select b.row_id, left(b.elm_ref,1) 
 from tbl_app_list a, tbl_app_list_elm b        
 where b.list_elm2app_list = a.row_id              
  and   a.list_ref='ACCOUNT_TYPES' and   b.elm_ref in ('CORPORATE_CUSTOMER');                  
              
       select distinct top (@nTopRows)  
	   left(a.cust_name,3) as OrderText, 
	   a.row_id as Code, a.cust_name as Text,               
       case             
            when (a.bc_type2app_elm In (select top 1 RowId from @aCustTypes where CustType = 'C')) THEN 'Corporate'            
        END AS CustType ,                     
       b.row_id AddressCode, b.line1 as AddressText,               
       a.billing_station2branch as BillingStationCode, 
	   a.iscreditallowed as IsCreditAllowed, 
	   isnull(a.stax_app_to2app_elm,0) as ServiceTaxByCode,              
       a.billing_party_gst_no as BillingPartyGstNo              
      ,(select top 1 isnull(d.name,'') from tbl_app_list_elm d where d.row_id = a.buss_type2app_list_elm) as PartyBusinessType              
  , a.bus_cust_belongs2branch as Branch_Code ,   
  (select top 1 branch_name  from TBL_BRANCH where row_id = a.bus_cust_belongs2branch ) as Branch_Text    
      from tbl_bus_cust a      
   OUTER APPLY (SELECT TOP 1 * FROM TBL_ADDRESS b WHERE b.party2bus_cust = a.row_id) b      
   LEFT JOIN TBL_AREA area ON area.row_id = b.address2area     
   LEFT JOIN TBL_CITY city ON city.row_id = b.address2city    
   JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id     
  and exists (
    select 1
    from tbl_bus_cust_dept bcd
    where bcd.party2bus_cust = a.row_id and bcd.dept2bus_dept in (select usr_dept2bus_dept  from tbl_user_dept  where dept2user = @LoginUserid))   
   
             
       where           
          a.bc_status2app_elm = c.row_id              
       and   isnull(a.is_sbp, 0) < 1              
       and   c.row_id = @nActiveRowId              
       and   a.bc_type2app_elm in (select RowId from @aCustTypes)              
       and   a.cust_belongs2bus_ac = @nLoggedInBusAccRowId              
       and a.cust_name like '%' + @sUserSearchText + '%'      
       --and bcd.dept2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @LoginUserid)    
   --and a.bus_cust_belongs2branch in (select usr_branch2branch from tbl_user_branch where branch2user = @LoginUserid)    
    
goto Normal_Exit;                                               
Custom_Error_Exit:                    
raiserror (@sCustomErrMsg, 0, 0) with nowait;        
Normal_Exit:                
end try           
begin catch                             
select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();             
raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch;





