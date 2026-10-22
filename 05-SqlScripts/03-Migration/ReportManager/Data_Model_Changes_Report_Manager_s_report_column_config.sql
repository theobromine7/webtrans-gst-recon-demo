BEGIN TRAN

DECLARE @PKName NVARCHAR(200)
DECLARE @sql NVARCHAR(MAX)

-- Get Primary Key Name
SELECT @PKName = name
FROM sys.key_constraints
WHERE type = 'PK'
AND parent_object_id = OBJECT_ID('s_report_column_config')

-- Add temp column if not exists
IF COL_LENGTH('s_report_column_config','row_id_temp') IS NULL
BEGIN
    ALTER TABLE s_report_column_config ADD row_id_temp INT
END

-- Copy data using dynamic SQL
SET @sql = 'UPDATE s_report_column_config SET row_id_temp = row_id'
EXEC(@sql)

-- Drop PK if exists
IF @PKName IS NOT NULL
BEGIN
    SET @sql = 'ALTER TABLE s_report_column_config DROP CONSTRAINT ' + @PKName
    EXEC(@sql)
END

-- Drop original identity column
IF COL_LENGTH('s_report_column_config','row_id') IS NOT NULL
BEGIN
    ALTER TABLE s_report_column_config DROP COLUMN row_id
END

-- Rename temp column
EXEC sp_rename 's_report_column_config.row_id_temp','row_id','COLUMN'

-- Make column NOT NULL
ALTER TABLE s_report_column_config ALTER COLUMN row_id INT NOT NULL

-- Recreate PK with same name
IF @PKName IS NOT NULL
BEGIN
    SET @sql = 'ALTER TABLE s_report_column_config ADD CONSTRAINT ' + @PKName + ' PRIMARY KEY (row_id)'
    EXEC(@sql)
END

COMMIT