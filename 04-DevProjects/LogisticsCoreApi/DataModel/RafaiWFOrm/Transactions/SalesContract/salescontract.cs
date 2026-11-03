using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.SalesContract
{
    public class salescontractEntity
    {
        public SalesContractHead? salescontracthead { get; set; }
        public List<SalesContractDetail>? salescontractDetail { get; set; }

        public List<SalesContractCharges>? salescontractCharges { get; set; }

        public List<SalesContractAttachment>? salescontractAttachment { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_contract_head; row-id-seqname: seq_contract_head; update-ignore:CreatedBy,CreatedByBranch,CreateDate; insert-ignore:UpdateDate,UpdatedBy")]

    public class SalesContractHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("clone_rowid")]
        public int? CloneRowId { get; set; }

        [DBColumn("reference_no")]
        public string? ReferenceNumber { get; set; }

        [DBColumn("contract_id")]
        public string? ContractId { get; set; }
        [DBColumn("customer2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }
        [DBColumn("start_date")]
        public DateTime? StartDate { get; set; }
        [DBColumn("end_date")]
        public DateTime? EndDate { get; set; }
        [DBColumn("effective_date")]
        public DateTime? EffectiveDate { get; set; }
        [DBColumn("status2app_elm")]
        public ObjectReference? ContractStatus { get; set; }

        [DBColumn("c_status_2app_list_elm")]
        public ObjectReference? Status { get; set; }

        [DBColumn("ContractType_2app_list_elm")]
        public ObjectReference? ContractType { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("create_user")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("modify_user")]
        public ObjectReference? UpdatedBy { get; set; }
        [DBColumn("branch2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("isselfcontract")]
        public Boolean? IsSelfContract { get; set; }


        [DBColumn("is_item")]
        public Boolean? IsItem { get; set; }

        [DBColumn("is_lrtype")]
        public Boolean? IsLrType { get; set; }

        [DBColumn("is_pkgtype")]
        public Boolean? IsPkgType { get; set; }

        [DBColumn("is_vehicletype")]
        public Boolean? IsVehicleType { get; set; }


        [DBColumn("is_consignor")]
        public Boolean? IsConsignor { get; set; }

        [DBColumn("is_consignee")]
        public Boolean? IsConsignee { get; set; }
        [DBColumn("is_collectiontype")]
        public Boolean? IsCollectionType { get; set; }
        [DBColumn("is_deliverytype")]
        public Boolean? IsDeliveryType { get; set; }

        [DBColumn("km_slab")]
        public Boolean? KmSlab { get; set; }

        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;


        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_contract_details; row-id-seqname: seq_contract_detail;")]

    public class SalesContractDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("contract_id2contract_head")]
        public int ParentRowId { get; set; }
        [DBColumn("geo_scope2app_elm")]
        public ObjectReference? GeoScope { get; set; }
        [DBColumn("club2app_list")]
        public ObjectReference? Club { get; set; }
        [DBColumn("from_location")]
        public ObjectReference? FromLocation { get; set; }
        [DBColumn("to_location")]
        public ObjectReference? ToLocation { get; set; }
        [DBColumn("transport_mode2app_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("charge2charge_head")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("km_start")]
        public int FromKm { get; set; }
        [DBColumn("km_end")]
        public int ToKm { get; set; }
        [DBColumn("weight_start")]
        public int UnitStart { get; set; }
        [DBColumn("weight_end")]
        public int UnitEnd { get; set; }
        [DBColumn("minimum_weight")]
        public int MinimumWeight { get; set; }
        [DBColumn("charge_unit2app_elm")]
        public ObjectReference? ChargeUnit { get; set; }
        [DBColumn("charge_apply_type2app_elm")]
        public ObjectReference? ChargeType { get; set; }
        [DBColumn("rate_amount")]
        public double RateAmount { get; set; }
        [DBColumn("consignor2bus_cust")]
        public ObjectReference? Consignor { get; set; }
        [DBColumn("consignee2bus_cust")]
        public ObjectReference? Consignee { get; set; }

        [DBColumn("Pkg_type2app_elm")]
        public ObjectReference? PkgType { get; set; }


        [DBColumn("item2item_master")]
        public ObjectReference? Item { get; set; }


        [DBColumn("vehicle_type2app_elm")]
        public ObjectReference? VehicleType { get; set; }

        [DBColumn("lr_type2app_elm")]
        public ObjectReference? LrType { get; set; }
        [DBColumn("collection_type2app_elm")]
        public ObjectReference? CollectionType { get; set; }
        [DBColumn("delivery_type2app_elm")]
        public ObjectReference? DeliveryType { get; set; }

        [DBColumn("minAmt")]
        public Double MinAmt { get; set; }

        [DBColumn("is_club_charges")]
        public Boolean IsClubCharges { get; set; } = false;
    }


    [ObjectInfo(@"db-object: tbl_contract_charges; row-id-seqname: seq_contract_charges;")]

    public class SalesContractCharges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("contract_id2contract_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("charge2charge_head")]
        public ObjectReference? ChargeHeads { get; set; }

        [DBColumn("charge_apply2app_list_elm")]
        public ObjectReference? ChargesApply { get; set; }


        [DBColumn("amount")]
        public Double Amount { get; set; }

        [DBColumn("min_amount")]
        public Double MinAmt { get; set; }

    }




    [ObjectInfo(@"db-object: TBL_CONTRACT_ATTACHMENT; row-id-seqname: seq_tbl_contract_attachment;")]
    public class SalesContractAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("scontract_attachment2scontract_head")]
        public int ParentRowId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }


        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }


    }
}
