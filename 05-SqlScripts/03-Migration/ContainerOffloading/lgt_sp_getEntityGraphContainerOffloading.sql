IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_getEntityGraphContainerOffloading' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_getEntityGraphContainerOffloading;
End
GO
-- lgt_sp_getEntityGraphContainerOffloading 2002
CREATE PROCEDURE lgt_sp_getEntityGraphContainerOffloading  
(
    @nEntityRowId INT   
)
As          
BEGIN          
    SET NOCOUNT On;          
          
    select  
	cnd.row_id, 
	cnd.img_extension,
	cnd.img_name,
	cnd.attachmentid,
	cnd.filename,
	cnd.remarks,
	cnd.validity_date
    From tbl_container_head cnd      
 
    Where cnd.row_id = @nEntityRowId 
	
 select     
    doc.row_id,
	doc.containerdocument2_container,
	doc.lr_no2lr_head as LrId_Code,
	lrhead.lr_id as LrId_Text,
	doc.container_no,
	doc.driver_mobile_no
 From tbl_container_details doc  
 left Join TBL_LR_HEAD lrhead with(nolock) On lrhead.row_id = doc.lr_no2lr_head
 Where containerdocument2_container=@nEntityRowId  

 SELECT a.row_id,
       a.containerattachment2container_head,
       a.attachmentid,
       a.img_name,
       a.img_extension,
       a.filename
FROM   tbl_container_attachments a
WHERE  a.containerattachment2container_head = @nEntityRowId;
     
End 


