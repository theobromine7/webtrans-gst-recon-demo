
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getStationryMasterList') and type = 'P')
begin
 drop procedure lgt_sp_getStationryMasterList;
end
go

--   lgt_sp_getStationryMasterList  '%%'  
    
  create PROCEDURE lgt_sp_getStationryMasterList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
   stry.row_id,   
  isnull(br.branch_name,'') as Branch,
  isnull(bc.cust_name,'') as Customer,
  isnull(elm.[name],'') as NumberingScheme,
  isnull(doc.doc_type,'') as DocumnetType,
  isnull(stry.statnry_alfa_code,'') as StationryAlfaCode,
  isnull(stry.effective_date,'') as EffectiveDate
  
      
    FROM TBL_STATIONRY stry
	
   left join TBL_BRANCH br on br.row_id = stry.statnry2branch 
   left join TBL_APP_LIST_ELM elm on elm.row_id = stry.numbering_scheme2app_elm 
   left join tbl_bus_cust bc on bc.row_id = stry.statnry2bus_cust 
   left join TBL_DOCUMENT_TYPES doc on doc.row_id = stry.statnry2doc_type 
   
    
   WHERE   
    br.branch_name LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY stry.row_id DESC;  
  END;  









  
  
  
  
  
  
  
      
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  