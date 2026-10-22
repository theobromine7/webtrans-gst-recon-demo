/* 
	Date			: 02-10-2023, 04-12-2023
	SP Name		: lgt_sp_getGdmEntityGraph 500017070
	Description	: Get GDM full entity data from DB so JSON model can be build from POCO object to send to UI
	Bug Fix     : Confusion on data model of GDM details so READ and save has to be rewritten started on 04-12-2023
	20-June-24  : Vehicle cell no and driver name removed from GDM, needed only on LHS
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getGdmEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getGdmEntityGraph;
end

go

create procedure lgt_sp_getGdmEntityGraph(
	@nEntityRowId int
)	
as
begin
	select  
		a.row_id, a.gdm_id, 
		entry_date, cast(a.reporting_date as varchar(10)) as reporting_date,
		 a.create_date ,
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
		 a.veh_cell_no, a.driver_name,a.is_driver_master,
		a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,
		(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as PriviousRtoNo,
		a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,
		a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,		
		a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,				
		a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,
		a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user where a.gdm_create2user = row_id) as CreatedByUser_Text,
		a.drivermaster2contact as DriverMaster_Code,(select fname from TBL_CONTACT where a.drivermaster2contact = row_id) as DriverMaster_Text,
		
		a.Scanned_Total_QTY,
		--(select case when elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS') then 1 else 0 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
		(select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify,
		a.IsFromApp
	from tbl_gdm_head a
	where row_id = @nEntityRowId;
	
	/* 
		Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object 
		load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.
	*/
	select cast(row_number() over (order by a.row_id) as int) as row_id, @nEntityRowId as gdm_det2gdm_head, 
		a.row_id as DispatchedLr_Code, a.lr_id as DispatchedLr_Text,
		a.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,		
		format(a.creation_dt, 'dd-MM-yyyy') as LrDate, a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount, a.lr_total_qty  as LrQuantity, a.lr_total_weight as LrWeight,
		(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight,
		(
    select isnull(sum(isnull(d.Scanned_QTY, 0)), 0)
    from tbl_gdm_details d
    where d.gdm_det2gdm_head = @nEntityRowId
      and d.lr_dispatched2lr_head = a.row_id
) as Scanned_QTY,
		(select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,		
		(select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as LrConsignor,
		(select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsignee,
		(select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,
		(select branch_name from tbl_branch where a.lr_to2branch = row_id) as LrToBranch,
		(select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,
		--cast(0 as float) as LrOrginalQuantity,
		a.lr_total_qty as LrOrginalQuantity,
		0 as DirectDelivery
	from tbl_lr_head a, ( 
		select distinct lr_dispatched2lr_head as lr_row_id
		
		from tbl_gdm_details
		where gdm_det2gdm_head = @nEntityRowId
	) b
	where a.row_id = b.lr_row_id;
end;

go

/*
exec lgt_sp_getGdmEntityGraph @nEntityRowId=971628621
go
*/
