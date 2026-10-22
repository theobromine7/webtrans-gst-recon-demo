-- 1. Check if it's a Unique Index and drop it

IF EXISTS (SELECT * FROM sys.indexes 
           WHERE name = 'unique_logical_sql_config1' 
           AND object_id = OBJECT_ID('dbo.s_logical_sql_config'))
BEGIN
    DROP INDEX unique_logical_sql_config1 ON dbo.s_logical_sql_config;
    PRINT 'Unique Index [unique_logical_sql_config1] dropped successfully.';
END

-- 2. Fallback: Check if it's a Constraint and drop it

ELSE IF EXISTS (SELECT * FROM sys.objects 
                WHERE name = 'unique_logical_sql_config1' 
                AND parent_object_id = OBJECT_ID('dbo.s_logical_sql_config')
                AND type = 'UQ')
BEGIN
    ALTER TABLE dbo.s_logical_sql_config DROP CONSTRAINT unique_logical_sql_config1;
    PRINT 'Unique Constraint [unique_logical_sql_config1] dropped successfully.';
END

ELSE
BEGIN
    PRINT 'Object [unique_logical_sql_config1] not found on table s_logical_sql_config.';
END
GO