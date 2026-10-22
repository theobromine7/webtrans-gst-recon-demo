if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectedLrDetailsForCashInvoice') and type = 'P')
begin
   drop procedure lgt_sp_SelectedLrDetailsForCashInvoice;
end

go

 -- [lgt_sp_SelectedLrDetailsForCashInvoice]   '813714539,813714541'
          
CREATE procedure [dbo].[lgt_sp_SelectedLrDetailsForCashInvoice](                                                  
 @sLrRowIds varchar(max)                                           
)                                                   
as                                                  
begin try                          
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                    
   Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                
                                           
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'              
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'             
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'            
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'

	declare @nBookingProcess int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');             
	declare @nToPay int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');             
	declare @nPaid int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');             
	
	
  select                                                  
   a.row_id as Code, a.lr_id as Text,                             
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                            
   b.elm_ref as LrStatus,                           
   a.lr_ops_status2app_elm as LrStatusID,                           
   d.branch_name as LrToBranch,                             
   e.cust_name as LrConsignee, f.cust_name as LrConsinor,                                                  
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                                   
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                                  
   '0' as LrDeliveryArea,                                                  
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                                   
   (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                                  
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                                  
   (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                              
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                              
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                                    
                                
  case 
		when a.lr_payment_type2app_elm=@nToPay then 
			(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock)
															where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)             
															and lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@nBookingProcess)                              
		when (a.lr_payment_type2app_elm=@nPaid and a.lr_frm2branch=a.lr_current_br2site) then 
			(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) 
															where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 
																and lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@nBookingProcess)                              
		 when (a.lr_payment_type2app_elm=@nPaid and a.lr_frm2branch <> a.lr_current_br2site) then 0                            
		else 0                            
  end as 'BookingAmount' ,                                 
                             
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount, e.cust_name as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                                  
  0 as BillingPartyStateID,j.branch_name as LrFromBranch,cast(0 as float) as Deduction,cast(0 as float) as TDS                     
  FROM tbl_lr_head a  with(nolock)
		inner join tbl_app_list_elm b  with(nolock) on a.lr_ops_status2app_elm = b.row_id 
		inner join tbl_branch j  with(nolock) on a.lr_frm2branch = j.row_id   
		inner join tbl_branch d  with(nolock) on a.lr_to2branch = d.row_id   
		inner join tbl_bus_cust e  with(nolock) on a.lr_con2bc_cust = e.row_id  
		inner join tbl_bus_cust f  with(nolock) on a.lr_cor2bc_cust = f.row_id  
		inner join tbl_branch cb  with(nolock) on a.lr_current_br2site=cb.row_id   
  where                                                  
  a.row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sLrRowIds,','))          
 
 ---- FETCH LR BOOKING CHARGES FOR TO PAY LR ------------------------------------------------
	SELECT a.row_id as LrRowId, c.title, c.chrg_code, c.row_id as ChargeHeadRowId,ISNULL(b.amount,0) as chrg_value,
		@nBookingProcess as BusinessProcess_Code,  'Booking' as BusinessProcess_Text, b.row_id as LrChargeRowId                 
	FROM	tbl_lr_head a  with(nolock) 
			inner join TBL_LR_CHARGES b with(nolock)   on a.row_id = b.lr_chrg_item2lr_head        
			INNER JOIN tbl_chrg_head c with(nolock) on c.row_id=b.lr_chrg_hd2chrg_hd
	WHERE lr_chrg_hd2chrg_hd not in  (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)    
			and lr_chrg_bp2app_elm=@nBookingProcess
			and a.lr_payment_type2app_elm = @nToPay
			and a.row_id IN (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sLrRowIds,','))  

              
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch; 
go


