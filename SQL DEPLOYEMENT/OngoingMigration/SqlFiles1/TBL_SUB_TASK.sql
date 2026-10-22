IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_SUB_TASK'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE TBL_SUB_TASK (
	[row_id] [int] NOT NULL,
	[sub2taskMaster] INT ,
    title VARCHAR( max)  NULL,   
	[description] VARCHAR( max)  NULL,
    [hours] FLOAT  NULL,
	cost   FLOAT  NULL	
  
);

END
GO
