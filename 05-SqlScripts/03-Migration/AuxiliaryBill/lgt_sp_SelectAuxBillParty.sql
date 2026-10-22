
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectAuxBillParty') and type = 'P')
begin
   drop procedure lgt_sp_SelectAuxBillParty;
end

go
CREATE  PROCEDURE [dbo].[lgt_sp_SelectAuxBillParty]  
(  
    @nTopRows INT = 200,                   -- default to 200 rows (not used for OFFSET)  
    @sUserSearchText VARCHAR(30) = '%',    -- default: match all  
    @sUmbrellaSearchText VARCHAR(30) = NULL,  
    @sExcludeRowIds VARCHAR(2000) = NULL  
)  
AS  
BEGIN TRY  
    SELECT  Top(100)
        row_id AS Code,  
        cust_name AS Text  
    FROM tbl_bus_cust  
    WHERE (cust_name LIKE @sUserSearchText + '%' OR cust_name IS NULL)
      AND (@sExcludeRowIds IS NULL OR row_id NOT IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@sExcludeRowIds, ',')))
   
 ; -- return next 15 rows (26–40)
END TRY  
BEGIN CATCH  
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;  
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;  
END CATCH