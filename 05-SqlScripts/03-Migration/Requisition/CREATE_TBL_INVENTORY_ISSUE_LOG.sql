
IF NOT EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'TBL_INVENTORY_ISSUE_LOG'
      AND type = 'U'
)
BEGIN
    CREATE TABLE TBL_INVENTORY_ISSUE_LOG
    (
        row_id              BIGINT IDENTITY(1,1) PRIMARY KEY,

        inventory_row_id    BIGINT NOT NULL,   -- TBL_INVENTORY.row_id
        part_id             BIGINT NOT NULL,   -- stock_det2item_master
        req_detail_row_id   BIGINT NOT NULL,   -- TBL_REQUISITION_DETAILS.row_id

        issued_qty          DECIMAL(18,2) NOT NULL,

        created_date        DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
        created_by          BIGINT NULL
    );
END
GO

CREATE INDEX IX_INVLOG_REQDET
ON TBL_INVENTORY_ISSUE_LOG (req_detail_row_id);

CREATE INDEX IX_INVLOG_PART
ON TBL_INVENTORY_ISSUE_LOG (part_id);
