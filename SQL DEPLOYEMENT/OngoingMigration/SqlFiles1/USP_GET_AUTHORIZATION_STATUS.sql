alter PROC USP_GET_AUTHORIZATION_STATUS       
@user VARCHAR(100),      
@row_id varchar(100)      
AS      
BEGIN      
-- Assuming doc_type is unique and the function expects a single value like an ID or another column.      
DECLARE @docId INT;      
      
SELECT @docId = (SELECT TOP 1 row_id FROM TBL_DOCUMENT_TYPES WHERE doc_type = 'VMASTER');      
select    
case when Vmaster_Approval2app_elm is null then 1 else 0 end as  IsEntryEditable             
         
--,case when (select dbo.Fun_Get_Authorization_Status(@User,@docId))=1 and Vmaster_Approval2app_elm is null then 1 else 0 end as   IsShowRejectBtn        
--,case when (select dbo.Fun_Get_Authorization_Status(@User,@docId))=1 and Vmaster_Approval2app_elm is null then 1 else 0 end as   IsShowApproveBtn       
       
,case when Vmaster_Approval2app_elm is null then 'Initiated' else 'Approved' end as  Autorization ,
case when Vmaster_Approval2app_elm is null then 1 else 0 end as   IsShowApproveBtn ,
0 as IsShowRejectBtn  
from tbl_vmaster where row_id=@row_id;        
END      
      