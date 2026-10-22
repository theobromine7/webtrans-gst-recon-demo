IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getListUser') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getListUser ;
END
GO

CREATE PROCEDURE lgt_sp_getListUser
(
    @sLoginId VARCHAR(50) = NULL,
    @sDepartment VARCHAR(100) = NULL
)
AS
BEGIN
    SELECT Distinct TOP 1000
        usr.row_id AS RowId,
        usr.login_id AS LoginId,
		ISNULL(bc.cust_name, '') AS Party,
        ISNULL(usr.First_Name, '') AS FirstName,
        ISNULL(usr.Last_Name, '') AS LastName,
        usr.Email,
        usr.Mobile,
        ISNULL(usr.last_login_date, '') AS LastLoginDate,
        CASE WHEN usr.active = 1 THEN 'Active' ELSE 'In-Active' END AS Status,
        ISNULL(apcon.policy_name, '') AS UserToAppConfig,
        ISNULL(acscls.title, '') AS UserToUserRole,
        usr.createdDate,
        ISNULL(usr.createdBy, 0) AS CreatedBy,
        ISNULL(usr.updatedDate, '') AS UpdateDate,
        ISNULL(usr.updatedBy, 0) AS ModifydBy,
        usr.resetpassword AS ResetPasswordDate,
        usr.createdIp,
        usr.updatedIp,
        Department
    FROM TBL_USER usr
    LEFT JOIN TBL_APP_CONFIG apcon WITH (NOLOCK) ON apcon.row_id = usr.user2app_config
    LEFT JOIN TBL_ACCESS_CLASS acscls WITH (NOLOCK) ON acscls.row_id = usr.user2access_cls
    LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK) ON bc.row_id = usr.party2bus_cust

    CROSS APPLY (
        SELECT COALESCE(STUFF(
            (SELECT ', ' + ISNULL(busdept.name, '')
             FROM tbl_user_dept dept WITH (NOLOCK)
             LEFT JOIN tbl_bus_dept busdept WITH (NOLOCK) ON busdept.row_id = dept.usr_dept2bus_dept
             WHERE dept.dept2user = usr.row_id AND busdept.name IS NOT NULL
             FOR XML PATH('')), 1, 2, ''), '')
        ) AS Department (Department)
    WHERE 
        (@sLoginId IS NULL OR @sLoginId = '' OR usr.login_id LIKE CONCAT(@sLoginId, '%'))
        AND (@sDepartment IS NULL OR @sDepartment = '' OR Department LIKE CONCAT(@sDepartment, '%'))
    ORDER BY usr.row_id DESC;
END;
