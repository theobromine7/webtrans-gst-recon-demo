if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_lr_getSearchBrowseResult') and type = 'P')
begin
   drop procedure lgt_sp_lr_getSearchBrowseResult;
end

go           
                
-- exec lgt_sp_lr_getSearchBrowseResult null,null,null,-1,-1,null,268436231,'Open',268436373,'',''
CREATE PROCEDURE [dbo].[lgt_sp_lr_getSearchBrowseResult](                  
 @sLrId varchar(50) = null,    
 @reference_no varchar(50) = null,     
 @dCreatedDate Datetime2(7) = null,                  
 @sConsignor int = -1, 
 @sConsignee int = -1,
 @sLrOpsStatus varchar(50) = null ,   
 @nLoginUser int = null  ,
 @TabChoice varchar(50) ,
 --@sVehicleNo VARCHAR(50) = null
 @nUserLoginBranch int = null,
 @dFromDate date,
 @dToDate date
 --@bIsFromApp bit=null 
)                   
as                  
begin            
    
  
declare  @sBillingParty varchar(50) = null,   
 @sToCity varchar(50) = null,                  
 @sFromBranch varchar(50) = null,   
 @dCreatedDateTo varchar(50) = null ,                
 @sFromSiteId varchar(50) = null  ,               
 @sToSiteId varchar(50) = null,     
 @dCollectionDate Datetime2(7) = null    
  
             
declare @sLrIdSniffed varchar(50) = isnull(@sLrId, '%');                  
declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');            
declare @dCreatedDateSniffed  Datetime2(7) = isnull(@dCreatedDate, '2013-01-01');           
declare @dCollectionDateSniffed  Datetime2(7) = @dCollectionDate;           
          
declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');            
declare @sFromBranchSniffed varchar(50) = isnull(@sFromBranch, '%');                 
--declare @sConsignorSniffed varchar(200) = isnull(@sConsignor, -1);                  
--declare @sConsigneeSniffed varchar(200) = isnull(@sConsignee, -1);                  
--declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, -1);              
declare @dCreatedDateToSniffed  varchar(50)= isnull(@dCreatedDateTo, '9999-01-01');            
--declare @sFromSiteIdSniffed  varchar(50)= isnull(@sFromSiteId, '%');                  
--declare @sToSiteIdSniffed  varchar(50)= isnull(@sToSiteId, '%');                  
declare @nLoginUserRowIdSniffed int=@nLoginUser;          
          
  ---Fetch logged in user access class            
 declare @access_class_row_id int, @sAccessClass varchar(100);               
 
 select @access_class_row_id = user_role_map2user_role from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed                                  
 select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id           
             
 --Fetch party row_id associated with loggedin user            
 Declare @nLoginBusCust int=null, @nFM3PLBusCust int;          
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK) where contact_user2user=@nLoginUser            
            
         
            
--declare @nPageSizeSniffed int=@nPageSize;          
  IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT NULL                                           
BEGIN                                           
  DROP TABLE #T_LR_ID                          
END                            
create table #T_LR_ID(row_id int);          
          
          
INSERT INTO #T_LR_ID          
select            
 a.row_id           
from           
 tbl_lr_head a WITH (NOLOCK)   
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id             
 left join  tbl_bus_cust con WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id             
 left join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 left join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id 
 LEFT OUTER JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK) ON a.lr_vehicle2vehicle = vm.row_id

          
 where               
  (
        (@TabChoice = 'Closed' 
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477 ))
        )
        OR 
        (@TabChoice = 'Open' 
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477 ))
        )
	 )
	 And (
        (@dFromDate is null And @dToDate is null)
    or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
    or  (@dFromDate is null And @dToDate is not null  And a.creation_dt <= @dToDate)
    or  (a.creation_dt between @dFromDate And @dToDate)
    )
	and	a.creation_dt >= '2023-01-01'   
  
  --AND  CAST(a.lr_id AS VARCHAR) = @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%'
 AND (@sLrIdSniffed = '%' OR CAST(a.lr_id AS VARCHAR) LIKE @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%' OR vm.rto_no LIKE '%' + @sLrIdSniffed + '%')

  --and ( @sConsignor =-1 or cor.row_id = @sConsignor)
  --and ( @sConsignee =-1 or con.row_id = @sConsignee)
  --and (a.lr_ops_status2app_elm = @sLrOpsStatus or -1= @sLrOpsStatus ) 
  and (@sConsignor = -1 or cor.row_id = @sConsignor)
and (@sConsignee = -1 or con.row_id = @sConsignee)
and (@sLrOpsStatus = -1 or a.lr_ops_status2app_elm = @sLrOpsStatus)

 -- and   a.creation_dt >= ISNULL(@dCreatedDate, '2023-01-01')

 and   a.creation_dt >= case when @dCreatedDatesniffed='1900-01-01 00:00:00.0000000' then '2025-01-01' else @dCreatedDatesniffed end                 
 and   a.creation_dt <= @dCreatedDateTosniffed   
 and   a.lr_created_at2branch = @nUserLoginBranch
 --and (@bIsFromApp is null or a.IsFromApp = @bIsFromApp)

   order by a.row_id desc          
CREATE CLUSTERED INDEX ix_TBL_INDENT_ROW_ID ON #T_LR_ID (row_id);          
             
 
SELECT TOP 200--(@nPageSizeSniffed)                
    a.row_id AS RowId, 
    a.lr_id AS [CN ID],    
	ISNULL(a.reference_no, '') AS [Manual CN ID	],
    ISNULL(ind.lr_id, '') AS [Indent Id], 
    ISNULL(vm.rto_no, '') AS VehicleNo,    
	ISNULL(a.creation_dt, '') AS [Date],       
	ISNULL(a.expected_collection_date, '') AS ExpectedCollectionDate,  
	ISNULL(loc.[location], '') AS [Location],   
	ISNULL(bu.[business_unit], '') AS BusinessUnit,   
	ISNULL(cor.cust_name, '') AS Consignor,              
    ISNULL(con.cust_name, '') AS Consignee,            
    ISNULL(trans.cust_name, '') AS Transporter,
    ISNULL(a.location_source, 'None') AS [Status Source],
	ISNULL(a.gps_datetime, '') AS [Status Date Time], 
	Isnull(area.name,'') as CollectionAddress,
	Isnull(area1.name,'') as DeliveryAddress,
    CASE 
        WHEN LEN(c.status_text) > 1 THEN c.status_text 
        ELSE ISNULL(j.[name], '') 
    END AS [Status],          
	 isnull(i.lhs_dt_arrived_at_origin, '') AS [Actual Collection Date],        
     isnull(i.lar_UnloadDtAtDest, '') AS [Actual Delivery Date] ,
	 '' AS [Action], 
	'' AS [Show POD],
   '' AS [url]           
 
 from #T_LR_ID lrrow join          
 tbl_lr_head a WITH (NOLOCK)  on lrrow.row_id=a.row_id          
 left outer join tbl_indent_head  ind WITH (NOLOCK)   on ind.row_id = a.indentId2indent_head          
 left join TBL_INDENT_HEAD_EXT i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.Indent_row_id and a.row_id=i.Lr_row_id           
 --inner join Carrier_data i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.indent_rowid2indent_head           
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id           
  left join  tbl_bus_cust con WITH (NOLOCK)  on con.row_id = a.lr_con2bc_cust           
   inner join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 inner join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id       
 left outer join TBL_VEHICLE_MASTER vm with(nolock) on a.lr_vehicle2vehicle  = vm.row_id     
  left outer join tbl_bus_cust trans WITH (NOLOCK)  on trans.row_id = a.transporter2bus_cust           
 left outer join tbl_business_unit bu WITH (NOLOCK)  on bu.row_id  =a.business_unit2business_unit           
 left outer join tbl_location loc WITH (NOLOCK)  on loc.row_id  =a.location2location           
           left join tbl_area area With (nolock) On area.row_id = a.lr_colled_at2area
		   left join tbl_area area1 with (nolock) On area1.row_id =a.lr_del_area2area
  left join  tbl_indent_workflow c WITH (NOLOCK)  on a.lr_ops_status2app_elm = c.status_code2app_elm      and access_class_row_Id = @access_class_row_id          
     left join TBL_APP_LIST_ELM ale WITH (NOLOCK)  on ale.row_id=a.tarriftype_trans2app_elm and  ale.list_elm2app_list=998435570  
	 --left join TBL_LHS_DET lhd with (nolock) on lhd.row_id2lr_head = a.row_id
	 --left join TBL_LAR_DETAILS lrd with (nolock) on lrd.lar_details2lR_head = a.row_id
 order by lrrow.row_id desc     
  
  

end;