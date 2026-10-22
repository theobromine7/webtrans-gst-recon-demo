
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_updateUserPassword' and type = 'P')
begin
   drop procedure lgt_sp_updateUserPassword;
end

go 
CREATE PROCEDURE lgt_sp_updateUserPassword  
    @nUserId NVARCHAR(50),  
    @sNewPassword NVARCHAR(MAX)  
AS  
BEGIN  
    UPDATE tbl_user  
    SET password = @sNewPassword  
    WHERE login_id = @nUserId  
END  
