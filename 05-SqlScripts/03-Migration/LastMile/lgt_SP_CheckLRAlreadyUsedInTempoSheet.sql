
if exists(select 1 from sys.objects where lower(name) = lower('lgt_SP_CheckLRAlreadyUsedInTempoSheet') and type = 'P')
begin
   drop procedure lgt_SP_CheckLRAlreadyUsedInTempoSheet;
end
go
  
CREATE PROCEDURE [dbo].[lgt_SP_CheckLRAlreadyUsedInTempoSheet]
(
    @LR_ROWIDS VARCHAR(MAX)
)
AS
BEGIN

DECLARE @lrtable TABLE (lr_rowid BIGINT)
DECLARE  @isApplyCondition int=0;
	declare @nLrReturnstatus int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');	
  declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');    
    declare @Unloaded int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED'); 


select @isApplyCondition=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_CHECK_DUPLICATE_LR_TS'
SET @isApplyCondition=1;

INSERT INTO @lrtable
SELECT val 
FROM fn_String_To_Table(@LR_ROWIDS, ',', 1)
IF( @isApplyCondition=1) BEGIN 
SELECT 
    lr.lr_id,
    lr.row_id AS lr_rowid
FROM TBL_TEMPOSHEET_DET td WITH(NOLOCK)
INNER JOIN tbl_lr_head lr WITH(NOLOCK)
    ON lr.row_id = td.ts_det2lr_head
INNER JOIN @lrtable t
    ON t.lr_rowid = lr.row_id
	and isnull(lr.lr_ops_status2app_elm,0)  not in (@nLrReturnstatus,@nReturned,@Unloaded)

GROUP BY lr.lr_id, lr.row_id
END
END