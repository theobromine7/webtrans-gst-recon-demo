IF EXISTS (
    SELECT 1 
    FROM sys.all_objects 
    WHERE LOWER(name) = LOWER('lgt_sp_SelectReciept_payment') 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectReciept_payment;
GO

create PROCEDURE lgt_sp_SelectReciept_payment   
    @nTopRows INT,                                 
    @sUserSearchText VARCHAR(30) = NULL,                  
    @sUmbrellaSearchText VARCHAR(30) = NULL,             
    @sExcludeRowIds VARCHAR(2000) = NULL,    
    @PartyRowId INT,  
    @BranchRowId INT = 0,  
    @ExcludeCode VARCHAR(MAX) = ''  
AS  
BEGIN  
SET NOCOUNT ON;  

    DECLARE @ExcludedIds TABLE (row_id INT);  

    IF @sExcludeRowIds IS NOT NULL AND @sExcludeRowIds <> ''  
    BEGIN  
        INSERT INTO @ExcludedIds (row_id)  
        SELECT TRY_CAST(value AS INT)   
        FROM STRING_SPLIT(@sExcludeRowIds, ',')  
        WHERE ISNUMERIC(value) = 1;  
    END  

    SELECT TOP (@nTopRows)  
        A.row_id AS Code,  
        A.referenceid AS Text,  

    
        A.amount ,  

      
        A.amount - ISNULL(Debit.TotalDebit, 0) AS Amount,  
        A.amount - ISNULL(Debit.TotalDebit, 0) AS Balance,  
		Debit.TotalDebit as DebitAmount,
        A.referencedate,  
        v.row_id AS VoucherId,  
        v.series_id AS VoucherNo,          
        B.branch_name AS Chal_createdby_branch_BRANCH_NAME,  
        A.amt_type2app_elm,  
        Amt.elm_ref AS AmountType,          
        A.party2Buscust,  
        C.cust_name AS party,  
        A.parent_ref2Reference,  
        D.elm_ref AS ChalType  

    FROM dbo.TBL_REFERENCE AS A  

   
    LEFT JOIN (
        SELECT referenceid, SUM(amount) AS TotalDebit
        FROM TBL_REFERENCE
        WHERE ref_type2app_elm = 268435683
        GROUP BY referenceid
    ) Debit ON Debit.referenceid = A.referenceid  

    LEFT JOIN dbo.TBL_BRANCH AS B   
        ON A.ref_branch2branch = B.row_id  

    LEFT JOIN dbo.tbl_bus_cust AS C   
        ON A.party2Buscust = C.row_id  

    LEFT JOIN dbo.TBL_APP_LIST_ELM AS D   
        ON A.ref_type2app_elm = D.row_id  

    LEFT JOIN dbo.TBL_APP_LIST_ELM AS Amt    
        ON A.amt_type2app_elm = Amt.row_id  

    LEFT JOIN dbo.TBL_VOUCHER_DETAIL AS E   
        ON A.ref_vch_no2voucherdetail = E.row_id  

    LEFT JOIN tbl_vmaster v   
        ON v.row_id = E.voucherdetail2vmaster  

    WHERE   
        (@sUserSearchText IS NULL OR A.referenceid LIKE @sUserSearchText + '%')   
        AND (@sUmbrellaSearchText IS NULL OR A.referenceid LIKE @sUmbrellaSearchText + '%')   

        AND (  
            NOT EXISTS (SELECT 1 FROM @ExcludedIds ex WHERE ex.row_id = A.row_id)  
            OR @sExcludeRowIds IS NULL  
        )  

       
        AND A.ref_type2app_elm = 268435682  

        AND ISNULL(A.is_not_allow, 0) = 0  
        AND A.party2Buscust = @PartyRowId  
       -- AND A.ref_branch2branch = @BranchRowId  

        AND (A.amount - ISNULL(Debit.TotalDebit, 0)) > 0  

        AND (  
            ISNULL(@ExcludeCode, '') = ''  
            OR A.row_id NOT IN (  
                SELECT TRY_CAST(items AS INT)   
                FROM dbo.Split_01(@ExcludeCode, ',')  
                WHERE ISNUMERIC(items) = 1  
            )  
        )  

END
GO