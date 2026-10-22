if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getChargesListForFirstmile') and type = 'P')
begin
   drop procedure lgt_sp_getChargesListForFirstmile;
end

go

CREATE proc [dbo].[lgt_sp_getChargesListForFirstmile]            
as            
begin        
declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)        
select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BILLING_BP';        
  print      @ChrgeTypeBPText -- Billing
        
select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as Charge_Type_Code,           
@ChrgeTypeBPText as Charge_Type_Text,cast(0 as float) as chrg_value         
from TBL_CHRG_TMPL_DET a             
join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id             
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head            
where tml_id ='LRCS'            
End   

go


