
IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_postSave_BillForwarding'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSave_BillForwarding;
END
GO
  
CREATE   PROCEDURE lgt_sp_postSave_BillForwarding        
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
        
    DECLARE @ForwardedStatusElmId INT;       
  DECLARE @lForwarded BIT, @sNewBillfwdNo VARCHAR(20) = '';     
 -------------------------num generation-----------------    
 DECLARE    
@DepartmentRowId INT,     
@BranchRowId INT,     
@State INT,     
@TripCategory INT;     
    
SELECT     
--@DepartmentRowId = JSON_VALUE(@sJsonEntity,'$.DepartmentRowId'),     
--@BranchRowId = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),     
--@State = JSON_VALUE(@sJsonEntity, '$.State'),     
--@TripCategory = JSON_VALUE(@sJsonEntity, '$.TripCategory');     
    
    
    @DepartmentRowId = NULL,  -- or correct dept if applicable    
    @BranchRowId = @nLoginBranchRowId,    
    @State = NULL,    
    @TripCategory = NULL;    
    
    
IF @lIsNewEntry = 1     
BEGIN     
EXEC lgt_sp_generate_doc_SeriesNumber     
@DepartmentRowId = @DepartmentRowId,    
@BranchRowId = @nLoginBranchRowId,    
@State = @State,    
@TripCategory = @TripCategory,    
@ComponentName = 'BILLFWD',    
@GeneratedSeriesNumber = @sNewBillfwdNo OUTPUT;    
    
UPDATE TBL_BILL_FORWARDED_HEAD    
SET billfwd_no = @sNewBillfwdNo WHERE row_id = @nRowId;    
END     
    
print @sNewBillfwdNo    
print 'end of no. series generation'    
    
-----------------end num series -------------------    
        
        
    /* 1️⃣ Get FORWARDED status element */        
    SELECT @ForwardedStatusElmId = elm.row_id        
    FROM TBL_APP_LIST_ELM elm        
    INNER JOIN TBL_APP_LIST lst        
        ON lst.row_id = elm.list_elm2app_list        
    WHERE lst.list_ref = 'BILLFORWARDING'        
      AND elm.name = 'FORWARDED';        
        
    /* Safety */        
    IF @ForwardedStatusElmId IS NULL        
        RETURN;        
        
    /* 2️⃣ RESET previously forwarded LRs NOT present anymore */        
    UPDATE ch        
    SET ch.bill_fwd_status2app_list = NULL        
    FROM tbl_challen_head_sales ch         
    WHERE ch.bill_fwd_status2app_list= @ForwardedStatusElmId        
      AND ch.row_id NOT IN (        
            SELECT d.bill2chall_head_sales       
            FROM tbl_bill_forwarded_detail d        
            WHERE d.detailid2bill_forwarded =    @nRowId      
      );        
        
    /* 3️⃣ MARK currently linked LRs as FORWARDED */        
    UPDATE ch       
    SET ch.bill_fwd_status2app_list = @ForwardedStatusElmId        
    FROM tbl_challen_head_sales ch        
    INNER JOIN tbl_bill_forwarded_detail d        
        ON d.bill2chall_head_sales =ch.row_id        
    WHERE d.detailid2bill_forwarded =  @nRowId;        
        
END 