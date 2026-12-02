
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getPartyMasterEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getPartyMasterEntityGraph;
end
go


-- lgt_sp_getPartyMasterEntityGraph  168490761
CREATE PROCEDURE lgt_sp_getPartyMasterEntityGraph 
(
    @nEntityRowId INT
)

as
BEGIN
    select
        b.row_id,
        b.cust_name,
		b.billing_name,
		b.is_email,
		b.isAllowCcType,
		b.is_logistics,
		b.isallowallbranch,
		b.is_superparty,
		b.IsExemptgst,
		b.attachmentid,
		b.is_whatsapp,
		b.is_sms,
		b.party_code,
		b.account_no,
		b.ifsc_code,
        b.bus_cust_id,
        b.note,
        b.web_address,
        b.user_def_id,
        b.svc_tax_no,
        b.tan,
        b.pan,
        b.is_pod_req,
        b.podnotrequired,

        b.phone_nos,
        b.cell_no,
        b.email_id,
        b.credit_period,
        b.mgmt_mail_id,
        b.credit_amount,
        isnull(b.is_sbp,0) as is_sbp,
        b.is_automail,
        b.is_sms,
        b.ref_name,
        b.bc2primary_addr as BcPrimaryAddress_Code,
        a1.line1 as BcPrimaryAddress_Text,
        b.bc_billing2address as BillingAddress_Code,
        a2.line1 as BillingAddress_Text,
		b.line1,
		b.address2area as Area_Code,
		(select name from tbl_area where row_id = b.address2area) as Area_Text,
		b.address2city as City_Code,
		(select city_name from tbl_city where row_id = b.address2city) as City_Text,
		b.address2country as AddressCountry_Code,
		(select country_name from TBL_COUNTRY where row_id = b.address2country) as AddressCountry_Text,
		b.address2district as AddressDistrict_Code,
		(select district_name from TBL_DISTRICT where row_id = b.address2district) as AddressDistrict_Text,
		b.address2region as Region_Code,
		(select regionname from TBL_REGIon where row_id = b.address2region) as Region_Text,
		b.address2state as AddressState_Code,
		(select state_name from TBL_STATE where row_id = b.address2state) as AddressState_Text,
		b.contract2app_list as ContractType_Code,
		(select name from tbl_app_list_elm where row_id = b.contract2app_list) as ContractType_Text,
		b.currency2app_list as Currency_Code,
		(select name from tbl_app_list_elm where row_id = b.currency2app_list) as Currency_Text,
		b.party2local_route as LocalRoute_Code,
		(select local_route_name from tbl_local_route where row_id = b.party2local_route) as LocalRoute_Text,
		b.paymentterms,
		b.isshippingaddress,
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
        cast(isnull(b.iscreditallowed, 0) as bit) as iscreditallowed,       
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
        rms.route_description as BusCustRout_Text,                            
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
		b.is_gst_applicable,
        b.ismodern,
        b.isgeneral,
        b.lock_days,
        b.weight_round,
        b.single_bill,                                             
        b.bd_cust2contact as BdCust_Code,
        c2.fname as BdCust_Text,                         
        b.coll_agent2contact as CollAgent_Code,
        c3.fname as CollAgent_Text,                                 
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
        b.bus_cust2zone as BusCustZone_Code,
        z.zone_name as BusCustZone_Text,                          
        b.Cluster2app_list_elm as Cluster_Code,
        al8.name as Cluster_Text,
		b.other_charge_remark,
		b.party_belongsto_customer as PartyBelongsToCustomer_Code,
		SL.cust_name as PartyBelongsToCustomer_Text,
		b.custentity2app_list_elm as CustEntityType_Code,
		al10.name as CustEntityType_Text,
		b.createdBy,
		b.updatedBy,
		b.createdIP,
		b.updatedIP,
		b.is_applycontract_innerqty,
		b.IsPayByCredit
		--b.route_name

    from

        TBL_BUS_CUST b with (nolock)
    left join tbl_address a1 with (nolock) on a1.row_id = b.bc2primary_addr
    left join tbl_address a2 with (nolock) on a2.row_id = b.bc_billing2address
    left join tbl_app_list_elm al1 with (nolock) on al1.row_id = b.bc_type2app_elm
	left join tbl_app_list_elm al10 with (nolock) on al10.row_id = b.custentity2app_list_elm
    left join tbl_app_list_elm al2 with (nolock) on al2.row_id = b.bc_status2app_elm
    left join tbl_bus_acc ba with (nolock) on ba.row_id = b.cust_belongs2bus_ac
    left join tbl_app_list_elm al3 with (nolock) on al3.row_id = b.stax_app_to2app_elm
    left join TBL_BUS_CUST b2 with (nolock) on b2.row_id = b.sbillingparty2bus_cust
    left join tbl_contact c1 with (nolock) on c1.row_id = b.bus_cust_sales_exe2contact
    left join tbl_app_list_elm al4 with (nolock) on al4.row_id = b.bus_cust_insurance_by2app_elm
    left join tbl_ledgers l with (nolock) on l.row_id = b.bus_cust_ledger2ledgers
    left join tbl_branch tb1 with (nolock) on tb1.row_id = b.billing_station2branch
    left join tbl_branch tb2 with (nolock) on tb2.row_id = b.bc_recoverybranch2branch
    left join tbl_app_list_elm al5 with (nolock) on al5.row_id = b.bus_cus_deliveryat2aap_list_elm
    left join tbl_branch tb3 with (nolock) on tb3.row_id = b.bus_cust_franchiselnk2branch
    left join tbl_branch tb4 with (nolock) on tb4.row_id = b.bus_cust_belongs2branch
    left join tbl_route_master r with (nolock) on r.row_id = b.bus_cust_rout2rout_mst
	left join TBL_ROUTE_MasTER_SUPPLIER rms with (nolock) on r.row_id = b.bus_cust_rout2rout_mst
    left join TBL_BUS_CUST b3 with (nolock) on b3.row_id = b.billing_cust2bus_cust
    left join tbl_app_list_elm al6 with (nolock) on al6.row_id = b.bus_cust_utility2app_elm
    left join tbl_contact c2 with (nolock) on c2.row_id = b.bd_cust2contact
    left join tbl_contact c3 with (nolock) on c3.row_id = b.coll_agent2contact
    left join tbl_app_list_elm al7 with (nolock) on al7.row_id = b.buss_type2app_list_elm
    left join tbl_region tr with (nolock) on tr.row_id = b.bus_cust2region
    left join tbl_zone z with (nolock) on z.row_id = b.bus_cust2zone
    left join tbl_app_list_elm al8 with (nolock) on al8.row_id = b.Cluster2app_list_elm
    left join tbl_app_list_elm al9 with (nolock) on al9.row_id = b.cntr_exe2type
	left join TBL_BUS_CUST SL with  (nolock) on SL.row_id = b.party_belongsto_customer
    WHERE
        b.row_id = @nEntityRowId;

---------- For Address Party master ----------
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
    cty.city_name as CityId_Text,
	ads.isbilling,
	ads.alias, 
	ads.isprimary,
	ads.gst_no
   from
       tbl_address  ads 
     left join TBL_STATE st with (nolock) on ads.address2state = st.row_id
	 left join TBL_COUNTRY ct with (nolock) on ads.address2country =ct.row_id
	 left join TBL_AREA ar with (nolock) on ads.address2area = ar.row_id
	 left join TBL_DISTRICT ds with (nolock) on ads.address2district =ds.row_id
	 left join TBL_BUS_CUST bsct with (nolock) on ads.party2bus_cust =bsct.row_id
	 left join TBL_REGIon rg with (nolock) on ads.address2region =rg.row_id
	 left join TBL_CITY cty with (nolock) on ads.address2city =cty.row_id

   where 
        ads.address2bus_cust = @nEntityRowId;

---------- For department ----------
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

		  		  --------- For the Sales Executive ----------
		  select 
		  bcse.row_id , 
		  bcse.salesexecutive2bus_cust,
		  cust.cust_name as SalesExecutive_Text,
		  bcse.party2employee_master as EmployeeName_Code,
		  emp.name as EmployeeName_Text,
		  bcse.from_date,
		  bcse.to_date,
		  bcse.incentive
		  from tbl_bus_cust_sales_executive bcse
		  left join tbl_employee_master emp with (nolock) on bcse.party2employee_master = emp.row_id
		  left join TBL_BUS_CUST cust with (nolock) on bcse.salesexecutive2bus_cust = cust.row_id
		  Where 
		  bcse.salesexecutive2bus_cust = @nEntityRowId;

		  		  ------- For The Contact(PartyMaster) ------
		  select 
		  cnt.row_id ,
		  cnt.contact_primary2bus_cust ,
		  cnt.fname ,
		  cnt.email_id ,
		  cnt.contact_role2app_elm as Role_Code,
		  aplst.name as Role_Text,
		  cnt.cellno 
		  from TBL_ConTACT cnt
		  left join TBL_APP_LIST_ELM aplst with (nolock) on cnt.contact_role2app_elm = aplst.row_id
		  Where
		  cnt.contact_primary2bus_cust = @nEntityRowId

		  		  -------- For the BillingCycle ---------
		  select
		  bcbc.row_id,
		  bcbc.party2bus_cust,
		  isnull(cust.cust_name,''),
		  bcbc.day_of_the_month,
		  bcbc.remark
		  from tbl_bus_cust_billing_cycle bcbc
		  left join tbl_bus_cust cust with (nolock) on bcbc.party2bus_cust = cust.row_id
		  Where 
		  bcbc.party2bus_cust = @nEntityRowId

		  		  --------- For the Holiday (Party Master) ----------
		  select
		  hldy.row_id,
		  hldy.party2bus_cust,
		  hldy.Name,
		  hldy.DATE
		  from tbl_holiday hldy
		  left join tbl_bus_cust cust1 with (nolock) on hldy.party2bus_cust = cust1.row_id
		  Where
		  hldy.party2bus_cust = @nEntityRowId

		  		  ---------- For The Weekly Off (Party master) ----------
		  select
		  wek.row_id,
		  wek.party2bus_cust,
		  bcst.cust_name,
		  wek.day
		  from tbl_weekly_off wek
		  left join tbl_bus_cust bcst with (nolock) on wek.party2bus_cust = bcst.row_id
		  Where 
		  wek.party2bus_cust = @nEntityRowId

  ----------------for party belongs To customer  select * from tbl_party_belongs_cust
      select 
		PC.row_id,
		PC.party2bus_cust,		
		isnull(PC.cust2bus_cust,'-1') as PartyBelongsToMultiCust_Code,
		 isnull(bs.cust_name,'')  as PartyBelongsToMultiCust_Text
	 from
	     tbl_party_belongs_cust PC  with (nolock)
       left join TBL_BUS_CUST bs with (nolock) on PC.cust2bus_cust =bs.row_id
	  left join TBL_BUS_CUST P with (nolock) on PC.party2bus_cust = P.row_id
	 where
	      PC.party2bus_cust = @nEntityRowId;

	---------- Party Documents ----------
	select 
	pdc.row_id,
	pdc.documents2party,
	bcst.cust_name as PartyName,
	pdc.doctype2applist as DocType2AppList_Code,
	app.name as DocType2AppList_Text,
	pdc.doc_no,
	pdc.actual_file_name,
	pdc.remark,
	pdc.attachmentid,
	pdc.img_name,
	pdc.img_extension
	from tbl_party_documents pdc
	left join tbl_bus_cust bcst with (nolock) on pdc.documents2party = bcst.row_id
	left join TBL_APP_LIST_ELM app with (nolock) on pdc.doctype2applist = app.row_id
	where pdc.documents2party = @nEntityRowId;

    PRINT('Data fetched')
END





