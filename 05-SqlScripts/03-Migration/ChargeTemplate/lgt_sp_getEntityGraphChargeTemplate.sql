    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphChargeTemplate') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphChargeTemplate;
  end
  go
  
  --    lgt_sp_getEntityGraphChargeTemplate 805308487  
    
  CREATE PROCEDURE lgt_sp_getEntityGraphChargeTemplate  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT
          chrg.row_id,   
		  chrg.tml_id,
          chrg.creation_dt,  	  
		  chrg.chrg_tmpl_def_round_type2app_list AS ChargeTemplateDefRoundType_Code,
		 ( select ale.[name] from TBL_APP_LIST_ELM ale WITH (NOLOCK) WHERE ale.row_id = chrg.chrg_tmpl_def_round_type2app_list) AS ChargeTemplateDefRoundType_Text

      FROM  
          TBL_CHRG_TMPL_DEF chrg WITH (NOLOCK)   
      WHERE  
          chrg.row_id = @nEntityRowId; 
		  

		  Select   
		  det.row_id,
		  det.entry_type,
		  det.formula,		 
		  det.[rank],
		  det.chrg_tmpl_det2chrg_tmpl_def,
		  det.chrg_tmpl_det2chrg_head AS ChargeTemlToChargeHead_Code,
		 (select chrg.title from TBL_CHRG_HEAD chrg WITH (NOLOCK) WHERE chrg.row_id = det.chrg_tmpl_det2chrg_head) AS ChargeTemlToChargeHead_Text,
		  det.chrg_tmpl_det2chrg_head AS ChargeCode_Code,
		 (select chrg.chrg_code from TBL_CHRG_HEAD chrg WITH (NOLOCK) WHERE chrg.row_id = det.chrg_tmpl_det2chrg_head) AS ChargeCode_Text,
		  det.need_to_settle
  
		  FROM		  
		  TBL_CHRG_TMPL_DET  det

		  LEFT JOIN TBL_CHRG_HEAD ch ON ch.row_id = det.chrg_tmpl_det2chrg_head

		  where chrg_tmpl_det2chrg_tmpl_def = @nEntityRowId

  END
















