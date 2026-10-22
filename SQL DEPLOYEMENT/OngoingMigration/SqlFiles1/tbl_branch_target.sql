
IF NOT EXISTS ( SELECT 1 FROM sys.objects WHERE name = 'tbl_branch_target' AND type = 'U')

BEGIN
    CREATE TABLE tbl_branch_target
    (
        [row_id]               INT PRIMARY KEY,
        [branch2branch] INT,
        [month]                INT,
        [year]                 INT,
        [amount]               DECIMAL(18, 2),
        [create_date]          DATETIME,
    );
END




