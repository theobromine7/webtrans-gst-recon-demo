--select * from TBL_CONTACT
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_selectchallenfordetail') and type = 'P')
begin
   drop procedure lgt_sp_selectchallenfordetail;
end

go     

  
    
create PROCEDURE [dbo].[lgt_sp_selectchallenfordetail]    
(    
    @nTopRows INT,    
    @sUserSearchText VARCHAR(30),    
    @sUmbrellaSearchText VARCHAR(30) = '',    
    @sExcludeRowIds VARCHAR(2000) = '',    
    @sLoginBranchRowId VARCHAR(15),    
    @sLoginUserRowId VARCHAR(15)    
)    
AS    
BEGIN TRY    
    DECLARE @sErrMsg NVARCHAR(1000),     
            @nErrServ SMALLINT,     
            @nErrState SMALLINT,     
            @sCustomErrMsg VARCHAR(255) = '';    
    
    DECLARE @credittype INT,@Chalstatus int ;    
    SELECT @credittype = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CREDIT');    
    SELECT @Chalstatus = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS', 'SETTLED');    
 DECLARE @IsCOntringbranchwise INT = 0;    
    
SELECT @IsCOntringbranchwise = ISNULL(def_value, 0)    
FROM TBL_APP_CONFIG_VAR    
WHERE var_name = 'LGT_IS_CONTROLING_BRANCHWISE_LAR';    
    
DECLARE @ParentBranch INT;    
    
SELECT @ParentBranch = ISNULL(rep_branch2branch, row_id)    
FROM tbl_branch    
WHERE row_id = @sLoginBranchRowId;    
    
    
IF OBJECT_ID('tempdb..#BranchHierarchy') IS NOT NULL    
    DROP TABLE #BranchHierarchy;    
    
CREATE TABLE #BranchHierarchy (row_id INT);    
    
    
--     
IF (@IsCOntringbranchwise = 1)    
BEGIN    
    ;WITH BranchHierarchy AS    
    (    
        SELECT row_id          FROM tbl_branch    
        WHERE row_id = @ParentBranch    
    
        UNION ALL    
    
        SELECT b.row_id    
        FROM tbl_branch b    
        INNER JOIN BranchHierarchy bh     
            ON b.rep_branch2branch = bh.row_id    
    )    
    INSERT INTO #BranchHierarchy    
    SELECT row_id FROM BranchHierarchy;    
END    
ELSE    
BEGIN    
       
    INSERT INTO #BranchHierarchy (row_id)    
    VALUES (@sLoginBranchRowId);    
END    
    
    SELECT DISTINCT TOP (@nTopRows)    
        chs.row_id AS Code,    
        chs.challen_id AS Text,    
        ISNULL(apl.name, '') AS ChallenStatus,    
        chs.total_amount AS TotalAmount,    
           
		isnull(bc.cust_name,'') as Customer,
    
           
  (    
    SELECT TOP 1 lh.lr_id    
    FROM TBL_CHALLEN_DETAILS_SALES cds    
    INNER JOIN tbl_lr_head lh     
        ON cds.chal_for2challr_head = lh.row_id    
    WHERE cds.chal_for2chal_head = chs.row_id    
) AS LRNumbers,    
    
    
  
 (    
    SELECT TOP 1 lh.row_id    
    FROM TBL_CHALLEN_DETAILS_SALES cds    
    INNER JOIN tbl_lr_head lh     
        ON cds.chal_for2challr_head = lh.row_id    
    WHERE cds.chal_for2chal_head = chs.row_id    
) AS LRNumbersRowId    
    
    FROM TBL_CHALLEN_HEAD_SALES chs    
    LEFT JOIN TBL_APP_LIST_ELM apl ON apl.row_id = chs.chal_status    
   inner JOIN tbl_challen_details_sales chd ON chd.chal_for2chal_head = chs.row_id   
    inner JOIN tbl_lr_head lr ON lr.row_id = chd.chal_for2challr_head    
    inner JOIN tbl_bus_cust bc ON bc.row_id = lr.lr_billingparty2bc_cust
 WHERE    
    (    
        (chs.chal_sale_sub_type = 'CS' AND chs.receiptmode2AppElm = @credittype)    
        OR     
        (chs.chal_sale_sub_type = 'CR')    
    )    
    AND chs.chal_createdby2branch    IN (SELECT row_id FROM #BranchHierarchy)      
    AND (chs.chal_sale_sub_type = 'CS' OR chs.chal_sale_sub_type = 'CR')    
    AND chs.assigne2contact IS NULL  
    and (isnull(chs.chal_note,'') <> 'cancelled' )

 and isnull(chs.chal_status,0) <>@Chalstatus    
 and  chs.total_amount >0 
 and ((isnull(chd.BookingAmount,0) <> isnull(chd.RecievedAmount,0) and chs.chal_sale_sub_type = 'CS') or ( isnull(chs.Total_Received_Amount,0) <> isnull(chs.total_amount,0) and  chs.chal_sale_sub_type = 'CR') )
ORDER BY chs.challen_id;    
    
    
    GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;    
    
Normal_Exit:    
END TRY    
BEGIN CATCH    
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();    
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;    
END CATCH; 
go

