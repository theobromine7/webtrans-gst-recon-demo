   if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_crudopration_bankpayment') and type = 'P')
begin
   drop procedure lgt_sp_crudopration_bankpayment;
end

go                                     
CREATE PROCEDURE lgt_sp_crudopration_bankpayment                                                                                                                                             
@CallType VARCHAR(500),                                                                                                                                                  
@doc_id VARCHAR(MAX) = NULL,                                                                                                                                                 
@document_Rowid NVARCHAR(50) = NULL  ,                                                                                                                                                         
@transactionId NVARCHAR(MAX)=null,                                                                                                                                                          
@amount FLOAT=null,                                                                                                                                                          
@OTP_Reacived VARCHAR(20) = NULL,                                                                                                                                                          
@paystatus NVARCHAR(MAX) = NULL,                                                                                                                                                          
@payresponse NVARCHAR(MAX) = NULL,                                                                                                                                                          
@UTR_NO VARCHAR(MAX) = NULL,                                                                                                                                                          
@REF_ID VARCHAR(MAX) = NULL,                                                                                                                                                       
@Remark NVARCHAR(MAX) = NULL,                                                                                                                                                          
@MESSAGE NVARCHAR(MAX) = NULL,                                                                                                                                                       
@RespType NVARCHAR(50) = NULL                                                                                                                                              
,@api_request NVARCHAR(MAX) = NULL                                                                                                                                                  
,@api_response NVARCHAR(MAX) = NULL                                                                                                                                                  
,@api_status NVARCHAR(50) = NULL                                                                                                                                                  
,@excep_msg NVARCHAR(50) = NULL                                                                                                                                                  
,@document_key NVARCHAR(50) = NULL                                                                                                                                                  
                                                                                                                                                        
AS                                                                                                                                                          
BEGIN                                                                                                                                        
declare @rand_no varchar(6)='' ;                                declare @code nvarchar(20)='';                                    
 DECLARE @_f_row_id INT, @_f_obj_id INt, @Mdate DATETIME, @STATUS VARCHAR;              
   declare @trans_id nvarchar(100)                   
    if(@CallType='ICICI_REINITIATE_DOCUEMNT_PAYMENT')                       
 begin                        
 declare @rand nvarchar(5)='123'               
 select @_f_obj_id=_f_obj_id   from tbl_bankpayment_status               
 where  _f_row_id=@document_Rowid and IsActive =1                        
 and  payment_status not in ('PENDING FOR APPROVAL','SUCCESS','Initiated')                      
  update tbl_bankpayment_status set IsActive=0                         
  where  _f_row_id=@document_Rowid and IsActive =1                        
 and  payment_status not in ('PENDING FOR APPROVAL','SUCCESS','Initiated')                         
 insert into tbl_bankpayment_status (transaction_id,document_id,_f_row_id,_f_obj_id,Amount,otp_reacived,payment_status,payresponse_code,created_date,UTR_NO,REF_ID,Modified_date,Remark,MESSAGE,Final_Trans_Status)                        
  select top 1 transaction_id+@rand,document_id,_f_row_id,_f_obj_id,Amount,otp_reacived,'Initiated','Initiated',GETDATE(),null,null,getdate(),Remark,'',null                        
  from tbl_bankpayment_status                         
 where _f_Row_id=@document_Rowid and IsActive =0                        
  and payment_status not in ('PENDING FOR APPROVAL','SUCCESS','Initiated')                         
  if @_f_obj_id=46                        
  begin                        
  select case when isnull(bcbnk.ACCNUMBER,'')='' or isnull(bcbnk.IFSC,'')='' then 0 else 1 end as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                              
 , ( 'LH'+convert(varchar(20),lhsh.row_id)+@rand) as TransactionID  --TPTLADV                                                                                       
  ,lhsh.row_id as DocRowId                                                                                                               
 ,lhsh.lhs_no as DocId                                                                                                                                       
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'ICIC0000011' else isnull(bcbnk.IFSC,'') end  CREADITACC_IFSC                                                                                                   
 , isnull(bcbnk.ACCNUMBER,'') CREADITACC                                                                                                                                                
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'TPA' else 'RGS' end TXNTYPE                                                                                                                                             
  ,lhsc.amount Amount                                                                                                                                                
  ,'Lhs No '+lhsh.lhs_no  Remark                                                                                                                                                
  ,left(isnull(bd.note,'')+'LADV'+ convert(varchar(20),lhsh.lhs_no) +' '+ isnull(bcbnk.ACCHOLDERNAME,''),80) as PAYEENAME                                                                                                                                      
                                                                                                             
 from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                                 
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@BAD') and lhsc.amount > 0                                                      
  join tbl_branch br on br.row_id=lhsh.lhs_org_br2branch                                                                                                                         
 join TBL_M2M_M2M_BRNCH2DEPT dept on dept.row_id_12=br.row_id                                                                                              
 join tbl_bus_dept bd on   dept.row_id_102=bd.row_id                           
 join TBL_BUS_CUST bc on bc.row_id = lhsh.lhs_veh_vendor2bus_cust                                                                                                        
 join  PARTY_BANKACC bcbnk on bcbnk.party_id=bc.new_master_row_id and ISDEF=1                                            
                                                                                                                  
 join tbl_bankpayment_status bps  on lhsh.row_id = bps._f_row_id                                                                                                                            
                                                                                                                                                   
 where bps._f_Row_id=@document_Rowid and IsActive =1 and  bps._f_obj_id=46                        
  end                        
  else if @_f_obj_id=472                        
  begin                        
  select   1  as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                              
 , ( 'DLH'+convert(varchar(20),adv.row_id)+@rand) as TransactionID  --TPTLADV                                                                                       
  ,adv.row_id as DocRowId                                                                                                               
 ,lhsh.lhs_no as DocId                                                                                                                                       
 ,'HDFC0000240' as  CREADITACC_IFSC                                                                                                   
 , 'IOCLXPP1001653262' CREADITACC                                                                                                                                                
 ,'RGS'  TXNTYPE                                                                                                                                             
  ,lhsc.amount Amount                                                                                                                                                
  ,'Diesel adv against Lhs No '+lhsh.lhs_no  Remark                                                                                                                                                
  ,left(isnull(bd.note,'')+'LADV'+ convert(varchar(20),lhsh.lhs_no) + 'Indian Oil Corporation Ltd',80) as PAYEENAME                                                                                                                                            
  
   
     
                                                                                                                                              
                                                                                                              
 from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                                 
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@ADL') and lhsc.amount > 0                                                                                                                                              
  
  join tbl_branch br on br.row_id=lhsh.lhs_org_br2branch                         
  inner join tbl_ICICI_DIESEL_ADV adv on adv.lhs_row_id=lhsh.row_id                                                                      
 join TBL_M2M_M2M_BRNCH2DEPT dept on dept.row_id_12=br.row_id          
 join tbl_bus_dept bd on   dept.row_id_102=bd.row_id                     
 join TBL_BUS_CUST bc on bc.row_id = lhsh.lhs_veh_vendor2bus_cust                                         
                                                                                                                  
   join tbl_bankpayment_status bps  on adv.row_id = bps._f_row_id                                                     
                                              
 where bps._f_Row_id=@document_Rowid and IsActive =1 and  bps._f_obj_id=472                        
  end                        
  else if @_f_obj_id=131                        
  begin                        
  select case when isnull(bcbnk.ACCNUMBER,'')='' or isnull(bcbnk.IFSC,'')='' then 0 else 1 end as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                                                                                      
 
     
     
        
          
            
               
               
                  
                    
                      
                          
                               
 ,( 'VP'+convert(varchar(20),br.row_id)+@rand)  as TransactionID                                                                                                                                                
 ,br.row_id as DocRowId                                                                                                                                            
 ,br.bill_number as DocId                                                                                                                                                
  ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'ICIC0000011' else isnull(bcbnk.IFSC,'') end  CREADITACC_IFSC                                                                                                                                
 , isnull(bcbnk.ACCNUMBER,'') CREADITACC                                                                                                                                                
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'TPA' else 'RGS' end TXNTYPE                                                                                                                                                
  ,vd.amount Amount                                                                                                                                                
  ,'Bill No  '+ br.bill_number Remark                                                                                                                                                 
  ,left(isnull(bd.note,'')+@code+ convert(varchar(20),br.bill_number) +' '+ isnull(bcbnk.ACCHOLDERNAME,''),80) as PAYEENAME                                                                                                                                    
  
    
      
        
          
            
 ,*                                                                                                                                                                                                                                 
  FROM TBL_BILL_RECEIPTS br                                                                               
  join TBL_BUS_CUST bc on bc.row_id = br.bill_for2bus_cust                                                                                                                          
  join tbl_bus_dept bd on bd.row_id=br.bill_createdfor2bus_dept                                                                                     
  join tbl_vmaster v on  isnull(v._f_obj_id,131)=131 and v. _f_row_id=br.row_id                                                                      
  join tbl_voucher_detail vd on vd.voucherdetail2vmaster=v.row_id                                                                                    
  and voucherdetail2ledgers=367200969  and vch_amt_type2app_elm=268435634         
    join  PARTY_BANKACC bcbnk on bcbnk.party_id=bc.new_master_row_id and ISDEF=1                                                                   
   join tbl_bankpayment_status bps  on br.bill_number = bps.document_id                                                                                        
                 
                                                                                                                             
                                     
 where bps._f_Row_id=@document_Rowid and IsActive =1 and  bps._f_obj_id=131                        
  end                        
 end                              
 else if(@CallType='ICICI_LHS_ADVANCE_PAYMENT')                                                                   
 begin                                                                                                 
 select case when isnull(bcbnk.ACCNUMBER,'')='' or isnull(bcbnk.IFSC,'')='' then 0 else 1 end as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                              
 , ( 'LH'+convert(varchar(20),lhsh.row_id)) as TransactionID  --TPTLADV                                                             
  ,lhsh.row_id as DocRowId                                                                                                               
 ,lhsh.lhs_no as DocId                                                                                                                                       
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'ICIC0000011' else isnull(bcbnk.IFSC,'') end  CREADITACC_IFSC                                                                                                   
 , isnull(bcbnk.ACCNUMBER,'') CREADITACC                                                                                                                                                
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'TPA' else 'RGS' end TXNTYPE                                                                                                                                             
  ,lhsc.amount Amount                                                                                                                                                
  ,'Lhs No '+lhsh.lhs_no  Remark                                                                                                                                                
  ,left(isnull(bd.note,'')+'LADV'+ convert(varchar(20),lhsh.lhs_no) +' '+ isnull(bcbnk.ACCHOLDERNAME,''),80) as PAYEENAME                                                                                                                                     
   
   
      
        
           
                                                                                                                                              
                                                                                                              
 from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                                 
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@BAD') and lhsc.amount > 0                                                                                                                                              
  
  join tbl_branch br on br.row_id=lhsh.lhs_org_br2branch                                                                                                                                    
 join TBL_M2M_M2M_BRNCH2DEPT dept on dept.row_id_12=br.row_id                      
 join tbl_bus_dept bd on   dept.row_id_102=bd.row_id                            
 join TBL_BUS_CUST bc on bc.row_id = lhsh.lhs_veh_vendor2bus_cust                                                                                                                                                   
  left outer join  PARTY_BANKACC bcbnk on bcbnk.party_id=bc.new_master_row_id and ISDEF=1                                           
               
  left outer join tbl_bankpayment_status bps  on lhsh.row_id = bps._f_row_id                                
                                                                                                                                                   
 where  bps.transaction_id is null and lhsh.row_id=@document_Rowid                             
   and isnull(lhsh.doc_approval_status2app_elm,0) =805308800                                   
    and isnull(lhsc.amount,0)>0                                 
                                    
  set @trans_id='LH'+@document_Rowid                                  
  exec LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS  @trans_id,@document_Rowid,46                                   
                                    
 end                         
 else if(@CallType='ICICI_LHS_DIESEL_ADVANCE')                            
  begin                                                                         
                                                                                                    
 select   1  as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                              
 , ( 'DLH'+convert(varchar(20),adv.row_id)) as TransactionID  --TPTLADV                                                                                       
  ,adv.row_id as DocRowId                                                                                                               
 ,lhsh.lhs_no as DocId                                                                                                                                       
 ,'HDFC0000240' as  CREADITACC_IFSC                                                                                                   
 , 'IOCLXPP1001653262' CREADITACC                                                                                                                                                
 ,'RGS'  TXNTYPE                                                                                                                                             
  ,lhsc.amount Amount                                                                                                                                                
  ,'Diesel adv against Lhs No '+lhsh.lhs_no  Remark                                                                                                                                                
  ,left(isnull(bd.note,'')+'LADV'+ convert(varchar(20),lhsh.lhs_no) + 'Indian Oil Corporation Ltd',80) as PAYEENAME                                                                                                                                           
  
    
     
                                                                                                                                              
                                                                                                              
 from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                                 
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@ADL') and lhsc.amount > 0                                                                                                                                              
  
  join tbl_branch br on br.row_id=lhsh.lhs_org_br2branch                         
  inner join tbl_ICICI_DIESEL_ADV adv on adv.lhs_row_id=lhsh.row_id                                           
 join TBL_M2M_M2M_BRNCH2DEPT dept on dept.row_id_12=br.row_id                                                                            
 join tbl_bus_dept bd on   dept.row_id_102=bd.row_id                                                      
 join TBL_BUS_CUST bc on bc.row_id = lhsh.lhs_veh_vendor2bus_cust                                       
                                            
  left outer join tbl_bankpayment_status bps  on adv.row_id = bps._f_row_id                                                                                      
                                                                                                                                                   
 where  bps.transaction_id is null and lhsh.row_id=@document_Rowid                             
   and isnull(lhsh.doc_approval_status2app_elm,0) =805308800                                   
      and isnull(lhsc.amount,0)>0                                 
  set @document_Rowid = (select top 1 row_id from tbl_ICICI_DIESEL_ADV where lhs_row_id=@document_Rowid )                                  
  set @trans_id='DLH'+@document_Rowid                          
  exec LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS  @trans_id,@document_Rowid,472                                   
                                    
 end                                      
                                     
 ELSE IF (@CallType = 'ICICI_LHS_ADVANCE_PAYMENT_SETDATA')                                    
    BEGIN                                    
                                   
      exec LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS  @transaction_id=@transactionId ,@_f_row_id=@document_Rowid,@_f_obj_id=@_f_obj_id,@payment_status=@paystatus,@otp_reacived=@OTP_Reacived,@payresponse_code=@payresponse,@utr_no=@UTR_NO,@REF_ID=@REF_ID,@Remark=@Remark,@MESSAGE=@MESSAGE                                                                                                                  
    END                                                          
                                                                                                 
                                                                                                                                           
else if(@CallType='ICICI_BILL_PAYMENT')                                                                                                 
 begin                                                                                                                                        
    set @code ='LBLH' ;                                                         
 if (  exists (select * from tbl_bill_receipts where row_id=@document_Rowid and _f_obj_id <> 46))                                                                                                                                          
 begin                                                                                              
 set @code ='IPAY';                                                                                                       
 end                                                                                         
                                                                                                                                                   
 select case when isnull(bcbnk.ACCNUMBER,'')='' or isnull(bcbnk.IFSC,'')='' then 0 else 1 end as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                                                                                       
  
    
      
        
          
            
              
                
                  
                    
                     
                         
                               
 ,( 'VP'+convert(varchar(20),br.row_id))  as TransactionID                                         
 ,br.row_id as DocRowId                                                            
 ,br.bill_number as DocId                                     
  ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'ICIC0000011' else isnull(bcbnk.IFSC,'') end  CREADITACC_IFSC                                                                 
 , isnull(bcbnk.ACCNUMBER,'') CREADITACC                                              
 ,case when isnull(bcbnk.IFSC,'') like 'ICIC%' then 'TPA' else 'RGS' end TXNTYPE                                                                                                                                                
  ,vd.amount Amount                                                                                                                 
  ,'Bill No  '+ br.bill_number Remark                                                                                                                                                 
  ,left(isnull(bd.note,'')+@code+ convert(varchar(20),br.bill_number) +' '+ isnull(bcbnk.ACCHOLDERNAME,''),80) as PAYEENAME                                                                                                                                   
  
    
      
        
           
           
             
 ,*                                                                                                                        
  FROM TBL_BILL_RECEIPTS br                                       
  join TBL_BUS_CUST bc on bc.row_id = br.bill_for2bus_cust                                                        
  join tbl_bus_dept bd on bd.row_id=br.bill_createdfor2bus_dept                                                      
  join tbl_vmaster v on  isnull(v._f_obj_id,131)=131 and v. _f_row_id=br.row_id                                                                      
  join tbl_voucher_detail vd on vd.voucherdetail2vmaster=v.row_id                                                                                             
  and voucherdetail2ledgers=367200969  and vch_amt_type2app_elm=268435634                                                                                                                             
   left outer join  PARTY_BANKACC bcbnk on bcbnk.party_id=bc.new_master_row_id and ISDEF=1                                                                                                       
  left outer join tbl_bankpayment_status bps  on br.bill_number = bps.document_id                                                                                         
                                                                                        
 WHERE vd.amount > 0 and  bps.transaction_id is null and br.row_id = @document_Rowid                                                                               
  and isnull(br.doc_approval_status2app_elm,0) =805308800                                    
                                    
                                   
  set @trans_id='VP'+@document_Rowid                                  
  exec LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS  @trans_id,@document_Rowid,131                                   
                                     
 end                                                                                                                              
                                   
 ELSE IF (@CallType = 'ICICI_BILL_PAYMENT_SETDATA')                                                                         
    BEGIN                                                                                                                                                          
                                       
      exec LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS  @transaction_id=@transactionId ,@_f_row_id=@document_Rowid,@_f_obj_id=131,@payment_status=@paystatus,@otp_reacived=@OTP_Reacived,@payresponse_code=@payresponse,@utr_no=@UTR_NO,@REF_ID=@REF_ID,@Remark=@Remark, 
  
    
      
        
          
                         
                
                  
                    
                      
                        
                          
      
@MESSAGE=@MESSAGE                                                                                                                                          
                                                                              
    END                                   
                                  
 else if(@CallType='ICICI_SALARY_PAYMENT')                                                                                      
   begin                                                                                           
   set @rand_no  ='SALARY';                                                                                                     
 select case when isnull(l.Bank_Account_No,'')='' or isnull(l.Bank_IFSC_Code,'')='' then 0 else 1 end as IsValid,' IFSC code or DEBIT ACC not found ' as Message                                                                                               
  
    
     
         
          
            
              
                
                  
                    
                      
                       
 , ( @rand_no+convert(varchar(20),l.row_id)) as TransactionID  --TPTLADV                                                                                            
  ,l.row_id as DocRowId                                                                                                                                                
 ,  l.row_id as DocId                                                                                     
 ,case when isnull(l.Bank_IFSC_Code,'') like 'ICIC%' then 'ICIC0000011' else isnull(l.Bank_IFSC_Code,'') end  CREADITACC_IFSC                                                                                                                                  
  
    
      
        
          
            
              
 , isnull(l.Bank_Account_No,'') CREADITACC                                                                                                                                                
 ,case when isnull(l.Bank_IFSC_Code,'') like 'ICIC%' then 'TPA' else 'RGS' end TXNTYPE                                                                                                  
  ,round(l.Net_Payable,2) Amount                                                                                                                                        
  ,'Salary of Employee Code '+isnull(l.Employee_Code,'') + ' of Month ' +  DATENAME(MONTH, GETDATE()) + ' ' + CAST(YEAR(GETDATE()) AS VARCHAR) as  Remark                                                                                                      
  
    
      
        
                              
  , left('SALIPAY'+ UPPER(l.Month_Name)+ convert(nvarchar,l.Year_Name)+isnull(l.Employee_Code,''),80) as PAYEENAME                             
                                                                                    
 from TBL_SALARY_HEAD l  WITH (NOLOCK)          
 INNER JOIN Bon_oct D ON D.Row_id = L.Row_id                                        
inner join tbl_bus_cust cust  WITH (NOLOCK)on cust.row_id=l.Employee_Row_id                                                                                   
  left outer join tbl_bankpayment_status bps  WITH (NOLOCK) on D.row_id = bps._f_row_id and  bps._f_obj_id=467                                                                                                                                               
                                                                                          
 where   bps.transaction_id is null --and l.row_id=@document_Rowid                        
                                                                                                                                           
         and         
   D.salarytype='Bonus_Oct'  --and   --SalaryType='Bonus_Yearly'   AND   
   AND D.Employee_Code NOT IN ('L5325','L4248','L5333','l5598','l5851','l5789','L4086','L5822')        
           
    --  l.employee_code   in ('L5619')                                             
 -- and l.Row_id not in (select  _f_row_id from tbl_bankpayment_status with (nolock) where _f_obj_id =467)                                          
                        
                                                                                                         
 end                                   
                                    
  ELSE IF (@CallType = 'ICICI_SALARY_PAYMENT_SETDATA')                                                                                                                        
    BEGIN                                                                                                                               
        DECLARE @flag2 INT;                                                                                                      
  declare @row_id int = (select replace(@transactionId,'SALARY',''))                                                                                                                          
        SET @flag2 = (SELECT COUNT(transaction_id) FROM tbl_bankpayment_status WITH (NOLOCK) WHERE transaction_id = @transactionId);                                                                                                                          
   
    
     
         
          
            
              
                
                  
                    
                     
                         
                          
                            
                              
                           
                                                                                                                                                          
        IF @flag2 = 1                                                                                                                                                          
        BEGIN                                                                                                                      
            SET @STATUS = (SELECT payment_status FROM tbl_bankpayment_status WHERE document_id = @doc_id);                                                                                  
                                       
             IF (@STATUS IS NULL OR @STATUS != 'SUCCESS')                                                                                                                                                       
            BEGIN                                                                                        
                IF @RespType = 'OTPTRANS'                                                  
                BEGIN                                                                                                                                                          
                    UPDATE tbl_bankpayment_status                                                                                                        
  SET payment_status = @paystatus,                                                              
                        otp_reacived = @OTP_Reacived,                                                                                                  
                  payresponse_code = @payresponse,                                                       
                        amount = CASE WHEN @amount > 0 THEN @amount ELSE amount END,                                                                                                                           
       UTR_NO = CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO <> '' THEN @UTR_NO ELSE UTR_NO END,                                                                             
                        REF_ID = CASE WHEN @REF_ID IS NOT NULL AND @REF_ID <> '' THEN @REF_ID ELSE REF_ID END,                                                                
                        document_id = CASE WHEN @doc_id IS NOT NULL AND @doc_id <> '' THEN @doc_id ELSE document_id END,                                                                                                                                      
   
    
      
      
          
            
              
                
                 
                    
                        Modified_date = GETDATE(),                                                                                         
                        Remark = @Remark,                                                                                                                          
  [MESSAGE] = @MESSAGE                                                                
                    WHERE transaction_id = @transactionId;                                                                                                                                                      
                                                            
                                                                                                                                                       
             END                                                                                                 
                                    
  IF @RespType = 'REINITIATED'                                                                                                                             
                BEGIN                                                                                                                                                          
                   UPDATE tbl_bankpayment_status                                                                                                         
                    SET payment_status = @paystatus,                                                                                                 
   payresponse_code = @payresponse,                                                                                                                                                 
              UTR_NO = CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO <> '' THEN @UTR_NO ELSE UTR_NO END,                                                                                                                                  
                        Modified_date = GETDATE(),                                                                                              
    Remark = @Remark,                                                                                                                                                          
                        [MESSAGE] = @MESSAGE                       
                    WHERE transaction_id = @transactionId;                                                                                                                                                 
                                                                                  
                                                          
                                                                                                                                                                   
        SELECT    @_f_row_id = _f_row_id, @_f_obj_id = _f_obj_id                                                                                                                                                 
                    FROM  tbl_bankpayment_status WITH (NOLOCK) WHERE transaction_id = @transactionId;                                                                              
                                                                                                        
        UPDATE tbl_vmaster    SET  chqno = CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO <> '' THEN @UTR_NO ELSE chqno END                             
   WHERE  _f_row_id = @_f_row_id AND _f_obj_id = @_f_obj_id;                                                        
                END                                                                                       
            END                      
        END                                                                                                                     
        ELSE                                   
BEGIN                                                                
  --payment_status                                                                                                                           
    if (@paystatus != 'FAILURE' and @payresponse != 'FAILURE')                                                                                    
    begin                                                                                
        SELECT @_f_row_id = row_id, @_f_obj_id = 467           
   from TBL_SALARY_HEAD where row_id=@row_id                                                                                                                 
                                                               
                                                                                           
            INSERT INTO tbl_bankpayment_status (transaction_id,document_id,amount,payment_status,payresponse_code,created_date,                                                                                                                               
  
    
      
        
           
           
              
                
                  
                    
                       
                        
                          
                 _f_row_id,_f_obj_id,otp_reacived,Modified_date,Remark,[MESSAGE],UTR_NO,REF_ID)                                               
            VALUES (@transactionId,@doc_id,@amount,@paystatus,@payresponse,GETDATE(),                                                                                                   
                    @_f_row_id,@_f_obj_id,@OTP_Reacived,GETDATE(),@Remark,@MESSAGE,@UTR_NO ,@REF_ID);                                                                                                                                                     
                                                                                                                                                  
  UPDATE tbl_vmaster    SET  chqno = CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO <> '' THEN @UTR_NO ELSE chqno END                                                            
                    WHERE  _f_row_id = @_f_row_id AND _f_obj_id = @_f_obj_id and  vmaster2vouchertype=268435457 ;                                                                                                                                              
  
        END                                                                                        
                                                                                              
                                                                                                  
 end                                                                                                                                                
        SELECT *        FROM tbl_bankpayment_status        WHERE document_id = @doc_id;                                                                                                       
    END                         
                                  
else if(@CallType='InsertApiLog')                                                                   
 begin                                                                                                                                      
 insert into TBL_API_CALL_LOG(lr_id,api_request,api_response,status,exception_msg,create_dt,document_id,document_row_id,document_key)                                                             
 select  @doc_id,@api_request,@api_response,1,'',getdate() ,@doc_id ,@document_Rowid  ,@document_key                                   
                                   
 if @document_key !='GETMISSINGUTR'and @document_key !='GETMISSINGUTR_LHS' and @document_key !='GETMISSINGUTR_VP' and @document_key !='TRANSACTION_INQUIRY'        
 begin                                  
  insert into TBL_BANK_API_CALL_LOG(lr_id,api_request,api_response,status,exception_msg,create_dt,document_id,document_row_id,document_key)                                   
        
          
           
              
                
                   
 select  @doc_id,@api_request,@api_response,1,'',getdate() ,@doc_id ,@document_Rowid  ,@document_key                                   
                                 
 declare @refid nvarchar(500) , @payment_status nvarchar(500), @payresponse_code nvarchar(500)             
                                
 select @refid= JSON_VALUE(api_response, '$.REQID')                                 
FROM tbl_bank_api_call_log l                                 
inner join tbl_bankpayment_status b on l.document_row_id = b.transaction_id                                
where l.document_row_id = @document_Rowid              
            
select @payment_status= JSON_VALUE(api_response, '$.STATUS')                                 
FROM tbl_bank_api_call_log l                                 
inner join tbl_bankpayment_status b on l.document_row_id = b.transaction_id                                
where l.document_row_id = @document_Rowid                               
             
                
 select @payresponse_code= JSON_VALUE(api_response, '$.RESPONSE')                                 
FROM tbl_bank_api_call_log l              
inner join tbl_bankpayment_status b on l.document_row_id = b.transaction_id                                
where l.document_row_id = @document_Rowid                             
update tbl_bankpayment_status                                 
set ref_id=@refid,payment_status=@payment_status,payresponse_code=@payresponse_code where transaction_id=@document_Rowid and isnull(ref_id,'') =''                                 
 end                                
                               
                              
 end                                   
                                   
 else   IF (@CallType = 'GETDATAfrTinquiry')                                                                                                             
    BEGIN              
             
            
                                                                                            
    SELECT * FROM tbl_bankpayment_status                                                                                                                                                           
        WHERE (payment_status IS NULL                                                                                         
             OR payment_status not in ('SUCCESS' ,'REJECTED','FAILURE','REVERSED','RECALLED')                                                                                                                                                      
             OR payment_status = ''                                  
    )              
 and  isnull(isActive,1) =1    
  
     
   order by payment_status asc                                  
                                     
                                     
     ;                                                                                                                                                 
    END                                                          
 else IF (@CallType = 'GETDATAFinalInquiry')                                                                                                             
    BEGIN                                   
     SELECT *                                                         
FROM tbl_bankpayment_status                            
WHERE                                                         
    ISNULL(Final_Trans_Status, '') NOT IN ('Amount credited to Beneficiary.', 'Paid')                                                        
    AND created_date >= '2025-07-15'                                                        
AND ISNULL(utr_no, '') <> ''                                                                            
                                                                                          
     ;                  
    END                                                          
                                                        
                                                        
 else IF (@CallType = 'FinalStausUpdate')                                                                                                             
    BEGIN                                                         
 if @UTR_NO not like 'ICICN%'                                 
 begin                                                                  
   set @paystatus='Paid'                                                                   
   end                                                                                       
   update tbl_bankpayment_status set Final_Trans_Status=@paystatus                                    
        WHERE                                                         
       utr_no=@UTR_NO                                                         
    if @paystatus= 'Amount credited to Beneficiary.' or @paystatus='Paid'                                                        
    begin                                                        
    declare @row_id_post int,@obj_id int                                                        
    set @row_id_post=(select top 1 _f_row_id from tbl_bankpayment_status where utr_no=@UTR_NO  )                               
    set @obj_id=(select top 1 _f_obj_id from tbl_bankpayment_status where utr_no=@UTR_NO  )                                                        
    if @obj_id=46                                                        
begin                                                        
     exec LGT_SP_LHS_VERIFY_AUTOPOST_BANK_ADV_VCH @row_id_post                                                        
                                                            
    end                                                        
    --else if @obj_id=131                                                        
    --begin                                                        
    -- exec SP_VP_AUTOPOST_BANK_VCH @row_id_post                                                        
                                                            
    --end                                                        
     if @obj_id=467                                                        
    begin                                                        
     exec LGT_SP_SALARY_ACC_PASTING  @row_id_post                                                         
                                    
    end                           
 else if @obj_id=472                                                        
    begin                                                        
     exec LGT_SP_ICICI_DIESEL_ADV_POSTING  @row_id_post                                
                                    
    end                                                      
    end                                                                                                                                             
     ;                                                  
    END                                                                                                                                                     
    ELSE IF (@CallType = 'GETDATA')                                                                                                  
    BEGIN                                                                                                    
 select  IFSC_code icicIFSC   , 'Account_no' icicCREDITACC                         
 --, Account_no icicCREDITACC                                                                                                                                               
  , bps.*                                                                              
  FROM TBL_BILL_RECEIPTS br                                                                                                         
  join TBL_BUS_CUST bc on bc.row_id = br.bill_for2bus_cust                                                                                                 
                                                          
  left outer join   tbl_bankpayment_status bps                                                                                      
   on br.bill_number = bps.document_id                                                                                                                                                        
            WHERE bill_number = @doc_id                                                                                        
                                                                                                              
                                                                     
                                                                                                                                                  
    END                                                       
                                                                                     
        SELECT * FROM tbl_bankpayment_status WHERE document_id = @doc_id;                                                                                                     
                                                                                                                                                 
END; 

--declare @AuthorizeStatus int = dbo.rwf_fn_getAppListElmRowId('DOC_AUTHORIZE_STATUS','DOC_AUTHORIZED');             
--select @AuthorizeStatus
--select * from TBL_APP_LIST_ELM where  row_id=268435634list_elm2app_list=805306576
--select * from TBL_APP_LIST where row_id=268435503
--declare @BillReceiptCredit int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');             
