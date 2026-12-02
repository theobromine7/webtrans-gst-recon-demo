IF OBJECT_ID('dbo.TBL_RECEIPT_DEDUCTION', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_RECEIPT_DEDUCTION
    (
        row_id                              INT NOT NULL,
        receipt_deduction2receipt_head      INT NOT NULL,
        receipt_deduction2bill_reference    INT NOT NULL,
        receipt_deduction2chrg_head          INT NOT NULL,
        amount                              DECIMAL(18, 2) NOT NULL,
        remarks                             VARCHAR(500) NULL,
        createddate                         DATETIME2 NOT NULL CONSTRAINT DF_RECEIPT_DEDUCTION_CREATEDATE DEFAULT (SYSDATETIME()),
        updateddate                         DATETIME2 NULL,
        CONSTRAINT PK_TBL_RECEIPT_DEDUCTION PRIMARY KEY CLUSTERED (row_id),
        CONSTRAINT CK_RECEIPT_DEDUCTION_AMOUNT CHECK (amount > 0)
    );

    CREATE INDEX IX_RECEIPT_DEDUCTION_PARENT
        ON dbo.TBL_RECEIPT_DEDUCTION(receipt_deduction2receipt_head);
    CREATE INDEX IX_RECEIPT_DEDUCTION_BILL
        ON dbo.TBL_RECEIPT_DEDUCTION(receipt_deduction2bill_reference);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_receipt_deduction')
BEGIN
    EXEC rwf_sp_create_seq_for_table
        @sTableName = 'TBL_RECEIPT_DEDUCTION',
        @sSeqName = 'seq_receipt_deduction';
    GRANT UPDATE ON OBJECT::seq_receipt_deduction TO PUBLIC;
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints dc
    INNER JOIN sys.columns c
        ON c.object_id = dc.parent_object_id
       AND c.column_id = dc.parent_column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_RECEIPT_DEDUCTION')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_RECEIPT_DEDUCTION
        ADD CONSTRAINT DF_TBL_RECEIPT_DEDUCTION_ROWID
        DEFAULT (NEXT VALUE FOR seq_receipt_deduction) FOR row_id;
END;
GO
