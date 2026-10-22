
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_Get_Customer_DashboardData_Cust') and type = 'P')
begin
   drop procedure lgt_sp_Get_Customer_DashboardData_Cust;
end

go
-- [lgt_sp_Get_Customer_DashboardData_Cust] 'LHS',0,0,'2026-01-10','2026-03-26','',''   
--[lgt_sp_Get_Customer_DashboardData_Cust] 'LHS',0,0,'','' 
--[lgt_sp_Get_Customer_DashboardData_Cust] 'LR',268678670,0,'2025-12-05','2026-12-19','','' 
-- [lgt_sp_Get_Customer_DashboardData_Cust] 'getlrstatutscount',0,0,'2026-01-29','2026-02-05','',268438885 
--[lgt_sp_Get_Customer_DashboardData_Cust] 'getlrstatutscount',0,0,'',268438885 
-- [lgt_sp_Get_Customer_DashboardData_Cust] 'GPS',268678613,0,'2025-05-05','2026-12-21','','' 
--[lgt_sp_Get_Customer_DashboardData_Cust] 'GPS',268678670,0,''
--   [lgt_sp_Get_Customer_DashboardData_Cust] 'LRGPS',268678670,2093936795,'2025-05-05','2026-12-21','',268438884  

Create procedure [dbo].lgt_sp_Get_Customer_DashboardData_Cust           
@opr varchar(50),            
@lhsrowid int,            
@lr_row_id int,            
@createdt date,            
@createdtto date,            
@refno varchar(100),
--@nLoginUserRowId varchar(50),
@sUmbrellaSearchText VARCHAR(max) = ''
as            
Begin   
-- set @refno = @refno+'%';  
if @opr='LHS'            
begin         
select distinct TOP 1000
lhs.row_id as row_id , concat(lhs.lhs_no,' = ',Oct.city_name +' -> '+ Dct.city_name) +' -> '+ isnull(lhs.remarks,'') as Title ,   
--vm.rto_no) +' || '+
concat(cast(lhs.create_dt as date),  '  ||  ',         
case when elm.name ='Dispatched' then '<span class=''badge badge-warning''>'   
 when elm.elm_ref ='DELIVERED' then '<span class=''label badge badge-success''>'   
else '<span class=''label badge badge-secondary''>' end  
,elm.name, '</span>') as lhsInfo , ISNULL(Vmelm.name, '') as [status] ,
--ISNULL(emp.name, '') AS Driver_name,
isnull(vm.rto_no, '') as VehicleNo
        
            
from TBL_VEHICLE_MASTER Vm with(nolock)              
--inner join TBL_VEHICLE_MASTER vm with(nolock) on vm.row_id=lhs.veh_no2vehicle_master   
--left join TBL_LHS_HEAD lhs with(nolock) on Vm.row_id2lhs_Head =lhs.row_id 
left join TBL_LHS_HEAD lhs 
    on Vm.row_id2lhs_Head = lhs.row_id
left join TBL_APP_LIST_ELM elm on elm.row_id = lhs.lhs_status2app_elm     
left join TBL_APP_LIST_ELM Vmelm on Vmelm.row_id = vm.veh_status2app_list_elm         
left join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head   
LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head
--LEFT JOIN tbl_employee_master emp WITH (NOLOCK) ON emp.row_id = lhs.driver2drivermaster
LEFT JOIN TBL_CITY Oct WITH (NOLOCK) ON Oct.row_id = lhs.from_city2city
LEFT JOIN TBL_CITY Dct WITH (NOLOCK) ON Dct.row_id = lhs.lhs_city2city

where 
--vm.veh_cond_status2app_elm = 268435547 and
--row_id2lhs_Head    is not null and
convert(date,lhs.create_dt)>=convert(date,@createdt)           
and convert(date,lhs.create_dt)<=convert(date,@createdtto)    
and
 (lhs.row_id IS NULL 
     OR lhs.lhs_status2app_elm not in (268435500)) and

 1 = case 
    when len(@refno) < 3 then 1  
    when (lrh.reference_no = @refno) then 1   
    when (vm.rto_no = @refno) then 1   
    else 0 
end  

and 1 = (
    case 
        when @sUmbrellaSearchText='' then 1 
        when @sUmbrellaSearchText='0' then 1  
        when @sUmbrellaSearchText<>'' 
             and (
                    exists( SELECT items 
                            FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = lhs.lhs_no )
                 OR exists( SELECT items 
                            FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = vm.rto_no )
                 OR exists( SELECT items 
                            FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = lrh.lr_id )
                ) 
        then 1  
        else 0 
    end
)

--where 
----convert(date,lhs.create_dt)>=convert(date,@createdt)           
----and convert(date,lhs.create_dt)<=convert(date,@createdtto)    
----and lrh.location2location=10  
----and
--vm.veh_cond_status2app_elm =268435547
--and lhs.lhs_status2app_elm  not in (268435500)
--and 1= case when len(@refno) < 3 then 1  
--   when ( lrh.reference_no = @refno) then 1   
--   when ( vm.rto_no = @refno) then 1   
--  else 0 end  
-- -- and  lhs.lhs_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
---- and  lhs.customerlocation2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
-- --and 1 = ( case when @sUmbrellaSearchText='' then 1 when @sUmbrellaSearchText='0' then 1  when @sUmbrellaSearchText<>'' and exists( SELECT items FROM  dbo.Split(@sUmbrellaSearchText, ',') where RTRIM(LTRIM(items))=lhs.lhs_no) then 1 else 0 end)             
--  and 1 = (
--    case 
--        when @sUmbrellaSearchText='' then 1 
--        when @sUmbrellaSearchText='0' then 1  
--        when @sUmbrellaSearchText<>'' 
--             and (  exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
--                            WHERE RTRIM(LTRIM(items)) = lhs.lhs_no )
--                 OR exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
--                            WHERE RTRIM(LTRIM(items)) = vm.rto_no )
--							  OR exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
--                            WHERE RTRIM(LTRIM(items)) = lrh.lr_id )  ) then 1  else 0 end)
      
order by lhs.row_id desc      
        
end             
else if @opr='LR'            
begin            
select distinct  lrh.row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,  
concat(lrh.lr_id,' || ',lrh.reference_no) as Title,            
concat(ISNULL(bccor.cust_name,''),'  ',' || ',ISNULL(bccon.cust_name,''),
--'  ',ISNULL(bccon.user_def_id,''),
' <br>'  
,case when elm.elm_ref ='DISPATCHED' then '<span class=''badge badge-warning''>'   
 when elm.elm_ref ='DELIVERED' then '<span class=''label badge badge-success''>'   
else '<span class=''label badge badge-secondary''>' end  
,elm.name, '</span> || '  
,case when  isnull(UnloadAtDest,'2023/01/01') >'' then FORMAT(UnloadAtDest, 'dd/MM/yyyy HH:mm') else '' end  
  
)  as LrInfo,            
lrh.lr_id as LrId            
from TBL_LHS_HEAD  lhs      with(nolock)      
inner join TBL_VEHICLE_MASTER vm with(nolock) on vm.row_id=lhs.veh_no2vehicle_master       
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head   
LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head

inner join tbl_bus_cust bccon with(nolock) on bccon.row_id=lrh.lr_con2bc_cust      
inner join tbl_bus_cust bccor with(nolock) on bccor.row_id=lrh.lr_cor2bc_cust            
inner join tbl_app_list_elm elm with(nolock) on elm.row_id=lrh.lr_ops_status2app_elm    
left join TBL_LAR_DETAILS a with(nolock) on       a.lar_details2lhs_details=lhsdet.row_id   
  
            
where lhs.row_id=@lhsrowid     
--and lrh.location2location=10  
 and 1= case when len(@refno) < 3 then 1  
   when ( lrh.reference_no = @refno) then 1   
   when ( vm.rto_no = @refno) then 1    
  else 0 end     
  and 1 = (
    case 
        when @sUmbrellaSearchText='' then 1 
        when @sUmbrellaSearchText='0' then 1  
        when @sUmbrellaSearchText<>'' 
             and (  exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = lrh.lr_id )
                 OR exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = lhs.lhs_no )
                 OR exists( SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',') 
                            WHERE RTRIM(LTRIM(items)) = vm.rto_no )  
                ) 
        then 1  
        else 0 
    end)

  --  and  lhs.lhs_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
   -- and  lhs.customerlocation2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
    
end            
else if @opr='LRGPS'            
begin          
 select top 1  0 row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
 bccor.latitude  lat, bccor.longitude  lng,            
--,isnull(lrh.gps_latitude,'16.685807') lat1,isnull(lrh.gps_longitude,'74.076063') lng1,            
--isnull(bccon.latitude,'19.487150') lat2,isnull(bccon.longitude,'82.534321' )lng2,            
 concat(lrh.lr_id,' || ',lhs.veh_no) as remark,  
   
'PICKUP' as location ,'' as [status]           
from TBL_LHS_HEAD lhs   with(nolock)          
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head      
LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head
inner join tbl_bus_cust bccor with(nolock) on bccor.row_id=lrh.lr_cor2bc_cust            
--inner join tbl_bus_cust bccon with(nolock) on bccon.row_id=lrh.lr_con2bc_cust            
            
where lrh.row_id=@lr_row_id   
--and lrh.location2location=10        
   and len(isnull(bccor.latitude,''))>3 and len(isnull(bccor.longitude,'') )>3        
union all            
        
           
select distinct  0 row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
--isnull(bccor.latitude,'25.222009') lat,isnull(bccor.longitude,'84.299187') lng            
isnull(lhs.gps_latitude,'') lat,isnull(lhs.gps_longitude,'') lng,            
--isnull(bccon.latitude,'19.487150') lat2,isnull(bccon.longitude,'82.534321' )lng2,            
-- lhs.veh_no  as remark,  
lhs.veh_no +' || '+ isnull(lhs.Last_Location,'') +' || '+ convert(varchar(20),isnull(lhs.Last_Location_Date,'') )   as remark,  
'VEHICLE' as location  ,'' as [status]       
from TBL_LHS_HEAD lhs   with(nolock)          
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head   
LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head
where lrh.row_id=@lr_row_id   
--and lrh.location2location=10         
       and len(isnull(lhs.gps_latitude,''))>3 and len(isnull(lhs.gps_longitude,'') )>3   
	 --   and  lrh.lr_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
 --and  lrh.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
          
union all            
          
select distinct  lrh.row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
--isnull(bccor.latitude,'25.222009') lat,isnull(bccor.longitude,'84.299187') lng        
--,isnull(lrh.gps_latitude,'16.685807') lat1,isnull(lrh.gps_longitude,'74.076063') lng1,            
isnull(bccon.latitude,'') lat,isnull(bccon.longitude,'' )lng,            
  lrh.lr_id + ' ' + bccon.cust_name +'  ['+isnull(lrh.reference_no,'')+']'  as remark  
   
,'DELIVERY' as location    
,e.name as [status]          
from TBL_LHS_HEAD lhs    with(nolock)         
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head   
LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head
inner join tbl_app_list_elm e with(nolock) on lrh.lr_ops_status2app_elm=e.row_id            
inner join tbl_bus_cust bccon with(nolock) on bccon.row_id=lrh.lr_con2bc_cust            
            
where  lrh.row_id=@lr_row_id 
--and lrh.location2location=10    
   and len(isnull(bccon.latitude,''))>3 and len(isnull(bccon.longitude,'') )>3            
end            
--else if @opr='getlrstatutscount'            
--begin            
----select 1            
--select  
-- (   ISNULL(SUM(InTransit), 0) 
--    ) AS intransit,           
--isnull(sum(deliverd),0) delivered, isnull(sum(deliverd),0) + isnull(sum(InTransit),0) as total,
--ISNULL(SUM(deliverd), 0) 
--      + ISNULL(SUM(InTransit), 0)                    as [AtLoading],

--    ISNULL(SUM(InTransit), 0)                        as [Running],

--    ISNULL(SUM(deliverd), 0)                         as [BorderClearance],

--    ISNULL(SUM(deliverd), 0) 
--      + ISNULL(SUM(InTransit), 0)                    as [AwaitingOffload],

--    ISNULL(SUM(InTransit), 0)                        as [UnderMaintenance],

--    ISNULL(SUM(deliverd), 0)                         as [Breakdown],

--    ISNULL(SUM(InTransit), 0)                        as [ReadyForLoading],

--    ISNULL(SUM(deliverd), 0) 
--      + ISNULL(SUM(InTransit), 0)                    as [TotalVehicles]
-- from (            
--select 
----a.row_id as row_id ,
--1 as Indents          
--,case when isnull(lr.row_id,0)>0 then 1 else 0 end as  booking            
--,case when lr.lr_ops_status2app_elm=268435473 then 1 else 0 end as  ReadyForDispatch            
----,case when b.lr_ops_status2app_elm=268435474 or b.lr_ops_status2app_elm=268435629 or b.lr_ops_status2app_elm=898435930 then 1 else 0 end as  InTransit            
--,case when lr.lr_ops_status2app_elm not in (268435477,268435478) then 1 else 0 end as  InTransit   --or b.lr_ops_status2app_elm=268435629 or b.lr_ops_status2app_elm=898435930 then 1 else 0 end as  InTransit            
            
--,case when lr.lr_ops_status2app_elm=268435477   then 1 else 0 end as  deliverd                            
----from tbl_indent_head a with(nolock)         
---- left join tbl_lr_head b  with(nolock) on a.row_id = b.indentid2Indent_Head 
-- FROM TBL_LHS_HEAD lhs WITH (NOLOCK)
--    INNER JOIN TBL_LHS_DET det WITH (NOLOCK) ON det.lhs_det2lhs_head = lhs.row_id
--   -- INNER JOIN tbl_lr_head lr WITH (NOLOCK) ON lr.row_id = det.row_id2lr_head
--   LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = det.lhs_gdm2gdm_head
--   LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
--   LEFT JOIN TBL_LR_HEAD lr WITH (NOLOCK) ON lr.row_id = gdmd.lr_dispatched2lr_head
-- --and  b.lr_ops_status2app_elm<>268435478  
----where convert(date,lhs.create_dt)>=convert(date,@createdt)           
----and convert(date,lhs.create_dt)<=convert(date,@createdtto)     
----and a.location2location=10 
---- and  lr.lr_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
---- and  lr.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
--)aa            

--end   
  ELSE IF @opr = 'getlrstatutscount'
BEGIN

    SELECT
  --      SUM(CASE WHEN a.elm_ref = 'AT_LOADING' THEN 1 ELSE 0 END) AS AtLoading,
  --      SUM(CASE WHEN a.elm_ref = 'RUNNING' THEN 1 ELSE 0 END) AS Running,
  --      --SUM(CASE WHEN a.elm_ref = 'BORDER_CLEARENCE' THEN 1 ELSE 0 END) AS BorderClearance,
  --      --SUM(CASE WHEN a.elm_ref = 'AWAITING_OFFLOAD' THEN 1 ELSE 0 END) AS AwaitingOffload,
  --      --SUM(CASE WHEN a.elm_ref = 'UNDER_MAINTENANCE' THEN 1 ELSE 0 END) AS UnderMaintenance,
  --      --SUM(CASE WHEN a.elm_ref = 'BREAKDOWN' THEN 1 ELSE 0 END) AS Breakdown,
		--SUM(CASE WHEN a.elm_ref = 'ReadyForLoading' THEN 1 ELSE 0 END) AS ReadyForLoading,
		--SUM(CASE WHEN a.elm_ref = 'VEH_IN_TRANSIT_DSBOARD' THEN 1 ELSE 0 END) AS InTransit,
  --      COUNT(vm.row_id) AS TotalVehicles
   ISNULL(SUM(CASE WHEN a.elm_ref = 'AT_LOADING' THEN 1 ELSE 0 END), 0) AS AtLoading,  
    ISNULL(SUM(CASE WHEN a.elm_ref = 'RUNNING' THEN 1 ELSE 0 END), 0) AS Running,  
    ISNULL(SUM(CASE WHEN a.elm_ref = 'ReadyForLoading' THEN 1 ELSE 0 END), 0) AS ReadyForLoading,  
    ISNULL(SUM(CASE WHEN a.elm_ref = 'VEH_IN_TRANSIT_DSBOARD' THEN 1 ELSE 0 END), 0) AS InTransit,  
    ISNULL(COUNT(vm.row_id), 0) AS TotalVehicles

    FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)
	LEFT JOIN TBL_LHS_HEAD lhs WITH (NOLOCK)
        ON vm.row_id2lhs_head = lhs.row_id
    LEFT JOIN TBL_APP_LIST_ELM a 
        ON a.row_id = vm.veh_status2app_list_elm
		  WHERE
        (
            @createdt IS NULL 
            OR CONVERT(date,lhs.create_dt) >= CONVERT(date,@createdt)
        )
    AND (
            @createdtto IS NULL 
            OR CONVERT(date,lhs.create_dt) <= CONVERT(date,@createdtto)
        )

END

else if @opr='getlrstatutsList'            
begin            
--select 1            
     if(@refno='Partial Returned')  
  begin  
 select  v.rto_no as [Vehicle]   
, b.reference_no  as Shipment         
, b.lr_id  as 'Lr Id'     
,bc.cust_name as Consignee   
,partno 'Part No'  
,item_desc 'Part Description'  
,item_qty 'Qty'  
--,ReturnQty 'Ret Qty'  
--, ReturnRemark 'Return Remark'  
from tbl_lr_head b with(nolock)  join tbl_bus_cust bc with(nolock) on bc.row_id=b.lr_con2bc_cust    
 inner join tbl_lr_details lrd with(nolock) on b.row_id = lrd.lr_details2lr_head  
 inner join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle  
   
where 
--convert(date,b.expected_collection_date)>=convert(date,@createdt)           
--and convert(date,b.expected_collection_date)<=convert(date,@createdtto)     and 
b.lr_ops_status2app_elm =999539074 
  --and isnull(ReturnQty,0) > 0  
 -- and b.location2location=10  
  order by 1,2,3  
   
  end  
 else if(@refno='Full Returned')  
  begin  
 select distinct v.rto_no as [Vehicle]   
, b.reference_no  as Shipment         
, b.lr_id  as 'Lr Id'     
,bc.cust_name as Consignee   
--,partno 'Part No'  
--,item_desc 'Part Description'  
--,item_qty 'Qty'  
--,ReturnQty 'Ret Qty'  
-- , ReturnRemark 'Return Remark'  
from tbl_lr_head b with(nolock)  join tbl_bus_cust bc with(nolock) on bc.row_id=b.lr_con2bc_cust    
 inner join tbl_lr_details lrd with(nolock) on b.row_id = lrd.lr_details2lr_head  
 inner join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle  
   
where
--convert(date,b.expected_collection_date)>=convert(date,@createdt)           
--and convert(date,b.expected_collection_date)<=convert(date,@createdtto) and            
    b.lr_ops_status2app_elm =268435663    
 -- and b.location2location=10  
  order by 1,2,3  
   
  end  
  else  
  begin       
select  v.rto_no as 'Vehicle No'   
, a.reference_no  as Shipment         
, b.lr_id  as 'Lr Id'    
,bc.cust_name as Consignee              
            
from tbl_indent_head a with(nolock)   
  join tbl_bus_cust bc with(nolock) on bc.row_id=a.lr_con2bc_cust        
 left join tbl_lr_head b with(nolock) on a.row_id = b.indentid2Indent_Head   and  b.lr_ops_status2app_elm<>268435478  
 left outer join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle  
where 
--convert(date,a.expected_collection_date)>=convert(date,@createdt)           
--and convert(date,a.expected_collection_date)<=convert(date,@createdtto)   
--and a.location2location=10  
  --and
  1= case when @refno='Total Orders' then 1   
  when @refno='Confirm Orders' and isnull(b.row_id,0)>0 then 1   
  when @refno='Ready To Dispatch' and b.lr_ops_status2app_elm in (268435473) then 1   
  when @refno='In-Transit' and b.lr_ops_status2app_elm in (268435474,268435629,898435930) then 1   
  when @refno='Delivery Planned' and b.lr_ops_status2app_elm in (268435476) then 1   
  when @refno='Delivered' and b.lr_ops_status2app_elm in (268435477,999539027) then 1   
  when @refno='Partial Returned' and b.lr_ops_status2app_elm in (999539074) then 1   
  when @refno='Full Returned' and b.lr_ops_status2app_elm in (268435663) then 1   
  else 0 end      
  order by 1    
  end    
end   
else if @opr='GPS'  
Begin  
  
  
select top 1  0 row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
  bccor.latitude  lat, bccor.longitude  lng,            
--isnull(lrh.gps_latitude,'16.685807') lat,isnull(lrh.gps_longitude,'74.076063') lng,            
--isnull(bccon.latitude,'19.487150') lat2,isnull(bccon.longitude,'82.534321' )lng2,            
concat(lhs.lhs_no,' || ',lhs.veh_no) as remark,'PICKUP' as location ,'' as [status]           
from TBL_LHS_HEAD lhs  with(nolock)           
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head    

LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head

inner join tbl_bus_cust bccor with(nolock) on bccor.row_id=lrh.lr_cor2bc_cust            
--inner join tbl_bus_cust bccon with(nolock) on bccon.row_id=lrh.lr_con2bc_cust            
            
where lhs.row_id=@lhsrowid  
--and lrh.location2location=10         
   and len(isnull(bccor.latitude,''))>3 and len(isnull(bccor.longitude,'') )>3     
   --  and  lhs.lhs_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
-- and  lhs.customerlocation2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
    
union all            
        
           
select distinct  0 row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
--isnull(bccor.latitude,'25.222009') lat,isnull(bccor.longitude,'84.299187') lng            
isnull(lhs.gps_latitude,'') lat,isnull(lhs.gps_longitude,'') lng,            
--isnull(bccon.latitude,'19.487150') lat2,isnull(bccon.longitude,'82.534321' )lng2,            
--lhs.veh_no  as remark,  
lhs.veh_no +' || '+ isnull(lhs.Last_Location,'') +' || '+ convert(varchar(20),isnull(lhs.Last_Location_Date,'') )  as remark,  
    
'VEHICLE' as location  ,'' as [status]       
from TBL_LHS_HEAD lhs   with(nolock)  
          
where lhs.row_id=@lhsrowid           
       and len(isnull(lhs.gps_latitude,''))>3 and len(isnull(lhs.gps_longitude,'') )>3   
	    -- and  lhs.lhs_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
-- and  lhs.customerlocation2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
    
          
union all            
          
select distinct  lrh.row_id,lhs.row_id as lhsrowid ,lhs.lhs_no as lhs_no,            
lhs.stf_lr_id as lr_ids ,            
--isnull(bccor.latitude,'25.222009') lat,isnull(bccor.longitude,'84.299187') lng        
--,isnull(lrh.gps_latitude,'16.685807') lat1,isnull(lrh.gps_longitude,'74.076063') lng1,            
isnull(bccon.latitude,'') lat,isnull(bccon.longitude,'' )lng,            
lrh.lr_id + '  ' + bccon.cust_name +'  ['+isnull(lrh.reference_no,'')+']'  as remark,'DELIVERY' as location    
,e.name as [status]          
from TBL_LHS_HEAD lhs    with(nolock)         
inner join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id            
--inner join tbl_lr_head lrh with(nolock) on lrh.row_id=lhsdet.row_id2lr_head     

LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id
LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head

inner join tbl_app_list_elm e with(nolock) on lrh.lr_ops_status2app_elm=e.row_id            
inner join tbl_bus_cust bccon with(nolock) on bccon.row_id=lrh.lr_con2bc_cust            
            
where lhs.row_id=@lhsrowid       
--and lrh.location2location=10  
   and len(isnull(bccon.latitude,''))>3 and len(isnull(bccon.longitude,'') )>3 
    -- and  lhs.lhs_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @nLoginUserRowId)      
 --and  lhs.customerlocation2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @nLoginUserRowId ) 
    
END  
  
END