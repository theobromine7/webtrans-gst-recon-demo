
--       exec lgt_sp_getVendorMasterEntityGraph 1879177068

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getVendorMasterEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getVendorMasterEntityGraph;
end
go


-- lgt_sp_getVendorMasterEntityGraph 268577847
CREATE PROCEDURE lgt_sp_getVendorMasterEntityGraph 
(
    @nEntityRowId INT
)

AS
BEGIN
    select
        b.row_id,
        b.cust_name,
        b.bus_cust_id,
		b.attachmentid,
        b.note,
        b.web_address,
        b.user_def_id,
        b.svc_tax_no,
        b.tan,
        b.pan,
        b.phone_nos,
        b.cell_no,
        b.email_id,
        b.credit_period,
        b.mgmt_mail_id,
        b.credit_amount,
        isnull(b.is_sbp,0) AS is_sbp,
        b.is_automail,
        b.is_sms,
        b.ref_name,
        b.bc2primary_addr as BcPrimaryAddress_Code,
        a1.line1 as BcPrimaryAddress_Text,
        b.bc_billing2address as BillingAddress_Code,
        a2.line1 as BillingAddress_Text,

        b.bc_type2app_elm as BcType_Code,
        al1.name as BcType_Text,
        b.bc_status2app_elm as BcStatus_Code,
        al2.name as BcStatus_Text,                                    
        b.cust_belongs2bus_ac as CustBusAcc_Code,    
        ba.name as CustBusAcc_Text,                                     
        b.stax_app_to2app_elm as STaxApp_Code,
        al3.name as STaxApp_Text,
        b.sbillingparty2bus_cust as SbillingParty_Code,
        b2.cust_name as SbillingParty_Text,                                     
        b.bus_cust_sales_exe2contact as BusCustSales_Code,
        c1.fname as BusCustSales_Text,                                          
        b.bus_cust_insurance_by2app_elm as BusCustInsurance_Code,
        al4.name as BusCustInsurance_Text,                                
        b.cntr_exe2type as CntrExeType_Code,   
		al9.name as CntrExeType_Text,
        b.iscreditallowed,       
        b.cash_on_sale,
        b.is_contract,                                     
        b.bus_cust_ledger2ledgers as BusCustLedger_Code,
        l.sub_name as BusCustLedger_Text,                        
        b.cft,
        b.billing_station2branch as BillingStationBranch_Code,
        tb1.branch_name as BillingStationBranch_Text,             
        b.bill_cycle_days,
        b.bill_st_dt,
        b.cntr_aply_lr_wise,
        b.cntr_aply_lr_itemwise,
        b.is_hamali,                                                              
        b.bc_recoverybranch2branch as BcRecoveryBranch_Code,
        tb2.branch_name as BcRecoveryBranch_Text,                         
        b.ackno_required,
        b.bus_cus_deliveryat2aap_list_elm as BusCustDelivery_Code, 
        al5.name as BusCustDelivery_Text,                                                 
        b.createdate,     
        b.updatedate,
        b.bus_cust_franchiselnk2branch as BusCustFranchiselnk_Code,
        tb3.branch_name as BusCustFranchiselnk_Text,                                   
        b.bus_cust_belongs2branch as BusCustBranch_Code,
        tb4.branch_name as BusCustBranch_Text,                                
        b.is_pdfmail,
        b.is_pdfmailid,
        b.is_oda,
        b.is_logistics,                                                
        b.bus_cust_rout2rout_mst as BusCustRout_Code,
        r.route_description as BusCustRout_Text,                            
        b.is_deduct,
        b.deduct_amt,                                                   
        b.billing_cust2bus_cust as BillingCust_Code,
        b3.cust_name as BillingCust_Text,                                  
        b.cntr_rate_inner_qty,
        b.billing_party_gst_no,
        b.fov as fov,
        b.fuel_chrg_wise,                                                      
        b.bus_cust_utility2app_elm as BusCustUtility_Code,
        al6.name as BusCustUtility_Text,   
		b.isallowallbranch,                                    
        b.bill_report_path,
        b.gst_cust_wise,
		b.is_gst_applicable,
        b.ismodern,
        b.isgeneral,
        b.lock_days,
        b.weight_round,
        b.single_bill,                                      
        b.tds_allow,
        b.tds_percentage,
        b.buss_type2app_list_elm as BusType_Code,
        al7.name as BusType_Text,                                       
        b.bus_cust2region as BusCustRegion_Code,
        tr.regionname as BusCustRegion_Text,               
        b.latitude,
        b.longitude,
        b.contact_person_name,                                       
        b.cat_vendor_code,                                
        b.Cluster2app_list_elm as Cluster_Code,
        al8.name as Cluster_Text,
		b.other_charge_remark,
		b.party_belongsto_customer as PartyBelongsToCustomer_Code,
		SL.cust_name as PartyBelongsToCustomer_Text,
		b.createdBy,
		b.updatedBy,
		b.createdIP,
		b.updatedIP,
		b.bank2app_list_elm as BankName_Code,
		bank.[name] as BankName_Text,
		b.account_no,
		b.ifsc_code,
	    b.tds2tds_mastr as TDS_Code,
		tds.title as TDS_Text

    from

        TBL_BUS_CUST b with (nolock)
    left JOIN tbl_address a1 with (nolock) on a1.row_id = b.bc2primary_addr
    left JOIN tbl_address a2 with (nolock) on a2.row_id = b.bc_billing2address
    left JOIN tbl_app_list_elm al1 with (nolock) on al1.row_id = b.bc_type2app_elm
    left JOIN tbl_app_list_elm al2 with (nolock) on al2.row_id = b.bc_status2app_elm
    left JOIN tbl_bus_acc ba with (nolock) on ba.row_id = b.cust_belongs2bus_ac
    left JOIN tbl_app_list_elm al3 with (nolock) on al3.row_id = b.stax_app_to2app_elm
    left JOIN TBL_BUS_CUST b2 with (nolock) on b2.row_id = b.sbillingparty2bus_cust
    left JOIN tbl_contact c1 with (nolock) on c1.row_id = b.bus_cust_sales_exe2contact
    left JOIN tbl_app_list_elm al4 with (nolock) on al4.row_id = b.bus_cust_insurance_by2app_elm
    left JOIN tbl_ledgers l with (nolock) on l.row_id = b.bus_cust_ledger2ledgers
    left JOIN tbl_branch tb1 with (nolock) on tb1.row_id = b.billing_station2branch
    left JOIN tbl_branch tb2 with (nolock) on tb2.row_id = b.bc_recoverybranch2branch
    left JOIN tbl_app_list_elm al5 with (nolock) on al5.row_id = b.bus_cus_deliveryat2aap_list_elm
    left JOIN tbl_branch tb3 with (nolock) on tb3.row_id = b.bus_cust_franchiselnk2branch
    left JOIN tbl_branch tb4 with (nolock) on tb4.row_id = b.bus_cust_belongs2branch
    --left JOIN tbl_route_master r with (nolock) on r.row_id = b.bus_cust_rout2rout_mst
	left JOIN TBL_ROUTE_MASTER_SUPPLIER r with (nolock) on r.row_id = b.bus_cust_rout2rout_mst
    left JOIN TBL_BUS_CUST b3 with (nolock) on b3.row_id = b.billing_cust2bus_cust
    left JOIN tbl_app_list_elm al6 with (nolock) on al6.row_id = b.bus_cust_utility2app_elm 
    left JOIN tbl_app_list_elm al7 with (nolock) on al7.row_id = b.buss_type2app_list_elm
    left JOIN tbl_region tr with (nolock) on tr.row_id = b.bus_cust2region    
    left JOIN tbl_app_list_elm al8 with (nolock) on al8.row_id = b.Cluster2app_list_elm
    left JOIN tbl_app_list_elm al9 with (nolock) on al9.row_id = b.cntr_exe2type
	left join TBL_BUS_CUST SL with  (nolock) on SL.row_id = b.party_belongsto_customer
    left JOIN tbl_app_list_elm bank with (nolock) on bank.row_id = b.bank2app_list_elm
     left join TBL_TDS_MASTER tds with (nolock) on tds.row_id =b.tds2tds_mastr


    where
        b.row_id = @nEntityRowId;

-----for address details
  select
    ads.row_id as row_id,
	ads.line1,
	ads.line2 ,
	ads.pincode as pincode,
	ads.address2state as AddressStateId_Code,
	st.state_name as AddressStateId_Text,
	ads.address2country as AddressCountryId_Code,
	ct.country_name as AddressCountryId_Text,
	ads.address2area as  AddressAreaId_Code,
	ar.[name] as AddressAreaId_Text,
	ads.address2district as AddressDistrictId_Code,
	ds.district_name as AddressDistrictId_Text,
	--ads.createdate as createdate,
	--ads.updatedate as updatedate,
	ads.active as active,
	ads.address2bus_cust ,
	--added new column--
	ads.address2region as RegionId_Code,
	rg.regionname as RegionId_Text,
    ads.address2city as CityId_Code,
    cty.city_name as CityId_Text

   from
       tbl_address  ads 
     left join TBL_STATE st with (nolock) on ads.address2state = st.row_id
	 left join TBL_COUNTRY ct with (nolock) on ads.address2country =ct.row_id
	 left join TBL_AREA ar with (nolock) on ads.address2area = ar.row_id
	 left join TBL_DISTRICT ds with (nolock) on ads.address2district =ds.row_id
	 left join TBL_BUS_CUST bsct with (nolock) on ads.party2bus_cust =bsct.row_id
	 left join TBL_REGION rg with (nolock) on ads.address2region =rg.row_id
	 left join TBL_CITY cty with (nolock) on ads.address2city =cty.row_id

   where 
        ads.address2bus_cust = @nEntityRowId;

----------------for department
     select 
		dpt.row_id,
		dpt.party2bus_cust,		
		isnull(dpt.dept2bus_dept,'-1') as DeptToBusDeptId_Code,
		 isnull(dct.[name],'')  as DeptToBusDeptId_Text
	 from
	     tbl_bus_cust_dept dpt  with (nolock)
       left join TBL_BUS_CUST bs with (nolock) on dpt.party2bus_cust =bs.row_id
	   left join TBL_BUS_DEPT dct with (nolock) on dpt.dept2bus_dept =dct.row_id 

	 where
	      dpt.party2bus_cust = @nEntityRowId;

		  	---------- Vendor Documents ----------
	select 
	vdc.row_id,
	vdc.documents2party,
	bcst.cust_name as PartyName,
	vdc.doctype2applist as DocType2AppList_Code,
	app.name as DocType2AppList_Text,
	vdc.Doc_No,
	vdc.remark,
	vdc.actual_file_name,
	vdc.attachmentid,
	vdc.img_name,
	vdc.img_extension
	from tbl_vendor_documents vdc
	left join tbl_bus_cust bcst with (nolock) on vdc.documents2party = bcst.row_id
	left join TBL_APP_LIST_ELM app with (nolock) on vdc.doctype2applist = app.row_id
	where vdc.documents2party = @nEntityRowId;


    PRINT('Data fetched')
END





