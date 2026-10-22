if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChallenHeadForSettlement') and type = 'P')
begin
   drop procedure lgt_sp_SelectChallenHeadForSettlement;
end

go       
  -- lgt_sp_SelectChallenHeadForSettlement 200,'%0100000009%','%%','',536872878,'',-1
  CREATE PROCEDURE [dbo].[lgt_sp_SelectChallenHeadForSettlement] (                                  
 @nTopRows int,                                  
 @sUserSearchText varchar(30),                                  
 @sUmbrellaSearchText varchar(30),                                  
 @sExcludeRowIds varchar(2000),                              
 @sLoginBranchRowId int,                            
 @sCustRowId varchar(15)=''                                                          
 ,@AssigneeRowid int =-1                                                          
)                                 
as            
--declare    
--@nTopRows int=200,                                  
-- @sUserSearchText varchar(30)='BWD00234890',                                  
-- @sUmbrellaSearchText varchar(30),                                  
-- @sExcludeRowIds varchar(2000),                              
-- @sLoginBranchRowId int=268437029,                            
-- @sCustRowId varchar(15)=''    
    
begin try
 declare @LGT_IS_PARTIAL_CS int=0;
 select @LGT_IS_PARTIAL_CS=ISNULL(TRY_CONVERT(int,def_value),0)
 from dbo.TBL_APP_CONFIG_VAR where var_name='LGT_IS_PARTIAL_CS';         
        
if @sUserSearchText ='%' begin  set @nTopRows =6000 end          
        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                  
                     
 declare @Paymentstatus int,@SETTLED int;                 
  select top 1 @Paymentstatus=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='CREDIT'                         
               
 --EXEC [Usp_Getapp_list_elm] 'SETTLED', 'TEMPO_SHEET_STATUS',@SETTLED output              
 select @SETTLED=dbo.rwf_fn_getAppListElmRowId ('TEMPO_SHEET_STATUS','SETTLED' )              
            
          
          
  declare @ControllingBrWiseLR  int                                                                          
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                          
                     
  declare @LoginBranchControlingbranch  varchar(15)                                                                   
 set @LoginBranchControlingbranch='';                              
 if @ControllingBrWiseLR ='1'                                                                  
  begin                                                                  
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where                             
    row_id = @sLoginBranchRowId                                                                  
                                         
  end                                                                  
  else    --@ControllingBrWiseLR ='0'                                                                 
   begin                     
    set @LoginBranchControlingbranch ='1'                                                                  
   end           
             
          
          
         
 --declare @settlr as table (lrrowid int)    
 --insert into @settlr     
 -- select top (@nTopRows) row_id from tbl_lr_head lh with (nolock)    
 -- where LH.lr_id like  @sUserSearchText  and   exists (    
 -- select lr2lr_head from TBL_settlement_detail td with (nolock) inner join TBL_APP_LIST_ELM elm on     
 -- elm.row_id =td.payment_status2app_elm and lr2lr_head =lh.row_id   
 -- where elm.elm_ref  in ('CARDSWAP','CASH','CHEQUE' ))    
 -- group by row_id    
     
          
                                 
    declare @aChallenRowIds table (                                                    
                                                 
                                                     
      Code int,              
   Text varchar(max),              
   ModeOfPayment_Code int,              
   ModeOfPayment_Text varchar(200),              
   InvoiceNo varchar(200),              
   LRRowID int,              
   transaction_id varchar(200),              
   transaction_date datetime2,      
   total_amount float,              
   Total_Received_Amount float,              
   TDS float,              
   Deduction float,              
   DeductionReason varchar(2),              
   BankName_Text varchar(200),              
   lrid varchar(200),              
   BankName_Code int,              
   CGST float,              
   IGST float,              
   SGST float,              
   WithoutGSTtotal_amount float,              
   _f_row_id int, _f_obj_id int      
   ,
    Assignee_Code int,              
    Assignee_Text varchar(300)      
   );                 
        
    
     
             
if @ControllingBrWiseLR =0            
 begin          
  insert into @aChallenRowIds ( Code,              
   Text,              
   ModeOfPayment_Code,              
   ModeOfPayment_Text,              
   InvoiceNo,              
   LRRowID,              
   transaction_id,              
   transaction_date,              
   total_amount,              
   Total_Received_Amount,              
   TDS,              
   Deduction,              
   DeductionReason,              
   BankName_Text,              
   lrid,              
   BankName_Code,              
   CGST,              
   IGST,              
   SGST,              
   WithoutGSTtotal_amount,  _f_row_id , _f_obj_id  
   , Assignee_Code, Assignee_Text  )           
            
          
          
 select                                 
  CH.row_id as Code,LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                             
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                            
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                            
  ,CH.transaction_id,CH.transaction_date,                              
  isnull(CH.total_amount,0) +isnull(CH.CGST,0)+ISNULL(CH.IGST,0)+isnull(CH.SGST,0) as total_amount,isnull(CH.Total_Received_Amount,0) as Total_Received_Amount,CH.TDS,CH.Deduction,'' as DeductionReason,                                
  isnull(L.sub_name,'') as BankName_Text,LH.lr_id as lrid,                              
  case                              
  when   l.row_id=null then -1                              
  when    l.row_id=0 then -1                              
  when   l.row_id > 0 then   l.row_id                              
  end  as BankName_Code,isnull(CH.CGST,0) as CGST,ISNULL(CH.IGST,0) as IGST,isnull(CH.SGST,0) as SGST,                        
  isnull(CH.total_amount,0) as WithoutGSTtotal_amount, ch._f_row_id , ch._f_obj_id  
  ,C.row_id as Assignee_Code,                                
    isnull(C.fname,'') + ' ' + isnull(C.lname,'') as Assignee_Text  
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock)               
 inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                               
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                              
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger   
 left join TBL_CONTACT C on CH.assigne2contact = C.row_id  

   --left outer join @settlr stt on stt.lrrowid = lh.row_id     
  where     --  isnull(stt.lrrowid,0)=0 and     
       isnull(ch.isfinal,0)=1 and                            
 (CH.receiptmode2AppElm =@Paymentstatus) and                         
 ((@LGT_IS_PARTIAL_CS=0 AND isnull(CH.chal_status,0) <> @SETTLED)
 OR (@LGT_IS_PARTIAL_CS=1 AND isnull(CH.chal_status,0) <> @SETTLED
     AND
     (
         NOT EXISTS
         (SELECT 1 FROM dbo.TBL_SETTLEMENT_DETAIL psd
          JOIN dbo.TBL_SETTLEMENT_HEAD psh ON psh.row_id=psd.set_for2st_head
          WHERE psd.challen2challen_head=CH.row_id
            AND psh.row_id>ISNULL((SELECT TOP 1 TRY_CONVERT(int,def_value)
                                   FROM dbo.TBL_APP_CONFIG_VAR
                                   WHERE var_name='LGT_PARTIAL_CS_BASE_SETTLEMENT_ROWID'),0)
            AND ISNULL(psh.isFinal,0)=1 AND ISNULL(psd.is_cancel,0)=0
            AND ISNULL(psd.payment_status2app_elm,0)<>ISNULL(@Paymentstatus,-1))
         OR dbo.lgt_fn_challan_lr_pending_amount(CH.row_id,NULL,NULL)>0
     )
     AND NOT EXISTS
         (SELECT 1 FROM dbo.TBL_SETTLEMENT_DETAIL rsd
          JOIN dbo.TBL_SETTLEMENT_HEAD rsh ON rsh.row_id=rsd.set_for2st_head
          WHERE rsd.challen2challen_head=CH.row_id
            AND ISNULL(rsh.isFinal,0)=0 AND ISNULL(rsd.is_cancel,0)=0))) and                      
 (LH.lr_id like  @sUserSearchText                              
 --or CH.challen_id like  @sUserSearchText      
 )                              
   and   1 = case                                                               
     when @sCustRowId ='' then 1                           
   when isnull( CH.chal_for2bus_cust,lh.lr_con2bc_cust)=@sCustRowId then 1                                                   
                                                               
     else 0                                                               
    end   
	 and   1 = case                                                               
     when @AssigneeRowid =-1 then 1                           
   when  CH.assigne2contact=@AssigneeRowid then 1                                                   
                                                               
     else 0                                                               
    end   
	--
           
 and lh.lr_current_br2site= @sLoginBranchRowId          
                                
 order by  CH.row_id              
               
          
end          
else          
          
begin          
  insert into @aChallenRowIds ( Code,              
   Text,              
   ModeOfPayment_Code,              
   ModeOfPayment_Text,              
   InvoiceNo,              
   LRRowID,              
   transaction_id,              
   transaction_date,              
   total_amount,              
   Total_Received_Amount,              
   TDS,              
   Deduction,              
   DeductionReason,              
   BankName_Text,              
   lrid,              
   BankName_Code,              
   CGST,       
   IGST,              
   SGST,              
   WithoutGSTtotal_amount,  _f_row_id , _f_obj_id 
   ,Assignee_Code, Assignee_Text )           
             
          
          
 select                                 
  CH.row_id as Code, LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                             
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                            
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                            
  ,CH.transaction_id,CH.transaction_date,                              
  isnull(CH.total_amount,0) +isnull(CH.CGST,0)+ISNULL(CH.IGST,0)+isnull(CH.SGST,0) as total_amount,isnull(CH.Total_Received_Amount,0) as Total_Received_Amount,CH.TDS,CH.Deduction,'' as DeductionReason,                                
  isnull(L.sub_name,'') as BankName_Text,LH.lr_id as lrid,                              
  case                              
  when   l.row_id=null then -1                              
  when    l.row_id=0 then -1                              
  when   l.row_id > 0 then   l.row_id                              
  end  as BankName_Code,isnull(CH.CGST,0) as CGST,ISNULL(CH.IGST,0) as IGST,isnull(CH.SGST,0) as SGST,                        
  isnull(CH.total_amount,0) as WithoutGSTtotal_amount, ch._f_row_id , ch._f_obj_id 
  ,C.row_id as Assignee_Code,                                
    isnull(C.fname,'') + ' ' + isnull(C.lname,'') as Assignee_Text  
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock)               
 inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                               
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                              
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger              
           left join TBL_CONTACT C on CH.assigne2contact = C.row_id   

 inner join  tbl_branch d  with(nolock) on d.row_id = lh.lr_to2branch                            
  inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id       
  --left outer join @settlr stt on stt.lrrowid = lh.row_id     
  where     --  isnull(stt.lrrowid,0)=0 and                        
 (CH.receiptmode2AppElm =@Paymentstatus)  and    isnull(ch.isfinal,0)=1 and                       
 ((@LGT_IS_PARTIAL_CS=0 AND isnull(CH.chal_status,0) <> @SETTLED)
 OR (@LGT_IS_PARTIAL_CS=1 AND isnull(CH.chal_status,0) <> @SETTLED
     AND
     (
         NOT EXISTS
         (SELECT 1 FROM dbo.TBL_SETTLEMENT_DETAIL psd
          JOIN dbo.TBL_SETTLEMENT_HEAD psh ON psh.row_id=psd.set_for2st_head
          WHERE psd.challen2challen_head=CH.row_id
            AND psh.row_id>ISNULL((SELECT TOP 1 TRY_CONVERT(int,def_value)
                                   FROM dbo.TBL_APP_CONFIG_VAR
                                   WHERE var_name='LGT_PARTIAL_CS_BASE_SETTLEMENT_ROWID'),0)
            AND ISNULL(psh.isFinal,0)=1 AND ISNULL(psd.is_cancel,0)=0
            AND ISNULL(psd.payment_status2app_elm,0)<>ISNULL(@Paymentstatus,-1))
         OR dbo.lgt_fn_challan_lr_pending_amount(CH.row_id,NULL,NULL)>0
     )
     AND NOT EXISTS
         (SELECT 1 FROM dbo.TBL_SETTLEMENT_DETAIL rsd
          JOIN dbo.TBL_SETTLEMENT_HEAD rsh ON rsh.row_id=rsd.set_for2st_head
          WHERE rsd.challen2challen_head=CH.row_id
            AND ISNULL(rsh.isFinal,0)=0 AND ISNULL(rsd.is_cancel,0)=0))) and                      
 (LH.lr_id like  @sUserSearchText                              
 --or CH.challen_id like  @sUserSearchText      
 )                              
   and   1 = case                                                               
     when @sCustRowId ='' then 1                           
   when isnull( CH.chal_for2bus_cust,lh.lr_con2bc_cust)=@sCustRowId then 1                                                   
                                                               
     else 0                                                               
    end           
       and   1 = case                                                               
     when @AssigneeRowid =-1 then 1                           
   when  CH.assigne2contact=@AssigneeRowid then 1                                                   
                                                               
     else 0                                                               
    end        
  and d.rep_branch2branch=CB.rep_branch2branch                           
  and CB.rep_branch2branch = @LoginBranchControlingbranch           
          
 order by  CH.row_id              
               
          
end          
           
          
 --select * from @aChrgeRowIds              
              
 select distinct top (@nTopRows) t1.Code,t1.Text as Text             
 ,t1.ModeOfPayment_Code,t1.ModeOfPayment_Text,t1.InvoiceNo,              
 t1.transaction_id,t1.transaction_date,              
                
   t1.total_amount,              
   t1.Total_Received_Amount,              
   t1.TDS,              
   t1.Deduction,              
   t1.DeductionReason,              
   t1.BankName_Text,              
--   t1.lrid,              
   t1.BankName_Code,              
   t1.CGST,              
   t1.IGST,              
   t1.SGST,              
   t1.WithoutGSTtotal_amount,    
   t1.Assignee_Code,        
    t1.Assignee_Text as Assignee_Text ,        
  STUFF(              
         (SELECT ', ' + cast(t2.lrid  as varchar)              
          FROM @aChallenRowIds t2              
          where t1.Code = t2.Code              
          FOR XML PATH (''))              
          , 1, 1, '')  AS lrid,              
    (select temposheet_no from TBL_TEMPOSHEET_HEAD where row_id = t1._f_row_id and t1._f_obj_id =269) drsno              
from @aChallenRowIds t1;                    
                      
                              
goto Normal_Exit;                                  
                                  
Custom_Error_Exit:                                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                  
                                  
Normal_Exit:                                  
                                  
end try                                      
begin catch                                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                  
end catch;
GO



