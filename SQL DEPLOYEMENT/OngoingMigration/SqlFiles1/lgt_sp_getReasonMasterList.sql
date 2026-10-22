
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getReasonMasterList') and type = 'P')
begin
 drop procedure lgt_sp_getReasonMasterList;
end
go

--   lgt_sp_getReasonMasterList  '%%'  
    
  create PROCEDURE lgt_sp_getReasonMasterList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  

    SELECT TOP 1000   
    
   head.row_id,
   isnull(head.title, '' )  as Title,
   isnull(head.[description], '') as [Description],
   CASE 
    WHEN head.[Status] = 1 THEN 'Active'
    WHEN head.[Status] = 0 THEN 'In Active'
    ELSE ''
END AS [Status]

      
    FROM tbl_reason_head head
	
    
   WHERE   
    head.title LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY head.row_id DESC;  
  END;   
  
















  
