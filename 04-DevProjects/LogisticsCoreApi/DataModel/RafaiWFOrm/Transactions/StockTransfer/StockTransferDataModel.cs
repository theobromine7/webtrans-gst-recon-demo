using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.GRN;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer
{
    public class StockTransferEntity
    {
        public StockTransferHead? stocktransferHead { get; set; }
        public List<StockTransferDetail>? stocktransferDetails { get; set; }

        public List<StockTransferCharges>? stocktransferCharges { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_TRANSFER_HEAD; row-id-seqname: seq_TRANSFER_HEAD;update-ignore:CreatedBy,CreatedDate,CreatedBranch,CreatedIp")]
    public class StockTransferHead : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("transferno")]
        public string? TransferNo { get; set; }

        [DBColumn("transdate")]
        public DateTime TransferDate { get; set; }

        [DBColumn("reason")]
        public string? Reason { get; set; }

        [DBColumn("vehicleno")]
        public ObjectReference? VehicleNo { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("parkdatetime")]
        public DateTime ParkDateTime { get; set; }


        [DBColumn("trans_from_1br2branch")]
        public ObjectReference? FromBranch { get; set; }

        [DBColumn("trans_to_br2branch")]
        public ObjectReference? ToBranch { get; set; }

        [DBColumn("trans_loader2contact")]
        public ObjectReference? TransloaderContact { get; set; }


        [DBColumn("trans_vendors2bus_cust")]
        public ObjectReference? VehicleVendor { get; set; }


        [DBColumn("resp_from_person2contact")]
        public ObjectReference? ReceiveFromPerosn { get; set; }

        [DBColumn("resp_to_person2contact")]
        public ObjectReference? ReceiveToPerosn { get; set; }


        [DBColumn("trans_created2bus_acc")]
        public ObjectReference? Account { get; set; }

        [DBColumn("trans_created2bus_dept")]
        public ObjectReference? Department { get; set; }

        [DBColumn("trans_vehicle2vehicle")]
        public ObjectReference? Vehicle { get; set; }

        [DBColumn("trans_vehicletype2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }

        [DBColumn("trans_veh_own2app_elm")]
        public ObjectReference? VehicleNature { get; set; }

        [DBColumn("trans_create2user")]
        public ObjectReference? CreateUser { get; set; }

        [DBColumn("trans_gdn2branch")]
        public ObjectReference? TransGDNBranch { get; set; }


        [DBColumn("ConsolidateEwayBills")]
        public string? ConsolidateEwayBills { get; set; }

        [DBColumn("isFinal")]
        public bool IsFinal { get; set; }

        [DBColumn("isReceived ")]
        public bool IsReceived { get; set; }

        public bool IsDisable { get; set; } = false;

        public bool IsReceiveDisable { get; set; } = false;


        public bool PageSource { get; set; } = false;


        [DBColumn("receive_date")]
        public DateTime? ReceiveDate { get; set; }

        [DBColumn("ischngallrtobr")]
        public bool ChangeAllToBranch { get; set; }

        

    }

    [ObjectInfo(@"db-object: TBL_TRANSFER_DETAILS; row-id-seqname: seq_TRANSFER_DETAILS;")]
    public class StockTransferDetail : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }


        [DBColumn("transdet2transfer_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("foc_obj_id")]
        public int FocObjId { get; set; }

        [DBColumn("foc_row_id")]
        public int FocRowId { get; set; }

        [DBColumn("transdet2lr_head")]
        public ObjectReference? lrID { get; set; } = new ObjectReference();

        public string? LrDate { get; set; }
        public Double? LrInvoiceValue { get; set; } = 0.0;
        public Double? LrAmount { get; set; } = 0.0;
        public Double? LrQuantity { get; set; } = 0.0;
        public Double? LrWeight { get; set; } = 0.0;
        public Double? LrChargedWeight { get; set; } = 0.0;
        public Double? LrActualWeight { get; set; } = 0.0;
        public string? LrConsignor { get; set; } = "";
        public string? LrConsignee { get; set; } = "";
        public string LrDeliveryArea { get; set; } = "";
        public string LrToBranch { get; set; } = "";
        public string LrDeliveryType { get; set; } = "";
        public Double? LrOrginalQuantity { get; set; } = 0.0;
        public Boolean DirectDelivery { get; set; } = true;
        public ObjectReference? LrPaymentType { get; set; } = new ObjectReference();




    }
    [ObjectInfo(@"db-object: TBL_TRANSFER_CHARGES; row-id-seqname: seq_TRANSFER_CHARGES;")]

    public class StockTransferCharges : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }


        [DBColumn("trans_chrg_det2trans_head")]
        public int ParentRowId { get; set; } = -1;


        [DBColumn("amount")]
        public Double? Amount { get; set; } = 0.0;

        [DBColumn("paid_dt")]
        public DateTime PaidDate { get; set; }

        [DBColumn("billedas_type_id")]
        public int? BillTypeId { get; set; } = 0;

        [DBColumn("paid_status")]
        public int? PaidStatus { get; set; } = 0;

        [DBColumn("foc_row_id")]
        public int? FoCRowID { get; set; } = 0;

        [DBColumn("foc_obj_id")]
        public int? FOCOBJID { get; set; } = 0;


        [DBColumn("trans_chrg2challen_head")]
        public ObjectReference? TransferChallan { get; set; }

        [DBColumn("trans_chrg_hd2chrg_hd")]
        public ObjectReference? ChargeHead { get; set; }

        [DBColumn("trans_chrg_to_be_paidby2bus_cust")]
        public ObjectReference? Customer { get; set; }

        [DBColumn("trans_chrg_owner2branch")]
        public ObjectReference? ChrgOwnerBR { get; set; }

        [DBColumn("trans_chrg_bp2app_elm")]
        public ObjectReference? chargebp { get; set; }

        [DBColumn("trans_chrg_bill_rec2bil_receipt")]
        public ObjectReference? chargebill { get; set; }

        [DBColumn("trans_against_bp2app_elm")]
        public ObjectReference? TransAgBP { get; set; }

        [DBColumn("trans_charges2reason")]
        public ObjectReference? ChargesReason { get; set; }

        public double? Freight { get; set; } = 0.0;
        public double?  Advance { get; set; } = 0.0;




    }
}
