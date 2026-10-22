--ALTER TABLE tbl_VEHICLE_DOCUMENTS
--ADD Doc_No VARCHAR(255);

--ALTER TABLE tbl_VEHICLE_DOCUMENTS
--ADD Doc_Remark VARCHAR(255);


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_VEHICLE_DOCUMENTS', @ColumnName = 'Doc_No', @DataType   = 'varchar(255)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_VEHICLE_DOCUMENTS', @ColumnName = 'Doc_Remark', @DataType   = 'varchar(255)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_VEHICLE_DOCUMENTS', @ColumnName = 'img_extension', @DataType   = 'varchar(255)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_VEHICLE_DOCUMENTS', @ColumnName = 'img_name', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_VEHICLE_DOCUMENTS', @ColumnName = 'attachmentid', @DataType   = 'varchar(max)', @IsNullable = 1;
