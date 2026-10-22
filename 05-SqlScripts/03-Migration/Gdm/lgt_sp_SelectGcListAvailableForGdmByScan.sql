if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectGcListAvailableForGdmByScan' and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForGdmByScan;
end

go
  
create procedure lgt_sp_SelectGcListAvailableForGdmByScan (    
   @nTopRows int,      
   @sUserSearchText varchar(30),      
   @sUmbrellaSearchText varchar(30),      
   @sExcludeRowIds varchar(2000),      
   @sLoginBranchRowId varchar(15),      
   @sGdmFromBranchRowId varchar(15),      
   @sGdmToBranchRowId varchar(15),      
   @sGdmTypeRefText varchar(30),      
   @sScannedGcNos varchar(max),
   @sReportingBranchRowIds varchar(max)
)     
as    
begin    
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int),  @nGdmFromBranchRowId int = cast(@sGdmFromBranchRowId as int);
   declare @nGdmToBranchRowId int = cast(@sGdmToBranchRowId as int);
 
   /* Do all Donkey and mechanical stuff */
   declare @aAllowedGcToBranches table (gc_to_branch_row_id int primary key);
   declare @aAllowedGcTypes table (gc_type_row_id int);
   declare @nReportingBranchCount int = -1;
   
   declare @nIsUseToBranchFilter int = (
      select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISALLOWROUTEFILECONFIGURATION'
      );    
 
   declare @nLocalColTypeRowId int = dbo.rwf_fn_getAppListElmRowId('COLLECTION_TYPE','LOCAL_COLLECTION');
   declare @nLocalColDoneRowId int = dbo.rwf_fn_getAppListElmRowId('LR_COLLECTION_STATUS','COLLECTION_DONE');
   declare @nLrCrossingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');
   declare @nLrBookingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
   declare @nLrPartLoadRowId int = dbo.rwf_fn_getAppListElmRowId('LR_TYPES','P-_PART_LOAD');
   
   declare @lCheckLocalColCondOnGc bit = (     
      select case    
         when (@sGdmTypeRefText = 'FTL_GDM') then 0    
         when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
         else 0    
      end    
   );     
   
   declare @nScannedGcCount int = -1;
   declare @aGcNos table (
      Code int primary key,
      Text varchar(100), 
      ScannedGcId varchar(100),
      IsVerified int,
      LrCreatedDate varchar(10),
      LrStatus varchar(100),
      LrToBranch varchar(200),
      LrConsignor varchar(200),
      LrConsignee varchar(200),
      LrInvoiceValue float,
      LrAmount float,
      LrTotalQuantity float,
      LrTotalWeight float,
      LrDeliveryArea varchar(200),
      LrPaymentType_Code int, 
      LrPaymentType_Text varchar(100),
      LrDeliveryType varchar(100),
      LrActualWeight float,
      LrOrginalQuantity float,
      LrChargedWeight float,
      Referenceid varchar(100),
      x_is_lr_pod_created bit,
      x_lr_current_branch_row_id int,
      x_lr_status_row_id int,
      x_lr_type_row_id int,
      x_lr_collection_status_row_id int,
      x_lr_collection_type_row_id int,
      x_lr_to_branch_row_id int     
   );
   
   /* Except FTL GDM rest need to check local collection completed before GC can be added to GDM */    
   set @lCheckLocalColCondOnGc = (    
      select case    
         when (@sGdmTypeRefText = 'FTL_GDM') then 0    
         when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
         else 0    
      end    
   );
   
   -- print 'Debug 01 ' + cast(SYSDATETIME() as varchar);   
   
   -- all 'x_' columns are to verify valid GC or not i.e. update valid flag, to add to GDM, not needed for UI
   insert into @aGcNos
   select 
      b.row_id as Code, a.Val as Text, a.Val as ScannedGcId, 
      0 as IsVerified,
      cast(b.creation_dt as varchar(10)) as LrCreatedDate,
      (select name from tbl_app_list_elm where b.lr_ops_status2app_elm = row_id) as LrStatus,
      (select branch_name from tbl_branch where b.lr_to2branch = row_id) as LrToBranch,
      (select cust_name from tbl_bus_cust where b.lr_con2bc_cust = row_id) as LrConsignee,
      (select cust_name from tbl_bus_cust where b.lr_cor2bc_cust = row_id) as LrConsignor,    
      b.invoice_value as LrInvoiceValue, b.grand_total as LrAmount,     
      b.lr_total_qty as LrTotalQuantity, b.lr_total_weight as LrTotalWeight,    
      (select name from tbl_area where b.lr_del_area2area = row_id) as LrDeliveryArea, 
      b.lr_payment_type2app_elm as LrPaymentType_Code,     
         (select name from tbl_app_list_elm where b.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,         
      (select name from tbl_app_list_elm where b.lr_del_typ2app_elm = row_id) as LrDeliveryType,      
      (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrActualWeight,    
      (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrOrginalQuantity,    
      (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = b.row_id) as LrChargedWeight,
      b.reference_no as Referenceid,
      cast(isnull(is_pod_created,0) as bit) as x_is_lr_pod_created,
      b.lr_current_br2site as x_lr_current_branch_row_id,
      b.lr_ops_status2app_elm as x_lr_status_row_id,
      b.lr_type2app_elm as x_lr_type_row_id,
      b.lr_coll_status2app_elm as x_lr_collection_status_row_id,
      b.lr_coll_typ2coll_typ as x_lr_collection_type_row_id,
      b.lr_to2branch as x_lr_to_branch_row_id
   from dbo.fn_String_To_Table(@sScannedGcNos,',',1) a, tbl_lr_head b
   where a.Val = b.lr_id;
   
   update @aGcNos
      set IsVerified = 1
   where x_lr_current_branch_row_id = @nLoginBranchRowId
   and   x_lr_to_branch_row_id <> @nLoginBranchRowId 
   and   x_is_lr_pod_created < 1
  -- and   isnull(x_lr_type_row_id,@nLrPartLoadRowId) = @nLrPartLoadRowId
   and   x_lr_status_row_id in (@nLrCrossingRowId, @nLrBookingRowId)
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (x_lr_collection_type_row_id <> @nLocalColTypeRowId) then 1     
      when ((x_lr_collection_type_row_id = @nLocalColTypeRowId) and (x_lr_collection_status_row_id <> @nLocalColDoneRowId)) then 0     
      else 1     
   end;
   
   select  
      ScannedGcId, Code, Text, IsVerified, LrCreatedDate, LrStatus, LrToBranch,
      LrConsignor, LrConsignee,
      LrInvoiceValue, LrAmount, LrTotalQuantity, LrTotalWeight, LrActualWeight, LrOrginalQuantity, LrChargedWeight,
      LrDeliveryArea, LrPaymentType_Code, LrPaymentType_Text, LrDeliveryType, Referenceid
   from @aGcNos;
   
   -- print 'Debug 02 ' + cast(SYSDATETIME() as varchar);
end;    

go

/*
   exec lgt_sp_SelectGcListAvailableForGdmByScan
      @nTopRows = 10000,      
      @sUserSearchText = '%',      
      @sUmbrellaSearchText ='',      
      @sExcludeRowIds = '',      
      @sLoginBranchRowId = '268436477',      
      @sGdmFromBranchRowId = '268436477',      
      @sGdmToBranchRowId = '268437109',
      @sGdmTypeRefText = 'REGULAR_GDM',      
      @sScannedGcNos ='17150000247,17150000094,15840049922,15840498285,15840334326,15840334307,15840497300,15840497299,15840497295,15840497252,15840497213,15840497158',
      @sReportingBranchRowIds = '';
*/

