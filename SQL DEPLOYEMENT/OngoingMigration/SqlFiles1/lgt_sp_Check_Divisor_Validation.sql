  

  IF EXISTS(SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Check_Divisor_Validation') AND type = 'P')
  BEGIN
      DROP PROCEDURE lgt_sp_Check_Divisor_Validation;
  END
  GO
  
  CREATE PROCEDURE lgt_sp_Check_Divisor_Validation
  (
      @CustomerId INT,
      @TransportMode INT
  )
  AS
  BEGIN
      SET NOCOUNT ON;
  
      IF EXISTS ( SELECT 1 FROM Tbl_Party_Divisor WITH (NOLOCK) WHERE cust_row_id = @CustomerId AND transportmode2applist = @TransportMode )
      BEGIN

          SELECT 0 AS Result, 'Divisor Already exists' AS Message;
      END
      ELSE
      BEGIN          
          SELECT 1 AS Result, '' AS Message;
      END
  END
  GO
  