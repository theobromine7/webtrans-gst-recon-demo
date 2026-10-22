IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_VEHICLE_TYPE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_VEHICLE_TYPE](
	[row_id] [int] NOT NULL,
	[type_id] [varchar](50) NULL,
	[carry_capacity] [int] NULL,
	[length] [float] NULL,
	[widht] [float] NULL,
	[height] [float] NULL,
	[reserve1] [varchar](50) NULL,
	[reserve2] [varchar](50) NULL,
	[reserve3] [int] NULL,
	[reserve4] [float] NULL,
	[reserve5] [datetime2](7) NULL,
	[vehicle_status2app_elm] [int] NULL,
	[tolerance] [float] NULL,
	[matadiwt] [float] NULL,
	[mileage] [float] NULL,
	[rate] [float] NULL,
	[Model] [varchar](200) NULL,
	[Make] [varchar](200) NULL,
	[no_tyre_in_front] [int] NULL,
	[no_tyre_in_rear] [int] NULL,
	[no_tyre_in_centre] [int] NULL,
	[year] [varchar](200) NULL,
 CONSTRAINT [PK_tbl_vehicle_type] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

  PRINT 'Table TBL_VEHICLE_TYPE created successfully.';
end
BEGIN 
PRINT 'Table TBL_VEHICLE_TYPE already exists.';
end
GO

-- Add columns if they do not exist (except row_id)
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'type_id', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'carry_capacity', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'length', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'widht', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'height', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'reserve1', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'reserve2', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'reserve3', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'reserve4', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'reserve5', @DataType = 'DATETIME2(7)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'vehicle_status2app_elm', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'tolerance', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'matadiwt', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'mileage', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'rate', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'Model', @DataType = 'VARCHAR(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'Make', @DataType = 'VARCHAR(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'no_tyre_in_front', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'no_tyre_in_rear', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'no_tyre_in_centre', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_VEHICLE_TYPE', @ColumnName = 'year', @DataType = 'VARCHAR(200)', @IsNullable = 1;
GO


