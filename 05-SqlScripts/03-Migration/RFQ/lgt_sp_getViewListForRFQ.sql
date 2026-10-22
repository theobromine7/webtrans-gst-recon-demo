


-- EXEC lgt_sp_getViewListForRFQ @sUmbrellaSearchText = '%',@TabChoice='Open'
--  EXEC lgt_sp_getViewListForRFQ @sUmbrellaSearchText = '%',@LoginUserid=268435552, @TabChoice='Open'
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForRFQ') and type = 'P')
begin
   drop procedure lgt_sp_getViewListForRFQ;
end
go
CREATE Procedure lgt_sp_getViewListForRFQ
  @sUmbrellaSearchText VARCHAR(30) = '%',
  @LoginUserid int  ,
  @TabChoice varchar(50) 
as
  begin
   if @sUmbrellaSearchText = '' set @sUmbrellaSearchText = '%';
 SELECT top 200 
	rf.row_id,  
	ISNULL(rf.rfq_id, '') AS [RFQ Id],
	case when isnull(rf.rfq_status,0)=2 Then 'Approved' 
	when isnull(rf.rfq_status,0)=3 Then 'Cancelled' 
	else 'Initiated' end [RFQ Status],

	ISNULL(rf.rfq_date, '') AS [RFQ Date],
	ISNULL(ih.lr_id, '') AS Indent,
	ISNULL(vt.type_id, '') AS [Veh Type],
	ISNULL(fcity.city_name, '') AS [From City],
	ISNULL(tcity.city_name, '') AS [To City],
	ISNULL(rf.cargo_diamention, 0) AS [Cargo Dimension],
	ISNULL(rf.cargo_weight, 0) AS [Cargo Weight],
	ISNULL(rfq_round,'') [RFQ Round] ,

	ISNULL( dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm),'') as [Service Type],     
    ISNULL(ap.login_id,'') [Approve By]          ,                            
    ISNULL( ven.cust_name,'') as [Approve Transporter],
    ISNULL(Rfq_Cancel_Reason ,'')    [RFQ Cancel Reason] 
	
   FROM TBL_RFQ_HEAD RF   
   
   left join TBL_RFQ_VENDOR_EMAIL ve on ve.row_id2rfq_head=rf.row_id and ve.approve_status=1                            
   left join TBL_BUS_CUST ven on ven.row_id=ve.vendor2bus_cust                            
   left join TBL_USER ap on ap.row_id=rf.approve_user                                       
   left join TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                                          
   left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                  
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                        
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city 
       WHERE 
	   ( -- case when isnull(RH.rfq_status,0)=2 Then 'Approved'  when isnull(RH.rfq_status,0)=3 Then 'Cancelled' else 'Initiated'  
        (@TabChoice = 'Closed' 
            and  (RF.rfq_status IN ( 2,3 ))
        )
        OR 
        (@TabChoice = 'Open' 
           and  (RF.rfq_status is null  )
        )
	   )	and
        (@sUmbrellaSearchText = '%' 
        OR rf.rfq_id LIKE @sUmbrellaSearchText
       )
--	   and  ih.lr_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @LoginUserid)  
----and ih.lr_created_at2branch in (select usr_branch2branch from tbl_user_branch where branch2user = @LoginUserid)  
--and  ih.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @LoginUserid )  
--   --WHERE 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=RF.row_id) then 1 else 0 end)                                           
--   --and 1 = (case when @sCondition1='' then 1  when @sCondition1<>'' and exists( SELECT items FROM  dbo.Split(@sCondition1, ',') where items=RF.rfq_id) then 1 else 0 end)                                           
   order by rf.rfq_date desc ,rf.rfq_id Desc 
   ENd


 