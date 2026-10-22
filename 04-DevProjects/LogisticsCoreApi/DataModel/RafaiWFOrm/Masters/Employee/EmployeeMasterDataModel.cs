using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Employee
{
 
        // Container for Employee with optional details
        public class EmployeeEntity : BaseDataObject
        {
            public EmployeeHead? EmployeeHead { get; set; }
            public List<TaskDetail>? TaskDetails { get; set; } // optional
            public List<EmployeeDocument>? EmployeeDocuments { get; set; }
        }

        // Main Employee table
        [ObjectInfo(@"db-object: tbl_employee_head; row-id-seqname: seq_employee_head;update-ignore:employee_code;")]
        public class EmployeeHead : BaseDataObject
        {
        [DBColumn("row_id")]
        public int RowId { get; set; }

            [DBColumn("employee_code")]

            public string? EmployeeCode { get; set; }

            [DBColumn("employee_name")]
            public string? EmployeeName { get; set; }

            [DBColumn("department_id")]
            public ObjectReference? DepartmentId { get; set; }

            [DBColumn("department_name")]
            public string? DepartmentName { get; set; }

            [DBColumn("email")]
            public string? Email { get; set; }

            [DBColumn("phone")]
            public string? Phone { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("date_of_joining")]
        public DateTime? DateOfJoining { get; set; }
        [DBColumn("remark")]
            [MaxLength(1000)]
            public string? Remark { get; set; }
        }

        // Optional: Details table for employee-related records (like tasks)
        [ObjectInfo(@"db-object: tbl_task_detail; row-id-seqname: seq_employee_detail;")]
        public class TaskDetail : BaseDataObject
        {
            [DBColumn("row_id")]
            public int? RowId { get; set; }

            [DBColumn("task_ref_id")]

            public int? TaskRefID { get; set; }

            [DBColumn("taskid2_employee")]
            public int? ParentRowId { get; set; }



            [DBColumn("assigned_date")]
            public DateTime? AssignedDate { get; set; }

            [DBColumn("status")]
            public string? Status { get; set; }

            [DBColumn("remark")]
            [MaxLength(500)]
            public string? Remark { get; set; }
        }
        [ObjectInfo(@"db-object: tbl_employee_documents; row-id-seqname: seq_employee_documents;")]
        public class EmployeeDocument : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; }

            [DBColumn("doctype2applist")]
            public ObjectReference? DocType2AppList { get; set; }

            [DBColumn("doc2employee")]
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
            public Double? RenueAmt { get; set; }

            [DBColumn("filename")]
            public string? FileName { get; set; }
        }
    }
