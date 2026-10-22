IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE name = 'lgt_sp_AddMultiColumnIfNotExists' AND type = 'P'
)
    DROP PROCEDURE lgt_sp_AddMultiColumnIfNotExists;
GO

CREATE PROCEDURE lgt_sp_AddMultiColumnIfNotExists
(
    @TableName SYSNAME,
    @OtherFields NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate table
    IF OBJECT_ID(@TableName, 'U') IS NULL
    BEGIN
        PRINT 'Table [' + @TableName + '] does not exist.';
        RETURN;
    END

    DECLARE 
        @ColumnName SYSNAME,
        @DataType VARCHAR(100),
        @IsNullable BIT,
        @Sql NVARCHAR(MAX);

    DECLARE cur CURSOR FAST_FORWARD FOR
        SELECT
            PARSENAME(REPLACE(value, '|', '.'), 3) AS ColumnName,
            PARSENAME(REPLACE(value, '|', '.'), 2) AS DataType,
            TRY_CONVERT(BIT, PARSENAME(REPLACE(value, '|', '.'), 1)) AS IsNullable
        FROM STRING_SPLIT(@OtherFields, ';')
        WHERE LTRIM(RTRIM(value)) <> '';

    OPEN cur;
    FETCH NEXT FROM cur INTO @ColumnName, @DataType, @IsNullable;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM sys.columns
            WHERE object_id = OBJECT_ID(@TableName)
              AND name = @ColumnName
        )
        BEGIN
            SET @Sql = N'
                ALTER TABLE ' + QUOTENAME(@TableName) +
                N' ADD ' + QUOTENAME(@ColumnName) + N' ' + @DataType +
                CASE WHEN @IsNullable = 1 THEN N' NULL' ELSE N' NOT NULL' END;

            EXEC sp_executesql @Sql;

            PRINT ' ' + @ColumnName + ' Added in ' + @TableName + '';
        END
        ELSE
        BEGIN
            PRINT ' ' + @ColumnName + ' already exists  in ' + @TableName + '';
        END

        FETCH NEXT FROM cur INTO @ColumnName, @DataType, @IsNullable;
    END

    CLOSE cur;
    DEALLOCATE cur;
END
GO


--EXEC lgt_sp_AddMultiColumnIfNotExists
--    @TableName = 'tbl_lhs_head',
--    @OtherFields = '
--        lhs_stationary_num|varchar(50)|1;
--        lhsremark|varchar(50)|1;
--        lhs2lhs|int|1;';

