using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageRole
{
    public class UserRoleEntity
    {
        public UserRoleMaster userrole { get; set; }
        public List<ComponentRoleMapping> compoRolemapping { get; set; }
     
    }
    [ObjectInfo(@"db-object: TBL_ACCESS_CLASS; row-id-seqname:seq_ACCESS_CLASS; update-ignore: CreatedDate")]
    public class UserRoleMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("title")]
        public string? Title { get; set; }

        [DBColumn("pass_exp_period")]
        public int? PasswordExpiryPeriod { get; set; }

        [DBColumn("warning_period")]
        public int? WarningPeriod { get; set; }

        [DBColumn("status")]
        public bool? Status { get; set; }

        [DBColumn("no_access_db_obj")]
        public string? NoAccessDbObject { get; set; }

        [DBColumn("user_role")]
        public string? UserRole { get; set; }

        [DBColumn("read_only")]
        public bool ReadOnly { get; set; }

        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("createdBy")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("updatedBy")]
        public ObjectReference? UpdatedBy { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }
        [DBColumn("updatedIp")]
        public string? UpdatedIP { get; set; }
    }

    //[ObjectInfo(@"db-object: TBL_USER_ROLE; row-id-seqname: seq_USER_ROLE; update-ignore: CreatedDate, CreatedBy, CreatedIP, Role")]
    //public class UserRole : BaseDataObject
    //{
    //    [DBColumn("row_id")]
    //    public int RowId { get; set; }
    //    [DBColumn("role")]
    //    public string? Role { get; set; }
    //    [DBColumn("description")]
    //    public string? Description { get; set; }
    //    [DBColumn("isActive")]
    //    public bool? isActive { get; set; }
    //    [DBColumn("createdBy")]
    //    public ObjectReference? CreatedBy { get; set; }
    //    [DBColumn("createdDate")]
    //    public DateTime? CreatedDate { get; set; }
    //    [DBColumn("updatedBy")]
    //    public ObjectReference? UpdatedBy { get; set; }
    //    [DBColumn("updatedDate")]
    //    public DateTime? Updateddate { get; set; }    
    //    [DBColumn("createdIp")]
    //    public string? CreatedIP { get; set; }
    //    [DBColumn("updatedIp")]
    //    public string? UpdatedIP { get; set; } 
    //}

    [ObjectInfo(@"db-object: TBL_COMPONENT_ROLE_MAPPING; row-id-seqname: seq_COMPONENT_ROLE_MAPPING; update-ignore: ParentRowId")]
    public class ComponentRoleMapping : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("comp_rol_map2user_role")]
        public int ParentRowId { get; set; }
        [DBColumn("comp_rol_map2component_master")]
        public ObjectReference? Component { get; set; }
        public string? Description { get; set; }
    }
}
