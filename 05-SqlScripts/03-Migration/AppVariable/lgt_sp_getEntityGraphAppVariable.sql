    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAppVariable') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphAppVariable;
  end
  go
  
  --    lgt_sp_getEntityGraphAppVariable 1155   
    
  CREATE PROCEDURE lgt_sp_getEntityGraphAppVariable  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          apVar.row_id,   
          apVar.var_name, 
		  apvar.def_value,
	      apVar.datatypes2app_elm AS DataTypes_Code,  
		  ( select datyp.[name] from TBL_APP_LIST_ELM datyp WITH (NOLOCK) WHERE datyp.row_id = apVar.datatypes2app_elm ) AS DataTypes_Text,
		  --apVar.scope2app_elm AS Scope_Code,  
		  --( select scp.[name] from TBL_APP_LIST_ELM scp WITH (NOLOCK) WHERE scp.row_id = apVar.scope2app_elm ) AS Scope_Text,
		  -- apVar.var_type2app_elm AS VarType_Code,  
		  --( select vrTyp.[name] from TBL_APP_LIST_ELM vrTyp WITH (NOLOCK) WHERE vrTyp.row_id = apVar.var_type2app_elm ) AS VarType_Text,
		 apvar.remark,
		 apVar.createdate,
		 apVar.updatedate,
		 apVar.used_in_pgname

       
      FROM  
          TBL_APP_CONFIG_VAR apVar WITH (NOLOCK)   
      WHERE  
          apVar.row_id = @nEntityRowId;  
  END



 









