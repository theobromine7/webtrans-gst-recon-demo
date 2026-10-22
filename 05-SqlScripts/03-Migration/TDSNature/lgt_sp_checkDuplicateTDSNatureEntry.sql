

IF EXISTS ( SELECT 1  FROM sys.objects  WHERE name = 'lgt_sp_checkDuplicateTDSNatureEntry' AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateTDSNatureEntry;
END
GO

CREATE PROCEDURE lgt_sp_checkDuplicateTDSNatureEntry
(   
    @LedgerCode  INT,
    @RowId       INT = -1,
    @TDSNature   VARCHAR(200)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(1)
    FROM TBL_TDS_NATURE TN WITH (NOLOCK)
    INNER JOIN TBL_LEDGERS L WITH (NOLOCK)
        ON L.row_id = TN.tds_nature2ledger
    WHERE LTRIM(RTRIM(TN.tds_nature)) = LTRIM(RTRIM(@TDSNature))
      AND L.row_id = @LedgerCode
      AND (@RowId = -1 OR TN.row_id <> @RowId);
END
GO
