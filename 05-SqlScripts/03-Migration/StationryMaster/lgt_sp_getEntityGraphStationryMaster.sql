    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphStationryMaster') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphStationryMaster;
  end
  go
  
  --    lgt_sp_getEntityGraphStationryMaster 3   
    
  CREATE PROCEDURE lgt_sp_getEntityGraphStationryMaster  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          stry.row_id, 	
          stry.statnry2branch AS Branch_Code,  
		  ( select br.branch_name from TBL_BRANCH br WITH (NOLOCK) WHERE br.row_id = stry.statnry2branch ) AS Branch_Text,
		   stry.statnry2bus_cust AS PartyName_Code,  
		  ( select cust.cust_name from TBL_BUS_CUST cust WITH (NOLOCK) WHERE cust.row_id = stry.statnry2bus_cust ) AS PartyName_Text,
		   stry.numbering_scheme2app_elm AS NumberingScheme_Code,  
		  ( select elm.[name] from TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = stry.numbering_scheme2app_elm ) AS NumberingScheme_Text,
          stry.statnry2doc_type AS DocType_Code,  
		  ( select dcty.doc_type from TBL_DOCUMENT_TYPES dcty WITH (NOLOCK) WHERE dcty.row_id = stry.statnry2doc_type ) AS DocType_Text,
		  stry.statnry_alfa_code,
		  stry.start_number,
		  stry.end_number,
		  stry.current_number,
		  stry.effective_date

      FROM  
          TBL_STATIONRY stry WITH (NOLOCK)   
      WHERE  
          stry.row_id = @nEntityRowId;  
  END








