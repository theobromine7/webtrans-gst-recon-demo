EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','tarriftype_trans2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehNo','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehType','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehCapacity','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehLength','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehBreadth','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehHeight','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_VehVolume','real',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_ActualShipmentWeight','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_InvAmt','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_ItemDesc','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_TypeOfPackage','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_SupInvNo','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_Packates','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_RecQty','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_CargoLength','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_CargoBreadth','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_CargoHeight','real',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_EwayBillNo','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_EwayBilDate','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_EwayBIllExpDate','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','rpt_LhsLarNo','varchar(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LR_HEAD','updatedate','datetime',1;


EXEC lgt_sp_AddColumnIfNotExists 'TBL_LHS_HEAD','stf_lr_id','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LHS_HEAD','stf_Cust_location','nvarchar(400)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LHS_HEAD','stf_consignor','nvarchar(400)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LHS_HEAD','stf_consignee','nvarchar(400)',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_LAR_DETAILS','lar_details2lhs_head','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LAR_DETAILS','lar_details2lhs_details','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','ConsignorMobileNo','nvarchar(40)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','consignor_gst_no','nvarchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','ConsigneeMobileNo','nvarchar(40)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','consignee_gst_no','nvarchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','franchise_ref_no','nvarchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','billing_party_gst_no','nvarchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','driver_contact','nvarchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','driver_name','nvarchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','movement_type2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','createdDate','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','pod_station','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','createdBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','MultipointPickupDelivery','Bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','MultiAddress','ntext',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','Load_Id','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','business_unit2business_unit','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','updatedDate','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','updatedBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','UpduserIP','varchar(20)',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','cargo_ready_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','transporter2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','tarrif_type2App_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','customer2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','threepl2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','buyer','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','indent_mode2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','vehicletype_trans2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','servicetype_trans2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','tarriftype_trans2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','billingtype_trans2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','vehicle_utilization','float(8)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_1','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_2','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_3','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_4','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_5','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_6','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_7','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_8','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_9','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_10','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_11','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_12','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','KPI_13','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','is_express','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','is_express_transporter','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','buyer2contact','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','revised_schedule_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','ShipmentNumber2shipment','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','Revised_expected_collection_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','Revised_expected_collection2reason_mst','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','Revised_expected_Delivery2reason_mst','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','Is_UserInputExpectedDeliveryDate','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','TotalPlanned_CBM','float(8)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','is_autoindent','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','location2location','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','row_id2load','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_head','CrtuserIP','varchar(20)',1;


EXEC lgt_sp_AddColumnIfNotExists 'tbl_rfq_head','row_id2indent_head','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_details','po_no','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_details','Planned_CBM','float(8)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_indent_details','remark','text',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','transport_mode2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','consignor2bust_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','consignee2bust_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','vehicle_type2vehicle_type','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','service_type2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','tariff_type2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','billing_type2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','movement_type2app_list_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head','inactive','Bit',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_det','row_id2lr_head','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_det','dt_arrived_at_origin','datetime',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_Lar_DETails','lar_details2lR_head','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Lar_DETails','ArrivedAtDest','date',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Lar_DETails','UnloadAtDest','date',1;
