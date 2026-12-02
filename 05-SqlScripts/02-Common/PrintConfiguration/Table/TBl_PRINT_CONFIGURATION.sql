SET NOCOUNT ON;
GO

/* Preserve data from either earlier table name while adopting the required name. */
IF OBJECT_ID(N'dbo.TBl_PRINT_CONFIGURATION', N'U') IS NULL
   AND OBJECT_ID(N'dbo.TBL_PRINT_COFIGURATION', N'U') IS NOT NULL
    EXEC sys.sp_rename N'dbo.TBL_PRINT_COFIGURATION', N'TBl_PRINT_CONFIGURATION';
GO

IF OBJECT_ID(N'dbo.TBl_PRINT_CONFIGURATION', N'U') IS NULL
   AND OBJECT_ID(N'dbo.PRINT_CONFIGURATION', N'U') IS NOT NULL
    EXEC sys.sp_rename N'dbo.PRINT_CONFIGURATION', N'TBl_PRINT_CONFIGURATION';
GO

IF OBJECT_ID(N'dbo.TBl_PRINT_CONFIGURATION', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBl_PRINT_CONFIGURATION
    (
        row_id          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TBl_PRINT_CONFIGURATION PRIMARY KEY,
        component_id    VARCHAR(100) NOT NULL,
        component_name  VARCHAR(200) NOT NULL,
        client_name     VARCHAR(50) NOT NULL,
        html_template   NVARCHAR(MAX) NOT NULL,
        sp_used         SYSNAME NOT NULL,
        active          BIT NOT NULL CONSTRAINT DF_TBl_PRINT_CONFIGURATION_active DEFAULT (1),
        branch_row_id   INT NULL,
        created_by      INT NULL,
        create_date     DATETIME2(7) NOT NULL CONSTRAINT DF_TBl_PRINT_CONFIGURATION_create_date DEFAULT (SYSDATETIME()),
        modified_by     INT NULL,
        modify_date     DATETIME2(7) NOT NULL CONSTRAINT DF_TBl_PRINT_CONFIGURATION_modify_date DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_TBl_PRINT_CONFIGURATION_branch FOREIGN KEY (branch_row_id) REFERENCES dbo.TBL_BRANCH(row_id)
    );
END;
GO

IF COL_LENGTH('dbo.TBl_PRINT_CONFIGURATION', 'client_name') IS NULL
BEGIN
    ALTER TABLE dbo.TBl_PRINT_CONFIGURATION ADD client_name VARCHAR(50) NULL;
    IF COL_LENGTH('dbo.TBl_PRINT_CONFIGURATION', 'client_row_id') IS NOT NULL
        EXEC(N'UPDATE dbo.TBl_PRINT_CONFIGURATION
               SET client_name = CASE WHEN client_row_id IS NULL THEN ''DEFAULT'' ELSE CONVERT(VARCHAR(50), client_row_id) END
               WHERE client_name IS NULL;');
    ELSE
        EXEC(N'UPDATE dbo.TBl_PRINT_CONFIGURATION SET client_name = ''DEFAULT'' WHERE client_name IS NULL;');
END;
GO

UPDATE dbo.TBl_PRINT_CONFIGURATION
SET client_name = UPPER(LTRIM(RTRIM(ISNULL(NULLIF(client_name, ''), 'DEFAULT'))));
GO

DECLARE @IndexName SYSNAME;
DECLARE @DropIndexSql NVARCHAR(500);
DECLARE IndexCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT name FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.TBl_PRINT_CONFIGURATION')
      AND name IN ('UX_PRINT_CONFIGURATION_scope','IX_PRINT_CONFIGURATION_lookup',
                   'UX_TBL_PRINT_COFIGURATION_scope','IX_TBL_PRINT_COFIGURATION_lookup',
                   'UX_TBl_PRINT_CONFIGURATION_scope','IX_TBl_PRINT_CONFIGURATION_lookup');
OPEN IndexCursor;
FETCH NEXT FROM IndexCursor INTO @IndexName;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @DropIndexSql = N'DROP INDEX ' + QUOTENAME(@IndexName) + N' ON dbo.TBl_PRINT_CONFIGURATION;';
    EXEC sys.sp_executesql @DropIndexSql;
    FETCH NEXT FROM IndexCursor INTO @IndexName;
END;
CLOSE IndexCursor;
DEALLOCATE IndexCursor;
GO

IF COL_LENGTH('dbo.TBl_PRINT_CONFIGURATION', 'client_row_id') IS NOT NULL
    ALTER TABLE dbo.TBl_PRINT_CONFIGURATION DROP COLUMN client_row_id;
GO

ALTER TABLE dbo.TBl_PRINT_CONFIGURATION ALTER COLUMN client_name VARCHAR(50) NOT NULL;
GO

CREATE UNIQUE INDEX UX_TBl_PRINT_CONFIGURATION_scope
    ON dbo.TBl_PRINT_CONFIGURATION(component_id, client_name, branch_row_id);
GO

CREATE INDEX IX_TBl_PRINT_CONFIGURATION_lookup
    ON dbo.TBl_PRINT_CONFIGURATION(component_id, client_name, active, branch_row_id)
    INCLUDE (component_name, sp_used, modify_date);
GO
