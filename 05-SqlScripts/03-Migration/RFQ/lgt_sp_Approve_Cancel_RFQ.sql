

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_Approve_Cancel_RFQ') and type = 'P')
--lgt_sp_Approve_Cancel_RFQ 2029,2080,268436597,'Approve'
 --select Rfq_Cancel_Reason,* from tbl_rfq_head where row_id=2031
begin
   drop procedure lgt_sp_Approve_Cancel_RFQ;
end
  
go
Create procedure [dbo].[lgt_sp_Approve_Cancel_RFQ] 
         
(        
    @RowIdHead int,  
     @RowIdDetail int,  
	 @ApproveBy int,
	 @opr varchar(50)
	 ,@remark VARCHAR(MAX) = NULL
  )                                                                                                                                          
AS                                                                                                                                          
BEGIN        

  DECLARE @ApproveStatus INT;

SELECT @ApproveStatus = row_id 
FROM TBL_APP_LIST_ELM 
WHERE elm_ref = 'RFQ_STATUS' AND name = 'Aprooved'

  SET NOCOUNT ON;  
  if(@opr='Approve')
  BEGIN
  update TBL_RFQ_ENTRY set OpsStatus=3,approve_status=1,approve_date=GETDATE(),approve_user=@ApproveBy
  where row_id=@RowIdDetail;
  
  update tbl_rfq_head  set rfq_status=2 ,approve_date=GETDATE(),approve_user=@ApproveBy
  where row_id = @RowIdHead
                                                
 END  

   
  IF (@opr = 'Cancel')
	BEGIN
		UPDATE TBL_RFQ_HEAD 
		SET Rfq_Cancel_By = @ApproveBy,
		 rfq_status=3,
			Rfq_Cancel_Reason = @remark
			
		WHERE row_id = @RowIdHead;
	END
END
  
              
