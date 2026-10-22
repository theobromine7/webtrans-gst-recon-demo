IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE name = 'lgt_sp_AddColumnIfNotExists' AND type = 'P'
)
    DROP PROCEDURE lgt_sp_AddColumnIfNotExists;
GO
--    EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lhs_head', @ColumnName = 'lhs_stationary_num', @DataType   = 'varchar(50)', @IsNullable = 1;

CREATE OR ALTER PROCEDURE lgt_sp_AddColumnIfNotExists
(
    @TableName  SYSNAME,
    @ColumnName SYSNAME,
    @DataType   VARCHAR(100),
    @IsNullable BIT
)
AS
BEGIN

    SET NOCOUNT ON;

    DECLARE 
        @CurrentType VARCHAR(100),
        @CurrentNullable BIT,
        @Sql NVARCHAR(MAX),
        @ObjectId INT

    -------------------------------------------------------
    -- Check table exists
    -------------------------------------------------------
    SELECT @ObjectId = OBJECT_ID(@TableName)

    IF @ObjectId IS NULL
    BEGIN
        PRINT 'Table [' + @TableName + '] does not exist.'
        RETURN
    END

    -------------------------------------------------------
    -- Check column exists
    -------------------------------------------------------
    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.columns
        WHERE object_id = @ObjectId
        AND name = @ColumnName
    )
    BEGIN

        SET @Sql = 'ALTER TABLE ' + QUOTENAME(@TableName) +
                   ' ADD ' + QUOTENAME(@ColumnName) + ' ' + @DataType +
                   CASE WHEN @IsNullable = 1 THEN ' NULL' ELSE ' NOT NULL' END

        EXEC sp_executesql @Sql

        PRINT 'Column [' + @ColumnName + '] added successfully in table [' + @TableName + '].'
        RETURN

    END

    -------------------------------------------------------
    -- Column exists --> get datatype
    -------------------------------------------------------
    SELECT 
        @CurrentType =
            CASE 
                WHEN t.name IN ('varchar','char','nvarchar','nchar')
                    THEN t.name + '(' + 
                         CASE WHEN c.max_length = -1 
                              THEN 'MAX'
                              ELSE CAST(c.max_length AS VARCHAR)
                         END + ')'

                WHEN t.name IN ('decimal','numeric')
                    THEN t.name + '(' +
                         CAST(c.precision AS VARCHAR) + ',' +
                         CAST(c.scale AS VARCHAR) + ')'

                ELSE t.name
            END,

        @CurrentNullable = c.is_nullable

    FROM sys.columns c
    JOIN sys.types t
        ON c.user_type_id = t.user_type_id
    WHERE c.object_id = @ObjectId
    AND c.name = @ColumnName


    -------------------------------------------------------
    -- Compare datatype and nullability
    -------------------------------------------------------
    IF LOWER(@CurrentType) <> LOWER(@DataType)
       OR @CurrentNullable <> @IsNullable
    BEGIN

        SET @Sql = 'ALTER TABLE ' + QUOTENAME(@TableName) +
                   ' ALTER COLUMN ' + QUOTENAME(@ColumnName) + ' ' + @DataType +
                   CASE WHEN @IsNullable = 1 THEN ' NULL' ELSE ' NOT NULL' END

        EXEC sp_executesql @Sql

        PRINT 'Column [' + @ColumnName + '] altered successfully in table [' + @TableName + '].'
    END
    ELSE
    BEGIN
        PRINT 'Column [' + @ColumnName + '] already exists with same datatype and nullability.'
    END

END