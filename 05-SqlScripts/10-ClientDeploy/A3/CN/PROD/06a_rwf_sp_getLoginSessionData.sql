/* [A3-PROD] rwf_sp_getLoginSessionData - mobile login session SP, scripted from A3 UAT 2026-11-26.
   Package gap fix: this SP existed on UAT but was not in the original package; the mobile login needs it.
   Run after 05, before/with 06. Idempotent. sqlcmd -I. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getLoginSessionData') is not null drop procedure dbo.[rwf_sp_getLoginSessionData];
go
CREATE  PROCEDURE rwf_sp_getLoginSessionData   
(   
    @nEntityRowId Int 
)   
AS   
BEGIN TRY   
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT;   
   -- Exit early if user doesn't have role mapping   
    IF NOT EXISTS (   
        Select 1   
        FROM TBL_USER   
        WHERE row_id = @nEntityRowId   
    )   
    BEGIN   
        RETURN;   
    END   
    -- User Information with Role    
    Select TOP 1   
   ur.row_id As LoginUser_Code,   
  ur.login_id As LoginUser_Text,   
 
   '-1' As LoginDept_Code,   
  ' ' As LoginDept_Text,   
 
   '-1' As LoginBranch_Code,   
  ' ' As LoginBranch_Text,   
 
   '-1' As LoginAccount_Code,   
   ' 'As LoginAccount_Text,   
 
   ac.row_id As LoginUserAccessClass_Code,   
  ac.title As LoginUserAccessClass_Text,   
 
  '-1' As LoginGodown_Code,   
  '' As LoginGodown_Text,   
 
  '-1' As FinancialYearObj_Code,   
  ' ' As FinancialYearObj_Text,   
  ' ' As FinancialYear, 
 
 
  CAST(NEWID() As NVARCHAR(100)) As LegacySessionId 
  FROM TBL_USER ur  
  JOIN TBL_USER_ROLE_MAPPING urm WITH (NOLOCK) ON ur.row_id = urm.user_role_map2user 
  left join TBL_ACCESS_CLASS ac with (NOLOCK) ON  ac.row_id = urm.user_role_map2user_role 
  where ur.row_id = @nEntityRowId; 
 
	    -- Component Mapping (Grouped by NavManuHead) 
	WITH ComponentData AS ( 
    SELECT 
        cm.NavManuHead, 
        ISNULL( NavHead.name, 'No Parent') AS ParentComponentName, 
        cm.name AS ComponentName, 
        cm.Description AS ComponentDescription, 
		cm.position AS position, 
        ROW_NUMBER() OVER (PARTITION BY cm.name ORDER BY cm.row_id) AS RowNum 
     
    FROM TBL_COMPONENT_MASTER cm WITH (NOLOCK) 
 
    LEFT JOIN TBL_COMPONENT_MASTER NavHead WITH (NOLOCK) ON cm.NavManuHead = NavHead.row_id 
 
    WHERE EXISTS ( 
        SELECT 1 
        FROM TBL_COMPONENT_ROLE_MAPPING comprole WITH (NOLOCK) 
        JOIN TBL_USER_ROLE_MAPPING urm WITH (NOLOCK) 
             ON comprole.comp_rol_map2user_role = urm.user_role_map2user_role 
        WHERE cm.row_id = comprole.comp_rol_map2component_master 
        AND urm.user_role_map2user =@nEntityRowId 
    ) and cm.IsActive = 1 
      
) 
SELECT 
    NavManuHead, 
    ParentComponentName, 
     
    STUFF((SELECT ', ' + ComponentName 
           FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ComponentNames, 
 
    STUFF((SELECT ', ' + ComponentDescription 
           FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ComponentDescriptions, 
 
	STUFF((SELECT ', ' + ISNULL(CAST(position AS VARCHAR(20)), '0') 
		   FROM ComponentData cd 
           WHERE cd.NavManuHead = c.NavManuHead AND cd.RowNum = 1 
           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS position 
FROM ComponentData c 
WHERE RowNum = 1 
GROUP BY NavManuHead, ParentComponentName; 
  
 
	---------------------------------------------------------	 
 --bus account  
 SELECT  
        row_id AS Code,  
        name AS Text 
    FROM TBL_BUS_ACC; 
 
 
	    -- 2. Departments 
	Select  
		row_id As Code, 
		name As Text 
    from     TBL_BUS_DEPT order by [name]; 
 
 
    -- 3. Branches 
	SELECT  
	br.row_id As Code,      
        br.branch_name As Text   
	FROM TBL_BRANCH br 
	left join tbl_user_branch ub  on ub.usr_branch2branch = br.row_id  
	WHERE ub.branch2user = @nEntityRowId     AND br.branch_status2app_elm = 268435547   	And br.branch_type2app_elm in (268435524,268435525)     AND br.branch_type2app_elm <> 268435519 
	ORDER BY br.branch_name ASC; 
 --   Select    
 --       br.row_id As Code,    
 --       br.branch_name As Text   
 --   from TBL_BRANCH br   
	--join TBL_CNTCT_WRKNG_BRNCH w on w.wrk_branch2branch = br.row_id 
	--join [TBL_CONTACT] c on w.wrkng_cntact2contact = c.row_id 
	--where c.contact_user2user = @nEntityRowId 
 
	--order by branch_name 
  --  where br.rep_branch2branch = @nRepBranchId; 
 
 
 
    -- 4. Financial Years 
    SELECT  
        row_id AS Code,  
        CAST(year1 AS VARCHAR(4)) + '-' + CAST(year2 AS VARCHAR(4)) AS Text 
    FROM TBL_FIN_YEAR order by     year(year1) desc; 
 
	 
END TRY   
BEGIN CATCH   
    SELECT    
        @sErrMsg = ERROR_MESSAGE(),    
        @nErrServ = ERROR_SEVERITY(),    
        @nErrState = ERROR_STATE();   
           
    RAISERROR(@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;   
END CATCH;
