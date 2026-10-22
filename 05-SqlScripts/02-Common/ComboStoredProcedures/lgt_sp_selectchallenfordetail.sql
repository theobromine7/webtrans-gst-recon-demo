--select * from TBL_CONTACT
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_selectchallenfordetail') and type = 'P')
begin
   drop procedure lgt_sp_selectchallenfordetail;
end

go     
-- lgt_sp_selectAssignToPerson 200,'','','',''
--CREATE procedure [dbo].[lgt_sp_selectchallenfordetail](                                                            
-- @nTopRows int,                                                            
-- @sUserSearchText varchar(30),                                                            
-- @sUmbrellaSearchText varchar(30)='',                                                            
-- @sExcludeRowIds varchar(2000)='',                                                            
-- @sLoginBranchRowId varchar(15)                                                   
-- ,@sLoginUserRowId varchar(15)                                                   
-- -- ,     @sCustRowId varchar(15)                                                        
                                                             
--)                                                             
--as                                                            
--begin try                                    
--	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                              
--               declare @credittype int;
--			   	select @credittype=dbo.rwf_fn_getAppListElmRowId( 'BILL_RECEIPT_TYPES','CREDIT')   

--   SELECT DISTINCT TOP (@nTopRows)  
--       chs.row_id AS Code,  
--      chs.challen_id  AS Text  
--	  ,isnull(apl.name,'') as ChallenStatus
--	  ,chs.total_amount as TotalAmount
--	 ,isnull((select cust_name from TBL_BUS_CUST bc where bc.row_id=chs.chal_for2bus_cust),'')as Customer
--	  --,chs.chal_for2bus_cust as Customer
--FROM TBL_CHALLEN_HEAD_SALES chs
--left join TBL_APP_LIST_ELM apl on apl.row_id=chs.chal_status
--where 
--chs.receiptmode2AppElm=@credittype
--and chs.chal_createdby2branch=@sLoginBranchRowId
--and (chs.chal_sale_sub_type='CS' or chal_sale_sub_type='CR')
--and chs.assigne2contact is null
--and chs.chal_createdby2branch=@sLoginBranchRowId;
      
--goto Normal_Exit;                                
                                
--Custom_Error_Exit:                                
-- raiserror (@sCustomErrMsg, 0, 0) with nowait;                                
                                
--Normal_Exit:                                
                                
--end try                                    
--begin catch                                     
-- select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
-- raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                
--end catch;

CREATE PROCEDURE [dbo].[lgt_sp_selectchallenfordetail]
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


-- Create temp table
IF OBJECT_ID('tempdb..#BranchHierarchy') IS NOT NULL
    DROP TABLE #BranchHierarchy;

CREATE TABLE #BranchHierarchy (row_id INT);


-- 
IF (@IsCOntringbranchwise = 1)
BEGIN
    ;WITH BranchHierarchy AS
    (
        SELECT row_id
        FROM tbl_branch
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
    -- Only login branch
    INSERT INTO #BranchHierarchy (row_id)
    VALUES (@sLoginBranchRowId);
END

    SELECT DISTINCT TOP (@nTopRows)
        chs.row_id AS Code,
        chs.challen_id AS Text,
        ISNULL(apl.name, '') AS ChallenStatus,
        chs.total_amount AS TotalAmount,
        ISNULL(
            (SELECT cust_name 
             FROM TBL_BUS_CUST bc 
             WHERE bc.row_id = chs.chal_for2bus_cust), 
            ''
        ) AS Customer,

       
		(
    SELECT TOP 1 lh.lr_id
    FROM TBL_CHALLEN_DETAILS_SALES cds
    INNER JOIN tbl_lr_head lh 
        ON cds.chal_for2challr_head = lh.row_id
    WHERE cds.chal_for2chal_head = chs.row_id
) AS LRNumbers,


		  --STUFF((
    --        SELECT ', ' + lh.row_id
    --        FROM TBL_CHALLEN_DETAILS_SALES cds
    --        INNER JOIN tbl_lr_head lh ON cds.chal_for2challr_head = lh.row_id
    --        WHERE cds.chal_for2chal_head = chs.row_id
    --        FOR XML PATH(''), TYPE
    --    ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS LRNumbersRowId
	(
    SELECT TOP 1 lh.row_id
    FROM TBL_CHALLEN_DETAILS_SALES cds
    INNER JOIN tbl_lr_head lh 
        ON cds.chal_for2challr_head = lh.row_id
    WHERE cds.chal_for2chal_head = chs.row_id
) AS LRNumbersRowId

    FROM TBL_CHALLEN_HEAD_SALES chs
    LEFT JOIN TBL_APP_LIST_ELM apl ON apl.row_id = chs.chal_status
    --WHERE 
    --    chs.receiptmode2AppElm = @credittype
    --    AND chs.chal_createdby2branch = @sLoginBranchRowId
    --    AND (chs.chal_sale_sub_type = 'CS' OR chs.chal_sale_sub_type = 'CR')
    --    AND chs.assigne2contact IS NULL
    --ORDER BY chs.challen_id ;
	WHERE
    (
        (chs.chal_sale_sub_type = 'CS' AND chs.receiptmode2AppElm = @credittype)
        OR 
        (chs.chal_sale_sub_type = 'CR')
    )
    AND chs.chal_createdby2branch    IN (SELECT row_id FROM #BranchHierarchy)  
    AND (chs.chal_sale_sub_type = 'CS' OR chs.chal_sale_sub_type = 'CR')
    AND chs.assigne2contact IS NULL
	and chs.chal_status <>@Chalstatus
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
GO

