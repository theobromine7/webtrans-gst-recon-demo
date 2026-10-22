if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getIndentEntityGraph_for_lr') and type = 'P')
begin
   drop procedure lgt_sp_getIndentEntityGraph_for_lr;
end

go
-- lgt_sp_getIndentEntityGraph_for_lr 805308380
CREATE procedure [dbo].[lgt_sp_getIndentEntityGraph_for_lr](                        
 @nEntityRowId int = null                      
)                        
as                        
begin try    
  
declare                        
 @sEntityId varchar(100) = null,                        
 @nLoginBranchRowId int = null,                        
 @nLoginBusAccRowId int = null,                        
 @sLoginUserId varchar(50) = 'RCPL'    
                    
      declare @isAutoIndent bit=0              
   select @isAutoIndent=isnull(is_autoindent,0) from TBL_INDENT_HEAD where row_id=@nEntityRowId              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
                         
   -- set @sLoginUserId='V.Balaji'                  
    if ( exists(select top 2 * from [dbo].[TBL_RFQ_HEAD] where row_id2indent_head=@nEntityRowId and rfq_status <> 2)  and                  
exists(select user2access_cls,* from tbl_user where upper(login_id) = upper(@sLoginUserId) and user2access_cls<>268435456))                  
begin                  
raiserror('RFQ is not approved, So cant create CN',16,1);-- WBT-7555 FM CAT-CN generation Lock on Indent                  
goto Normal_Or_Error_Exit;                   
end                  
                  
 declare @lIsLrEntryEditable bit = 1, @IsSuperUser bit = 0, @lIsLrOpsStatusBooking bit = 0;                         
 declare @nLrPrintedCount int = 0, @lIsDoublePrintPrevented bit = 0,  @lIsLrEntryPrintable bit = 0;                         
 declare @nBookingStatusRowId int = (select top 1  row_id from tbl_app_list_elm where elm_ref = 'BOOKING');                        
 declare @nDispatchedStatusRowId int = (select top 1 row_id from tbl_app_list_elm where elm_ref = 'DISPATCHED');                        
 declare @nCancelledStatusRowId int = (select top 1 row_id from tbl_app_list_elm where elm_ref = 'CANCELLED');                        
 declare @nBookingProcessRowId int = (                        
   select b.row_id                        
   from tbl_app_list_elm b, tbl_app_list a                        
   where b.list_elm2app_list = a.row_id                        
   and   a.list_ref = 'LR_BUSINESS_PROCESS'                        
   and   b.elm_ref = 'BOOKING_BP'                        
  );                           
 declare @nSiteToSiteRowId int = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='SITE-TO-SITE');                      
 declare @nSiteToWarehouseRowId int = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='SITE-TO-WAREHOUSE');                      
                      
                         
 declare @dChallanAmount float = null, @IsChallanPrepared bit = 0, @IsGdmPrepared bit = 0;                        
                         
 declare @IsWalkinConsignor bit = 0, @IsWalkinConsignee bit = 0, @sWalkinConsignor varchar(100) = null, @sWalkinConsignee varchar(100) = null;                        
 declare @sWalkinConsignorPincode varchar(6) = '', @sWalkinConsigneePincode varchar(6) = '';                        
                        
 set @nEntityRowId = isNull(@nEntityRowId, 0);                        
 set @sEntityId = isNull(@sEntityId, '');                        
                         
 /* Check values of both parameters before continue */                        
 if (@nEntityRowId < 1) and (len(@sEntityId) < 4) goto Normal_Or_Error_Exit;                         
 if (@nEntityRowId < 1) and (len(@sEntityId) > 4) select @nEntityRowId = row_id from tbl_indent_head where lr_id = @sEntityId and lr_frm2branch = @nLoginBranchRowId;                        
                         
 /* Either header row id sent by caller or got it proper from LR id, then control will fall down to normal execution */                        
   if @nEntityRowId < 1 goto Normal_Or_Error_Exit;                       
                         
  if (@nLoginBusAccRowId is null)                        
   select top 1 @nLoginBusAccRowId = row_id from tbl_bus_acc order by row_id;                        
                        
 /* Get GC editable parameter values (ChallanAmount, IsChallanPrepared, IsGdmPrepared, IsSuperUser) */                        
 select @dChallanAmount = sum(c.total_amount)                        
 from tbl_indent_head a, tbl_lr_charges b, tbl_challen_head c                        
 where b.lr_chrg_item2lr_head = a.row_id                        
 and   isnull(b.lr_chrg_challan2challen,0) = c.row_id                        
 and   a.row_id = @nEntityRowId;                        
                        
 set @dChallanAmount = isNull(@dChallanAmount, -1);                         
                        
 select @IsChallanPrepared = case                         
  when (@dChallanAmount < 0) then 0                        
  else 1                        
 end;                         
                        
                    
                      
Fetch_LR_Entry:                        
                        
 set @nLrPrintedCount = (                        
  select max(a.no_of_print)                        
  from tbl_print_status a, tbl_indent_head b                        
  where a._f_row_id = b.row_id                        
  and   b.row_id = @nEntityRowId                        
  and   a._f_obj_id = 20                        
 );                         
                        
 select top 1 @lIsDoublePrintPrevented = (select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'PREVENTDOUBLEPRINT');                        
 if (@lIsDoublePrintPrevented > 0) and (@nLrPrintedCount > 0)                         
  set @lIsLrEntryPrintable = 0                        
 else                          
  set @lIsLrEntryPrintable = 1;                           
                        
 select top 1 @sWalkinConsignor = walkinconsignor, @sWalkinConsignorPincode = consignor_pincode,                        
  @sWalkinConsignee = walkinconsignee, @sWalkinConsigneePincode = consignee_pincode                        
 from tbl_walkin_party                        
 where walkinparty2lr_head = @nEntityRowId;                        
                        
 if @@ROWCOUNT > 0 begin                        
  if len(ltrim(rtrim(@sWalkinConsignor))) > 0 set @IsWalkinConsignor = 1;                        
  if len(ltrim(rtrim(@sWalkinConsignee))) > 0 set @IsWalkinConsignee = 1;                        
 end;                        
                        
 /* Get LR header */                        
 select -1 as row_id, --a.lr_id                   
 case when isnull(a.is_autoindent,0)=1 then dateadd(MINUTE,-330,getdate()) else getdate() end as creation_dt,                   
 @lIsLrEntryEditable as IsLrEntryEditable, @lIsLrEntryPrintable as IsLrEntryPrintable,                        
  @IsChallanPrepared as IsChallanPrepared, @IsGdmPrepared as IsGdmPrepared,                        
  cast(2 as tinyint) as ContractExecuteStage,                  
   --a.quatation_no,                   
   isnull(cntr.contract_id,a.quatation_no)  quatation_no,                      
   --'CNT000000317'  quatation_no,                      
  a.createdDate, a.grand_total, a.cust_lr_id, a.invoice_value, a.invoice_no,                         
  a.lr_total_qty, a.lr_total_weight, a.remarks,                         
  a.reference_no, a.challan_date,                      
    --a.lr_franchise2bus_cust as FranchiseAgent_Code,                        
    -- (select cust_name from tbl_bus_cust where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,                        
  --a.is_cod, a.cod_amount        
        
   case when isnull(a.is_autoindent,0)=1 then dateadd(MINUTE,-330,a.reporting_date) else a.reporting_date end reporting_date         
  , cast(isnull(a.cc_attach,0) as bit) as cc_attach, a.is_pod_created        
  , a.isviewedinloadingsheet,-- a.ser_tax,                         
  a.pvtremarks, a.specail_instruction, a.innerqty, null as airdet, cast(isnull(a.self,0) as bit) as self,                        
  a.lr_head2challan as ChallanId_Code,                        
   (select challen_id from tbl_challen_head where row_id = a.lr_head2challan) as ChallanId_Text,                        
  a.createdBy as UserCreated_Code,                         
   (select login_id from tbl_user where row_id = a.createdBy) as UserCreated_Text,                        
  a.lr_coll_typ2coll_typ as CollectionType_Code,                         
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_typ2coll_typ) as CollectionType_Text,                        
  a.lr_cor2bc_cust as Consignor_Code,                         
   (select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as Consignor_Text,                        
  @IsWalkinConsignor as IsWalkinConsignor, @sWalkinConsignor as WalkinConsignor, @sWalkinConsignorPincode as WalkinConsignorPincode,                        
  @IsWalkinConsignee as IsWalkinConsignee, @sWalkinConsignee as WalkinConsignee, @sWalkinConsigneePincode as WalkinConsigneePincode,                          
  a.lr_con2bc_cust as Consignee_Code,                        
   (select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as Consignee_Text,                        
  a.lr_billingparty2bc_cust as BillingParty_Code,                        
   (select cust_name from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,                        
   (select billing_party_gst_no from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as ConsignorGstNo,
   a.ConsignorMobileNo,
   (select billing_party_gst_no from tbl_bus_cust where row_id = a.lr_con2bc_cust) as ConsigneeGstNo, 
   a.ConsigneeMobileNo,
   (select billing_party_gst_no from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                           
  a.lr_frm2branch as FromBranch_Code,                        
   (select branch_name from tbl_branch where row_id = a.lr_frm2branch) as FromBranch_Text,                        
  (                        
   select address.address2state                        
   from tbl_branch branch, tbl_address address                        
   where branch.row_id = a.lr_frm2branch                        
   and   branch.br_primary_add2address = address.row_id                        
  ) as FromBranchStateRowId,                         
  a.lr_to2branch as ToBranch_Code,                        
   (select branch_name from tbl_branch where row_id = a.lr_to2branch) as ToBranch_Text,                        
  (                        
   select address.address2state                        
   from tbl_branch branch, tbl_address address                        
   where branch.row_id = a.lr_to2branch                        
   and   branch.br_primary_add2address = address.row_id                        
  ) as ToBranchStateRowId,                            
  a.lr_del_area2area as DeliveryArea_Code,                        
   (select name from tbl_area where row_id = a.lr_del_area2area) as DeliveryArea_Text,                        
  a.lr_colled_at2area as CollectionArea_Code,                        
   (select name from tbl_area where row_id = a.lr_colled_at2area)  as CollectionArea_Text,                        
  a.lr_created_at2branch as CreatedByBranch_Code,                        
   (select name from tbl_area where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,                        
  --a.lr_chrg2chrg_tmpl as ChargeTmpl_Code,                        
  -- (select tml_id from tbl_chrg_tmpl_def where row_id = a.lr_created_at2branch) as ChargeTmpl_text,                        
  --a.lr_taxed2tax_tmpl as TaxTmpl_Code,                        
  -- (select tml_id from tbl_taxes_tmpl_def where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,                        
  a.lr_vehicle_type2app_elm as VehicleType_Code,                        
   (select type_id from tbl_vehicle_type where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,                        
  a.lr_del_typ2app_elm as DeliveryType_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_del_typ2app_elm) as DeliveryType_Text,                       
  a.lr_ops_status2app_elm as OperationalStatus_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_ops_status2app_elm) as OperationalStatus_Text,                  
 -- ( select top 1 row_id from TBL_APP_LIST_ELM where  elm_ref = 'BOOKING' ) as OperationalStatus_Code,                  
 --(select  top 1 name from TBL_APP_LIST_ELM where  elm_ref = 'BOOKING')  as OperationalStatus_Text,                  
                  
  a.lr_type2app_elm as LrType_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_type2app_elm) as LrType_Text,                         
  a.lr_current_br2site as CurrentBranch_Code,                        
   (select branch_name from tbl_branch where row_id = a.lr_current_br2site) as CurrentBranch_Text,                        
  a.lr_payment_type2app_elm as PaymentType_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_payment_type2app_elm) as PaymentType_Text,                        
  a.lr_created_for2account as CreatedForAccount_Code,                        
   (select name from tbl_bus_acc where row_id = a.lr_created_for2account) as CreatedForAccount_Text,                         
  a.lr_route2route_master as Route_Code,                        
   (select route_name from tbl_route_master where row_id = a.lr_route2route_master) as Route_Text,                        
  a.lr_billing_status2app_elm as BillingStatus_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_billing_status2app_elm) as BillingStatus_Text,                        
  a.lr_created2bus_dept as CreatedForBusDept_Code,                        
   (select name from tbl_bus_dept where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,                        
  --a.lr_coll_status2app_elm as CollectionStatus_Code,                        
  -- dbo.jwf_fn_getAppListElm_Name(a.lr_coll_status2app_elm) as CollectionStatus_Text,                        
  a.lr_coll_addr2adderss as CollectionAddress_Code,                        
   --(select totaladdress from avw_address where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text,
      (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_coll_addr2adderss) AS CollectionAddress_Text,
   
  a.lr_del_addr2address as DeliveryAddress_Code,                        
   --(select totaladdress from avw_address where row_id = a.lr_del_addr2address ) as DeliveryAddress_Text,
   (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_del_addr2address) AS DeliveryAddress_Text,
   
  a.lr_state2app_elm as LrState_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_state2app_elm) as LrState_Text,                        
  a.billing_station2branch as BillingStationBranch_Code,                        
   (select branch_name from tbl_branch where row_id = a.billing_station2branch) as BillingStationBranch_Text,                        
  a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,                        
  --a.insurance_by2app_elm as InsuranceBy_Code,                        
  -- dbo.jwf_fn_getAppListElm_Name(a.insurance_by2app_elm) as InsuranceBy_Text,                        
  --a.insured_by2app_elm as InsuranceCompany_Code,                        
  -- dbo.jwf_fn_getAppListElm_Name(a.insured_by2app_elm) as InsuranceCompany_Text,                        
  a.lr_cntct2contact as Contact_Code,                        
   (select salutation + ' ' + fname + ' ' + lname from tbl_contact where row_id = a.lr_cntct2contact) as Contact_Text,                        
  a.lr_vehicle2vehicle as VehicleNo_Code,                        
   (select rto_no from tbl_vehicle_master where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,                        
  a.lr_payable2app_elm as PayableBy_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_payable2app_elm) as PayableBy_Text,                        
  --a.lr_gdn2branch as GowdownBranch_Code,                        
  -- (select branch_name from tbl_branch where row_id = a.lr_gdn2branch) as GowdownBranch_Text,                        
  a.lr_cc_type2app_elm as CCType_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_cc_type2app_elm) as CCType_Text,                        
  a.lr_tocity as ToCity_Code,       
   (select city_name from tbl_city where row_id = a.lr_tocity) as ToCity_Text,                        
  --a.lr_reciptmode2app_elm as ReceiptMode_Code,                        
  -- dbo.jwf_fn_getAppListElm_Name(a.lr_reciptmode2app_elm) as ReceiptMode_Text,                        
  a.lr_transmode2app_elm as TransportMode_Code,                        
   dbo.jwf_fn_getAppListElm_Name(a.lr_transmode2app_elm) as TransportMode_Text,                        
  cast(a.specail_instruction as int) as ModificationReason_Code,                         
   (                        
    select y.reason                        
    from tbl_reason_details x, tbl_reason_master y, tbl_document_types z                        
    where x.reason_det2reasonhead = y.row_id                        
    and   x.reason_det2doctype = z.row_id                        
    and   x.row_id = cast(a.specail_instruction as int)                         
    and   upper(z.doc_type) = 'LR'                        
   ) as ModificationReason_Text,                        
  a.lr_delat_addres--,                      
    ,a.driver_name,a.driver_contact,a.distance,a.eway_bill_no,a.franchise_ref_no     
--a.from_warehouse2branch as FromWarehouse_Code,                        
--   (select branch_name from tbl_branch where row_id = a.from_warehouse2branch) as FromWarehouse_Text                      
--   , a.to_warehouse2branch as ToWarehouse_Code                        
--   ,(select branch_name from tbl_branch where row_id = a.to_warehouse2branch) as ToWarehouse_Text                      
                           
--   , a.to_site_id                       
                       
--   , a.from_site_id                       
                  
 ,a.movement_type2App_elm as MovementType_Code,                         
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                      
                         
   --,a.invoice_date                      
    , (select top 1 ad.area_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromPin_Code,                        
   (select top 1 ad.pincode from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromPin_Text                       
   , (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromCity_Code,                        
   (select top 1 ad.city_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromCity_Text                       
    , (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromDistrict_Code,                        
   (select top 1 ad.district_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromDistrict_Text                      
   , (select top 1 ad.state_row_id from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromState_Code,                        
   (select top 1 ad.state_name from vwcp_area_address ad where ad.area_row_id=lr_colled_at2area) as FromState_Text                      
     ,a.from_address                       
                      
  , (select top 1 ad.area_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToPin_Code,                        
   (select top 1 ad.pincode from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToPin_Text                       
                         
    , (select top 1 ad.city_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToDistrict_Code,                        
   (select top 1 ad.district_name from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToDistrict_Text                      
   , (select top 1 ad.state_row_id from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToState_Code,                        
   (select top 1 ad.state_name from vwcp_area_address ad where ad.area_row_id=lr_del_area2area) as ToState_Text                      
     ,a.to_address     ,a.pod_station as pod_station_Code, (select branch_name from tbl_branch where row_id = a.pod_station) as pod_station_Text                       
  --,a.distance                      
 ,isnull(a.is_local_collection,0) as is_local_collection                      
 --,isnull(a.is_local_delivery,0) as is_local_delivery                      
 --,a.stnreceivedate                      
 --,case when a.stnreceivedate is null then 0 else 1 end as IsStnReceived                      
 --, a.foc_ref2lr_head as FocRefId_Code                        
  -- ,(select top 1 lr.lr_id from tbl_indent_head lr where lr.row_id=a.foc_ref2lr_head) as FocRefId_Text                       
   -- ,a.contact_info                    
   --  ,a.from_bank2App_elm as FromBank_Code                     
   --,dbo.jwf_fn_getAppListElm_Name(a.from_bank2App_elm) as FromBank_Text                    
   -- ,a.to_bank2App_elm as ToBank_Code             
   --,dbo.jwf_fn_getAppListElm_Name(a.to_bank2App_elm) as ToBank_Text                    
                     
  --  ,a.from_region2region as FromRegion_Code                     
  -- ,(select top 1 regionname from tbl_region where row_id = from_region2region) as FromRegion_Text                    
                    
  --   ,a.to_region2region as ToRegion_Code                     
  -- ,(select top 1 regionname from tbl_region where row_id = to_region2region) as ToRegion_Text                    
                    
  --,a.item_category2category as ItemCategory_Code                    
  --,  (select top 1 c.category_name from TBL_CATEGORY_MASTER c where c.row_id  =a.item_category2category) as ItemCategory_Text         
                    
   ,a.location2location as Location_Code                    
  ,  (select top 1 c.[location] from tbl_location c where c.row_id  =a.location2location) as Location_Text                   
                    
   ,a.business_unit2business_unit as BusinessUnit_Code                    
  ,  (select top 1 c.[business_unit] from tbl_business_unit c where c.row_id  =a.business_unit2business_unit) as BusinessUnit_Text                      
                    
  ,a.row_id as indentid2Indent_Head --IndentId_Code                    
  ,  a.lr_id as IndentNo--_Text                   
   ,a.cargo_ready_date                  
   ,'INDENT' as DataKey                  
                  
    , a.transporter2bus_cust as Transporter_Code,                        
     (select cust_name from tbl_bus_cust where row_id = a.transporter2bus_cust) as Transporter_Text                   
                  
   ,a.tarrif_type2App_elm as TarrifType_Code                     
   ,dbo.jwf_fn_getAppListElm_Name(a.tarrif_type2App_elm) as TarrifType_Text                    
       ,a.tarriftype_trans2app_elm as TarrifTypeTransporter_Code,                         
   dbo.jwf_fn_getAppListElm_Name(a.tarriftype_trans2app_elm) as TarrifTypeTransporter_Text         
                
     ,a.movement_type2App_elm as MovementType_Code,                         
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                   
     ,case when isnull(a.is_autoindent,0)=1 then dateadd(MINUTE,-330,a.expected_collection_date) else a.expected_collection_date end expected_collection_date                   
    , --a.lr_con2bc_cust 
	a.customer2bus_cust as Customer_Code                      
   ,(select cust_name from tbl_bus_cust where row_id = a.customer2bus_cust) as Customer_Text                  
    , a.threepl2bus_cust as ThreePL_Code                    
   ,(select cust_name from tbl_bus_cust where row_id = a.threepl2bus_cust) as ThreePL_Text                  
   ,a.buyer--,a.[route],a.failure_reason,a.planing_failure_reason,a.utilization_failure_reason                  
    ,a.indent_mode2app_list_elm as IndentMode_Code,                         
   dbo.jwf_fn_getAppListElm_Name(a.indent_mode2app_list_elm) as IndentMode_Text                   
    ,isnull(is_express,0) as is_express ,isnull(is_express_transporter,0) as is_express_transporter                  
 ,a.TotalPlanned_CBM   TotalActual_CBM                    
 ,isnull(is_autoindent,0) is_autolr   
 
 from tbl_indent_head a                        
   left outer join tbl_contract_head cntr                     
on cntr.inactive=0 and a.creation_dt  between cntr.start_date and cntr.end_date                               
and cntr.movement_type2app_list_elm = a.movement_type2app_elm and cntr.transport_mode2app_list_elm = a.lr_transmode2app_elm                               
and cntr.customer2bus_cust = a.lr_billingparty2bc_cust and cntr.consignor2bust_cust = a.lr_cor2bc_cust and cntr.consignee2bust_cust = a.lr_con2bc_cust                               
and cntr.vehicle_type2vehicle_type = a.lr_vehicle_type2app_elm and cntr.service_type2app_list_elm = a.lr_type2app_elm                               
and cntr.tariff_type2app_list_elm = a.tarrif_type2App_elm and cntr.billing_type2app_list_elm = a.lr_payment_type2app_elm                              
--and isnull(cntr.[route],'') = isnull(a.[route],'')                    
                   
 where a.row_id = @nEntityRowId                      
 order by a.creation_dt desc;             
                                        
 /* Get LR charges */                        
  WITH FilteredCharges AS (
  select cast((row_number() over(order by b.chrg_tmpl_det2chrg_head asc)) as int) * -1 as row_id, -1 lr_chrg_item2lr_head,                      
   lr.amount as amount, null as paid_dt,                      
   right(c.chrg_code,3) as ChargeCode,                      
   b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,                      
  '268435565' as ChargeBusinessProcess_Code, 'Booking' as ChargeBusinessProcess_Text,                      
   -1 as BusinessProcessOwner_Code, null as BusinessProcessOwner_Text,                      
   null as createdate, null as updatedate                      
 FROM tbl_chrg_tmpl_def a
    INNER JOIN tbl_chrg_tmpl_det b 
        ON b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
    INNER JOIN tbl_chrg_head c 
        ON b.chrg_tmpl_det2chrg_head = c.row_id
    INNER JOIN tbl_bus_acc d 
        ON a.row_id = d.lr_charges2chrg_tmpl
    INNER JOIN TBL_INDENT_HEAD e
        ON e.row_id = @nEntityRowId
    LEFT JOIN tbl_lr_charges lr
        ON lr.lr_chrg_item2lr_head = e.row_id
       AND lr.lr_chrg_hd2chrg_hd = b.chrg_tmpl_det2chrg_head
       AND lr.lr_chrg_bp2app_elm = @nBookingProcessRowId
  where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id  
  and e.row_id = @nEntityRowId
  and   b.chrg_tmpl_det2chrg_head = c.row_id                      
  and   a.row_id = d.lr_charges2chrg_tmpl                      
  and   d.row_id = @nLoginBusAccRowId                      
  and   b.chrg_tmpl_det2chrg_head not in (                      
    select y.lr_chrg_hd2chrg_hd                      
    from tbl_indent_head x, tbl_lr_charges y                      
    where y.lr_chrg_item2lr_head = x.row_id                      
    and   x.row_id = -1                      
    and   y.lr_chrg_bp2app_elm = @nBookingProcessRowId                          
    )  
	and  c.title  not in ('S tax')

	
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
           -- ELSE 99
        END AS SortOrder
    FROM FilteredCharges
)
SELECT * FROM OrderedCharges ORDER BY SortOrder;                       
 /* Get LR item details */                        
 select -1 as row_id, lr_dtls.lr_details2lr_head,                 
  lr_dtls.item_rate,                        
  case when @isAutoIndent=1 then null else lr_dtls.item_qty end item_qty,                        
  case when @isAutoIndent=1 then null else lr_dtls.item_act_wt end item_act_wt,                        
  case when @isAutoIndent=1 then null else lr_dtls.item_charged_wt end item_charged_wt,          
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
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_items2app_elm) as ItemType_Text, item_desc,                        
  lr_dtls.lr_pkg_type2app_elm as PackingType_Code,                        
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_pkg_type2app_elm) as PackingType_Text,                        
  lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,                    
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_gen_units2app_elm) as GeneralUnits_Text,              
          lr_dtls.invoicedate              
   , lr_dtls.partno,case when @isAutoIndent=1 then null else lr_dtls.pieces end pieces, lr_dtls.edi_no,                           
  lr_dtls.createdate, lr_dtls.updatedate                       
  ,source_site_id as SourceSiteId_Code                      
  ,source_site_id as SourceSiteId_Text                      
  , Item2ItemMaster as ItemName_Code                      
  , item.itemname as ItemName_Text                      
  , item.brand_name as Make                      
  ,item.model_no as Model                      
  ,lr_dtls.serial_no                       
  ,item.item2category as ItemCategory                    
  --,lr_dtls.remark                     
  ,lr_dtls.po_no ,lr_dtls.eway_bill_no, lr_dtls.eway_bill_date, lr_dtls.eway_bill_validupto                  
   ,lr_dtls.Planned_CBM Actual_CBM                
 from tbl_indent_details lr_dtls left join  tbl_item_master item on lr_dtls.item2itemmaster=item.row_id                       
 where lr_dtls.lr_details2lr_head = @nEntityRowId;                        
                        
Normal_Or_Error_Exit:                        
                        
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                         
end catch; 