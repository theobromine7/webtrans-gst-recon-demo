    
CREATE or Alter PROCEDURE [dbo].[lgt_SP_CheckLRAlreadyUsedIn_LoadingSheet]  
(  
    @LR_ROWIDS VARCHAR(MAX)  
)  
AS  
BEGIN  
  
DECLARE @lrtable TABLE (lr_rowid BIGINT)  
 
 
--  select isincludeinls,* from TBL_LR_HEAD where lr_id='2600500436'
--select isincludeinls,* from TBL_LR_HEAD where lr_id='2600500465'
 
  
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
  where isnull(lr.isincludeinls,0)=1

GROUP BY lr.lr_id, lr.row_id  

END  



