 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_COMPONENT_MASTER' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_COMPONENT_MASTER](
        [row_id] INT NOT NULL,
        [name] VARCHAR(100) NULL,
        [description] VARCHAR(255) NULL,
        [NavManuHead] INT NULL,
        [position] INT NULL,
        [IsActive] INT NULL
       
        CONSTRAINT PK_TBL_COMPONENT_MASTER PRIMARY KEY CLUSTERED (row_id)
    );

	--EXEC rwf_sp_create_seq_for_table 
 --       @sTableName = 'TBL_COMPONENT_MASTER',
 --       @sSeqName = 'seq_COMPONENT_MASTER';

 --   GRANT UPDATE ON OBJECT::seq_COMPONENT_MASTER TO PUBLIC;
   
 --   ALTER TABLE [dbo].[TBL_COMPONENT_MASTER] 
 --   ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID  
 --   DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id;
END
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_COMPONENT_MASTER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_COMPONENT_MASTER',
        @sSeqName = 'seq_COMPONENT_MASTER';

    GRANT UPDATE ON OBJECT::seq_COMPONENT_MASTER TO PUBLIC;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.default_constraints dc
        INNER JOIN sys.columns c 
            ON dc.parent_object_id = c.object_id
           AND dc.parent_column_id = c.column_id
        WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_COMPONENT_MASTER')
          AND c.name = 'row_id'
          AND dc.name = 'DF_TBL_COMPONENT_MASTER_ROWID'
    )
    BEGIN
        ALTER TABLE [dbo].[TBL_COMPONENT_MASTER] 
        ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID  
        DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id;
    END
END

IF EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_COMPONENT_MASTER' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','name','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','description','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','NavManuHead','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','position','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','IsActive','INT',1;

	IF EXISTS (SELECT 1 FROM TBL_COMPONENT_MASTER)
	BEGIN
	    DECLARE @maxId BIGINT;
	    DECLARE @sql NVARCHAR(MAX);
	
	    SELECT @maxId = MAX(row_id) FROM TBL_COMPONENT_MASTER;
	
	    SET @sql = 'ALTER SEQUENCE seq_COMPONENT_MASTER RESTART WITH ' 
	               + CAST(@maxId + 1 AS VARCHAR(20));
	
	    PRINT @sql;
	    EXEC(@sql);
	END
 
    IF NOT EXISTS (
        SELECT 1 
        FROM sys.default_constraints 
        WHERE name = 'DF_TBL_COMPONENT_MASTER_ROWID'
    )
    BEGIN
        ALTER TABLE [dbo].[TBL_COMPONENT_MASTER] 
        ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID  
        DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id;
    END
END
 

GO