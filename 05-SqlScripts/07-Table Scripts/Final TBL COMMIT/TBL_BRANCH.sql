---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_BRANCH' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    
CREATE TABLE [dbo].[TBL_BRANCH](
	[row_id] [int] NOT NULL,
	[branch_id] [varchar](50) NULL,
	[branch_name] [varchar](100) NULL,
	[note] [varchar](150) NULL,
	[branch2bus_acc] [int] NULL,
	[br_primary_add2address] [int] NULL,
	[branch_type2app_elm] [int] NULL,
	[branch_status2app_elm] [int] NULL,
	[branch_region2region] [int] NULL,
	[rep_branch2branch] [int] NULL,
	[agency2bus_cust] [int] NULL,
	[branches2ledgers] [int] NULL,
	[hub_status] [bit] NULL,
	[booking_phone_no] [varchar](150) NULL,
	[delivery_phone_no] [varchar](150) NULL,
	[email_id] [varchar](150) NULL,
	[createdate] [datetime2](7) NULL,
	[updatedate] [datetime2](7) NULL,
	[offline] [bit] NULL,
	[localpath] [varchar](150) NULL,
	[onlinepath] [varchar](150) NULL,
	[hubontime] [int] NULL,
	[printflg] [int] NULL,
	[franchiselock] [bit] NULL,
	[odakm] [int] NULL,
	[odaweigth] [int] NULL,
	[isfmbranch] [bit] NULL,
	[fm_branch2branch] [int] NULL,
	[saleodakm] [int] NULL,
	[saleodaweight] [int] NULL,
	[pos_id] [varchar](150) NULL,
	[delivery_agency2bus_cust] [int] NULL,
	[booking_agencyper] [float] NULL,
	[delivery_agencyper] [float] NULL,
	[IsGSTVerificationRequired] [bit] NULL,
	[latitude] [float] NULL,
	[longitude] [float] NULL,
	[is_online_print] [bit] NULL,
	[branches2ledgersBank] [int] NULL,
 CONSTRAINT [PK_tbl_branch] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS (EXACT DATATYPES)
    ---------------------------------------------------------
    
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch_id','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch_name','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','note','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch2bus_acc','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','br_primary_add2address','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch_type2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch_status2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branch_region2region','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','rep_branch2branch','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','agency2bus_cust','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branches2ledgers','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','hub_status','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','booking_phone_no','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','delivery_phone_no','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','email_id','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','createdate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','updatedate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','offline','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','localpath','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','onlinepath','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','hubontime','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','printflg','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','franchiselock','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','odakm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','odaweigth','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','isfmbranch','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','fm_branch2branch','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','saleodakm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','saleodaweight','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','pos_id','VARCHAR(150)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','delivery_agency2bus_cust','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','booking_agencyper','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','delivery_agencyper','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','IsGSTVerificationRequired','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','latitude','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','longitude','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','is_online_print','BIT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_BRANCH','branches2ledgersBank','INT',1;
END
GO


---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_branch'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_BRANCH', 
        @sSeqName   = 'seq_branch';

    GRANT UPDATE ON OBJECT::seq_branch TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_BRANCH')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_BRANCH
    ADD CONSTRAINT DF_TBL_BRANCH_ROWID
    DEFAULT (NEXT VALUE FOR seq_branch) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM dbo.TBL_BRANCH)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_BRANCH;

    SET @sql = 'ALTER SEQUENCE seq_branch RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO