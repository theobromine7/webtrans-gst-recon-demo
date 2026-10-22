IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TASK_MASTER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE TBL_TASK_MASTER (
	[row_id] [int] NOT NULL,	
    title VARCHAR( max)  NULL,   
	[description] VARCHAR( max)  NULL,
    [hours] FLOAT  NULL,
	cost   FLOAT  NULL,   	
    create_date DATETIME ,
	modify_date DATETIME ,
	create_user INT,
	modify_user INT,
	createdIP  VARCHAR(50),
	UpdatedIP VARCHAR(50),
	createdby_branch INT,
	updatedby_branch INT
	
);
END
GO