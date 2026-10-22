
--select * from tbl_ledgers where sub_name='ANL PARCEL SERVICE'
if exists(select 1 from sys.objects where lower(name) = 'LGT_SP_GetRefSettlement' and type = 'P')
begin
   drop procedure LGT_SP_GetRefSettlement;
end

go
create PROCEDURE [dbo].[LGT_SP_GetRefSettlement]  --[LGT_SP_GetRefSettlement] 100000187
    @VOUCHERDETAIL2LEDGERS BIGINT 
	,@nLoginBranch int=null
	,@nLoginUser int=null
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AgainstReference BIGINT;

    SELECT @AgainstReference = row_id 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'AGAINSTREFERENCE';

    SELECT  
        v.*,
        (
            ISNULL(v.AMOUNT, 0) -
            ISNULL(
                (
                    SELECT SUM(r.AMOUNT)
                    FROM vw_getrefagnstvoucher r
                    WHERE r.REFERENCEID = v.REFERENCEID
                      AND r.VOUCHERDETAIL2LEDGERS = v.VOUCHERDETAIL2LEDGERS
                      AND r.REF_TYPE2APP_ELM = @AgainstReference
                ), 0
            )
        ) AS OUSTANDINGAMT
    FROM vw_getrefagnstvoucher v
    WHERE v.VOUCHERDETAIL2LEDGERS = @VOUCHERDETAIL2LEDGERS

END
GO
