using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.WalletRecharge
{
    public class WalletRechargeEntity
    {
        public WalletRechargeHeadModel walletRechargeHead { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_WALLET_RECHARGE; row-id-seqname: seq_Wallet_Recharge;")]
    public class WalletRechargeHeadModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("transaction_id")]
        public string? TransactionId { get; set; }

        [DBColumn("created_on")]
        public DateTime? CreateOn { get; set; }
        [DBColumn("created_by")]
        public string? CreatedBy { get; set; }
        [DBColumn("agent2bus_cust")]
        public ObjectReference? Agentparty { get; set; }
        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }
        [DBColumn("reference_no")]
        public string? ReferenceNo { get; set; }
        [DBColumn("status")]
        public string? Status { get; set; }
        [DBColumn("QR_string")]
        public string? QRString { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; } = 0;

    }
    public class QRStringDATA
    {
        public string TransactionId { get; set; }
        public string QR_string { get; set; }
        public string payment_status { get; set; }
    }

}
