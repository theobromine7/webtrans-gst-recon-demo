                      
    /*                      
 lgt_Usp_Service_Dashboard  
 '2025-06-01','2025-09-25','-1','-1','-1','-1','',
 @sLrId  = '%',                          
 @sBillingParty  = null,                          
 @dCreatedDate = '06/01/2025 12:00:00 AM',                          
 @nLoginBranchRowId  = 268436430,                          
 @sToCity = '%',                          
 @sFromBranch = '%',                          
 @sConsignor= '%' ,                         
 @sLrOpsStatus = 'Requisition Updated%'    ,        
   @nLoginUserRowId=268435584,                 
-- @sFromSiteId  = 'Hyderabad'  ,                       
-- @sToSiteId  = ''                         
--- @dCreatedDateTo varchar(50) = null                         
 */                      
                      
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Usp_Service_Dashboard') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Usp_Service_Dashboard;
END;
GO                       
CREATE procedure [dbo].[lgt_Usp_Service_Dashboard](          
 @dFromDate date,                  
 @dToDate date,
 @sStatusRowId VARCHAR(MAX) = '',
 @sSegmentRowId VARCHAR(MAX) = '' ,
 @BranchId varchar (Max),
 @CustId varchar (Max),
 @sUmbrellaSearchText VARCHAR(MAX) = '',
 @sLrId varchar(50) = null,                          
 @sBillingParty varchar(50) = null,                          
 @dCreatedDate Datetime2(7) = null,                          
 @nLoginBranchRowId int = null,                          
 @sToCity varchar(50) = null,                          
 @sFromBranch varchar(50) = null,                          
 @sConsignor varchar(50) = null ,                         
 @sLrOpsStatus varchar(50) = null    ,                      
 @dCreatedDateTo varchar(50) = null ,                        
-- @sFromSiteId varchar(50) = null  ,                       
-- @sToSiteId varchar(50) = null,                         
 @nLoginUserRowId int = null  ,                    
 @sReferenceNumber varchar(50)=null,                    
 --@nDisplayRecord int =1000,
 @sDepartment varchar(50) = null               
)                           
as                          
begin                          
 select @sLrId = isnull(@sLrId, '%');                          
 select @sBillingParty = isnull(@sBillingParty, '%');                          
 select @sFromBranch = isnull(@sFromBranch, '%');                          
 select @sDepartment = isnull(@sDepartment, '%');                          
 select @sToCity = isnull(@sToCity, '%');                          
 select @sConsignor = isnull(@sConsignor, '%');                          
 select @dCreatedDate = isnull(@dCreatedDate, '2013-01-01');                          
 select @dCreatedDateTo = isnull(@dCreatedDateTo, '9999-01-01');                          
 select @sLrOpsStatus = isnull(@sLrOpsStatus, '%');                          
 --select @sFromSiteId = isnull(@sFromSiteId, '%');                          
 --select @sToSiteId = isnull(@sToSiteId, '%');                          
 select @sReferenceNumber = isnull(@sReferenceNumber, '%');         
       
  -- declare @AtmDept int=(select row_id from tbl_bus_dept where name='ATM')    
 ------------------------------------------------      
 declare @PartyCode int,@AccessClass varchar(50)      
 select @PartyCode=contact_primary2bus_cust,@AccessClass=uacc.title       
                            
      from  tbl_contact c with(nolock)   join tbl_user u on u.row_id=  c.contact_user2user         
   join tbl_access_class  uacc with(nolock)  on uacc.row_id=u.user2access_cls            
      where c.contact_user2user = isnull(@nLoginUserRowId,contact_user2user)      
 -------------------------------get user allocated branches---------------------------      
 declare @branch as table (branchrowid int)       
 insert into @branch    
  select distinct 268436206 as row_id     union      
 select distinct B.row_id                            
      from TBL_BRANCH B   with(nolock)                     
      inner join TBL_CNTCT_WRKNG_BRNCH W with(nolock) on B.row_id=W.wrk_branch2branch                                            
      inner join tbl_contact c with(nolock) on w.wrkng_cntact2contact = c.row_id                       
      where c.contact_user2user = isnull(@nLoginUserRowId,contact_user2user)          
 --  select * from @branch                   
   -----------------------------get total row count-----------------------------------------------                
   declare @nRecordCount int=0                      
 select @nRecordCount=count(1)  from tbl_lr_head a with(nolock), tbl_bus_cust b with(nolock), tbl_app_list_elm c with(nolock)    
 ,  tbl_branch fb with(nolock),TBL_CITY ct with(nolock) ,TBL_BUS_DEPT  fd with(nolock)                        
 where a.lr_cor2bc_cust  = b.row_id                         
 and   a.lr_frm2branch = fb.row_id                           
 and   a.lr_ops_status2app_elm = c.row_id                          
                          
 and   a.lr_frm2branch  = fb.row_id                          
  and a.lr_tocity = ct.row_id                         
     and a.lr_created2bus_dept=fd.row_id                    
 and   a.lr_id like @sLrId                          
 and   isnull(a.reference_no,'') like @sReferenceNumber                          
 and   b.cust_name like @sConsignor                          
 and   fb.branch_name like @sFromBranch     
 and   fd.name like @sDepartment                         
 and   ct.city_name like @sToCity                         
 and   a.creation_dt >= @dCreatedDate                         
 and   a.creation_dt <= @dCreatedDateTo          
 and  1 = ( case when len(@sLrOpsStatus) <=3 then 1      
    when    a.creation_dt >= cast( '2023-04-01'   as date) then 1      
    else 0 end)                    
            
    and ((@sLrOpsStatus!='Intransit%' and @sLrOpsStatus!='PODpending%' and  c.name like @sLrOpsStatus)              
  or (@sLrOpsStatus ='Delivery Planned%'  and  c.elm_ref  = 'OUT_FOR_DELIVERY')              
  or( @sLrOpsStatus='PODpending%' and ((c.name like 'Delivered%' ) and isnull(is_pod_created,0)=0               
  and (dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) = 'site-to-site' or dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm)='Warehouse-to-Site')))              
  or( @sLrOpsStatus='Intransit%' and ( c.name like 'Dispatched%' )))               
 --and  isnull( a.from_site_id,'') like @sFromSiteId                      
 --and   isnull(a.to_site_id,'')  like @sToSiteId                       
 and  (a.lr_frm2branch in ( select * from @branch)  OR  a.lr_to2branch in (  select * from @branch)      )                      
and (c.elm_ref <> 'DELIVERED' or @sLrOpsStatus like 'Delivered%' or (@sLrOpsStatus='PODpending%' and c.name like 'Delivered%' and isnull(is_pod_created,0)=0))                  
  and 1= case when @AccessClass='Customer' and a.lr_billingparty2bc_cust=@PartyCode then 1 when @AccessClass<>'Customer' then 1 else 0 end                   
  ;                  
  -----------------------------get total row count-----------------------------------------------                     
   select
 --top (@nDisplayRecord) 
 isnull(fd.name, '') as Segment ,  isnull(fb.branch_name, '') as AssignBranch ,
 a.row_id as RowId, isnull(a.lr_id, '') as ReqId,
 isnull(a.creation_dt, '') as ReqDate ,isnull(a.reference_no, '') as ManualDocketNumber ,  isnull(a.invoice_no, '') as StnNo,
 isnull(a.StnReceiveDate, '') as StnReceiveDate , isnull(b.cust_name, '') as Client ,isnull(b.cust_name, '') as Consignor,
 isnull(Con.cust_name, '') as Consignee,isnull(a.from_site_id, '') as FromSiteId                        
 ,isnull(a.to_site_id, '') as ToSiteId    ,isnull(ct.city_name, '') as ToCity ,isnull(deldiststate.state_name,'') ToState, 
 isnull(c.name, '') as Status,ISNULL(a.is_pod_created, 0) as PodPending
  ,  ( case   when @AccessClass='Customer' and a.lr_billingparty2bc_cust=@PartyCode then   ''                  
  when c.elm_ref  = 'BOOKING' and a.is_local_collection =1 then 'Pick-up'                      
  when c.elm_ref  = 'BOOKING' or c.elm_ref  = 'LCM' OR c.elm_ref  = 'CROSSING' then 'Movement'                        
  when c.elm_ref  = 'DISPATCHED' and a.is_local_delivery = 1 then 'Unload'                         
  when c.elm_ref  = 'DISPATCHED' and  (dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) = 'site-to-site'               
  or dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm)='Warehouse-to-Site') then 'Delivered' --'POD on App'                      
   when c.elm_ref  = 'DISPATCHED' then 'Unload'                         
  when c.elm_ref  = 'DELIVERY_PLANNED' then 'Plan Local Delivery'                         
  when c.elm_ref  = 'OUT_FOR_DELIVERY' then 'Delivered' --'POD On App'                         
  else '' end) as [Action]                      
 , isnull(c.elm_ref, '') as elm_ref                      
 , ( case                       
  when c.elm_ref  = 'BOOKING' and a.is_local_collection =1 then '../NewPages/coll_head/New_Collection.aspx?row_id=' +CAST(a.row_id AS varchar) + '&lr_id='+ a.lr_id                       
  when c.elm_ref  = 'BOOKING' or c.elm_ref  = 'LCM' OR c.elm_ref  = 'CROSSING'  then '../NewPages/gdm_head/Create_Trip.aspx?row_id=' +CAST(a.row_id AS varchar) + '&lr_id='+ a.lr_id                       
  when c.elm_ref  = 'DISPATCHED' and a.is_local_delivery = 1 then '../NewPages/lar_head/New_Unloading.aspx?gdm_id=' +(select top 1  gdm_id from TBL_GDM_HEAD gh with(nolock) inner join TBL_GDM_DETAILS gl with(nolock)              
   on gh.row_id = gl.gdm_det2gdm_head               
  and gl.lr_dispatched2lr_head =a.row_id order by gh.row_id desc)                      
  when c.elm_ref  = 'DISPATCHED' and  (dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) = 'site-to-site' or dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm)='Warehouse-to-Site') then               
  'JwfLrEntryDashboard_delivery.aspx?row_id=' +CAST(a.row_id AS varchar) +'&lr_id=' +CAST(a.lr_id AS varchar) + '&lr_status='+ c.elm_ref                   
  when c.elm_ref  = 'DISPATCHED'  then '../NewPages/lar_head/New_Unloading.aspx?gdm_id=' +(select top 1  gdm_id from TBL_GDM_HEAD gh with(nolock) inner join TBL_GDM_DETAILS gl with(nolock)               
  on gh.row_id = gl.gdm_det2gdm_head and gl.lr_dispatched2lr_head =a.row_id               
  order by gh.row_id  desc)                      
  when c.elm_ref  = 'DELIVERY_PLANNED'  then '../NewPages/ts_settlement/New_temposheet_head_fml.aspx?row_id=' +CAST(a.row_id AS varchar) + '&lr_id='+ a.lr_id                      
   when c.elm_ref  = 'OUT_FOR_DELIVERY'  then 'JwfLrEntryDashboard_delivery.aspx?row_id=' +CAST(a.row_id AS varchar) +'&lr_id=' +CAST(a.lr_id AS varchar) + '&lr_status='+ c.elm_ref                   
  else 'NA'                        
 end) as [url]   
 , (select name from TBL_APP_LIST_ELM where row_id=a.movement_type2App_elm) as Momenttype
                  
 from tbl_lr_head a with(nolock), tbl_bus_cust b with(nolock),tbl_bus_cust Con with(nolock), tbl_app_list_elm c with(nolock),  tbl_branch fb with(nolock),TBL_CITY ct with(nolock)     
 ,tbl_bus_dept fd with(nolock)    ,  tbl_area delarea   with(nolock)     ,tbl_district deldist with(nolock)   ,tbl_state deldiststate with(nolock)          

 where a.lr_cor2bc_cust  = b.row_id  
       and a.lr_con2bc_cust  = Con.row_id
 and (ISNULL(NULLIF(@dFromDate, ''), NULL) IS NULL OR a.creation_dt >= CAST(@dFromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@dToDate, ''), NULL) IS NULL OR a.creation_dt <= CAST(@dToDate AS DATE))
 AND (@sSegmentRowId = '' OR @sSegmentRowId = '-1' OR EXISTS (SELECT 1 FROM dbo.Split(@sSegmentRowId, ',') WHERE items = fd.row_id))
AND (@sStatusRowId = '' OR @sStatusRowId = '-1' OR EXISTS (SELECT 1 FROM dbo.Split(@sStatusRowId, ',') WHERE items = CAST(a.lr_ops_status2app_elm AS VARCHAR)))
AND (@CustId = '' OR @CustId = '-1' OR @CustId = '0' OR EXISTS (SELECT 1 FROM dbo.Split(@CustId, ',') WHERE items = CAST(b.row_id AS VARCHAR)))
AND (@BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' OR EXISTS (SELECT 1 FROM dbo.Split(@BranchId, ',') WHERE items = CAST(fb.row_id AS VARCHAR)))
AND (@sUmbrellaSearchText = '' OR @sUmbrellaSearchText = '0' OR EXISTS (
    SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') t
    WHERE RTRIM(LTRIM(t.items)) COLLATE SQL_Latin1_General_CP1_CI_AS = RTRIM(LTRIM(a.lr_id)) COLLATE SQL_Latin1_General_CP1_CI_AS
       OR RTRIM(LTRIM(t.items)) COLLATE SQL_Latin1_General_CP1_CI_AS = RTRIM(LTRIM(a.reference_no)) COLLATE SQL_Latin1_General_CP1_CI_AS
))

 and   a.lr_frm2branch = fb.row_id                           
 and   a.lr_ops_status2app_elm = c.row_id      
 and   a.lr_frm2branch  = fb.row_id                          
  and a.lr_tocity = ct.row_id                         
  and a.lr_created2bus_dept=fd.row_id      
  and delarea.row_id=  a.lr_del_area2area     and    deldist.row_id=  delarea.area_belongs2district    
  and  deldiststate.row_id= deldist.district2state        
 and   a.lr_id like @sLrId                          
 and  isnull(a.reference_no,'') like @sReferenceNumber                          
 and   b.cust_name like @sConsignor                          
 and   fb.branch_name like @sFromBranch      
 and   fd.name  like @sDepartment      
   AND CAST( a.creation_dt AS DATE) >= '2025-05-01'                       
 and   ct.city_name like @sToCity                         
 and   a.creation_dt >= @dCreatedDate                         
 and   a.creation_dt <= @dCreatedDateTo         
 and  1 = ( case when len(@sLrOpsStatus) <=3 then 1      
    when    a.creation_dt >= cast( '2023-04-01'   as date) then 1      
    else 0 end)            
        
  and
  ((@sLrOpsStatus!='Intransit%' and @sLrOpsStatus!='PODpending%' and  c.name like @sLrOpsStatus)              
  or (@sLrOpsStatus ='Delivery Planned%'  and  c.elm_ref  = 'OUT_FOR_DELIVERY')              
  or( @sLrOpsStatus='PODpending%' and ((c.name like 'Delivered%' ) and isnull(is_pod_created,0)=0 and (dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) = 'site-to-site'              
   or dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm)='Warehouse-to-Site')))              
  or( @sLrOpsStatus='Intransit%' and ( c.name like 'Dispatched%' )))                
 --and  isnull( a.from_site_id,'') like @sFromSiteId                      
 --and   isnull(a.to_site_id,'')  like @sToSiteId                       
  and  (a.lr_frm2branch in ( select * from @branch)  OR  a.lr_to2branch in (  select * from @branch)      )        
and ((  @sLrOpsStatus = '%' or c.elm_ref <> 'DELIVERED' or @sLrOpsStatus like 'Delivered%' or (@sLrOpsStatus='PODpending%' and c.name like 'Delivered%' and isnull(is_pod_created,0)=0))  )               
  and 1= case when @AccessClass='Customer' and a.lr_billingparty2bc_cust=@PartyCode then 1 when @AccessClass<>'Customer' then 1 else 0 end        
   order by a.creation_dt desc              
           
end; 