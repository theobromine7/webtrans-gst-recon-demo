  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getChargesListPendingForBilling') and type = 'P')
begin
   drop procedure lgt_sp_getChargesListPendingForBilling;
end

go

-- lgt_sp_getChargesListPendingForBilling 812181963
CREATE  proc [dbo].[lgt_sp_getChargesListPendingForBilling]   
@lr_row_id int  
as                
begin      
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;               
   select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'            
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'           
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'          
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'   
declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)            
select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BOOKING_BP';            
  
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as ChargeType_Code,               
@ChrgeTypeBPText as ChargeType_Text,cast( isnull(LC.amount,0) as float) as chrg_value             
from TBL_CHRG_TMPL_DET a                 
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head     
left outer join TBL_LR_CHARGES lc on c.row_id=LC.lr_chrg_hd2chrg_hd   
where tml_id ='LR' and  
lr_chrg_hd2chrg_hd not in                   
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   
  
and LC.lr_chrg_item2lr_head =@lr_row_id    
 union all           
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as ChargeType_Code,               
@ChrgeTypeBPText as Charge_TypeText,cast(0 as float) as chrg_value             
from TBL_CHRG_TMPL_DET a                 
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head                
where tml_id ='LR'       
and c.row_id not in                   
(@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   
and c.row_id not in(select lr_chrg_hd2chrg_hd from TBL_LR_CHARGES with(nolock) WHERE lr_chrg_item2lr_head=@lr_row_id)  
End       