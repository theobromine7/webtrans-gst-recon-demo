

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getEntityGraphForRFQTrans') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getEntityGraphForRFQTrans;
END
GO
 -- lgt_sp_getRfqTransEntityGraph 4131
CREATE Procedure lgt_sp_getEntityGraphForRFQTrans
 
@RfqEntryRowId  int
As
Begin
Declare @RfqRowId int,@TransRowId int;
Select @RfqRowId= r.row_id2rfq_head ,@TransRowId= row_id2bus_cust From tbl_rfq_Entry r Where @RfqEntryRowId=row_Id
 

SELECT distinct rf.row_id,rf.rfq_id,rf.rfq_date,rf.row_id2indent_head Indent_Code,ih.lr_id Indent_Text,                                      
   vt.type_id as VehicleType_Text,
   vm.Remark, rf.row_id2veh_type VehicleType_Code, fcity.city_name FromCity_Text,fcity.row_id FromCity_Code,                                      
   tcity.city_name ToCity_Text,tcity.row_id ToCity_Code ,  rf.cargo_diamention,rf.cargo_weight,                                      
   dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm) as ServiceType_Text,                                      
   rf.service_type2app_list_elm ServiceType_Code,rfq_round ,                                      
   cor.cust_name Consignor,con.cust_name Consignee,conAdd.line1+' '+conAdd.line2 CorAdd                                  
   ,corAdd.line1+' '+corAdd.line2 ConAdd,dbo.jwf_fn_getAppListElm_Name(ih.lr_transmode2app_elm) TransportMode,ih.lr_total_qty,ih.expected_collection_date,                          
   conCity.city_name DestCity,corCity.city_name OrigCity
 , rf.rfq_status as RfqStatus_Code
 , case when isnull(rf.rfq_status,0)=2 Then 'Approved'  when isnull(rf.rfq_status,0)=3 Then 'Cancelled' else 'Initiated' end RfqStatus_Text
 
        
                        
   FROM TBL_RFQ_HEAD RF
   inner join TBL_RFQ_ENTRY vm on vm.row_id2rfq_head=rf.row_id                                      
   LEFT JOIN TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                   
   left join TBL_BUS_CUST con on con.row_id=ih.lr_con2bc_cust                                      
   left join TBL_BUS_CUST cor on cor.row_id=ih.lr_cor2bc_cust                                      
                             
   left join TBL_ADDRESS conAdd on conAdd.row_id=con.bc2primary_addr                                      
   left join TBL_ADDRESS corAdd on corAdd.row_id=cor.bc2primary_addr                           
                             
   left join TBL_AREA conArea on conArea.row_id=conAdd.address2area                                     
   left join TBL_AREA corArea on corArea.row_id=corAdd.address2area                          
                          
   left join TBL_CITY conCity on conCity.row_id=conArea.area_belongs2city                          
   left join TBL_CITY corCity on corCity.row_id=corArea.area_belongs2city                          
                          
   left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                                        
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                      
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city                                      
   WHERE  RF.row_id=@RfqRowId  and vm.row_id2bus_cust=@TransRowId
    

	
Select RE.row_id,RE.Remark,
RE.row_id2rfq_head,RE.row_id2bus_cust BusCust_Code,(select cust_name from tbl_bus_cust where RE.row_id2bus_cust = row_id) as BusCust_Text, 
RE.round,RE.create_date,RE.approve_status ApproveStatus_Code,Case When RE.approve_status =1 then 'Approved' end ApproveStatus_Text,
--RE.row_id2rfq_vendor_email,
RE.submit_status SubmitStatus_Code , Case When RE.submit_status =1 then 'Submited' end  SubmitStatus_Text,RE.Remark ,
RE.vendor_email,
RE.OpsStatus OpsStatus_Code, case when RE.OpsStatus=0 then 'New' WHEN RE.OpsStatus=1 then 'Initiated' WHEN RE.OpsStatus=2 then 'Submited'                                      
    WHEN RE.OpsStatus=3 then 'Approved' WHEN RE.OpsStatus=4 then 'Email Failed'   END OpsStatus_Text,
	RE.approve_user ApproveUser_Code,  case when RE.opsstatus=3 then  ap.login_id end  ApproveUser_Text, 
	Re.approve_date
from DBo.TBL_RFQ_ENTRY RE
left join DBo.TBL_USER ap on ap.row_id=RE.approve_user  
Where RE.row_id=@RfqEntryRowId
;
 


   with cte as                                      
    (                                      
   SELECT                                         
   dbo.TBL_CHRG_HEAD.row_id AS Head_def_row_id, dbo.TBL_CHRG_TMPL_DET.rank,                                      
   case when chrg_code='@DET' then 'Detention charges' else dbo.TBL_CHRG_HEAD.title end title                                      
   FROM dbo.TBL_CHRG_HEAD           
   INNER JOIN dbo.TBL_CHRG_TMPL_DET ON dbo.TBL_CHRG_HEAD.row_id = dbo.TBL_CHRG_TMPL_DET.chrg_tmpl_det2chrg_head                                       
   INNER JOIN dbo.TBL_CHRG_TMPL_DEF ON dbo.TBL_CHRG_TMPL_DET.chrg_tmpl_det2chrg_tmpl_def = dbo.TBL_CHRG_TMPL_DEF.row_id                                           
   WHERE tml_id='LHS' and chrg_code not in  ('@ADV','@BAL','@FSC','@ERC','@CGS','@SGS','@IGS','@UGS','@DTC'))                                      
   ,cte2 as                                      
   ( select * from TBL_RFQ_CHARGES rc where rc.row_id2rfq_entry =@RfqEntryRowId)                                      
                                      
   select isnull(rc.row_id, -c.rank) row_id,	isnull(rc.amount,0)amount ,@RfqEntryRowId	row_id2rfq_entry,c.Head_def_row_id Chrgead_Code, c.title  Chrgead_Text,
   @RfqRowId row_id2rfq_head,@TransRowId row_id2bus_cust                                   
   from cte c 
   left join cte2 rc on rc.row_id2chrg_head=c.Head_def_row_id    
  ORDER BY rank 

  End

 

