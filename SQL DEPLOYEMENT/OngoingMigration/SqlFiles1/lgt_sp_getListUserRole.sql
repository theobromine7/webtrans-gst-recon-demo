

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getListUserRole') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getListUserRole;
END
GO

--          lgt_sp_getListUserRole ''   

Create PROCEDURE lgt_sp_getListUserRole 
(
  @sUmbrellaSearchText varchar(30)
)
AS
BEGIN
  SELECT Distinct TOP 1000
        usrrole.row_id AS RowId, 
		isnull(usrrole.title,'') AS Role,
		isnull(usrrole.title,'') as Description,
        case when usrrole.status = 1 then 'Active' else 'In-Active' end AS Status,	
		isnull(usrrole.createdate,'') AS CreatedDate,
		 (SELECT login_id FROM tbl_user usrmst WITH (NOLOCK) WHERE usrmst.row_id = usrrole.createdBy) AS CreatedBy,
		
		isnull(usrrole.updatedate,'') AS Updateddate,
		 (SELECT login_id FROM tbl_user usrmst WITH (NOLOCK) WHERE usrmst.row_id = usrrole.updatedBy) AS UpdatedBy,
		isnull(usrrole.createdIp,'') AS CreatedUserIP,
		isnull(usrrole.updatedIp,'') AS UpdatedUserIP
		
  FROM TBL_ACCESS_CLASS usrrole
 left join TBL_COMPONENT_ROLE_MAPPING comprole with (nolock) on comprole.comp_rol_map2user_role = usrrole.row_id
 left  join TBL_COMPONENT_MASTER cm with (nolock) on cm.row_id = comprole.comp_rol_map2component_master
  
  WHERE (usrrole.title LIKE '%' + @sUmbrellaSearchText + '%')                 
  ORDER BY usrrole.row_id DESC;
END;

