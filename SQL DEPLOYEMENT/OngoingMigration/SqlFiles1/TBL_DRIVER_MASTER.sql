
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables 
    WHERE name = 'tbl_driver_master'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[tbl_driver_master](
	[row_id] [int] NOT NULL,
	[empl_no] [varchar](50) NULL,
	[name] [varchar](100) NULL,
	[mobile] [varchar](15) NULL,
	[home_phone] [varchar](15) NULL,
	[email] [varchar](100) NULL,
	[address] [varchar](255) NULL,
	[address_line2] [varchar](255) NULL,
	[country] [int] NULL,
	[state] [int] NULL,
	[city] [int] NULL,
	[pincode] [int] NULL,
	[dlno] [varchar](50) NULL,
	[aadhaarno] [varchar](12) NULL,
	[pan_no] [varchar](10) NULL,
	[badge_no] [varchar](20) NULL,
	[license_class] [varchar](20) NULL,
	[license_state] [int] NULL,
	[dl_remarks] [text] NULL,
	[current_trip] [int] NULL,
	[status] [int] NULL,
	[salary] [decimal](10, 2) NULL,
	[salary_type] [int] NULL,
	[leave_date] [date] NULL,
	[bank_account_number] [varchar](30) NULL,
	[bank_ifsc_number] [varchar](20) NULL,
	[bank_name] [varchar](100) NULL,
	[esi_percentage] [decimal](5, 2) NULL,
	[pf_percentage] [decimal](5, 2) NULL,
	[insurance_number] [varchar](50) NULL,
	[esi_number] [varchar](50) NULL,
	[pf_number] [varchar](50) NULL,
	[qualification] [varchar](100) NULL,
	[blood_group] [varchar](5) NULL,
	[languages] [varchar](255) NULL,
	[other_training] [varchar](255) NULL,
	[certificates] [varchar](255) NULL,
	[ref_name] [varchar](100) NULL,
	[ref_phone_number] [varchar](15) NULL,
	[area_pincode] [int] NULL,
	[created_by] [varchar](100) NULL,
	[created_date] [datetime] NULL,
	[created_ip] [varchar](45) NULL,
	[updated_by] [varchar](100) NULL,
	[updated_date] [datetime] NULL,
	[updated_ip] [varchar](45) NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[aadhaarno] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[pan_no] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[dlno] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[badge_no] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON c.default_object_id = dc.object_id
    JOIN sys.tables t 
        ON t.object_id = c.object_id
    WHERE t.name = 'tbl_driver_master'
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_driver_master
    ADD DEFAULT (NEXT VALUE FOR seq_driver_master) FOR row_id;
END
GO


IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON c.default_object_id = dc.object_id
    JOIN sys.tables t 
        ON t.object_id = c.object_id
    WHERE t.name = 'tbl_driver_master'
      AND c.name = 'created_date'
)
BEGIN
    ALTER TABLE dbo.tbl_driver_master
    ADD DEFAULT (GETDATE()) FOR created_date;
END
GO



