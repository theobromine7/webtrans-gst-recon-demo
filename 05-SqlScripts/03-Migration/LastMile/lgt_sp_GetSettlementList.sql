if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSettlementList') and type = 'P')
begin
   drop procedure lgt_sp_GetSettlementList;
end

go
CREATE  PROCEDURE dbo.lgt_sp_GetSettlementList
    @nLoginBranch int,
    @sUmbrellaSearchText varchar(200) = '%',
    @lIsShowOpenSetList bit,
    @dFromDate date = NULL,
    @dToDate date = NULL,
    @sSettlementNo varchar(50) = '',
    @sDrsNo varchar(50) = '',
    @sLrNo varchar(50) = '',
    @sCsNo varchar(50) = '',
    @nSettlementType int = 0,
    @sPaymentMode varchar(50) = '',
    @sGodown varchar(100) = '',
    @sPartyOrSupervisor varchar(150) = '',
    @sTransactionNo varchar(150) = '',
    @nPageNumber int = 1,
    @nPageSize int = 100
AS
BEGIN
    SET NOCOUNT ON;

    SET @nPageNumber = CASE WHEN ISNULL(@nPageNumber, 0) < 1 THEN 1 ELSE @nPageNumber END;
    SET @nPageSize = CASE
        WHEN ISNULL(@nPageSize, 0) < 25 THEN 25
        WHEN @nPageSize > 500 THEN 500
        ELSE @nPageSize
    END;

    SET @sUmbrellaSearchText = CASE
        WHEN NULLIF(LTRIM(RTRIM(@sUmbrellaSearchText)), '') IS NULL THEN '%'
        ELSE @sUmbrellaSearchText
    END;

    DECLARE @IsControllingBranchWise int = 0,
            @ParentBranch int,
            @Offset int = (@nPageNumber - 1) * @nPageSize;

    SELECT @IsControllingBranchWise = ISNULL(TRY_CONVERT(int, def_value), 0)
    FROM dbo.TBL_APP_CONFIG_VAR
    WHERE var_name = 'LGT_IS_CONTROLING_BRANCHWISE_LAR';

    SELECT @ParentBranch = ISNULL(rep_branch2branch, row_id)
    FROM dbo.TBL_BRANCH
    WHERE row_id = @nLoginBranch;

    CREATE TABLE #BranchHierarchy
    (
        row_id int NOT NULL PRIMARY KEY
    );

    IF @IsControllingBranchWise = 1
    BEGIN
        ;WITH BranchHierarchy AS
        (
            SELECT row_id
            FROM dbo.TBL_BRANCH
            WHERE row_id = @ParentBranch

            UNION ALL

            SELECT b.row_id
            FROM dbo.TBL_BRANCH b
            JOIN BranchHierarchy bh ON b.rep_branch2branch = bh.row_id
        )
        INSERT #BranchHierarchy (row_id)
        SELECT DISTINCT row_id
        FROM BranchHierarchy
        OPTION (MAXRECURSION 100);
    END
    ELSE
    BEGIN
        INSERT #BranchHierarchy (row_id) VALUES (@nLoginBranch);
    END;

    SELECT
        a.row_id AS RowId,
        ISNULL(a.settlement_no, '') AS SettlementNo,
        CONVERT(char(10), a.create_dt, 103) AS CreateDate,
        CASE a.settlement_by
            WHEN 1 THEN 'Temposheet'
            WHEN 2 THEN 'GC Wise'
            WHEN 3 THEN 'Party Wise'
            ELSE ''
        END AS SettlementBy,
        ISNULL(b.temposheet_no, '') AS drsno,
        ISNULL(gd.branch_name, '') AS GodownName,
        ISNULL(gddrs.branch_name, '') AS DrsGodownName,
        CASE WHEN ISNULL(a.isFinal, 0) = 0 THEN 'No' ELSE 'Yes' END AS isfinal,
        ISNULL(payMode.name, '') AS PaymentMode,
        COALESCE(NULLIF(party.cust_name, ''), NULLIF(supervisor.cust_name, ''), 'Not Available') AS PartyOrSupervisor,
        ISNULL(a.transaction_id, '') AS TransactionNo,
        COUNT(1) OVER () AS TotalMatched
    FROM dbo.TBL_SETTLEMENT_HEAD a
    LEFT JOIN dbo.TBL_TEMPOSHEET_HEAD b ON b.row_id = a.set_for2ts_head
    LEFT JOIN dbo.TBL_BRANCH gd ON gd.row_id = a.set2godown
    LEFT JOIN dbo.TBL_BRANCH gddrs ON gddrs.row_id = b.tempo2godown
    LEFT JOIN dbo.TBL_APP_LIST_ELM payMode ON payMode.row_id = a.payment_status2app_elm
    LEFT JOIN dbo.TBL_BUS_CUST supervisor ON supervisor.row_id = b.vendor2bus_Cust
    LEFT JOIN dbo.TBL_BUS_CUST party ON party.row_id = a.set_for2bus_cust
    WHERE a.SaveThrAngularPage = 1
      AND a.set_createdby2branch IN (SELECT row_id FROM #BranchHierarchy)
      AND ISNULL(a.isFinal, 0) = CASE WHEN @lIsShowOpenSetList = 1 THEN 0 ELSE 1 END
      AND (@dFromDate IS NULL OR a.create_dt >= @dFromDate)
      AND (@dToDate IS NULL OR a.create_dt < DATEADD(day, 1, @dToDate))
      AND (NULLIF(@sSettlementNo, '') IS NULL OR a.settlement_no LIKE '%' + @sSettlementNo + '%')
      AND (NULLIF(@sDrsNo, '') IS NULL OR b.temposheet_no LIKE '%' + @sDrsNo + '%')
      AND (@nSettlementType = 0 OR a.settlement_by = @nSettlementType)
      AND (NULLIF(@sPaymentMode, '') IS NULL OR payMode.name LIKE '%' + @sPaymentMode + '%')
      AND
      (
          NULLIF(@sGodown, '') IS NULL
          OR gd.branch_name LIKE '%' + @sGodown + '%'
          OR gddrs.branch_name LIKE '%' + @sGodown + '%'
      )
      AND
      (
          NULLIF(@sPartyOrSupervisor, '') IS NULL
          OR party.cust_name LIKE '%' + @sPartyOrSupervisor + '%'
          OR supervisor.cust_name LIKE '%' + @sPartyOrSupervisor + '%'
          OR EXISTS
          (
              SELECT 1
              FROM dbo.TBL_SETTLEMENT_DETAIL sd
              JOIN dbo.TBL_LR_HEAD lr ON lr.row_id = sd.lr2lr_head
              LEFT JOIN dbo.TBL_BUS_CUST consignee ON consignee.row_id = lr.lr_con2bc_cust
              LEFT JOIN dbo.TBL_BUS_CUST consignor ON consignor.row_id = lr.lr_cor2bc_cust
              WHERE sd.set_for2st_head = a.row_id
                AND
                (
                    consignee.cust_name LIKE '%' + @sPartyOrSupervisor + '%'
                    OR consignor.cust_name LIKE '%' + @sPartyOrSupervisor + '%'
                )
          )
      )
      AND
      (
          NULLIF(@sTransactionNo, '') IS NULL
          OR a.transaction_id LIKE '%' + @sTransactionNo + '%'
          OR EXISTS
          (
              SELECT 1
              FROM dbo.TBL_SETTLEMENT_DETAIL sd
              WHERE sd.set_for2st_head = a.row_id
                AND sd.transaction_id LIKE '%' + @sTransactionNo + '%'
          )
      )
      AND
      (
          NULLIF(@sLrNo, '') IS NULL
          OR EXISTS
          (
              SELECT 1
              FROM dbo.TBL_SETTLEMENT_DETAIL sd
              JOIN dbo.TBL_LR_HEAD lr ON lr.row_id = sd.lr2lr_head
              WHERE sd.set_for2st_head = a.row_id
                AND lr.lr_id LIKE '%' + @sLrNo + '%'
          )
      )
      AND
      (
          NULLIF(@sCsNo, '') IS NULL
          OR EXISTS
          (
              SELECT 1
              FROM dbo.TBL_SETTLEMENT_DETAIL sd
              JOIN dbo.TBL_CHALLEN_HEAD_SALES ch ON ch.row_id = sd.challen2challen_head
              WHERE sd.set_for2st_head = a.row_id
                AND ch.challen_id LIKE '%' + @sCsNo + '%'
          )
      )
      AND
      (
          @sUmbrellaSearchText = '%'
          OR a.settlement_no LIKE @sUmbrellaSearchText
          OR b.temposheet_no LIKE @sUmbrellaSearchText
          OR gd.branch_name LIKE @sUmbrellaSearchText
          OR gddrs.branch_name LIKE @sUmbrellaSearchText
          OR payMode.name LIKE @sUmbrellaSearchText
          OR party.cust_name LIKE @sUmbrellaSearchText
          OR supervisor.cust_name LIKE @sUmbrellaSearchText
          OR a.transaction_id LIKE @sUmbrellaSearchText
          OR EXISTS
          (
              SELECT 1
              FROM dbo.TBL_SETTLEMENT_DETAIL sd
              LEFT JOIN dbo.TBL_LR_HEAD lr ON lr.row_id = sd.lr2lr_head
              LEFT JOIN dbo.TBL_CHALLEN_HEAD_SALES ch ON ch.row_id = sd.challen2challen_head
              WHERE sd.set_for2st_head = a.row_id
                AND
                (
                    lr.lr_id LIKE @sUmbrellaSearchText
                    OR ch.challen_id LIKE @sUmbrellaSearchText
                    OR sd.transaction_id LIKE @sUmbrellaSearchText
                )
          )
      )
    ORDER BY a.row_id DESC
    OFFSET @Offset ROWS FETCH NEXT @nPageSize ROWS ONLY;
END;
GO


--EXEC lgt_sp_GetSettlementList 268436139, '%%', 1

if exists(select 1 from sys.objects where lower(name) = lower('SP_ts_settlement_List') and type = 'P')
begin
   drop procedure SP_ts_settlement_List;
end

go 
  
CREATE PROCEDURE [dbo].[SP_ts_settlement_List]   
  @whereSql nvarchar(max)  
AS      
BEGIN    
EXEC('   
SELECT  
 A.row_id,  
 A.ts_set_no as Ts_set_no,  
 A.ts_sdate as Ts_sdate,  
 A.ts_stime as Ts_stime,  
 A.remark as Remark,  
 B.branch_name as Ts_set_from_branch_BRANCH_NAME  
,C.login_id as Ts_set_create_user_LOGIN_ID  
,A.ts_set_from2branch,  
A.ts_set_create2user ,  
Replace(C.login_id,space(1),''''),  
Replace(A.remark,space(1),''''),  
Replace(B.branch_name,space(1),''''),  
ROW_NUMBER() OVER (ORDER BY A.row_id) AS row_index   
FROM TBL_TS_SETTLEMENT A  with (nolock)
left outer join TBL_BRANCH B   with (nolock) on A.TS_SET_FROM2BRANCH =B.row_id   
left outer join TBL_USER C    with (nolock) on A.TS_SET_CREATE2USER =C.row_id   
 WHERE '+@whereSql+' and savethrangularpage =0 ORDER BY Ts_sdate DESC  ' )  
END  
go
