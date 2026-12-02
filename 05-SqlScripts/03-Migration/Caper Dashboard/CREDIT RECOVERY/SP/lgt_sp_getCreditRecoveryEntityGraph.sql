--select * from TBL_CONTACT
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCreditRecoveryEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getCreditRecoveryEntityGraph;
end

go     
-- lgt_sp_selectAssignToPerson 200,'','','',''
-- lgt_sp_getCreditRecoveryEntityGraph 14
CREATE procedure [dbo].lgt_sp_getCreditRecoveryEntityGraph(                                                            
@nEntityRowId int                                                      
                                                             
)                                                             
as                                                            
begin try                                    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                              
               declare @credittype int;
			   	select @credittype=dbo.rwf_fn_getAppListElmRowId( 'BILL_RECEIPT_TYPES','CREDIT')   

   select 

   crh.row_id,
   crh.recovery_id,
   crh.recovery_date,
   crh.remarks,

   crh.assignperson2contact as AssignPerson2Contact_Code,
   isnull((  cntc.fname + ' ' + cntc.lname) ,'')as AssignPerson2Contact_Text
   ,case 
       when exists (
            select 1 
            from TBL_SETTLEMENT_DETAIL sd 
            where sd.challen2challen_head = rd.callen2challenheadsale
       ) then cast(1 as bit) 
       else cast(0 as bit) 
   end as IsDisable
   from TBL_CREDIT_RECOVERY_HEAD crh 
      left join TBL_CREDIT_RECOVERY_DETAILS rd on crh.row_id=rd.recovery_det2recovery_head

   left join tbl_contact cntc on cntc.row_id=crh.assignperson2contact
   where crh.row_id=@nEntityRowId

   --details
     select 

   crd.row_id,
   crd.recovery_det2recovery_head,
   crd.rec_amt, crd.balance_amt,crd.discount,
   lr.row_id as LrNo_Code,
   lr.lr_id as LrNo_Text,
   crd.paystatus2applist as PaymentMode_Code ,
   aplp.name as PaymentMode_Text, 
   crd.callen2challenheadsale as Callen2ChallenHeadSale_Code,
    isnull(chs.challen_id,'')as Callen2ChallenHeadSale_Text
   , isnull(apl.name,'')as ChallenStatus,
   isnull(chs.total_amount,0) as ChallenAmount
 ,isnull((bc.cust_name),'')as Customer

   from TBL_CREDIT_RECOVERY_DETAILS crd 

   left join  TBL_CHALLEN_HEAD_SALES chs on  chs.row_id=crd.callen2challenheadsale
   left join  TBL_CHALLEN_DETAILS_SALES chd on  chs.row_id=chd.chal_for2chal_head
   left join TBL_BUS_CUST bc on bc.row_id=chs.chal_for2bus_cust
   left join  TBL_APP_LIST_ELM apl  on  apl.row_id=chs.chal_status
   left join tbl_lr_head lr on lr.row_id=chd.chal_for2challr_head
    left join  TBL_APP_LIST_ELM aplp  on  aplp.row_id=crd.paystatus2applist

   
   where crd.recovery_det2recovery_head=@nEntityRowId
goto Normal_Exit;                                
                                
Custom_Error_Exit:                                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                
                                
Normal_Exit:                                
                                
end try                                    
begin catch                                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                
end catch; 
