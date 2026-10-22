-- SQL Server: GDM, DRS, LAR, Settlement and Delivery/POD. Run in the application database.
-- Combined columns, verified LR browse fix and GDM read projections.
-- Apply required API save integration from ALL-PACKAGE-SCANNING-MODEL-CHANGES.txt.
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF OBJECT_ID('dbo.tbl_gdm_head','U') IS NULL THROW 50001,'Missing table dbo.tbl_gdm_head. Check database/schema.',1;
 IF COL_LENGTH('dbo.tbl_gdm_head','Scanned_Total_QTY') IS NULL
  ALTER TABLE dbo.tbl_gdm_head ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_package_scan_0 DEFAULT(0);
 IF OBJECT_ID('dbo.tbl_gdm_details','U') IS NULL THROW 50001,'Missing table dbo.tbl_gdm_details. Check database/schema.',1;
 IF COL_LENGTH('dbo.tbl_gdm_details','Scanned_QTY') IS NULL
  ALTER TABLE dbo.tbl_gdm_details ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_package_scan_1 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_TEMPOSHEET_HEAD','U') IS NULL THROW 50001,'Missing table dbo.TBL_TEMPOSHEET_HEAD. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_TEMPOSHEET_HEAD','Scanned_Total_QTY') IS NULL
  ALTER TABLE dbo.TBL_TEMPOSHEET_HEAD ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_package_scan_2 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_TEMPOSHEET_DET','U') IS NULL THROW 50001,'Missing table dbo.TBL_TEMPOSHEET_DET. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_TEMPOSHEET_DET','Scanned_QTY') IS NULL
  ALTER TABLE dbo.TBL_TEMPOSHEET_DET ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_package_scan_3 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_LAR_HEAD','U') IS NULL THROW 50001,'Missing table dbo.TBL_LAR_HEAD. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_LAR_HEAD','Scanned_Total_QTY') IS NULL
  ALTER TABLE dbo.TBL_LAR_HEAD ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_package_scan_4 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_LAR_DETAILS','U') IS NULL THROW 50001,'Missing table dbo.TBL_LAR_DETAILS. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_LAR_DETAILS','Scanned_QTY') IS NULL
  ALTER TABLE dbo.TBL_LAR_DETAILS ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_package_scan_5 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_Settlement_Head','U') IS NULL THROW 50001,'Missing table dbo.TBL_Settlement_Head. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_Settlement_Head','Scanned_Total_QTY') IS NULL
  ALTER TABLE dbo.TBL_Settlement_Head ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_package_scan_6 DEFAULT(0);
 IF OBJECT_ID('dbo.tbl_settlement_detail','U') IS NULL THROW 50001,'Missing table dbo.tbl_settlement_detail. Check database/schema.',1;
 IF COL_LENGTH('dbo.tbl_settlement_detail','Scanned_QTY') IS NULL
  ALTER TABLE dbo.tbl_settlement_detail ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_package_scan_7 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_DS_HEAD','U') IS NULL THROW 50001,'Missing table dbo.TBL_DS_HEAD. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_DS_HEAD','Scanned_Total_QTY') IS NULL
  ALTER TABLE dbo.TBL_DS_HEAD ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_package_scan_8 DEFAULT(0);
 IF OBJECT_ID('dbo.TBL_POD_DETAILS','U') IS NULL THROW 50001,'Missing table dbo.TBL_POD_DETAILS. Check database/schema.',1;
 IF COL_LENGTH('dbo.TBL_POD_DETAILS','Scanned_QTY') IS NULL
  ALTER TABLE dbo.TBL_POD_DETAILS ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_package_scan_9 DEFAULT(0);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK;
 THROW;
END CATCH;
-- Each operation has independent counts. Existing records start at zero; do not copy counts between operations.

-- OPTIONAL READ-ONLY GDM DIAGNOSIS (run separately, substitute the actual GDM head row_id):
-- DECLARE @GdmHeadRowId INT = <actual saved GDM row_id>;
-- SELECT h.row_id, h.gdm_id, h.Scanned_Total_QTY,
--        COALESCE(SUM(d.Scanned_QTY),0) AS PhysicalDetailScannedQty
-- FROM dbo.tbl_gdm_head h LEFT JOIN dbo.tbl_gdm_details d
-- ON d.gdm_det2gdm_head=h.row_id
-- WHERE h.row_id=@GdmHeadRowId
-- GROUP BY h.row_id,h.gdm_id,h.Scanned_Total_QTY;
-- Retain the existing active-row predicate if physical details are soft-deleted.
-- Header=3/items=0 => fix detail save/conversion. Items=3/API grouped CN=0 => fix read projection.

GO
-- LR browse fix: inclusive end date, exclusive next-day boundary.
-- Database deployment only; this file has not been run against the server.
-- Based on the deployed procedure inspected on 2026-10-05; other filters/projections preserved.
-- Run through SSMS/sqlcmd (GO is a client batch separator).
-- exec lgt_sp_lr_getSearchBrowseResult null,null,null,-1,-1,null,268436231,'Open',268436373,'','',1
ALTER PROCEDURE [dbo].[lgt_sp_lr_getSearchBrowseResult](
 @sLrId varchar(50) = null,
 @reference_no varchar(50) = null,
 @dCreatedDate Datetime2(7) = null,
 @sConsignor int = -1,
 @sConsignee int = -1,
 @sLrOpsStatus varchar(50) = null ,
 @nLoginUser int = null  ,
 @TabChoice varchar(50) ,
 --@sVehicleNo VARCHAR(50) = null
 @nUserLoginBranch int = null,
 @dFromDate date,
 @dToDate date
 --@bIsFromApp bit=null
)
as
begin


declare  @sBillingParty varchar(50) = null,
 @sToCity varchar(50) = null,
 @sFromBranch varchar(50) = null,
 @dCreatedDateTo varchar(50) = null ,
 @sFromSiteId varchar(50) = null  ,
 @sToSiteId varchar(50) = null,
 @dCollectionDate Datetime2(7) = null


declare @sLrIdSniffed varchar(50) = isnull(@sLrId, '%');
declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');
declare @dCreatedDateSniffed  Datetime2(7) = isnull(@dCreatedDate, '2013-01-01');
declare @dCollectionDateSniffed  Datetime2(7) = @dCollectionDate;

declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');
declare @sFromBranchSniffed varchar(50) = isnull(@sFromBranch, '%');
--declare @sConsignorSniffed varchar(200) = isnull(@sConsignor, -1);
--declare @sConsigneeSniffed varchar(200) = isnull(@sConsignee, -1);
--declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, -1);
declare @dCreatedDateToSniffed  varchar(50)= isnull(@dCreatedDateTo, '9999-01-01');
--declare @sFromSiteIdSniffed  varchar(50)= isnull(@sFromSiteId, '%');
--declare @sToSiteIdSniffed  varchar(50)= isnull(@sToSiteId, '%');
declare @nLoginUserRowIdSniffed int=@nLoginUser;

  ---Fetch logged in user access class
 declare @access_class_row_id int, @sAccessClass varchar(100);

 select @access_class_row_id = user_role_map2user_role from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed
 select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id

 --Fetch party row_id associated with loggedin user
 Declare @nLoginBusCust int=null, @nFM3PLBusCust int;
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK) where contact_user2user=@nLoginUser



--declare @nPageSizeSniffed int=@nPageSize;
  IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT NULL
BEGIN
  DROP TABLE #T_LR_ID
END
create table #T_LR_ID(row_id int);


INSERT INTO #T_LR_ID
select
 a.row_id
from
 tbl_lr_head a WITH (NOLOCK)
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id
 left join  tbl_bus_cust con WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id
 left join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id
 left join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id
 LEFT OUTER JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK) ON a.lr_vehicle2vehicle = vm.row_id


 where
  (
        (@TabChoice = 'Closed'
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477 ))
        )
        OR
        (@TabChoice = 'Open'
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477 ))
        )
	 )
	 AND (@dFromDate IS NULL OR a.creation_dt >= @dFromDate)
    AND (@dToDate IS NULL OR a.creation_dt < DATEADD(DAY, 1, @dToDate))
	and	a.creation_dt >= '2023-01-01'

  --AND  CAST(a.lr_id AS VARCHAR) = @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%'
 AND (@sLrIdSniffed = '%' OR CAST(a.lr_id AS VARCHAR) LIKE @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%' OR vm.rto_no LIKE '%' + @sLrIdSniffed + '%')

  --and ( @sConsignor =-1 or cor.row_id = @sConsignor)
  --and ( @sConsignee =-1 or con.row_id = @sConsignee)
  --and (a.lr_ops_status2app_elm = @sLrOpsStatus or -1= @sLrOpsStatus )
  and (@sConsignor = -1 or cor.row_id = @sConsignor)
and (@sConsignee = -1 or con.row_id = @sConsignee)
and (@sLrOpsStatus = -1 or a.lr_ops_status2app_elm = @sLrOpsStatus)

 -- and   a.creation_dt >= ISNULL(@dCreatedDate, '2023-01-01')

 and   a.creation_dt >= case when @dCreatedDatesniffed='1900-01-01 00:00:00.0000000' then '2025-01-01' else @dCreatedDatesniffed end
 and   a.creation_dt <= @dCreatedDateTosniffed
 and   a.lr_created_at2branch = @nUserLoginBranch
 --and (@bIsFromApp is null or a.IsFromApp = @bIsFromApp)

   order by a.row_id desc
CREATE CLUSTERED INDEX ix_TBL_INDENT_ROW_ID ON #T_LR_ID (row_id);


SELECT TOP 200--(@nPageSizeSniffed)
    a.row_id AS RowId,
    a.lr_id AS [CN ID],
	ISNULL(a.reference_no, '') AS [Manual CN ID	],
    ISNULL(ind.lr_id, '') AS [Indent Id],
    ISNULL(vm.rto_no, '') AS VehicleNo,
	ISNULL(a.creation_dt, '') AS [Date],
	ISNULL(a.expected_collection_date, '') AS ExpectedCollectionDate,
	ISNULL(loc.[location], '') AS [Location],
	ISNULL(bu.[business_unit], '') AS BusinessUnit,
	ISNULL(cor.cust_name, '') AS Consignor,
    ISNULL(con.cust_name, '') AS Consignee,
    ISNULL(trans.cust_name, '') AS Transporter,
    ISNULL(a.location_source, 'None') AS [Status Source],
	ISNULL(a.gps_datetime, '') AS [Status Date Time],
	Isnull(area.name,'') as CollectionAddress,
	Isnull(area1.name,'') as DeliveryAddress,
    CASE
        WHEN LEN(c.status_text) > 1 THEN c.status_text
        ELSE ISNULL(j.[name], '')
    END AS [Status],
	 isnull(i.lhs_dt_arrived_at_origin, '') AS [Actual Collection Date],
     isnull(i.lar_UnloadDtAtDest, '') AS [Actual Delivery Date] ,
	 '' AS [Action],
	'' AS [Show POD],
   '' AS [url]

 from #T_LR_ID lrrow join
 tbl_lr_head a WITH (NOLOCK)  on lrrow.row_id=a.row_id
 left outer join tbl_indent_head  ind WITH (NOLOCK)   on ind.row_id = a.indentId2indent_head
 left join TBL_INDENT_HEAD_EXT i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.Indent_row_id and a.row_id=i.Lr_row_id
 --inner join Carrier_data i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.indent_rowid2indent_head
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id
  left join  tbl_bus_cust con WITH (NOLOCK)  on con.row_id = a.lr_con2bc_cust
   inner join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id
 inner join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id
 left outer join TBL_VEHICLE_MASTER vm with(nolock) on a.lr_vehicle2vehicle  = vm.row_id
  left outer join tbl_bus_cust trans WITH (NOLOCK)  on trans.row_id = a.transporter2bus_cust
 left outer join tbl_business_unit bu WITH (NOLOCK)  on bu.row_id  =a.business_unit2business_unit
 left outer join tbl_location loc WITH (NOLOCK)  on loc.row_id  =a.location2location
           left join tbl_area area With (nolock) On area.row_id = a.lr_colled_at2area
		   left join tbl_area area1 with (nolock) On area1.row_id =a.lr_del_area2area
  left join  tbl_indent_workflow c WITH (NOLOCK)  on a.lr_ops_status2app_elm = c.status_code2app_elm      and access_class_row_Id = @access_class_row_id
     left join TBL_APP_LIST_ELM ale WITH (NOLOCK)  on ale.row_id=a.tarriftype_trans2app_elm and  ale.list_elm2app_list=998435570
	 --left join TBL_LHS_DET lhd with (nolock) on lhd.row_id2lr_head = a.row_id
	 --left join TBL_LAR_DETAILS lrd with (nolock) on lrd.lar_details2lR_head = a.row_id
 order by lrrow.row_id desc



end;
GO

-- GDM read projection: return physical item aggregates, never infer them from the head.
-- This does not replace the required API item-save mapping in the model-change file.
ALTER PROCEDURE dbo.lgt_sp_getGdmEntityGraph(
	@nEntityRowId int
)
as
begin
	select
		a.row_id, a.gdm_id,
        a.Scanned_Total_QTY, a.Scanned_Total_QTY AS ScannedTotalQty,
		entry_date, cast(a.reporting_date as varchar(10)) as reporting_date,
		 a.create_date ,
		a.load_type2app_list_elm as GdmType_Code,(select name from tbl_app_list_elm where a.load_type2app_list_elm = row_id) as GdmType_Text,
		a.gdm_vm_type2app_elm as VmType_Code,(select name from tbl_app_list_elm where a.gdm_vm_type2app_elm = row_id) as VmType_Text,
		a.gdm_status2app_elm as GdmStatus_Code,(select name from tbl_app_list_elm where a.gdm_status2app_elm = row_id) as GdmStatus_Text,
		a.gdm_state2app_elm as GdmState_Code,(select name from tbl_app_list_elm where a.gdm_state2app_elm = row_id) as GdmState_Text,
		a.gdm_create2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.gdm_create2branch = row_id) as CreatedByBranch_Text,
		a.gdm_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.gdm_created2bus_acc = row_id) as CreatedForAccount_Text,
		a.gdm_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.gdm_created2bus_dept = row_id) as CreatedByDept_Text,
		a.gdm_from_br2branch as FromBranch_Code,(select branch_name from tbl_branch where a.gdm_from_br2branch = row_id) as FromBranch_Text,
		a.gdm_to_br2branch as ToBranch_Code,(select branch_name from tbl_branch where a.gdm_to_br2branch = row_id) as ToBranch_Text,
		a.loader2contact as Loader_Code,(select concat(salutation, ' ', fname, ' ', lname) from tbl_contact where a.loader2contact = row_id) as Loader_Text,
		a.gdm_loader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust where a.gdm_loader2bus_cust = row_id) as Supervisor_Text,
		a.gdm_city2city as ToCity_Code,(select city_name from tbl_city where a.gdm_city2city = row_id) as ToCity_Text,
		--a.vehile_no,
		 a.veh_cell_no, a.driver_name,a.is_driver_master,
		a.gdm_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as VehicleRtoNo_Text,
		(select rto_no from tbl_vehicle_master where a.gdm_vehicle2vehicle = row_id) as PriviousRtoNo,
		a.gdm_vehicletype2vehicle_type as VehicleType_Code,(select type_id from tbl_vehicle_type where a.gdm_vehicletype2vehicle_type = row_id) as VehicleType_Text,
		a.gdm_veh_own2app_elm as VehicleNature_Code,(select name from tbl_app_list_elm where a.gdm_veh_own2app_elm = row_id) as VehicleNature_Text,
		a.gdm_veh2bus_cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust where a.gdm_veh2bus_cust = row_id) as VehicleVendor_Text,
		a.note, a.gdm_weight, a.remarks, a.user_weight, a.driver_amount, a.consolidateewaybills, a.vehile_no,
		a.gdm_create2user as CreatedByUser_Code,(select login_id from tbl_user where a.gdm_create2user = row_id) as CreatedByUser_Text,
		a.drivermaster2contact as DriverMaster_Code,(select fname from TBL_CONTACT where a.drivermaster2contact = row_id) as DriverMaster_Text,


		--(select case when elm_ref in ('GDM_STATUS_CLOSED', 'LINK_TO_LHS') then 1 else 0 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
		(select case when elm_ref = 'LOADING' then 0 else 1 end from tbl_app_list_elm where row_id = a.gdm_status2app_elm) as IsDisableModify
	from tbl_gdm_head a
	where row_id = @nEntityRowId;

	/*
		Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object
		load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.
	*/
	select cast(row_number() over (order by a.row_id) as int) as row_id, @nEntityRowId as gdm_det2gdm_head,
		a.row_id as DispatchedLr_Code, a.lr_id as DispatchedLr_Text,
        b.Scanned_QTY, b.Scanned_QTY AS ScannedQty,
		a.lr_payment_type2app_elm as LrPaymentType_Code,(select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,
		format(a.creation_dt, 'dd-MM-yyyy') as LrDate, a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount, a.lr_total_qty  as LrQuantity, a.lr_total_weight as LrWeight,
		(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight,
		(select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,
		(select cust_name from tbl_bus_cust where row_id = a.lr_cor2bc_cust) as LrConsignor,
		(select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsignee,
		(select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,
		(select branch_name from tbl_branch where a.lr_to2branch = row_id) as LrToBranch,
		(select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,
		cast(0 as float) as LrOrginalQuantity, 0 as DirectDelivery
	from tbl_lr_head a, (
		select lr_dispatched2lr_head as lr_row_id, SUM(ISNULL(Scanned_QTY, 0)) AS Scanned_QTY
		from tbl_gdm_details
		where gdm_det2gdm_head = @nEntityRowId
        GROUP BY lr_dispatched2lr_head
	) b
	where a.row_id = b.lr_row_id;
end;
GO
