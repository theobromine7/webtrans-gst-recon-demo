
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getChargeTemplateList') and type = 'P')
begin
 drop procedure lgt_sp_getChargeTemplateList;
end
go

--   lgt_sp_getChargeTemplateList  '%%'  
    
  create PROCEDURE lgt_sp_getChargeTemplateList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  

    SELECT TOP 1000   
    
   def.row_id,
   isnull(def.tml_id, '' )  as TemplateName,
   isnull(elm.[name], '') as RoundType,
   isnull(def.creation_dt, '') as CreatedDate
      
    FROM TBL_CHRG_TMPL_DEF def	  
	LEFT JOIN TBL_APP_LIST_ELM elm on elm.row_id = def.chrg_tmpl_def_round_type2app_list
    
   WHERE   
    def.tml_id LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY def.tml_id DESC;  
  END;    












  
