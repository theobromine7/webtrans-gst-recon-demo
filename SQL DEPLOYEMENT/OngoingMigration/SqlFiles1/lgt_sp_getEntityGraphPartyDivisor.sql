    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphPartyDivisor') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphPartyDivisor;
  end
  go
  
  --    lgt_sp_getEntityGraphPartyDivisor 269169500   
    
  CREATE PROCEDURE lgt_sp_getEntityGraphPartyDivisor  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          pd.row_id,    
          pd.Cust_row_id AS CustomerId_Code,  
          (SELECT TOP 1 bc.cust_name FROM TBL_BUS_CUST bc WITH (NOLOCK) WHERE bc.row_id = pd.cust_row_id) AS CustomerId_Text,   
          pd.transportmode2applist AS TransportMode_Code, 
		  ( select elm.[name] from tbl_app_list_elm elm WITH (NOLOCK) WHERE elm.row_id = pd.transportmode2applist ) AS TransportMode_Text,   
          pd.Divisor        
      FROM  
          Tbl_Party_Divisor pd WITH (NOLOCK)   
      WHERE  
          pd.row_id = @nEntityRowId;  
  END