IF EXISTS (
	SELECT 1
	FROM sys.objects
	WHERE LOWER(name) = LOWER('lgt_sp_Lhs_Tracking')
	AND type = 'P'
)
BEGIN
	DROP PROCEDURE lgt_sp_Lhs_Tracking;
END
GO

-- exec lgt_sp_Lhs_Tracking '2639005793'

CREATE PROCEDURE lgt_sp_Lhs_Tracking
(
	@sLhsNo VARCHAR(100)
)
AS
BEGIN

	SET NOCOUNT ON;

	/*========================================================
		HEAD DETAILS
	========================================================*/

	SELECT
		LHS.row_id AS lhs_row_id,
		LHS.lhs_org_br2branch AS document_branch_row_id,
		ISNULL(orgBr.branch_name, '') AS document_branch_name,
		LHS.lhs_org_br2branch AS lhs_branch_row_id,
		ISNULL(orgBr.branch_name, '') AS lhs_branch_name,
		ISNULL(lhsType.elm_ref, 'REGULAR_LHS') AS lhs_type_ref,
		ISNULL(LHS.lhs_no, '') AS lhs_no,

		ISNULL(CONVERT(VARCHAR(10), LHS.create_dt, 105), '') AS lhs_date,
		ISNULL(CONVERT(VARCHAR(10), LHS.entry_date, 105), '') AS entry_date,

		ISNULL(sts.name, '') AS lhs_status,

		--ISNULL(LHS.veh_no, '') AS vehicle_no,
		ISNULL(vty.type_id, '') AS vehicle_type,

		ISNULL(rtoNo.rto_no, '') AS vehicle_rto_no,

		ISNULL(vehNatr.name, '') AS vehicle_nature,

		ISNULL(vendor.cust_name, '') AS vendor_name,

	--	ISNULL(LHS.driver_name, '') AS driver_name,
		ISNULL(drNm.fname, '') AS driver_master_name,

		ISNULL(LHS.driver_contact, '') AS driver_contact_no,
		ISNULL(LHS.vehicle_contact, '') AS vehicle_contact_no,

		ISNULL(LHS.lhs_weight, 0) AS lhs_weight,

		ISNULL(frmCty.city_name, '') AS from_city,
		ISNULL(desCty.city_name, '') AS destination_city,

		ISNULL(orgBr.branch_name, '') AS original_branch,
		ISNULL(curBr.branch_name, '') AS current_branch,
		ISNULL(finalBr.branch_name, '') AS final_branch,

		ISNULL(ldtyp.name, '') AS load_type,

		ISNULL(ct.cntr_id, '') AS applied_contract,

		ISNULL(payBr.branch_name, '') AS balance_payable_at_branch,
		ISNULL(advBr.branch_name, '') AS advance_payable_at_branch,

		ISNULL(pumVndr.cust_name, '') AS petrol_pump_vendor,

		ISNULL(LHS.eway_bill_no, '') AS eway_bill_no,

		ISNULL(LHS.remarks, '') AS remarks,

		/* Tracking Details */

		ISNULL(LHS.gps_latitude, '') AS gps_latitude,
		ISNULL(LHS.gps_longitude, '') AS gps_longitude,

		ISNULL(LHS.Tracking_Source, '') AS tracking_source,

		ISNULL(LHS.First_Location, '') AS first_location,

		ISNULL(
			CONVERT(VARCHAR(20), LHS.First_Location_Date, 120),
			''
		) AS first_location_date,

		ISNULL(LHS.Last_Location, '') AS last_location,

		ISNULL(
			CONVERT(VARCHAR(20), LHS.Last_Location_Date, 120),
			''
		) AS last_location_date,

		ISNULL(LHS.remaining_distance, 0) AS remaining_distance,

		ISNULL(LHS.earliestETA, '') AS earliest_eta,

		ISNULL(LHS.latestETA, '') AS latest_eta,

		/* User Details */

		ISNULL(credUsr.login_id, '') AS created_by_user,

		ISNULL(credAcc.name, '') AS created_for_account,

		ISNULL(credDept.name, '') AS created_by_department,

		/* Freight Details */

		ISNULL(LHS.std_freight, 0) AS std_freight,

		ISNULL(LHS.diesel, 0) AS diesel,

		ISNULL(LHS.std_diesel, 0) AS std_diesel,

		ISNULL(LHS.demand_amount, 0) AS demand_amount,

		ISNULL(LHS.demand_approved_amount, 0) AS demand_approved_amount,

		ISNULL(
			CONVERT(VARCHAR(10), LHS.demand_approved_date, 105),
			''
		) AS demand_approved_date,

		ISNULL(demandsts.name, '') AS demand_status,

		ISNULL(demandusr.login_id, '') AS demand_approved_by,

		ISNULL(LHS.tds_percentage, 0) AS tds_percentage,

		CASE
			WHEN (
				SELECT def_value
				FROM TBL_APP_CONFIG_VAR
				WHERE var_name = 'LGT_IS_TRIP_CREATE'
			) = '1'
			THEN 1
			ELSE 0
		END AS IsApplyPhonepayintergration

	FROM TBL_LHS_HEAD LHS

	LEFT JOIN TBL_VEHICLE_TYPE vty WITH (NOLOCK)
		ON vty.row_id = LHS.lhs_veh_type2vehicle_type

	LEFT JOIN tbl_bus_cust vendor WITH (NOLOCK)
		ON vendor.row_id = LHS.lhs_veh_vendor2bus_cust

	LEFT JOIN tbl_app_list_elm sts WITH (NOLOCK)
		ON sts.row_id = LHS.lhs_status2app_elm

	LEFT JOIN tbl_app_list_elm lhsType WITH (NOLOCK)
		ON lhsType.row_id = LHS.lhs_type2app_list_elm

	LEFT JOIN tbl_cntr_head ct WITH (NOLOCK)
		ON ct.row_id = LHS.applied_contract2cntr_head

	LEFT JOIN tbl_app_list_elm ldtyp WITH (NOLOCK)
		ON ldtyp.row_id = LHS.load_type2app_list_elm

	LEFT JOIN tbl_bus_cust pumVndr WITH (NOLOCK)
		ON pumVndr.row_id = LHS.petrol_pump_vendor2bus_cust

	LEFT JOIN TBL_BRANCH orgBr WITH (NOLOCK)
		ON orgBr.row_id = LHS.lhs_org_br2branch

	LEFT JOIN TBL_BRANCH finalBr WITH (NOLOCK)
		ON finalBr.row_id = LHS.lhs_final_br2branch

	LEFT JOIN TBL_BRANCH curBr WITH (NOLOCK)
		ON curBr.row_id = LHS.lhs_curr_br2branch

	LEFT JOIN TBL_CITY frmCty WITH (NOLOCK)
		ON frmCty.row_id = LHS.from_city2city

	LEFT JOIN TBL_CITY desCty WITH (NOLOCK)
		ON desCty.row_id = LHS.lhs_city2city

	LEFT JOIN TBL_USER credUsr WITH (NOLOCK)
		ON credUsr.row_id = LHS.lhs_create2user

	LEFT JOIN tbl_bus_acc credAcc WITH (NOLOCK)
		ON credAcc.row_id = LHS.lhs_created2bus_acc

	LEFT JOIN tbl_bus_dept credDept WITH (NOLOCK)
		ON credDept.row_id = LHS.lhs_created2bus_dept

	LEFT JOIN tbl_vehicle_master rtoNo WITH (NOLOCK)
		ON rtoNo.row_id = LHS.veh_no2vehicle_master

	LEFT JOIN tbl_app_list_elm vehNatr WITH (NOLOCK)
		ON vehNatr.row_id = LHS.lhs_veh_owner_type2app_elm

	LEFT JOIN tbl_branch payBr WITH (NOLOCK)
		ON payBr.row_id = LHS.bal_payableat2branch

	LEFT JOIN tbl_branch advBr WITH (NOLOCK)
		ON advBr.row_id = LHS.adv_payableat2branch

	LEFT JOIN TBL_CONTACT drNm WITH (NOLOCK)
		ON drNm.row_id = LHS.drivermaster2contact

	LEFT JOIN tbl_app_list_elm demandsts WITH (NOLOCK)
		ON demandsts.row_id = LHS.demand_status2app_list_elm

	LEFT JOIN tbl_user demandusr WITH (NOLOCK)
		ON demandusr.row_id = LHS.demand_approved_user2user

	WHERE LHS.lhs_no = @sLhsNo;




	/*========================================================
	GDM DETAILS
========================================================*/

SELECT 	
	b.row_id as gdm_row_id,
	b.gdm_create2branch AS gdm_branch_row_id,
	ISNULL(gdmCreatedBranch.branch_name, '') AS gdm_branch_name,

	lhs.lhs_no,

	ISNULL(sts.name, '') AS LhsStatus,

	a.linked_dt, 	

	b.gdm_id AS gdm_id,

	(
		SELECT branch_name
		FROM tbl_branch
		WHERE row_id = a.lhs_linking_br2branch
	) AS LinkingBranch,

	(
		SELECT login_id
		FROM tbl_user
		WHERE row_id = a.lhs_linked_usr2user
	) AS LinkingUser,

	ISNULL(b.gdm_weight, 0) AS GdmWeight,

	CAST
	(
		(
			SELECT SUM(ISNULL(lr_itm_qty, 0))
			FROM tbl_gdm_details
			WHERE gdm_det2gdm_head = b.row_id
		) AS FLOAT
	) AS GdmQuantity,

	(
		SELECT branch_name
		FROM tbl_branch
		WHERE row_id = b.gdm_from_br2branch
	) AS GdmFromBranch,

	(
		SELECT branch_name
		FROM tbl_branch
		WHERE row_id = b.gdm_to_br2branch
	) AS GdmToBranch

FROM tbl_lhs_head lhs

INNER JOIN tbl_gdm_head b
	ON b.gdm2lhs_headftl = lhs.row_id
	OR EXISTS (
		SELECT 1
		FROM tbl_lhs_det regularLink WITH(NOLOCK)
		WHERE regularLink.lhs_det2lhs_head = lhs.row_id
		AND regularLink.lhs_gdm2gdm_head = b.row_id
	)

LEFT JOIN tbl_lhs_det a
	ON a.lhs_det2lhs_head = lhs.row_id
	AND a.lhs_gdm2gdm_head = b.row_id

LEFT JOIN tbl_branch gdmCreatedBranch WITH(NOLOCK)
	ON gdmCreatedBranch.row_id = b.gdm_create2branch

LEFT JOIN tbl_app_list_elm sts
	ON sts.row_id = lhs.lhs_status2app_elm

WHERE lhs.lhs_no = @sLhsNo;


/*========================================================
    LAR + LR DETAILS (Regular and FTL LHS)
========================================================*/

SELECT
    lhs.row_id AS lhs_row_id,
    lhs.lhs_no,
	lhs.lhs_org_br2branch AS lhs_branch_row_id,
	ISNULL(lhsBranch.branch_name, '') AS lhs_branch_name,
	gdm.row_id AS gdm_row_id,
    gdm.gdm_id,
	gdm.gdm_create2branch AS gdm_branch_row_id,
	ISNULL(gdmBranch.branch_name, '') AS gdm_branch_name,
    lar.row_id AS lar_head_row_id,
    lar.lar_numer,
	lar.lar_unloaded2branch AS lar_branch_row_id,
	ISNULL(larBranch.branch_name, '') AS lar_branch_name,
	lr.row_id AS lr_row_id,
	lr.lr_id AS lr_no,
	lr.lr_frm2branch AS lr_branch_row_id,
	ISNULL(lrBranch.branch_name, '') AS lr_branch_name,
    ISNULL(CONVERT(VARCHAR(10), lar.create_dt, 105), '') AS lar_date,
    ISNULL(CONVERT(VARCHAR(10), lr.creation_dt, 105), '') AS lr_date,
    ISNULL(lrd.item_qty, 0) AS qty,
    ISNULL(lrd.item_act_wt, 0) AS actual_weight
FROM tbl_lhs_head lhs WITH(NOLOCK)
INNER JOIN tbl_gdm_head gdm WITH(NOLOCK)
	ON gdm.gdm2lhs_headftl = lhs.row_id
	OR EXISTS (
		SELECT 1
		FROM tbl_lhs_det regularLink WITH(NOLOCK)
		WHERE regularLink.lhs_det2lhs_head = lhs.row_id
		AND regularLink.lhs_gdm2gdm_head = gdm.row_id
	)
INNER JOIN tbl_lar_head lar WITH(NOLOCK)
	ON lar.lar_gdm2gdm = gdm.row_id
INNER JOIN tbl_gdm_details gdmDet WITH(NOLOCK)
	ON gdmDet.gdm_det2gdm_head = gdm.row_id
INNER JOIN tbl_lr_head lr WITH(NOLOCK)
	ON lr.row_id = gdmDet.lr_dispatched2lr_head
LEFT JOIN tbl_lr_details lrd WITH(NOLOCK)
	ON lrd.lr_details2lr_head = lr.row_id
LEFT JOIN tbl_branch lhsBranch WITH(NOLOCK)
	ON lhsBranch.row_id = lhs.lhs_org_br2branch
LEFT JOIN tbl_branch gdmBranch WITH(NOLOCK)
	ON gdmBranch.row_id = gdm.gdm_create2branch
LEFT JOIN tbl_branch larBranch WITH(NOLOCK)
	ON larBranch.row_id = lar.lar_unloaded2branch
LEFT JOIN tbl_branch lrBranch WITH(NOLOCK)
	ON lrBranch.row_id = lr.lr_frm2branch
WHERE lhs.lhs_no = @sLhsNo;


/*========================================================
    PAYMENT RECEIPT DETAILS
========================================================*/

SELECT
    PH.row_id AS payment_receipt_row_id,
    ISNULL(PH.bill_number,'') AS bill_number,
    PH.bill_recfor2branch AS payment_receipt_branch_row_id,
    ISNULL(paymentBranch.branch_name,'') AS payment_receipt_branch_name,
    LHS.row_id AS lhs_row_id,
    LHS.lhs_org_br2branch AS lhs_branch_row_id,
    ISNULL(lhsBranch.branch_name,'') AS lhs_branch_name,
    ISNULL(lhsType.elm_ref, 'REGULAR_LHS') AS lhs_type_ref,
    ISNULL(R.referenceid,'') AS lhs_no,
    ISNULL(CONVERT(VARCHAR(10), PH.billdate,105),'') AS receipt_date,
    ISNULL(PH.OnAccountAmt,0) AS OnAccountAmt,
    ISNULL(mode.[name],'') AS payment_mode
FROM TBL_PAYMENT_HEAD PH WITH(NOLOCK)
INNER JOIN TBL_PAYMENT_DET PD WITH(NOLOCK)
    ON PD.paydet2pay_head = PH.row_id
INNER JOIN [TBL_REFERENCE] R WITH(NOLOCK)
    ON R.row_id = PD.paydet2refrence
INNER JOIN TBL_APP_LIST_ELM mode WITH(NOLOCK)
    ON mode.row_id = PH.receipt_type2app_elm
LEFT JOIN TBL_BRANCH paymentBranch WITH(NOLOCK)
    ON paymentBranch.row_id = PH.bill_recfor2branch
LEFT JOIN TBL_LHS_HEAD LHS WITH(NOLOCK)
    ON LHS.lhs_no = R.referenceid
LEFT JOIN TBL_BRANCH lhsBranch WITH(NOLOCK)
    ON lhsBranch.row_id = LHS.lhs_org_br2branch
LEFT JOIN TBL_APP_LIST_ELM lhsType WITH(NOLOCK)
    ON lhsType.row_id = LHS.lhs_type2app_list_elm
WHERE R.referenceid = @sLhsNo
AND R.ref_type2app_elm = 268435682
AND R.amt_type2app_elm = 268435634;


END
GO
