      
      
-- select * from tbl_gdm_head where       
--rpt_pendinggdmForlhs_grid '268436333',0,'805309020'              ----268436333, 805309020    
if exists(select 1 from sys.objects where lower(name) = '[rpt_pendinggdmForlhs_grid]' and type = 'P')
begin
   drop procedure [rpt_pendinggdmForlhs_grid]
end

go
CREATE PROCEDURE [dbo].[rpt_pendinggdmForlhs_grid]         
 @sFromBranches VARCHAR(MAX),          
 @sUseAllData   VARCHAR(1) = '0'  ,        
 @veh_row_id varchar(max)          
 AS         
         
 BEGIN                                      
                    
 SET NOCOUNT ON;                              
 DECLARE @Branch VARCHAR(MAX)                              
 SET @Branch= @sFromBranches                          
 DECLARE @vehrow VARCHAR(MAX)                              
 SET @vehrow= @veh_row_id                          
 DECLARE @Date DATETIME                            
 SET @Date = '2014-04-01T00:00:00'                                
 declare @startproc datetime                        
 declare @endproc datetime                        
 declare @time integer                        
 declare @todaydate datetime                        
 set @todaydate = GETDATE()                        
 declare @Sp_Name Varchar(60)                        
 SET @Sp_Name = 'GDM Pending For LHS "usp_pendinggdmlhs"'                        
                    
 select @startproc = getdate()                        
         
 CREATE TABLE #branch (  branch_row_id INT PRIMARY KEY  );        
 INSERT INTO #branch SELECT CAST([val] AS INT) FROM dbo.fn_String_To_Table(@Branch, ',', 1);        
        
 CREATE TABLE #Veh (   veh_row_id INT PRIMARY KEY );        
 INSERT INTO #Veh  SELECT CAST([val] AS INT) FROM dbo.fn_String_To_Table(@vehrow, ',', 1);        
        
        
CREATE TABLE #pendinggdmForlhs_rowid          
    (          
  GDM_row_id INT PRIMARY KEY  ,gdm_create2branch int        
  ,gdm_from_br2branch int,gdm_to_br2branch int,        
  gdm_create2user int,gdm_vehicle2vehicle int,gdm_vehicletype2vehicle_type int,        
  gdm_veh2bus_cust int,gdm_vm_type2app_elm int,loader2contact int,        
  gdm_veh_own2app_elm int);          
          
--INSERT INTO #pendinggdmForlhs_rowid          
--  select a.row_id,gdm_create2branch          
--  ,gdm_from_br2branch  ,gdm_to_br2branch  ,        
--  gdm_create2user  ,gdm_vehicle2vehicle  ,gdm_vehicletype2vehicle_type  ,        
--  gdm_veh2bus_cust  ,gdm_vm_type2app_elm  ,loader2contact  ,        
--  gdm_veh_own2app_elm        
--  from tbl_gdm_head a with (nolock)         
--  inner JOIN  #branch AS C with (nolock)  ON A.gdm_from_br2branch = C.branch_row_id        
--  inner join #Veh v on v.veh_row_id =  a.gdm_vehicle2vehicle        
--  --inner join #Veh v on v.veh_row_id =  a.gdm_vehicletype2vehicle_type        
--  WHERE   Convert(date,A.create_date) >=@Date                          
--      and  not exists                     
--  (select DT.lhs_gdm2gdm_head from TBL_LHS_DET DT with (nolock)        
--   where a.row_id= dt.lhs_gdm2gdm_head        
--  )    
INSERT INTO #pendinggdmForlhs_rowid          
select     
    a.row_id,    
    gdm_create2branch,    
    gdm_from_br2branch,    
    gdm_to_br2branch,    
    gdm_create2user,    
    gdm_vehicle2vehicle,    
    gdm_vehicletype2vehicle_type,    
    gdm_veh2bus_cust,    
    gdm_vm_type2app_elm,    
    loader2contact,    
    gdm_veh_own2app_elm        
    
from tbl_gdm_head a with (nolock)         
    
/* OLD LOGIC COMMENTED */    
/*    
inner JOIN  #branch AS C with (nolock)      
     ON A.gdm_from_br2branch = C.branch_row_id        
    
inner join #Veh v     
     on v.veh_row_id =  a.gdm_vehicle2vehicle        
*/    
    
WHERE       
    Convert(date,A.create_date) >= @Date                          
    
    and not exists                     
    (    
        select DT.lhs_gdm2gdm_head     
        from TBL_LHS_DET DT with (nolock)        
        where a.row_id = dt.lhs_gdm2gdm_head        
    )    
    
    /* OPTIONAL BRANCH FILTER */    
    and    
    (    
        ISNULL(@sFromBranches,'') = '' 
		OR @sFromBranches = '-1'
        OR EXISTS    
        (    
            SELECT 1    
            FROM #branch C    
            WHERE C.branch_row_id = A.gdm_from_br2branch    
        )    
    )    
    
    /* OPTIONAL VEHICLE FILTER */    
    and    
    (    
        ISNULL(@veh_row_id,'') = '' 
		OR @veh_row_id = '-1'
        OR EXISTS    
        (    
            SELECT 1    
            FROM #Veh V    
     WHERE V.veh_row_id = A.gdm_vehicle2vehicle    
        )    
    )    
          
   create table  #pendinggdmForlhs(row_id int        
  ,  gdm_id nvarchar(30),  EntryBranch  nvarchar(250)        
  ,  BookingBranch nvarchar(250),          
  DestinationBranch nvarchar(250), gdm_weight float,                                       
  note nvarchar(250),  entry_date nvarchar(20),  remarks nvarchar(250),        
  reporting_date nvarchar(20),  create_date datetime,                                       
  EntryUser nvarchar(250), branch_name nvarchar(200),        
  VMType nvarchar(50),   vendor nvarchar(200),                                       
  veh_no nvarchar(100),  veh_type nvarchar(50),         
  loaderName nvarchar(200),  vehicle_Owned nvarchar(50))        
         
 insert into #pendinggdmForlhs        
 (row_id, gdm_id,gdm_weight,note,entry_date,remarks,reporting_date,create_date)        
 select row_id, gdm_id,gdm_weight,note,entry_date,remarks,reporting_date,create_date         
 from tbl_Gdm_head a inner join #pendinggdmForlhs_rowid p         
 on p.GDM_row_id = a.row_id        
        
        
 update pendgdm         
  set EntryBranch = b.branch_name,        
 BookingBranch =c.branch_name,        
 DestinationBranch = d.branch_name        
 from #pendinggdmForlhs  pendgdm        
 inner join   #pendinggdmForlhs_rowid a on a.GDM_row_id = pendgdm.row_id        
 inner join  dbo.TBL_BRANCH AS B with (nolock) ON A.gdm_create2branch = B.row_id         
 inner join  dbo.TBL_BRANCH AS C with (nolock)  ON A.gdm_from_br2branch = C.row_id         
 inner join  dbo.TBL_BRANCH AS D with (nolock) ON A.gdm_to_br2branch = D.row_id                                      
        
update pendgdm         
  set EntryUser = dbo.TBL_CONTACT.fname,        
 branch_name =EntryBranch,        
 VMType = VM.name,        
 vendor=dbo.TBL_BUS_CUST.cust_name,        
 veh_no=dbo.TBL_VEHICLE_MASTER.rto_no,        
 veh_type=dbo.TBL_VEHICLE_TYPE.type_id,         
 loaderName= TBL_CONTACT_1.fname,        
 vehicle_Owned=dbo.TBL_APP_LIST_ELM.name        
 from #pendinggdmForlhs  pendgdm        
  inner join   #pendinggdmForlhs_rowid a on a.GDM_row_id = pendgdm.row_id        
  LEFT OUTER JOIN   dbo.TBL_CONTACT   ON A.gdm_create2user = dbo.TBL_CONTACT.row_id        
  INNER JOIN  dbo.TBL_VEHICLE_TYPE with (nolock)ON A.gdm_vehicletype2vehicle_type = dbo.TBL_VEHICLE_TYPE.row_id LEFT OUTER JOIN                                      
  dbo.TBL_VEHICLE_MASTER  with (nolock)ON A.gdm_vehicle2vehicle = dbo.TBL_VEHICLE_MASTER.row_id                                      
  LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM AS VM  With(nolock) ON A.gdm_vm_type2app_elm = VM.row_id         
  INNER JOIN  dbo.TBL_BUS_CUST ON A.gdm_veh2bus_cust = dbo.TBL_BUS_CUST.row_id         
  LEFT OUTER JOIN dbo.TBL_CONTACT AS TBL_CONTACT_1  with (nolock)ON A.loader2contact = TBL_CONTACT_1.row_id         
LEFT OUTER JOIN                                      
 dbo.TBL_APP_LIST_ELM with (nolock) ON  A.gdm_veh_own2app_elm = dbo.TBL_APP_LIST_ELM.row_id        
        
        
 select  gdm_id  ,  EntryBranch ,  BookingBranch  ,          
  DestinationBranch  , gdm_weight  ,                                       
  isnull(note ,'') as note,  entry_date  ,  isnull(remarks,'') as remarks ,        
  reporting_date  ,  create_date  ,                                       
  EntryUser  , branch_name  ,        
  VMType ,   vendor  ,                                       
  veh_no  ,  veh_type  ,         
  loaderName  ,  vehicle_Owned         
  from #pendinggdmForlhs        
--SELECT                                 
-- A.row_id, A.gdm_id, B.branch_name AS EntryBranch, C.branch_name AS BookingBranch,         
-- D.branch_name AS DestinationBranch, A.gdm_weight,                                       
-- A.note, A.entry_date, A.remarks, A.reporting_date, A.create_date,                                       
-- dbo.TBL_CONTACT.fname AS EntryUser, dbo.TBL_BRANCH.branch_name, VM.name AS VMType, dbo.TBL_BUS_CUST.cust_name AS vendor,                                       
-- dbo.TBL_VEHICLE_MASTER.rto_no AS veh_no, dbo.TBL_VEHICLE_TYPE.type_id AS veh_type, TBL_CONTACT_1.fname AS loaderName,                        
-- dbo.TBL_APP_LIST_ELM.name AS vehicle_Owned                                      
--FROM                                     
                             
-- dbo.TBL_GDM_HEAD AS A with (nolock) LEFT OUTER JOIN                                      
-- dbo.TBL_CONTACT with (nolock) ON A.gdm_create2user = dbo.TBL_CONTACT.row_id INNER JOIN                                      
-- dbo.TBL_BRANCH  with (nolock) ON A.gdm_create2branch = dbo.TBL_BRANCH.row_id INNER JOIN                                      
-- dbo.TBL_BUS_CUST ON A.gdm_veh2bus_cust = dbo.TBL_BUS_CUST.row_id INNER JOIN                                      
-- dbo.TBL_VEHICLE_TYPE with (nolock)ON A.gdm_vehicletype2vehicle_type = dbo.TBL_VEHICLE_TYPE.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_VEHICLE_MASTER  with (nolock)ON A.gdm_vehicle2vehicle = dbo.TBL_VEHICLE_MASTER.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_APP_LIST_ELM with (nolock) ON  A.gdm_veh_own2app_elm = dbo.TBL_APP_LIST_ELM.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_CONTACT AS TBL_CONTACT_1  with (nolock)ON A.loader2contact = TBL_CONTACT_1.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_BRANCH AS B with (nolock) ON A.gdm_create2branch = B.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_BRANCH AS C with (nolock)  ON A.gdm_from_br2branch = C.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_BRANCH AS D with (nolock) ON A.gdm_to_br2branch = D.row_id LEFT OUTER JOIN                                      
-- dbo.TBL_APP_LIST_ELM AS VM  With(nolock) ON A.gdm_vm_type2app_elm = VM.row_id                                    
                             
            
 select @endproc = getdate()                         
                            
 SET NOCOUNT OFF;                          
 END                         
                    
 select @time = DATEDIFF(second, @startproc, @endproc)                        
 Insert into storeprocedure_time values(@Sp_Name,@startproc,@endproc,@todaydate,@time) 