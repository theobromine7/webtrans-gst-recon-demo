/* 
	Date			: 26-12-2024
	SP Name		: lgt_sp_getFleetLhsEntityGraph
	Description	: Get Lhs full entity data from DB so JSON model can be build from POCO object to send to UI
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getFleetLhsEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getFleetLhsEntityGraph;
end

go

create procedure lgt_sp_getFleetLhsEntityGraph(
	@nEntityRowId int,
	@nLoginBranchRowId int
)	
as
begin
	declare 
		@nLhsBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_BUSINESS_PROCESS','LHS_BOOKING'),
		@nLrBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP'),
		@nLhsTmplDefRowId int = (select row_id from tbl_chrg_tmpl_def where tml_id = 'LHS' ),
		@nLrTmplDefRowId int = (select row_id from tbl_chrg_tmpl_def where tml_id = 'LR' );
		
	declare @nLrHeadRowId int = 0, @nGdmHeadRowId int = 0;

	declare @aChrgTmplDet table (	
		tmpl_row_id int,
		chrg_row_id int,
		chrg_code varchar(5),
		chrg_head varchar(50),
		rank  int
	);

	insert into @aChrgTmplDet 
		select tmpl_det.chrg_tmpl_det2chrg_tmpl_def, chrg_head.row_id as chrg_row_id, chrg_head.chrg_code, chrg_head.title, tmpl_det.rank
		from tbl_chrg_tmpl_det tmpl_det, tbl_chrg_head chrg_head
		where tmpl_det.chrg_tmpl_det2chrg_head = chrg_head.row_id    
		and   tmpl_det.chrg_tmpl_det2chrg_tmpl_def in (@nLhsTmplDefRowId, @nLrTmplDefRowId);

	-- Section I (Result 1 and 2) : Read LHS and LR charges unconditionally as SQL query designed for both new (row_id = -1) and existing (row_id > 0) -- 	
	select (coreqry.rank - 1) as ChargeIndexNo, coreqry.* 
		from (
			select lhs_chrg.row_id, lhs_chrg.amount, lhs_chrg.contractual_amount, lhs_chrg.lhs_chrg_det2lhs_head, 
				lhs_chrg.lhs_chrg_hd2chrg_hd as ChargeHead_Code, chrg_tmpl.chrg_head as ChargeHead_Text, substring(chrg_tmpl.chrg_code,2,len(chrg_tmpl.chrg_code)) as ChargeCode,
				isnull(lhs_chrg.applied_charge2cntr_charge_scope,-1) as applied_charge2cntr_charge_scope, chrg_tmpl.rank,
				lhs_chrg.lhs_chrg_to_be_paidby2acc as ChargeToPaidByAcc_Code, (select name from tbl_bus_acc where row_id = lhs_chrg.lhs_chrg_to_be_paidby2acc) as ChargeToPaidByAcc_Text,
				lhs_chrg.lhs_chrg_bp_owner2branch as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = lhs_chrg.lhs_chrg_bp_owner2branch) as BusProcessOwnerBranch_Text,
				lhs_chrg.lhs_chrg_bp2app_elm as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = lhs_chrg.lhs_chrg_bp2app_elm) as BusProcessName_Text,
				lhs_chrg.lhs_chrg2challan_head as ChallanId_Code, (select challen_id from tbl_challen_head where row_id = lhs_chrg.lhs_chrg2challan_head) as ChallanId_Text
			from tbl_lhs_charges lhs_chrg, @aChrgTmplDet chrg_tmpl
			where chrg_tmpl.chrg_row_id = lhs_chrg.lhs_chrg_hd2chrg_hd 
			and   chrg_tmpl.tmpl_row_id = @nLhsTmplDefRowId
			and   lhs_chrg.lhs_chrg_det2lhs_head = @nEntityRowId
				union all
			select 
				(chrg_tmpl.rank * -1) as row_id, cast(0 as float) as amount, cast(0 as float) as contractual_amount, @nEntityRowId as lhs_chrg_det2lhs_head, 
				cast(chrg_tmpl.chrg_row_id as varchar) as ChargeHead_Code, chrg_tmpl.chrg_head as ChargeHead_Text, substring(chrg_tmpl.chrg_code,2,len(chrg_tmpl.chrg_code)) as ChargeCode,
				-1 as applied_charge2cntr_charge_scope, chrg_tmpl.rank,
				'-1' as ChargeToPaidByAcc_Code, null as ChargeToPaidByAcc_Text,
				@nLoginBranchRowId as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = @nLoginBranchRowId) as BusProcessOwnerBranch_Text,
				@nLhsBookingBpRowId as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = @nLhsBookingBpRowId) as BusProcessName_Text,
				-1 as ChallanId_Code, null as ChallanId_Text
			from @aChrgTmplDet chrg_tmpl
			where chrg_tmpl.tmpl_row_id = @nLhsTmplDefRowId
			and   chrg_tmpl.chrg_row_id not in (select lhs_chrg_hd2chrg_hd from tbl_lhs_charges where lhs_chrg_det2lhs_head = @nEntityRowId)
		) coreqry
	order by coreqry.rank;

	select (coreqry.rank - 1) as ChargeIndexNo, coreqry.* 
		from (
			select 
				lr_charges.row_id, lr_charges.lr_charges2fleet_lhs_head, lr_charges.amount, 
				lr_charges.lr_chrg_hd2chrg_hd as ChargeHead_Code, chrg_tmpl.chrg_head as ChargeHead_Text,
				lr_charges.lr_chrg_bp2app_elm as ChargeBusinessProcess_Code,  
					(select name from tbl_app_list_elm where lr_charges.lr_chrg_bp2app_elm = row_id) as ChargeBusinessProcess_Text,
				lr_charges.lr_chrg_bp_owner2branch as BusinessProcessOwner_Code,	
					(select branch_name from tbl_branch where row_id = lr_charges.lr_chrg_bp_owner2branch) as BusinessProcessOwner_Text,
				lr_charges.lr_chrg_owner_bp2app_elm as ChargeOwnerBusinessProcess_Code, 
					(select name from tbl_app_list_elm where lr_charges.lr_chrg_owner_bp2app_elm = row_id) as ChargeOwnerBusinessProcess_Text,
				lr_charges.lr_against_bp2app_elm as BusProcessName_Code, 
					(select name from tbl_app_list_elm where lr_charges.lr_chrg_owner_bp2app_elm = row_id) as BusProcessName_Text,			
				lr_charges.billed_rowid,  lr_charges.createdate, lr_charges.updatedate, 
				lr_charges.chrg_updatedate, chrg_tmpl.rank		
			from tbl_lr_charges lr_charges, @aChrgTmplDet chrg_tmpl
			where lr_charges.lr_chrg_hd2chrg_hd = chrg_tmpl.chrg_row_id
			and   chrg_tmpl.tmpl_row_id = @nLrTmplDefRowId
			and   lr_charges.lr_charges2fleet_lhs_head = @nEntityRowId	
				union all
			select 
				(chrg_tmpl.rank * -1) as row_id, @nEntityRowId as lr_charges2fleet_lhs_head, cast(0 as float) as amount, 
				chrg_tmpl.chrg_row_id as ChargeHead_Code, chrg_tmpl.chrg_head as ChargeHead_Text,
				'-1' as ChargeBusinessProcess_Code, null as ChargeBusinessProcess_Text,
				'-1' as BusinessProcessOwner_Code, null as BusinessProcessOwner_Text,
				'-1' as ChargeOwnerBusinessProcess_Code, null as ChargeOwnerBusinessProcess_Text,
				'-1' as BusProcessName_Code, null as BusProcessName_Text,			
				0 as billed_rowid,  getdate() as createdate, getdate() as updatedate, 
				getdate() as chrg_updatedate, chrg_tmpl.rank
			from @aChrgTmplDet chrg_tmpl	
			where chrg_tmpl.tmpl_row_id = @nLrTmplDefRowId
			and   chrg_tmpl.chrg_row_id not in (select lr_chrg_hd2chrg_hd from tbl_lr_charges where lr_charges2fleet_lhs_head = @nEntityRowId)
	) coreqry	
	order by coreqry.rank;	

	-- Section II : Exit procedure if new entity i.e. row id = -1
	if (@nEntityRowId < 0) goto exit_proc;	
	
	-- Section III (Result 3 and 10) : Read all tree starting with Fleet LHS header, LHS Details, Diesel, Advance, LR Head, LR Details, Gdm Head, Gdm Details 
	
	-- Section III - Part 1 CORE LHS Objects
	-- SQL Result no 3 - Lhs Head
	select 
		a.row_id, a.lhs_no,		
		a.lhs_state2app_elm as State_Code, (select name from tbl_app_list_elm where row_id = a.lhs_state2app_elm) as State_Text,
		a.lhs_status2app_elm as Status_Code, (select name from tbl_app_list_elm where row_id = a.lhs_status2app_elm) as Status_Text, 
		a.applied_contract_id, 0 as applied_contract_count, 
		a.applied_contract2cntr_head as  AppliedContract_Code, (select cntr_id from tbl_cntr_head where row_id = a.applied_contract2cntr_head) as AppliedContract_Text,
		a.load_type2app_list_elm as LoadType_Code, (select name from tbl_app_list_elm where a.load_type2app_list_elm = row_id) as LoadType_Text,
		a.veh_no, a.create_dt, a.entry_date, a.lhs_weight, 
		a.petrol_pump_vendor2bus_cust as PetrolPumpVendor_Code, (select cust_name from tbl_bus_cust where a.petrol_pump_vendor2bus_cust = row_id) as PetrolPumpVendor_Text,
		a.lhs_org_br2branch as OriginalBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_org_br2branch) as OriginalBranch_Text,
		a.lhs_final_br2branch as FinalBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_final_br2branch) as FinalBranch_Text,
		--a.lhs_head2touching_branch as TouchingBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_head2touching_branch) as TouchingBranch_Text,
		a.lhs_curr_br2branch as CurrentBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_curr_br2branch) as CurrentBranch_Text,
		a.from_city2city as FromCity_Code, (select city_name from tbl_city where a.from_city2city  = row_id) as FromCity_Text,
		a.lhs_city2city as DestinationCity_Code, (select city_name from tbl_city where a.lhs_city2city = row_id) as DestinationCity_Text,		
		a.lhs_create2user as CreatedByUser_Code, (select login_id from tbl_user where a.lhs_create2user = row_id) as CreatedByUser_Text,
		a.lhs_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.lhs_created2bus_acc = row_id) as CreatedForAccount_Text,
		a.lhs_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.lhs_created2bus_dept = row_id) as CreatedByDept_Text,	
		a.veh_no2vehicle_master as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.veh_no2vehicle_master = row_id) as VehicleRtoNo_Text,		
		a.lhs_veh_owner_type2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.lhs_veh_owner_type2app_elm = row_id) as VehicleNature_Text,		
		a.lhs_veh_vendor2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.lhs_veh_vendor2bus_cust = row_id) as VehicleVendor_Text,				
		a.lhs_veh_type2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.lhs_veh_type2vehicle_type = row_id) as VehicleType_Text,		
		a.driver_contact, a.vehicle_contact, a.driver_name, isnull(a.tds_percentage,0) as tds_percentage,
		--a.lhs_driver2contact as DriverName_Code, (select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.lhs_driver2contact = row_id) as DriverName_Text,
		a.bal_payableat2branch as BalancePayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.bal_payableat2branch) as BalancePayableAtBranch_Text,		
		a.adv_payableat2branch as AdvancePayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.bal_payableat2branch) as AdvancePayableAtBranch_Text,
		a.std_freight, a.diesel, a.std_diesel, a.demand_amount, a.demand_approved_amount, cast(a.demand_approved_date as varchar(10)) as demand_approved_date, 
		a.demand_status2app_list_elm as DemandStatus_Code, (select name from tbl_app_list_elm where a.demand_status2app_list_elm = row_id) as DemandStatus_Text,
		a.demand_approved_user2user as DemandApprovedBy_Code, (select login_id from tbl_user where row_id = a.demand_approved_user2user) as DemandApprovedBy_Text,
		a.eway_bill_no, a.remarks,
		(select 
			case 
				when (elm_ref not in ('LHS_STATUS_CLOSED', 'PARKED')) and (a.lhs_org_br2branch = @nLoginBranchRowId) then 0
				when a.lhs_org_br2branch <> @nLoginBranchRowId then 1  			
				when elm_ref = 'LHS_STATUS_CLOSED' then 1			
				else 1 
			end 
		from tbl_app_list_elm 
		where row_id = a.lhs_status2app_elm) as IsDisableModify,	
		a.lhs_type2app_list_elm as LhsType_Code, (select name from tbl_app_list_elm where a.lhs_type2app_list_elm = row_id) as LhsType_Text,
		a.lhs_from_area2area as FromArea_Code, (select name from tbl_area where a.lhs_from_area2area = row_id) as FromArea_Text,
		a.lhs_to_area2area as ToArea_Code, (select name from tbl_area where a.lhs_to_area2area = row_id) as ToArea_Text,
		to_area_city_distance, 
		a.billing_party2bus_cust as BillingParty_Code, (select cust_name from tbl_bus_cust where a.billing_party2bus_cust = row_id) as BillingParty_Text,
		a.consignor_name,	a.consignee_name,
		a.pay_type2app_list_elm as PayType_Code, (select name from tbl_app_list_elm where a.pay_type2app_list_elm = row_id) as PayType_Text,
		vendor_contact_name, vendor_contact_phone, 
		customer_contact_name, customer_contact_phone, supervisor_name, 
		item_description, invoice_no, invoice_date, invoice_amount, reference_no,
		quantity, meter_reading, advance_paid, advance_received
	from tbl_lhs_head a
	where row_id = @nEntityRowId;		
	
	-- SQL Result no 4 - Lhs Details
	select a.row_id, a.linked_dt, a.lhs_det2lhs_head, 
		a.lhs_gdm2gdm_head as LinkedGdmId_Code, b.gdm_id as LinkedGdmId_Text,
		a.lhs_linking_br2branch as LinkingBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_linking_br2branch) as LinkingBranch_Text,
		a.lhs_linked_usr2user as LinkingUser_Code, (select login_id from tbl_user where row_id = a.lhs_linked_usr2user) as LinkingUser_Text,		
		--a.gdm_eta, a.driver_amount
		b.gdm_weight as GdmWeight, cast((select sum(lr_itm_qty) from tbl_gdm_details where gdm_det2gdm_head = b.row_id) as float) as GdmQuantity, 		
		b.gdm_from_br2branch as GdmFromBranch_Code, (select branch_name from tbl_branch where row_id = b.gdm_from_br2branch) as GdmFromBranch_Text,
		b.gdm_to_br2branch as GdmToBranch_Code, (select branch_name from tbl_branch where row_id = b.gdm_to_br2branch) as GdmToBranch_Text
	from tbl_lhs_det a, tbl_gdm_head b
	where a.lhs_gdm2gdm_head = b.row_id
	and   a.lhs_det2lhs_head = @nEntityRowId;
	
	-- SQL Result no 5 - Diesel entries
	select a.row_id, cast(row_number() over(order by a.row_id) as int)-1 as DieselIndexNo, a.diesel2lhs_head, a.quantity, a.amount, a.pay_date, a.driver_name, a.remarks,
	a.rto_no2vehicle_master as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.rto_no2vehicle_master = row_id) as VehicleRtoNo_Text			
	from tbl_fleet_diesel_entry a
	where a.diesel2lhs_head = @nEntityRowId;
	
	-- SQL Result no 6 - Advance entries
	select 
		a.row_id, cast(row_number() over(order by a.row_id) as int)-1 as AdvanceIndexNo, a.lhs_advance2lhs_head, a.amount, 
		a.pay_mode2app_list_elm as PayMode_Code,(select name from tbl_app_list_elm where a.pay_mode2app_list_elm = row_id) as PayMode_Text,
		a.payable_at2branch as PayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.payable_at2branch) as PayableAtBranch_Text,
		a.bank_name2ledger as BankName_Code, (select distinct sub_name from vw_getledgerswithpayreconlyselectedbanks where ledger_row_id = a.bank_name2ledger) as BankName_Text,
		format(a.pay_date, 'yyyy/MM/dd') as PayDate_SqlValue, format(a.cheque_or_trans_date, 'yyyy/MM/dd') as ChequeOrTransactionDate_SqlValue, 
		a.cheque_or_trans_id, a.remark		
	from tbl_lhs_advance a
	where a.lhs_advance2lhs_head = @nEntityRowId;

	-- Section III - Part 2 linked objects LR, GDM 
	set @nLrHeadRowId = (select row_id from tbl_lr_head where lr_head2fleet_lhs_head = @nEntityRowId);
	set @nGdmHeadRowId = (select row_id from tbl_gdm_head where gdm_head2fleet_lhs_head = @nEntityRowId);
	
	-- SQL Result no 7 - Lr Head 
	select * from tbl_lr_head where lr_head2fleet_lhs_head = @nEntityRowId;
	
	-- SQL Result no 8 - Lr Details 
	select * from tbl_lr_details where lr_details2lr_head = @nLrHeadRowId;
	
	-- SQL Result no 9 - Gdm Head
	select  
		a.row_id, a.gdm_id, 
		entry_date, cast(a.reporting_date as varchar(10)) as reporting_date, cast(a.create_date as varchar(10))as create_date,
		a.load_type2app_list_elm as GdmType_Code,(select name from tbl_app_list_elm where a.load_type2app_list_elm = row_id) as GdmType_Text,		
		a.gdm_vm_type2app_elm as VmType_Code,(select name from tbl_app_list_elm where a.gdm_vm_type2app_elm = row_id) as VmType_Text,
		a.gdm_status2app_elm as GdmStatus_Code,(select name from tbl_app_list_elm where a.gdm_status2app_elm = row_id) as GdmStatus_Text,
		a.gdm_state2app_elm as GdmState_Code,(select name from tbl_app_list_elm where a.gdm_state2app_elm = row_id) as GdmState_Text,
		a.gdm_create2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.gdm_create2branch = row_id) as CreatedByBranch_Text,
		a.gdm_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.gdm_created2bus_acc = row_id) as CreatedForAccount_Text,
		a.gdm_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.gdm_created2bus_dept = row_id) as CreatedByDept_Text,
		a.gdm_from_br2branch as FromBranch_Code,(select branch_name from tbl_branch where a.gdm_from_br2branch = row_id) as FromBranch_Text,		
		a.gdm_to_br2branch as ToBranch_Code,(select branch_name from tbl_branch where a.gdm_to_br2branch = row_id) as ToBranch_Text,
		a.loader2contact as Loader_Code,(select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.loader2contact = row_id) as Loader_Text,		
		a.gdm_loader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust where a.gdm_loader2bus_cust = row_id) as Supervisor_Text,
		a.gdm_city2city as ToCity_Code,(select city_name from tbl_city where a.gdm_city2city = row_id) as ToCity_Text,				
		--a.vehile_no, a.veh_cell_no, a.driver_name,
		a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,
		a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,
		a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,		
		a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,				
		a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,
		a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user where a.gdm_create2user = row_id) as CreatedByUser_Text,
		(select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
	from tbl_gdm_head a
	where a.gdm_head2fleet_lhs_head = @nEntityRowId;
	
	-- SQL Result no 10 - Gdm Details
	select * from tbl_gdm_details where gdm_det2gdm_head = @nGdmHeadRowId; 
	
	exit_proc:
end;

go

/*
	exec lgt_sp_getFleetLhsEntityGraph @nEntityRowId=268678499, @nLoginBranchRowId=268436654;
	go
*/
