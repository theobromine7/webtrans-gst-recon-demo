if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLrEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getLrEntityGraph;
end

go                
-- lgt_sp_getLrEntityGraph 806052016
CREATE procedure [dbo].[lgt_sp_getLrEntityGraph](                                
 @nEntityRowId int = null                              
)                                
as                                
begin try            
        
     declare @sEntityId varchar(100) = null,                                
 @nLoginBranchRowId int = null,                                
 @nLoginBusAccRowId int = null,                                
 @sLoginUserId varchar(50) = 'RCPL'          
                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                
                                 
 declare @lIsLrEntryEditable bit = 0, @IsSuperUser bit = 0, @lIsLrOpsStatusBooking bit = 0;                                 
 declare @nLrPrintedCount int = 0, @lIsDoublePrintPrevented bit = 0,  @lIsLrEntryPrintable bit = 0;                                 
 declare @nBookingStatusRowId int = (select row_id from tbl_app_list_elm with(nolock) where elm_ref = 'BOOKING');                                
 declare @nBookingProcessRowId int = (                                
   select b.row_id                                
   from tbl_app_list_elm b with(nolock), tbl_app_list a  with(nolock)                               
   where b.list_elm2app_list = a.row_id                                
   and   a.list_ref = 'LR_BUSINESS_PROCESS'                                
   and   b.elm_ref = 'BOOKING_BP'                                
  );                                   
                                 
 declare @dChallanAmount float = null, @IsChallanPrepared bit = 0, @IsGdmPrepared bit = 0;                                
                                 
 declare @IsWalkinConsignor bit = 0, @IsWalkinConsignee bit = 0, @sWalkinConsignor varchar(100) = null, @sWalkinConsignee varchar(100) = null;                                
 declare @sWalkinConsignorPincode varchar(6) = '', @sWalkinConsigneePincode varchar(6) = '';                                
                               
 declare @sPrintUrl varchar(100)='';                              
 select @sPrintUrl= def_value from [dbo].[TBL_APP_CONFIG_VAR] with(nolock) where var_name ='JWF_LR_PRINT_URL'                              
                               
 set @nEntityRowId = isNull(@nEntityRowId, 0);                                
 set @sEntityId = isNull(@sEntityId, '');                                
                                 
 --/* Check values of both parameters before continue */                                
 --if (@nEntityRowId < 1) and (len(@sEntityId) < 4) goto Normal_Or_Error_Exit;                                 
 --if (@nEntityRowId < 1) and (len(@sEntityId) > 4) select @nEntityRowId = row_id from tbl_lr_head where lr_id = @sEntityId;                              
                                 
 --/* Either header row id sent by caller or got it proper from LR id, then control will fall down to normal execution */                                
 --  if @nEntityRowId < 1 goto Normal_Or_Error_Exit;                                
                                 
  if (@nLoginBusAccRowId is null)                                
   select top 1 @nLoginBusAccRowId = row_id from tbl_bus_acc with(nolock) order by row_id;                                
                                
/* Pradeeep 28/02/2018 If GC Entry has cancelled status it is read only any way */                                    
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_ops_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'CANCELLED' , 'DELIVERED' )                            
 ) begin                                    
  set @lIsLrEntryEditable = 0;                                   
 -- goto Fetch_LR_Entry;                
 end
 else begin  set @lIsLrEntryEditable = 1; end
 print '@IsChallanPrepared';
 print @IsChallanPrepared;
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_billing_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'BILL_CLOSED' )                            
 ) begin                                    
  set @IsChallanPrepared = 1;                                   
  goto Fetch_LR_Entry;                
 end; 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                            
 /* Get GC editable parameter values (ChallanAmount, IsChallanPrepared, IsGdmPrepared, IsSuperUser) */                                
 select @dChallanAmount = sum(c.total_amount)                                
 from tbl_lr_head a with(nolock), tbl_lr_charges b with(nolock), tbl_challen_head c  with(nolock)                               
 where b.lr_chrg_item2lr_head = a.row_id                                
 and   isnull(b.lr_chrg_challan2challen,0) = c.row_id                                
 and   a.row_id = @nEntityRowId;                                
                                
 set @dChallanAmount = isNull(@dChallanAmount, -1);                                 
                                
 select @IsChallanPrepared = case                                 
  when (@dChallanAmount < 0) then 0                                
  else 1                                
 end;                                 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                             
 select @IsGdmPrepared = COUNT(*)                                
 from tbl_lr_head a with(nolock) join  tbl_lhs_det c  with(nolock)                               
 on   c.row_id2lr_head = a.row_id                                
 where   a.row_id = @nEntityRowId;                                
                                
 --/* Value of access class must be found and should be 0 - else (a) found with 1 and (b) not found = means not super user */                                
 --select @IsSuperUser = (                                
 -- select cast(b.def_value as int)                                
 -- from tbl_app_config_var a with(nolock), tbl_config_var_access_cls b with(nolock), tbl_access_class c  with(nolock)                               
 -- where b.shared_var2app_cfg_var = a.row_id                                
 -- and   b.shared2access_cls = c.row_id                                
 -- and   c.row_id = (select user2access_cls from tbl_user where upper(login_id) = upper(@sLoginUserId))                                
 -- and   upper(a.var_name) = 'LOCK_EDIT_AFTER_PRINT'                                
 -- );                                 
 --set @IsSuperUser = isNull(@IsSuperUser, 1);                                   
                                 
 --select @IsSuperUser = case                                
 -- when @IsSuperUser = 0 then 1                                
 -- when @IsSuperUser = 1 then 0                                
 --end;                                  
       print 'challan amount  ' + cast(@dChallanAmount as varchar)                          
 /* Codition 01 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 if (@dChallanAmount > 0) goto Fetch_LR_Entry;                                 
                                 
 /* Codition 02 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 --select @lIsLrEntryEditable = (                                
 -- select                                 
 --  case                                 
 --   when @dChallanAmount > 0 then 0                                
 --   when @dChallanAmount <= 0 then 1                                
 --  end                                
 --);                                  
 --if (@lIsLrEntryEditable < 1) 
 goto Fetch_LR_Entry;                                
                                 
                           
                                
 /* Codition 04 - Decision reached eiather of Gdm and challan prepared and not super user LR not editable */                                
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser < 1) begin                                
 -- set @lIsLrEntryEditable = 0;                                
 -- goto Fetch_LR_Entry;                                
 --end;                                
   /* Codition 03 - Decision reached as Gdm and challan both not prepared LR editable (for any user) */                                
 --if ( (@IsGdmPrepared < 1) and (@IsChallanPrepared < 1) ) begin                                
 --if ((@IsChallanPrepared < 1) ) begin                                
 -- set @lIsLrEntryEditable = 1;                                
 -- goto Fetch_LR_Entry;                                
 --end;               
                               
 /* Codition 05 - Decision reached eiather of Gdm and challan prepared and super user LR editable */              
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser > 0) set @lIsLrEntryEditable = 1;                                  
                                  
Fetch_LR_Entry:                                
                                
 set @nLrPrintedCount = (                    
  select max(a.no_of_print)                                
  from tbl_print_status a with(nolock), tbl_lr_head b   with(nolock)                              
  where a._f_row_id = b.row_id                                
  and   b.row_id = @nEntityRowId                                
  and   a._f_obj_id = 20                                
 );                                 
                                
 select @lIsDoublePrintPrevented = (select cast(def_value as bit) from tbl_app_config_var with(nolock) where upper(var_name) = 'PREVENTDOUBLEPRINT');                                
 if (@lIsDoublePrintPrevented > 0) and (@nLrPrintedCount > 0)                                 
  set @lIsLrEntryPrintable = 0                                
 else                                  
  set @lIsLrEntryPrintable = 1;                                   
                                
 select @sWalkinConsignor = walkinconsignor, @sWalkinConsignorPincode = consignor_pincode,                                
  @sWalkinConsignee = walkinconsignee, @sWalkinConsigneePincode = consignee_pincode                                
 from tbl_walkin_party  with(nolock)                               
 where walkinparty2lr_head = @nEntityRowId;                                
                                
 if @@ROWCOUNT > 0 begin                               
  if len(ltrim(rtrim(@sWalkinConsignor))) > 0 set @IsWalkinConsignor = 1;                                
  if len(ltrim(rtrim(@sWalkinConsignee))) > 0 set @IsWalkinConsignee = 1;                                
 end;                                
                               
 --set @lIsLrEntryEditable = 1;                                  
                               
if exists ( select 1    from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                             
   where a.lr_billing_status2app_elm = b.row_id                              
   and   a.row_id = @nEntityRowId                              
   and   b.elm_ref in( 'READY_FOR_BILLING' ,'APPROVED')                             
 )                        
  begin                              
  set @lIsLrEntryEditable = 0;                                    
 end;                         
                          
 /* Get LR header */                                
 select a.row_id,a.consignor_gst_no,a.consignee_gst_no,a.iscnManual ,a.lr_id,a.reference_no, a.creation_dt,a.lr_head2fleet_lhs_head,a.entry_date,a.franchise_ref_no,
 1 as IsLrEntryEditable, --@lIsLrEntryEditable
 @lIsLrEntryPrintable as IsLrEntryPrintable,                                
 1 as IsChallanPrepared, -- @IsChallanPrepared
  @IsGdmPrepared as IsGdmPrepared, 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT&param=LR_NO-'+a.lr_id) as  LrPrintUrl,  --+'&user=rcpl' 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT_Export&param=LR_NO-'+a.lr_id) as LrExportPrintUrl,
 -- ('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=NEBARCODE_STIKER_PRINT&param=lr_id-'+a.lr_id) as LrLabelPrintUrl,
  cast(2 as tinyint) as ContractExecuteStage, a.quatation_no,                                
  a.createdDate, a.grand_total, a.lr_stationary_id, a.cust_lr_id, a.invoice_value, a.invoice_no,a.updatedate,                                
  a.lr_total_qty, a.lr_total_weight, a.esugamno, a.remarks, a.foc,a.ConsigneeMobileNo,a.gender,a.firstName,a.lastName,a.mobileNo,
  a.emailAddr,a.fromAddr,a.fromlandmark,a.toAddr,a.tolandmark,a.tomobile_no,a.declaration,a.packingSlip,a.gst_amt,
  a.booking_category,a.receiver_name,a.EwayBill_Response,a.IsFreightUpToBranch,a.IsLTTL,a.IsPrintWtoutChrg,a.App_Booking,
  a.ReturnGCRowId,a.local_tempo_no,a.TempoCellNo,a.chequeNo,a.PolicyNo,
  a.cheque_dt,a.TransactionID,a.TDSPercentage,a.OtherChargeDesc,a.PolicyValidupToDate,
  a.reference_no, a.challan_no, a.challan_date,a.consignor_name,a.consignee_name,a.Directory,a.ConsignorMobileNo,                               
    a.lr_franchise2bus_cust as FranchiseAgent_Code,a.billing_party_gst_no  ,                           
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,                                
  a.is_cod, a.cod_amount, a.reporting_date, cast(isnull(a.cc_attach,0) as bit) as cc_attach, a.is_pod_created, a.isviewedinloadingsheet, a.ser_tax,                                 
  a.pvtremarks, a.specail_instruction, a.innerqty, null as airdet, cast(isnull(a.self,0) as bit) as self,a.is_freegc,is_reverse_gc,is_ewayno_exempted,eway_bill_no,  
  a.lr_freightupto2branch as FreightUpToBranch_Code,
  (select top 1 branch_name from TBL_BRANCH with (nolock) where row_id = a.lr_freightupto2branch) as FreightUpToBranch_Text,
  a.lr_head2challan as ChallanId_Code,                                
   (select top 1 challen_id from tbl_challen_head with(nolock) where row_id = a.lr_head2challan) as ChallanId_Text,
   a.lr_bank2ledger as BankName_Code,
   (Select top 1 sub_name from TBL_LEDGERS with (nolock) where row_id = a.lr_bank2ledger) as BankName_Text,
  a.lr_create2user as UserCreated_Code,                                 
   (select top 1 login_id from tbl_user with(nolock) where row_id = a.lr_create2user) as UserCreated_Text,                                
  a.lr_coll_typ2coll_typ as CollectionType_Code,                                 
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_typ2coll_typ) as CollectionType_Text,                                
  a.lr_cor2bc_cust as Consignor_Code,                                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as Consignor_Text,                                
  @IsWalkinConsignor as IsWalkinConsignor, @sWalkinConsignor as WalkinConsignor, @sWalkinConsignorPincode as WalkinConsignorPincode,                                
  @IsWalkinConsignee as IsWalkinConsignee, @sWalkinConsignee as WalkinConsignee, @sWalkinConsigneePincode as WalkinConsigneePincode,                                  
  a.lr_con2bc_cust as Consignee_Code,                                
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as Consignee_Text,                                
  a.lr_billingparty2bc_cust as BillingParty_Code,                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,                                
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as ConsignorGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as ConsigneeGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                                   
  a.lr_frm2branch as FromBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_frm2branch) as FromBranch_Text,                                
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch, tbl_address address                                
   where branch.row_id = a.lr_frm2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as FromBranchStateRowId,                                 
  a.lr_to2branch as ToBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_to2branch) as ToBranch_Text,                          
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch with(nolock), tbl_address address  with(nolock)                               
   where branch.row_id = a.lr_to2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as ToBranchStateRowId,                                    
  a.lr_del_area2area as DeliveryArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_del_area2area) as DeliveryArea_Text,                                
  a.lr_colled_at2area as CollectionArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_colled_at2area)  as CollectionArea_Text,                                
  a.lr_created_at2branch as CreatedByBranch_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,                                
  a.lr_chrg2chrg_tmpl as ChargeTmpl_Code,                                
  (select top 1 tml_id from tbl_chrg_tmpl_def with(nolock) where row_id = a.lr_created_at2branch) as ChargeTmpl_text,
  a.lr_risk_type2app_elm as RiskType_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.lr_risk_type2app_elm) as RiskType_Text,
  a.GSTNoStatus2app_elm as GSTNoStatus_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.GSTNoStatus2app_elm) as GSTNoStatus_Text,
  a.lr_city2city as City_Code,
  (Select top 1 city_name from tbl_city with (nolock) where row_id = a.lr_city2city) as City_Text,
  a.lr_taxed2tax_tmpl as TaxTmpl_Code,                                
   (select top 1 tml_id from tbl_taxes_tmpl_def with(nolock) where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,                                
  a.lr_vehicle_type2app_elm as VehicleType_Code,                                
   (select top 1 type_id from tbl_vehicle_type  with(nolock) where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,            a.lr_del_typ2app_elm as DeliveryType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_del_typ2app_elm) as DeliveryType_Text,                                
  a.lr_ops_status2app_elm as OperationalStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_ops_status2app_elm) as OperationalStatus_Text,                                
  a.lr_type2app_elm as LrType_Code,                             
   dbo.jwf_fn_getAppListElm_Name(a.lr_type2app_elm) as LrType_Text,                                 
  a.lr_current_br2site as CurrentBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_current_br2site) as CurrentBranch_Text,                                
  a.lr_payment_type2app_elm as PaymentType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payment_type2app_elm) as PaymentType_Text, 
   a.lr_payment_mode2app_elm as ModeOfPayment_Code,
   (select top 1 name from TBL_APP_LIST_ELM with(nolock) where row_id = a.lr_payment_mode2app_elm) as ModeOfPayment_Text,
  a.lr_created_for2account as CreatedForAccount_Code,                                
   (select top 1 name from tbl_bus_acc  with(nolock) where row_id = a.lr_created_for2account) as CreatedForAccount_Text,                                 
  a.lr_route2route_master as Route_Code,                                
   (select top 1 route_name from tbl_route_master with(nolock) where row_id = a.lr_route2route_master) as Route_Text,                                
  a.lr_billing_status2app_elm as BillingStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_billing_status2app_elm) as BillingStatus_Text,                                
  a.lr_created2bus_dept as CreatedForBusDept_Code,                                
   (select top 1 name from tbl_bus_dept with(nolock) where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,                                
  a.lr_coll_status2app_elm as CollectionStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_status2app_elm) as CollectionStatus_Text,                                
  a.lr_coll_addr2adderss as CollectionAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text, 
      (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_coll_addr2adderss) AS CollectionAddress_Text,
  a.lr_del_addr2address as DeliveryAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_del_addr2address ) as DeliveryAddress_Text,    
   (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_del_addr2address) AS DeliveryAddress_Text,
  a.lr_state2app_elm as LrState_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_state2app_elm) as LrState_Text,                                
  a.billing_station2branch as BillingStationBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.billing_station2branch) as BillingStationBranch_Text,                                
  a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,            
  a.insurance_by2app_elm as InsuranceBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insurance_by2app_elm) as InsuranceBy_Text,                                
  a.insured_by2app_elm as InsuranceCompany_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insured_by2app_elm) as InsuranceCompany_Text,                                
  a.lr_cntct2contact as Contact_Code,                                
   (select top 1 salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id = a.lr_cntct2contact) as Contact_Text,                                
  a.lr_vehicle2vehicle as VehicleNo_Code, parking_id,                                  
   (select top 1 rto_no from tbl_vehicle_master with(nolock) where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,                                
  a.lr_payable2app_elm as PayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payable2app_elm) as PayableBy_Text,              
  a.lr_gdn2branch as GowdownBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_gdn2branch) as GowdownBranch_Text,                                
  a.lr_cc_type2app_elm as CCType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_cc_type2app_elm) as CCType_Text,                                
  a.lr_tocity as ToCity_Code,                                
   (select top 1 city_name from tbl_city with(nolock) where row_id = a.lr_tocity) as ToCity_Text,                             
  a.lr_reciptmode2app_elm as ReceiptMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_reciptmode2app_elm) as ReceiptMode_Text,                                
  a.lr_transmode2app_elm as TransportMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_transmode2app_elm) as TransportMode_Text,                                
  cast(a.specail_instruction as int) as ModificationReason_Code,                                 
   (                                
    select y.reason                                
    from tbl_reason_details x with(nolock), tbl_reason_master y with(nolock), tbl_document_types z  with(nolock)                               
    where x.reason_det2reasonhead = y.row_id                                
    and   x.reason_det2doctype = z.row_id                                
    and   x.row_id = cast(a.specail_instruction as int)                                 
    and   upper(z.doc_type) = 'LR'                                
   ) as ModificationReason_Text,                                
  a.lr_delat_addres                                
  , a.shipment_number                                
  --, a.parent2lr_head as ParentId_Code                              
  --,'' as ParentId_Text                              
                              
  , a.indentid2Indent_Head --as IndentId_Code                              
  ,iex.Indent_id as IndentNo--_Text                               
     ,a.pod_station as pod_station_Code, (select top 1 branch_name from tbl_branch where row_id = a.pod_station) as pod_station_Text
   ,a.location2location as Location_Code                                
  ,  (select top 1 c.[location] from tbl_location c with(nolock) where c.row_id  =a.location2location) as Location_Text                               
                                
   ,a.business_unit2business_unit as BusinessUnit_Code                                
  ,  (select top 1 c.[business_unit] from tbl_business_unit c with(nolock) where c.row_id  =a.business_unit2business_unit) as BusinessUnit_Text                                  
  ,a.cargo_ready_date                              
  , a.transporter2bus_cust as Transporter_Code,                                    
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.transporter2bus_cust) as Transporter_Text                               
                              
   ,a.tarrif_type2App_elm as TarrifType_Code                                 
   ,dbo.jwf_fn_getAppListElm_Name(a.tarrif_type2App_elm) as TarrifType_Text                                
                              
     ,a.movement_type2App_elm as MovementType_Code,                                     
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                               
   ,a.expected_collection_date                                
    , a.customer2bus_cust as Customer_Code                                  
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.customer2bus_cust) as Customer_Text                              
    , a.threepl2bus_cust as ThreePL_Code                                
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.threepl2bus_cust) as ThreePL_Text                              
  , a.[route], a.distance                              
  ,(@sPrintUrl+'/LRPrint/FrmLrStationary.aspx?ID='+ a.lr_id + '&user='+@sLoginUserId) as PrintUrl                              
    ,isnull(is_express,0) as is_express ,isnull(is_express_transporter,0) as is_express_transporter                          
 ,(select  (fname +' '+ mname + ' ' + Lname)  from tbl_contact with(nolock)  where row_id = a.buyer2contact) as Buyer_Text                              
  , a.buyer2contact as Buyer_Code                                
  ,a.revised_schedule_date                            
  ,a.other_charge_remark                      
  ,a.TotalActual_CBM                        
  ,isnull(a.is_autolr,0) is_autolr                   
  ,case when iex.lhs_dt_arrived_at_origin='1900-01-01 00:00:00.000' then null else iex.lhs_dt_arrived_at_origin end as  ActualCollectionDate                
  ,iex.lar_UnloadDtAtDest ActualDeliveryDate,
  a.driver_name,
  a.driver_contact,
  a.createdBy,a.updatedBy,iex.Indent_id,
  a.inward_id2inward_head
                  
 from tbl_lr_head a  with(nolock) left outer join TBL_INDENT_HEAD_EXT iex with(nolock)                
 on iex.Lr_row_id=a.row_id                           
 where a.row_id = @nEntityRowId ;                                 
                                
 /* Get LR charges */                                                          
 WITH FilteredCharges AS (

    -- ?? ACTUAL LR CHARGES (latest edited only)
    SELECT
        row_id,
        lr_chrg_item2lr_head,
        amount,
        paid_dt,
        ChargeCode,
        ChargeHead_Code,
        ChargeHead_Text,
        ChargeBusinessProcess_Code,
        ChargeBusinessProcess_Text,
        BusinessProcessOwner_Code,
        BusinessProcessOwner_Text,
        createdate,
        updatedate
    FROM (
        SELECT                                 
            lr_charges.row_id, 
            lr_charges.lr_chrg_item2lr_head,                                
            lr_charges.amount, 
            lr_charges.paid_dt,                                

            RIGHT(ch.chrg_code,3) AS ChargeCode,                                    
            lr_charges.lr_chrg_hd2chrg_hd AS ChargeHead_Code,                                
            ch.title AS ChargeHead_Text,   

            '268435565' AS ChargeBusinessProcess_Code,     
            'Booking'   AS ChargeBusinessProcess_Text,   

            lr_charges.lr_chrg_bp_owner2branch AS BusinessProcessOwner_Code,                                   
            br.branch_name AS BusinessProcessOwner_Text,                                

            lr_charges.createdate,                                
            lr_charges.updatedate,    

            ROW_NUMBER() OVER (
                PARTITION BY lr_charges.lr_chrg_hd2chrg_hd
                ORDER BY lr_charges.updatedate DESC, lr_charges.createdate DESC
            ) AS rn

        FROM tbl_lr_charges lr_charges
        JOIN tbl_chrg_head ch WITH (NOLOCK)
            ON ch.row_id = lr_charges.lr_chrg_hd2chrg_hd
        LEFT JOIN tbl_branch br WITH (NOLOCK)
            ON br.row_id = lr_charges.lr_chrg_bp_owner2branch

        WHERE ch.title NOT IN ('S tax', 'CGST', 'SGST', 'IGST', 'UGST')
          AND lr_charges.lr_chrg_item2lr_head = @nEntityRowId                                
          AND lr_charges.lr_chrg_bp2app_elm = @nBookingProcessRowId    
    ) x
    WHERE rn = 1
  
   
 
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
  where c.title not in ('S tax')
  and	b.chrg_tmpl_det2chrg_tmpl_def = a.row_id                                
  and   b.chrg_tmpl_det2chrg_head = c.row_id                                
  and   a.row_id = d.lr_charges2chrg_tmpl                                
  and d.row_id = @nLoginBusAccRowId
      and not exists (
        select 1 
        from tbl_lr_charges lrc with(nolock)
        join tbl_chrg_head ch with(nolock) on ch.row_id = lrc.lr_chrg_hd2chrg_hd
        where lrc.lr_chrg_item2lr_head = @nEntityRowId
          and lrc.lr_chrg_bp2app_elm = @nBookingProcessRowId
          and (b.chrg_tmpl_det2chrg_head = lrc.lr_chrg_hd2chrg_hd)
  )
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
           -- ELSE 99
        END AS SortOrder
    FROM FilteredCharges
)
SELECT * FROM OrderedCharges ORDER BY SortOrder;                               
                                  
 /* Get LR item details */                                
 select lr_dtls.row_id, lr_dtls.lr_details2lr_head,                                
  lr_dtls.item_rate,                                
  lr_dtls.item_qty,                                
  lr_dtls.item_act_wt,                                
  lr_dtls.item_charged_wt,                                
  lr_dtls.invoice_no,                                
  lr_dtls.invoice_amt,                               
  lr_dtls.job_no,                                
  lr_dtls.hawb_no,                                
  lr_dtls.be_no,                                  
  lr_dtls.distance,                                
  lr_dtls.item_length,                                
  lr_dtls.item_height,                                
  lr_dtls.item_width,                                
  lr_dtls.lr_consgmt_charges,                                
  lr_dtls.cntr_coll_chrg,                                
  lr_dtls.cntr_delv_chrg,                                
  lr_dtls.cntr_godwn_chrg,                                
  lr_dtls.item2itemmaster as Part_Code,                                
  lr_dtls.partno as Part_Text,           
  lr_dtls.partno,                                
  lr_dtls.lr_items2app_elm as ItemType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_items2app_elm) as ItemType_Text, item_desc,                 
  lr_dtls.lr_pkg_type2app_elm as PackingType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_pkg_type2app_elm) as PackingType_Text,                          
  lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_gen_units2app_elm) as GeneralUnits_Text,                                   
  lr_dtls.invoicedate, lr_dtls.pieces, lr_dtls.edi_no,                                   
  lr_dtls.createdate, lr_dtls.updatedate  ,  lr_dtls.po_no ,                              
  lr_dtls.eway_bill_no, lr_dtls.eway_bill_date, lr_dtls.eway_bill_validupto                      
  ,lr_dtls.Actual_CBM                          
 from tbl_lr_details lr_dtls with(nolock)                                
 where lr_dtls.lr_details2lr_head = @nEntityRowId;                                
                                
Normal_Or_Error_Exit:                                
                                
end try                                
begin catch                                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;           
end catch; 