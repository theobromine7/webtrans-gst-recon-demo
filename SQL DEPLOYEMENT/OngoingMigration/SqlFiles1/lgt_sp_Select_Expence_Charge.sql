
 if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_Select_Expence_Charge') and type = 'P')
	drop procedure lgt_sp_Select_Expence_Charge;
go	
create    procedure lgt_sp_Select_Expence_Charge    
  @nTopRows INT = 200,                      
    @sUserSearchText VARCHAR(30) = '%',       
    @sUmbrellaSearchText VARCHAR(30) = NULL,    
    @sExcludeRowIds VARCHAR(2000) = NULL    
as    
begin    
 select 
 c.row_id as Code,c.title as Text

 from TBL_CHRG_TMPL_DEF def
 left join TBL_CHRG_TMPL_DET dt on dt.chrg_tmpl_det2chrg_tmpl_def=def.row_id
 left join TBL_CHRG_HEAD c on c.row_id=dt.chrg_tmpl_det2chrg_head
 where def.tml_id='OTHERPURCHASE'
 order by c.row_id desc
end; 