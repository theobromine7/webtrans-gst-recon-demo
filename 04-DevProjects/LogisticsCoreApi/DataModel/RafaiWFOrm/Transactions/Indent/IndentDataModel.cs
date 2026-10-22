using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Indent
{
    public class IndentEntity
    {
        public IndentHead indentHead { get; set; }
        public List<LrCharges> lrCharges { get; set; }
        public List<IndentDetail> IndentDetails { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_indent_head; row-id-seqname: seq_head; update-ignore: LrId,IndentBusinessUnits,createdDate,createdBy,CrtuserIP; insert-ignore: IndentBusinessUnits,updatedDate,updatedBy,UpduserIP;")]
    public class IndentHead : BaseDataObject
    {
        [DBColumn("row_id")] 
        public int RowId { get; set; }                                                                  	                                             
        public sbyte ContractExecuteStage { get; set; }                                                 				 
        [DBColumn("lr_id")]                                                                             				 
        public string LrId { get; set; }                                                                			 
        [DBColumn("creation_dt")]                                                                       				 
        public DateTime? CreationDate { get; set; }                                                     			 
                                                                                             						 
        public Boolean IsLrEntryEditable { get; set; }                                                  								 
        public Boolean IsLrEntryPrintable { get; set; }                                                 						 
        public Boolean IsChallanPrepared { get; set; }                                                  				 
        public Boolean IsGdmPrepared { get; set; }                                                      							 
                                                          					 
        [DBColumn("grand_total")]                                                                       				 
        public Double? GrandTotal { get; set; }                                                         			 
        //[DBColumn("lr_stationary_id")]                                                                  							 
        //public string StationaryId { get; set; }                                                        			 
        [DBColumn("cust_lr_id")]                                                                        							 
        public string CustLrId { get; set; }                                                            						 
        [DBColumn("quatation_no")]                                                                      					 
        public string ContractId { get; set; }                                                          				 
        [DBColumn("invoice_value")]                                                                     							 
        public Double? InvoiceValue { get; set; }                                                       						 
        [DBColumn("invoice_no")]                                                                        						 
        public string InvoiceNumber { get; set; }                                                       					 
        [DBColumn("lr_total_qty")]                                                                      						 
        public Double? TotalQty { get; set; }                                                           					 
        [DBColumn("lr_total_weight")]                                                                   						 
        public Double? TotalWeight { get; set; }                                                        			 
        [DBColumn("remarks")]                                                                           				 
        public string Remarks { get; set; }                                                             						 
                                                                                                        					 
        //[DBColumn("contact_info")]                                                                      					 
        //public string ContactInfo { get; set; }                                                         				 
                                                                                                        			 
        //[DBColumn("challan_no")]                                                                        					 
        //public string FranchiseChallanNo { get; set; }                                                  					 
        //[DBColumn("challan_date")]                                                                      					 
        //public DateTime? FranchiseChallanDate { get; set; }                                             				 
        //[DBColumn("lr_franchise2bus_cust")]                                                             					 
        //public ObjectReference FranchiseAgent { get; set; }                                              				 
        //[DBColumn("foc")]                                                                                					 
        //public Double? Foc { get; set; }                                                                				 
        //[DBColumn("esugamno")]                                                                           				 
        //public string ESugamNo { get; set; }                                                            							 
        public Boolean DirectPrint { get; set; }                                                        					 
        //[DBColumn("is_cod")]                                                                            			 
        //public int IsCod { get; set; }                                                                  		 
        //[DBColumn("cod_amount")]                                                                        					 
        //public Double? CodAmount { get; set; }                                                          						 
        [DBColumn("reporting_date")]                                                                     					 
        public DateTime? ReportingDate { get; set; }                                                    				 
        [DBColumn("cc_attach")]                                                                         		 
        public Boolean CCAttach { get; set; }                                                           						 
        [DBColumn("is_pod_created")]                                                                    					 
        public int IsPodCreated { get; set; }                                                           				 
        [DBColumn("isviewedinloadingsheet")]                                                            					 
        public int IsViewedInLoadingSheet { get; set; }                                                 					 
        //[DBColumn("ser_tax")]                                                                           						 
        //public Double? ServiceTax { get; set; }                                                         					 
        [DBColumn("pvtremarks")]                                                                        				 
        public string PVTRemarks { get; set; }                                                          					 
        [DBColumn("innerqty")]                                                                          					 
        public int InnerQty { get; set; }
        [DBColumn("driver_name")]
        public string? DriverName { get; set; }
        [DBColumn("driver_contact")]
        public string? DriverCellNo { get; set; }
        //[DBColumn("airdet")]                                                                            				 
        //public string AirDetails { get; set; }                                                          						 
        [DBColumn("self")]                                                                              						 
        public Boolean Self { get; set; }                                                               					 
        [DBColumn("eway_bill_no")]                                                                      					 
        public string EwayBillNo { get; set; }
        [DBColumn("franchise_ref_no")]
        public string? FranchiseRefNo { get; set; }
        [DBColumn("lr_head2challan")]                                                                   					 
        public ObjectReference ChallanId { get; set; }                                                  					 
                                              	
        [DBColumn("lr_coll_typ2coll_typ")]                                                              					 
        public ObjectReference CollectionType { get; set; }                                             												  
        [DBColumn("lr_cor2bc_cust")]
        public ObjectReference Consignor { get; set; }
        [DBColumn("ConsignorMobileNo")]
        public string? ConsignorMobile { get; set; }
        [DBColumn("consignor_gst_no")]
        public string? ConsignorGstNo { get; set; }
        public Boolean IsWalkinConsignor { get; set; }
        public string WalkinConsignor { get; set; }
        public string WalkinConsignorPincode { get; set; }
        [DBColumn("lr_con2bc_cust")]
        public ObjectReference Consignee { get; set; }
        [DBColumn("ConsigneeMobileNo")]
        public string? ConsigneeMobile { get; set; }
        [DBColumn("consignee_gst_no")]
        public string? ConsigneeGstNo { get; set; }
        public Boolean IsWalkinConsignee { get; set; }
        public string WalkinConsignee { get; set; }
        public string WalkinConsigneePincode { get; set; }
        [DBColumn("lr_billingparty2bc_cust")] 
        public ObjectReference BillingParty { get; set; }
        [DBColumn("billing_party_gst_no")]
        public string BillingPartyGstNo { get; set; }
        [DBColumn("lr_frm2branch")]
        public ObjectReference FromBranch { get; set; }
        public int FromBranchStateRowId { get; set; }
        [DBColumn("lr_to2branch")]
        public ObjectReference ToBranch { get; set; }
        public int ToBranchStateRowId { get; set; }
        [DBColumn("lr_del_area2area")]
        public ObjectReference DeliveryArea { get; set; }
        [DBColumn("lr_delat_addres")]
        public string DeliveryAreaDetails { get; set; }
        [DBColumn("lr_colled_at2area")]
        public ObjectReference CollectionArea { get; set; }
        [DBColumn("lr_created_at2branch")]
        public ObjectReference CreatedByBranch { get; set; }
        //[DBColumn("lr_chrg2chrg_tmpl")]
        //public ObjectReference ChargeTmpl { get; set; }
        //[DBColumn("lr_taxed2tax_tmpl")]
        //public ObjectReference TaxTmpl { get; set; }
        [DBColumn("lr_vehicle_type2app_elm")]
        public ObjectReference VehicleType { get; set; }
        [DBColumn("lr_del_typ2app_elm")]
        public ObjectReference DeliveryType { get; set; }
        [DBColumn("lr_ops_status2app_elm")]
        public ObjectReference OperationalStatus { get; set; }
        [DBColumn("lr_type2app_elm")]
        public ObjectReference LrType { get; set; }
        [DBColumn("lr_current_br2site")]
        public ObjectReference CurrentBranch { get; set; }
        [DBColumn("lr_payment_type2app_elm")]
        public ObjectReference PaymentType { get; set; }
        [DBColumn("lr_created_for2account")]
        public ObjectReference CreatedForAccount { get; set; }
        //[DBColumn("lr_route2route_master")]
        //public ObjectReference Route { get; set; }
        [DBColumn("lr_billing_status2app_elm")]
        public ObjectReference BillingStatus { get; set; }
        [DBColumn("lr_created2bus_dept")]
        public ObjectReference CreatedForBusDept { get; set; }
        //[DBColumn("lr_coll_status2app_elm")]
        //public ObjectReference CollectionStatus { get; set; }
        [DBColumn("lr_coll_addr2adderss")]
        public ObjectReference CollectionAddress { get; set; }
        [DBColumn("lr_del_addr2address")]
        public ObjectReference DeliveryAddress { get; set; }
        [DBColumn("lr_state2app_elm")]
        public ObjectReference LrState { get; set; }
        [DBColumn("billing_station2branch")]
        public ObjectReference BillingStationBranch { get; set; }
        [DBColumn("pod_station")]
        public ObjectReference pod_station { get; set; }
        [DBColumn("stax_applicable_to2app_elm")]
        public ObjectReference ServiceTaxPayableBy { get; set; }
        //[DBColumn("insurance_by2app_elm")]
        //public ObjectReference InsuranceBy { get; set; }
        //[DBColumn("insured_by2app_elm")]
        //public ObjectReference InsuranceCompany { get; set; }
        [DBColumn("lr_cntct2contact")]
        public ObjectReference Contact { get; set; }
        [DBColumn("lr_vehicle2vehicle")]
        public ObjectReference VehicleNo { get; set; }
        //[DBColumn("parking_id")]
        //public string ParkingId { get; set; }
        [DBColumn("lr_payable2app_elm")]
        public ObjectReference PayableBy { get; set; }
        //[DBColumn("lr_gdn2branch")]
        //public ObjectReference GowdownBranch { get; set; }
        [DBColumn("lr_cc_type2app_elm")]
        public ObjectReference CCType { get; set; }
        [DBColumn("lr_tocity")]
        public ObjectReference ToCity { get; set; }
        [DBColumn("lr_city2city")]
        public ObjectReference City { get; set; }
        //[DBColumn("lr_reciptmode2app_elm")]
        //public ObjectReference ReceiptMode { get; set; }
        [DBColumn("lr_transmode2app_elm")]
        public ObjectReference TransportMode { get; set; }
        [DBColumn("specail_instruction")]
        public ObjectReference ModificationReason { get; set; }
        public string PartyName { get; set; }
        public string PartyGstNo { get; set; }
        public string AddressLine1 { get; set; }
        public string AddressLine2 { get; set; }
        public string AddressPincode { get; set; }
        public ObjectReference AddressCountry { get; set; }
        public ObjectReference AddressState { get; set; }
        public ObjectReference AddressDistrict { get; set; }
        public ObjectReference AddressCity { get; set; }
        public string NewVehicleNo { get; set; }
        public ObjectReference Vendor { get; set; }
        public ObjectReference NewVehicleType { get; set; }

        //[DBColumn("stnreceivedate")]
        //public DateTime? StnReceiveDate { get; set; }

        public Boolean IsStnReceived { get; set; }


        [DBColumn("movement_type2App_elm")]
        public ObjectReference MovementType { get; set; }

        //[DBColumn("from_bank2App_elm")]
        //public ObjectReference FromBank { get; set; }

        //[DBColumn("to_bank2App_elm")]
        //public ObjectReference ToBank { get; set; }

        //[DBColumn("from_region2region")]
        //public ObjectReference FromRegion { get; set; }
        //[DBColumn("to_region2region")]
        //public ObjectReference ToRegion { get; set; }

        public ObjectReference FromPin { get; set; }
        public ObjectReference FromCity { get; set; }
        public ObjectReference FromDistrict { get; set; }
        public ObjectReference FromState { get; set; }
        [DBColumn("from_address")]
        public string FromAddress { get; set; }

        public ObjectReference ToPin { get; set; }

        public ObjectReference ToDistrict { get; set; }
        public ObjectReference ToState { get; set; }

        [DBColumn("to_address")]
        public string ToAddress { get; set; }

        [DBColumn("distance")]
        public double Distance { get; set; }
        //[DBColumn("invoice_date")]
        //public DateTime? InvoiceDate { get; set; }


        //[DBColumn("from_site_id")]
        //public string FromSiteId { get; set; }

        //[DBColumn("to_site_id")]
        //public string ToSiteId { get; set; }

        //[DBColumn("from_warehouse2branch")]
        //public ObjectReference FromWarehouse { get; set; }

        //[DBColumn("to_warehouse2branch")]
        //public ObjectReference ToWarehouse { get; set; }

        [DBColumn("reference_no")]
        public string ReferenceNumber { get; set; }

        //[DBColumn("is_local_collection")]
        //public Boolean? IsLocalCollection { get; set; }

        //[DBColumn("is_local_delivery")]
        //public Boolean? IsLocalDelivery { get; set; }

        //[DBColumn("directory")]
        //public string Directory { get; set; }

        //[DBColumn("foc_ref2lr_head")]
        //public ObjectReference FocRefId { get; set; }
        //[DBColumn("item_category2category")]
        //public ObjectReference ItemCategory { get; set; }

        [DBColumn("location2location")]
        public ObjectReference Location { get; set; }

        [DBColumn("business_unit2business_unit")]
        public ObjectReference CBusinessUnit { get; set; }

        public ObjectReference CustomerAddress { get; set; }

        public ObjectReference CustomerBranch { get; set; }


        [DBColumn("cargo_ready_date")]
        public DateTime? CargoReadyDate { get; set; }

        //newcolumn
        [DBColumn("tarrif_type2App_elm")]
        public ObjectReference TarrifType { get; set; }

        [DBColumn("transporter2bus_cust")]
        public ObjectReference Transporter { get; set; }


        [DBColumn("customer2bus_cust")]
        public ObjectReference Customer { get; set; }



        [DBColumn("threepl2bus_cust")]
        public ObjectReference ThreePL { get; set; }

        [DBColumn("expected_collection_date")]
        public DateTime? ExpectedCollectionDate { get; set; }

        [DBColumn("Revised_expected_collection_date")]
        public DateTime? RevisedExpectedCollectionDate { get; set; }

        //[DBColumn("Revised_expected_collection2reason_mst")]
        //public ObjectReference RevisedExpectedCollectionReason { get; set; }

        //[DBColumn("Revised_expected_Delivery2reason_mst")]
        //public ObjectReference RevisedExpectedDeliveryReason { get; set; }

        //[DBColumn("buyer")]
        //public string Buyer { get; set; }

        [DBColumn("indent_mode2app_list_elm")]
        public ObjectReference IndentMode { get; set; }

        //[DBColumn("route")]
        //public string RouteName { get; set; }

        //[DBColumn("failure_reason")]
        //public string FailureReason { get; set; }

        //[DBColumn("planing_failure_reason")]
        //public string PlaningFailureReason { get; set; }

        //[DBColumn("utilization_failure_reason")]
        //public string UtilizationFailureReason { get; set; }

        [DBColumn("vehicletype_trans2app_elm")]
        public ObjectReference VehicleTypeTransporter { get; set; }

        [DBColumn("servicetype_trans2app_elm")]
        public ObjectReference ServiceTypeTransporter { get; set; }

        [DBColumn("tarriftype_trans2app_elm")]
        public ObjectReference TarrifTypeTransporter { get; set; }

        [DBColumn("billingtype_trans2app_elm")]
        public ObjectReference BillingTypeTransporter { get; set; }



        [DBColumn("vehicle_utilization")]
        public Double? VehicleUtilization { get; set; }

        public int VehicleCapacity { get; set; }


        [DBColumn("KPI_1")]
        public Boolean KPI1 { get; set; }

        [DBColumn("KPI_2")]
        public Boolean KPI2 { get; set; }

        [DBColumn("KPI_3")]
        public Boolean KPI3 { get; set; }

        [DBColumn("KPI_4")]
        public Boolean KPI4 { get; set; }

        [DBColumn("KPI_5")]
        public Boolean KPI5 { get; set; }

        [DBColumn("KPI_6")]
        public Boolean KPI6 { get; set; }

        [DBColumn("KPI_7")]
        public Boolean KPI7 { get; set; }

        [DBColumn("KPI_8")]
        public Boolean KPI8 { get; set; }

        [DBColumn("KPI_9")]
        public Boolean KPI9 { get; set; }

        [DBColumn("KPI_10")]
        public Boolean KPI0 { get; set; }

        [DBColumn("KPI_11")]
        public Boolean KPI11 { get; set; }

        [DBColumn("KPI_12")]
        public Boolean KPI12 { get; set; }

        [DBColumn("KPI_13")]
        public Boolean KPI13 { get; set; }

        [DBColumn("is_express")]
        public Boolean IsExpress { get; set; }

        [DBColumn("Is_UserInputExpectedDeliveryDate")]
        public Boolean IsUserInputExpectedDeliveryDate { get; set; }

        [DBColumn("is_express_transporter")]
        public Boolean IsExpressTransporter { get; set; }

        [DBColumn("buyer2contact")]
        public ObjectReference Buyer { get; set; }

        [DBColumn("revised_schedule_date")]
        public DateTime? RevisedScheduleDate { get; set; }

        //[DBColumn("crossdock2branch")]
        //public ObjectReference CrossdockBranch { get; set; }

        public string GcId { get; set; }
        public DateTime? ThreePLAssignedDate { get; set; }
        public DateTime? ThreePLAcceptedDate { get; set; }
        public DateTime? VehicleAssignedDate { get; set; }
        public DateTime? WorkingDate { get; set; }

        [DBColumn("IndentBusinessUnits")]
        public int IndentBusinessUnits { get; set; }

        public List<IndentBusinessUnit> DeliveryBusinessUnits { get; set; }

        public ObjectReference Rfq { get; set; }

        [DBColumn("row_id2load")]
        public ObjectReference TenderLoadRowId { get; set; }

        [DBColumn("ShipmentNumber2shipment")]
        public string TenderShipmentNumber { get; set; }


        //[DBColumn("PickedVolume")]
        //public string PickedVolume { get; set; }

        public Boolean IsRevisedCollDt { get; set; }
        public Boolean IsRevisedDelDt { get; set; }

        public string ConsignorBusinessUnit { get; set; }
        public string ConsigneeBusinessUnit { get; set; }

        [DBColumn("TotalPlanned_CBM")]
        public Double? TotalPlannedCBM { get; set; }

        [DBColumn("is_autoindent")]
        public Boolean isautoindent { get; set; }

        [DBColumn("createdDate")]
        public DateTime? EntryDate { get; set; }

        [DBColumn("createdBy")]
        public ObjectReference createdBy { get; set; }

        [DBColumn("CrtuserIP")]
        public string CrtuserIP { get; set; }

        [DBColumn("updatedDate")]
        public DateTime UpdatedDate { get; set; }

        [DBColumn("updatedBy")]
        public ObjectReference updatedBy { get; set; }

        [DBColumn("UpduserIP")]
        public string UpduserIP { get; set; }

        [DBColumn("MultipointPickupDelivery")]
        public Boolean MultipointPickupDelivery { get; set; }


        [DBColumn("MultiAddress")]
        public string? MultiAddress { get; set; }

        public IndentHead()
        {
            DirectPrint = true;
            ContractExecuteStage = -1;
            IsLrEntryEditable = true;
            IsLrEntryPrintable = true;
            IsGdmPrepared = false;
            IsChallanPrepared = false;
            IsWalkinConsignor = false;
            IsWalkinConsignee = false;


        }
    }

    [ObjectInfo(@"db-object: tbl_indent_details; row-id-seqname: seq_detail;")]
    public class IndentDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_details2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("item_rate")]
        public Double? ItemRate { get; set; }
        public Double? ContractRate { get; set; }
        [DBColumn("item_qty")]
        public Double? ItemQty { get; set; }
        [DBColumn("item_act_wt")]
        public Double? ItemActualWeight { get; set; }
        [DBColumn("item_charged_wt")]
        public Double? ItemChargedWeight { get; set; }
        [DBColumn("invoice_no")]
        public string InvoiceNo { get; set; }
        [DBColumn("invoice_amt")]
        public Double? InvoiceAmount { get; set; }
        //[DBColumn("job_no")]
        //public string JobNo { get; set; }
        [DBColumn("po_no")]
        public string PoNo { get; set; }
        //[DBColumn("hawb_no")]
        //public string HawbNo { get; set; }
        //[DBColumn("be_no")]
        //public string BeNo { get; set; }		
        [DBColumn("distance")]
        public Double? Distance { get; set; }
        [DBColumn("item_length")]
        public Double? ItemLength { get; set; }
        [DBColumn("item_height")]
        public Double? ItemHeight { get; set; }
        [DBColumn("item_width")]
        public Double? ItemWidth { get; set; }
        [DBColumn("lr_consgmt_charges")]
        public int ConsgmtCharges { get; set; }
        [DBColumn("cntr_coll_chrg")]
        public int CollectionCharges { get; set; }
        [DBColumn("cntr_delv_chrg")]
        public int DeliveryCharges { get; set; }
        [DBColumn("cntr_godwn_chrg")]
        public int GodownCharges { get; set; }
        [DBColumn("lr_items2app_elm")]
        public ObjectReference ItemType { get; set; }
        [DBColumn("item_desc")]
        public string ItemDescription { get; set; }
        [DBColumn("lr_pkg_type2app_elm")]
        public ObjectReference PackingType { get; set; }
        [DBColumn("lr_gen_units2app_elm")]
        public ObjectReference GeneralUnits { get; set; }
        [DBColumn("invoicedate")]
        public DateTime? InvoiceDate { get; set; }
        [DBColumn("partno")]
        public string PartNo { get; set; }
        [DBColumn("pieces")]
        public string Pieces { get; set; }
        [DBColumn("edi_no")]
        public string EdiNo { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }

        [DBColumn("Item2ItemMaster")]
        public ObjectReference Part { get; set; }
        public string Model { get; set; }
        public string Make { get; set; }
        [DBColumn("serial_no")]
        public string SerialNo { get; set; }
        [DBColumn("stockId2warehouse")]
        public string StockId { get; set; }



        [DBColumn("source_site_id")]
        public ObjectReference SourceSiteId { get; set; }

        public int WarehouseQty { get; set; }
        public int ItemCategory { get; set; }

        [DBColumn("remark")]
        public string Remark { get; set; }

        [DBColumn("eway_bill_no")]
        public string EwayBillNo { get; set; }

        [DBColumn("eway_bill_date")]
        public DateTime? EwayBillDate { get; set; }

        [DBColumn("eway_bill_validupto")]
        public DateTime? EwayBillValidupto { get; set; }

        [DBColumn("Planned_CBM")]
        public Double? PlannedCBM { get; set; }

        public IndentDetail()
        {
            ContractRate = 0;
        }
    }
    [ObjectInfo(@"db-object: tbl_indent_business_unit;row-id-seqname: seq_indent_business_unit;")]
    public class IndentBusinessUnit : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("indent_id2Indent_head")]
        public int ParentRowId { get; set; }
        [DBColumn("business_unit2business_unit")]
        public ObjectReference BusinessUnit { get; set; }
    }

    //[ObjectInfo(@"db-object: tbl_lr_charges;row-id-seqname: seq_lr_charges;")]
    [ObjectInfo(@"db-object: tbl_lr_charges; row-id-dblib-object: lr_charges;")]
    public class LrCharges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_chrg_item2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("lr_chrg_hd2chrg_hd")]
        public ObjectReference ChargeHead { get; set; }
        [DBColumn("lr_chrg_bp2app_elm")]
        public ObjectReference ChargeBusinessProcess { get; set; }
        [DBColumn("billed_rowid")]
        public int BilledRowId { get; set; }
        [DBColumn("lr_chrg_bp_owner2branch")]
        public ObjectReference BusinessProcessOwner { get; set; }
        public string ChargeCode { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }

        public LrCharges()
        {
            BilledRowId = 0;
        }
    }

}
