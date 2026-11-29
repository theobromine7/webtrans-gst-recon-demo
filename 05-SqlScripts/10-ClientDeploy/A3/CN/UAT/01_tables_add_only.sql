/* A3UAT - NG framework + CN tables, ADD-ONLY. Generated 2026-10-15 17:30 from WEBTRANS_SWAYAMBHUUAT (working legacy client).
   Creates tables only when missing; never alters existing ones. Safe to re-run. */
set nocount on;
go
if object_id('dbo.s_combo_dialog_config','U') is null
begin
    create table dbo.[s_combo_dialog_config]
    (
    [row_id] int identity(1,1) not null,
    [id] varchar(80) not null,
    [combo_dialog_mode] int not null,
    [is_dual_setup] bit not null,
    [version] int not null,
    [active] bit not null,
    [title] varchar(255) null,
    [is_combo_and_dialog] bit null,
    [core_element_id] varchar(80) null,
    [filter_handler] varchar(255) null,
    [close_Handler] varchar(255) null,
    [user_search_text] varchar(80) null,
    [umbrella_search_text] varchar(80) null,
    [user_search_text_min_size] int not null,
    [go_to_page_no] int null,
    [data_page_size] int null,
    [is_multi_select] bit not null,
    [search_parms] varchar(2000) null,
    [data_view_columns] varchar(8000) not null,
    [method_type] int not null,
    [cs_method_id] varchar(2000) null,
    [sql_query] varchar(8000) not null,
    constraint [PK_s_combo_dialog_config] primary key clustered ([row_id])
    );
    print 'created table s_combo_dialog_config';
end
go
if object_id('dbo.s_legacy_session_data','U') is null
begin
    create table dbo.[s_legacy_session_data]
    (
    [row_id] int identity(1,1) not null,
    [legacy_session_id] varchar(200) null,
    [legacy_session_data] varchar(max) null,
    constraint [PK_s_legacy_session_data] primary key clustered ([row_id])
    );
    print 'created table s_legacy_session_data';
end
go
if object_id('dbo.s_logical_sql_config','U') is null
begin
    create table dbo.[s_logical_sql_config]
    (
    [row_id] int identity(1,1) not null,
    [sql_logical_id] varchar(200) not null,
    [version] int not null,
    [active] bit not null,
    [version_comments] varchar(200) null,
    [sql_actual_name] varchar(200) not null,
    [sql_type] int not null,
    [sql_query] varchar(8000) null,
    [create_date] datetime2(7) not null,
    [modify_date] datetime2(7) not null,
    constraint [PK_s_logical_sql_config] primary key clustered ([row_id])
    );
    print 'created table s_logical_sql_config';
end
go
if object_id('dbo.s_report_column_config','U') is null
begin
    create table dbo.[s_report_column_config]
    (
    [row_id] int identity(1,1) not null,
    [column_config2report] int not null,
    [version] int default ((0)) not null,
    [active] bit not null,
    [column_definations] varchar(8000) not null,
    [report_unique_column] varchar(80) null,
    [comments] varchar(8000) null,
    [create_date] datetime2(7) not null,
    [modify_date] datetime2(7) not null,
    constraint [PK_s_report_column_config] primary key clustered ([row_id])
    );
    print 'created table s_report_column_config';
end
go
if object_id('dbo.s_report_config','U') is null
begin
    create table dbo.[s_report_config]
    (
    [row_id] int identity(1,1) not null,
    [report_id] varchar(200) not null,
    [report_type] int not null,
    [active] bit not null,
    [title] varchar(255) not null,
    [logical_sql_id] varchar(200) not null,
    [pageload_method_name] varchar(200) not null,
    [comments] varchar(8000) null,
    [create_date] datetime2(7) not null,
    [modify_date] datetime2(7) not null,
    constraint [PK_s_report_config] primary key clustered ([row_id])
    );
    print 'created table s_report_config';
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
if object_id('dbo.TBL_CHALLEN_CHARGES_SALES','U') is null
begin
    create table dbo.[TBL_CHALLEN_CHARGES_SALES]
    (
    [row_id] int not null,
    [charges_amount] float null,
    [reserv2] varchar(max) null,
    [reserv3] varchar(100) null,
    [reserv4] int null,
    [chal_charges2charg_head] int null,
    [chal_for2chal_head] int null,
    [reserv5] float null,
    [reserv6] float null,
    [chal_chrg_bp2app_elm] int null,
    [chal_for2challr_head] int null,
    [createdate] datetime2(7) null,
    [updatedate] datetime2(7) null,
    [_f_row_id] int null,
    [_f_obj_id] int null
    );
    print 'created table TBL_CHALLEN_CHARGES_SALES';
end
go
if object_id('dbo.TBL_CHALLEN_DETAILS_SALES','U') is null
begin
    create table dbo.[TBL_CHALLEN_DETAILS_SALES]
    (
    [row_id] int not null,
    [chal_for2chal_head] int null,
    [chal_for2challr_head] int null,
    [TDS] float null,
    [Deduction] float null,
    [BookingAmount] float null,
    [AdditionalCharges] float null,
    [CSAmount] float null,
    [RecievedAmount] float null,
    [Receiver] varchar(250) null,
    [createdate] datetime null,
    [updatedate] datetime null,
    [CGST] float null,
    [SGST] float null,
    [IGST] float null,
    [last_lr_ops_status2app_elm] int null,
    [grand_Total] float null,
    [Discount] float null,
    [_f_obj_id] int null,
    [phn_no] nvarchar(15) null
    );
    print 'created table TBL_CHALLEN_DETAILS_SALES';
end
go
if object_id('dbo.TBL_CHALLEN_HEAD_SALES','U') is null
begin
    create table dbo.[TBL_CHALLEN_HEAD_SALES]
    (
    [row_id] int not null,
    [challen_id] varchar(50) null,
    [create_dt] datetime2(7) null,
    [total_amount] float null,
    [CGST] float null,
    [SGST] float null,
    [IGST] float null,
    [UGST] float null,
    [TDS] float null,
    [Deduction] float null,
    [chal_note] varchar(max) null,
    [chal_status] int null,
    [reserv1] varchar(50) null,
    [reserv2] varchar(50) null,
    [reserv3] int null,
    [reserv4] float null,
    [chal_createdby2branch] int null,
    [chal_createdfor2bus_acc] int null,
    [chal_createdfor2bus_dept] int null,
    [chal_createdby2user] int null,
    [chal_type2app_elm] int null,
    [chal_for2bus_cust] int null,
    [chal_doc_type2app_elm] int null,
    [chal_sale_sub_type] varchar(50) null,
    [old_inv_date] datetime2(7) null,
    [old_inv_num] varchar(25) null,
    [inv_state2app_elm] int null,
    [inv_status2app_elm] int null,
    [inv_tot_amt] float null,
    [vehicle_no] varchar(20) null,
    [veh_ven_wise] int null,
    [inv_vehicle2vehicle] int null,
    [inv_veh_own_type2app_elm] int null,
    [inv_type2app_elm] int null,
    [paid_frm_date] datetime2(7) null,
    [paid_to_date] datetime2(7) null,
    [vendor_bill_no] varchar(100) null,
    [chal_own_inv2bus_cust] int null,
    [vendor_bill_date] datetime2(7) null,
    [is_edit] int null,
    [chal_bp2app_elm] int null,
    [sertaxamt] float null,
    [sertax_pay2app_elm] int null,
    [third_party2bus_cust] int null,
    [challen_head2mathadihead] int null,
    [updatedate] datetime2(7) null,
    [challen_god2godown] int null,
    [pos_id] varchar(150) null,
    [trans_no] varchar(150) null,
    [_f_row_id] int null,
    [_f_obj_id] int null,
    [bill_of_entry] varchar(50) null,
    [hsnsac_no] varchar(20) null,
    [rec_person2contact] int null,
    [upload_path] nvarchar(max) null,
    [IsMailSent] int null,
    [mail_ids] nvarchar(max) null,
    [receiptmode2AppElm] int null,
    [transaction_id] varchar(50) null,
    [transaction_date] date null,
    [bank2Ledger] int null,
    [Total_Received_Amount] float null,
    [isFinal] int null,
    [chal_for2billingState] int null,
    [isSubmitted] int null,
    [grand_Total] float null,
    [discount] float null,
    [IRNNo] varchar(30) null,
    [assigne2contact] int null,
    [webimg] nvarchar(max) null,
    [approvestatus2applist] int null
    );
    print 'created table TBL_CHALLEN_HEAD_SALES';
end
go
if object_id('dbo.TBL_settlement_detail','U') is null
begin
    create table dbo.[TBL_settlement_detail]
    (
    [row_id] int not null,
    [set_for2st_head] int not null,
    [challen2challen_head] int null,
    [lr2lr_head] int null,
    [ops_status2app_elm] int null,
    [payment_status2app_elm] int null,
    [transaction_id] varchar(50) null,
    [transaction_date] date null,
    [bank2Ledger] int null,
    [Total_Received_Amount] float null,
    [createdate] datetime null,
    [TDS] float null,
    [Deduction] float null,
    [DeductionReason] varchar(max) null,
    [CGST] float null,
    [SGST] float null,
    [IGST] float null,
    [CSAMOUNT] float null,
    [set_for2ts_head] int null,
    [settlement_by] int null,
    [ReturnReason] varchar(8000) null,
    [hamali_amount] float null,
    [ddr_amount] float null,
    [chrg_dtls_row_id] int null,
    [additionalcharge] float null,
    [remark] varchar(max) null
    );
    print 'created table TBL_settlement_detail';
end
go
if object_id('dbo.TBL_Settlement_Head','U') is null
begin
    create table dbo.[TBL_Settlement_Head]
    (
    [row_id] int not null,
    [settlement_no] varchar(50) null,
    [create_dt] datetime2(7) null,
    [financialyer2finyear] int null,
    [entry_date] datetime2(7) null,
    [settlement_by] int null,
    [set_createdby2branch] int null,
    [set_createdfor2bus_acc] int null,
    [set_createdfor2bus_dept] int null,
    [set_createdby2user] int null,
    [remark] varchar(150) null,
    [_f_row_id] int null,
    [_f_obj_id] int null,
    [isFinal] int null,
    [payment_status2app_elm] int null,
    [bank2Ledger] int null,
    [transaction_id] varchar(50) null,
    [transaction_date] date null,
    [set_for2bus_cust] int null,
    [set_for2ts_head] int null,
    [SaveThrAngularPage] int null,
    [set2godown] int null
    );
    print 'created table TBL_Settlement_Head';
end
go

