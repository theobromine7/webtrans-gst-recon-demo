if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getPurchaseChargesListForFirstmile') and type = 'P')
begin
   drop procedure lgt_sp_getPurchaseChargesListForFirstmile;
end

go
CREATE proc [dbo].[lgt_sp_getPurchaseChargesListForFirstmile]                
as                
begin            
           
select c.title, c.chrg_code, c.row_id, 0 as Charge_Type_Code,               
'' as Charge_Type_Text              
from TBL_CHRG_TMPL_DET a  with(nolock)               
join TBL_CHRG_TMPL_DEF b with(nolock) on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id                 
join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head                
where tml_id ='TS'                
End   

    


go


