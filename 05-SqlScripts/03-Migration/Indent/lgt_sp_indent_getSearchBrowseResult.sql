if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_indent_getSearchBrowseResult') and type = 'P')
begin
   drop procedure lgt_sp_indent_getSearchBrowseResult;
end

go
--		[lgt_sp_indent_getSearchBrowseResult]  @TabChoice ='Open',@nLoginUser= '268435552'
--		[lgt_sp_indent_getSearchBrowseResult]  @TabChoice ='Closed',@nLoginUser= '268436597'
--{"sLoadId":"","sLrId":"","dCreatedDate":null,"sConsignor":null,"sConsignee":null,"sLrOpsStatus":"-1","TabChoice":"Open","nLoginUser":"268435552"}

-- lgt_sp_indent_getSearchBrowseResult null,null,null,null,null,'-1','Open',268435552,268437317,'7f22da30-efa4-4f25-9a9f-53c3d98e1ebd'
CREATE procedure [dbo].[lgt_sp_indent_getSearchBrowseResult](           
 @sLoadId varchar(50) = null,           
 @sLrId varchar(50) = null,              
 @dCreatedDate  datetime = null,      
 @sConsignor varchar(50) = null ,                                       
 @sConsignee varchar(50) = null ,                                       
 @sLrOpsStatus varchar(50) = null ,
 @TabChoice varchar(50) ,
 @nLoginUser int= null ,
 @nUserLoginBranch int = null  ,
 @LegacySessionId UNIQUEIDENTIFIER

   
)  as                                       
begin  
SET NOCOUNT ON;

begin TRY
Declare  @sBillingParty varchar(50) = null, @sCreationDateSearchBy varchar(1) = null, @sToCity varchar(50) = null,                                        
 @sfromBranch varchar(50) = null,@dCreatedDateTo varchar(50) = null ,                                      
 @sfromSiteId varchar(50) = null  ,                                     
 @sToSiteId varchar(50) = null, @sShipmentNo varchar(50) = null,                                                                 
 @sToBranch varchar(50) = null,                                   
 @sThreePLName varchar(50) = null,                                  
 @dExpectedCollectioDate datetime2 = null,                                  
 @sCollectionDateSearchBy varchar(1) = null  ,@nLoginBranch int=null ,                                                               
 @nPageSize int = null  ;

 Declare @nLoginUserRowId int = @nLoginUser ,   @nLoginBranchRowId int = @nLoginBranch;             
                             
    Declare @sLoadIdSniffed varchar(50) = @sLoadId;
    Declare @sShipmentNoSniffed varchar(50) = @sShipmentNo;
    Declare @nLoginUserRowIdSniffed int = @nLoginUserRowId ;
    Declare @sLrIdSniffed varchar(50) = @sLrId;
    Declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');
    Declare @sfromBranchSniffed varchar(50) = isnull(@sfromBranch, '%');
    Declare @sToBranchSniffed varchar(50) = isnull(@sToBranch, '%');
    Declare @sToSiteIdSniffed varchar(50) = isnull(@sToSiteId, '%');
    Declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');
    Declare @sConsignorSniffed varchar(50) = isnull(@sConsignor, '%');
    Declare @sConsigneeSniffed varchar(50) = isnull(@sConsignee, '%'); 
	
 Declare @dCreatedDateSniffed datetime2(7) = 
        case when @dCreatedDate IS null then dateadd(day, -20, cast(getdate() as date))
             else @dCreatedDate end;                                        
 Declare @dCreatedDateToSniffed datetime2(7) =
        case when @dCreatedDateTo IS null or @dCreatedDateTo = '' then '9999-01-01'
             else TRY_CAST(@dCreatedDateTo AS datetime2(7)) end;                                        
 Declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, '%');                                        
 Declare @sfromSiteIdSniffed varchar(50) = isnull(@sfromSiteId, '%');                                        
                                         
Declare @sThreePLNameSniffed varchar(50) = isnull(@sThreePLName, '%');                                        
 Declare @dExpectedCollectioDateSniffed datetime2(7) =
        case when @dExpectedCollectioDate IS null then '2013-01-01' else @dExpectedCollectioDate end;                                   
    Declare @sCreationDateSearchBySniffed varchar(50) = isnull(@sCreationDateSearchBy,'5');
    Declare @sCollectionDateSearchBySniffed varchar(50) = isnull(@sCollectionDateSearchBy,'5');
	
 Declare  @nPageSizeSniffed int = isnull(@nPageSize,200)                                  
 set @nPageSizeSniffed =200;        
 
    Declare @hasLoadId BIT = CASE WHEN nullIF(@sLoadId, '') IS NOT null THEN 1 ELSE 0 end;
    Declare @hasShipmentNo BIT = CASE WHEN LEN(ISnull(@sShipmentNo,'')) >= 2 THEN 1 ELSE 0 end;
    Declare @hasLrId BIT = CASE WHEN LEN(@sLrId) >= 2 THEN 1 ELSE 0 end;
    Declare @hasLrOpsStatus BIT = CASE WHEN LEN(ISnull(@sLrOpsStatus,'')) >= 3 THEN 1 ELSE 0 end;
    Declare @hasConsignor BIT = CASE WHEN LEN(ISnull(@sConsignor,'')) >= 2 THEN 1 ELSE 0 end;
    Declare @hasConsignee BIT = CASE WHEN LEN(ISnull(@sConsignee,'')) >= 2 THEN 1 ELSE 0 end;
    Declare @hasThreePL BIT = CASE WHEN LEN(ISnull(@sThreePLName,'')) >= 2 THEN 1 ELSE 0 end;
    Declare @hasfromBranch BIT = CASE WHEN LEN(ISnull(@sfromBranch,'')) >= 2 THEN 1 ELSE 0 end;
    Declare @hasToBranch BIT = CASE WHEN LEN(ISnull(@sToBranch,'')) >= 2 THEN 1 ELSE 0 end;
                             
 ---Fetch logged in user access class                                  
 Declare @access_class_row_id int, @sAccessClass varchar(100), @sLoginId varchar(50),@nLoginBusCust int=null, @nFM3PLBusCust int;             
   Declare @nLHSTypeCrossDock int,@nLHSTypeCrossDock2 int,@nLHSTypeStandard int ,@nTarrTypeCrossDockRowId int;                                 
                                
 Declare @3PL_FM  varchar(50) ='3PL-FM', @3PL_NON_FM  varchar(50) ='3PL-NON FM', @SUPPLIER varchar(50) ='SUPPLIER',                                   
  @CONTROLTOWER varchar(50) ='CONTROL TOWER',  @Transporter varchar(50) = 'TRANSPORTER', @BRANCH varchar(50)='Br. Booking';                                  
  Declare @LarControlTowerUsers varchar(max) = 'L.Gavhale,V.Sonawane,G.Thamizhvendhan,R.Rajani,S.Karthik,Mageshwar.Rao,K.Vijayakanth,N.Shivakumar,K.Sathiyaprakash,R.Balamurugan,R.Ramesh';                                   
                                
 --select @access_class_row_id = TBL_USER_ROLE_MAPPING.user_role_map2user_role, @sLoginId=TBL_USER_ROLE_MAPPING.user_role_map2user from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed                                  
-- select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id                                  
 print @access_class_row_id                                  
 --Fetch party row_id associated with loggedin user                                  
                                 
 set @nFM3PLBusCust = 268541991;                                  
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK)  where contact_user2user=@nLoginUserRowIdSniffed                                  
                                  
                                     
select @nTarrTypeCrossDockRowId=(select row_id from TBL_APP_LIST_ELM WITH (NOLOCK)  where list_elm2app_list=998435570 and elm_ref='CROSS_DOCK');                                  
 select @nLHSTypeCrossDock=(select row_id from TBL_APP_LIST_ELM WITH (NOLOCK)  where list_elm2app_list=998735575 and elm_ref='CROSS_DOCK');                                  
 select @nLHSTypeCrossDock2=(select row_id from TBL_APP_LIST_ELM WITH (NOLOCK)  where list_elm2app_list=998735575 and elm_ref='CROSS_DOCK2');                                  
 select @nLHSTypeStandard=(select row_id from TBL_APP_LIST_ELM WITH (NOLOCK)  where list_elm2app_list=998735575 and elm_ref='STandARD');                                  
                                  
 print @sAccessClass                                  
 print @nLoginBusCust                                  
  print @LarControlTowerUsers                                  
                                
  --Fetch assigned branches                                  
  Declare @tWorking_Branch TABLE (row_id int);                                  
                                  
  INSERT intO @tWorking_Branch select  B.row_id  from TBL_BRANCH B      WITH (NOLOCK)                                         
                inner join TBL_CNTCT_WRKNG_BRNCH W  WITH (NOLOCK)  on B.row_id=W.wrk_branch2branch                                                            
                inner join tbl_contact c  WITH (NOLOCK)  on w.wrkng_cntact2contact = c.row_id                                       
                where c.contact_user2user = isnull(@nLoginUserRowIdSniffed,contact_user2user)                                
   union select 0 as row_id  -- for newly created bus cust missing belong to branch                                
                                
                                   
IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT null DROP TABLE #T_LR_ID;
    CREATE TABLE #T_LR_ID(row_id int);  

Declare @creation_start datetime2(7) = dateadd(day, 0, cast(@dCreatedDateSniffed as date));   -- midnight of start date
Declare @creation_end datetime2(7) = dateadd(day, 1, cast(@dCreatedDateToSniffed as date));
                                
                                
INSERT intO #T_LR_ID (row_id)          
select top (@nPageSizeSniffed) a.row_id
    from tbl_indent_head a WITH (NOLOCK)                              
left join tbl_bus_cust cor   WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id                                      
left join tbl_bus_cust con  WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id                                 
left outer join tbl_bus_cust e WITH (NOLOCK)  on  a.threepl2bus_cust  = e.row_id                                 
left outer join tbl_branch fb  WITH (NOLOCK)  on a.lr_frm2branch = fb.row_id                                    
left outer join tbl_branch tb  WITH (NOLOCK)  on a.lr_to2branch = tb.row_id    
where 
(
        (@TabChoice = 'Closed' 
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477,999436000,898435923) )--  and lrh.lr_ops_status2app_elm IN ( 268435478, 268435477,999436000 )) 
        )
        OR 
        (@TabChoice = 'Open' 
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477,999436000,898435923 ))-- and   lrh.lr_ops_status2app_elm  not IN ( 268435478, 268435477,999436000 ))
        )
	 )
and	 a.creation_dt >= @creation_start
and a.creation_dt < @creation_end
and (@hasLoadId      = 0 OR a.Load_Id LIKE @sLoadIdSniffed + '%')
and (@hasLrId        = 0 OR a.lr_id LIKE @sLrIdSniffed + '%')
and (@hasShipmentNo  = 0 OR a.ShipmentNumber2shipment LIKE @sShipmentNoSniffed + '%')
and (@hasLrOpsStatus = 0 OR a.lr_ops_status2app_elm LIKE @sLrOpsStatusSniffed)
and (@hasConsignor = 0 OR EXISTS (SELECT 1 from tbl_bus_cust c WITH (NOLOCK) where c.row_id = a.lr_cor2bc_cust and c.cust_name LIKE @sConsignorSniffed))
and (@hasConsignee = 0 OR EXISTS ( SELECT 1 from tbl_bus_cust c2 WITH (NOLOCK) where c2.row_id = a.lr_con2bc_cust and c2.cust_name LIKE @sConsigneeSniffed))
and (@hasThreePL = 0 OR EXISTS ( SELECT 1 from tbl_bus_cust t WITH (NOLOCK) where t.row_id = a.threepl2bus_cust and t.cust_name LIKE @sThreePLNameSniffed))
and (@hasfromBranch = 0 OR EXISTS ( SELECT 1 from tbl_branch fb2 WITH (NOLOCK) where fb2.row_id = a.lr_frm2branch and fb2.branch_name LIKE @sfromBranchSniffed))
and (@hasToBranch = 0 OR EXISTS ( SELECT 1 from tbl_branch tb2 WITH (NOLOCK) where tb2.row_id = a.lr_to2branch and tb2.branch_name LIKE @sToBranchSniffed))
--and(LEN(@sLrIdSniffed) > 2 OR LEN(@sLoadIdSniffed) > 2OR a.creation_dt >= @dCreatedDateSniffed)
 --and(LEN(@sLrIdSniffed) > 2 OR LEN(@sLoadIdSniffed) > 2 OR(
	--	 @dExpectedCollectioDateSniffed IS NOT null
	--	 and ((@sCollectionDateSearchBySniffed = '3' and a.expected_collection_date >= @dExpectedCollectioDateSniffed and a.expected_collection_date < DATEADD(DAY,1,@dExpectedCollectioDateSniffed)) OR (@sCollectionDateSearchBySniffed = '5' and a.expected_collection_date >= @dExpectedCollectioDateSniffed) OR (@sCollectionDateSearchBySniffed = '6' and a.expected_collection_date <  @dExpectedCollectioDateSniffed))))             
     order by a.Row_Id desc  
	 OPTION (RECOMPILE);
	 
if not exists (
        SELECT 1 from tempdb.sys.indexes i
        JOIN tempdb.sys.objects o ON i.object_id = o.object_id
        where o.name = '##T_LR_ID' 
    )                             
           begin
        CREATE CLUSTERED INDEX ix_TBL_LR_ROW_ID ON #T_LR_ID (row_id);
    end
                 ;WITH TopRows AS (
        select top (@nPageSizeSniffed) T.row_id
        from #T_LR_ID T
        ORDER BY T.row_id DESC
    )
    SELECT *
    from (
        SELECT
            a.row_id AS RowId,
            isnull(a.lr_id,'') AS [Indent ID],
            ISnull(rf.top_rfq_id, '') AS [RFQ ID],
            ISnull(rf.top_rfq_rowid, '') AS Rfq_Code,
            ISnull(a.Load_Id, '') AS LoadId,
            ISnull(a.ShipmentNumber2shipment, '') AS ShipmentNo,
            isnull(a.creation_dt,'') AS [Indent Receive Date],
            isnull(a.createdDate,'') AS [Create Date],
            isnull(a.expected_collection_date,'') AS ExpectedCollectionDate,
            ISnull(ar.[name], '') AS [Customer Location],
            ISnull(bu.[business_unit], '') AS BusinessUnit,
            ISnull(cor.cust_name, '') AS Consignor,
            ISnull(con.cust_name, '') AS Consignee,
            isnull(dbo.jwf_fn_getAppListElm_Name (a.tarrif_type2App_elm),'') AS TarrifType,
            ISnull(iext.lr_id,'') AS LrNo,
            (ISnull(lhs_no_first,'') + '  ' + ISnull(lar_no_last,'')) AS [LHS/LAR],
            CASE WHEN ISnull(lhsd.dt_arrived_at_origin,'1900-01-01 00:00:00')='1900-01-01 00:00:00' THEN '' ELSE lhsd.dt_arrived_at_origin end AS [Actual Arrival Date at Origin],
            CASE WHEN ISnull(lard.ArrivedAtDest,'1900-01-01 00:00:00')='1900-01-01 00:00:00' THEN '' ELSE lard.ArrivedAtDest end AS [Actual Arrival Date at Destination],
            CASE WHEN ISnull(lard.UnloadAtDest,'1900-01-01 00:00:00')='1900-01-01 00:00:00' THEN '' ELSE lard.UnloadAtDest end AS [Unloading Date & Time],
            (CASE
                WHEN EXISTS (SELECT 1 from tbl_rfq_head where row_id2indent_head = a.row_id) 
                     and (select top 1 rfq_status from tbl_rfq_head where row_id2indent_head = a.row_id ORDER BY row_id) IS NOT null
                     and NOT EXISTS (SELECT 1 from tbl_lr_head where indentid2Indent_Head = a.row_id)
                    THEN 'CN+'
                WHEN j.elm_ref IN ('INDENT_APPROVED', 'ACCEPTED_3PL') THEN 'CN+'
                ELSE ''
            end) AS [Action],
            (CASE
                WHEN rtrim(ltrim(j.elm_ref)) IN ('INDENT_APPROVED','ACCEPTED_3PL') THEN '/consignmententry?LegacySessionId=' + CAST(@LegacySessionId AS varchar(36)) + '&EntityIndentRowId=' + CAST(a.row_id AS varchar)
                ELSE 'NA'
            end) AS [url]
        from TopRows T
        INNER JOIN tbl_indent_head a WITH (NOLOCK) ON T.row_id = a.row_id
        LEFT JOIN tbl_indent_head_ext iext WITH (NOLOCK) ON a.row_id = iext.Indent_row_id
        INNER JOIN TBL_APP_LIST_ELM j WITH (NOLOCK) ON a.lr_ops_status2app_elm = j.row_id
        LEFT JOIN tbl_bus_cust cor WITH (NOLOCK) ON a.lr_cor2bc_cust = cor.row_id
        LEFT JOIN tbl_bus_cust con WITH (NOLOCK) ON a.lr_con2bc_cust = con.row_id
        LEFT JOIN tbl_bus_cust e WITH (NOLOCK) ON a.threepl2bus_cust = e.row_id
        LEFT JOIN tbl_business_unit bu WITH (NOLOCK) ON bu.row_id = a.business_unit2business_unit
        LEFT JOIN tbl_address ad WITH (NOLOCK) ON ad.row_id = (SELECT bc2primary_addr from tbl_bus_cust where row_id = a.location2location)
        LEFT JOIN tbl_area ar WITH (NOLOCK) ON ar.row_id = ad.address2area
        LEFT JOIN tbl_branch fb WITH (NOLOCK) ON a.lr_frm2branch = fb.row_id
        LEFT JOIN tbl_branch tb WITH (NOLOCK) ON a.lr_to2branch = tb.row_id
        LEFT JOIN TBL_LHS_DET lhsd WITH (NOLOCK) ON iext.lhs_row_id_first = lhsd.lhs_det2lhs_head and iext.Lr_row_id = lhsd.row_id2lr_head
        LEFT JOIN TBL_Lar_DETails lard WITH (NOLOCK) ON iext.lar_row_id_last = lard.lar_details2lar_head and iext.Lr_row_id = lard.lar_details2lR_head
        -- OUTER APPLY to get the top rfq (replaces correlated scalar subqueries)
        OUTER APPLY (
            select top 1 rh.rfq_id AS top_rfq_id, rh.row_id AS top_rfq_rowid
            from tbl_rfq_head rh WITH (NOLOCK)
            where rh.row_id2indent_head = a.row_id
            ORDER BY rh.row_id
        ) rf
    ) as aa
    ORDER BY aa.RowId DESC;

    IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT null DROP TABLE #T_LR_ID;

	end TRY
    begin CATCH
        Declare @ErrMsg Nvarchar(4000) = ERROR_MESSAGE();
        Declare @ErrSev SMALLint = ERROR_SEVERITY();
        Declare @ErrState SMALLint = ERROR_STATE();
        RAISERROR (@ErrMsg, @ErrSev, @ErrState);
    end CATCH

end
Go