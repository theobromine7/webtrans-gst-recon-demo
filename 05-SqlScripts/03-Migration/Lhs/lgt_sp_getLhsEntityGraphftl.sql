/* 
	Date			: 31-01-2024, 14-02-2024
	SP Name		: lgt_sp_getLhsEntityGraph
	Description	: Get Lhs full entity data from DB so JSON model can be build from POCO object to send to UI
*/
  --- lgt_sp_getLhsEntityGraph 268564590  , 268436362  select * from tbl_branch where branch_name like '%bhiw%' 
  --- lgt_sp_getLhsEntityGraph 268562264  , 268436362  select * from tbl_branch where branch_name like '%bhiw%'
 --  lgt_sp_getLhsEntityGraphftl  268678649,268436333
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLhsEntityGraphftl' and type = 'P')
begin
   drop procedure lgt_sp_getLhsEntityGraphftl;
end

go

create procedure lgt_sp_getLhsEntityGraphftl(
	@nEntityRowId int,
	@nLoginBranchRowId int
)	
as
begin
	declare @nLhsBookingBpRowId int = 0;
	declare @fTotalAdvance float = 0, @fTdsAmount float = 0, @fTotalExpense float = 0, @fBalanceAmount float = 0;
	declare @nAdvChrgRowId int = 0, @nBalChrgRowId int = 0, @nTdsChrgRowId int = 0;
	DECLARE @gdmRowId INT = 0;
SELECT @gdmRowId = row_id FROM tbl_gdm_head WHERE gdm2lhs_headftl = @nEntityRowId;

	select @nLhsBookingBpRowId = b.row_id
		from tbl_app_list a, tbl_app_list_elm b
		where b.list_elm2app_list = a.row_id
		and   a.list_ref = 'LHS_BUSINESS_PROCESS'
		and   b.elm_ref = 'LHS_BOOKING';	

	select 
		@nAdvChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@ADV'),
		@nBalChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@BAL'),
		@nTdsChrgRowId = (select row_id from TBL_CHRG_HEAD where chrg_code = '@TDS');
	
	select  
		@fTotalAdvance = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nAdvChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId),
		@fBalanceAmount = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nBalChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId),
		@fTdsAmount = (select amount from tbl_lhs_charges where lhs_chrg_hd2chrg_hd=@nTdsChrgRowId and lhs_chrg_det2lhs_head=@nEntityRowId);	
	
	if (@nEntityRowId < 0) begin		
		select 
			cast(row_number() over(order by c.row_id) as int) as row_id,
			cast(0 as float) as amount, cast(0 as float) as contractual_amount, -1 as applied_charge2cntr_charge_scope, 0 as lhs_chrg_det2lhs_head, 			
			cast(row_number() over(order by c.row_id) as int)-1 as ChargeIndexNo, 
			cast(c.row_id as varchar) as ChargeHead_Code, c.title as ChargeHead_Text, substring(c.chrg_code,2,len(c.chrg_code)) as ChargeCode,			
			'-1' as ChargeToPaidByAcc_Code, null as ChargeToPaidByAcc_Text,
			@nLoginBranchRowId as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = @nLoginBranchRowId) as BusProcessOwnerBranch_Text,
			@nLhsBookingBpRowId as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = @nLhsBookingBpRowId) as BusProcessName_Text,
			-1 as ChallanId_Code, null as ChallanId_Text
		from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
		where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id    
		and   b.chrg_tmpl_det2chrg_head = c.row_id    
		and   a.tml_id = 'LHS'
		order by b.rank;	
		
		goto exit_proc;
	end;
	
	select 
		a.row_id, a.lhs_no,		
		a.weight,a.lhs_rate,a.unit2applist as LhsUnit_Code,
		(select name from TBL_APP_LIST_ELM where row_id=a.unit2applist) as LhsUnit_Text,
		a.bill_no,a.bill_date,
		 a.gps_latitude,a.gps_longitude,a.Tracking_Source,a.First_Location,a.First_Location_Date,a.Last_Location,a.Last_Location_Date,
a.remaining_distance,a.earliestETA,a.latestETA,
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
		(select rto_no from tbl_vehicle_master where a.veh_no2vehicle_master = row_id) as PriviousRtoNo,
		a.veh_no2vehicle_master as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.veh_no2vehicle_master = row_id) as PriviousRtoNo,		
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
   	@fTotalAdvance as TotalAdvance, @fBalanceAmount as BalanceAmount, @fTdsAmount as TdsAmount,   
		(
			select sum(amount) from 
			tbl_lhs_charges 
			where lhs_chrg_det2lhs_head = @nEntityRowId 
			and lhs_chrg_hd2chrg_hd not in (@nAdvChrgRowId,@nBalChrgRowId,@nTdsChrgRowId)
		) as TotalExpense,		
		a.eway_bill_no, a.remarks,
	(
    SELECT 
        CASE 
            WHEN EXISTS (
                SELECT 1
                FROM tbl_lhs_head lhs
                INNER JOIN [TBL_REFERENCE ] rf 
                    ON rf.referenceid = lhs.lhs_no
                INNER JOIN tbl_bill_challans_det bd
                    ON bd.bill_chal2challan = rf.row_id
                WHERE lhs.row_id = @nEntityRowId
                  AND rf.Ref_FromDocument = 'LHS'
                  AND rf.ref_type2app_elm = 268435682
                  AND rf.amt_type2app_elm = 268435634
            )
            THEN 1
            ELSE 0
        END
) AS IsDisableModifyPayment,

	(
    SELECT 
        CASE 
            WHEN EXISTS (
                SELECT 1
                FROM tbl_lhs_head lhs
                INNER JOIN [TBL_REFERENCE ] rf 
                    ON rf.referenceid = lhs.lhs_no
                INNER JOIN tbl_bill_challans_det bd
                    ON bd.bill_chal2challan = rf.row_id
                WHERE lhs.row_id = @nEntityRowId
                  AND rf.Ref_FromDocument = 'LHS'
                  AND rf.ref_type2app_elm = 268435682
                  AND rf.amt_type2app_elm = 268435634
            )
            THEN 1
            ELSE 0
        END
) AS IsDisableModify
		
	 
	
	from tbl_lhs_head a
	where a.row_id = @nEntityRowId;	
	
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

	select (coreqry.rank - 1) as ChargeIndexNo, coreqry.* 
	from (
		select a.row_id, a.amount, a.contractual_amount, a.lhs_chrg_det2lhs_head, 
			a.lhs_chrg_hd2chrg_hd as ChargeHead_Code, b.title as ChargeHead_Text, substring(b.chrg_code,2,len(b.chrg_code)) as ChargeCode,
			isnull(applied_charge2cntr_charge_scope,-1) as applied_charge2cntr_charge_scope, b.rank,
			a.lhs_chrg_to_be_paidby2acc as ChargeToPaidByAcc_Code, (select name from tbl_bus_acc where row_id = a.lhs_chrg_to_be_paidby2acc) as ChargeToPaidByAcc_Text,
			a.lhs_chrg_bp_owner2branch as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_chrg_bp_owner2branch) as BusProcessOwnerBranch_Text,
			a.lhs_chrg_bp2app_elm as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = a.lhs_chrg_bp2app_elm) as BusProcessName_Text,
			a.lhs_chrg2challan_head as ChallanId_Code, (select challen_id from tbl_challen_head where row_id = a.lhs_chrg2challan_head) as ChallanId_Text
		from tbl_lhs_charges a, (
				select tmpl_def.tml_id, chrg_head.row_id as chrg_row_id, chrg_head.chrg_code, chrg_head.title, tmpl_det.rank
				from tbl_chrg_tmpl_def tmpl_def, tbl_chrg_tmpl_det tmpl_det, tbl_chrg_head chrg_head
				where tmpl_det.chrg_tmpl_det2chrg_tmpl_def = tmpl_def.row_id    
				and   tmpl_det.chrg_tmpl_det2chrg_head = chrg_head.row_id    
				and   tmpl_def.tml_id = 'LHS'
			) b
		where a.lhs_chrg_hd2chrg_hd = b.chrg_row_id
		and   a.lhs_chrg_det2lhs_head = @nEntityRowId
		union all	
		select 
			(b.rank * -1) as row_id, cast(0 as float) as amount, cast(0 as float) as contractual_amount, @nEntityRowId as lhs_chrg_det2lhs_head, 
			cast(c.row_id as varchar) as ChargeHead_Code, c.title as ChargeHead_Text, substring(c.chrg_code,2,len(c.chrg_code)) as ChargeCode,
			-1 as applied_charge2cntr_charge_scope, b.rank,
			'-1' as ChargeToPaidByAcc_Code, null as ChargeToPaidByAcc_Text,
			@nLoginBranchRowId as BusProcessOwnerBranch_Code, (select branch_name from tbl_branch where row_id = @nLoginBranchRowId) as BusProcessOwnerBranch_Text,
			@nLhsBookingBpRowId as BusProcessName_Code, (select name from tbl_app_list_elm where row_id = @nLhsBookingBpRowId) as BusProcessName_Text,
			-1 as ChallanId_Code, null as ChallanId_Text
		from tbl_chrg_tmpl_def a, tbl_chrg_tmpl_det b, tbl_chrg_head c
		where b.chrg_tmpl_det2chrg_tmpl_def = a.row_id    
		and   b.chrg_tmpl_det2chrg_head = c.row_id    
		and   a.tml_id = 'LHS'
		and   c.row_id not in (select lhs_chrg_hd2chrg_hd from tbl_lhs_charges where lhs_chrg_det2lhs_head = @nEntityRowId)
	) coreqry
	order by coreqry.rank;	
	
	select 
		a.row_id, cast(row_number() over(order by a.row_id) as int)-1 as AdvanceIndexNo, a.lhs_advance2lhs_head, a.amount, 
		a.pay_mode2app_list_elm as PayMode_Code,(select name from tbl_app_list_elm where a.pay_mode2app_list_elm = row_id) as PayMode_Text,
		a.payable_at2branch as PayableAtBranch_Code, (select branch_name from tbl_branch where row_id = a.payable_at2branch) as PayableAtBranch_Text,
		a.bank_name2ledger as BankName_Code, (select distinct sub_name from vw_getledgerswithpayreconlyselectedbanks where ledger_row_id = a.bank_name2ledger) as BankName_Text,
		--cast(a.pay_date as varchar(10)) as pay_date, cast(a.cheque_or_trans_date as varchar(10)) as cheque_or_trans_date
		format(a.pay_date, 'yyyy/MM/dd') as PayDate_SqlValue, format(a.cheque_or_trans_date, 'yyyy/MM/dd') as ChequeOrTransactionDate_SqlValue, 
		a.cheque_or_trans_id, a.remark		
	from tbl_lhs_advance a
	where a.lhs_advance2lhs_head = @nEntityRowId;	
	
	select 
		a.row_id, a.linked_dt, a.seq_no, a.eta, a.eta_hours_mins, a.lhs_route2lhs_head, 
		a.lhs_route_add2branch as RouteAddressBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_route_add2branch) as RouteAddressBranch_Text,
		a.lhs_via_br_2branches as RouteViaBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_via_br_2branches) as RouteViaBranch_Text,
		a.lhs_route_status2app_list_elm as RouteStatus_Code, (select name from tbl_app_list_elm where row_id = a.lhs_route_status2app_list_elm) as RouteStatus_Text,
		a.parked_datetime, a.dispatched_datetime, a.actual_distance_traveled, a.distance, a.isfinalbr 
	from tbl_lhs_route_seq a
	where a.lhs_route2lhs_head = @nEntityRowId;		


	--gdm recored fetch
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
		--a.vehile_no,
		 a.veh_cell_no, a.driver_name,
		a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,
		(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as PriviousRtoNo,
		a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,
		a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,		
		a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,				
		a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,
		a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user where a.gdm_create2user = row_id) as CreatedByUser_Text,
		--(select case when elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS') then 1 else 0 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
		(select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
	from tbl_gdm_head a
	where a.row_id = @gdmRowId;
	
	/* 
		Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object 
		load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.
	*/
	select 
	--cast(row_number() over (order by a.row_id) as int) as row_id,
	@gdmRowId as gdm_det2gdm_head, 
		a.row_id as LrHeadRowId_Code, a.lr_id as LrHeadRowId_Text,
		a.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,		
		format(a.creation_dt, 'dd-MM-yyyy') as LrDate, a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount, a.lr_total_qty  as LrQuantity, a.lr_total_weight as LrWeight,
		(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight,
		(select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,		
		(select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as LrConsignor,
		(select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsignee,
		(select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,
		(select branch_name from tbl_branch where a.lr_to2branch = row_id) as LrToBranch,
		(select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,
		cast(0 as float) as LrOrginalQuantity, 0 as DirectDelivery
    ,b.gdm_detail_rowid as row_id  

	from tbl_lr_head a, ( 
		select distinct lr_dispatched2lr_head as lr_row_id
		      ,  row_id as gdm_detail_rowid         

		from tbl_gdm_details
		where gdm_det2gdm_head = @gdmRowId
	) b
	where a.row_id = b.lr_row_id;
	select     
lfe.row_id,    
lfe.linked_dt,    
lfe.lhs_addexp2lhs_head,    
lfe.perticulars,    
lfe.remark,    
   
isnull(lfe.amount,0) as amount,    
lfe.exp2chrghead as ChargeExp_Code,    
chr.title as ChargeExp_Text     
 from tbl_lhs_additional_exp lfe    
 --left join tbl_bus_cust bc on bc.row_id =lfe.suppliername2bus_cust    
 left join tbl_chrg_head chr  on chr.row_id =lfe.exp2chrghead    
 where lfe.lhs_addexp2lhs_head=@nEntityRowId; 
	--gdm record fetch end
	exit_proc:
end;

go

/*
	exec lgt_sp_getLhsEntityGraph @nEntityRowId=268681324, @nLoginBranchRowId=268435724;
	exec lgt_sp_getLhsEntityGraph @nEntityRowId=-1, @nLoginBranchRowId=268436654;
	go
*/
