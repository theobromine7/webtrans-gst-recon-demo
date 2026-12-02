
IF EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_SelectLr_Offloading')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_SelectLr_Offloading;
END
GO

CREATE PROCEDURE lgt_sp_SelectLr_Offloading
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000)
)
AS
BEGIN TRY

    DECLARE
        @sErrMsg NVARCHAR(1000),
        @nErrServ SMALLINT,
        @nErrState SMALLINT,
        @sCustomErrMsg VARCHAR(255) = '';

    Select Top (@nTopRows)
        h.row_id As Code,
        Convert(varchar(100), h.lr_id) As Text
    from tbl_lr_head h
    where
        Convert(varchar(100), h.lr_id) Like @sUserSearchText

        And Not EXISTS
        ( Select 1 from tbl_container_details cd where cd.lr_no2lr_head = h.row_id )

    Order by h.lr_id;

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
