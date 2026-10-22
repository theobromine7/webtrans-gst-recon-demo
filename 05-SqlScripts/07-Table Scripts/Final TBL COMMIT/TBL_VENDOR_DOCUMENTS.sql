IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_vendor_documents'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_vendor_documents] (
row_id int Not Null , 
documents2party int Null , 
attachmentid text Null,
img_name text Null,
img_extension varchar(255) Null,
Doc_No varchar(255) Null
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','documents2party','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','doctype2applist','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','doc_no','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','remark','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','actual_file_name','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','attachmentid','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','img_name','text',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','img_extension','varchar(255)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_vendor_documents','Doc_No','varchar(255)',1;
END
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_vendor_documents'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_vendor_documents', 
        @sSeqName   = 'seq_vendor_documents';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_vendor_documents')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_vendor_documents
    ADD CONSTRAINT DF_tbl_vendor_documents_ROWID
    DEFAULT (NEXT VALUE FOR seq_vendor_documents) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_vendor_documents)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_vendor_documents;

    SET @sql = 'ALTER SEQUENCE seq_vendor_documents RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO