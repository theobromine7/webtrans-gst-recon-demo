

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'issue_det2cost_centers'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_DETAIL')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_DETAIL
    ADD issue_det2cost_centers INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'assigneeType'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_HEAD
    ADD assigneeType INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'assignee'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_HEAD
    ADD assignee INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'assignee'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_DETAIL')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_DETAIL
    ADD assignee INT;
END
GO



IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'CreatedBy'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_HEAD
    ADD CreatedBy INT;
END
GO



IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE name = 'remark'
      AND object_id = OBJECT_ID('dbo.TBL_ISSUE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_HEAD
    ADD remark varchar(50);
END
GO