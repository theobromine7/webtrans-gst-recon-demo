    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphHsnMaster') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphHsnMaster;
  end
  go
  
  --    lgt_sp_getEntityGraphHsnMaster 3   
    
  CREATE PROCEDURE lgt_sp_getEntityGraphHsnMaster  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          hsn.row_id,   
		  hsn.hsn_no,
          hsn.creat_date,  
		  hsn.remarks,
		  hsn.cgst,
		  hsn.sgst,
		  hsn.igst,
		  hsn.ugst,  
		  hsn.isactive
    --      hsn.hsn_head2app_elm AS HsnHeadToAppElm_Code,  
		  --( select elm.[name] from tbl_app_list_elm elm WITH (NOLOCK) WHERE elm.row_id = hsn.hsn_head2app_elm ) AS HsnHeadToAppElm_Text
          
      FROM  
          TBL_HSN_HEAD hsn WITH (NOLOCK)   
      WHERE  
          hsn.row_id = @nEntityRowId;  
  END







