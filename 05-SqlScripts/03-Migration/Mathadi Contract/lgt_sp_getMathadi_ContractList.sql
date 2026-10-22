IF EXISTS(SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getMathadi_ContractList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getMathadi_ContractList;
END
GO

  --   lgt_sp_getMathadi_ContractList ''

CREATE PROCEDURE lgt_sp_getMathadi_ContractList (
    @sUmbrellaSearchText VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1000 
	m.row_id,
	ISNULL(b.branch_name, '') AS Branch,
	m.create_date AS [Created Date]
       
    FROM TBL_MATHADICNTRHEAD m WITH (NOLOCK)
	LEFT JOIN TBL_BRANCH b ON b.row_id = m.mathadidelbranch2branch

    WHERE 
        ISNULL(@sUmbrellaSearchText, '') = '' 
        OR b.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
    ORDER BY m.row_id DESC;
END;
GO


