if exists(select 1 from sys.objects where lower(name) = lower('lgt_trg_AfterInsert_Branch'))
begin
   drop trigger lgt_trg_AfterInsert_Branch;
end

go

CREATE TRIGGER lgt_trg_AfterInsert_Branch
ON tbl_branch
AFTER INSERT
AS
BEGIN
    DECLARE @InsertedRowId INT;

    -- Select the row_id from the inserted row
    SELECT @InsertedRowId = row_id FROM inserted;
exec lgt_sp_generateBranchNumScheme @InsertedRowId
    -- Do something with the selected row_id, for example:
    PRINT 'Inserted row_id: ' + CAST(@InsertedRowId AS VARCHAR);

    -- Optionally, you can perform additional actions here
END;