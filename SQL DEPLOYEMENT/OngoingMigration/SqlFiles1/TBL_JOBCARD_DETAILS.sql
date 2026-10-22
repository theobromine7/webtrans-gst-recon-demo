IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_JOBCARD_DETAILS'
     
)
BEGIN
CREATE TABLE TBL_JOBCARD_DETAILS (
   [row_id] [int] NOT NULL,
	[jobcard2head] [int] NOT NULL,
	[service_job_type] [bigint] NOT NULL,
	[service_subjobs] [nvarchar](max) NULL,
	[remarks] [nvarchar](max) NULL,
	[Hours] [decimal](10, 2) NULL,
	[LabourCharge] [decimal](18, 2) NULL,
	[IsBillable] [bit] NULL,
   
);
END

