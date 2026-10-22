                      
   if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getSubmissionEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getSubmissionEntityGraph;--lgt_sp_getSubmissionEntityGraph 268437608
end

go
    
CREATE procedure [dbo].[lgt_sp_getSubmissionEntityGraph](                                                
 @nEntityRowId int                                                
)                                                 
as                                                
begin                                                
 select                                                  
  top 1 row_id,submissionid,date,remarks,                                             
                                          
  a.bill_sub2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.bill_sub2branch = row_id) as CreatedByBranch_Text,                                               
    a.bill_sub2bus_cust as Party_Code,(select cust_name from TBL_BUS_CUST where a.bill_sub2bus_cust = row_id) as Party_Text,                                              
   a.bill_sub_sender2contact as Sender_Code,(select c.salutation + ' ' + c.fname + ' ' + c.lname from TBL_CONTACT c where a.bill_sub_sender2contact = row_id) as Sender_Text,                                               
                                    
 a.bill_sub_senttru2app_elm as SentVia_Code,(select name from TBL_APP_LIST_ELM where row_id=a.bill_sub_senttru2app_elm) as SentVia_Text ,  ISNULL(a.upload_dir,'') as upload_dir,                                
 bill_sub_status2app_elm as Status_Code,(select [name] from TBL_APP_LIST_ELM where row_id=a.bill_sub_status2app_elm) as Status_Text ,                              
 ISNULL(a.isFinal,0) as isFinal ,a.AwbNo as AwbNo,        
 ISNULL(a.IsAcknowledgement,0) as IsAcknowledgement,          
 receiverno as receiverno,receivername as receivername,Bill_sub_ack_Date                   
 from TBL_BILL_SUBMISSION a                                                
 where row_id = @nEntityRowId;                                                
                                               
 /*                                                 
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object                                                 
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.                                                
 */                                                
                     
                    
                                              
                                       
select row_id,bill_sum_rem2bill_submission ,remark,bill_sum_rem2challen as InvoiceNo_Code,        
(select top 1 challen_id from TBL_CHALLEN_HEAD_SALES where row_id=a.bill_sum_rem2challen) as InvoiceNo_Text,        
(select top 1 create_dt from TBL_CHALLEN_HEAD_SALES where row_id=a.bill_sum_rem2challen) as InvoiceDate,        
(select top 1 grand_Total from TBL_CHALLEN_HEAD_SALES where row_id=a.bill_sum_rem2challen) as InvoiceAmount        
from TBL_BILL_SUBM_REMARKS a where bill_sum_rem2bill_submission=@nEntityRowId                                              
                                              
                                    
                                              
end; 