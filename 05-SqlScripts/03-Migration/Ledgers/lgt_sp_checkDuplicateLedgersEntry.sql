

IF EXISTS ( SELECT 1  FROM sys.objects  WHERE name = 'lgt_sp_checkDuplicateLedgersEntry' AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateLedgersEntry;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_checkDuplicateLedgersEntry]
(   
    @Ledger  VARCHAR(200),
    @RowId       INT = -1
  --  @TDSNature   VARCHAR(200)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(1)
    FROM TBL_LEDGERS L WITH (NOLOCK)
    --INNER JOIN TBL_LEDGERS L WITH (NOLOCK)
      --  ON L.row_id = TN.tds_nature2ledger
    WHERE LTRIM(RTRIM(L.sub_name)) = LTRIM(RTRIM(@Ledger))
     -- AND L.row_id = @LedgerCode
      AND (@RowId = -1 OR  L.row_id<> @RowId);
END
GO
