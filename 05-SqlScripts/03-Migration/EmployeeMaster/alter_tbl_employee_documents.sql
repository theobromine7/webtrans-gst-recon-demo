--ALTER TABLE tbl_employee_documents
--ADD Doc_No VARCHAR(255);

--ALTER TABLE tbl_employee_documents
--ADD Doc_Remark VARCHAR(255);
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_employee_documents', @ColumnName = 'Doc_Remark', @DataType   = 'varchar(255)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_employee_documents', @ColumnName = 'Doc_No', @DataType   = 'varchar(255)', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_employee_documents', @ColumnName = 'img_extension', @DataType   = 'varchar(255)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_employee_documents', @ColumnName = 'img_name', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_employee_documents', @ColumnName = 'attachmentid', @DataType   = 'varchar(max)', @IsNullable = 1;