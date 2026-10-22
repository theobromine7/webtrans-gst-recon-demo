IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getinventoryforasset') AND type = 'P')
    DROP PROCEDURE lgt_sp_getinventoryforasset;
GO
create procedure lgt_sp_getinventoryforasset           
@GrnDetrowid int,       
 @nLoginBranch INT = 0,       
 @nLoginUser INT = 0      
as            
begin       
 select 
     iv.row_id,
     iv.amount,
     iv.quantity,
     iv.stock_det2item_master as ItemCode,
     im.ITEM_NAME asItemText,
     iv.sgst,
     iv.cgst,
     iv.ugst,
     iv.igst
	 ,iv.rate
	      ,iv.serial_no

	 from TBL_INVENTORY iv
         LEFT JOIN TBL_GRN_DETAIL GD WITH (NOLOCK) ON GD.row_id = iv.inv2grndet

        LEFT JOIN TBL_ITEM_PURCHASE im WITH (NOLOCK) ON im.row_id = GD.stock_det2item_master
 where iv.inv2grndet=   @GrnDetrowid 
 order by iv.row_id desc;            
end;      