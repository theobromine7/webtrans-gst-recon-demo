IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE name = 'lgt_sp_AddColumnIfNotExists' AND type = 'P'
)
    DROP PROCEDURE lgt_sp_AddColumnIfNotExists;
GO
--    EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lhs_head', @ColumnName = 'lhs_stationary_num', @DataType   = 'varchar(50)', @IsNullable = 1;
CREATE  PROCEDURE lgt_sp_AddColumnIfNotExists  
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
        @CurrentType VARCHAR(150),  
        @CurrentNullable BIT,  
        @Sql NVARCHAR(MAX),  
        @ObjectId INT  

    -------------------------------------------------------  
    -- Handle schema properly
    -------------------------------------------------------  
    SET @ObjectId = OBJECT_ID(@TableName)

    IF @ObjectId IS NULL  
    BEGIN  
        PRINT 'Table [' + @TableName + '] does not exist.'  
        RETURN  
    END  

    -------------------------------------------------------  
    -- Column NOT EXISTS  ADD
    -------------------------------------------------------  
    --IF NOT EXISTS  
    --(  
    --    SELECT 1  
    --    FROM sys.columns  
    --    WHERE object_id = @ObjectId  
    --    AND name = @ColumnName  
    --)  
    --BEGIN  

    --    SET @Sql = 'ALTER TABLE ' + @TableName +  
    --               ' ADD ' + QUOTENAME(@ColumnName) + ' ' + @DataType +  
    --               CASE WHEN @IsNullable = 1 THEN ' NULL' ELSE ' NOT NULL' END  

    --    EXEC sp_executesql @Sql  

    --    PRINT 'Column [' + @ColumnName + '] added.'  
    --    RETURN  
    --END 
	IF NOT EXISTS  
	(  
	    SELECT 1  
	    FROM sys.columns  
	    WHERE object_id = @ObjectId  
	    AND name = @ColumnName  
	)  
	BEGIN  
	
	    -- Handle NOT NULL safely for existing tables
	    IF @IsNullable = 0
	    BEGIN
	        SET @Sql = 'ALTER TABLE ' + @TableName +
	                   ' ADD ' + QUOTENAME(@ColumnName) + ' ' + @DataType +
	                   ' NOT NULL DEFAULT(0)'
	
	    END
	    ELSE
	    BEGIN
	        SET @Sql = 'ALTER TABLE ' + @TableName +
	                   ' ADD ' + QUOTENAME(@ColumnName) + ' ' + @DataType +
	                   ' NULL'
	    END
	
	    EXEC sp_executesql @Sql  
	
	    PRINT 'Column [' + @ColumnName + '] added.'  
	    RETURN  
	END

    -------------------------------------------------------  
    -- Get existing definition (FIXED LENGTH ISSUE)
    -------------------------------------------------------  
    SELECT   
        @CurrentType =  
            CASE   
                WHEN t.name IN ('nvarchar','nchar')  
                    THEN t.name + '(' +   
                         CASE WHEN c.max_length = -1   
                              THEN 'MAX'  
                              ELSE CAST(c.max_length / 2 AS VARCHAR)  
                         END + ')'  

                WHEN t.name IN ('varchar','char','varbinary')  
                    THEN t.name + '(' +   
                         CASE WHEN c.max_length = -1   
                              THEN 'MAX'  
                              ELSE CAST(c.max_length AS VARCHAR)  
                         END + ')'  

                WHEN t.name IN ('decimal','numeric')  
                    THEN t.name + '(' +  
                         CAST(c.precision AS VARCHAR) + ',' +  
                         CAST(c.scale AS VARCHAR) + ')'  

                WHEN t.name IN ('datetime2','time')  
                    THEN t.name + '(' + CAST(c.scale AS VARCHAR) + ')'  

                ELSE t.name  
            END,  

        @CurrentNullable = c.is_nullable  

    FROM sys.columns c  
    JOIN sys.types t  
        ON c.user_type_id = t.user_type_id  
    WHERE c.object_id = @ObjectId  
    AND c.name = @ColumnName  

    -------------------------------------------------------  
    -- Compare & ALTER if needed
    -------------------------------------------------------  
    IF LOWER(@CurrentType) <> LOWER(@DataType)  
       OR @CurrentNullable <> @IsNullable  
    BEGIN  

        --  Handle NOT NULL safely
        IF @IsNullable = 0  
        BEGIN  
            SET @Sql = 'UPDATE ' + @TableName +  
                       ' SET ' + QUOTENAME(@ColumnName) + ' = ''''  
                       WHERE ' + QUOTENAME(@ColumnName) + ' IS NULL'  

            EXEC sp_executesql @Sql  
        END  

        SET @Sql = 'ALTER TABLE ' + @TableName +  
                   ' ALTER COLUMN ' + QUOTENAME(@ColumnName) + ' ' + @DataType +  
                   CASE WHEN @IsNullable = 1 THEN ' NULL' ELSE ' NOT NULL' END  

			IF EXISTS
			(
			    SELECT 1
			    FROM sys.index_columns ic
			    INNER JOIN sys.columns c
			        ON ic.object_id = c.object_id
			       AND ic.column_id = c.column_id
			    WHERE ic.object_id = @ObjectId
			      AND c.name = @ColumnName
			)
			BEGIN
			    PRINT 'Column [' + @ColumnName + '] has indexes. Skipping ALTER COLUMN.'
			    RETURN
			END
        EXEC sp_executesql @Sql  

        PRINT 'Column [' + @ColumnName + '] altered.'  
    END  
    ELSE  
    BEGIN  
        PRINT 'No change needed for [' + @ColumnName + '].'  
    END  

END
GO