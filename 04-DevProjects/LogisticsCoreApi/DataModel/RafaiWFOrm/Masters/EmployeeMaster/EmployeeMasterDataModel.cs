using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.EmployeeMaster
{
    public class EmployeeEntity
    {
        public EmployeeMasterModel? employeeMasterModel { get; set; }
        public List<EmployeeDocuments>? employeeDocuments { get; set; }


    }
    [ObjectInfo(@"db-object: tbl_employee_master; row-id-seqname: seq_employee_master; update-ignore:CreateDate,CreatedBy,CreatedIP; insert-ignore:UpdatedDate,UpdatedBy,UpdatedIP;")]
        public class EmployeeMasterModel : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; }

            [DBColumn("empl_no")]
            public string? EmplNo { get; set; }
       
            [DBColumn("name")]
            public string? Name { get; set; }
            [DBColumn("type2app_elm")]
            public ObjectReference? Type { get; set; }

            [DBColumn("mobile")]
            public string? Mobile { get; set; }

            [DBColumn("home_phone")]
            public string? HomePhone { get; set; }

            [DBColumn("email")]
            public string? Email { get; set; }

            [DBColumn("address")]
            public string? Address { get; set; }

            [DBColumn("address_line2")]
            public string? AddressLine2 { get; set; }

            [DBColumn("country")]
            public ObjectReference? Country { get; set; }

        [DBColumn("area_pincode")]
        public ObjectReference? AreaPincode { get; set; }

            [DBColumn("state")]
            public ObjectReference? State { get; set; }

            [DBColumn("city")]
            public ObjectReference? City { get; set; }

            [DBColumn("pincode")]
            public int? Pincode { get; set; }

            [DBColumn("dlno")]
            public string? DlNo { get; set; }

            [DBColumn("aadhaarno")]
            public string? AadhaarNo { get; set; }

            [DBColumn("pan_no")]
            public string? PanNo { get; set; }

            [DBColumn("badge_no")]
            public string? BadgeNo { get; set; }

            [DBColumn("license_class")]
            public string? LicenseClass { get; set; }

            [DBColumn("license_state")]
            public ObjectReference? LicenseState { get; set; }

            [DBColumn("dl_remarks")]
            public string? DlRemarks { get; set; }

            [DBColumn("current_trip")]
            public int? CurrentTrip { get; set; }
  
            [DBColumn("status")]
            public ObjectReference? Status { get; set; } 

            [DBColumn("salary")]
            public double? Salary { get; set; }

            [DBColumn("salary_type")]
            public ObjectReference? SalaryType { get; set; }

            [DBColumn("leave_date")]
            public DateTime? LeaveDate { get; set; }
            [DBColumn("joining_date")]
            public DateTime? JoiningDate { get; set; }

        [DBColumn("bank_account_number")]
            public string? BankAccountNumber { get; set; }

            [DBColumn("bank_ifsc_number")]
            public string? BankIfscNumber { get; set; }

            [DBColumn("bank_name")]
            public string? BankName { get; set; }

            [DBColumn("esi_percentage")]
            public double? EsiPercentage { get; set; }

            [DBColumn("pf_percentage")]
            public double? PfPercentage { get; set; }

            [DBColumn("insurance_number")]
            public string? InsuranceNumber { get; set; }

            [DBColumn("esi_number")]
            public string? EsiNumber { get; set; }

            [DBColumn("pf_number")]
            public string? PfNumber { get; set; }

            [DBColumn("qualification")]
            public string? Qualification { get; set; }

            [DBColumn("blood_group")]
            public string? BloodGroup { get; set; }

            [DBColumn("languages")]
            public string? Languages { get; set; }

            [DBColumn("other_training")]
            public string? OtherTraining { get; set; }

            [DBColumn("certificates")]
            public string? Certificates { get; set; }

            [DBColumn("ref_name")]
            public string? RefName { get; set; }

            [DBColumn("ref_phone_number")]
            public string? RefPhoneNumber { get; set; }
     


        [DBColumn("created_by")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; } 

        [DBColumn("created_ip")]
        public string? CreatedIP { get; set; }

        [DBColumn("updated_by")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("updated_date")]
        public DateTime? UpdatedDate { get; set; } 

        [DBColumn("updated_ip")]
        public string? UpdatedIP { get; set; }
        [DBColumn("groupname")]
        public string? GroupName { get; set; }

        [DBColumn("emp2ledger")]
        public ObjectReference? Ledger { get; set; }

    }
    [ObjectInfo(@"db-object: tbl_employee_documents; row-id-seqname: seq_employee_documents;")]

    public class EmployeeDocuments : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("doctype2applist")]
        public ObjectReference? DocType2AppList { get; set; }

        [DBColumn("rowid2employee_master")]
        public int? ParentRowId { get; set; }

        [DBColumn("docpath")]
        public string? DocPath { get; set; }

        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }

        [DBColumn("validfrom")]
        public DateTime? ValidFrom { get; set; }

        [DBColumn("validupto")]
        public DateTime? ValidUpto { get; set; }

        [DBColumn("renueamt")]
        public double? RenueAmt { get; set; }

        [DBColumn("filename")]
        public string? FileName { get; set; }

        [DBColumn("Doc_No")]
        public string? DocNo { get; set; }

        [DBColumn("Doc_Remark")]
        public string? Remark { get; set; }
    }
}

