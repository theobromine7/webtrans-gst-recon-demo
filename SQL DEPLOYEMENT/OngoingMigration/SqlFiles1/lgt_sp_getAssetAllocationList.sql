if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAssetAllocationList') and type = 'P')
begin
 drop procedure lgt_sp_getAssetAllocationList;
end
go

--   lgt_sp_getAssetAllocationList  ''

create PROCEDURE lgt_sp_getAssetAllocationList (
  @sUmbrellaSearchText varchar(30)
   , @fromDate datetime = null,
   @toDate datetime = null
)
AS
BEGIN
  SELECT Distinct TOP 1000 

    ih.row_id,
	isnull(ih.issue_no,'') AS IssueNumber,
	isnull(ih.issue_dt,'') AS IssueDate,
	--isnull(isuebrch.branch_name,'') AS IssueBranch,
--	isnull(isueCont.fname,'') AS IssueContact,
	--isnull(isueCretBrnch.branch_name,'') AS IssueCreatedBranch,
	isnull(itmstr.ITEM_NAME,'') AS Item,

	isnull(issuedet.qty,'') AS Quantity,
--	isnull(vehmstr.rto_no,'') AS Vehicle,
	isnull(elm.elm_ref,'') AS assigneeType,
	 isnull(
	  CASE
          
            WHEN EXISTS (SELECT 1 FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ih.assignee)
                THEN (SELECT brn.branch_name FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ih.assignee)
  
            WHEN EXISTS (SELECT 1 FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ih.assignee)
                THEN (SELECT vm.rto_no FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ih.assignee)
            ELSE NULL
        END,
		'') AS assignee,
	isnull(issuedet.serialNo,'') AS SerialNo,
	isnull(usr.login_id,'') as CreatedBy


  FROM TBL_ISSUE_HEAD ih
  left JOIN TBL_ISSUE_DETAIL issuedet with (nolock) ON issuedet.issue_det2issue_head = ih.row_id
  left JOIN TBL_ITEM_PURCHASE itmstr with (nolock) ON itmstr.row_id = issuedet.issue_det2item_master
  left join TBL_APP_LIST_ELM elm with (nolock) on elm.row_id = ih.assigneeType
  left join TBL_USER usr with (nolock) on usr.row_id = ih.CreatedBy

 -- left JOIN TBL_VEHICLE_MASTER vehmstr with (nolock) ON vehmstr.row_id = issuedet.issue_det2issue_vehiclemaster
--  left JOIN TBL_BRANCH isuebrch with (nolock) ON isuebrch.row_id = ih.issue_2branch
--  left JOIN TBL_CONTACT isueCont with (nolock) ON isueCont.row_id = ih.issue_2contact
 -- left JOIN TBL_BRANCH isueCretBrnch with (nolock) ON isueCretBrnch.row_id = ih.issue_created2branch

  WHERE 
  ih.issue_no LIKE '%' + @sUmbrellaSearchText + '%'
   AND (@fromDate IS NULL OR CAST(ih.issue_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(ih.issue_dt AS DATE) <= CAST(@toDate AS DATE))  
  
  ORDER BY ih.row_id DESC;
END;




















