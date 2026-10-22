-------- old common tbl ---------
------ NOT TO BE USED NOW ---------
--IF NOT EXISTS (
--    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME' AND schema_id = SCHEMA_ID('dbo')
--)
--BEGIN
-- CREATE TABLE [dbo].[TBL_NUM_SCHEME](
--	[row_id] [int] IDENTITY(1,1) NOT NULL,
--	[dept2dept] [int] NULL,
--	[ComponentName] [varchar](20) NOT NULL,
--	[Company] [int] NULL,
--	[DepartmentCode] [varchar](10) NOT NULL,
--	[branch2branch] [int] NULL,
--	[FinancialYear] [varchar](10) NOT NULL,
--	[LastSequence] [int] NULL,
--	[Remark] [varchar](50) NULL
	
--) ON [PRIMARY]
--END 
--GO





--------------- NEW TBL'S TO BE USED FOR EACH DOC -----------

 ----------------INDENT------------------------------
 IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_INDENT' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_INDENT](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO


----------------LR------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_LR' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_LR](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO



----------------LHS------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_LHS' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_LHS](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------TRIP------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_TRIP' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_TRIP](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------LAR------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_LAR' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_LAR](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO


----------------PO------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_PO' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_PO](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------GRN------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_GRN' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_GRN](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------GRN------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_BILL_FWD' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_BILL_FWD](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO
----------------POD Forwarding------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_PODFWD' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_PODFWD](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO


IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_AssetRepair' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_AssetRepair](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_AssetTransfer' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_AssetTransfer](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]
END
GO


IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_JOBCARD' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_JOBCARD](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]

END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_REQUISITION' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_REQUISITION](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]

END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_AssetAllocation' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_AssetAllocation](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]

END
GO

----------------POD Submission------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_PODSUB' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_PODSUB](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------TYRE------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_TYRE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_TYRE](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO




---------------StockTransfer------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_STOCKTRANSFER' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_STOCKTRANSFER](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END

GO

IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_AssetRepairReceive' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_AssetRepairReceive](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State] [int] NULL,
	[Trip2Trip] [int] NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]
END

GO

----------------BATTERY------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_BATTERY' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_BATTERY](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------POD------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_PODENTRY' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_PODENTRY](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO


---------------OTCINWARD------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_OTCINWARD' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_OTCINWARD](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END

GO

---------------------BILLFORWARDING---------------------------------


IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_BILLFWD' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_BILLFWD](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END

GO





----------------ADDITIONAL CHARGES------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_ADDITIONALCHARGES' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_ADDITIONALCHARGES](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

--------------------    Mathadi Entry ---------------------------------

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_MATHADI' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_MATHADI](
    [row_id] [int] IDENTITY(1,1) NOT NULL,
    [dept2dept] [int] NULL,
    [ComponentName] [varchar](20) NOT NULL,
    [Company] [int] NULL,
    [DepartmentCode] [varchar](10) NOT NULL,
    [branch2branch] [int] NULL,
    [State2State]  [int] NULL,
    [Trip2Trip] [int]  NULL,
    [FinancialYear] [varchar](10) NOT NULL,
    [LastSequence] [int] NULL,
    [Remark] [varchar](50)  NULL
) ON [PRIMARY]
END
GO

----------------TRIPCLOSING------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_TRIPCLOSING' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_TRIPCLOSING](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]
END
GO

----------------TRIPEXPENSE------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_TRIPEXPENSE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].TBL_NUM_SCHEME_TRIPEXPENSE(
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
) ON [PRIMARY]
END
GO


----------------Repair Receive------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_REPAIRRECEIVE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_REPAIRRECEIVE](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO

----------------FIRSTMILE------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_NUM_SCHEME_FIRSTMILE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_NUM_SCHEME_FIRSTMILE](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[dept2dept] [int] NULL,
	[ComponentName] [varchar](20) NOT NULL,
	[Company] [int] NULL,
	[DepartmentCode] [varchar](10) NOT NULL,
	[branch2branch] [int] NULL,
	[State2State]  [int] NULL,
	[Trip2Trip] [int]  NULL,
	[FinancialYear] [varchar](10) NOT NULL,
	[LastSequence] [int] NULL,
	[Remark] [varchar](50) NULL
	
) ON [PRIMARY]
END
GO