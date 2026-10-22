if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getFirstmileList') and type = 'P')
begin
   drop procedure lgt_sp_getFirstmileList;
end

go
-- lgt_sp_getFirstmileList '','',268436333,'', '%',1

CREATE proc [dbo].[lgt_sp_getFirstmileList]        
(
           
  
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),              
    @lIsShowOpenFirstmileList bit)  
as        
begin        
        declare @nSettlled int =0;
		select @nSettlled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS',  'SETTLED' )
		print @nSettlled  

select top 200 FH.row_id as RowId,FH.firstmile_no as FirstmileNumber, 
format(FH.createdatetime, 'dd/MM/yyyy')  as CreateDate,
VM.rto_no as RTONO, isnull(TBC.cust_name,'Not Available')   as Supervisor  
,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills

from TBL_FIRSTMILE_HEAD FH with(nolock) 

inner join tbl_vehicle_master VM with(nolock) on FH.fm_vehicle2vehicle=VM.row_id        
left outer join TBL_BUS_CUST TBC with(nolock) on FH.vendor2bus_Cust=TBC.row_id  
left outer join TBL_FIRSTMILE_DET FD with(nolock) on FD.fm_det2fm_head = FH.row_id
left outer join TBL_LR_HEAD LH with(nolock) on LH.row_id = FD.fm_det2lr_head

where FH.fm_from2branch=@nLoginBranch       -- AND isnull(Savethrangularpage,0)=1  
		
			AND LH.lr_created_at2branch =@nLoginBranch
        AND  FH.createdatetime >= CAST(@FromDate AS DATE)
AND  FH.createdatetime <  DATEADD(DAY, 1, CAST(@ToDate AS DATE))
and  1 = case              
   when @sUmbrellaSearchText ='%' then 1              
   when FH.firstmile_no like @sUmbrellaSearchText or VM.rto_no like @sUmbrellaSearchText then 1              
   else 0              
  end     
and 1 = case when @lIsShowOpenFirstmileList = 1 and FH.is_final=0 then 1
--fm_status2app_elm <> @nSettlled then 1
					when @lIsShowOpenFirstmileList = 0 and FH.is_final=1 then 1
--FH.fm_status2app_elm = @nSettlled then 1
					else 0 end
   order by FH.row_id  desc;         
end   
-- AND  TI.create_user = @nLoginUser

  
go  
	   

IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('vw_fisrtmile_head') 
      AND type = 'V'
)
BEGIN
    DROP VIEW vw_fisrtmile_head;
END
GO


CREATE VIEW [dbo].[vw_fisrtmile_head] AS
SELECT 
    A.row_id,
    A.firstmile_no AS Firstmile_no,
    A.fmdate AS fmdate,
    A.fmtime AS fmtime,
    A.drivername AS Drivername,
    B.rto_no AS fm_vehicle_vehicle_RTO_NO,
    C.login_id AS fm_create_user_LOGIN_ID,
    A.fm_vehicle2vehicle,
    A.fm_create2user,
    A.fm_from2branch,
    BR.branch2bus_acc
FROM dbo.TBL_FIRSTMILE_HEAD A WITH (NOLOCK)
LEFT JOIN dbo.TBL_VEHICLE_MASTER B WITH (NOLOCK) 
    ON A.fm_vehicle2vehicle = B.row_id
LEFT JOIN dbo.TBL_USER C WITH (NOLOCK) 
    ON A.fm_create2user = C.row_id
LEFT JOIN dbo.TBL_BRANCH BR WITH (NOLOCK) 
    ON A.fm_from2branch = BR.row_id
LEFT JOIN dbo.TBL_BUS_ACC BC WITH (NOLOCK) 
    ON BR.branch2bus_acc = BC.row_id
WHERE 
    ISNULL(A.savethrangularpage, 0) = 0;
GO


--if exists(select 1 from sys.objects where lower(name) = lower('inline_srchvw_fisrtmile_head') and type = 'V')
--begin
--   drop view inline_srchvw_fisrtmile_head;
--end

--go 
--CREATE view [dbo].[inline_srchvw_fisrtmile_head] AS             
             
--SELECT                
-- A.row_id, A.firstmile_no AS 'Firstmile_no', A.tdate AS 'Tdate', A.ttime AS 'Ttime', A.drivername AS 'Drivername',             
-- B.rto_no AS 'Ts_vehicle_vehicle_RTO_NO',                 
--  C.login_id AS 'Ts_create_user_LOGIN_ID', A.ts_vehicle2vehicle, A.ts_create2user, A.ts_from2branch,br.branch2bus_acc    
--  ,          
--ROW_NUMBER() OVER (ORDER BY a.row_id) AS row_index    
--FROM         dbo.TBL_FIRSTMILE_HEAD AS A with (nolock)  LEFT OUTER JOIN                
--                      dbo.TBL_VEHICLE_MASTER AS B with (nolock) ON A.ts_vehicle2vehicle = B.row_id LEFT OUTER JOIN                
--                      dbo.TBL_USER AS C with (nolock) ON A.ts_create2user = C.row_id  left outer join            
--                      dbo.TBL_BRANCH as br with (nolock) on A.ts_from2branch=br.row_id left outer join            
--                      dbo.TBL_BUS_ACC as bc with (nolock)  on br.branch2bus_acc =bc.row_id    
--       where a.tdate >='04/01/2023' and isnull(a.savethrangularpage,0)=0

--go


IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('inline_srchvw_fisrtmile_head') 
      AND type = 'V'
)
BEGIN
    DROP VIEW inline_srchvw_fisrtmile_head;
END
GO


CREATE VIEW [dbo].[inline_srchvw_fisrtmile_head] AS
SELECT 
    A.row_id,
    A.firstmile_no AS Firstmile_no,
    A.fmdate AS fmdate,
    A.fmtime AS fmtime,
    A.drivername AS Drivername,
    B.rto_no AS fm_vehicle_vehicle_RTO_NO,
    C.login_id AS fm_create_user_LOGIN_ID,
    A.fm_vehicle2vehicle,
    A.fm_create2user,
    A.fm_from2branch,
    BR.branch2bus_acc,
    ROW_NUMBER() OVER (ORDER BY A.row_id DESC) AS row_index
FROM dbo.TBL_FIRSTMILE_HEAD A WITH (NOLOCK)
LEFT JOIN dbo.TBL_VEHICLE_MASTER B WITH (NOLOCK) 
    ON A.fm_vehicle2vehicle = B.row_id
LEFT JOIN dbo.TBL_USER C WITH (NOLOCK) 
    ON A.fm_create2user = C.row_id
LEFT JOIN dbo.TBL_BRANCH BR WITH (NOLOCK) 
    ON A.fm_from2branch = BR.row_id
LEFT JOIN dbo.TBL_BUS_ACC BC WITH (NOLOCK) 
    ON BR.branch2bus_acc = BC.row_id
WHERE 
    ISNULL(A.savethrangularpage, 0) = 0;
GO

