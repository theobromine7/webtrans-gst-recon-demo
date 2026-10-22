
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getEntityGraphUser') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getEntityGraphUser ;
END
GO
  --                                     lgt_sp_getEntityGraphUser	268436231

CREATE PROCEDURE [dbo].[lgt_sp_getEntityGraphUser]
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT 
        usr.row_id,
        usr.login_id,
        usr.First_Name,
        usr.Last_Name,
        usr.Email,
        usr.Mobile,
        usr.password,
        usr.last_login_date,
        usr.active,       
        usr.user2app_config AS UserToAppConfig_Code,
        (SELECT policy_name 
         FROM TBL_APP_CONFIG apcon WITH (NOLOCK) 
         WHERE apcon.row_id = usr.user2app_config) AS UserToAppConfig_Text,
        usr.user2access_cls AS UserToUserRole_Code,
        (SELECT title
         FROM TBL_ACCESS_CLASS usrrole WITH (NOLOCK) 
         WHERE usrrole.row_id = usr.user2access_cls) AS UserToUserRole_Text,
		 usr.party2bus_cust AS Party_Code,
		(SELECT cust_name FROM TBL_BUS_CUST bc WITH (NOLOCK) WHERE bc.row_id = usr.party2bus_cust) AS Party_Text,
        usr.createdDate,
		usr.createdBy,
        usr.updatedDate,
		usr.updatedBy,
		usr.createdIp,
		usr.updatedIp,
        usr.resetpassword

    FROM TBL_USER usr WITH (NOLOCK)
    WHERE usr.row_id = @nEntityRowId;

    SELECT
        usrmap.row_id,
        usrmap.user_role_map2user AS ParentRowId,
        usrmap.user_role_map2user_role AS UserRoleRowId_Code,
        (SELECT title FROM TBL_ACCESS_CLASS usrrole WITH (NOLOCK) WHERE usrrole.row_id = usrmap.user_role_map2user_role) AS UserRoleRowId_Text

    FROM TBL_USER_ROLE_MAPPING usrmap WITH (NOLOCK)   
    WHERE usrmap.user_role_map2user = @nEntityRowId;

	SELECT 
	usrLoc.row_id,
	usrLoc.user2user AS ParentRowId,
	usrLoc.loation2location AS UserLocation_Code,
	(SELECT location FROM tbl_location loc WITH (NOLOCK) WHERE loc.row_id = usrLoc.loation2location) AS UserLocation_Text,
	usrLoc.remark
	FROM tbl_user_location usrLoc
	WHERE usrLoc.user2user = @nEntityRowId;

	SELECT 
	usrbrach.row_id,
	usrbrach.branch2user AS ParentRowId,
	usrbrach.usr_branch2branch AS UserBranch_Code,
	(SELECT branch_name FROM TBL_BRANCH brnch WITH (NOLOCK) WHERE brnch.row_id = usrbrach.usr_branch2branch) AS UserBranch_Text

	FROM tbl_user_branch usrbrach
	WHERE usrbrach.branch2user = @nEntityRowId;

	SELECT 
	usrdept.row_id,
	usrdept.dept2user AS ParentRowId,
	usrdept.usr_dept2bus_dept AS UserDepartment_Code,
	(SELECT name FROM TBL_BUS_DEPT busdept WITH (NOLOCK) WHERE busdept.row_id = usrdept.usr_dept2bus_dept) AS UserDepartment_Text
	FROM tbl_user_dept usrdept
	WHERE usrdept.dept2user = @nEntityRowId;
END
GO



	
