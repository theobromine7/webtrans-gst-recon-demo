using System;
using Microsoft.AspNetCore.DataProtection.KeyManagement;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageUser
{

    public class UserEntity
    {      
        public User user { get; set; }
        public List<UserRoleMapping> userRolemapping { get; set; }  
        public List<UsrLocation> location { get; set; }        
        public List<Branch> branch { get; set; }
        public List<UsrDepartment> department { get; set; }
    }    

    [ObjectInfo(@"db-object: tbl_user; row-id-seqname: seq_user;  update-ignore: RowId,CreateDate, CreatedBy, CreatedIP, LoginId")]
    public class User : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("login_id")]
        public string? LoginId { get; set; }       
        [DBColumn("First_Name")]
        public string? FirstName { get; set; }
        [DBColumn(" party2bus_cust")]
        public ObjectReference? Party { get; set; }
        [DBColumn("Last_Name")]
        public string? LastName { get; set; }
        [DBColumn("Email")]
        public string? Email { get; set; }
        [DBColumn("Mobile")]
        public string? MobileNumber { get; set; }       
        [DBColumn("password")]
        public string? Password { get; set; }
        [DBColumn("last_login_date")]
        public DateTime? LastLoginDate { get; set; }
        [DBColumn("active")]
        public bool? IsActive { get; set; }       
        [DBColumn("user2app_config")]
        public ObjectReference? UserToAppConfig { get; set; }
        [DBColumn("user2access_cls")]
        public ObjectReference UserToUserRole { get; set; }
        [DBColumn("resetpassword")]
        public DateTime? ResetPassword { get; set; }
        [DBColumn("createdDate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("createdBy")]
        public int? CreatedBy { get; set; }
        [DBColumn("updatedDate")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("updatedBy")]
        public int? UpdatedBy { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }
        [DBColumn("updatedIp")]
        public string? UpdatedIP { get; set; }
        public string? Retypepassword { get; set; }  
    }

    [ObjectInfo(@"db-object: TBL_USER_ROLE_MAPPING; row-id-seqname: seq_USER_ROLE_MAPPING; update-ignore: ParentRowId")]
    public class UserRoleMapping : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("user_role_map2user")]
        public int ParentRowId { get; set; }
        [DBColumn("user_role_map2user_role")]
        public ObjectReference? UserRoleRowId  { get; set; }
    }


    [ObjectInfo(@"db-object: tbl_user_location; row-id-seqname: seq_user_location; update-ignore: ParentRowId")]
    public class UsrLocation : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("user2user")]
        public int ParentRowId { get; set; }
        [DBColumn("loation2location")]
        public ObjectReference? UserLocation { get; set; }        
        [DBColumn("remark")]
        public string? Remark { get; set; }        
        public string? CustomerName { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_user_branch; row-id-seqname: seq_user_branch; update-ignore: ParentRowId")]
    public class Branch : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }        
        [DBColumn("branch2user")]
        public int ParentRowId { get; set; }
        [DBColumn("usr_branch2branch")]
        public ObjectReference? UserBranch { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_user_dept; row-id-seqname: seq_user_dept; update-ignore: ParentRowId")]
    public class UsrDepartment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("dept2user")]
        public int ParentRowId { get; set; }
        [DBColumn("usr_dept2bus_dept")]
        public ObjectReference? UserDepartment { get; set; }
    }
}





 