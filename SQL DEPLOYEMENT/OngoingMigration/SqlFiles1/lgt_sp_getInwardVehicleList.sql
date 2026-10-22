IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getInwardVehicleList') 
    AND type = 'P'
)
--lgt_sp_getInwardVehicleList 268436430,0,'%18BWD0002663%',1
BEGIN
    DROP PROCEDURE lgt_sp_getInwardVehicleList;
END
GO

CREATE PROC [dbo].[lgt_sp_getInwardVehicleList]  
(
    --@nLoginBranch INT,
    --@sUmbrellaSearchText VARCHAR(30)
	   @nLoginBranch INT = 0,
    @nLoginUser INT = 0,
    @sUmbrellaSearchText VARCHAR(30),
    @lIsShowOpenReceiptList BIT
	 , @fromDate datetime = null,
 @toDate datetime = null
)
AS
BEGIN
IF @fromDate = '' OR @fromDate IS NULL
        SET @fromDate = NULL; -- keep it open-ended unless you want default from date

    IF @toDate = '' OR @toDate IS NULL
        SET @toDate = CAST(GETDATE() AS DATE); -- default to current date
    SELECT 
        LHS.row_id AS LhsRowId,
        LHS.lhs_no AS LhsNo,
        GDM.gdm_id AS GDMNo,
        isnull((SELECT rto_no FROM TBL_VEHICLE_MASTER WHERE row_id = GDM.gdm_vehicle2vehicle),'') AS VehicleNo,
        LHS.create_dt AS CreateDate
    FROM 
        TBL_LHS_HEAD LHS WITH (NOLOCK)
		INNER join  TBL_LHS_det ld on ld.lhs_det2lhs_head=LHS.row_id
		--select * from TBL_LHS_det
        INNER JOIN TBL_GDM_HEAD GDM ON ld.lhs_gdm2gdm_head = GDM.row_id
    WHERE 
     LHS.lhs_final_br2branch = @nLoginBranch AND
         NOT EXISTS (
            SELECT 1 
            FROM TBL_LAR_HEAD LAR 
            WHERE LAR.lar_lhs2lhs_head = LHS.row_id
        )
        AND (
            @sUmbrellaSearchText = '%'
            OR LHS.lhs_no LIKE @sUmbrellaSearchText
            OR GDM.gdm_id LIKE @sUmbrellaSearchText
        )
		 AND (@fromDate IS NULL OR CAST(LHS.create_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(LHS.create_dt AS DATE) <= CAST(@toDate AS DATE))    
    ORDER BY LHS.create_dt DESC;

	--result2
	select top 1000 TH.row_id as RowId,TH.lar_numer as LARNo,TH.create_dt as CreateDate,        
isnull(UNL.fname+' '+UNL.lname,'Not Available')   as Unloader, GH.gdm_id as GDMNo,        
isnull(TBC.cust_name,'Not Available')   as Supervisor ,
isnull((select Lhs_no from TBL_LHS_HEAD where row_id = th.lar_lhs2lhs_head),'') LhsNo,
isnull((select rto_no from TBL_VEHICLE_MASTER where row_id = gh.gdm_vehicle2vehicle),'') VehicleNo
from TBL_LAR_HEAD TH with(nolock)   

inner join TBL_GDM_HEAD GH on GH.row_id=TH.lar_gdm2gdm        
   left outer join TBL_CONTACT UNL with(nolock) on TH.lar_unloader2contact=UNL.row_id           
left outer join TBL_BUS_CUST TBC with(nolock) on TH.lar_unloader2bus_cust=TBC.row_id    
left join tbl_lhs_head lhsh on lhsh.row_id=th.lar_lhs2lhs_head
where  
--isnull(savethrangularpage,0) =1  and 
TH.lar_created2branch=@nLoginBranch            
--and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when TH.lar_numer like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end            
--  and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when lhsh.lhs_no like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end     
--   and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when GH.gdm_id like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end    
AND (
    @sUmbrellaSearchText = '%'
    OR TH.lar_numer LIKE @sUmbrellaSearchText
    OR lhsh.lhs_no LIKE @sUmbrellaSearchText
    OR GH.gdm_id LIKE @sUmbrellaSearchText
)
AND NOT EXISTS (
        SELECT 1 
        FROM TBL_LAR_DETAILS TD
        WHERE TD.lar_details2lar_head = TH.row_id
          AND ISNULL(TD.isdeliverd, 0) = 1
    )
AND (@fromDate IS NULL OR CAST(TH.create_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(TH.create_dt AS DATE) <= CAST(@toDate AS DATE))    
   order by TH.create_dt desc;               
 

 --result3
	select top 1000 TH.row_id as RowId,TH.lar_numer as LARNo,TH.create_dt as CreateDate,        
isnull(UNL.fname+' '+UNL.lname,'Not Available')   as Unloader, GH.gdm_id as GDMNo,        
isnull(TBC.cust_name,'Not Available')   as Supervisor ,
isnull((select Lhs_no from TBL_LHS_HEAD where row_id = th.lar_lhs2lhs_head),'') LhsNo,
isnull((select rto_no from TBL_VEHICLE_MASTER where row_id = gh.gdm_vehicle2vehicle),'') VehicleNo
from TBL_LAR_HEAD TH with(nolock)   

inner join TBL_GDM_HEAD GH on GH.row_id=TH.lar_gdm2gdm        
   left outer join TBL_CONTACT UNL with(nolock) on TH.lar_unloader2contact=UNL.row_id           
left outer join TBL_BUS_CUST TBC with(nolock) on TH.lar_unloader2bus_cust=TBC.row_id    
left join tbl_lhs_head lhsh on lhsh.row_id=th.lar_lhs2lhs_head
where  
--isnull(savethrangularpage,0) =1  and 
TH.lar_created2branch=@nLoginBranch            
--and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when TH.lar_numer like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end            
--  and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when lhsh.lhs_no like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end     
--   and  1 = case                    
--   when @sUmbrellaSearchText ='%' then 1                    
--   when GH.gdm_id like @sUmbrellaSearchText then 1                    
--   else 0                    
--  end    
AND (
    @sUmbrellaSearchText = '%'
    OR TH.lar_numer LIKE @sUmbrellaSearchText
    OR lhsh.lhs_no LIKE @sUmbrellaSearchText
    OR GH.gdm_id LIKE @sUmbrellaSearchText
)
AND NOT EXISTS (
        SELECT 1 
        FROM TBL_LAR_DETAILS TD
        WHERE TD.lar_details2lar_head = TH.row_id
          AND ISNULL(TD.isdeliverd, 0) = 0
    )
AND (@fromDate IS NULL OR CAST(TH.create_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(TH.create_dt AS DATE) <= CAST(@toDate AS DATE))    
   order by TH.create_dt desc;               
 
  
END
GO
