IF OBJECT_ID('dbo.TBL_CHALLEN_DEDUCTION_SALES', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_CHALLEN_DEDUCTION_SALES
    (
        row_id                         INT NOT NULL,
        chal_deduction2chal_head       INT NOT NULL,
        chal_deduction2challr_head     INT NULL,
        deduction2chrg_head            INT NOT NULL,
        deduction_amount               DECIMAL(18, 2) NOT NULL,
        deduction_scope                VARCHAR(10) NOT NULL,
        remark                         VARCHAR(500) NULL,
        createdate                     DATETIME2 NOT NULL CONSTRAINT DF_CHALLEN_DEDUCTION_CREATEDATE DEFAULT (SYSDATETIME()),
        updatedate                     DATETIME2 NULL,
        CONSTRAINT PK_TBL_CHALLEN_DEDUCTION_SALES PRIMARY KEY CLUSTERED (row_id),
        CONSTRAINT CK_CHALLEN_DEDUCTION_AMOUNT CHECK (deduction_amount > 0),
        CONSTRAINT CK_CHALLEN_DEDUCTION_SCOPE CHECK (deduction_scope IN ('LR', 'BILL')),
        CONSTRAINT CK_CHALLEN_DEDUCTION_LR_SCOPE CHECK
        (
            (deduction_scope = 'LR' AND chal_deduction2challr_head IS NOT NULL)
            OR (deduction_scope = 'BILL' AND chal_deduction2challr_head IS NULL)
        )
    );

    CREATE INDEX IX_CHALLEN_DEDUCTION_PARENT
        ON dbo.TBL_CHALLEN_DEDUCTION_SALES (chal_deduction2chal_head);
END;
GO

IF COL_LENGTH('dbo.TBL_CHALLEN_DEDUCTION_SALES', 'remark') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_CHALLEN_DEDUCTION_SALES
        ADD remark VARCHAR(500) NULL;
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_CHALLEN_DEDUCTION_SALES')
BEGIN
    EXEC rwf_sp_create_seq_for_table
        @sTableName = 'TBL_CHALLEN_DEDUCTION_SALES',
        @sSeqName = 'seq_CHALLEN_DEDUCTION_SALES';
    GRANT UPDATE ON OBJECT::seq_CHALLEN_DEDUCTION_SALES TO PUBLIC;
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints dc
    INNER JOIN sys.columns c
        ON c.object_id = dc.parent_object_id
       AND c.column_id = dc.parent_column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHALLEN_DEDUCTION_SALES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHALLEN_DEDUCTION_SALES
        ADD CONSTRAINT DF_TBL_CHALLEN_DEDUCTION_SALES_ROWID
        DEFAULT (NEXT VALUE FOR seq_CHALLEN_DEDUCTION_SALES) FOR row_id;
END;
GO
