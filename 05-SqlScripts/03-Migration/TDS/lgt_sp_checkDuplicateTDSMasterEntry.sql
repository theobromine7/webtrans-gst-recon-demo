
IF EXISTS ( SELECT 1  FROM sys.objects  WHERE name = 'lgt_sp_checkDuplicateTDSMasterEntry' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateTDSMasterEntry;
END
GO

CREATE PROCEDURE lgt_sp_checkDuplicateTDSMasterEntry
(
    @Title            VARCHAR(200),
    @CategoryIdCode   INT,
    @RowId            INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(1)
    FROM TBL_TDS_MASTER TM WITH (NOLOCK)
    WHERE 
	  UPPER(LTRIM(RTRIM(TM.title))) = UPPER(LTRIM(RTRIM(@Title)))
      AND TM.category_id = @CategoryIdCode
      AND (@RowId = -1 OR TM.row_id <> @RowId);
	 -- AND TM.tds_master2tds_nature = @TdsNatureCode

END
GO

