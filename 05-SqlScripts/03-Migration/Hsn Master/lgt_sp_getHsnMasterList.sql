
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getHsnMasterList') and type = 'P')
begin
 drop procedure lgt_sp_getHsnMasterList;
end
go

--   lgt_sp_getHsnMasterList  '%%'  
    
  create PROCEDURE lgt_sp_getHsnMasterList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
   hsn.row_id,   
  isnull(hsn.hsn_no,'') as [Hsn No],
  isnull(hsn.creat_date,'') as [Created Date],
  isnull(hsn.remarks,'') as [Remarks],
  isnull(hsn.cgst,'') as CGST,
  isnull(hsn.sgst,'') as SGST,
  isnull(hsn.igst,'') as IGST,
  isnull(hsn.ugst,'') as UGST
 -- isnull(hsn.isactive,'') as isactive

  -- isnull(elm.[name],'')  AS [Status]
 
      
    FROM TBL_HSN_HEAD hsn
	
   left join TBL_APP_LIST_ELM elm on elm.row_id = hsn.hsn_head2app_elm 
   
    
   WHERE   
    hsn.hsn_no LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY hsn.row_id DESC;  
  END;  






  
  
  
  
  
  
  
      
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  