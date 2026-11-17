IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_getEntityGraphContainerOffloading' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_getEntityGraphContainerOffloading;
End
GO
-- lgt_sp_getEntityGraphContainerOffloading 2000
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
	doc.lr_no2lr_head,
	doc.container_no,
	doc.driver_mobile_no
 From tbl_container_document doc      
 Where containerdocument2_container=@nEntityRowId  
     
End 


