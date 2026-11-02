IF OBJECT_ID('dbo.lgt_sp_SelectReciept', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_SelectReciept;
GO

CREATE PROCEDURE dbo.lgt_sp_SelectReciept
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = NULL,
    @sUmbrellaSearchText VARCHAR(30) = NULL,
    @sExcludeRowIds VARCHAR(2000) = NULL,
    @PartyRowId INT,
    @BranchRowId INT,
    @ExcludeCode VARCHAR(MAX) = '',
    @AssigneeRowid INT = -1,
    @isSuperBilling INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExcludedIds TABLE (row_id INT PRIMARY KEY);
    IF NULLIF(@sExcludeRowIds, '') IS NOT NULL
    BEGIN
        INSERT INTO @ExcludedIds(row_id)
        SELECT DISTINCT TRY_CAST(value AS INT)
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE TRY_CAST(value AS INT) IS NOT NULL;
    END;

    ;WITH Debit AS
    (
        SELECT referenceid, SUM(ISNULL(amount, 0)) AS TotalDebit
        FROM dbo.TBL_REFERENCE
        WHERE ref_type2app_elm = 268435683
        GROUP BY referenceid
    )
    SELECT TOP (@nTopRows)
        A.row_id AS Code,
        A.referenceid AS Text,
        A.referencedate AS Create_dt,
        A.amount AS total_amount,
        A.amount - ISNULL(Debit.TotalDebit, 0) AS Total_amount,
        A.amount - ISNULL(Debit.TotalDebit, 0) AS Balance,
        A.party2Buscust AS chal_for2bus_cust,
        C.cust_name AS party,
        CAST(0 AS INT) AS superbillParty_rowid,
        CAST(NULL AS VARCHAR(200)) AS superbillParty_Text,
        B.branch_name AS Chal_createdby_branch_BRANCH_NAME,
        RefType.elm_ref AS ChalType,
        CAST(0 AS FLOAT) AS tds,
        CAST(0 AS FLOAT) AS excess_amt,
        CAST(0 AS FLOAT) AS deduction
    FROM dbo.TBL_REFERENCE A
    LEFT JOIN Debit ON Debit.referenceid = A.referenceid
    LEFT JOIN dbo.TBL_BRANCH B ON B.row_id = A.ref_branch2branch
    LEFT JOIN dbo.TBL_BUS_CUST C ON C.row_id = A.party2Buscust
    LEFT JOIN dbo.TBL_APP_LIST_ELM RefType ON RefType.row_id = A.ref_type2app_elm
	    LEFT JOIN dbo.TBL_BUS_CUST AS E ON A.party2Buscust = E.row_id

    WHERE A.ref_type2app_elm = 268435682
      AND ISNULL(A.is_not_allow, 0) = 0
      --AND A.party2Buscust = @PartyRowId
	 and ((a.party2Buscust=@PartyRowId and @isSuperBilling=0 )or((a.party2Buscust=@PartyRowId or E.party_belongsto_customer=@PartyRowId )  and @isSuperBilling=1  ))

      AND (@sUserSearchText IS NULL OR A.referenceid LIKE @sUserSearchText + '%')
      AND (@sUmbrellaSearchText IS NULL OR A.referenceid LIKE @sUmbrellaSearchText + '%')
      AND NOT EXISTS (SELECT 1 FROM @ExcludedIds X WHERE X.row_id = A.row_id)
      AND (A.amount - ISNULL(Debit.TotalDebit, 0)) > 0
      AND
      (
          NULLIF(@ExcludeCode, '') IS NULL
          OR A.row_id NOT IN
          (
              SELECT TRY_CAST(items AS INT)
              FROM dbo.Split_01(@ExcludeCode, ',')
              WHERE TRY_CAST(items AS INT) IS NOT NULL
          )
      )
    ORDER BY A.referencedate, A.row_id;
END;
GO

