

IF NOT EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_FUEL_RATE]')
      AND type = N'U'
)
BEGIN
    CREATE TABLE [dbo].[TBL_FUEL_RATE] (
        [row_id] INT NOT NULL,
        [fuel_type2app_elm] INT NULL,
        [month] INT NULL,
		[year] INT NULL,
		[rate] FLOAT NULL,
		[from_date] DATETIME ,
		[to_date] DATETIME,
		[create_date] DATETIME ,
		[modify_date] DATETIME ,
		[create_user] int,
		[modify_user] int,
		[createdIP]  VARCHAR(50),
		[UpdatedIP] VARCHAR(50),
		[create_branch2branch] INT,
		[update_branch2branch] INT

    ) ON [PRIMARY];

    PRINT 'Table TBL_LEDGERS_DEPT created successfully';
END
ELSE
BEGIN
    PRINT 'Table TBL_LEDGERS_DEPT already exists';
END
