if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectGcListAvailableForGdm' and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForGdm;
end

go 
  -- lgt_sp_SelectGcListAvailableForGdm 200,'%%','%%','','536872858','536872858','-1','FTL_GDM','',''
create procedure [dbo].[lgt_sp_SelectGcListAvailableForGdm](    
 --declare @nTopRows int =100,    
 --@sUserSearchText varchar(30)='15391628477',    
 --@sUmbrellaSearchText varchar(30),    
 --@sExcludeRowIds varchar(2000),    
 --@sLoginBranchRowId varchar(15)=268436333,    
 --@sGdmFromBranchRowId varchar(15)=268436333,    
 --@sGdmToBranchRowId varchar(15),    
 --@sGdmTypeRefText varchar(30)='REGULAR_GDM',    
 --@sScannedGcNos varchar(8000)='15391628477'    
 @nTopRows int,      
 @sUserSearchText varchar(30),      
 @sUmbrellaSearchText varchar(30),      
 @sExcludeRowIds varchar(2000),      
 @sLoginBranchRowId varchar(15),      
 @sGdmFromBranchRowId varchar(15),      
 @sGdmToBranchRowId varchar(15),      
 @sGdmTypeRefText varchar(30)='REGULAR_GDM',     
 @sScannedGcNos varchar(8000),
 @sReportingBranchRowIds varchar(max)
)     
as    
begin    
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int),     
  @nGdmFromBranchRowId int = cast(@sGdmFromBranchRowId as int), @nGdmToBranchRowId int     
  = cast(@sGdmToBranchRowId as int);    
 declare @oAllowedGcToBranches table (gc_to_branch_row_id int primary key);    
 declare @nIsUseToBranchFilter int = (     
SELECT ISNULL(
         TRY_CAST(def_value AS INT), 
         0
       ) AS IsAllowRouteFileConfiguration
FROM tbl_app_config_var
WHERE UPPER(var_name) = 'ISALLOWROUTEFILECONFIGURATION'
  );    
 declare @oAllowedGcTypes table (gc_type_row_id int);    
 declare @nLocalColTypeRowId int = 0, @nLocalColDoneRowId int = 0, @lCheckLocalColCondOnGc bit = 0;    
     
 /* Pradeep 22-05-2024 changes for GDM scanned GC no requirement 0 - regular combo or dialog call > 0 - scanner based call  */    
 declare @nScannedGcCount int = -1;    
 declare @aGcNos table (ScannedGcId varchar(100) primary key);     
     
 insert into @aGcNos (ScannedGcId)    
 select val from dbo.fn_String_To_Table(@sScannedGcNos,',',1);    
 select @nScannedGcCount = @@rowcount;     

 /* Pradeep 08-08-2024 changes for controlling branch filter on GC selection  */      
 declare @nReportingBranchCount int = -1;    
 insert into @oAllowedGcToBranches (gc_to_branch_row_id)    
 	select cast(val as int) from dbo.fn_String_To_Table(@sReportingBranchRowIds,',',1);    
 select @nReportingBranchCount = @@rowcount;
    
 /* Populate allowed gc to branches to use as join in main query for regular GDM only */
 if (@nReportingBranchCount > 0) begin
 	set @nIsUseToBranchFilter = 1;
 end else begin	 	
	set @nIsUseToBranchFilter = isnull(@nIsUseToBranchFilter,0);	
	if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin    
		insert into @oAllowedGcToBranches exec lgt_sp_getRouteConfigToBranchList @nGdmFromBranchRowId = @nGdmFromBranchRowId, @nGdmToBranchRowId = @nGdmToBranchRowId;    
		if (@@rowcount < 1) set @nIsUseToBranchFilter = 0;    
	end;    
  end;
     
 /* Populate GC types in temp table to use as in clause in main query */    
 if (@sGdmTypeRefText = 'FTL_GDM')     
  insert into @oAllowedGcTypes    
   select b.row_id    
   from tbl_app_list a, tbl_app_list_elm b    
   where b.list_elm2app_list = a.row_id    
   and   a.list_ref = 'LR_TYPES'    
   and   b.elm_ref = 'FTL'      
 else     
  insert into @oAllowedGcTypes    
   select b.row_id    
   from tbl_app_list a, tbl_app_list_elm b    
   where b.list_elm2app_list = a.row_id    
   and   a.list_ref = 'LR_TYPES'    
   and   b.elm_ref <> 'FTL';      
     
 /* Populate smart flag for LCM done condition for local collection GC by pass it for FTL */    
 set @nLocalColTypeRowId = (    
  select b.row_id    
  from tbl_app_list_elm b, TBL_APP_LIST a     
  where b.list_elm2app_list = a.row_id    
  and   a.list_ref = 'COLLECTION_TYPE'    
  and   b.elm_ref = 'LOCAL_COLLECTION'    
 );    
    
 set @nLocalColDoneRowId = (    
  select b.row_id    
  from tbl_app_list_elm b, TBL_APP_LIST a     
  where b.list_elm2app_list = a.row_id    
  and   a.list_ref = 'LR_COLLECTION_STATUS'    
  and   b.elm_ref = 'COLLECTION_DONE'    
 );     
     
 /* Except FTL GDM rest need to check local collection completed before GC can be added to GDM */    
 set @lCheckLocalColCondOnGc = (    
  select case    
   when (@sGdmTypeRefText = 'FTL_GDM') then 0    
   when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
 else 0    
  end    
 );     
     
 /* main if FOR REGULAR COMBO AND DIALOG call */    
 if (@nScannedGcCount < 1) begin    
      
  if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin    
      
   --print 'using with route select GC list ..';    
   select top (@nTopRows)    
    a.lr_id as ScannedGcId, 1 as IsVerified,    
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
    d.branch_name as LrToBranch,
	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
	isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
		isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

	e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
    a.lr_payment_type2app_elm as LrPaymentType_Code,     
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,    
    (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight       
    ,(select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail       
   ,a.reference_no as Referenceid
   from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f, @oAllowedGcToBranches g    
   where a.lr_ops_status2app_elm = b.row_id    
   and   a.lr_payable2app_elm = c.row_id    
   and   a.lr_to2branch = d.row_id     
   and   a.lr_con2bc_cust = e.row_id    
   and   a.lr_cor2bc_cust = f.row_id    
   and   a.lr_to2branch = g.gc_to_branch_row_id    
   and   a.lr_current_br2site = @nLoginBranchRowId     
   and   isnull(a.is_pod_created,0) <> 1    

   and   b.elm_ref in ('CROSSING','BOOKING')     
   and    isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1     
      when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0     
      else 1     
     end     
   and   a.lr_to2branch <> @nLoginBranchRowId    
   and   1 = case    
      when @sUserSearchText = '%' then 1    
      when a.lr_id like @sUserSearchText then 1    
      else 0    
     end    
   order by a.lr_id;    
      
  end else begin    
      
   --print 'using with no route select GC list ..';    
   select top (@nTopRows)    
    a.lr_id as ScannedGcId, 1 as IsVerified,    
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
    d.branch_name as LrToBranch,
	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
		isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
			isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

	e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
    a.lr_payment_type2app_elm as LrPaymentType_Code,     
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,  
	    (select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail       

    ,(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight      
  ,a.reference_no as Referenceid
  from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f    
   where a.lr_ops_status2app_elm = b.row_id    
   and   a.lr_payable2app_elm = c.row_id    
   and   a.lr_to2branch = d.row_id     
   and   a.lr_con2bc_cust = e.row_id    
   and   a.lr_cor2bc_cust = f.row_id    
   and   a.lr_current_br2site = @nLoginBranchRowId     
   and  isnull( a.is_pod_created ,0) <> 1      
   and   b.elm_ref in ('CROSSING','BOOKING')     
   and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (isnull(a.lr_coll_typ2coll_typ,0) <> @nLocalColTypeRowId) then 1     
      when (isnull(a.lr_coll_typ2coll_typ,0) = @nLocalColTypeRowId) and (isnull(a.lr_coll_status2app_elm,0) <> @nLocalColDoneRowId) then 0     
      else 1     
     end     
   and   a.lr_to2branch <> @nLoginBranchRowId  
   and A.lr_current_br2site<>A.lr_to2branch  
   and   1 = case    
      when @sUserSearchText = '%' then 1    
      when a.lr_id like @sUserSearchText then 1    
      else 0    
     end    
   order by a.lr_id;    
  end     
     
 /* else of [main if FOR REGULAR COMBO AND DIALOG call] else part is for scanned GCs */    
 end else begin    
  --select elm.elm_ref, * from @oAllowedGcTypes f , TBL_APP_LIST_ELM elm where elm.row_id = f.gc_type_row_id    
    
   select b.ScannedGcId, case when coreqry.Code is null then 0 else 1 end as IsVerified, coreqry.*    
   from (    
    select top (@nTopRows)    
     a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
     d.branch_name as LrToBranch, 
	 	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
	 	isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
			isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

 e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
     a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
     a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
     (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
     a.lr_payment_type2app_elm as LrPaymentType_Code,     
       (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
     (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
     (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
     (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,   
	     (select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail ,      

     (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight      
    ,a.reference_no as Referenceid
	from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f    
    where a.lr_ops_status2app_elm = b.row_id    
    and   a.lr_payable2app_elm = c.row_id    
    and   a.lr_to2branch = d.row_id     
    and   a.lr_con2bc_cust = e.row_id    
    and   a.lr_cor2bc_cust = f.row_id    
    and   a.lr_current_br2site = @nLoginBranchRowId  
	
    and isnull(  a.is_pod_created,0) <> 1      
    and   b.elm_ref in ('CROSSING','BOOKING')     
    and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
    and   1 = case     
       when @lCheckLocalColCondOnGc < 1 then 1    
       when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1     
       when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and     
       (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0     
       else 1     
      end     
    and   a.lr_to2branch <> @nLoginBranchRowId    
 and A.lr_current_br2site<>A.lr_to2branch  
    and   1 = case    
       when @sUserSearchText = '%' then 1    
       when a.lr_id like @sUserSearchText then 1    
       else 0    
      end    
   ) coreqry     
   right outer join @aGcNos b on coreqry.Text = b.ScannedGcId    
   order by coreqry.Text;    
    
 end;    
     
end;    

  go
