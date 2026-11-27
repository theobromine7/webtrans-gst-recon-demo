using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster
{

    public class VehicleEntity
    {
        public VehicleMasterDataModel? vehicleMasterDataModel { get; set; }
        public List<VehicleDocuments>? vehicleDocuments { get; set; }
        public List<VehicleMasterAccessories>? vehicleMasterAccessories { get; set; }

        public List<VehicleMasterEmi>? vehicleMasterEmi { get; set; }


    }


    [ObjectInfo(@"db-object: tbl_VEHICLE_MASTER; row-id-seqname: seq_VEHICLE_MASTER;update-ignore:CreateDate,CreatedBy;
insert-ignore:UpdateDate,UpdatedBy;")]
    public class VehicleMasterDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("rto_no")]
        public string? RtoNumber { get; set; }
        [DBColumn("veh_vendor2account")]
        public ObjectReference? VehicleVendorAccount { get; set; }
        [DBColumn("vehicle2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }
        [DBColumn("vehicle_ownership2app_elm")]
        public ObjectReference? VehicleOwnershipType { get; set; }
        [DBColumn("veh_owner2contact")]
        public ObjectReference? VehicleOwnership { get; set; }
        [DBColumn("phone_no")]
        public string? PhoneNumber { get; set; }

        [DBColumn("chasis_no")]
        public string? ChasisNumber { get; set; }

        [DBColumn("eng_no")]
        public string? EngineNumber { get; set; }

        [DBColumn("milage")]
        //public double? Mileage { get; set; }
        public string? Mileage { get; set; }

        [DBColumn("start_reading")]
        //public double? StartReading { get; set; }
        public int? StartReading { get; set; }

        [DBColumn("reading_cycle")]
        //public double? ReadingCycle { get; set; }
        public int? ReadingCycle { get; set; }

        [DBColumn("purchase_dt")]
        public DateTime? PurchaseDate { get; set; }

        [DBColumn("permit_dt")]
        public DateTime? PermitDate { get; set; }

        [DBColumn("ins_from")]
        public DateTime? InsuranceFrom { get; set; }

        [DBColumn("ins_to")]
        public DateTime? InsuranceTo { get; set; }

        [DBColumn("rto_reg_dt")]
        public DateTime? RtoRegistrationDate { get; set; }

        [DBColumn("home_tax")]
        public DateTime? HomeTax { get; set; }

        [DBColumn("puc_dt")]
        public DateTime? PucDate { get; set; }

        [DBColumn("fitness_check")]
        public DateTime? FitnessCheckDate { get; set; }
        [DBColumn("createDate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updateDate")]
        public DateTime? UpdateDate { get; set; }



        [DBColumn("createdBy")]
        public ObjectReference? CreatedBy { get; set; }


        [DBColumn("updatedBy")]
        public ObjectReference? UpdatedBy { get; set; }



        [DBColumn("vehicle_std_distance")]
        public int? StandardDistance { get; set; }

        [DBColumn("vehicle_std_amnt")]
        public double? StandardAmount { get; set; }

        [DBColumn("vehicle2branch")]
        public ObjectReference? Branch { get; set; }

        [DBColumn("card_no")]
        public string? CardNumber { get; set; }

        [DBColumn("aadhar_no")]
        public string? AadharNumber { get; set; }
        [DBColumn("pan_no")]
        public string? VehiclePanNumber { get; set; }

        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }
        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;

        [DBColumn("make")]
        public string? VehicleMaker { get; set; }

        [DBColumn("year")]
        public string? Year { get; set; }

        [DBColumn("model")]
        public string? vehicleModel { get; set; }

        [DBColumn("drivername")]
        public string? DriverName { get; set; }

        [DBColumn("driver2drivermaster")]
        public ObjectReference? Driver { get; set; }

        [DBColumn("veh2ledger")]
        public ObjectReference? VehicleLedger { get; set; }

        [DBColumn("vehicledriver2contact")]
        public ObjectReference? DriverContact { get; set; }

        [DBColumn("insurence_no")]
        public string? InsuranceNumber { get; set; }

        [DBColumn("rc_no")]
        public string? RcNumber { get; set; }

        [DBColumn("rc_valid_till")]
        public DateTime? RcValidTill { get; set; }

        [DBColumn("fit_cert_no")]
        public string? FitnessCertificateNumber { get; set; }

        [DBColumn("fit_cert_valid_till")]
        public DateTime? FitnessCertificateValidTill { get; set; }

        [DBColumn("permit_no")]
        public string? PermitNumber { get; set; }

        [DBColumn("permit_valid_till")]
        public DateTime? PermitValidTill { get; set; }

        //[DBColumn("is_stellantis_veh")]
        //public Boolean? IsStellantisVehicle { get; set; }

        [DBColumn("veh_trip_status2applist_elm")]
        public ObjectReference? TripStatus { get; set; }

        [DBColumn("row_id2trip")]
        public int? CurrentTripRowId { get; set; }

        [DBColumn("gps_longitude")]
        public string? GpsLongitude { get; set; }

        [DBColumn("gps_latitude")]
        public string? GpsLatitude { get; set; }

        [DBColumn("gps_location")]
        public string? GpsLocation { get; set; }

        [DBColumn("gps_datetime")]
        public DateTime? GpsDateTime { get; set; }

        [DBColumn("location_source")]
        public string? LocationSource { get; set; }

        [DBColumn("Tracking_Source")]
        public string? TrackingSource { get; set; }

        [DBColumn("lhs_no")]
        public string? LhsNumber { get; set; }

        [DBColumn("dimensions")]
        public string? Dimensions { get; set; }

        [DBColumn("wheels")]
        public string? Wheels { get; set; }

        [DBColumn("safeweight")]
        public string? Safeweight { get; set; }


        [DBColumn("eng_type2app_elm")]
        public ObjectReference? EngineType { get; set; }
        [DBColumn("veh_cond_status2app_elm")]
        public ObjectReference? VehicleConditionStatus { get; set; }
        [DBColumn("veh2cost_center")]
        public ObjectReference? CostCenter { get; set; }

        //
        [DBColumn("bankname2bank")]
        public ObjectReference? BankName2Bank { get; set; }

        [DBColumn("loanamt")]
        public Double? LoanAmt { get; set; }

        [DBColumn("downpymntamt")]
        public Double? DownPymntAmt { get; set; }

        [DBColumn("monthlyemi")]
        public Double? MonthlyEmi { get; set; }

        [DBColumn("intrest")]
        public Double? Intrest { get; set; }

        [DBColumn("loanstartdate")]
        public DateTime? LoanStartDate { get; set; }

        [DBColumn("loanenddate")]
        public DateTime? LoanEndDate { get; set; }

        [DBColumn("tenturetype2applist")]
        public ObjectReference? TentureType2AppList { get; set; }

        [DBColumn("tollid")]
        public string? TollId { get; set; }

        [DBColumn("gpsid")]
        public string? GpsId { get; set; }
        [DBColumn("rto_reg_uptodt")]
        public DateTime? RtoValidUpto { get; set; }
        
        [DBColumn("driversal")]
        public Double? DriverSal { get; set; }
        

       [DBColumn("regstate2state")]
        public ObjectReference? VehicleRegisterState { get; set; }
        [DBColumn("rcpath")]
        public string? RcPath { get; set; }

        [DBColumn("insurancepath")]
        public string? InsurancePath { get; set; }

        [DBColumn("adharpath")]
        public string? AdharPath { get; set; }

        //
    }
    [ObjectInfo(@"db-object: tbl_VEHICLE_DOCUMENTS; row-id-seqname: seq_VEHICLE_DOCUMENTS;")]

    public class VehicleDocuments : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("doctype2applist")]
        public ObjectReference? DocType2AppList { get; set; }

        [DBColumn("rowid2vehiclemstr")]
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

        [DBColumn("Doc_No")]
        public string? DocNo { get; set; }

        [DBColumn("Doc_Remark")]
        public string? Remark { get; set; }
    }
    

    [ObjectInfo(@"db-object: Tbl_Vehicle_MasterAccessories; row-id-seqname: seq_Vehicle_MasterAccessories;")]
    public class VehicleMasterAccessories : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("part_no")]
        public ObjectReference? PartNo { get; set; }

        [DBColumn("rowid2vehiclemaster")]
        public int? ParentRowId { get; set; }

        [DBColumn("part_name")]
        public string? PartName { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("issue_date")]
        public DateTime? IssueDate { get; set; }

        [DBColumn("status")]
        public ObjectReference? Status { get; set; }

      
    }

    [ObjectInfo(@"db-object: Tbl_Vehicle_EmiDetail; row-id-seqname: seq_Tbl_Vehicle_EmiDetail;")]
    public class VehicleMasterEmi : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }


        [DBColumn("rowid2vehicleemi")]
        public int? ParentRowId { get; set; }

        [DBColumn("Year")]
        public int Year { get; set; }

        [DBColumn("Month")]
        public int Month { get; set; }

        [DBColumn("Amount")]
        public string? Amount { get; set; }


        [DBColumn("status")]
        public ObjectReference? Status { get; set; }

        [DBColumn("Issue_Date")]
        public DateTime? IssueDate { get; set; }

    }

}
