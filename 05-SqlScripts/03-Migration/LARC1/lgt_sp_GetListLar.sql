  
  IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_GetListLar') AND type = 'P')
  BEGIN
      DROP PROCEDURE lgt_sp_GetListLar;
  END
  GO
  --lgt_sp_GetListLar '','OPEN_LIST','','',268436597
  --lgt_sp_GetListLar '','CLOSE_LIST','','',268436597
  --  lgt_sp_GetListLar '','CLOSE_LIST','','',268436597
 
  CREATE PROCEDURE lgt_sp_GetListLar 
  (
      @sUmbrellaSearchText VARCHAR(50) = '%',
      @sCallType VARCHAR(50),
	   @FromDate date,  -- New parameter for start date
    @ToDate date  ,    -- New parameter for end date
	@sLoginUserRowId int
  )
  AS
  BEGIN
  IF (@FromDate = '' OR @ToDate = '')
BEGIN
SET @FromDate = ISNULL(NULLIF(@FromDate, ''), '2022-01-01');
    SET @ToDate = ISNULL(NULLIF(@ToDate, ''), GETDATE());
END
      IF (@sCallType = 'OPEN_LIST')
      BEGIN
          SELECT TOP 1000 
              'OPEN_LIST' AS CALL_TYPE,
              larh.row_id AS RowId,
			  lhsh.row_id AS LhsRowId,
              larh.lar_numer, 
              ale_status.name AS LarStatus,
              larh.createdDate,    
              ISNULL((select cust_name from TBL_BUS_CUST where row_id =  lhsh.lhs_veh_vendor2bus_cust), '') AS Transporter,
              ISNULL(Vehi_mst.rto_no, '') AS VehicleNumber,
              city.city_name AS UnloadingCity,
              crusr.login_id AS CreatedUser,    

				 ISNULL((
    SELECT STUFF((
        SELECT ', ' + lr.lr_id
        FROM TBL_LHS_DET ld
        JOIN TBL_LR_HEAD lr ON lr.row_id = ld.row_id2lr_head 
        WHERE lhsh.row_id = ld.lhs_det2lhs_head AND ld.empty_run = 0
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
), '') AS LrNumber
,
	 

         ISNULL(lhsh.lhs_no, '') AS LhsNumber ,
			  lhsh.row_id as LhsRowId
          FROM tbl_lar_head larh 
          LEFT JOIN (
              SELECT
                  lar_details2lar_head,
                  MIN(row_id) AS min_row_id,
                  MIN(lar_details2lR_head) AS min_lar_details2lR_head
              FROM TBL_LAR_DETAILS
              GROUP BY lar_details2lar_head
          ) lard_min ON larh.row_id = lard_min.lar_details2lar_head
          LEFT JOIN tbl_lr_head lrh WITH (NOLOCK) ON lrh.row_id = lard_min.min_lar_details2lR_head
          LEFT JOIN TBL_APP_LIST_ELM ale_status WITH (NOLOCK) ON ale_status.row_id = larh.lar_status2app_elm
          LEFT JOIN TBL_lhs_head lhsh WITH (NOLOCK) ON lhsh.row_id = larh.lar_lhs2lhs_head
          LEFT JOIN tbl_city city WITH (NOLOCK) ON city.row_id = larh.lar_city2city  
          LEFT JOIN tbl_user crusr WITH (NOLOCK) ON crusr.row_id = larh.createdBy 
          LEFT JOIN TBL_vehicle_master Vehi_mst WITH (NOLOCK) ON Vehi_mst.row_id = lhsh.veh_no2vehicle_master 
          WHERE 
              larh.lar_status2app_elm <> 268435505
              AND (
                  lrh.lr_id LIKE '%' + @sUmbrellaSearchText + '%' OR
                  lhsh.lhs_no LIKE '%' + @sUmbrellaSearchText + '%' OR
                  larh.lar_numer LIKE '%' + @sUmbrellaSearchText + '%'
              )
			  AND (
            (@FromDate IS NULL OR @ToDate IS NULL)  -- If either is NULL, return all records
            OR 
			--(larh.createdDate BETWEEN @FromDate AND DATEADD(DAY, 1, @ToDate)) -- Include records within range
			 (larh.createdDate >= @FromDate AND larh.createdDate < DATEADD(DAY, 1, @ToDate))
        )
		 and  larh.lar_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @sLoginUserRowId)  
  -- and larh.lar_created2branch in (select usr_branch2branch from tbl_user_branch where branch2user = @sLoginUserRowId)  
      and  lrh.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @sLoginUserRowId )  

          ORDER BY larh.row_id DESC;
      END 
      ELSE IF (@sCallType = 'CLOSE_LIST')
      BEGIN
          SELECT TOP 1000 
              'CLOSE_LIST' AS CALL_TYPE,
              larh.row_id AS RowId,
              larh.row_id AS RowId,
              larh.lar_numer, 
			   lhsh.row_id as LhsRowId,
              ale_status.name AS LarStatus,
              larh.createdDate,    
             ISNULL((select cust_name from TBL_BUS_CUST where row_id =  lhsh.lhs_veh_vendor2bus_cust), '') AS Transporter,
              ISNULL(Vehi_mst.rto_no, '') AS VehicleNumber,
              city.city_name AS UnloadingCity,
              crusr.login_id AS CreatedUser,    
            
 			   ISNULL((
          SELECT STUFF((
          SELECT ', ' + lr.lr_id
          FROM TBL_LHS_DET ld
          JOIN TBL_LR_HEAD lr ON lr.row_id = ld.row_id2lr_head 
          WHERE lhsh.row_id = ld.lhs_det2lhs_head AND ld.empty_run = 0
          FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
           ), '') AS LrNumber,

              ISNULL(lhsh.lhs_no, '') AS LhsNumber 
          FROM tbl_lar_head larh 
          LEFT JOIN (
              SELECT
                  lar_details2lar_head,
                  MIN(row_id) AS min_row_id,
                  MIN(lar_details2lR_head) AS min_lar_details2lR_head
              FROM TBL_LAR_DETAILS
              GROUP BY lar_details2lar_head
          ) lard_min ON larh.row_id = lard_min.lar_details2lar_head
          LEFT JOIN tbl_lr_head lrh ON lrh.row_id = lard_min.min_lar_details2lR_head
          LEFT JOIN TBL_APP_LIST_ELM ale_status WITH (NOLOCK) ON ale_status.row_id = larh.lar_status2app_elm
          LEFT JOIN TBL_lhs_head lhsh WITH (NOLOCK) ON lhsh.row_id = larh.lar_lhs2lhs_head
          LEFT JOIN tbl_city city WITH (NOLOCK) ON city.row_id = larh.lar_city2city  
          LEFT JOIN tbl_user crusr WITH (NOLOCK) ON crusr.row_id = larh.createdBy 
          LEFT JOIN TBL_vehicle_master Vehi_mst WITH (NOLOCK) ON Vehi_mst.row_id = lhsh.veh_no2vehicle_master 
          WHERE 
              larh.lar_status2app_elm = 268435505
              AND (
                  lrh.lr_id LIKE '%' + @sUmbrellaSearchText + '%' OR
                  lhsh.lhs_no LIKE '%' + @sUmbrellaSearchText + '%' OR
                  larh.lar_numer LIKE '%' + @sUmbrellaSearchText + '%'
              )
			    AND (
            (@FromDate IS NULL OR @ToDate IS NULL)  -- If either is NULL, return all records
            OR (larh.createdDate BETWEEN @FromDate AND DATEADD(DAY, 1, @ToDate)) -- Include records within range
        )
			 and  larh.lar_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @sLoginUserRowId)  
  -- and larh.lar_created2branch in (select usr_branch2branch from tbl_user_branch where branch2user = @sLoginUserRowId)  
     and  lrh.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @sLoginUserRowId )  
          ORDER BY larh.row_id DESC;
      END     
  END;
  