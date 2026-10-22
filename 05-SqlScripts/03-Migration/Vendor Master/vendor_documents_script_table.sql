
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
GO

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vendor_documents',@ColumnName='doctype2applist',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vendor_documents',@ColumnName='doc_no',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vendor_documents',@ColumnName='remark',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vendor_documents',@ColumnName='actual_file_name',@DataType='text',@isnullable=1;