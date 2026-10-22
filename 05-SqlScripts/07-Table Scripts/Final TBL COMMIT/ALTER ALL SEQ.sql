DECLARE @TableName  NVARCHAR(256);
DECLARE @ColumnName NVARCHAR(256);
DECLARE @Sequence   NVARCHAR(256);
DECLARE @MaxId      BIGINT;
DECLARE @SQL        NVARCHAR(MAX);
DECLARE @DataType   NVARCHAR(128);

DECLARE seq_cursor CURSOR FOR 
SELECT 
    t.name AS TableName, 
    c.name AS ColumnName,
    s.name AS SequenceName,
    tp.name AS DataType
FROM sys.sequences s
JOIN sys.tables t ON s.name LIKE '%' + t.name + '%'
JOIN sys.columns c ON t.object_id = c.object_id
JOIN sys.types tp ON c.user_type_id = tp.user_type_id
WHERE c.name LIKE '%id%' 
  AND tp.name IN ('bigint', 'int', 'smallint', 'tinyint', 'decimal', 'numeric'); -- Only numeric types

OPEN seq_cursor;
FETCH NEXT FROM seq_cursor INTO @TableName, @ColumnName, @Sequence, @DataType;

WHILE @@FETCH_STATUS = 0
BEGIN
    BEGIN TRY
        -- Use TRY_CONVERT to safely handle the ID
        SET @SQL = N'SELECT @maxOut = CAST(MAX(' + QUOTENAME(@ColumnName) + N') AS BIGINT) FROM ' + QUOTENAME(@TableName);
        EXEC sp_executesql @SQL, N'@maxOut BIGINT OUTPUT', @maxOut = @MaxId OUTPUT;

        SET @MaxId = ISNULL(@MaxId, 0) + 1;
        
        SET @SQL = N'ALTER SEQUENCE ' + QUOTENAME(@Sequence) + N' RESTART WITH ' + CAST(@MaxId AS NVARCHAR(20));
        EXEC sp_executesql @SQL;

        PRINT 'Successfully updated ' + @Sequence + ' to ' + CAST(@MaxId AS NVARCHAR(20));
    END TRY
    BEGIN CATCH
        PRINT 'Error updating ' + @Sequence + ': ' + ERROR_MESSAGE();
    END CATCH

    FETCH NEXT FROM seq_cursor INTO @TableName, @ColumnName, @Sequence, @DataType;
END

CLOSE seq_cursor;
DEALLOCATE seq_cursor;

--- FINAL SUMMARY REPORT ---
SELECT 
    t.name AS [Table Name],
    s.name AS [Sequence Name],
    CAST(s.current_value AS BIGINT) AS [Current Counter Value],
    s.last_used_value AS [Last Value Used]
FROM sys.sequences s
LEFT JOIN sys.tables t ON s.name LIKE '%' + t.name + '%'
ORDER BY t.name;


  SELECT name AS SequenceName, schema_name(schema_id) AS SchemaName, 
       start_value, increment, current_value 
FROM sys.sequences  