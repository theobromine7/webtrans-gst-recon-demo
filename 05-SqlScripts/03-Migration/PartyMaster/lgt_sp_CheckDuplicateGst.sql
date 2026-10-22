  if exists (select 1 from sys.objects where name = 'lgt_sp_CheckDuplicateGst' and type = 'P')
DROP PROCEDURE lgt_sp_CheckDuplicateGst;
GO
--lgt_sp_CheckDuplicateGst '05AAACG2115R1ZN',2000055    
Create  PROCEDURE lgt_sp_CheckDuplicateGst    
(    
    @GstNo      VARCHAR(50),      
    @partyrowid int=0       
)    
AS    
BEGIN    
  
 
    SET NOCOUNT ON; declare @staterowid int;    
    --set @staterowid= CAST(@StateId as int)    
    SET @GstNo = ltrim(rtrim(@GstNo));    
    
    IF EXISTS    
    (    
        SELECT 1    
        FROM TBL_ADDRESS A    
        WHERE    
               ltrim(rtrim(isnull(A.gst_no,''))) = @GstNo    
			   and @GstNo <>'' and a.address2bus_cust <> @partyrowid    
    
    ) and 1=2   
    BEGIN    
        SELECT    
            1 AS IsDuplicate,    
            'Duplicate GST Number' AS Message;    
    END    
    ELSE    
    BEGIN    
        SELECT    
            0 AS IsDuplicate,    
            '' AS Message;    
    END    
END 