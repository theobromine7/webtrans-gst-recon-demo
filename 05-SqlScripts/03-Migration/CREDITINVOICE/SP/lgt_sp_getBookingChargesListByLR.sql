 
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getBookingChargesListByLR') and type = 'P')
begin
   drop procedure lgt_sp_getBookingChargesListByLR;
end

go

  
  
CREATE proc [dbo].[lgt_sp_getBookingChargesListByLR]                  
(@lr_row_id int)                  
as                  
begin                
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;               
   select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'            
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'           
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'          
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'          
 declare @lr_chrg_bp2app_elm int,@lr_chrg_bp2app_elm_text  varchar(150);                    
select @lr_chrg_bp2app_elm=row_id,@lr_chrg_bp2app_elm_text=name from tbl_app_list_elm where elm_ref = 'BOOKING_BP'                   
--select
--c.title, c.chrg_code, c.row_id,ISNULL(LC.amount,0) as chrg_value,@lr_chrg_bp2app_elm as ChargeType_Code,    
--lc.row_id as LrChargeRowId,

--@lr_chrg_bp2app_elm_text as ChargeType_Text 
--,@lr_chrg_bp2app_elm as ChargeType_Code,                     
--@lr_chrg_bp2app_elm_text as ChargeType_Text
select c.title, c.chrg_code, c.row_id,ISNULL(LC.amount,0) as chrg_value,
lc.row_id as LrChargeRowId,

@lr_chrg_bp2app_elm as Charge_Type_Code,                   
@lr_chrg_bp2app_elm_text as Charge_Type_Text 
,@lr_chrg_bp2app_elm as ChargeType_Code,                     
@lr_chrg_bp2app_elm_text as ChargeType_Text
from TBL_LR_CHARGES lc with(nolock)               
              
inner join tbl_chrg_head c with(nolock) on c.row_id=LC.lr_chrg_hd2chrg_hd                  
 where lr_chrg_hd2chrg_hd not in                   
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)                   
and LC.lr_chrg_item2lr_head =@lr_row_id                  
--and lr_chrg_item2lr_head =a.row_id                   
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm 
 AND( lc.lr_chrg_challan2challen IS NULL or lc.lr_chrg_challan2challen =0)

end     
  
  