
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAppVariableList') and type = 'P')
begin
 drop procedure lgt_sp_getAppVariableList;
end
go

--   lgt_sp_getAppVariableList  '%%'  
    
  create PROCEDURE lgt_sp_getAppVariableList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
  appVar.row_id,   
  isnull(appVar.var_name,'') as VariableName,
  isnull(appVar.def_value, '') as DefaultValue,
  isnull(datype.[name], '') as DataType,
  --isnull(scp.[name], '') as Scope,
  --isnull(vartyp.[name], '') as VarType,
 
  isnull(appVar.used_in_pgname, '') as PageName,
   isnull(appVar.createdate, '') as CreatedDate
 
      
    FROM TBL_APP_CONFIG_VAR appVar
	
   left join TBL_APP_LIST_ELM datype on datype.row_id = appVar.datatypes2app_elm 
 --  left join TBL_APP_LIST_ELM scp on scp.row_id = appVar.scope2app_elm 
  -- left join TBL_APP_LIST_ELM vartyp on vartyp.row_id = appVar.var_type2app_elm 
   
    
   WHERE   
    appVar.var_name LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY appVar.row_id DESC;  
  END;  









  
  
  
  
  
  
  
      
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  