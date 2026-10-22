CREATE OR ALTER PROCEDURE lgt_sp_SelectVehicleForLhsTransfer  
    @nTopRows INT = 200,                    -- default 200 rows
    @sUserSearchText VARCHAR(30) = '%',     -- default: match all
    @sUmbrellaSearchText VARCHAR(30) = NULL,
    @sExcludeRowIds VARCHAR(2000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@nTopRows)
        v.row_id AS Code,
        v.rto_no AS Text, 
        vt.type_id AS Type
    FROM TBL_VEHICLE_MASTER AS v
    JOIN tbl_vehicle_type AS vt 
        ON vt.row_id = v.vehicle2vehicle_type
    WHERE 
        v.rto_no LIKE @sUserSearchText
        AND (@sExcludeRowIds IS NULL 
             OR v.row_id NOT IN (SELECT value FROM STRING_SPLIT(@sExcludeRowIds, ',')));
END
GO
