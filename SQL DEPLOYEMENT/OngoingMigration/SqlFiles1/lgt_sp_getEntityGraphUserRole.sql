
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getEntityGraphUserRole') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getEntityGraphUserRole ;
END
GO
  --               lgt_sp_getEntityGraphUserRole 268437474


CREATE PROCEDURE [dbo].[lgt_sp_getEntityGraphUserRole]
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT 
         usr.row_id,
		 usr.title,
		 usr.status,		
		 usr.createdate,
		 usr.pass_exp_period,
		 usr.warning_period,
		 usr.no_access_db_obj,
		  usr.no_access_db_obj,
		  usr.user_role,
		  usr.read_only,
		 (SELECT login_id FROM tbl_user usrmst WITH (NOLOCK) WHERE usrmst.row_id = usr.createdBy) AS CreatedBy_Text,
		 usr.updatedate,
		usr.updatedBy as UpdatedBy_Code,
		 (SELECT login_id FROM tbl_user usrmst WITH (NOLOCK) WHERE usrmst.row_id = usr.updatedBy) AS UpdatedBy_Text,
		 usr.createdIp,
		 usr.updatedIp
		 
    FROM TBL_ACCESS_CLASS usr WITH (NOLOCK)
    WHERE usr.row_id = @nEntityRowId;

    SELECT
        comprole.row_id,
        comprole.comp_rol_map2user_role,
        comprole.comp_rol_map2component_master AS Component_Code,
        (SELECT name FROM TBL_COMPONENT_MASTER commast WITH (NOLOCK) WHERE commast.row_id = comprole.comp_rol_map2component_master) AS Component_Text,
		cm.Description
		
    FROM TBL_COMPONENT_ROLE_MAPPING comprole WITH (NOLOCK) 
	join TBL_COMPONENT_MASTER cm with (nolock) on cm.row_id = comprole.comp_rol_map2component_master

    WHERE comprole.comp_rol_map2user_role = @nEntityRowId;

END
GO



