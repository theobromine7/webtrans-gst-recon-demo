
  

-- lgt_sp_SelectCommonGSTcustomer_PreCntr 2000,'%%','','','268436333'      
Alter procedure lgt_sp_SelectCommonGSTcustomer_PreCntr       
(            
 @nTopRows int,            
 @sUserSearchText varchar(30),            
 @sUmbrellaSearchText varchar(30),            
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId varchar(15)              
)            
as                
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);             
         
		
		 
 select coreqry.* from             
 (            
 select top (2000)            
  a.row_id as Code,
  a.billing_party_gst_no As Text, 
  a.cust_name as cust_name,
  --Concat(gst_address1,gst_pincode) CustAdd   
  Concat(ad.line1,ad.line2,ad.pincode) CustAdd 
 from TBL_BUS_CUST a, tbl_app_list_elm d  ,TBL_ADDRESS ad    
 where         
 --a.row_id = c.wrkng_cntact2contact            
 --and   c.wrk_branch2branch = b.row_id            
   a.bc_type2app_elm = d.row_id  and
   a.bc_billing2address=ad.row_id
 and   (d.elm_ref = 'CORPORATE_CUSTOMER' or  d.elm_ref = 'WALK-IN_ENQ.')           
  and (a.billing_party_gst_no is not null and ltrim(rtrim(a.billing_party_gst_no)) <> '')

 and   1 = case                
     when @sUserSearchText = '%' then 1                
     when a.cust_name like @sUserSearchText then 1      
    when a.billing_party_gst_no like @sUserSearchText then 1      
     else 0                
    end            
 ) coreqry        
 --where coreqry.Text like @sUserSearchText   
 order by coreqry.Text            
             
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;       