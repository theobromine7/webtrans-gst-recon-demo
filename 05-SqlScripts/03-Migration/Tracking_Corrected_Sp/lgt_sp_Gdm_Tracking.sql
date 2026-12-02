IF EXISTS (
	SELECT 1
	FROM sys.objects
	WHERE LOWER(name) = LOWER('lgt_sp_Gdm_Tracking')
	AND type = 'P'
)
BEGIN
	DROP PROCEDURE lgt_sp_Gdm_Tracking;
END
GO

-- EXEC lgt_sp_Gdm_Tracking '2639033216'

CREATE PROCEDURE lgt_sp_Gdm_Tracking
(
	@sGdmNo VARCHAR(100)
)
AS
BEGIN

	SET NOCOUNT ON;

	/*========================================================
		GDM HEAD DETAILS
	========================================================*/

	SELECT

		a.row_id AS gdm_row_id,
		a.gdm_create2branch AS document_branch_row_id,
		ISNULL(createdBr.branch_name, '') AS document_branch_name,
		a.gdm_create2branch AS gdm_branch_row_id,
		ISNULL(createdBr.branch_name, '') AS gdm_branch_name,

		ISNULL(a.gdm_id, '') AS gdm_id,

		ISNULL(CONVERT(VARCHAR(10), a.entry_date, 105), '') AS entry_date,

		ISNULL(CONVERT(VARCHAR(10), a.reporting_date, 105), '') AS reporting_date,

		ISNULL(CONVERT(VARCHAR(10), a.create_date, 105), '') AS create_date,		

		ISNULL(gdmType.name, '') AS GdmType,

		ISNULL(vmType.name, '') AS VmType,

		ISNULL(gdmStatus.name, '') AS GdmStatus,		

		ISNULL(gdmState.name, '') AS GdmState,	

		ISNULL(createdBr.branch_name, '') AS CreatedByBranch,

		ISNULL(fromBr.branch_name, '') AS FromBranch,

		ISNULL(toBr.branch_name, '') AS ToBranch,	

		ISNULL(busAcc.name, '') AS CreatedForAccount,

		ISNULL(busDept.name, '') AS CreatedByDept,	

		ISNULL(
			CONCAT(loader.salutation, ' ', loader.fname, ' ', loader.lname),
			''
		) AS Loader,	

		ISNULL(supervisor.cust_name, '') AS Supervisor,	

		ISNULL(city.city_name, '') AS ToCity,

		ISNULL(a.vehile_no, '') AS vehicle_no,

		ISNULL(a.veh_cell_no, '') AS vehicle_contact_no,

	--	ISNULL(a.driver_name, '') AS driver_name,

	--	ISNULL(a.is_driver_master, 0) AS is_driver_master,	

		ISNULL(vehicle.rto_no, '') AS VehicleRtoNo,

		ISNULL(vehicleType.type_id, '') AS VehicleType,

		ISNULL(vehicleNature.name, '') AS VehicleNature,		

		ISNULL(vehicleVendor.cust_name, '') AS VehicleVendor,		

		ISNULL(driverMaster.fname, '') AS DriverMaster,	

		ISNULL(a.gdm_weight, 0) AS gdm_weight,

		ISNULL(a.user_weight, 0) AS user_weight,	

		ISNULL(a.driver_amount, 0) AS driver_amount,

	--	ISNULL(a.note, '') AS note,

		--ISNULL(a.remarks, '') AS remarks,

		ISNULL(a.consolidateewaybills, '') AS consolidateewaybills,	

		ISNULL(createdUser.login_id, '') AS CreatedByUser		

		--CASE
		--	WHEN gdmStatus.elm_ref = 'LOADING'
		--	THEN 0
		--	ELSE 1
		--END AS IsDisableModify

	FROM tbl_gdm_head a

	LEFT JOIN tbl_app_list_elm gdmType
		ON gdmType.row_id = a.load_type2app_list_elm

	LEFT JOIN tbl_app_list_elm vmType
		ON vmType.row_id = a.gdm_vm_type2app_elm

	LEFT JOIN tbl_app_list_elm gdmStatus
		ON gdmStatus.row_id = a.gdm_status2app_elm

	LEFT JOIN tbl_app_list_elm gdmState
		ON gdmState.row_id = a.gdm_state2app_elm

	LEFT JOIN tbl_branch createdBr
		ON createdBr.row_id = a.gdm_create2branch

	LEFT JOIN tbl_branch fromBr
		ON fromBr.row_id = a.gdm_from_br2branch

	LEFT JOIN tbl_branch toBr
		ON toBr.row_id = a.gdm_to_br2branch

	LEFT JOIN tbl_bus_acc busAcc
		ON busAcc.row_id = a.gdm_created2bus_acc

	LEFT JOIN tbl_bus_dept busDept
		ON busDept.row_id = a.gdm_created2bus_dept

	LEFT JOIN tbl_contact loader
		ON loader.row_id = a.loader2contact

	LEFT JOIN tbl_bus_cust supervisor
		ON supervisor.row_id = a.gdm_loader2bus_cust

	LEFT JOIN tbl_city city
		ON city.row_id = a.gdm_city2city

	LEFT JOIN tbl_vehicle_master vehicle
		ON vehicle.row_id = a.gdm_vehicle2vehicle

	LEFT JOIN tbl_vehicle_type vehicleType
		ON vehicleType.row_id = a.gdm_vehicletype2vehicle_type

	LEFT JOIN tbl_app_list_elm vehicleNature
		ON vehicleNature.row_id = a.gdm_veh_own2app_elm

	LEFT JOIN tbl_bus_cust vehicleVendor
		ON vehicleVendor.row_id = a.gdm_veh2bus_cust

	LEFT JOIN tbl_contact driverMaster
		ON driverMaster.row_id = a.drivermaster2contact

	LEFT JOIN tbl_user createdUser
		ON createdUser.row_id = a.gdm_create2user

	WHERE a.gdm_id = @sGdmNo;


	/*========================================================
		GDM LR DETAILS
	========================================================*/

	SELECT

		a.row_id AS lr_row_id,
		a.lr_frm2branch AS lr_branch_row_id,
		ISNULL(fromBranch.branch_name, '') AS lr_branch_name,

		gd.gdm_det2gdm_head,

		ISNULL(a.lr_id, '') AS DispatchedLr,

		ISNULL(payType.name, '') AS LrPaymentType,

		ISNULL(CONVERT(VARCHAR(10), a.creation_dt, 105), '') AS LrDate,

		ISNULL(a.invoice_value, 0) AS LrInvoiceValue,

		ISNULL(a.grand_total, 0) AS LrAmount,

		ISNULL(a.lr_total_qty, 0) AS LrQuantity,

		ISNULL(a.lr_total_weight, 0) AS LrWeight,

		(
			SELECT SUM(ISNULL(item_charged_wt, 0))
			FROM tbl_lr_details
			WHERE lr_details2lr_head = a.row_id
		) AS LrChargedWeight,

		(
			SELECT SUM(ISNULL(item_act_wt, 0))
			FROM tbl_lr_details
			WHERE lr_details2lr_head = a.row_id
		) AS LrActualWeight,

		ISNULL(consignor.cust_name, '') AS LrConsignor,

		ISNULL(consignee.cust_name, '') AS LrConsignee,

		ISNULL(area.name, '') AS LrDeliveryArea,

		ISNULL(toBranch.branch_name, '') AS LrToBranch,

		ISNULL(deliveryType.name, '') AS LrDeliveryType,

		CAST(0 AS FLOAT) AS LrOrginalQuantity,

		0 AS DirectDelivery

	FROM tbl_gdm_details gd

	INNER JOIN tbl_lr_head a
		ON a.row_id = gd.lr_dispatched2lr_head

	LEFT JOIN tbl_app_list_elm payType
		ON payType.row_id = a.lr_payment_type2app_elm

	LEFT JOIN tbl_bus_cust consignor
		ON consignor.row_id = a.lr_cor2bc_cust

	LEFT JOIN tbl_bus_cust consignee
		ON consignee.row_id = a.lr_con2bc_cust

	LEFT JOIN tbl_area area
		ON area.row_id = a.lr_del_area2area

	LEFT JOIN tbl_branch toBranch
		ON toBranch.row_id = a.lr_to2branch

	LEFT JOIN tbl_branch fromBranch
		ON fromBranch.row_id = a.lr_frm2branch

	LEFT JOIN tbl_app_list_elm deliveryType
		ON deliveryType.row_id = a.lr_del_typ2app_elm

	INNER JOIN tbl_gdm_head gh
		ON gh.row_id = gd.gdm_det2gdm_head

	WHERE gh.gdm_id = @sGdmNo;

	/*========================================================
		GDM LAR DETAILS
	========================================================*/

	SELECT DISTINCT
		lar.row_id AS lar_head_row_id,
		lar.lar_unloaded2branch AS lar_branch_row_id,
		ISNULL(unloadBranch.branch_name, '') AS lar_branch_name,
		gh.row_id AS gdm_row_id,
		gh.gdm_create2branch AS gdm_branch_row_id,
		ISNULL(gdmBranch.branch_name, '') AS gdm_branch_name,
		ISNULL(lar.lar_numer, '') AS lar_numer,
		ISNULL(CONVERT(VARCHAR(10), lar.create_dt, 105), '') AS lar_date,
		ISNULL(CONVERT(VARCHAR(10), lar.unloaddate, 105), '') AS unload_date,
		ISNULL(gh.gdm_id, '') AS gdm_id,
		ISNULL(unloadBranch.branch_name, '') AS unload_branch
	FROM TBL_GDM_HEAD gh WITH(NOLOCK)
	INNER JOIN TBL_LAR_HEAD lar WITH(NOLOCK)
		ON lar.lar_gdm2gdm = gh.row_id
	LEFT JOIN TBL_BRANCH unloadBranch WITH(NOLOCK)
		ON unloadBranch.row_id = lar.lar_unloaded2branch
	LEFT JOIN TBL_BRANCH gdmBranch WITH(NOLOCK)
		ON gdmBranch.row_id = gh.gdm_create2branch
	WHERE gh.gdm_id = @sGdmNo;

END
GO
