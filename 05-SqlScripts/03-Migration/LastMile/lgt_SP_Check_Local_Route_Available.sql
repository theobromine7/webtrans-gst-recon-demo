if exists(select 1 from sys.objects where lower(name) = lower('lgt_SP_Check_Local_Route_Available') and type = 'P')
begin
   drop procedure lgt_SP_Check_Local_Route_Available;
end

go
CREATE  PROCEDURE dbo.lgt_SP_Check_Local_Route_Available
(
    @BranchRowId VARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @isApplyCondition INT = 0;

    SELECT @isApplyCondition = ISNULL(def_value, 0)
    FROM TBL_APP_CONFIG_VAR
    WHERE var_name = 'LGT_IS_COM_LOCAL_ROUTE';
	--set @isApplyCondition
    IF (@isApplyCondition = 1)
    BEGIN
        SELECT COUNT(row_id) AS RouteCount
        FROM TBL_LOCAL_ROUTE
        WHERE branch2branch = @BranchRowId;
    END
    ELSE
    BEGIN
        SELECT 0 AS RouteCount;
    END
END