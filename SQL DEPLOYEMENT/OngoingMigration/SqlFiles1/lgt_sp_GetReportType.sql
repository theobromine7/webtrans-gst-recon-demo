if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetReportType' and type = 'P')
begin
   drop procedure lgt_sp_GetReportType;
end

go

CREATE PROCEDURE lgt_sp_GetReportType
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 1 AS Code, 'Report' AS Text
    UNION ALL
    SELECT 2 AS Code, 'Dashboard' AS Text
END