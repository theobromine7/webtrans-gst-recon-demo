if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getBranchStateRowId') and type = 'P')
begin
   drop procedure lgt_sp_getBranchStateRowId;
end

go
-- lgt_sp_getBranchStateRowId 268436343
CREATE PROCEDURE lgt_sp_getBranchStateRowId
    @nLoginBranchRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 
        u.id AS StateId
    FROM TBL_BRANCH b
    JOIN TBL_ADDRESS a ON b.br_primary_add2address = a.row_id
    JOIN TBL_STATE s ON a.address2state = s.row_id
    JOIN TBL_STATEWISEUSERDATA u ON s.row_id = u.STATEROW_ID
    WHERE b.row_id = @nLoginBranchRowId;
END
