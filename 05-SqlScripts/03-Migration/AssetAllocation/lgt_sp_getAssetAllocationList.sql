if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAssetAllocationList') and type = 'P')
begin
 drop procedure lgt_sp_getAssetAllocationList;
end
go

--   lgt_sp_getAssetAllocationList  ''

CREATE PROCEDURE lgt_sp_getAssetAllocationList (
    @sUmbrellaSearchText varchar(30),
    @fromDate datetime = null,
    @toDate datetime = null
)
AS
BEGIN

    SELECT TOP 1000
        ih.row_id,
        ISNULL(ih.issue_no,'') AS IssueNumber,
        ISNULL(CONVERT(varchar, ih.issue_dt, 120),'') AS IssueDate,
        -- ✅ Comma-separated item names
        ISNULL(STRING_AGG(itmstr.ITEM_NAME, ', '), '') AS Item,
        -- Quantity sum
        --ISNULL(SUM(issuedet.qty), 0) AS Quantity,
        -- Created By
        ISNULL(usr.login_id,'') AS CreatedBy,
		 --ih.assigneeType AS IssueDetToAppList_Code,
   (SELECT applst.[name] FROM TBL_APP_LIST_ELM applst WITH (NOLOCK) WHERE applst.row_id = ih.assigneeType ) AS [Assignee Type],
   --ih.assignee AS AssignTo_Code,
        COALESCE(brnch.branch_name, vmst.rto_no) AS [AssignTo]

    FROM TBL_ISSUE_HEAD ih

    LEFT JOIN TBL_ISSUE_DETAIL issuedet ON issuedet.issue_det2issue_head = ih.row_id
    --LEFT JOIN TBL_ITEM_PURCHASE itmstr ON itmstr.row_id = issuedet.issue_det2item_master
	LEFT JOIN TBL_INVENTORY inv
    ON inv.row_id = issuedet.issue_det2item_master

LEFT JOIN TBL_ITEM_PURCHASE itmstr
    ON itmstr.row_id = inv.stock_det2item_master
    LEFT JOIN TBL_USER usr ON usr.row_id = ih.CreatedBy
	LEFT JOIN TBL_BRANCH brnch ON brnch.row_id = ih.assignee
    LEFT JOIN TBL_VEHICLE_MASTER vmst WITH (NOLOCK) ON vmst.row_id = ih.assignee

    --LEFT JOIN TBL_APP_LIST_ELM applst
    --    ON applst.row_id = ih.assigneeType

    --LEFT JOIN TBL_BRANCH brnch
    --    ON ih.assigneeType = 1
    --   AND brnch.row_id = ih.assignee

    --LEFT JOIN TBL_VEHICLE_MASTER vm
    --    ON ih.assigneeType = 2
    --   AND vm.row_id = ih.assignee

    WHERE
        ih.issue_no LIKE '%' + @sUmbrellaSearchText + '%'
        AND (@fromDate IS NULL OR CAST(ih.issue_dt AS DATE) >= CAST(@fromDate AS DATE))
        AND (@toDate IS NULL OR CAST(ih.issue_dt AS DATE) <= CAST(@toDate AS DATE))

    GROUP BY
         ih.row_id,
    ih.issue_no,
    ih.issue_dt,
    usr.login_id,
    ih.assigneeType,
    ih.assignee,
    brnch.branch_name,
    vmst.rto_no
    ORDER BY ih.row_id DESC;

END;










