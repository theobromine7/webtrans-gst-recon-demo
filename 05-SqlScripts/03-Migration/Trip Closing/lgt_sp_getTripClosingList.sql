/* View list: own-vehicle trips only. */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_getTripClosingList
    @SearchTerm NVARCHAR(100) = NULL,
    @TabChoice VARCHAR(50) = 'Open'
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = NULLIF(REPLACE(ISNULL(@SearchTerm, ''), '%', ''), '');

    SELECT
        t.row_id,
        ISNULL(t.trip_id, '') AS [Trip Id],
        ISNULL(v.rto_no, '') AS [Vehicle No],
        ISNULL(t.driver_name, '') AS [Driver],
        CASE WHEN ISNULL(t.is_final_close, 0) = 1 THEN 'Closed' ELSE 'Open' END AS [Status],
        t.createDate AS [Created Date],
        ISNULL(createdUser.login_id, '') AS [Created User],
        ISNULL(createdBranch.branch_name, '') AS [Created Branch],
        t.updateDate AS [Updated Date],
        ISNULL(updatedUser.login_id, '') AS [Updated User],
        ISNULL(updatedBranch.branch_name, '') AS [Updated Branch]
    FROM dbo.tbl_trip t WITH (NOLOCK)
    LEFT JOIN dbo.tbl_vehicle_master v WITH (NOLOCK) ON v.row_id = t.vehicle_no
    LEFT JOIN dbo.tbl_app_list_elm ownership WITH (NOLOCK) ON ownership.row_id = v.vehicle_ownership2app_elm
    LEFT JOIN dbo.tbl_user createdUser WITH (NOLOCK)
        ON createdUser.row_id = COALESCE(NULLIF(t.trip_create2user, 0), NULLIF(t.createdBy, 0))
    LEFT JOIN dbo.tbl_branch createdBranch WITH (NOLOCK)
        ON createdBranch.row_id = t.trip_create2branch
    LEFT JOIN dbo.TBL_USER updatedUser WITH (NOLOCK)
        ON updatedUser.row_id = t.updatedBy
    LEFT JOIN dbo.tbl_branch updatedBranch WITH (NOLOCK)
        ON updatedBranch.row_id = t.trip_update2branch
    WHERE
        ((@TabChoice = 'Closed' AND ISNULL(t.is_final_close, 0) = 1)
         OR (@TabChoice = 'Open' AND ISNULL(t.is_final_close, 0) = 0))
        AND (@SearchTerm IS NULL
             OR t.trip_id LIKE '%' + @SearchTerm + '%'
             OR v.rto_no LIKE '%' + @SearchTerm + '%'
             OR t.driver_name LIKE '%' + @SearchTerm + '%'
             OR createdUser.login_id LIKE '%' + @SearchTerm + '%'
             OR createdBranch.branch_name LIKE '%' + @SearchTerm + '%'
             OR updatedUser.login_id LIKE '%' + @SearchTerm + '%'
             OR updatedBranch.branch_name LIKE '%' + @SearchTerm + '%')
        AND ownership.elm_ref = 'OWNED'
    ORDER BY t.createDate DESC, t.row_id DESC;
END;
