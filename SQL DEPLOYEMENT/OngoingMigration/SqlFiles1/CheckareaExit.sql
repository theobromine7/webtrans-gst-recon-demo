  if exists(select 1 from sys.objects where lower(name) = lower('CheckareaExit') and type = 'P')
begin
   drop procedure CheckareaExit;
end

go
-- CheckareaExit Ponnur
CREATE PROCEDURE CheckareaExit
(
    @areaname VARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;
   IF EXISTS (SELECT 1 FROM TBL_AREA WHERE name = @areaname )
    BEGIN
        SELECT 1 AS GSTExists, 'area already exists ' AS Message;
    END
    ELSE
    BEGIN
        SELECT 0 AS GSTExists, 'area does not exist' AS Message;
    END
END


   -- CheckareaExit 'Coimbatore'


