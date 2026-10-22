IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_POD_Master') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_POD_Master;
END;
GO 
--  lgt_sp_POD_Master  'list','BG25000013','PENDING','','',268438457,268436468
--  lgt_sp_POD_Master  'LIST','','RESOLVED','','',268438457,268436468
CREATE PROCEDURE lgt_sp_POD_Master  
	 @opr VARCHAR (50),
	 @Doc VARCHAR (50) = NULL,
	 @TAB VARCHAR (50),
	 @Frm VARCHAR(10) = NULL,
	 @To VARCHAR(10) = NULL,
	 @LoginUser int ,
	 @Loginbr int,
	 @sUmbrellaSearchText VARCHAR(60) = NULL
AS
BEGIN
 
 if (@opr = 'list')
 begin
	SELECT 
	isnull(lrh.lr_id, '') as [CN ID],
	isnull(Corcust.cust_name, '') AS [Consignor],
	isnull(Concust.cust_name, '') AS [Consignee],
	--isnull(dpt.name, '') as Department, 
	isnull(lrh.creation_dt, '') AS [CN Date],
	isnull(larh.UnloadingComplete, '') AS [Delivery Date],
	isnull(lrh.pod_upload_date, '') AS [PodDate],
	CASE WHEN lrh.is_pod_created = 1 THEN 'TRUE' ELSE 'FALSE' END AS [Is POD Uploaded]
	
	FROM TBL_LR_HEAD lrh WITH (NOLOCK)
	LEFT JOIN TBL_BUS_CUST Concust WITH (NOLOCK) ON Concust.row_id = lrh.lr_con2bc_cust
	LEFT JOIN TBL_BUS_CUST Corcust WITH (NOLOCK) ON Corcust.row_id = lrh.lr_cor2bc_cust
	
	-- One delivery date per LR
	LEFT JOIN (
	    SELECT 
	        gds.lr_dispatched2lr_head,
	        MAX(larh2.UnloadingComplete) AS UnloadingComplete
	    FROM TBL_GDM_DETAILS gds
	    INNER JOIN TBL_LAR_DETAILS lard  ON lard.lar_details2gdm_head = gds.row_id
	    INNER JOIN TBL_LAR_HEAD larh2    ON larh2.row_id = lard.lar_details2lar_head
	    GROUP BY gds.lr_dispatched2lr_head
	) larh ON larh.lr_dispatched2lr_head = lrh.row_id


	WHERE ((@TAB = 'PENDING' and (is_pod_created = 0 or  is_pod_created is null)) OR (@TAB = 'RESOLVED' and (is_pod_created = 1))) 
	  --AND (
			--	@Frm IS NULL OR @To IS NULL
			--	OR (CAST(lrh.creation_dt AS DATE) 
			--		BETWEEN CAST(@Frm AS DATE) AND CAST(@To AS DATE))
		 --     )
		  AND
        (
            -- If search is given  IGNORE date filter
            (
                NULLIF(REPLACE(@sUmbrellaSearchText, '%', ''), '') IS NOT NULL
               
            )
            OR
            (
                @Frm IS NOT NULL AND @To IS NOT NULL
                AND CAST(lrh.creation_dt AS DATE) 
                    BETWEEN @Frm AND @To
            )
        )

    -- AND(lrh.lr_id LIKE '%' + @sUmbrellaSearchText + '%')    
	   AND (
            @sUmbrellaSearchText IS NULL 
            OR @sUmbrellaSearchText = '' 
            OR lrh.lr_id LIKE '%' + @sUmbrellaSearchText + '%'
        )
	and lrh.lr_ops_status2app_elm = 268435477
	and lrh.lr_to2branch =  @Loginbr
	--and lrh.lr_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @LoginUser)  
	--and (lrh.location2location is null or  lrh.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @LoginUser ))
 end
ELSE IF (@opr = 'POD_UPLOAD')
 BEGIN
    SET NOCOUNT ON;

    DECLARE @LRRowId INT, @IsEntryCreated BIT = 0;

    -- Resolve the LR to its row_id
    SELECT @LRRowId = row_id FROM TBL_LR_HEAD WHERE lr_id = @Doc;

    IF @LRRowId IS NULL
    BEGIN
        RAISERROR('Invalid LR Number.',16,1);
        RETURN;
    END

    -- Does a POD entry already exist for this LR?
    IF EXISTS (SELECT 1 FROM TBL_POD_DETAILS WHERE pod_lr2lr_head = @LRRowId)
    BEGIN
        SET @IsEntryCreated = 1;

        -- Entry already exists — just refresh the upload flags, don't touch structure
        UPDATE TBL_POD_DETAILS
           SET is_pod_upload = 1
         WHERE pod_lr2lr_head = @LRRowId;

        UPDATE TBL_LR_HEAD
           SET is_pod_created = 1, is_pod_upload = 1, pod_upload_date = GETDATE()
         WHERE row_id = @LRRowId;
    END

    -- IsEntryCreated = 1 -> an entry already existed, caller does nothing further
    -- IsEntryCreated = 0 -> no entry yet, caller decides whether to auto-create
    SELECT @IsEntryCreated AS IsEntryCreated, @LRRowId AS LRRowId,
           'POD upload check completed.' AS StatusMsg;
 END              
 else  if(@opr= 'DELETE')                            
 begin                            
	update lrh set lrh.is_pod_created= 0, pod_upload_date = '' from tbl_lr_head lrh where lr_id = @Doc                        
	select 'Record updated' message                     
 end  
END
GO

 