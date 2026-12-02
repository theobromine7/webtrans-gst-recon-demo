
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_validate_UserRole') and type = 'P')
begin
 drop procedure lgt_sp_validate_UserRole;
end
go


CREATE PROCEDURE lgt_sp_validate_UserRole
(
    @nTitle VARCHAR(MAX)
	,@nRowId int
)
AS
BEGIN
    SET NOCOUNT ON;
	set @nRowId=CAST(@nRowId as int);
    -- Check if the username exists in tbl_user_role

    IF EXISTS (
        SELECT 1 
        FROM TBL_ACCESS_CLASS usr
        WHERE title = @nTitle
		and row_id <>@nRowId
    )
    BEGIN
        SELECT u.title AS status from TBL_ACCESS_CLASS u where title = @nTitle 
    END
  
END;


