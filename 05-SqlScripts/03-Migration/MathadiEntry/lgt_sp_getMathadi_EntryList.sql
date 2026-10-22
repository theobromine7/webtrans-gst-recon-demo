IF EXISTS(SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getMathadi_EntryList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getMathadi_EntryList;
END
GO

  --   lgt_sp_getMathadi_EntryList ''

CREATE PROCEDURE lgt_sp_getMathadi_EntryList (
    @sUmbrellaSearchText VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1000 
	m.row_id,
	isnull(m.mathadi_id, '') AS [Mathadi Id],
	m.create_date AS [Created Date],
	isnull(cust.cust_name, '') AS Vendor,
	isnull(m.fromdate, '') AS [From Date],
	isnull(m.todate, '') AS [To Date]
	
       
    FROM TBL_MATHADIHEAD m WITH (NOLOCK)
	LEFT JOIN TBL_BUS_CUST cust ON cust.row_id = m.mathadihead2bus_cust

    WHERE 
        ISNULL(@sUmbrellaSearchText, '') = '' 
        OR m.mathadi_id LIKE '%' + @sUmbrellaSearchText + '%'
    ORDER BY m.row_id DESC;

	

END;
GO




