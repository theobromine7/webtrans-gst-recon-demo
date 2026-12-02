IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_NUM_SCHEME_TRIPCLOSING'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_NUM_SCHEME_TRIPCLOSING]
    (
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
    ) ON [PRIMARY];
END
GO

IF NOT EXISTS
(
    SELECT 1
    FROM tbl_app_config_var
    WHERE var_name = 'LGT_NUM_SCHEME_TRIPCLOSING'
)
BEGIN
declare @max int;
select @max=MAX(row_id) +1 from tbl_app_config_var;
    INSERT INTO tbl_app_config_var
    (
	row_id,
        var_name,
        datatype,
        scope,
        var_type,
        def_value,
        datatypes2app_elm,
        scope2app_elm,
        var_type2app_elm,
        remark,
        used_in_pgname
    )
    VALUES
    (
	@max,
        'LGT_NUM_SCHEME_TRIPCLOSING',
        0,
        0,
        0,
        '0',
        268435605,
        268435612,
        268435611,
        'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',
        'TRIPCLOSING'
    );
END
ELSE
BEGIN
    UPDATE tbl_app_config_var
    SET used_in_pgname = 'TRIPCLOSING'
    WHERE var_name = 'LGT_NUM_SCHEME_TRIPCLOSING';
END
GO
