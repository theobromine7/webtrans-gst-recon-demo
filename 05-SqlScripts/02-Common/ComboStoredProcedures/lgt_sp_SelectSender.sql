

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_SelectSender' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectSender;
END
GO
CREATE PROCEDURE lgt_sp_SelectSender  
(  
    @nTopRows INT = 200,  
    @sUserSearchText VARCHAR(50) = '%',  
    @sUmbrellaSearchText VARCHAR(50) = NULL,  
    @sExcludeRowIds VARCHAR(2000) = NULL  
)  
AS  
BEGIN TRY  
    SELECT TOP(@nTopRows)  
        row_id AS Code,  
        fname + ' ' + mname AS Text  
    FROM TBL_CONTACT  
    WHERE (fname + ' ' + mname LIKE @sUserSearchText + '%' OR fname IS NULL)  
      AND (@sExcludeRowIds IS NULL OR row_id NOT IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@sExcludeRowIds, ',')))  
    ORDER BY fname, mname;  
END TRY  
BEGIN CATCH  
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;  
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;  
END CATCH  