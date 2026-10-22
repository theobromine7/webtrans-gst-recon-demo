
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_validate_User') and type = 'P')
begin
 drop procedure lgt_sp_validate_User;
end
go


CREATE PROCEDURE lgt_sp_validate_User
(
    @nUsername VARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if the username exists in tbl_user_role

    IF EXISTS (
        SELECT 1 
        FROM tbl_user usr
        WHERE login_id = @nUsername
    )
    BEGIN
        SELECT u.login_id AS status from tbl_user u where login_id = @nUsername 
    END
  
END;


