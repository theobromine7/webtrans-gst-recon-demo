IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_checkChallanFinalStatus') AND type = 'P')
DROP PROCEDURE lgt_sp_checkChallanFinalStatus;
GO
-- lgt_sp_checkChallanFinalStatus ' 805978127,805978145,805978147'

-- lgt_sp_checkChallanFinalStatus '805978146'
  --select * from TBL_LR_HEAD where lr_id in ('2501500044', '2501500046', '2501500042')
CREATE PROCEDURE lgt_sp_checkChallanFinalStatus
    @sAddedGcRowIds VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
	declare @lrpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');
	declare @IsApplyCndtn int;
	select @IsApplyCndtn= def_value from  TBL_APP_CONFIG_VAR where var_name='IsFinalTickForPaidGC'
	declare @PaymentType int 
	select @PaymentType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH')
 
	--select @lrpaytype
    SELECT lr.lr_id
    FROM tbl_lr_head lr
    left  JOIN TBL_CHALLEN_DETAILS_SALES chd ON lr.row_id = chd.chal_for2challr_head
    left  JOIN TBL_CHALLEN_HEAD_SALES ch ON ch.row_id = chd.chal_for2chal_head


    WHERE  receiptmode2AppElm = @PaymentType and
	lr.row_id IN (SELECT item FROM dbo.SplitString(@sAddedGcRowIds, ','))
      AND ISNULL(ch.isFinal, 0) = 0
	  and lr.lr_payment_type2app_elm=@lrpaytype
	  and @IsApplyCndtn=0
	  ; 
END

--select lr_payment_type2app_elm, * from TBL_LR_HEAD where  lr_id='2501500045'
--select * from TBL_APP_LIST_ELM where row_id=268435464   --PAID

--select * from TBL_APP_LIST where row_id=268435458 --LOCAL_COLLECTION

--select lr_head2challan,* from tbl_lr_head where lr_id='2501500039'


--select * from TBL_CHALLEN_DETAILS_SALES where chal_for2challr_head=805978125
