using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Employee;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ContainerOffloading
{
    public class ContainerOffloadingModel : BaseDataObject
    {
        public ContainerHead? ContainerHead { get; set; }
        public List<ContainerDocument>? ContainerDocuments { get; set; }
        public List<ContainerAttachment>? ContainerAttachments { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_container_head; row-id-seqname: seq_container_head;update-ignore:employee_code;")]
    public class ContainerHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("create_dt")]
        public DateTime? CreateDt { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("validity_date")]
        public DateTime? ValidityUpto { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_container_details; row-id-seqname: seq_container_details;update-ignore:employee_code;")]
    public class ContainerDocument : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("containerdocument2_container")]
        public int? ParentRowId { get; set; }
        [DBColumn("lr_no2lr_head")]
        public ObjectReference? LrId { get; set; }
        [DBColumn("container_no")]
        public string? ContainerNo { get; set; }
        [DBColumn("driver_mobile_no")]
        public string? DriverMobileNo { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_container_attachments; row-id-seqname: seq_container_attachments;")]
    public class ContainerAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("containerattachment2container_head")]
        public int? ParentRowId { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }
        [DBColumn("filename")]
        public string? FileName { get; set; }
    }
}
