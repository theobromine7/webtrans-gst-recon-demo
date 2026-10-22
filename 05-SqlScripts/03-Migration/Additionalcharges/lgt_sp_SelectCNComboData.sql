IF EXISTS (SELECT 1 FROM sys.all_objects WHERE LOWER(name) = LOWER('lgt_sp_SelectCNComboData') AND type = 'P')
    DROP PROCEDURE lgt_sp_SelectCNComboData;
GO

-- lgt_sp_SelectCNComboData 1000,'%','%%','','268436333','LHS',268435476
-- lgt_sp_SelectCNComboData 1000,'%','%%','','268436333','DRS',268451583
CREATE PROCEDURE lgt_sp_SelectCNComboData(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),   
    @sExcludeRowIds VARCHAR(2000),      
    @nLoginBranch INT,
    @sDocType VARCHAR(10),
	@nSelectedLHSRowId Int
)
AS
BEGIN TRY
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT, @sCustomErrMsg VARCHAR(255) = '';

 DECLARE @CNList TABLE (
        CNNo VARCHAR(100),
        Text VARCHAR(200),
		Consignor_Code VARCHAR(200),  
    Consignor_Text VARCHAR(200),  
    Consignee_Code VARCHAR(200),  
    Consignee_Text VARCHAR(200) 
    );
	INSERT INTO @CNList (CNNo, Text, Consignor_Code, Consignor_Text, Consignee_Code, Consignee_Text)
	Exec lgt_sp_SelectCN
	@nLoginBranch = @nLoginBranch,
	@sDocType = @sDocType,
	@nSelectedLHSRowId = @nSelectedLHSRowId;
	SELECT TOP (@nTopRows)
          CNNo AS Code,
          Text,
		  Consignor_Text AS Consignor,     
          Consignee_Text AS Consignee
    FROM @CNList
    WHERE @sUserSearchText = '%' OR CNNo LIKE @sUserSearchText
    ORDER BY CNNo;

	Custom_Error_Exit:
    RAISERROR(@sCustomErrMsg, 0, 0) WITH NOWAIT;

Normal_Exit:
END TRY
BEGIN CATCH
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();
    RAISERROR(@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO