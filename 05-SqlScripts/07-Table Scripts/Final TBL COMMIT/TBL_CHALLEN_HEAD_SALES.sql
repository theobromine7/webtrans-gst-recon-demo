IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_CHALLEN_HEAD_SALES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_CHALLEN_HEAD_SALES](
	[row_id] [int] NOT NULL,
    challen_id VARCHAR(50),
    create_dt DATETIME2,
    total_amount FLOAT,
    CGST FLOAT,
    SGST FLOAT,
    IGST FLOAT,
    UGST FLOAT,
    TDS FLOAT,
    Deduction FLOAT,
    chal_note TEXT,
    chal_status INT,
    reserv1 VARCHAR(50),
    reserv2 VARCHAR(50),
    reserv3 INT,
    reserv4 FLOAT,
    chal_createdby2branch INT,
    chal_createdfor2bus_acc INT,
    chal_createdfor2bus_dept INT,
    chal_createdby2user INT,
    chal_type2app_elm INT,
    chal_for2bus_cust INT,
    chal_doc_type2app_elm INT,
    chal_sale_sub_type VARCHAR(50),
    old_inv_date DATETIME2,
    old_inv_num VARCHAR(25),
    inv_state2app_elm INT,
    inv_status2app_elm INT,
    inv_tot_amt FLOAT,
    vehicle_no VARCHAR(20),
    veh_ven_wise INT,
    inv_vehicle2vehicle INT,
    inv_veh_own_type2app_elm INT,
    inv_type2app_elm INT,
    paid_frm_date DATETIME2,
    paid_to_date DATETIME2,
    vendor_bill_no VARCHAR(100),
    chal_own_inv2bus_cust INT,
    vendor_bill_date DATETIME2,
    is_edit INT,
    chal_bp2app_elm INT,
    sertaxamt FLOAT,
    sertax_pay2app_elm INT,
    third_party2bus_cust INT,
    challen_head2mathadihead INT,
    updatedate DATETIME2,
    challen_god2godown INT,
    pos_id VARCHAR(150),
    trans_no VARCHAR(150),
    _f_row_id INT,
    _f_obj_id INT,
    bill_of_entry VARCHAR(50),
    hsnsac_no VARCHAR(20),
    rec_person2contact INT,
    upload_path NTEXT,
    IsMailSent INT,
    mail_ids NTEXT,
    receiptmode2AppElm INT,
    transaction_id VARCHAR(50),
    transaction_date DATE,
    bank2Ledger INT,
    Total_Received_Amount FLOAT,
    isFinal INT,
    SaveThrAngularPage INT,
    IRNNo VARCHAR(30),
    discount FLOAT,
    transport_mode2app_elm INT,
    roundup FLOAT,
    chal_for2billingState INT,
    isSubmitted INT,
    grand_Total FLOAT,
    cgstPEr FLOAT,
    SgstPEr FLOAT,
    IgstPEr FLOAT,
    issez INT,
    webimg NTEXT,
    assigne2contact INT,
    approvestatus2applist INT,
    is_aux INT,
    bill_fwd_status2app_list INT,
    bill_sub_status2app_list INT,
    attachment_id INT,
    updated_by2user INT,
    updated_date DATETIME,
    UgstPEr FLOAT,
    UgstPr DECIMAL(20,2),
    gst2gst_tax_dtls INT,
    bill_currunt_branch INT CONSTRAINT [PK_tbl_challen_head_sales] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','challen_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','create_dt','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','total_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','CGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','SGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','IGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','UGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','TDS','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','Deduction','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_note','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_status','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','reserv1','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','reserv2','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','reserv3','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','reserv4','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_createdby2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_createdfor2bus_acc','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_createdfor2bus_dept','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_createdby2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_for2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_doc_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_sale_sub_type','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','old_inv_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','old_inv_num','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_state2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_status2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_tot_amt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','vehicle_no','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','veh_ven_wise','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_vehicle2vehicle','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_veh_own_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','inv_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','paid_frm_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','paid_to_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','vendor_bill_no','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_own_inv2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','vendor_bill_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','is_edit','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_bp2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','sertaxamt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','sertax_pay2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','third_party2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','challen_head2mathadihead','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','updatedate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','challen_god2godown','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','pos_id','VARCHAR(150)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','trans_no','VARCHAR(150)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','_f_row_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','_f_obj_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','bill_of_entry','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','hsnsac_no','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','rec_person2contact','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','upload_path','NTEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','IsMailSent','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','mail_ids','NTEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','receiptmode2AppElm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','transaction_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','transaction_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','bank2Ledger','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','Total_Received_Amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','isFinal','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','SaveThrAngularPage','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','IRNNo','VARCHAR(30)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','discount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','transport_mode2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','roundup','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','chal_for2billingState','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','isSubmitted','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','grand_Total','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','cgstPEr','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','SgstPEr','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','IgstPEr','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','issez','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','webimg','NTEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','assigne2contact','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','approvestatus2applist','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','is_aux','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','bill_fwd_status2app_list','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','bill_sub_status2app_list','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','attachment_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','updated_by2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','updated_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','UgstPEr','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','UgstPr','DECIMAL(20,2)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','gst2gst_tax_dtls','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_HEAD_SALES','bill_currunt_branch','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHALLEN_CHARGES_SALES'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHALLEN_HEAD_SALES', 
        @sSeqName   = 'seq_CHALLEN_CHARGES_SALES';

    GRANT UPDATE ON OBJECT::seq_CHALLEN_CHARGES_SALES TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHALLEN_HEAD_SALES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHALLEN_HEAD_SALES
    ADD CONSTRAINT DF_TBL_CHALLEN_HEAD_SALES_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_CHALLEN_HEAD_SALES)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHALLEN_HEAD_SALES;

    SET @sql = 'ALTER SEQUENCE seq_CHALLEN_CHARGES_SALES RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

ALTER TABLE [dbo].[TBL_CHALLEN_HEAD_SALES] ADD  DEFAULT ((0)) FOR [SaveThrAngularPage]
GO


