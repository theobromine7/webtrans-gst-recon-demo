
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getPartyDivisorList') and type = 'P')
begin
 drop procedure lgt_sp_getPartyDivisorList;
end
go

--   lgt_sp_getPartyDivisorList  '%%'     

      
  create PROCEDURE lgt_sp_getPartyDivisorList (    
    @sUmbrellaSearchText varchar(100)    
  )    
  AS    
  BEGIN    
    SELECT TOP 1000     
      
   pd.row_id,     
   isnull(bc.cust_name,'') AS  Customer,    
   isnull(bc.user_def_id, '') AS [User Def Id],  
   isnull(elm.[name],'') AS [Transporter Mode],  
   isnull(pd.Divisor, 0) AS Divisor  
        
    FROM Tbl_Party_Divisor pd    
   left join TBL_APP_LIST_ELM elm on elm.row_id = pd.transportmode2applist   
   left join tbl_bus_cust bc on bc.row_id = pd.cust_row_id   
      
   WHERE     
    bc.cust_name LIKE '%' + @sUmbrellaSearchText + '%'    
        
    ORDER BY pd.row_id DESC;    
  END;    
  
  
  
    
    
    
    
    
    
    
        
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    


  
  
  
  
  
  
  
      
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  