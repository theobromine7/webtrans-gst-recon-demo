
--exec lgt_sp_getOTCEntryList 0,0,''

select * from tbl_branch_vasuli
CREATE OR ALTER PROCEDURE lgt_sp_getOTCEntryList
    @nLoginBranch INT,
    @nLoginUser INT = 0,
    @sUmbrellaSearchText NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        tv.row_id AS Row_Id,
        ISNULL(tv.vasuli_no, '') AS VasuliNo,
        ISNULL(veh.rto_no, '') AS VehicleNo,
        ISNULL(br.branch_name, '') AS FromBranch,
        ISNULL(br2.branch_name, '') AS ToBranch
    FROM tbl_branch_vasuli tv
    LEFT JOIN tbl_vehicle_master veh 
        ON tv.branchvas_vehicle2vehicle = veh.row_id
    LEFT JOIN tbl_branch br 
        ON br.row_id = tv.branchvas_from2branch
    LEFT JOIN tbl_branch br2 
        ON br2.row_id = tv.branchvas_tobr2branch
    WHERE
        (
          ISNULL(tv.vasuli_no,'') like @sUmbrellaSearchText
    
    )
        
    ORDER BY tv.row_id DESC;
END;

