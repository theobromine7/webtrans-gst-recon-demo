if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSettlementList') and type = 'P')
begin
   drop procedure lgt_sp_GetSettlementList;
end

go
  -- lgt_sp_GetSettlementList '268437109','%',0    
CREATE procedure [dbo].[lgt_sp_GetSettlementList]        
 @nLoginBranch int,        
 @sUmbrellaSearchText varchar(30),        
 @lIsShowOpenSetList bit         
as        
begin     

DECLARE @IsCOntringbranchwise INT = 0;

SELECT @IsCOntringbranchwise = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'LGT_IS_CONTROLING_BRANCHWISE_LAR';

DECLARE @ParentBranch INT;

SELECT @ParentBranch = ISNULL(rep_branch2branch, row_id)
FROM tbl_branch
WHERE row_id = @nLoginBranch;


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
    VALUES (@nLoginBranch);
END
 select top 200        
  a.row_id as RowId, a.settlement_no as SettlementNo, format(a.create_dt, 'dd/MM/yyyy') as CreateDate,
        isnull(gd.branch_name ,'') as GodownName,
        isnull(gddrs.branch_name ,'') as DrsGodownName,
 case       
 when settlement_by=1 then 'Temposheet'      
 when settlement_by=2 then 'GC Wise'      
 when settlement_by=3 then 'Party Wise'      
 else ''      
 end as SettlementBy      
 ,( case when  isnull(isFinal,0)=0 then 'No' else 'Yes' end) as isfinal   
 ,b.temposheet_no as drsno   
 
 from tbl_Settlement_Head a       
       left join TBL_TEMPOSHEET_HEAD b on a.set_for2ts_head=b.row_id
       left join tbl_branch  gd on a.set2godown=gd.row_id
       left join tbl_branch  gddrs on b.tempo2godown=gddrs.row_id
 where      a.SaveThrAngularPage =1 and
 --a.set_createdby2branch=@nLoginBranch    
 a.set_createdby2branch  IN (SELECT row_id FROM #BranchHierarchy)
 and 1 = case        
			when @sUmbrellaSearchText ='%' then 1        
			when a.settlement_no like @sUmbrellaSearchText then 1        
			when b.temposheet_no like @sUmbrellaSearchText then 1        
         
			else 0        
			end   
  and 1= (case 
               WHEN @lIsShowOpenSetList = 1 AND ISNULL(isFinal, 0) = 0 THEN 1
        WHEN @lIsShowOpenSetList = 0 AND ISNULL(isFinal, 0) = 1 THEN 1 
        ELSE 0 

		  end)
 order by a.row_id desc;        
end;        
go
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
