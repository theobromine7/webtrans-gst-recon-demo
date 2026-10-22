CREATE OR ALTER FUNCTION dbo.lgt_fn_challan_lr_pending_amount
(
    @challan_head int,
    @lr_head int = NULL,
    @exclude_settlement_head int = NULL
)
RETURNS decimal(19,4)
AS
BEGIN
    DECLARE @invoice_amount decimal(19,4) = 0,
            @settled_amount decimal(19,4) = 0,
            @credit_mode int,
            @baseline_settlement_row_id int = 0;

    SELECT top 1  @credit_mode = row_id
    FROM dbo.TBL_APP_LIST_ELM
    WHERE elm_ref = 'CREDIT';

    SELECT @baseline_settlement_row_id=ISNULL(TRY_CONVERT(int,def_value),0)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name='LGT_PARTIAL_CS_BASE_SETTLEMENT_ROWID';

    SELECT @invoice_amount = CONVERT(decimal(19,4), ISNULL(SUM(
               ISNULL(cd.CSAmount,0) + ISNULL(cd.CGST,0) +
               ISNULL(cd.SGST,0) + ISNULL(cd.IGST,0)),0))
    FROM dbo.TBL_CHALLEN_DETAILS_SALES cd
    WHERE cd.chal_for2chal_head = @challan_head
      AND (@lr_head IS NULL OR cd.chal_for2challr_head = @lr_head);

    SELECT @settled_amount = CONVERT(decimal(19,4), ISNULL(SUM(
               ISNULL(sd.Total_Received_Amount,0) + ISNULL(sd.TDS,0) +
               ISNULL(sd.Deduction,0)),0))
    FROM dbo.TBL_SETTLEMENT_DETAIL sd
    JOIN dbo.TBL_SETTLEMENT_HEAD sh ON sh.row_id = sd.set_for2st_head
    WHERE sd.challen2challen_head = @challan_head
      AND (@lr_head IS NULL OR sd.lr2lr_head = @lr_head)
      AND (@exclude_settlement_head IS NULL OR sd.set_for2st_head <> @exclude_settlement_head)
      AND sh.row_id > @baseline_settlement_row_id
      AND ISNULL(sh.isFinal,0) = 1
      AND ISNULL(sd.is_cancel,0) = 0
      AND ISNULL(sd.payment_status2app_elm,0) not in (select row_id
    FROM dbo.TBL_APP_LIST_ELM
    WHERE elm_ref = 'CREDIT');

    RETURN CASE WHEN @invoice_amount > @settled_amount
                THEN @invoice_amount - @settled_amount ELSE 0 END;
END;
GO

