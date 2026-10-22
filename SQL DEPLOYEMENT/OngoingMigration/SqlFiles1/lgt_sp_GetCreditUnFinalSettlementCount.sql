

--lgt_sp_GetCreditUnFinalSettlementCount 268436373
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetCreditUnFinalSettlementCount') and type = 'P')
begin
   drop procedure lgt_sp_GetCreditUnFinalSettlementCount;
end
go
  
create PROCEDURE [dbo].[lgt_sp_GetCreditUnFinalSettlementCount]
(
    @nLoginBranch INT
)
AS
BEGIN

DECLARE @CreditType INT, @isApplyCondition int=0;
DECLARE @nCreditSettlementCount INT = 0
select @isApplyCondition=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_APPLY_UNFINALSETTLEMENTCOUND'
 select @CreditType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT')  

SELECT 
    @nCreditSettlementCount = COUNT(DISTINCT th.row_id)

FROM TBL_TEMPOSHEET_HEAD th WITH (NOLOCK)

INNER JOIN TBL_Settlement_Head sh WITH (NOLOCK)
    ON sh.set_for2ts_head = th.row_id

INNER JOIN TBL_settlement_detail sd WITH (NOLOCK)
    ON sd.set_for2st_head = sh.row_id

WHERE 
    th.ts_from2branch = @nLoginBranch
    AND sh.isFinal = 0
    AND sd.payment_status2app_elm = @CreditType

SELECT @nCreditSettlementCount AS CreditUnFinalSettlementCount

END