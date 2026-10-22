IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_updateInventorySerialNo') AND type = 'P')
    DROP PROCEDURE lgt_sp_updateInventorySerialNo;
GO

create PROCEDURE lgt_sp_updateInventorySerialNo
(
    @AssetList NVARCHAR(MAX),
    @nLoginBranch INT = 0,
    @nLoginUser INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE iv
    SET iv.serial_no = j.serial_no
    FROM TBL_INVENTORY iv
    INNER JOIN OPENJSON(@AssetList)
    WITH
    (
        row_id INT '$.row_id',
        serial_no INT '$.serial_no'
    ) j
        ON iv.row_id = j.row_id;
END;
