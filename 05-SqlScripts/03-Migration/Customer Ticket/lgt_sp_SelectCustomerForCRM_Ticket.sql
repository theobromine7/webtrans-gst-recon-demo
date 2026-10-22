
IF EXISTS (
    SELECT 1
    FROM sys.all_objects
    WHERE LOWER(name) = LOWER('lgt_sp_SelectCustomerForCRM_Ticket')
      AND type = 'P'
)
    DROP PROCEDURE dbo.lgt_sp_SelectCustomerForCRM_Ticket;
GO

--      lgt_sp_SelectCustomerForCRM_Ticket 200,'','','',268438878

CREATE PROCEDURE dbo.lgt_sp_SelectCustomerForCRM_Ticket
(
    @nTopRows INT = 200,
    @sUserSearchText VARCHAR(30) = '',
    @sUmbrellaSearchText VARCHAR(30) = '',
    @sExcludeRowIds VARCHAR(2000) = '',
    @nLoginUserRowId VARCHAR(50) = NULL
)
AS
BEGIN TRY
    SET NOCOUNT ON;

    DECLARE
        @sErrMsg NVARCHAR(1000),
        @nErrServ SMALLINT,
        @nErrState SMALLINT,
        @sCustomErrMsg VARCHAR(255) = '';

    -- Format search text for LIKE queries
    IF ISNULL(@sUserSearchText, '') = ''
        SET @sUserSearchText = '%';

    IF ISNULL(@sUmbrellaSearchText, '') = ''
        SET @sUmbrellaSearchText = '%';

    IF @sUserSearchText <> '%'
       AND @sUserSearchText NOT LIKE '%[%]%'
        SET @sUserSearchText = '%' + @sUserSearchText + '%';

    IF @sUmbrellaSearchText <> '%'
       AND @sUmbrellaSearchText NOT LIKE '%[%]%'
        SET @sUmbrellaSearchText = '%' + @sUmbrellaSearchText + '%';

    SELECT TOP (@nTopRows)
        a.row_id AS Code,
        a.cust_name AS Text
    FROM TBL_BUS_CUST a WITH (NOLOCK)
    WHERE
        a.cust_name LIKE @sUserSearchText
        OR a.cust_name LIKE @sUmbrellaSearchText
    ORDER BY a.cust_name;

    GOTO Normal_Exit;

Custom_Error_Exit:
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;

Normal_Exit:
END TRY
BEGIN CATCH
    SELECT
        @sErrMsg = ERROR_MESSAGE(),
        @nErrServ = ERROR_SEVERITY(),
        @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO