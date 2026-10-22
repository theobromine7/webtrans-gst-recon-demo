using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CustomerTicket
{
    public class CustomerTicketEntity : BaseDataObject
    {
        public CustomerTicketDataModel? customerticket { get; set; }
        public List<CustomerTicketCommentDataModel>? Comments { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_customer_ticket; row-id-seqname: seq_CUSTOMER_TICKET")]
    public class CustomerTicketDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("title")]
        public string? Title { get; set; }
        [DBColumn("ticket_id")]
        public string? TicketId { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }
        [DBColumn("category")]
        public ObjectReference? Category { get; set; }
        [DBColumn("attachment")]
        public string? Attachment { get; set; }
        [DBColumn("status")]
        public ObjectReference? Status { get; set; }
        [DBColumn("customer2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("created_by")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modified_by")]
        public ObjectReference? ModifiedBy { get; set; }
        [DBColumn("modified_date")]
        public DateTime? ModifiedDate { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_customer_ticket_comment; row-id-seqname: seq_customer_ticket_comment; update-ignore: ParentRowId,RowId")]
    public class CustomerTicketCommentDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("ticket2customer_ticket")]
        public int ParentRowId { get; set; }

        [DBColumn("comment_text")]
        public string? CommentText { get; set; }

        [DBColumn("created_by")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("modified_by")]
        public ObjectReference? ModifiedBy { get; set; }

        [DBColumn("modified_date")]
        public DateTime? ModifiedDate { get; set; }
    }
}
