IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_additional_charge_detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE tbl_additional_charge_detail 
(
    row_id INT Not Null,
    parent2additional_charge_head INT,
    doc_type2doc_type INT,
    doc_row_id INT,
    lr_row_ids VARCHAR(2000),
    charge_head2chrg_head INT,
    cost_center2cost_centres INT,
    amount FLOAT,
    is_billable BIT,
    billable_amount FLOAT,
    IsExcluded BIT 
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','parent2additional_charge_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','doc_type2doc_type','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','doc_row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','lr_row_ids','VARCHAR(2000)',2000;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','charge_head2chrg_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','cost_center2cost_centres','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','is_billable','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','billable_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_detail','IsExcluded','BIT',0;


ALTER TABLE tbl_additional_charge_detail
ALTER COLUMN billable_amount FLOAT NULL;

ALTER TABLE tbl_additional_charge_detail
ALTER COLUMN cost_center2cost_centres INT NULL;



End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'tbl_additional_charge_detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_additional_charge_detail', 
        @sSeqName   = 'seq_additional_charge_detail';

    GRANT UPDATE ON OBJECT::seq_additional_charge_detail TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_additional_charge_detail')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_additional_charge_detail
    ADD CONSTRAINT DF_tbl_additional_charge_detail_ROWID
    DEFAULT (NEXT VALUE FOR seq_additional_charge_detail) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_additional_charge_detail)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_additional_charge_detail;

    SET @sql = 'ALTER SEQUENCE seq_additional_charge_detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO