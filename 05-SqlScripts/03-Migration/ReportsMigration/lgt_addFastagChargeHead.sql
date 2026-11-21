SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @FastagChargeHeadRowId INT;
    DECLARE @FastagExpenseLedgerRowId INT;
    DECLARE @FastagCount INT;
    DECLARE @InsertedChargeHead TABLE (row_id INT NOT NULL);

    SELECT @FastagCount = COUNT(*)
    FROM dbo.TBL_CHRG_HEAD WITH (UPDLOCK, HOLDLOCK)
    WHERE UPPER(LTRIM(RTRIM(title))) = 'FASTAG';

    IF @FastagCount > 1
        THROW 51020, 'Multiple Fastag charge heads exist; resolve them before running this migration.', 1;

    SELECT TOP (1)
        @FastagExpenseLedgerRowId = TRY_CONVERT(INT, def_value)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE UPPER(LTRIM(RTRIM(var_name))) = 'LGT_DEBIT_VEH_FASTTRACK';

    IF ISNULL(@FastagExpenseLedgerRowId, 0) = 0
        THROW 51021, 'LGT_DEBIT_VEH_FASTTRACK must contain the Fastag expense ledger row_id.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.TBL_LEDGERS
        WHERE row_id = @FastagExpenseLedgerRowId
    )
        THROW 51022, 'The configured Fastag expense ledger does not exist in TBL_LEDGERS.', 1;

    IF @FastagCount = 0
    BEGIN
        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_CHRG_HEAD
            WHERE chrg_code = '@FASTAG'
              AND UPPER(LTRIM(RTRIM(title))) <> 'FASTAG'
        )
            THROW 51023, 'Charge code @FASTAG is already assigned to a different charge head.', 1;

        INSERT INTO dbo.TBL_CHRG_HEAD
        (
            row_id,
            title,
            chrg_code,
            income_ledger,
            expens_ledger,
            chrg_income2ledger,
            chrg_expenses2ledger,
            chrg_diff_active,
            IsDedChrg
        )
        OUTPUT inserted.row_id INTO @InsertedChargeHead (row_id)
        VALUES
        (
            NEXT VALUE FOR dbo.seq_CHRG_HEAD,
            'Fastag',
            '@FASTAG',
            NULL,
            NULL,
            NULL,
            @FastagExpenseLedgerRowId,
            0,
            NULL
        );

        SELECT @FastagChargeHeadRowId = row_id
        FROM @InsertedChargeHead;
    END
    ELSE
    BEGIN
        SELECT @FastagChargeHeadRowId = row_id
        FROM dbo.TBL_CHRG_HEAD
        WHERE UPPER(LTRIM(RTRIM(title))) = 'FASTAG';

        UPDATE dbo.TBL_CHRG_HEAD
        SET chrg_expenses2ledger = @FastagExpenseLedgerRowId
        WHERE row_id = @FastagChargeHeadRowId
          AND ISNULL(chrg_expenses2ledger, 0) = 0;
    END;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHRG_TMPL_DEF
        WHERE UPPER(LTRIM(RTRIM(tml_id))) = 'TRIPENTRY'
    )
        THROW 51024, 'The TRIPENTRY charge template was not found.', 1;

    INSERT INTO dbo.TBL_CHRG_TMPL_DET
    (
        row_id,
        chrg_tmpl_det2chrg_tmpl_def,
        chrg_tmpl_det2chrg_head
    )
    SELECT
        NEXT VALUE FOR dbo.seq_CHRG_TMPL_DET,
        template.row_id,
        @FastagChargeHeadRowId
    FROM dbo.TBL_CHRG_TMPL_DEF template
    WHERE UPPER(LTRIM(RTRIM(template.tml_id))) = 'TRIPENTRY'
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_CHRG_TMPL_DET detail
          WHERE detail.chrg_tmpl_det2chrg_tmpl_def = template.row_id
            AND detail.chrg_tmpl_det2chrg_head = @FastagChargeHeadRowId
      );

    COMMIT TRANSACTION;

    SELECT
        row_id,
        title,
        chrg_code,
        income_ledger,
        expens_ledger,
        chrg_income2ledger,
        chrg_expenses2ledger,
        chrg_diff_active,
        IsDedChrg
    FROM dbo.TBL_CHRG_HEAD
    WHERE row_id = @FastagChargeHeadRowId;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
