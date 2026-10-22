
IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_postReceive_BillForwarding'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postReceive_BillForwarding;
END
Go
create   PROCEDURE lgt_sp_postReceive_BillForwarding        
(        
      
 @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(20),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX)    
)        
AS        
BEGIN        
    SET NOCOUNT ON;        
        
    DECLARE @RECEIVED_STATUS INT;      
     
  DECLARE @ForwardedStatusElmId INT;     
    
      
 DECLARE @lForwarded BIT, @sNewBillfwdNo VARCHAR(20) = '';     
    
    
        
    -- Get RECEIVED app_list_elm        
    SELECT @RECEIVED_STATUS = elm.row_id        
    FROM tbl_app_list lst        
 join tbl_app_list_elm elm on lst.row_id=elm.list_elm2app_list        
    WHERE lst.list_ref = 'BILLFORWARDING'        
      AND elm.name = 'RECEIVED';        
        
    -- Mark LRs as RECEIVED        
    UPDATE ch        
    SET ch.bill_fwd_status2app_list = @RECEIVED_STATUS ,  
  ch.bill_currunt_branch = @nLoginBranchRowId  
    FROM tbl_challen_head_sales ch        
    INNER JOIN tbl_bill_forwarded_detail d        
        ON d.bill2chall_head_sales= ch.row_id        
    WHERE d.detailid2bill_forwarded = @nRowId  
 and d.received=1;       
   
  UPDATE ch        
    SET ch.bill_fwd_status2app_list = null   
 --,ch.bill_currunt_branch = @nLoginBranchRowId  
    FROM tbl_challen_head_sales ch        
    INNER JOIN tbl_bill_forwarded_detail d        
        ON d.bill2chall_head_sales= ch.row_id        
    WHERE d.detailid2bill_forwarded = @nRowId  
 and d.received=0;      
     -- AND d.is_deleted = 0;        
END;   
  
  