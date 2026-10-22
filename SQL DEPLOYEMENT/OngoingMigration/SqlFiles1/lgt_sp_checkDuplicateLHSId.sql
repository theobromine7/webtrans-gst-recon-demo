if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_checkDuplicateLHSId') and type = 'P')
begin
   drop procedure lgt_sp_checkDuplicateLHSId;
end

go  
    -- lgt_sp_checkDuplicateLHSId "6265"
CREATE PROCEDURE lgt_sp_checkDuplicateLHSId
    @sLHSAddedRowIds VARCHAR(MAX)
	
AS
BEGIN
    SET NOCOUNT ON;
  declare @nRowCount int=0;

   select  lhsh.lhs_no 
    FROM 
	 tbl_lar_head larh
	 left join tbl_lhs_head lhsh on lhsh.row_id=lar_lhs2lhs_head
         WHERE larh.lar_lhs2lhs_head  in ( select item from  dbo.SplitString(@sLHSAddedRowIds, ',') )
 
	
END;
