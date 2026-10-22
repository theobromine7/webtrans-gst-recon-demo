


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveUser') and type = 'P')
begin
 drop procedure lgt_sp_postSaveUser;
end
go

create proc lgt_sp_postSaveUser(
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS    
BEGIN    
   DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';    
    

select row_id from TBL_USER where row_id = @nRowId;
IF @lIsNewEntry = 1
 BEGIN
INSERT INTO tbl_contact (row_id,fname,lname,email_id,cellno,createdate,contact_user2user,contact_primary2bus_acc)
SELECT ( NEXT VALUE FOR seq_user),First_Name,Last_Name,Email,Mobile,GETDATE(),row_id,268435457
FROM TBL_USER where row_id = @nRowId;
 END
 
 
 BEGIN
  IF NOT EXISTS (
            SELECT 1 
            FROM tbl_contact 
            WHERE contact_user2user = @nRowId
        )
		  BEGIN
		INSERT INTO tbl_contact (row_id,fname,lname,email_id,cellno,createdate,contact_user2user,contact_primary2bus_acc)
SELECT ( NEXT VALUE FOR seq_user),First_Name,Last_Name,Email,Mobile,GETDATE(),row_id,268435457
FROM TBL_USER where row_id = @nRowId;
 END
 END

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;