if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectLHS_TollTax') and type = 'P')
begin
   drop procedure lgt_sp_SelectLHS_TollTax;
end

go

CREATE   PROCEDURE [dbo].[lgt_sp_SelectLHS_TollTax]  
(  
    @nTopRows INT = 200,                   -- default to 200 rows  
    @sUserSearchText VARCHAR(30) = '%',    -- default: match all  
    @sUmbrellaSearchText VARCHAR(30) = NULL,  
    @sExcludeRowIds VARCHAR(2000) = NULL  
)  
AS  
BEGIN TRY  
    SELECT TOP (@nTopRows)  
        row_id AS Code,  
        lhs_no AS Text  
    FROM tbl_lhs_head  
    WHERE lhs_no LIKE @sUserSearchText  
    ORDER BY lhs_no  
  
END TRY  
BEGIN CATCH  
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;  
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;  
END CATCH