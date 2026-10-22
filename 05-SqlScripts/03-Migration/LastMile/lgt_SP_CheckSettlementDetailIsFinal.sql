IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_SP_CheckSettlementDetailIsFinal') 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_SP_CheckSettlementDetailIsFinal;
END
GO
-- lgt_SP_CheckSettlementDetailIsFinal  '555950178,555950179'
CREATE PROCEDURE lgt_SP_CheckSettlementDetailIsFinal
(
    @DetailRowIds VARCHAR(MAX)
)
AS
BEGIN
    -- Convert CSV to table
	declare @ISApply int=0
	select @ISApply= isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_PARTIAL_DS'
if(@ISApply=1)
begin

    SELECT lr.lr_id 
    FROM TBL_SETTLEMENT_DETAIL sd
	left join TBL_LR_HEAD lr on lr.row_id= sd.lr2lr_head
    WHERE sd.row_id IN (
        SELECT value FROM STRING_SPLIT(@DetailRowIds, ',')
    )
    AND ISNULL(sd.is_final, 0) = 1
end
END