if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_geToPayLrBookingCharges') and type = 'P')
begin
   drop procedure lgt_sp_geToPayLrBookingCharges;
end

go
-- [lgt_sp_geToPayLrBookingCharges] '268441903'
CREATE proc [dbo].[lgt_sp_geToPayLrBookingCharges]              
@sLrRowIds varchar (max)
as              
begin            
	Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int            
	        
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'        
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'       
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'      
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'  
	
	declare @nBpBooking int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');             
	declare @nToPay int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');             

	
	SELECT a.row_id as LrRowId, lr_chrg_hd2chrg_hd as ChargeHeadRowId, Amount,
			lr_chrg_bp2app_elm as BusinessProcessRowId
	FROM tbl_lr_head a with(nolock)
		 INNER JOIN TBL_LR_CHARGES b with(nolock) on a.row_id = b.lr_chrg_item2lr_head
	WHERE --lr_chrg_hd2chrg_hd --NOT IN  (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) AND
		 a.lr_payment_type2app_elm = @nToPay
		AND lr_chrg_bp2app_elm= @nBpBooking
		AND a.row_id IN (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sLrRowIds,','))               
	           
end 
go


-- 