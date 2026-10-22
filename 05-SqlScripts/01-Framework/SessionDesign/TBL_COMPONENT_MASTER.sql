--CREATE TABLE TBL_COMPONENT_MASTER
--(
-- row_id int primary key,
-- name varchar(100),
-- description varchar (255),
-- NavManuHead int Null,
-- IsActive bit Null
--);
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_COMPONENT_MASTER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_COMPONENT_MASTER]
    (
        row_id INT PRIMARY KEY,
        name VARCHAR(100),
        description VARCHAR(255),
        NavManuHead INT NULL,
        IsActive BIT NULL
    );
END
GO


EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_COMPONENT_MASTER', @ColumnName = 'NavManuHead',              @DataType = 'int',  @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_COMPONENT_MASTER', @ColumnName = 'IsActive',              @DataType = 'bit',  @IsNullable = 1;
