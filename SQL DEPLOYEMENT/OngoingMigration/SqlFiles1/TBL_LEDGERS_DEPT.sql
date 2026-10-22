
IF NOT EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_LEDGERS_DEPT]')
      AND type = N'U'
)
BEGIN
    CREATE TABLE [dbo].[TBL_LEDGERS_DEPT] (
        [row_id] INT NOT NULL,
        [ledger2ledgers] INT NULL,
        [dept2bus_dept] INT NULL
    ) ON [PRIMARY];

    PRINT 'Table TBL_LEDGERS_DEPT created successfully';
END
ELSE
BEGIN
    PRINT 'Table TBL_LEDGERS_DEPT already exists';
END
