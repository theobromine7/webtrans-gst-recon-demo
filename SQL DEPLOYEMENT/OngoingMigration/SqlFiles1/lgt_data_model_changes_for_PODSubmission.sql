

IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE object_id = OBJECT_ID('tbl_pod_submission_head')
      AND name = 'pod_submission_no'
      AND is_nullable = 0
)
BEGIN
    ALTER TABLE tbl_pod_submission_head
    ALTER COLUMN pod_submission_no VARCHAR(50) NULL;
END
GO