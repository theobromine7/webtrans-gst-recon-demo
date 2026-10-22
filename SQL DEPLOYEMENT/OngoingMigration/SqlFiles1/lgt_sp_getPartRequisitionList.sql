if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getPartRequisitionList') and type = 'P') 
begin
 drop procedure lgt_sp_getPartRequisitionList;
end
go
--lgt_sp_getPartRequisitionList '268435552'
CREATE PROCEDURE lgt_sp_getPartRequisitionList
(
    @nLoginUser INT = NULL,
    @sUmbrellaSearchText NVARCHAR(100) = NULL,  
    @dCreatedDate DATETIME2(7) = NULL, 
	@dToDate DATETIME2(7) = NULL,
    @nBranchRowId INT = NULL ,
	@TabChoice NVARCHAR(50) = NULL  
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @Close INT = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','CLOSE');
	 DECLARE @ApprovedStatusId INT=dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','APPROVED');
    SELECT Distinct
        H.row_id,
        H.req_no AS RequisitionNo,
		FORMAT(H.create_date, 'dd/MM/yyyy') AS CreateDate,
		ISNULL(B.name, '') AS  Status,
        H.vehicle2vehicle,
        ISNULL(V.rto_no, '') AS VehicleNo,
		ISNULL((SELECT TOP 1 job_no FROM TBL_JOBCARD_HEAD WHERE row_id =H.jobcard2head),'-') AS JobCardNo ,
       ISNULL( PH.po_number, '') AS PoNumber,
		ISNULL(A.name, '') AS POStatus

    FROM 
        tbl_requisition_head H
        LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
       	LEFT JOIN TBL_APP_LIST_ELM B  ON B.row_id = H.req_status2app_list_elm
		 LEFT JOIN TBL_PURCHASE_ORDER_HEAD  PH ON PH.req_no = H.req_no
		 LEFT JOIN TBL_APP_LIST_ELM A  ON A.row_id =PH.po_status2app_list_elm
		--LEFT JOIN TBL_JOBCARD_HEAD j ON j.row_id = H.jobcard2head
    WHERE 
        (@sUmbrellaSearchText IS NULL 
         OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
         OR H.req_no LIKE '%' + @sUmbrellaSearchText + '%'
       )
	   AND (
        (@TabChoice IS NULL OR @TabChoice = 'Closed' 
            and  (H.req_status2app_list_elm IN ( @Close,@ApprovedStatusId ))
        )
        OR 
        (@TabChoice IS NULL OR @TabChoice = 'Open' 
           and  (H.req_status2app_list_elm   NOT IN (@Close,@ApprovedStatusId))
        )
	   )
        AND (@nBranchRowId IS NULL OR H.req2created_branch = @nBranchRowId)
       -- AND (@dCreatedDate IS NULL OR CAST(H.create_date AS DATE) = CAST(@dCreatedDate AS DATE))
		AND ( ISNULL(NULLIF(@dCreatedDate, ''), '') = '' OR H.create_date >= CAST(@dCreatedDate AS DATE))
        AND (ISNULL(NULLIF(@dToDate, ''), '') = '' OR H.create_date < DATEADD(DAY, 1, CAST(@dToDate AS DATE)))
    GROUP BY 
        H.row_id, H.req_no, H.create_date, H.vehicle2vehicle, V.rto_no,
        PH.po_number, A.name,B.name,H.jobcard2head
    ORDER BY 
        H.row_id DESC;
END;
GO