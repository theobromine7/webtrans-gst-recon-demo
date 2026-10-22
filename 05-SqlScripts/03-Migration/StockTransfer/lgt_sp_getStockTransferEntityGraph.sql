IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getStockTransferEntityGraph') AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getStockTransferEntityGraph; --lgt_sp_getStockTransferEntityGraph 268503293
END
GO

CREATE PROCEDURE lgt_sp_getStockTransferEntityGraph 
(
    @nEntityRowId INT
)
AS
BEGIN
    -- Stock Transfer Head
    SELECT
        TH.row_id,       
        TH.transferno,
        TH.transdate,
		TH.receive_date,
        TH.reason,
        TH.vehicleno as VehicleNo_Code,
		vn.rto_no as VehicleNo_Text,
        TH.parkdatetime,
        TH.trans_from_1br2branch AS FromBranch_Code, 
        TBR.branch_name AS FromBranch_Text,
		TH.trans_to_br2branch AS ToBranch_Code, 
        FBR.branch_name AS ToBranch_Text,
		TH.trans_loader2contact AS TransloaderContact_Code,
		C.cellno as TransloaderContact_Text,
        TH.trans_vendors2bus_cust As VehicleVendor_Code,
		BC.cust_name as VehicleVendor_Text,
		TH.resp_from_person2contact as ReceiveFromPerosn_Code,
		rfc.cellno as ReceiveFromPerosn_Text,
		TH.resp_to_person2contact as ReceiveToPerosn_Code,
		rtc.cellno as ReceiveToPerosn_Text,
		TH.trans_created2bus_acc as Account_Code,
		acc.name as Account_Text,
		TH.trans_created2bus_dept as Department_Code,
		dept.name as Department_Text,
		TH.trans_vehicle2vehicle as Vehicle_Code,
		tv.rto_no as Vehicle_Text,
		TH.trans_vehicletype2vehicle_type as VehicleType_Code,
		vt.type_id as VehicleType_Text,
		TH.trans_veh_own2app_elm as VehicleOwner_Code,
		vo.name as VehicleOwner_Text,
		TH.trans_create2user as CreateUser_Code,
		u.login_id as CreateUser_Text,
		TH.trans_gdn2branch as TransGDNBranch_Code,
		tb.branch_id as TransGDNBranch_Text
        ,TH.ConsolidateEwayBills as ConsolidateEwayBills,
		TH.isFinal,
		TH.isReceived,
		TH.ischngallrtobr,
	case 
	when TH.isFinal=1 then 1 else 0 end 
	as IsDisable,
	case 
	when TH.isReceived=1 then 1 else 0 end 
	as IsReceiveDisable

    FROM
        TBL_TRANSFER_HEAD TH WITH (NOLOCK)
		LEFT JOIN TBL_VEHICLE_MASTER vn WITH (NOLOCK) ON vn.row_id = TH.vehicleno
         LEFT JOIN tbl_branch TBR WITH (NOLOCK) ON TBR.row_id = TH.trans_from_1br2branch
		 LEFT JOIN tbl_branch FBR WITH (NOLOCK) ON FBR.row_id = TH.trans_to_br2branch
         LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK) ON BC.row_id = TH.trans_vendors2bus_cust
	     LEFT JOIN tbl_contact C WITH (NOLOCK) ON C.row_id = TH.trans_loader2contact
	     LEFT JOIN tbl_contact rfc WITH (NOLOCK) ON rfc.row_id = TH.resp_from_person2contact
		 LEFT JOIN tbl_contact rtc WITH (NOLOCK) ON rtc.row_id = TH.resp_to_person2contact
		 LEFT JOIN TBL_BUS_ACC acc WITH (NOLOCK) ON acc.row_id = TH.trans_created2bus_acc
		 LEFT JOIN TBL_BUS_DEPT dept WITH (NOLOCK) ON dept.row_id = TH.trans_created2bus_dept
		LEFT JOIN TBL_VEHICLE_MASTER tv WITH (NOLOCK) ON tv.row_id = TH.trans_vehicle2vehicle
		LEFT JOIN TBL_VEHICLE_TYPE vt WITH (NOLOCK) ON vt.row_id = TH.trans_vehicletype2vehicle_type
		LEFT JOIN TBL_APP_LIST_ELM vo with (nolock) on vo.row_id = TH.trans_veh_own2app_elm
		LEFT JOIN TBL_USER u with (nolock) on u.row_id = TH.trans_create2user
	    LEFT JOIN tbl_branch tb with (nolock) on tb.row_id = TH.trans_gdn2branch

  WHERE
        TH.row_id = @nEntityRowId;

    -- StockTransfer DETAILS
    SELECT
        TD.row_id,
        TD.foc_obj_id,
		TD.foc_row_id,
		TD.transdet2transfer_head,
		TD.transdet2lr_head as lrID_Code,
		lh.lr_id as lrID_Text,
		--format(lh.creation_dt, 'dd-MM-yyyy') as LrDate,
		--(select cust_name from tbl_bus_cust where row_id = lh.lr_cor2bc_cust) as LrConsignor,

		lh.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm where lh.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,		
		format(lh.creation_dt, 'dd-MM-yyyy') as LrDate, lh.invoice_value as LrInvoiceValue, lh.grand_total as LrAmount, lh.lr_total_qty  as LrQuantity, lh.lr_total_weight as LrWeight,
		(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = lh.row_id) as LrChargedWeight,
		(select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = lh.row_id) as LrActualWeight,		
		(select cust_name from tbl_bus_cust where row_id = lh.lr_cor2bc_cust) as LrConsignor,
		(select cust_name from tbl_bus_cust where row_id = lh.lr_con2bc_cust) as LrConsignee,
		(select name from tbl_area where lh.lr_del_area2area = row_id) as LrDeliveryArea,
		(select branch_name from tbl_branch where lh.lr_to2branch = row_id) as LrToBranch,
		(select name from tbl_app_list_elm where lh.lr_del_typ2app_elm = row_id) as LrDeliveryType,
		cast(0 as float) as LrOrginalQuantity, 0 as DirectDelivery

    FROM 
        TBL_TRANSFER_DETAILS TD WITH (NOLOCK)
        LEFT JOIN tbl_lr_head lh WITH (NOLOCK) ON lh.row_id = TD.transdet2lr_head


    WHERE 
        TD.transdet2transfer_head = @nEntityRowId;

     --StockTransfer charges Details
	 select
	 TC.row_id,
	 TC.amount,
	 TC.paid_dt,
	 TC.billedas_type_id,
	 TC.paid_status,
	 TC.foc_row_id,
	 TC.foc_obj_id,
	 TC.trans_chrg2challen_head as TransferChallan_Code,
	 th.challen_id as TransferChallan_Text,
	 TC.trans_chrg_hd2chrg_hd as ChargeHead_Code,
	 tce.title as  ChargeHead_Text,
	 TC.trans_chrg_det2trans_head,
	 TC.trans_chrg_to_be_paidby2bus_cust as Customer_Code,
	 bc.cust_name as Customer_Text,
	 TC.trans_chrg_owner2branch as ChrgOwnerBR_Code,
	 b.branch_name as ChrgOwnerBR_Text,
	 TC.trans_chrg_bp2app_elm as chargebp_Code,
	 a.elm_ref as chargebp_Text,
	 TC.trans_chrg_bill_rec2bil_receipt as chargebill_Code,
	 br.bill_number as chargebill_Text,
	 TC.trans_against_bp2app_elm as TransAgBP_Code,
	 ap.elm_ref as  TransAgBP_Text,
	 TC.trans_charges2reason as ChargesReason_Code,
	 r.reason as ChargesReason_Text
	
	 FROM 
	 TBL_TRANSFER_CHARGES TC WITH (NOLOCK)
	 left join TBL_CHALLEN_HEAD th WITH (NOLOCK) ON th.row_id=TC.trans_chrg2challen_head
	 left join TBL_CHRG_HEAD tce WITH (NOLOCK) ON tce.row_id=TC.trans_chrg_hd2chrg_hd
	 left join TBL_BUS_CUST bc  WITH (NOLOCK) ON bc.row_id=TC.trans_chrg_to_be_paidby2bus_cust
	 left join TBL_BRANCH b  WITH (NOLOCK) ON b.row_id=TC.trans_chrg_owner2branch
	 left join TBL_APP_LIST_ELM a  WITH (NOLOCK) ON a.row_id=TC.trans_chrg_bp2app_elm
	 left join TBL_BILL_RECEIPTS br  WITH (NOLOCK) ON br.row_id=TC.trans_chrg_bill_rec2bil_receipt
	 left join TBL_APP_LIST_ELM ap  WITH (NOLOCK) ON ap.row_id=TC.trans_against_bp2app_elm
	 left join TBL_REASON_MASTER r  WITH (NOLOCK) ON r.row_id=TC.trans_charges2reason

	 WHERE 
        TC.trans_chrg_det2trans_head = @nEntityRowId;
    PRINT('Data fetched');
END
GO



