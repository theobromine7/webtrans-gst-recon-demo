/* SWAYAMBHUUAT - CN page (Ionic) schema, ADD-ONLY.
   Generated 2026-10-15 14:17 from WEBTRANS_ONKARTEST.
   Creates missing tables and adds missing NULLABLE columns. Never alters or drops an existing column,
   because the legacy app keeps writing to this DB. Safe to re-run. */
set nocount on;
go
if object_id('dbo.tbl_num_sch_forlr','U') is null
begin
    create table dbo.[tbl_num_sch_forlr]
    (
    [row_id] int not null,
    [src_tbl_id] int null,
    [des_tbl_id] int null,
    [rel_nm] varchar(50) null,
    [des_row_id] int null,
    [cntr] int null,
    [createdate] datetime2(7) null,
    [updatedate] datetime2(7) null
    );
    print 'created table tbl_num_sch_forlr';
end
go
if object_id('dbo.TBL_USER_ROLE','U') is null
begin
    create table dbo.[TBL_USER_ROLE]
    (
    [row_id] int not null,
    [role] varchar(100) null,
    [description] varchar(255) null,
    [isActive] int null,
    [createdBy] int null,
    [createdDate] datetime null,
    [updatedBy] int null,
    [updatedDate] datetime null,
    [createdIp] varchar(20) null,
    [updatedIp] varchar(20) null,
    constraint [PK_TBL_USER_ROLE] primary key clustered ([row_id])
    );
    print 'created table TBL_USER_ROLE';
end
go
if object_id('dbo.TBL_COMPONENT_MASTER','U') is null
begin
    create table dbo.[TBL_COMPONENT_MASTER]
    (
    [row_id] int not null,
    [name] varchar(100) null,
    [description] varchar(255) null,
    [NavManuHead] int null,
    [position] int null,
    [IsActive] bit not null,
    constraint [PK_TBL_COMPONENT_MASTER] primary key clustered ([row_id])
    );
    print 'created table TBL_COMPONENT_MASTER';
end
go
if object_id('dbo.TBL_COMPONENT_ROLE_MAPPING','U') is null
begin
    create table dbo.[TBL_COMPONENT_ROLE_MAPPING]
    (
    [row_id] int not null,
    [comp_rol_map2user_role] int null,
    [comp_rol_map2component_master] int null,
    constraint [PK_TBL_COMPONENT_ROLE_MAPPING] primary key clustered ([row_id])
    );
    print 'created table TBL_COMPONENT_ROLE_MAPPING';
end
go
if object_id('dbo.TBL_USER_BRANCH','U') is null
begin
    create table dbo.[TBL_USER_BRANCH]
    (
    [row_id] int not null,
    [branch2user] int null,
    [usr_branch2branch] int null,
    constraint [PK_TBL_USER_BRANCH] primary key clustered ([row_id])
    );
    print 'created table TBL_USER_BRANCH';
end
go
if object_id('dbo.tbl_business_unit','U') is null
begin
    create table dbo.[tbl_business_unit]
    (
    [business_unit] varchar(500) null,
    [location2location] int null,
    [address2address] int null,
    [unit_code] nvarchar(100) null,
    [Location_code] varchar(200) null,
    [row_id] int identity(1,1) not null
    );
    print 'created table tbl_business_unit';
end
go
if object_id('dbo.tbl_location','U') is null
begin
    create table dbo.[tbl_location]
    (
    [location] varchar(100) null,
    [location_address2address] int null,
    [billing_party] int null,
    [branch_id2branch] int null,
    [CT_Email_Add] nvarchar(200) null,
    [Address] varchar(1000) null,
    [party] int null,
    [dept2bus_dept] int null,
    [location2state] int null,
    [Fleetx_username] varchar(100) null,
    [Fleetx_password] varchar(100) null,
    [Fleetx_token] varchar(200) null,
    [row_id] int null
    );
    print 'created table tbl_location';
end
go
if object_id('dbo.tbl_lr_tracking','U') is null
begin
    create table dbo.[tbl_lr_tracking]
    (
    [row_id] int identity(1,1) not null,
    [lr_id2lr_head] int null,
    [status2app_elm] int null,
    [status] varchar(50) null,
    [_f_row_id] int null,
    [_f_obj_id] int null,
    [doc_type] varchar(100) null,
    [branch2branch] int null,
    [createDate] datetime default (getdate()) null,
    [createBy] varchar(100) null,
    [updateDate] datetime null,
    [updateBy] varchar(100) null,
    constraint [PK_tbl_lr_tracking] primary key clustered ([row_id])
    );
    print 'created table tbl_lr_tracking';
end
go

/* ---- missing columns on existing tables ---- */
if col_length('dbo.TBL_ADDRESS','address2bus_cust') is null alter table dbo.[TBL_ADDRESS] add [address2bus_cust] int null;
if col_length('dbo.TBL_ADDRESS','address2city') is null alter table dbo.[TBL_ADDRESS] add [address2city] int null;
if col_length('dbo.TBL_ADDRESS','gst_cust_wise') is null alter table dbo.[TBL_ADDRESS] add [gst_cust_wise] varchar(200) null;
if col_length('dbo.TBL_ADDRESS','IsAutoCreatedFromEway') is null alter table dbo.[TBL_ADDRESS] add [IsAutoCreatedFromEway] int null;
if col_length('dbo.TBL_ADDRESS','isbilling') is null alter table dbo.[TBL_ADDRESS] add [isbilling] bit null;
if col_length('dbo.TBL_ADDRESS','isprimary') is null alter table dbo.[TBL_ADDRESS] add [isprimary] bit null;
if col_length('dbo.TBL_ADDRESS','party2bus_cust') is null alter table dbo.[TBL_ADDRESS] add [party2bus_cust] int null;
if col_length('dbo.TBL_BUS_ACC','Company_id') is null alter table dbo.[TBL_BUS_ACC] add [Company_id] varchar(200) null;
if col_length('dbo.TBL_BUS_CUST','address2area') is null alter table dbo.[TBL_BUS_CUST] add [address2area] int null;
if col_length('dbo.TBL_BUS_CUST','address2city') is null alter table dbo.[TBL_BUS_CUST] add [address2city] int null;
if col_length('dbo.TBL_BUS_CUST','address2country') is null alter table dbo.[TBL_BUS_CUST] add [address2country] int null;
if col_length('dbo.TBL_BUS_CUST','address2district') is null alter table dbo.[TBL_BUS_CUST] add [address2district] int null;
if col_length('dbo.TBL_BUS_CUST','address2state') is null alter table dbo.[TBL_BUS_CUST] add [address2state] int null;
if col_length('dbo.TBL_BUS_CUST','buss_type2app_list_elm') is null alter table dbo.[TBL_BUS_CUST] add [buss_type2app_list_elm] int null;
if col_length('dbo.TBL_BUS_CUST','create_date') is null alter table dbo.[TBL_BUS_CUST] add [create_date] datetime2(7) null;
if col_length('dbo.TBL_BUS_CUST','createdBy') is null alter table dbo.[TBL_BUS_CUST] add [createdBy] int null;
if col_length('dbo.TBL_BUS_CUST','cust_name_lgl') is null alter table dbo.[TBL_BUS_CUST] add [cust_name_lgl] varchar(250) null;
if col_length('dbo.TBL_BUS_CUST','is_gst_applicable') is null alter table dbo.[TBL_BUS_CUST] add [is_gst_applicable] bit null;
if col_length('dbo.TBL_BUS_CUST','IsAutoCreatedFromEway') is null alter table dbo.[TBL_BUS_CUST] add [IsAutoCreatedFromEway] bit null;
if col_length('dbo.TBL_BUS_CUST','line1') is null alter table dbo.[TBL_BUS_CUST] add [line1] varchar(500) null;
if col_length('dbo.TBL_BUS_CUST','line2') is null alter table dbo.[TBL_BUS_CUST] add [line2] varchar(500) null;
if col_length('dbo.TBL_BUS_CUST','other_charge_remark') is null alter table dbo.[TBL_BUS_CUST] add [other_charge_remark] varchar(255) null;
if col_length('dbo.TBL_BUS_CUST','party_belongsto_customer') is null alter table dbo.[TBL_BUS_CUST] add [party_belongsto_customer] int null;
if col_length('dbo.TBL_BUS_CUST','podnotrequired') is null alter table dbo.[TBL_BUS_CUST] add [podnotrequired] bit null;
if col_length('dbo.TBL_BUS_CUST','route') is null alter table dbo.[TBL_BUS_CUST] add [route] varchar(255) null;
if col_length('dbo.TBL_BUS_CUST','route_name') is null alter table dbo.[TBL_BUS_CUST] add [route_name] varchar(max) null;
if col_length('dbo.TBL_BUS_CUST','updatedBy') is null alter table dbo.[TBL_BUS_CUST] add [updatedBy] int null;
if col_length('dbo.TBL_CITY','pincode') is null alter table dbo.[TBL_CITY] add [pincode] int null;
if col_length('dbo.TBL_LAR_HEAD','SaveThrAngularPage') is null alter table dbo.[TBL_LAR_HEAD] add [SaveThrAngularPage] int null;
if col_length('dbo.TBL_LHS_DET','row_id2lr_head') is null alter table dbo.[TBL_LHS_DET] add [row_id2lr_head] int null;
if col_length('dbo.TBL_LHS_HEAD','lhs_type2app_list_elm') is null alter table dbo.[TBL_LHS_HEAD] add [lhs_type2app_list_elm] int null;
if col_length('dbo.TBL_LR_CHARGES','Chrg_Updatedate') is null alter table dbo.[TBL_LR_CHARGES] add [Chrg_Updatedate] datetime null;
if col_length('dbo.TBL_LR_CHARGES','createdDate') is null alter table dbo.[TBL_LR_CHARGES] add [createdDate] datetime2(7) null;
if col_length('dbo.TBL_LR_CHARGES','lr_charges2fleet_lhs_head') is null alter table dbo.[TBL_LR_CHARGES] add [lr_charges2fleet_lhs_head] int null;
if col_length('dbo.TBL_LR_CHARGES','lr_chrg_Owner_bp2app_elm') is null alter table dbo.[TBL_LR_CHARGES] add [lr_chrg_Owner_bp2app_elm] int null;
if col_length('dbo.TBL_LR_DETAILS','Actual_CBM') is null alter table dbo.[TBL_LR_DETAILS] add [Actual_CBM] real null;
if col_length('dbo.TBL_LR_DETAILS','be_no') is null alter table dbo.[TBL_LR_DETAILS] add [be_no] varchar(50) null;
if col_length('dbo.TBL_LR_DETAILS','eway_bill_date') is null alter table dbo.[TBL_LR_DETAILS] add [eway_bill_date] datetime null;
if col_length('dbo.TBL_LR_DETAILS','eway_bill_validupto') is null alter table dbo.[TBL_LR_DETAILS] add [eway_bill_validupto] datetime null;
if col_length('dbo.TBL_LR_DETAILS','hawb_no') is null alter table dbo.[TBL_LR_DETAILS] add [hawb_no] varchar(50) null;
if col_length('dbo.TBL_LR_DETAILS','item2itemmaster') is null alter table dbo.[TBL_LR_DETAILS] add [item2itemmaster] int null;
if col_length('dbo.TBL_LR_DETAILS','job_no') is null alter table dbo.[TBL_LR_DETAILS] add [job_no] varchar(50) null;
if col_length('dbo.TBL_LR_DETAILS','po_no') is null alter table dbo.[TBL_LR_DETAILS] add [po_no] varchar(50) null;
if col_length('dbo.TBL_LR_DETAILS','volumetric_weight') is null alter table dbo.[TBL_LR_DETAILS] add [volumetric_weight] varchar(200) null;
if col_length('dbo.TBL_LR_HEAD','App_Booking') is null alter table dbo.[TBL_LR_HEAD] add [App_Booking] bit null;
if col_length('dbo.TBL_LR_HEAD','be_no') is null alter table dbo.[TBL_LR_HEAD] add [be_no] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','billing_party_gst_no') is null alter table dbo.[TBL_LR_HEAD] add [billing_party_gst_no] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','booking_category') is null alter table dbo.[TBL_LR_HEAD] add [booking_category] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','business_unit2business_unit') is null alter table dbo.[TBL_LR_HEAD] add [business_unit2business_unit] int null;
if col_length('dbo.TBL_LR_HEAD','buyer2contact') is null alter table dbo.[TBL_LR_HEAD] add [buyer2contact] int null;
if col_length('dbo.TBL_LR_HEAD','Cancel_Remark') is null alter table dbo.[TBL_LR_HEAD] add [Cancel_Remark] varchar(300) null;
if col_length('dbo.TBL_LR_HEAD','cargo_ready_date') is null alter table dbo.[TBL_LR_HEAD] add [cargo_ready_date] datetime null;
if col_length('dbo.TBL_LR_HEAD','cheque_dt') is null alter table dbo.[TBL_LR_HEAD] add [cheque_dt] datetime null;
if col_length('dbo.TBL_LR_HEAD','chequeNo') is null alter table dbo.[TBL_LR_HEAD] add [chequeNo] nvarchar(100) null;
if col_length('dbo.TBL_LR_HEAD','consignee_gst_no') is null alter table dbo.[TBL_LR_HEAD] add [consignee_gst_no] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','consignee_name') is null alter table dbo.[TBL_LR_HEAD] add [consignee_name] varchar(400) null;
if col_length('dbo.TBL_LR_HEAD','ConsigneeMobileNo') is null alter table dbo.[TBL_LR_HEAD] add [ConsigneeMobileNo] varchar(20) null;
if col_length('dbo.TBL_LR_HEAD','consignor_gst_no') is null alter table dbo.[TBL_LR_HEAD] add [consignor_gst_no] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','consignor_name') is null alter table dbo.[TBL_LR_HEAD] add [consignor_name] varchar(400) null;
if col_length('dbo.TBL_LR_HEAD','ConsignorMobileNo') is null alter table dbo.[TBL_LR_HEAD] add [ConsignorMobileNo] varchar(20) null;
if col_length('dbo.TBL_LR_HEAD','createdBy') is null alter table dbo.[TBL_LR_HEAD] add [createdBy] int null;
if col_length('dbo.TBL_LR_HEAD','createdDate') is null alter table dbo.[TBL_LR_HEAD] add [createdDate] datetime null;
if col_length('dbo.TBL_LR_HEAD','customer2bus_cust') is null alter table dbo.[TBL_LR_HEAD] add [customer2bus_cust] int null;
if col_length('dbo.TBL_LR_HEAD','declaration') is null alter table dbo.[TBL_LR_HEAD] add [declaration] varchar(max) null;
if col_length('dbo.TBL_LR_HEAD','directory') is null alter table dbo.[TBL_LR_HEAD] add [directory] varchar(500) null;
if col_length('dbo.TBL_LR_HEAD','distance') is null alter table dbo.[TBL_LR_HEAD] add [distance] int null;
if col_length('dbo.TBL_LR_HEAD','driver_contact') is null alter table dbo.[TBL_LR_HEAD] add [driver_contact] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','driver_name') is null alter table dbo.[TBL_LR_HEAD] add [driver_name] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','emailAddr') is null alter table dbo.[TBL_LR_HEAD] add [emailAddr] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','eway_bill_date') is null alter table dbo.[TBL_LR_HEAD] add [eway_bill_date] datetime null;
if col_length('dbo.TBL_LR_HEAD','eway_bill_validupto') is null alter table dbo.[TBL_LR_HEAD] add [eway_bill_validupto] datetime null;
if col_length('dbo.TBL_LR_HEAD','EwayBill_Response') is null alter table dbo.[TBL_LR_HEAD] add [EwayBill_Response] nvarchar(2000) null;
if col_length('dbo.TBL_LR_HEAD','expected_collection_date') is null alter table dbo.[TBL_LR_HEAD] add [expected_collection_date] datetime2(7) null;
if col_length('dbo.TBL_LR_HEAD','firstName') is null alter table dbo.[TBL_LR_HEAD] add [firstName] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','franchise_ref_no') is null alter table dbo.[TBL_LR_HEAD] add [franchise_ref_no] varchar(300) null;
if col_length('dbo.TBL_LR_HEAD','fromAddr') is null alter table dbo.[TBL_LR_HEAD] add [fromAddr] varchar(max) null;
if col_length('dbo.TBL_LR_HEAD','fromlandmark') is null alter table dbo.[TBL_LR_HEAD] add [fromlandmark] varchar(400) null;
if col_length('dbo.TBL_LR_HEAD','gender') is null alter table dbo.[TBL_LR_HEAD] add [gender] int null;
if col_length('dbo.TBL_LR_HEAD','gps_datetime') is null alter table dbo.[TBL_LR_HEAD] add [gps_datetime] datetime null;
if col_length('dbo.TBL_LR_HEAD','gst_amt') is null alter table dbo.[TBL_LR_HEAD] add [gst_amt] float null;
if col_length('dbo.TBL_LR_HEAD','GSTNoStatus2app_elm') is null alter table dbo.[TBL_LR_HEAD] add [GSTNoStatus2app_elm] int null;
if col_length('dbo.TBL_LR_HEAD','hawb_no') is null alter table dbo.[TBL_LR_HEAD] add [hawb_no] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','indentid2indent_head') is null alter table dbo.[TBL_LR_HEAD] add [indentid2indent_head] int null;
if col_length('dbo.TBL_LR_HEAD','inward_id2inward_head') is null alter table dbo.[TBL_LR_HEAD] add [inward_id2inward_head] int null;
if col_length('dbo.TBL_LR_HEAD','is_autolr') is null alter table dbo.[TBL_LR_HEAD] add [is_autolr] bit null;
if col_length('dbo.TBL_LR_HEAD','is_express') is null alter table dbo.[TBL_LR_HEAD] add [is_express] bit null;
if col_length('dbo.TBL_LR_HEAD','is_express_transporter') is null alter table dbo.[TBL_LR_HEAD] add [is_express_transporter] bit null;
if col_length('dbo.TBL_LR_HEAD','iscnManual') is null alter table dbo.[TBL_LR_HEAD] add [iscnManual] bit null;
if col_length('dbo.TBL_LR_HEAD','IsFreightUpToBranch') is null alter table dbo.[TBL_LR_HEAD] add [IsFreightUpToBranch] bit null;
if col_length('dbo.TBL_LR_HEAD','IsPrintWtoutChrg') is null alter table dbo.[TBL_LR_HEAD] add [IsPrintWtoutChrg] bit null;
if col_length('dbo.TBL_LR_HEAD','job_no') is null alter table dbo.[TBL_LR_HEAD] add [job_no] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','lastName') is null alter table dbo.[TBL_LR_HEAD] add [lastName] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','local_tempo_no') is null alter table dbo.[TBL_LR_HEAD] add [local_tempo_no] nvarchar(100) null;
if col_length('dbo.TBL_LR_HEAD','location_source') is null alter table dbo.[TBL_LR_HEAD] add [location_source] varchar(200) null;
if col_length('dbo.TBL_LR_HEAD','location2location') is null alter table dbo.[TBL_LR_HEAD] add [location2location] int null;
if col_length('dbo.TBL_LR_HEAD','lr_bank2ledger') is null alter table dbo.[TBL_LR_HEAD] add [lr_bank2ledger] nvarchar(250) null;
if col_length('dbo.TBL_LR_HEAD','lr_freightupto2branch') is null alter table dbo.[TBL_LR_HEAD] add [lr_freightupto2branch] int null;
if col_length('dbo.TBL_LR_HEAD','lr_head2fleet_lhs_head') is null alter table dbo.[TBL_LR_HEAD] add [lr_head2fleet_lhs_head] int null;
if col_length('dbo.TBL_LR_HEAD','lr_payment_mode2app_elm') is null alter table dbo.[TBL_LR_HEAD] add [lr_payment_mode2app_elm] int null;
if col_length('dbo.TBL_LR_HEAD','LrDistance') is null alter table dbo.[TBL_LR_HEAD] add [LrDistance] int null;
if col_length('dbo.TBL_LR_HEAD','mobileNo') is null alter table dbo.[TBL_LR_HEAD] add [mobileNo] varchar(20) null;
if col_length('dbo.TBL_LR_HEAD','movement_type2App_elm') is null alter table dbo.[TBL_LR_HEAD] add [movement_type2App_elm] int null;
if col_length('dbo.TBL_LR_HEAD','other_charge_remark') is null alter table dbo.[TBL_LR_HEAD] add [other_charge_remark] varchar(200) null;
if col_length('dbo.TBL_LR_HEAD','OtherChargeDesc') is null alter table dbo.[TBL_LR_HEAD] add [OtherChargeDesc] nvarchar(300) null;
if col_length('dbo.TBL_LR_HEAD','packingSlip') is null alter table dbo.[TBL_LR_HEAD] add [packingSlip] varchar(max) null;
if col_length('dbo.TBL_LR_HEAD','parking_id') is null alter table dbo.[TBL_LR_HEAD] add [parking_id] varchar(20) null;
if col_length('dbo.TBL_LR_HEAD','pod_station') is null alter table dbo.[TBL_LR_HEAD] add [pod_station] int null;
if col_length('dbo.TBL_LR_HEAD','PolicyNo') is null alter table dbo.[TBL_LR_HEAD] add [PolicyNo] nvarchar(300) null;
if col_length('dbo.TBL_LR_HEAD','PolicyValidupToDate') is null alter table dbo.[TBL_LR_HEAD] add [PolicyValidupToDate] datetime null;
if col_length('dbo.TBL_LR_HEAD','receiver_name') is null alter table dbo.[TBL_LR_HEAD] add [receiver_name] varchar(50) null;
if col_length('dbo.TBL_LR_HEAD','ReturnGCRowId') is null alter table dbo.[TBL_LR_HEAD] add [ReturnGCRowId] int null;
if col_length('dbo.TBL_LR_HEAD','revised_schedule_date') is null alter table dbo.[TBL_LR_HEAD] add [revised_schedule_date] datetime null;
if col_length('dbo.TBL_LR_HEAD','route') is null alter table dbo.[TBL_LR_HEAD] add [route] varchar(100) null;
if col_length('dbo.TBL_LR_HEAD','tarrif_type2App_elm') is null alter table dbo.[TBL_LR_HEAD] add [tarrif_type2App_elm] int null;
if col_length('dbo.TBL_LR_HEAD','tarriftype_trans2app_elm') is null alter table dbo.[TBL_LR_HEAD] add [tarriftype_trans2app_elm] int null;
if col_length('dbo.TBL_LR_HEAD','TDSPercentage') is null alter table dbo.[TBL_LR_HEAD] add [TDSPercentage] float null;
if col_length('dbo.TBL_LR_HEAD','TempoCellNo') is null alter table dbo.[TBL_LR_HEAD] add [TempoCellNo] nvarchar(50) null;
if col_length('dbo.TBL_LR_HEAD','threepl2bus_cust') is null alter table dbo.[TBL_LR_HEAD] add [threepl2bus_cust] int null;
if col_length('dbo.TBL_LR_HEAD','toAddr') is null alter table dbo.[TBL_LR_HEAD] add [toAddr] varchar(max) null;
if col_length('dbo.TBL_LR_HEAD','tolandmark') is null alter table dbo.[TBL_LR_HEAD] add [tolandmark] varchar(400) null;
if col_length('dbo.TBL_LR_HEAD','tomobile_no') is null alter table dbo.[TBL_LR_HEAD] add [tomobile_no] varchar(20) null;
if col_length('dbo.TBL_LR_HEAD','TotalActual_CBM') is null alter table dbo.[TBL_LR_HEAD] add [TotalActual_CBM] real null;
if col_length('dbo.TBL_LR_HEAD','TransactionID') is null alter table dbo.[TBL_LR_HEAD] add [TransactionID] nvarchar(200) null;
if col_length('dbo.TBL_LR_HEAD','transporter2bus_cust') is null alter table dbo.[TBL_LR_HEAD] add [transporter2bus_cust] int null;
if col_length('dbo.TBL_LR_HEAD','updatedate') is null alter table dbo.[TBL_LR_HEAD] add [updatedate] datetime null;
if col_length('dbo.TBL_LR_HEAD','updatedBy') is null alter table dbo.[TBL_LR_HEAD] add [updatedBy] int null;
if col_length('dbo.TBL_ROUTE_MASTER','distance') is null alter table dbo.[TBL_ROUTE_MASTER] add [distance] float null;
if col_length('dbo.TBL_STATE','STATE_ALFA_CODE') is null alter table dbo.[TBL_STATE] add [STATE_ALFA_CODE] varchar(30) null;
if col_length('dbo.TBL_TEMPOSHEET_HEAD','SaveThrAngularPage') is null alter table dbo.[TBL_TEMPOSHEET_HEAD] add [SaveThrAngularPage] int null;
if col_length('dbo.TBL_USER','createdBy') is null alter table dbo.[TBL_USER] add [createdBy] int null;
if col_length('dbo.TBL_USER','createdDate') is null alter table dbo.[TBL_USER] add [createdDate] datetime2(7) null;
if col_length('dbo.TBL_USER','updatedBy') is null alter table dbo.[TBL_USER] add [updatedBy] int null;
if col_length('dbo.TBL_VEHICLE_MASTER','createdBy') is null alter table dbo.[TBL_VEHICLE_MASTER] add [createdBy] int null;
if col_length('dbo.TBL_VEHICLE_MASTER','gps_datetime') is null alter table dbo.[TBL_VEHICLE_MASTER] add [gps_datetime] datetime null;
if col_length('dbo.TBL_VEHICLE_MASTER','location_source') is null alter table dbo.[TBL_VEHICLE_MASTER] add [location_source] varchar(100) null;
if col_length('dbo.TBL_VEHICLE_MASTER','updatedBy') is null alter table dbo.[TBL_VEHICLE_MASTER] add [updatedBy] int null;
if col_length('dbo.TBL_VEHICLE_TYPE','createdBy') is null alter table dbo.[TBL_VEHICLE_TYPE] add [createdBy] int null;
if col_length('dbo.TBL_VEHICLE_TYPE','updatedBy') is null alter table dbo.[TBL_VEHICLE_TYPE] add [updatedBy] int null;
go
