IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_BUS_ACC'
      AND schema_id = SCHEMA_ID('dbo')
)
Begin
CREATE TABLE TBL_BUS_ACC
(
    row_id INT Not Null,
    name VARCHAR(50),
    bus_ac_id VARCHAR(30),
    note TEXT,
    web_address VARCHAR(50),
    is_parent INT,
    svc_tax_no VARCHAR(50),
    tan VARCHAR(50),
    pan VARCHAR(50),
    phone_nos VARCHAR(50),
    cell_no VARCHAR(50),
    email_id VARCHAR(50),
    credit_period INT,
    account2primary_addr INT,
    account_billing2address INT,
    account_type2app_elm INT,
    account_status2app_elm INT,
    lr_charges2chrg_tmpl INT,
    lr_taxes2tax_tmpl INT,
    lhs_charges2chrg_tmpl INT,
    lhs_taxes2tax_tmpl INT,
    coll_charges2chrg_tmpl INT,
    ldm_charges2chrg_tmpl INT,
    autorefresh INT,
    sales_inv_taxes2tax_tmpl INT,
    purch_inv_taxes2tax_tmpl INT,
    acc_rec_taxes2tax_tmpl INT,
    coll_taxes2tax_tmpl INT,
    ldm_taxes2tax_tmpl INT,
    is_selfcontarct INT,
    cft FLOAT,
    is_invoice_no_amt INT,
    ts_pcharges2chrg_tmpl INT,
    ts_scharges2chrg_tmpl INT,
    is_apply_gst INT,
    transporter_id INT,
    GSTCategory INT,
    InvoiceNumberSchema INT,
    address NVARCHAR(600),
    gstin NVARCHAR(600),
    terms NTEXT,
    Company_id NVARCHAR(100)
);
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_ACC',@ColumnName='gstin',@DataType = 'NVARCHAR(600)',@isnullable = 1;
End