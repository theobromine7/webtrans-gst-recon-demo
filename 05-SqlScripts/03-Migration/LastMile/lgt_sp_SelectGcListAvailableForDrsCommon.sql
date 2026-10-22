if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForDrsCommon') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForDrsCommon;
end

go          
      -- lgt_sp_SelectGcListAvailableForDrsCommon  200,'%%','%%','',123, '','%%'   
      -- lgt_sp_SelectGcListAvailableForDrsCommon  200,'%%','%%','',123, '','%%'     
create procedure lgt_sp_SelectGcListAvailableForDrsCommon (                                                    
 @nTopRows int,                                                                                  
 @sUserSearchText varchar(30),                                                                                  
 @sUmbrellaSearchText varchar(30),                                                                                  
 @sExcludeRowIds varchar(2000),                                                                                  
 @sLoginBranchRowId varchar(15),       
 @sCustRowId varchar(15),  
 @sScannedGcNos varchar(max) 
 ,@sSearchRoute varchar(max) = '-1' 
 )                                                    as
                                                   begin try  declare @oDate1 datetime2 = getdate(), @lIsViaScanDevice bit = (select case when len(@sScannedGcNos) > 0 then 1 else 0 end);  
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
   
 declare @sFromDate varchar(10) = '2025-01-01',   
  @lSelectControllingBranchWiseLr bit = (select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'CONTROLLINGBRWISELR_INCS');  
    
 declare @nControllingBranchRowId int = (select case  
   when @lSelectControllingBranchWiseLr = 1 then   
    (select rep_branch2branch from tbl_branch where row_id = @sLoginBranchRowId)  
   else -1 end);    
   --select @lSelectControllingBranchWiseLr as lSelectControllingBranchWiseLr, @nControllingBranchRowId as ControllingBranchRowId;  
   
 declare   
  @nLrBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP'),  
  @nRowIdForToPay int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY'),  
  @nRowIdForPaid int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');  
    declare @LR_IrrespectiveOfDelType int ;  
select @LR_IrrespectiveOfDelType=cast(a.def_value as int) from   
TBL_APP_CONFIG_VAR a where a.var_name='LR_IrrespectiveOfDelType';  
  declare @Lr_Delivery_Type_all int ;   
  select @Lr_Delivery_Type_all=cast(a.def_value as int) from  
  TBL_APP_CONFIG_VAR a where a.var_name='Lr_Delivery_Type_all';  
  set @Lr_Delivery_Type_all=isnull(@Lr_Delivery_Type_all,0)     
  
set @LR_IrrespectiveOfDelType=isnull(@LR_IrrespectiveOfDelType,0)  
  
  
declare @nGodawnDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','GODOWN_DELIVERY');  
--select @nGodawnDelivery  
declare @nLocalDelivery int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','LOCAL_DELIVERY');  
 declare @aNonBookingChargeHeads table (chrg_row_id int primary key);  
  
 insert into @aNonBookingChargeHeads  
 select row_id from TBL_CHRG_HEAD where chrg_code in ('@CGS','@SGS','@IGS','@UGS');   
  
 declare @nRowIdForUNLOADED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');  
 declare @nRowIdForCROSSING int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');  
 declare @nRowIdForRETURN int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');  
        declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');      
  
 declare @aAvailableLrRowIds as table (  
   row_id int primary key,   
   lr_consignee varchar(200),  
   lr_consignor varchar(200),     
   lr_created_date datetime2,  
   lr_grand_total float   
   ,lr_consignee_route varchar(200)  
  );  
   
 declare @aFinalResult as table (  
  Code int primary key,  
  Text varchar(100),  
  LrCreatedDate datetime2,  
  LrConsignee varchar(200),  
  LrConsinor varchar(200),  
  LrStatusID int,  
  LrStatus varchar(80),  
  LrToBranch varchar(80),  
  LrFromBranch varchar(80),  
  LrAmount float,  
  LrInvoiceValue float,  
  LrTotalQuantity float,  
  LrTotalWeight float,  
  LrActualWeight float,  
  LrOrginalQuantity float,  
  LrChargedWeight float,  
  LrPaymentType_Code int,   
  LrPaymentType_Text varchar(80),  
  LrDeliveryType varchar(80),  
  LrDeliveryArea varchar(80),  
  RecievedAmount float,  
  AdditionalCharges float,  
  CSAmount float,   
  Receiver varchar(200),  
  ToBranchStateID int,  
  FromBranchStateID int,   
  BillingPartyStateID int,  
  Deduction float,  
  TDS float,  
  BookingAmount float  
  ,LrConsignee_Route varchar(200)  
 );   
   
 declare @aScannedGcNos table (   scanned_gc_no varchar(100) primary key,   is_gc_verified bit  );   declare @aSearchRoutes table (   route_id int primary key  );  
 insert into @aSearchRoutes(route_id)  select distinct try_cast(val as int)  from dbo.fn_String_To_Table(@sSearchRoute, ',', 1)  where try_cast(val as int) is not null  and try_cast(val as int) > 0;   
 /* Table set 1 - scanned GC list */  
 if (@lIsViaScanDevice > 0)  
  insert into @aScannedGcNos (scanned_gc_no,is_gc_verified)  
  select val, 0 from dbo.fn_String_To_Table(@sScannedGcNos,',',1);  
   
 print 'Debug 1 ' + cast(DATEDIFF(millisecond, @oDate1, getdate()) as varchar);  
   
 /* Table set 2 - Get bare min LR list available for delivery to avoid too many table joins into memory table */  
 if (@nControllingBranchRowId < 0)    
  insert into @aAvailableLrRowIds (row_id, lr_consignee, lr_consignor, lr_created_date, lr_grand_total,lr_consignee_route)  
  select top (@nTopRows)   
   lr_head.row_id, consignee.cust_name, consignor.cust_name, lr_head.creation_dt, lr_head.grand_total  , consignee.route_name  
  from tbl_lr_head lr_head, tbl_bus_cust consignee, tbl_bus_cust consignor  
  where lr_head.lr_to2branch = lr_head.lr_current_br2site   
  and   lr_head.lr_con2bc_cust = consignee.row_id  
  and   lr_head.lr_cor2bc_cust = consignor.row_id  
  and   lr_head.lr_current_br2site = cast(@sLoginBranchRowId as int)   
  and   lr_head.lr_ops_status2app_elm in (@nRowIdForUNLOADED, @nRowIdForCROSSING, @nRowIdForRETURN,@nReturned)   
  and   lr_head.creation_dt >= cast(@sFromDate as datetime2)  
  --and   (@sSearchRoute = '' or @sSearchRoute = '%' or consignee.route_name like '%' + @sSearchRoute + '%') -- Filter Added  
    AND (not exists(select 1 from @aSearchRoutes) OR consignee.party2local_route in (select route_id from @aSearchRoutes) OR consignee.party2local_route IS NULL)   and   1 = case when @sUserSearchText = '%' then 1 when lr_head.lr_id like @sUserSearchText 
then 1 else 0 end;    
 else   
  insert into @aAvailableLrRowIds (row_id, lr_consignee, lr_consignor, lr_created_date, lr_grand_total,lr_consignee_route)  
  select top (@nTopRows)   
   lr_head.row_id, consignee.cust_name, consignor.cust_name, lr_head.creation_dt, lr_head.grand_total  , consignee.route_name   
  from tbl_lr_head lr_head  
   inner join tbl_branch lr_branch on lr_branch.row_id = lr_head.lr_to2branch                              
   inner join tbl_branch cntr_branch on lr_head.lr_current_br2site=cntr_branch.row_id                                
   inner join tbl_bus_cust consignee on lr_head.lr_con2bc_cust = consignee.row_id  
   inner join tbl_bus_cust consignor on lr_head.lr_cor2bc_cust = consignor.row_id              
  where lr_branch.rep_branch2branch=cntr_branch.rep_branch2branch                              
  and   cntr_branch.rep_branch2branch = @nControllingBranchRowId         
  and   lr_head.lr_ops_status2app_elm in (@nRowIdForUNLOADED, @nRowIdForCROSSING, @nRowIdForRETURN,@nReturned)   
  --and   (@sSearchRoute = '' or @sSearchRoute = '%' or consignee.route_name like '%' + @sSearchRoute + '%') -- Filter Added  
    AND (not exists(select 1 from @aSearchRoutes) OR consignee.party2local_route in (select route_id from @aSearchRoutes) OR consignee.party2local_route IS NULL)   and   1 = case when @sUserSearchText = '%' then 1 when lr_head.lr_id like @sUserSearchText 
then 1 else 0 end;  
    
 print 'Debug 2 ' + cast(DATEDIFF(millisecond, @oDate1, getdate()) as varchar);  
   
 /* Table set 3 - final result set (combo and dialog) */   
 insert into @aFinalResult (  
  Code, Text, LrCreatedDate, LrConsignee, LrConsinor, LrStatusID, LrStatus,   
  LrToBranch, LrFromBranch, LrAmount, LrInvoiceValue, LrTotalQuantity, LrTotalWeight, LrActualWeight,   
  LrOrginalQuantity, LrChargedWeight, LrPaymentType_Code, LrPaymentType_Text, LrDeliveryType, LrDeliveryArea,   
  RecievedAmount, AdditionalCharges, CSAmount, Receiver, ToBranchStateID, FromBranchStateID, BillingPartyStateID,   
  Deduction, TDS, BookingAmount , LrConsignee_Route)   
 select   
  cast(lr_data.row_id as varchar) as Code, lr_head.lr_id as Text,   
  lr_data.lr_created_date as LrCreatedDate,  
  lr_data.lr_consignee as LrConsignee, lr_data.lr_consignor as LrConsinor,     
  lr_head.lr_ops_status2app_elm as LrStatusID, lr_status.elm_ref as LrStatus,  
  lr_branch1.branch_name as LrToBranch, lr_branch2.branch_name as LrFromBranch,  
  lr_data.lr_grand_total as LrAmount, lr_head.invoice_value as LrInvoiceValue,   
  lr_head.lr_total_qty as LrTotalQuantity, lr_head.lr_total_weight as LrTotalWeight,    
  (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = lr_data.row_id) as LrActualWeight,                                
  (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = lr_data.row_id) as LrOrginalQuantity,  
  (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = lr_data.row_id) as LrChargedWeight,  
  lr_head.lr_payment_type2app_elm as LrPaymentType_Code,   
   (select name from tbl_app_list_elm where lr_head.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,  
  (select name from tbl_app_list_elm where lr_head.lr_del_typ2app_elm = row_id) as LrDeliveryType, '0' as LrDeliveryArea,  
  lr_data.lr_grand_total as RecievedAmount,   
  0 as AdditionalCharges, 0 as CSAmount, '' as Receiver, 0 as ToBranchStateID, 0 as FromBranchStateID, 0 as BillingPartyStateID,                                   
  cast(0 as float) as Deduction, cast(0 as float) as TDS,  
  case when lr_head.lr_payment_type2app_elm=@nRowIdForToPay then   
    (select sum(isnull(amount,0))  from TBL_LR_CHARGES  
      where lr_chrg_hd2chrg_hd not in (select row_id from @aNonBookingChargeHeads)               
      and lr_chrg_item2lr_head =lr_head.row_id and lr_chrg_bp2app_elm=@nLrBookingBpRowId)                                
  when (lr_head.lr_payment_type2app_elm=@nRowIdForPaid and lr_head.lr_frm2branch=lr_head.lr_current_br2site) then   
    (select sum(isnull(amount,0)) from TBL_LR_CHARGES  
      where lr_chrg_hd2chrg_hd not in (select row_id from @aNonBookingChargeHeads)   
      and lr_chrg_item2lr_head =lr_head.row_id and lr_chrg_bp2app_elm=@nLrBookingBpRowId)                                
  when (lr_head.lr_payment_type2app_elm=@nRowIdForPaid and lr_head.lr_frm2branch <> lr_head.lr_current_br2site) then 0                              
  else 0                           
  end as BookingAmount  
  ,lr_data.lr_consignee_route as LrConsignee_Route  
 from   
  @aAvailableLrRowIds lr_data, tbl_lr_head lr_head, tbl_app_list_elm lr_status, tbl_branch lr_branch1, tbl_branch lr_branch2  
 where lr_data.row_id = lr_head.row_id  
 and   lr_head.lr_ops_status2app_elm = lr_status.row_id  
 and   lr_head.lr_to2branch = lr_branch1.row_id  
 and   lr_head.lr_frm2branch = lr_branch2.row_id  
 AND (  
    @LR_IrrespectiveOfDelType <> 1  
    OR lr_head.lr_del_typ2app_elm = @nLocalDelivery  
)  
AND (      
    @Lr_Delivery_Type_all = 1      
    OR (      
        @Lr_Delivery_Type_all = 0      
        AND (      
            @LR_IrrespectiveOfDelType <> 1      
            OR lr_head.lr_del_typ2app_elm = @nLocalDelivery      
        )      
    )      
) ;   
  
 print 'Debug 3 ' + cast(DATEDIFF(millisecond, @oDate1, getdate()) as varchar);  
   
 /* select final query (combo, dialog or scanned with verification flag + LR data Per LR wise) */   
 if (@lIsViaScanDevice > 0)  
  select   
   scan_gc_list.scanned_gc_no as ScannedGcNo, cast(case when coreqry.Text is null then 0 else 1 end as bit) as IsGcVerified,   
   coreqry.*   
  from @aScannedGcNos scan_gc_list  
  left outer join (  
   select * from @aFinalResult  
  ) coreqry on scan_gc_list.scanned_gc_no = coreqry.Text;  
 else   
  select '' as ScannedGcNo, cast(0 as bit) as IsGcVerified, * from @aFinalResult;  
   
 print 'Debug 4 ' + cast(DATEDIFF(millisecond, @oDate1, getdate()) as varchar);  
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;   
  
/*
	exec lgt_sp_SelectGcListAvailableForDrsCommon 
		@nTopRows=5000,@sUserSearchText='%',@sUmbrellaSearchText='%',@sExcludeRowIds='',
		@sLoginBranchRowId='268436362',@sCustRowId='',@sScannedGcNos = '212010000860,8789,999,9099,xyggham,asagfhg';
*/
