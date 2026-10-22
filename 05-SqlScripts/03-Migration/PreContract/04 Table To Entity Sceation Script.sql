DECLARE @TableName NVARCHAR(128) = 'tbl_pre_contract_details'; -- Set your table name here
DECLARE @ClassName NVARCHAR(128) = 'PreContractDetails'; -- Desired class name
DECLARE @SequenceName NVARCHAR(128) = 'seq_' + @TableName; -- Assuming the sequence name pattern
DECLARE @SQL NVARCHAR(MAX) = '';

-- Retrieve the columns and data types from the specified table
SELECT @SQL = @SQL + '    [DBColumn("' + c.name + '")]' + CHAR(13) +
               '    public ' +
               CASE 
                   WHEN t.name IN ('int', 'bigint', 'smallint', 'tinyint') THEN 'int'
                   WHEN t.name IN ('float', 'real') THEN 'float'
                   WHEN t.name IN ('decimal', 'numeric') THEN 'decimal'
                   WHEN t.name IN ('char', 'varchar', 'text') THEN 'string'
                   WHEN t.name IN ('datetime', 'smalldatetime') THEN 'DateTime?'
                   WHEN t.name IN ('bit') THEN 'bool?'
                   ELSE 'object'
               END + 
               ' ' + 
               CASE 
                   WHEN c.name LIKE '%id%' THEN REPLACE(c.name, 'id', 'Id')
                   ELSE REPLACE(c.name, '_', '')
               END +
               ' { get; set; }' + CHAR(13) + CHAR(13)
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID(@TableName)
ORDER BY c.column_id;

-- Construct the full class definition
SET @SQL = 'using System;' + CHAR(13) +
           CHAR(13) +
           '[ObjectInfo(@"db-object: ' + @TableName + '; row-id-seqname: ' + @SequenceName + ';")]' + CHAR(13) +
           'public class ' + @ClassName + ' : BaseDataObject' + CHAR(13) +
           '{' + CHAR(13) +
           @SQL +
           '}' + CHAR(13);

-- Print the generated class definition
PRINT @SQL;
