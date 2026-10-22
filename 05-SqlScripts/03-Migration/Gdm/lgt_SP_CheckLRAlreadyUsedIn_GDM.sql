if exists(select 1 from sys.objects where lower(name) = lower('lgt_SP_CheckLRAlreadyUsedIn_GDM') and type = 'P')
begin
   drop procedure lgt_SP_CheckLRAlreadyUsedIn_GDM;
end

go

        

	    
CREATE  PROCEDURE [dbo].[lgt_SP_CheckLRAlreadyUsedIn_GDM]  
(  
    @LR_ROWIDS VARCHAR(MAX)  
)  
AS  
BEGIN  
  
DECLARE @lrtable TABLE (lr_rowid BIGINT)  
 
 
	declare @nLinkToGdmRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM');
 
  
INSERT INTO @lrtable  
SELECT val   
FROM fn_String_To_Table(@LR_ROWIDS, ',', 1)  
 
SELECT   
    lr.lr_id,  
    lr.row_id AS lr_rowid  
FROM  
 tbl_lr_head lr WITH(NOLOCK)  
    
INNER JOIN @lrtable t  
  ON t.lr_rowid = lr.row_id 
  where isnull(lr.lr_ops_status2app_elm,0)=@nLinkToGdmRowId
 


GROUP BY lr.lr_id, lr.row_id  

END  




