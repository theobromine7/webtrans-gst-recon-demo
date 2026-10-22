  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getIndentEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getIndentEntityGraph;
end
go    
          --    lgt_sp_getIndentEntityGraph 268477535,'',268437317,268435482,268435552 
		  --    lgt_sp_getIndentEntityGraph -1,'',268437317,268435482,268435552
CREATE procedure [dbo].[lgt_sp_getIndentEntityGraph](                      
 @nEntityRowId int = null,                      
 @sEntityId varchar(100) = null,                      
 @nLoginBranchRowId int = null,                      
 @nLoginBusAccRowId int = null,                      
 @sLoginUserId varchar(50) = 'RCPL'                      
)                      
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                   
                      
 declare @lIsLrEntryEditable bit = 0,  @IsAdminUser bit = 0, @lIsLrOpsStatusBooking bit = 0;                       
 declare @nLrPrintedCount int = 0, @lIsDoublePrintPrevented bit = 0,  @lIsLrEntryPrintable bit = 0;                       
 declare @nBookingStatusRowId int = (select top 1 row_id from tbl_app_list_elm where elm_ref = 'BOOKING');                      
 declare @nDispatchedStatusRowId int = (select top 1 row_id from tbl_app_list_elm where elm_ref = 'DISPATCHED');                      
 declare @nCancelledStatusRowId int = (select top 1 row_id from tbl_app_list_elm where elm_ref = 'CANCELLED'); 
 --declare @nDeliveredStatusRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'DELIVERED');   
 --declare @nBillingStatusRowId int = (select row_id from tbl_app_list_elm where elm_ref = 'BILL_CLOSED');                    
  
 declare @nBookingProcessRowId int = (                      
   select top 1 b.row_id                      
   from tbl_app_list_elm b, tbl_app_list a                      
   where b.list_elm2app_list = a.row_id                      
   and   a.list_ref = 'LR_BUSINESS_PROCESS'                      
   and   b.elm_ref = 'BOOKING_BP'                      
  );                        
 declare @nSiteToSiteRowId int = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='SITE-TO-SITE');                    
 declare @nSiteToWarehouseRowId int = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='SITE-TO-WAREHOUSE');                    
                    
                       
 declare @dChallanAmount float = null, @IsChallanPrepared bit = 0, @IsGdmPrepared bit = 0,@IsLrPrepared bit=0;                      
                       
 declare @IsWalkinConsignor bit = 0, @IsWalkinConsignee bit = 0, @sWalkinConsignor varchar(100) = null, @sWalkinConsignee varchar(100) = null;                      
 declare @sWalkinConsignorPincode varchar(6) = '', @sWalkinConsigneePincode varchar(6) = '';                      
                      
 set @nEntityRowId = isNull(@nEntityRowId, 0);                      
 set @sEntityId = isNull(@sEntityId, '');                    
                       
 /* Check values of both parameters before continue */                      
 --if (@nEntityRowId < 1) and (len(@sEntityId) < 4) goto Normal_Or_Error_Exit;                       
 --if (@nEntityRowId < 1) and (len(@sEntityId) > 4) select @nEntityRowId = row_id from tbl_indent_head where lr_id = @sEntityId and lr_frm2branch = @nLoginBranchRowId;                      
     

; -- or any column you use to determine latest

 /* Either header row id sent by caller or got it proper from LR id, then control will fall down to normal execution */                      
  -- if @nEntityRowId < 1 goto Normal_Or_Error_Exit;                     
                       
  if (@nLoginBusAccRowId is null)                      
   select top 1 @nLoginBusAccRowId = row_id from tbl_bus_acc order by row_id;                     
                      
 /* Get GC editable parameter values (ChallanAmount, IsChallanPrepared, IsGdmPrepared, IsSuperUser) */                      
 --select @dChallanAmount = sum(c.total_amount)                      
 --from tbl_indent_head a, tbl_lr_charges b, tbl_challen_head c                      
 --where b.lr_chrg_item2lr_head = a.row_id                      
 --and   isnull(b.lr_chrg_challan2challen,0) = c.row_id                      
 --and   a.row_id = @nHeaderRowId;                      
                      
 ----set @dChallanAmount = isNull(@dChallanAmount, -1);                       
 set @dChallanAmount = 0;                       
                
 --select @IsChallanPrepared = case                       
 -- when (@dChallanAmount < 0) then 0                      
 -- else 1                      
 --end;                       
                      
 select @IsGdmPrepared = COUNT(*)                      
  from tbl_lr_head a   join  tbl_lhs_det c                      
 on   c.row_id2lr_head = a.row_id                    
 where       a.indentid2Indent_Head =  @nEntityRowId;                 
      --other than cancel lr for enable cancel indent button          
   select @IsLrPrepared = COUNT(*)                      
  from tbl_lr_head a where a.indentid2Indent_Head =  @nEntityRowId and a.lr_ops_status2app_elm!=268435478;               
                 
 /* Value of access class must be found and should be 0 - else (a) found with 1 and (b) not found = means not super user */                      
 --select @IsSuperUser = (                      
 -- select cast(b.def_value as int)                      
 -- from tbl_app_config_var a, tbl_config_var_access_cls b, tbl_access_class c                   
 -- where b.shared_var2app_cfg_var = a.row_id                      
 -- and   b.shared2access_cls = c.row_id                      
 -- and   c.row_id = (select user2access_cls from tbl_user where upper(login_id) = upper(@sLoginUserId))                      
 -- and   upper(a.var_name) = 'LOCK_EDIT_AFTER_PRINT'                      
 -- );               
                
   select @IsAdminUser = (select top 1 case when user2access_cls=268435456 then 1 else 0 end from tbl_user where upper(login_id) = upper(@sLoginUserId))                      
                            
 --set @IsSuperUser = isNull(@IsSuperUser, 1);                       
                       
 --select @IsSuperUser = case                      
 -- when @IsSuperUser = 0 then 1                      
 -- when @IsSuperUser = 1 then 0                      
 --end;                        
                       
 /* Codition 01 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                         
 if (@dChallanAmount > 0) goto Fetch_LR_Entry;                       
                       
 /* Codition 02 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                         
 select @lIsLrEntryEditable = (                      
  select      top 1                 
   case                       
    when @dChallanAmount > 0 then 0                      
    when @dChallanAmount <= 0 then 1                      
   end                      
 );                        
 if (@lIsLrEntryEditable < 1) goto Fetch_LR_Entry;                      
                     
 --select @lIsLrEntryEditable = case when (  lr_ops_status2app_elm=@nDispatchedStatusRowId ) then 1 else 0 end  from tbl_indent_head where row_id =@nHeaderRowId                    
      if exists (                                    
  select 1                                     
  from tbl_indent_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_ops_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'CANCELLED' , 'DELIVERED' )                            
 ) begin                                    
  set @lIsLrEntryEditable = 0;                                   
  goto Fetch_LR_Entry;                
 end; 
             
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_billing_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'BILL_CLOSED' )                            
 ) begin                                    
  set @lIsLrEntryEditable = 0;                                   
  goto Fetch_LR_Entry;                
 end; 
                   
 --select @lIsLrEntryEditable = case when ( lr_ops_status2app_elm in (@nCancelledStatusRowId,@nDeliveredStatusRowId))  then 0 else @lIsLrEntryEditable end 
 --from tbl_indent_head where row_id =@nEntityRowId                   
                    
					        
 --select @lIsLrEntryEditable = case when ( lr_billing_status2app_elm in (@nBillingStatusRowId))  then 0 else @lIsLrEntryEditable end 
 --from tbl_indent_head where row_id =@nEntityRowId                   
                    
                  
                  
 if (@lIsLrEntryEditable=1) goto Fetch_LR_Entry;                    
                    
 /* Codition 03 - Decision reached as Gdm and challan both not prepared LR editable (for any user) */                      
 if ( (@IsGdmPrepared < 1) and (@IsChallanPrepared < 1) ) begin                      
  set @lIsLrEntryEditable = 1;                      
  goto Fetch_LR_Entry;                      
 end;                      
                      
 /* Codition 04 - Decision reached eiather of Gdm and challan prepared and not super user LR not editable */                      
 if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0))  begin                      
  set @lIsLrEntryEditable = 0;                      
  goto Fetch_LR_Entry;                      
 end;                      
                      
 /* Codition 05 - Decision reached eiather of Gdm and challan prepared and super user LR editable */                      
 if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0))  set @lIsLrEntryEditable = 1;                        
                  
                        
Fetch_LR_Entry:                      
 select @lIsLrEntryEditable = case when ( lr_ops_status2app_elm=@nCancelledStatusRowId)  then 0   
 when ( lr_ops_status2app_elm=@nBookingStatusRowId)  then 0   
  else @lIsLrEntryEditable end  from tbl_indent_head where row_id =@nEntityRowId                   

 set @nLrPrintedCount = ( select top 1 max(a.no_of_print)                      
  from tbl_print_status a, tbl_indent_head b                      
  where a._f_row_id = b.row_id                      
  and   b.row_id = @nEntityRowId                      
  and   a._f_obj_id = 20                      
 );  
 
 select @lIsDoublePrintPrevented = (select Top 1 cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'PREVENTDOUBLEPRINT');                      
 if (@lIsDoublePrintPrevented > 0) and (@nLrPrintedCount > 0)                       
  set @lIsLrEntryPrintable = 0                      
 else                        
  set @lIsLrEntryPrintable = 1;                         
               
 select @sWalkinConsignor = walkinconsignor, @sWalkinConsignorPincode = consignor_pincode,                      
  @sWalkinConsignee = walkinconsignee, @sWalkinConsigneePincode = consignee_pincode                      
 from tbl_walkin_party                      
 where walkinparty2lr_head = @nEntityRowId;              
                      
 if @@ROWCOUNT > 0 begin                      
  if len(ltrim(rtrim(@sWalkinConsignor))) > 0 set @IsWalkinConsignor = 1;                      
  if len(ltrim(rtrim(@sWalkinConsignee))) > 0 set @IsWalkinConsignee = 1;                      
 end;                      
                      
 /* Get LR header */                  
                    
           select  a.row_id, a.lr_id, a.creation_dt              
 ,   1 as IsLrEntryEditable              --@lIsLrEntryEditable
 --,case when @IsLrPrepared > 0 then 0 else 1 end  as IsLrEntryEditable              
               ,a.Load_Id,a.ConsignorMobileNo,a.consignor_gst_no,a.ConsigneeMobileNo,a.consignee_gst_no,
    a.eway_bill_no,a.franchise_ref_no,a.billing_party_gst_no,a.quatation_no,a.distance,
    a.driver_name,a.driver_contact,
  cast(2 as tinyint) as ContractExecuteStage, a.quatation_no,                      
  a.createdDate, a.grand_total    
  --, a.lr_stationary_id    
  , a.cust_lr_id, a.invoice_value, a.invoice_no,                       
  a.lr_total_qty, a.lr_total_weight--, a.esugamno    
  , a.remarks,-- a.foc,                       
  a.reference_no, --a.challan_no,    
   a.challan_date,                       
    --a.lr_franchise2bus_cust as FranchiseAgent_Code,                      
   --  (select cust_name from tbl_bus_cust where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,                      
  --a.is_cod, a.cod_amount,    
   a.reporting_date, cast(isnull(a.cc_attach,0) as bit) as cc_attach, a.is_pod_created, a.isviewedinloadingsheet,-- a.ser_tax,                       
  a.pvtremarks, a.specail_instruction, a.innerqty, null as airdet, cast(isnull(a.self,0) as bit) as self,                      
  a.lr_head2challan as ChallanId_Code,                      
   (select top 1 challen_id from tbl_challen_head where row_id = a.lr_head2challan) as ChallanId_Text,                      
  a.createdBy as UserCreated_Code,                       
   (select top 1 login_id from tbl_user where row_id = a.createdBy) as UserCreated_Text,                      
  a.lr_coll_typ2coll_typ as CollectionType_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_typ2coll_typ) as CollectionType_Text,                      
  a.lr_cor2bc_cust as Consignor_Code,                       
   (select top 1 cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as Consignor_Text,                        
  a.lr_con2bc_cust as Consignee_Code,                      
   (select top 1 cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as Consignee_Text,                      
  a.lr_billingparty2bc_cust as BillingParty_Code,                      
   (select  top 1 cust_name from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,                
    (select top 1 billing_party_gst_no from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                   
    (select top 1 billing_party_gst_no from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                   
 (select top 1 bc2primary_addr from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as CustomerAddress_Code, '' as CustomerAddress_Text,                
                     
   (select top 1 billing_party_gst_no from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as ConsignorGstNo,           
   (select top 1 billing_party_gst_no from tbl_bus_cust where row_id = a.lr_con2bc_cust) as ConsigneeGstNo,                         
                         
  a.lr_frm2branch as FromBranch_Code,                      
   (select top 1 branch_name from tbl_branch where row_id = a.lr_frm2branch) as FromBranch_Text,                      
  (                      
   select top 1 address.address2state                      
 from tbl_branch branch, tbl_address address                      
   where branch.row_id = a.lr_frm2branch                      
   and   branch.br_primary_add2address = address.row_id                      
  ) as FromBranchStateRowId,                       
  a.lr_to2branch as ToBranch_Code,                      
   (select top 1 branch_name from tbl_branch where row_id = a.lr_to2branch) as ToBranch_Text,                      
  (                      
   select top 1 address.address2state                      
   from tbl_branch branch, tbl_address address                      
   where branch.row_id = a.lr_to2branch                      
   and   branch.br_primary_add2address = address.row_id                      
  ) as ToBranchStateRowId,                          
  a.lr_del_area2area as DeliveryArea_Code,                      
   (select top 1 name from tbl_area where row_id = a.lr_del_area2area) as DeliveryArea_Text,                      
  a.lr_colled_at2area as CollectionArea_Code,                      
   (select  top 1 name from tbl_area where row_id = a.lr_colled_at2area)  as CollectionArea_Text,                      
  a.lr_created_at2branch as CreatedByBranch_Code,                      
   (select top 1 name from tbl_area where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,                      
  --a.lr_chrg2chrg_tmpl as ChargeTmpl_Code,                      
  -- (select tml_id from tbl_chrg_tmpl_def where row_id = a.lr_created_at2branch) as ChargeTmpl_text,                      
  --a.lr_taxed2tax_tmpl as TaxTmpl_Code,                      
  -- (select tml_id from tbl_taxes_tmpl_def where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,                      
  a.lr_vehicle_type2app_elm as VehicleType_Code,                      
   (select top 1 type_id from tbl_vehicle_type where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,                      
  a.lr_del_typ2app_elm as DeliveryType_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_del_typ2app_elm) as DeliveryType_Text,                      
  a.lr_ops_status2app_elm as OperationalStatus_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_ops_status2app_elm) as OperationalStatus_Text,                      
  a.lr_type2app_elm as LrType_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_type2app_elm) as LrType_Text,                       
  a.lr_current_br2site as CurrentBranch_Code,                      
   (select top 1 branch_name from tbl_branch where row_id = a.lr_current_br2site) as CurrentBranch_Text,                      
  a.lr_payment_type2app_elm as PaymentType_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_payment_type2app_elm) as PaymentType_Text,                      
  a.lr_created_for2account as CreatedForAccount_Code,                      
   (select top 1 name from tbl_bus_acc where row_id = a.lr_created_for2account) as CreatedForAccount_Text,                       
  a.lr_route2route_master as Route_Code,                      
   (select top 1 route_name from tbl_route_master where row_id = a.lr_route2route_master) as Route_Text,                      
  a.lr_billing_status2app_elm as BillingStatus_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_billing_status2app_elm) as BillingStatus_Text,                      
  a.lr_created2bus_dept as CreatedForBusDept_Code,                 
   (select top 1 name from tbl_bus_dept where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,                      
  --a.lr_coll_status2app_elm as CollectionStatus_Code,                      
  -- dbo.jwf_fn_getAppListElm_Name(a.lr_coll_status2app_elm) as CollectionStatus_Text,                      
  a.lr_coll_addr2adderss as CollectionAddress_Code,                      
   --(select top 1 totaladdress from avw_address where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text,
   (SELECT  TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_coll_addr2adderss) AS CollectionAddress_Text,
  a.lr_del_addr2address as DeliveryAddress_Code,                      
   --(select top 1 totaladdress from avw_address where row_id = a.lr_del_addr2address ) as DeliveryAddress_Text, 
   (SELECT  TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_del_addr2address) AS DeliveryAddress_Text,
  a.lr_state2app_elm as LrState_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_state2app_elm) as LrState_Text,                      
  a.billing_station2branch as BillingStationBranch_Code,                      
   (select TOP 1 branch_name from tbl_branch where row_id = a.billing_station2branch) as BillingStationBranch_Text,                      
  a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,                      
  --a.insurance_by2app_elm as InsuranceBy_Code,                      
  -- dbo.jwf_fn_getAppListElm_Name(a.insurance_by2app_elm) as InsuranceBy_Text,                      
  --a.insured_by2app_elm as InsuranceCompany_Code,                      
  -- dbo.jwf_fn_getAppListElm_Name(a.insured_by2app_elm) as InsuranceCompany_Text,                      
  a.lr_cntct2contact as Contact_Code,                      
   (select TOP 1 salutation + ' ' + fname + ' ' + lname from tbl_contact where row_id = a.lr_cntct2contact) as Contact_Text,                      
  a.lr_vehicle2vehicle as VehicleNo_Code,                      
   (select TOP 1 rto_no from tbl_vehicle_master where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,                      
  a.lr_payable2app_elm as PayableBy_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_payable2app_elm) as PayableBy_Text,                      
  --a.lr_gdn2branch as GowdownBranch_Code,                      
  -- (select branch_name from tbl_branch where row_id = a.lr_gdn2branch) as GowdownBranch_Text,                      
  a.lr_cc_type2app_elm as CCType_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_cc_type2app_elm) as CCType_Text,                      
  a.lr_tocity as ToCity_Code,                      
   (select TOP 1 city_name from tbl_city where row_id = a.lr_tocity) as ToCity_Text,                      
  --a.lr_reciptmode2app_elm as ReceiptMode_Code,                      
  -- dbo.jwf_fn_getAppListElm_Name(a.lr_reciptmode2app_elm) as ReceiptMode_Text,                      
  a.lr_transmode2app_elm as TransportMode_Code,                      
   dbo.jwf_fn_getAppListElm_Name(a.lr_transmode2app_elm) as TransportMode_Text,                      
  cast(a.specail_instruction as int) as ModificationReason_Code,                       
   (                      
    select TOP 1 y.reason                      
    from tbl_reason_details x, tbl_reason_master y, tbl_document_types z                      
    where x.reason_det2reasonhead = y.row_id                      
    and   x.reason_det2doctype = z.row_id                      
    and   x.row_id = cast(a.specail_instruction as int)                       
    and   upper(z.doc_type) = 'LR'                      
   ) as ModificationReason_Text,                      
  a.lr_delat_addres--,                    
                      
  --a.from_warehouse2branch as FromWarehouse_Code,                      
  -- (select branch_name from tbl_branch where row_id = a.from_warehouse2branch) as FromWarehouse_Text                    
  -- , a.to_warehouse2branch as ToWarehouse_Code                      
  -- ,(select branch_name from tbl_branch where row_id = a.to_warehouse2branch) as ToWarehouse_Text                    
                         
  -- , a.to_site_id                     
                     
  -- , a.from_site_id                     
                
                  
  -- ,a.invoice_date                    
   -- , (select top 1 ad.area_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromPin_Code,                      
   --(select top 1 ad.pincode from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromPin_Text                     
                
     , null as FromPin_Code,                      
   null as FromPin_Text                 
   --, (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromCity_Code,                      
   --(select top 1 ad.city_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromCity_Text                     
   -- , (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromDistrict_Code,                      
   --(select top 1 ad.district_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromDistrict_Text                    
   --, (select top 1 ad.state_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromState_Code,                      
   --(select top 1 ad.state_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromState_Text                    
   --  ,a.from_address                     
--    ,(select top 1 addr.line1  + ' ' + city.city_name  + ' ' + addr.pincode  from TBL_BUS_CUST bc join TBL_ADDRESS addr on                
-- bc.bc2primary_addr=addr.row_id join TBL_AREA area on addr.address2area=area.row_id                 
--join TBL_CITY city on area.area_belongs2city=city.row_id where bc.row_id=a.lr_cor2bc_cust) from_address                
                
  --, (select top 1 ad.area_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToPin_Code,                      
  -- (select top 1 ad.pincode from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToPin_Text                     
                       
  --  , (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToDistrict_Code,                      
  -- (select top 1 ad.district_name from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToDistrict_Text                    
  -- , (select top 1 ad.state_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToState_Code,                      
  -- (select top 1 ad.state_name from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToState_Text                    
    ,a.to_address  , a.pod_station as pod_station_Code, (select branch_name from tbl_branch where row_id = a.pod_station) as pod_station_Text ,
	isnull(MultipointPickupDelivery,0) as MultipointPickupDelivery, a.MultiAddress                   
 -- ,(select top 1 addr.line1 + ' ' + city.city_name+ ' ' +addr.pincode    from  TBL_BUS_CUST bc join TBL_ADDRESS addr on                 
 --bc.bc2primary_addr=addr.row_id  join TBL_AREA area on addr.address2area=area.row_id                 
 --join TBL_CITY city on area.area_belongs2city=city.row_id where bc.row_id=a.lr_con2bc_cust) to_address                 
                
  --,a.distance                    
 ,isnull(a.is_local_collection,0) as is_local_collection                    
 --,isnull(a.is_local_delivery,0) as is_local_delivery                    
 --,a.stnreceivedate                    
 --,case when a.stnreceivedate is null then 0 else 1 end as IsStnReceived                    
 --, a.foc_ref2lr_head as FocRefId_Code                      
   --,(select top 1 lr.lr_id from tbl_indent_head lr where lr.row_id=a.foc_ref2lr_head) as FocRefId_Text                     
   -- ,a.contact_info                  
   --  ,a.from_bank2App_elm as FromBank_Code                   
   --,dbo.jwf_fn_getAppListElm_Name(a.from_bank2App_elm) as FromBank_Text                  
   -- ,a.to_bank2App_elm as ToBank_Code                   
   --,dbo.jwf_fn_getAppListElm_Name(a.to_bank2App_elm) as ToBank_Text                  
                   
   -- ,a.from_region2region as FromRegion_Code                   
   --,(select top 1 regionname from tbl_region where row_id = from_region2region) as FromRegion_Text                  
                  
   --  ,a.to_region2region as ToRegion_Code                   
   --,(select top 1 regionname from tbl_region where row_id = to_region2region) as ToRegion_Text                  
                  
  --,a.item_category2category as ItemCategory_Code                  
  --,  (select top 1 c.category_name from TBL_CATEGORY_MASTER c where c.row_id  =a.item_category2category) as ItemCategory_Text                   
        
  -- ,a.location2location as Location_Code                  
  --,  (select top 1  ar.[name] ) as Location_Text                 
    
   --, a.location2location AS Location_Code
   --, ar.name        AS Location_Text
--FROM tbl_indent_head a
--JOIN tbl_bus_cust bc 
--    ON bc.row_id = a.location2location          -- replaces tbl_location
--JOIN tbl_address ad 
--    ON ad.row_id = bc.bc2primary_addr
--JOIN tbl_area ar 
--    ON ar.row_id = ad.address2area;
	  
   ,a.business_unit2business_unit as CBusinessUnit_Code                  
  ,  (select top 1 c.[business_unit] from tbl_business_unit c where c.row_id  =a.business_unit2business_unit) as CBusinessUnit_Text                    
                  
  ,a.row_id as IndentId_Code                  
  ,  a.lr_id as IndentId_Text                 
   ,a.cargo_ready_date                
   , a.transporter2bus_cust as Transporter_Code,                      
     (select TOP 1 cust_name from tbl_bus_cust where row_id = a.transporter2bus_cust) as Transporter_Text                 
                
   ,a.tarrif_type2App_elm as TarrifType_Code                   
   ,dbo.jwf_fn_getAppListElm_Name(a.tarrif_type2App_elm) as TarrifType_Text                  
                
     ,a.movement_type2App_elm as MovementType_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                    
     ,a.expected_collection_date                  
  , a.customer2bus_cust as Customer_Code                    
   ,(select TOP 1 cust_name from tbl_bus_cust where row_id = a.customer2bus_cust) as Customer_Text                
    , a.threepl2bus_cust as ThreePL_Code                  
   ,(select TOP 1 cust_name from tbl_bus_cust where row_id = a.threepl2bus_cust) as ThreePL_Text                
      ,a.buyer--,a.[route],a.failure_reason,a.planing_failure_reason,a.utilization_failure_reason                
    ,a.indent_mode2app_list_elm as IndentMode_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.indent_mode2app_list_elm) as IndentMode_Text                 
    ,a.vehicletype_trans2app_elm as VehicleTypeTransporter_Code,                       
   (select TOP 1 type_id from tbl_vehicle_type where row_id = a.vehicletype_trans2app_elm) as VehicleTypeTransporter_Text                
    ,a.servicetype_trans2app_elm as ServiceTypeTransporter_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.servicetype_trans2app_elm) as ServiceTypeTransporter_Text                 
    ,a.tarriftype_trans2app_elm as TarrifTypeTransporter_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.tarriftype_trans2app_elm) as TarrifTypeTransporter_Text          
   ,a.billingtype_trans2app_elm as BillingTypeTransporter_Code,                       
   dbo.jwf_fn_getAppListElm_Name(a.billingtype_trans2app_elm) as BillingTypeTransporter_Text                 
   ,(select top 1 t.carry_capacity from TBL_VEHICLE_MASTER v inner join tbl_vehicle_type t on v.vehicle2vehicle_type = t.row_id where v.row_id = a.lr_vehicle2vehicle ) as VehicleCapacity                
   ,vehicle_utilization, isnull(KPI_1,0) as KPI_1,isnull(KPI_2,0) as KPI_2,isnull(KPI_3,0) as KPI_3,isnull(KPI_4,0) as KPI_4,isnull(KPI_5,0) as KPI_5                
   ,isnull(KPI_6,0) as KPI_6,isnull(KPI_7,0) as KPI_7,isnull(KPI_8,0) as KPI_8,                
  case when a.lr_ops_status2app_elm=268435477 then  ( case when isnull(KPI_9,1) = 0 then 1 else 0 end ) else 0 end as KPI_9, ---if lr is delivered then only show damage KPI damage periferal will be only if unloading is not ok                
   isnull(KPI_10,0) as KPI_10,isnull(KPI_11,0) as KPI_11,isnull(KPI_12,0) as KPI_12,isnull(KPI_13,0) as KPI_13                
  ,isnull(is_express,0) as is_express ,isnull(is_express_transporter,0) as is_express_transporter                
  , (select top 1 lr_id from tbl_lr_head where indentid2indent_head=a.row_id) as GcId                
 -- ,  (select top 1 create_date from tbl_indent_history where status2app_list_elm = 898435925 and indentid2indent_head=a.row_id  ) as ThreePLAssignedDate                
 -- ,  (select top 1 create_date from tbl_indent_history where status2app_list_elm = 898435926 and indentid2indent_head=a.row_id  ) as ThreePLAcceptedDate                
 -- ,  (select top 1 create_date from tbl_indent_history where status2app_list_elm = 898435929 and indentid2indent_head=a.row_id  ) as VehicleAssignedDate                
 ,createdDate,a.creation_dt  as WorkingDate                
 ,(select  (fname +' '+ mname + ' ' + Lname)  from tbl_contact  where row_id = a.buyer2contact) as Buyer_Text                
  , a.buyer2contact as Buyer_Code                  
  ,a.revised_schedule_date                
  , isnull((select top 1 rfq_id from  tbl_rfq_head where row_id2indent_head=a.row_id), '') as Rfq_Text ,
  isnull((select top 1 row_id from  tbl_rfq_head where row_id2indent_head=a.row_id), '') as Rfq_Code 
                
  -- , (select top 1 branch_name from TBL_BRANCH where row_id=a.crossdock2branch) as CrossdockBranch_Text,                      
  --a.crossdock2branch as CrossdockBranch_Code                  
    --  a.row_id2load as TenderLoadRowId_Code                
  --,(select top 1 LoadId from Tndr_Load where row_id=a.row_id2load) as TenderLoadRowId_Text                
  ,a.ShipmentNumber2shipment                  
  ,a.Revised_expected_collection_date                
  ,a.Revised_expected_collection2reason_mst as RevisedExpectedCollectionReason_Code                 
  --,(select reason +' - '+ isnull(reason_code,'') from TBL_REASON_MASTER where row_id=a.Revised_expected_collection2reason_mst) as RevisedExpectedCollectionReason_Text                
  ,a.Revised_expected_Delivery2reason_mst   as RevisedExpectedDeliveryReason_Code                 
 -- ,(select reason +' - '+ isnull(reason_code,'') from TBL_REASON_MASTER where row_id=a.Revised_expected_Delivery2reason_mst)   as RevisedExpectedDeliveryReason_Text                
  --,(select top 1 business_unit +' '+ location +' '+Location_code FROM   tbl_business_unit   bu   join tbl_location buloc on bu.location2location=buloc.row_id AND  bu.location_code=a.OriginCode )as ConsignorBusinessUnit                
  --,(select top 1business_unit +' '+ location +' '+Location_code FROM   tbl_business_unit   bu   join tbl_location buloc on bu.location2location=buloc.row_id AND  bu.location_code=a.DestinationCode ) as  ConsigneeBusinessUnit                
 
 -- Consignor
--,(SELECT TOP 1 
--        bu.business_unit + ' ' + ar.[name] + ' ' + bu.location_code
-- FROM   tbl_business_unit bu
-- JOIN    tbl_area ar       ON ar.row_id= bu.location2location

-- WHERE  bu.location_code = a.OriginCode
--) AS ConsignorBusinessUnit,

---- Consignee
--(SELECT TOP 1 
--        bu.business_unit + ' ' + ar.[name] + ' ' + bu.location_code
-- FROM   tbl_business_unit bu
-- JOIN   tbl_area ar       ON ar.row_id = bu.location2location

-- WHERE  bu.location_code = a.DestinationCode
--) AS ConsigneeBusinessUnit

 ,isnull(Is_UserInputExpectedDeliveryDate,0) Is_UserInputExpectedDeliveryDate                
 ,a.TotalPlanned_CBM              
  ,ISNULL(a.is_autoindent,0) is_autoindent            
 from tbl_indent_head a   
--left JOIN tbl_bus_cust bc 
--    ON bc.row_id = a.location2location          -- replaces tbl_location
--JOIN tbl_address ad 
--    ON ad.row_id = bc.bc2primary_addr
--JOIN tbl_area ar 
--    ON ar.row_id = ad.address2area
                      
 where a.row_id = @nEntityRowId                    
 order by a.creation_dt desc;              
                    
  ;With CTE_AppElm as 
(
    select 
        ale.row_id,
        ale.name 
    from TBL_APP_LIST_ELM ale with (nolock)
)      
     
 /* Get LR item details */                      
 select lr_dtls.row_id, 
  lr_dtls.lr_details2lr_head,                      
  lr_dtls.item_rate,                      
  lr_dtls.item_qty,                  
  lr_dtls.item_act_wt,                      
  lr_dtls.item_charged_wt,                      
  lr_dtls.invoice_no,                      
  lr_dtls.invoice_amt,                      
  lr_dtls.distance,                      
  lr_dtls.item_length,                      
  lr_dtls.item_height,                      
  lr_dtls.item_width,         
  lr_dtls.lr_consgmt_charges,                      
  lr_dtls.cntr_coll_chrg,                      
  lr_dtls.cntr_delv_chrg,                      
  lr_dtls.cntr_godwn_chrg,                      
  lr_dtls.lr_items2app_elm as ItemType_Code,                      
  A1.name as ItemType_Text, 
  item_desc,                      
  lr_dtls.lr_pkg_type2app_elm as PackingType_Code,                      
   A2.name as PackingType_Text,                      
  lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,    
   A3.name as GeneralUnits_Text,       
   lr_dtls.invoicedate, 
   lr_dtls.pieces,
   lr_dtls.edi_no,                         
  lr_dtls.createdate,
  lr_dtls.updatedate,                     
  source_site_id as SourceSiteId_Code,                    
  source_site_id as SourceSiteId_Text,                    
   Item2ItemMaster as Part_Code,                    
  --, item.itemname as Part_Text  , 
   lr_dtls.partno as Part_Text  ,  
   lr_dtls.partno, 
 -- item.brand_name as Make                    
  --,item.model_no as Model                    
  lr_dtls.serial_no,                     
 -- ,item.item2category as ItemCategory                  
  --,lr_dtls.remark                   
 lr_dtls.po_no ,
 lr_dtls.eway_bill_no, 
 lr_dtls.eway_bill_date, 
 lr_dtls.eway_bill_validupto,
 lr_dtls.Planned_CBM                
 from tbl_indent_details lr_dtls
 left join CTE_AppElm A1 On A1.row_id = lr_dtls.lr_items2app_elm
 left join CTE_AppElm A2 On A2.row_id = lr_dtls.lr_pkg_type2app_elm
 left join CTE_AppElm A3 On A3.row_id = lr_dtls.lr_gen_units2app_elm-- left join  tbl_item_master item on lr_dtls.item2itemmaster=item.row_id                     
 where lr_dtls.lr_details2lr_head = @nEntityRowId;     
 print 1;
  
  /* Get LR charges */                                                          
 WITH FilteredCharges AS ( select                                 
   lr_charges.row_id, lr_charges.lr_chrg_item2lr_head,                                
   lr_charges.amount, lr_charges.paid_dt,                                
   (select right(chrg_code,3) from tbl_chrg_head with(nolock) where row_id = lr_charges.lr_chrg_hd2chrg_hd) as ChargeCode,                                    
   lr_charges.lr_chrg_hd2chrg_hd as ChargeHead_Code,                                
    (select title from tbl_chrg_head with(nolock) where row_id = lr_charges.lr_chrg_hd2chrg_hd) as ChargeHead_Text,   
    '268435565' as ChargeBusinessProcess_Code,     
 'Booking' as ChargeBusinessProcess_Text,   
 --lr_charges.lr_chrg_bp2app_elm as ChargeBusinessProcess_Code,  
    --dbo.jwf_fn_getAppListElm_Name(lr_charges.lr_chrg_bp2app_elm) as ChargeBusinessProcess_Text,                 
   lr_charges.lr_chrg_bp_owner2branch as BusinessProcessOwner_Code,                                   
    (select branch_name from tbl_branch with(nolock) where row_id = lr_charges.lr_chrg_bp_owner2branch) as BusinessProcessOwner_Text,                                
   lr_charges.createdate,                                
   lr_charges.updatedate                                
  from tbl_lr_charges lr_charges                       
  where lr_charges.lr_chrg_hd2chrg_hd not in ( (select row_id  from tbl_chrg_head with(nolock) where title in ('S tax', 'CGST', 'SGST', 'IGST', 'UGST')))
  and	lr_charges.lr_chrg_item2lr_head = @nEntityRowId                                
  and   lr_charges.lr_chrg_bp2app_elm = @nBookingProcessRowId    
  
   
 
 union all                                
  select cast((row_number() over(order by b.chrg_tmpl_det2chrg_head asc)) as int) * -1 as row_id, @nEntityRowId lr_chrg_item2lr_head,                     
   null as amount, null as paid_dt,                                
   right(c.chrg_code,3) as ChargeCode,                                
   b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,                                
   ---1 as ChargeBusinessProcess_Code,   
   --null as ChargeBusinessProcess_Text,   
    '268435565' as ChargeBusinessProcess_Code,  'Booking' as ChargeBusinessProcess_Text,   
   -1 as BusinessProcessOwner_Code,   null as BusinessProcessOwner_Text,                                
   null as createdate, null as updatedate                                
  from tbl_chrg_tmpl_def a with(nolock), tbl_chrg_tmpl_det b with(nolock), tbl_chrg_head c with(nolock), tbl_bus_acc d  with(nolock)                               
  where c.title not in ('S tax', 'CGST', 'SGST', 'IGST', 'UGST')
  and	b.chrg_tmpl_det2chrg_tmpl_def = a.row_id                                
  and   b.chrg_tmpl_det2chrg_head = c.row_id                                
  and   a.row_id = d.lr_charges2chrg_tmpl                                
  and   d.row_id = @nLoginBusAccRowId                                
  and not exists (
	select 1 
        from tbl_lr_charges lrc with(nolock)
        join tbl_chrg_head ch with(nolock) on ch.row_id = lrc.lr_chrg_hd2chrg_hd
        where lrc.lr_chrg_item2lr_head = @nEntityRowId
          and lrc.lr_chrg_bp2app_elm = @nBookingProcessRowId
          and (b.chrg_tmpl_det2chrg_head = lrc.lr_chrg_hd2chrg_hd and isnull(lrc.amount, 0) <> 0)
  )                                
  --  select y.lr_chrg_hd2chrg_hd                                
  --  from tbl_lr_head x with(nolock), tbl_lr_charges y with(nolock)                                
  --  where y.lr_chrg_item2lr_head = x.row_id 
  --  and   x.row_id = @nEntityRowId                                
  --  and   y.lr_chrg_bp2app_elm = @nBookingProcessRowId                                    
  --  )
	),  OrderedCharges AS (
    SELECT 
        *,
        CASE 
            WHEN ChargeHead_Text = 'FREIGHT' THEN 1
            WHEN ChargeHead_Text = 'B C' THEN 2
            WHEN ChargeHead_Text = 'HANDLING' THEN 3
            WHEN ChargeHead_Text = 'CARTAIGE' THEN 4
            WHEN ChargeHead_Text = 'DOOR DEL' THEN 5
            WHEN ChargeHead_Text = 'OTHERS' THEN 6
            WHEN ChargeHead_Text = 'BULKY' THEN 7
            WHEN ChargeHead_Text = 'CGST' THEN 8
            WHEN ChargeHead_Text = 'SGST' THEN 9
            WHEN ChargeHead_Text = 'IGST' THEN 10
            WHEN ChargeHead_Text = 'UGST' THEN 11
            WHEN ChargeHead_Text = 'COVID CHARGES' THEN 12
            WHEN ChargeHead_Text = 'HAMALI' THEN 13
            WHEN ChargeHead_Text = 'INS CHG' THEN 14
			WHEN ChargeHead_Text = 'RE BK CHG' THEN 15
            WHEN ChargeHead_Text = 'LC CHG' THEN 16
            WHEN ChargeHead_Text = 'B EXPS' THEN 17
            WHEN ChargeHead_Text = 'SUR CHG AOC' THEN 18
            WHEN ChargeHead_Text = 'BALANCE' THEN 19
            WHEN ChargeHead_Text = 'EWB CHG' THEN 20
            ELSE 99
        END AS SortOrder
    FROM FilteredCharges
)
SELECT * FROM OrderedCharges ORDER BY SortOrder;     
----Get business Units                
select row_id, indent_id2Indent_head,                
business_unit2business_unit as BusinessUnit_Code,                
(select TOP 1 business_unit from tbl_business_unit where row_id = business_unit2business_unit) as BusinessUnit_Text                
 from tbl_indent_business_unit where indent_id2Indent_head=@nEntityRowId                
                
Normal_Or_Error_Exit:                      
                      
end 
try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                       
end catch; 