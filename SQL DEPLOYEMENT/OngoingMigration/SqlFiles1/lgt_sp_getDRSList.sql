if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDRSList') and type = 'P')
begin
   drop procedure lgt_sp_getDRSList;
end

go
-- lgt_sp_getDRSList 268436480, '%',0
CREATE proc [dbo].[lgt_sp_getDRSList]        
( @nLoginBranch int,              
 @sUmbrellaSearchText varchar(30),              
 @lIsShowOpenDRSList bit)        
as        
begin        
        declare @nSettlled int =0;
		select @nSettlled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS',  'SETTLED' )

select top 200 TH.row_id as RowId,TH.temposheet_no as TemposheetNumber, 
format(TH.createdatetime, 'dd/MM/yyyy')  as CreateDate,
VM.rto_no as RTONO, isnull(TBC.cust_name,'Not Available')   as Supervisor  

,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills
,isnull(gd.branch_name,'') as GodownName
from TBL_TEMPOSHEET_HEAD TH with(nolock)        
inner join tbl_vehicle_master VM with(nolock) on th.ts_vehicle2vehicle=VM.row_id        
left outer join TBL_BUS_CUST TBC with(nolock) on TH.vendor2bus_Cust=TBC.row_id   
left join tbl_branch gd with(nolock) on gd.row_id=TH.tempo2godown
where TH.ts_from2branch=@nLoginBranch        AND isnull(Savethrangularpage,0)=1  
and  1 = case              
   when @sUmbrellaSearchText ='%' then 1              
   when TH.temposheet_no like @sUmbrellaSearchText or VM.rto_no like @sUmbrellaSearchText then 1              
   else 0              
  end     
and 1 = case when @lIsShowOpenDRSList = 1 and th.ts_status2app_elm <> @nSettlled then 1
					when @lIsShowOpenDRSList = 0 and th.ts_status2app_elm = @nSettlled then 1
					else 0 end
   order by th.row_id  desc;         
end    
  
go


if exists(select 1 from sys.objects where lower(name) = lower('vw_temposheet_head') and type = 'V')
begin
   drop VIEW vw_temposheet_head;
end

go

      

	   
CREATE view [dbo].[vw_temposheet_head]          
 as           
SELECT              
 A.row_id, A.temposheet_no AS 'Temposheet_no', A.tdate AS 'Tdate', A.ttime AS 'Ttime', A.drivername AS 'Drivername',           
 B.rto_no AS 'Ts_vehicle_vehicle_RTO_NO',               
  C.login_id AS 'Ts_create_user_LOGIN_ID', A.ts_vehicle2vehicle, A.ts_create2user, A.ts_from2branch,br.branch2bus_acc               
FROM         dbo.TBL_TEMPOSHEET_HEAD AS A with (nolock)  LEFT OUTER JOIN              
                      dbo.TBL_VEHICLE_MASTER AS B with (nolock) ON A.ts_vehicle2vehicle = B.row_id LEFT OUTER JOIN              
                      dbo.TBL_USER AS C with (nolock) ON A.ts_create2user = C.row_id  left outer join          
                      dbo.TBL_BRANCH as br with (nolock) on A.ts_from2branch=br.row_id left outer join          
                      dbo.TBL_BUS_ACC as bc with (nolock)  on br.branch2bus_acc =bc.row_id  
       where a.tdate >='04/01/2023' AND isnull(Savethrangularpage,0)=0
	    
go

if exists(select 1 from sys.objects where lower(name) = lower('inline_srchvw_temposheet_head') and type = 'V')
begin
   drop view inline_srchvw_temposheet_head;
end

go 
CREATE view [dbo].[inline_srchvw_temposheet_head] AS             
             
SELECT                
 A.row_id, A.temposheet_no AS 'Temposheet_no', A.tdate AS 'Tdate', A.ttime AS 'Ttime', A.drivername AS 'Drivername',             
 B.rto_no AS 'Ts_vehicle_vehicle_RTO_NO',                 
  C.login_id AS 'Ts_create_user_LOGIN_ID', A.ts_vehicle2vehicle, A.ts_create2user, A.ts_from2branch,br.branch2bus_acc    
  ,          
ROW_NUMBER() OVER (ORDER BY a.row_id) AS row_index    
FROM         dbo.TBL_TEMPOSHEET_HEAD AS A with (nolock)  LEFT OUTER JOIN                
                      dbo.TBL_VEHICLE_MASTER AS B with (nolock) ON A.ts_vehicle2vehicle = B.row_id LEFT OUTER JOIN                
                      dbo.TBL_USER AS C with (nolock) ON A.ts_create2user = C.row_id  left outer join            
                      dbo.TBL_BRANCH as br with (nolock) on A.ts_from2branch=br.row_id left outer join            
                      dbo.TBL_BUS_ACC as bc with (nolock)  on br.branch2bus_acc =bc.row_id    
       where a.tdate >='04/01/2023' and isnull(a.savethrangularpage,0)=0

go
