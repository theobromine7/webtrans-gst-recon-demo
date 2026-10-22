

--lgt_SP_GetTransLedgers 'Ledger',-1,268436344,268435552
--lgt_SP_GetTransLedgers 'GroupwiseLedger',-1,268436344,268435552
CREATE OR ALTER PROCEDURE [dbo].[lgt_SP_GetTransLedgers]
    @LedgerType       VARCHAR(50)='',      -- 'GroupwiseLedger' or 'Ledger'
    @AccessClassRowId  INT=null,     -- Admin or Normal User
    @LoginBranchRowId     INT=null,
	@nLoginUserRowId     INT=null
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @AccessClassName VARCHAR(100) = '';

    SELECT top 1 @AccessClassName = title
    FROM TBL_ACCESS_CLASS
    WHERE Row_Id = @AccessClassRowId;

    --------------------------------------------------------------------
    -- CASE 1:  LEDGER (Load TBL_MAINGROUP)
    --------------------------------------------------------------------
    IF (@LedgerType = 'Ledger')
    BEGIN
        --IF ( @LoginBranchRowId = 268436222 OR UPPER(@AccessClassName) = 'ADMIN' )
        --BEGIN
        --    SELECT row_id Code,sub_name Text 
        --    FROM TBL_LEDGERS 
        --    WHERE row_id IN (
        --        SELECT dt.voucherdetail2ledgers
        --        FROM TBL_VMASTER V 
        --        INNER JOIN TBL_VOUCHER_DETAIL Dt 
        --            ON v.row_id = dt.voucherdetail2vmaster
        --        GROUP BY dt.voucherdetail2ledgers
        --    );
        --END
        --ELSE
        BEGIN
            SELECT row_id Code,sub_name Text 
            FROM TBL_LEDGERS 
            WHERE row_id IN (
                SELECT dt.voucherdetail2ledgers
                FROM TBL_VMASTER V 
                INNER JOIN TBL_VOUCHER_DETAIL Dt 
                    ON v.row_id = dt.voucherdetail2vmaster
                WHERE v.vmaster2branch =@LoginBranchRowId
                GROUP BY dt.voucherdetail2ledgers
            ) ;
        END

        RETURN;
    END
   


    --------------------------------------------------------------------
    -- CASE 2: GROUPWISE LEDGER (Load TBL_LEDGERS)
    --------------------------------------------------------------------
    IF (@LedgerType ='GroupwiseLedger' )
	 BEGIN
        IF (UPPER(@AccessClassName) = 'ADMIN')
        BEGIN
            SELECT row_id Code,groupname Text 
            FROM TBL_MAINGROUP;
        END
        ELSE
        BEGIN
            SELECT row_id Code,groupname Text 
            FROM TBL_MAINGROUP;
            -- if future need, you can add branch filter here also
        END

        RETURN;
    END
END
