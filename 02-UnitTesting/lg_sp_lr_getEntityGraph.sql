if exists (select 1 from sys.all_objects where lower(name) = lower('lg_sp_lr_getEntityGraph') and type = 'P')
	drop procedure lg_sp_lr_getEntityGraph;	
	
go	

create procedure [dbo].[lg_sp_lr_getEntityGraph] (
	@nEntityRowId int = null    
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	set @nEntityRowId = isNull(@nEntityRowId, 0);    

	if (@nEntityRowId < 1) begin
		set @sCustomErrMsg = 'Got invalid Row Id for data entity, cannot fetch ''LR'' data entity to save to audit log';		
		goto Custom_Error_Exit;
	end;	

	select 
		a.row_id, a.lr_id, a.creation_dt, a.grand_total, a.lr_stationary_id, a.cust_lr_id, a.invoice_value, a.invoice_no, a.lr_total_qty, 
		a.lr_total_weight, a.reference_no, a.edit_enabled, 
		a.lr_create2user as UserCreated_Code, (select login_id from tbl_user where row_id = a.lr_create2user) as UserCreated_Text,  
		a.lr_coll_typ2coll_typ as CollectionType_Code,  (select name from tbl_app_list_elm where row_id = a.lr_coll_typ2coll_typ) as CollectionType_Text,   		
		a.lr_cor2bc_cust as Consignor_Code,	(select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as Consignor_Text,		
		a.lr_con2bc_cust as Consignee_Code, (select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as Consignee_Text,    		
		a.lr_billingparty2bc_cust as BillingParty_Code, (select cust_name from tbl_bus_cust where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,		
		a.lr_to2branch as ToBranch_Code, (select branch_name from tbl_branch where row_id = a.lr_to2branch) as ToBranch_Text,    		
		a.lr_frm2branch as FromBranch_Code,	(select branch_name from tbl_branch where row_id = a.lr_frm2branch) as FromBranch_Text,		
		a.lr_del_area2area as DeliveryArea_Code, (select name from tbl_area where row_id = a.lr_del_area2area) as DeliveryArea_Text,		
		a.lr_colled_at2area as CollectionArea_Code, (select name from tbl_area where row_id = a.lr_colled_at2area)  as CollectionArea_Text,		
		a.lr_created_at2branch as CreatedByBranch_Code,	(select name from tbl_area where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,		
		a.lr_chrg2chrg_tmpl as ChargeTmpl_Code, (select tml_id from tbl_chrg_tmpl_def where row_id = a.lr_created_at2branch) as ChargeTmpl_text,		
		a.lr_taxed2tax_tmpl as TaxTmpl_Code, (select tml_id from tbl_taxes_tmpl_def where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,		
		a.lr_vehicle_type2app_elm as VehicleType_Code, (select type_id from tbl_vehicle_type where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,		
		a.lr_del_typ2app_elm as DeliveryType_Code, (select name from tbl_app_list_elm where row_id = a.lr_del_typ2app_elm) as DeliveryType_Text,
		a.lr_ops_status2app_elm as OperationalStatus_Code, (select name from tbl_app_list_elm where row_id = a.lr_ops_status2app_elm) as OperationalStatus_Text,
  		a.lr_type2app_elm as LrType_Code, (select name from tbl_app_list_elm where row_id = a.lr_type2app_elm) as LrType_Text,
		a.lr_current_br2site as CurrentBranch_Code, (select branch_name from tbl_branch where row_id = a.lr_current_br2site) as CurrentBranch_Text,
		a.lr_payment_type2app_elm as PaymentType_Code, (select name from tbl_app_list_elm where row_id = a.lr_payment_type2app_elm) as PaymentType_Text,		
		a.lr_created_for2account as CreatedForAccount_Code, (select name from tbl_bus_acc where row_id = a.lr_created_for2account) as CreatedForAccount_Text,		
		a.lr_route2route_master as Route_Code, (select route_name from tbl_route_master where row_id = a.lr_route2route_master) as Route_Text,
		a.lr_billing_status2app_elm as BillingStatus_Code, (select name from tbl_app_list_elm where row_id = a.lr_billing_status2app_elm) as BillingStatus_Text,		
		a.lr_created2bus_dept as CreatedForBusDept_Code, (select name from tbl_bus_dept where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,
		a.lr_coll_status2app_elm as CollectionStatus_Code, (select name from tbl_app_list_elm where row_id = a.lr_coll_status2app_elm) as CollectionStatus_Text,
		a.lr_franchise2bus_cust as FranchiseAgent_Code,	(select cust_name from tbl_bus_cust where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,		
		a.lr_coll_addr2adderss as CollectionAddress_Code, (select top 1 totaladdress from avw_address where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text,     
		a.lr_del_addr2address as DeliveryAddress_Code, (select top 1 totaladdress from avw_address where row_id = a.lr_del_addr2address) as DeliveryAddress_Text,		
  		a.lr_state2app_elm as LrState_Code, (select name from tbl_app_list_elm where row_id = a.lr_state2app_elm) as LrState_Text,
		a.billing_station2branch as BillingStationBranch_Code, (select branch_name from tbl_branch where row_id = a.billing_station2branch) as BillingStationBranch_Text,		
		a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code, (select name from tbl_app_list_elm where row_id = a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,		
		a.insurance_by2app_elm as InsuranceBy_Code, (select name from tbl_app_list_elm where row_id = a.insurance_by2app_elm) as InsuranceBy_Text,
		a.lr_cntct2contact as Contact_Code, (select salutation + ' ' + fname + ' ' + lname from tbl_contact where row_id = a.lr_cntct2contact) as Contact_Text,		
		a.lr_vehicle2vehicle as VehicleNo_Code, (select rto_no from tbl_vehicle_master where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,		
		a.lr_payable2app_elm as PayableBy_Code, (select name from tbl_app_list_elm where row_id = a.insurance_by2app_elm) as PayableBy_Text,		
		a.lr_head2challan as ChallanId_Code, (select challen_id from tbl_challen_head where row_id = a.lr_head2challan) as ChallanId_Text,		
		a.lr_gdn2branch as GowdownBranch_Code, (select branch_name from tbl_branch where row_id = a.lr_gdn2branch) as GowdownBranch_Text,    		
  		a.lr_cc_type2app_elm as CCType_Code, (select name from tbl_app_list_elm where row_id = a.lr_cc_type2app_elm) as CCType_Text,
		a.lr_tocity as ToCity_Code, (select city_name from tbl_city where row_id = a.lr_city2city) as ToCity_Text,
		a.lr_reciptmode2app_elm as ReceiptMode_Code, (select name from tbl_app_list_elm where row_id = a.lr_reciptmode2app_elm) as ReceiptMode_Text,
		a.lr_transmode2app_elm as TransportMode_Code, (select name from tbl_app_list_elm where row_id = a.lr_transmode2app_elm) as TransportMode_Text,
		a.airdet, a.quatation_no, a.lr_delat_addres, a.is_freegc, a.eway_bill_no, a.is_reverse_gc, a.is_ewayno_exempted, a.veh_no, a.isac_veh, 
		a.isnonac_veh, a.is_pod_created, a.consignee_walkin, 
		a.receiver_name, a.EwayBill_Response, a.entry_datetime, a.gps_latitude, a.gps_longitude, a.gps_datetime, a.gps_location, 
		a.ser_tax, a.reporting_date, a.self, a.cc_attach, a.challan_date, a.isviewedinloadingsheet,  a.pvtremarks, a.specail_instruction, a.innerqty, 
		a.Directory, a.challan_no, a.foc, a.esugamno, a.is_cod, a.cod_amount, a.entry_date, a.remarks
	from tbl_lr_head a
	where row_id = @nEntityRowId;			
	
	select lr_dtls.row_id, lr_dtls.lr_details2lr_head,    
		lr_dtls.item_rate, lr_dtls.item_per_qtn_wt, lr_dtls.item_qty, lr_dtls.item_act_wt, lr_dtls.item_charged_wt,    
		lr_dtls.invoice_no, lr_dtls.invoice_amt, lr_dtls.distance, lr_dtls.item_length, lr_dtls.item_height, lr_dtls.item_width, 
		lr_dtls.lr_consgmt_charges, lr_dtls.cntr_coll_chrg, lr_dtls.cntr_delv_chrg, lr_dtls.cntr_godwn_chrg, 
		lr_dtls.lr_items2app_elm as ItemType_Code, (select name from tbl_app_list_elm where row_id = lr_dtls.lr_items2app_elm) as ItemType_Text,
		lr_dtls.lr_pkg_type2app_elm as PackingType_Code, (select name from tbl_app_list_elm where row_id = lr_dtls.lr_pkg_type2app_elm) as PackingType_Text,
		lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,	(select name from tbl_app_list_elm where row_id = lr_dtls.lr_gen_units2app_elm) as GeneralUnits_Text,
		lr_dtls.invoicedate, lr_dtls.partno, lr_dtls.pieces, lr_dtls.edi_no, lr_dtls.createdate, lr_dtls.updatedate,lr_dtls.eway_bill_no,  
		lr_dtls.be_no, lr_dtls.job_no, lr_dtls.hawb_no, lr_dtls.item_charged_wt as CurrentChargeWeight, lr_dtls.item_act_wt as CurrentWeight  
	from tbl_lr_details lr_dtls    
	where lr_dtls.lr_details2lr_head = @nEntityRowId;

	select     
		lr_charges.row_id, lr_charges.lr_chrg_item2lr_head, lr_charges.amount, lr_charges.paid_dt,    
		(select right(chrg_code,3) from tbl_chrg_head where row_id = lr_charges.lr_chrg_hd2chrg_hd) as ChargeCode,        
		lr_charges.lr_chrg_hd2chrg_hd as ChargeHead_Code,    
		(select title from tbl_chrg_head where row_id = lr_charges.lr_chrg_hd2chrg_hd) as ChargeHead_Text,        
		lr_charges.lr_chrg_bp2app_elm as ChargeBusinessProcess_Code, (select name from tbl_app_list_elm where row_id = lr_charges.lr_chrg_bp2app_elm) as ChargeBusinessProcess_Text,   
		lr_charges.lr_chrg_bp_owner2branch as BusinessProcessOwner_Code,       
	 	(select branch_name from tbl_branch where row_id = lr_charges.lr_chrg_bp_owner2branch) as BusinessProcessOwner_Text,    
		lr_charges.createdate, lr_charges.updatedate    
	from tbl_lr_charges lr_charges    
	where lr_charges.lr_chrg_item2lr_head = @nEntityRowId;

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

exec lg_sp_lr_getEntityGraph @nEntityRowId = 268441518;
