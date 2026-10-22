   
   if exists(select 1 from sys.objects where lower(name) = 'LGT_USP_UPIPOSTING' and type = 'P')
begin
   drop procedure LGT_USP_UPIPOSTING;
end

go
CREATE procedure LGT_USP_UPIPOSTING                         
-- USP_UPIPOSTING 'MRNLR00574','270197471',131                        
   @transactionId nvarchar(50),                                          
 @Transaction_row_id int,                         
 @_f_obj_id int                           
as                        
begin               
   -- Declare variables for error handling              
    DECLARE @ErrorMessage NVARCHAR(4000);              
    DECLARE @ErrorSeverity INT;              
    DECLARE @ErrorState INT;              
              
    -- Start the transaction              
    BEGIN TRY              
        BEGIN TRANSACTION;                      
 BEGIN                                       
    declare  @XmlData XML;                       
 set @XmlData=(select xml_dataforPosting from tbl_payment_status  WHERE transaction_id = @transactionId);                        
                              
    declare @series_id_numsch varchar(20) ,@vmaster_row_id  varchar(20) ,@branchrow_id  varchar(20) ,@utr_no  varchar(100)                       
     ,@voucher_remark   varchar(max)                        
    ,@Doctyperow_id  varchar(20),@val varchar(max),@pay_no_numsch varchar(20)                        
     DECLARE @branchCode2 as VARCHAR(10)   , @CHAL_FOR2BUS_CUST as varchar(50), @intFlag int,@totcnt int,@row_id int                                                                               
                DECLARE @v_amount varchar(255),                                                                                                                                                                                    
                   @VOUCHERDETAIL2LEDGERS varchar(255),                                                           
                   @VCH_AMT_TYPE2APP_ELM varchar(255),                                                                                                                                                                                      
                 @voucher_detail_row_id varchar(255)                                                                                                                                                                                          
                 DECLARe @tmpref TABLE  (id bigint identity(1,1)  ,amount nvarchar(30), referencedate varchar(30),                        
      referenceid varchar(255),REF_BRANCH2BRANCH varchar(255), REF_TYPE2APP_ELM  varchar(30),AMT_TYPE2APP_ELM  varchar(30))                        
     DECLARE @refintFlag as int,  @reftotcnt as int,     @startCode2 as varchar(10) ,  @refrow_id as varchar(20)                               
               
 SELECT @utr_no=UTR_NO FROM tbl_payment_status WHERE transaction_id = @transactionId;              
              
  if (@_f_obj_id=122  and not exists(select row_id from tbl_vmaster where (_f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id and vmaster2vouchertype=(select row_id from tbl_vouchertype where vt_id=1))))                       
  begin                   
  -- Challen_head posting from cash invoice                   
if LEN(CONVERT(nvarchar(max), @XmlData)) > 0                  
    begin      
                
  DECLARE @chal_rowid varchar(50), @billreceiptrowid varchar(50)     
  set @chal_rowid = @Transaction_row_id         
  select @billreceiptrowid=row_id from  TBL_BILL_RECEIPTS where _f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id     
             
DECLARE @recdetrow_id varchar(255)                                                                                                                                                          
EXEC sp_CreateRowID 1,126, @recdetrow_id output     
          
INSERT INTO [dbo].tbl_BILL_CHALLANS_DET ([row_id],amount,balance,tds,recd_amt                                 
,excess_amt,bill_chal2challan ,bill_chal_det2bill_receipt                                                                            
)                 
SELECT @recdetrow_id ,                                                                                                          
x.record.query('AMOUNT').value('.', 'varchar(255)') ,                                                                                                                                                                        
0, x.record.query('TDS').value('.', 'varchar(255)')                                                       
,x.record.query('RECD_AMT').value('.', 'varchar(255)')                                                                                   
,0,@chal_rowid ,@billreceiptrowid                                                                                                                                          
from @xmldata.nodes('BILLCHALLEN_DET') as x(record)     
                     
                                                                                                                            
       SET @vmaster_row_id=''                                                                                                                           
                                                                                                                                    
          exec dbo.sp_CreateRowID 1, 133,@vmaster_row_id output                                                                                                                                                                                          
                                                                               
       SELECT @Doctyperow_id=row_id  FROM TBL_APP_LIST_ELM WHERE elm_ref ='CREDITINVOICE'                                          
                                                            
            set @val=''                                                          
            set @val='/VMASTERINSERT[1]/VMASTER2BRANCH[1]'                                                                     
            EXECUTE [dbo].[Xpath] @XmlData,@val, @branchrow_id output                                          
                                                                      
                                                                                                                                                                       
   SELECT @branchCode2=branch_id FROM TBL_branch where row_id= @branchrow_id                                                                                                                     
   SET @startCode2='24'+@branchCode2                                                                                                                                                   
                                              
    exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode2,@series_id_numsch output                                                                                                                            
  
 SET @CHAL_FOR2BUS_CUST = ( select cust_name from TBL_BUS_CUST where row_id=( SELECT chal_for2bus_cust FROM TBL_CHALLEN_HEAD_SALES WHERE challen_id=@transactionId    ))                                                                                  
  
SET @voucher_remark='Mode of payment-“UPI”'+'CASH INV. NO.- '+isnull(@transactionId,'') +',  RECD. FROM:- '+isnull(@CHAL_FOR2BUS_CUST,'')  +' , '+  +' , '+' AGAINST GC NO.'                                               
   --@voucher_remark=isnull(@voucher_remark,'')            
 INSERT INTO TBL_VMASTER( ROW_ID ,IS_EDIT ,CREATE_DATE ,VCH_REMARKS ,DOC_NUM ,VCH_DATE ,VCH_BELONGS2FIN_YEAR ,VCH_CREATEDBY2USER ,VCH_CREATEDFOR2BUS_ACC                                                                                                 
,VMASTER2BUSDEPT ,VMASTER2BRANCH ,VMASTER2VOUCHERTYPE ,VCH_STATUS2APP_ELM ,VCH_DOC_TYPE2APP_ELM ,                                      
  _F_ROW_ID ,_F_OBJ_ID ,SERIES_ID,chqno,chqdate )                                                                                                                                                                  
      SELECT @vmaster_row_id,                                                                                          
     x.record.query('IS_EDIT').value('.','varchar(255)') ,                                                                                                                         
     GETDATE() ,                                                                                                                            
     isnull(@voucher_remark,'') + x.record.query('VCH_REMARKS').value('.','varchar(255)') ,                                                    
     x.record.query('DOC_NUM').value('.','varchar(255)') ,                                                                                                           
     CONVERT(date, GETDATE()),                                                              
     x.record.query('VCH_BELONGS2FIN_YEAR').value('.','varchar(255)') ,                                               
     x.record.query('VCH_CREATEDBY2USER').value('.','varchar(255)') ,                                                                                                                                                                          
     x.record.query('VCH_CREATEDFOR2BUS_ACC').value('.','varchar(255)') ,                                                                                                                                           
     x.record.query('VMASTER2BUSDEPT').value('.','varchar(255)') ,                                                           
     x.record.query('VMASTER2BRANCH').value('.','varchar(255)') ,                                                                             
     x.record.query('VMASTER2VOUCHERTYPE').value('.','varchar(255)') ,                                                                
     x.record.query('VCH_STATUS2APP_ELM').value('.','varchar(255)') ,                     
     x.record.query('VCH_DOC_TYPE2APP_ELM').value('.','varchar(255)') ,@Transaction_row_id  ,@_f_obj_id,@series_id_numsch ,                        
  @utr_no,-- @transactionId,                                                                
      CONVERT(date, GETDATE())                                       
                                        
        from @xmldata.nodes('VMASTERINSERT') as x(record)                                                                                                                                                                            
                                          
  update TBL_BILL_RECEIPTS               
  set chq_dt=CONVERT(date,GETDATE()),              
  chq_no=@utr_no              
   where _f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id                      
              
 --to maintain log if voucher posted or not                     
 update tbl_payment_status set modified_date=getdate(),vmaster_row_id=@vmaster_row_id              
  where _f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id               
                  
  -- declare @intFlag int,@totcnt int,@row_id int                        
       SET @intFlag = 1                                                                                                                      
            SET @totcnt=0                                
   SELECT @totcnt =@XmlData.value('count(/VDETAILINSERT/AMOUNT)', 'int')                                                         
    WHILE (@intFlag <=@totcnt)                                                        
       BEGIN                                                   
       --           DECLARE @v_amount varchar(255),                                                                                                                                                       
       --            @VOUCHERDETAIL2LEDGERS varchar(255),                                                           
       --            @VCH_AMT_TYPE2APP_ELM varchar(255),                                                                                                                                                                                      
       --          @voucher_detail_row_id varchar(255)                                                                                                                                                                                          
                                                                    
                 SET  @row_id =''                                                                                                                                                         
             SET @voucher_detail_row_id=''                                                                                                                                                                                          
EXEC [dbo].sp_CreateRowID 1,134, @voucher_detail_row_id output                                                                                                                                                                                            
                  SET @v_amount =''                                                                      
                  SET  @VOUCHERDETAIL2LEDGERS =''                                                                                                                                          
                  SET  @VCH_AMT_TYPE2APP_ELM =''                                               
                           
                     SET @val =''                                                                                                                             
                                                                                                  
              set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/AMOUNT[1]'                                                                                                           
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @v_amount output                                                                                            
                     set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VOUCHERDETAIL2LEDGERS[1]'                                                                      
                                  
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VOUCHERDETAIL2LEDGERS output                                                                                                       
                     set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VCH_AMT_TYPE2APP_ELM[1]'                                                                                                                                             
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VCH_AMT_TYPE2APP_ELM output                                                   
                                                                                                                                
                           Insert INTO tbl_voucher_detail ( row_id ,amount ,VOUCHERDETAIL2LEDGERS ,VOUCHERDETAIL2VMASTER ,VCH_AMT_TYPE2APP_ELM ) VALUES                                          
                       (@voucher_detail_row_id ,@v_amount,@VOUCHERDETAIL2LEDGERS, @vmaster_row_id ,@VCH_AMT_TYPE2APP_ELM )                                                                
      
                          IF (SELECT @xmldata.exist('(//REFERENCE)'))=1                                                                                                        
              BEGIN                                                                                                                                                         
     --  DECLARe @tmpref TABLE (id bigint identity(1,1)  ,amount nvarchar(30), referencedate varchar(30), referenceid varchar(255),REF_BRANCH2BRANCH varchar(255), REF_TYPE2APP_ELM  varchar(30),AMT_TYPE2APP_ELM  varchar(30))                               
  
     delete from @tmpref                                                                                                                       
    insert into @tmpref ( amount, referencedate, referenceid,REF_BRANCH2BRANCH,REF_TYPE2APP_ELM,AMT_TYPE2APP_ELM)                                                                                                                                              
   select   x.record.query('AMOUNT').value('.', 'varchar(255)'),                                                                                                                                    
       x.record.query('REFERENCEDATE').value('.', 'varchar(255)'),                                                                                                                                                                                     
       x.record.query('REFERENCEID').value('.','varchar(255)'),                                                                                                                                    
       x.record.query('REF_BRANCH2BRANCH').value('.', 'varchar(255)'),                                                   
       x.record.query('REF_TYPE2APP_ELM').value('.', 'varchar(255)'),                                                                                                                                   
       x.record.query('AMT_TYPE2APP_ELM').value('.','varchar(255)')                                                                                                                                     
    from @xmldata.nodes('REFERENCE') as x(record) WHERE x.record.query('PR_LEDGER_ID').value('.','varchar(255)') =  @VOUCHERDETAIL2LEDGERS                                                     
                                            
       -- DECLARE @refintFlag as int,  @reftotcnt as int                                                                 
                                                                                                   
        SET @refintFlag = 1                                
                    SET @reftotcnt=0                                                                                                                                                                                            
        SELECT @reftotcnt =count(*) from @tmpref                                                                                                                  
                                                      
             WHILE (@refintFlag <=@reftotcnt)                                                                  
      BEGIN                                                           
                                   -- DECLARE  @refrow_id as varchar(20)                                                                                                                                           
                                    SET @refrow_id=''                                                                             
                                    EXEC [dbo].sp_CreateRowID 1,136, @refrow_id output                                                                                                                                                                         
  
     INSERT INTO  [dbo].[TBL_REFERENCE ]  ( [row_id],  [amount],  [referenceid],     referencedate,     ref_vch_no2voucherdetail,  ref_branch2branch,ref_type2app_elm, amt_type2app_elm)                                                                                     
  VALUES    (    @refrow_id,  ( select amount from @tmpref where id =@refintFlag  ),  isnull((select referenceid  from @tmpref where id =@refintFlag),@transactionId)       ,                                                  
               (select referencedate  from @tmpref where id =@refintFlag),   @voucher_detail_row_id, (select REF_BRANCH2BRANCH  from @tmpref where id =@refintFlag),                                                                                                                           
             (select REF_TYPE2APP_ELM  from @tmpref where id =@refintFlag),(select AMT_TYPE2APP_ELM from @tmpref where id =@refintFlag) )                                                                      
                                                                      
            SET @refintFlag=@refintFlag+1    
       END                                                                                                            
     END                                                                                                       
       SET @intFlag=@intFlag+1           
                END                            
                        
      end                  
   else                     
   begin                  
-- Posting for Auto Cash inv from LR                 
  declare @LR_Row_id varchar(150);                  
 set @LR_Row_id=(Select top 1 lc.lr_chrg_item2lr_head from TBL_CHALLEN_HEAD_SALES ch                   
inner join  TBL_LR_CHARGES lc on lc.lr_chrg_challan2challen=ch.row_id                                       
 Where ch.row_id=@Transaction_row_id                  
  and  lr_chrg_bp2app_elm=268435565 And isnull(lr_chrg_challan2challen,'') !='');                  
                  
  if (not exists(select row_id from tbl_vmaster where (_f_row_id=@LR_Row_id and _f_obj_id=20)))                 
  begin                 
  -- exec   usp_createlrsalepostingfromLR  @LR_Row_id,@transactionId, '' ;                  
                
--   UPDATE tbl_lr_head                
--SET TransactionID = (SELECT UTR_NO FROM tbl_payment_status WHERE transaction_id = @transactionId)                
--WHERE row_id = @LR_Row_id;               
              
update tbl_vmaster set chqno=@utr_no where  _f_row_id =@LR_Row_id and _f_obj_id=20;              
              
-- to maintain log if voucher posted or not                    
               
 --set @vmaster_row_id=(select row_id from  tbl_vmaster with(nolock)  where  _f_row_id =@LR_Row_id and _f_obj_id=20 )              
 --update tbl_payment_status set modified_date=getdate(),vmaster_row_id=@vmaster_row_id              
 -- where _f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id               
                 
  end                   
                  
   end                  
    -- posting save end                     
    END                         
 --end  -- if @_f_obj_id=122 end                        
 else  if (not exists(select row_id from tbl_vmaster where (_f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id)))                              
 begin                
                       
                                                                                                                                            
       SET @vmaster_row_id=''                                                                                                                           
                                                                                                                                   
          exec dbo.sp_CreateRowID 1, 133,@vmaster_row_id output                                                                      
                                                                               
       SELECT @Doctyperow_id=row_id  FROM TBL_APP_LIST_ELM WHERE elm_ref ='CREDITINVOICE'                                          
                                         
            set @val=''                                                                                                                                                 
            set @val='/VMASTERINSERT[1]/VMASTER2BRANCH[1]'                                                                                                                                    
            EXECUTE [dbo].[Xpath] @XmlData,@val, @branchrow_id output                                          
                                                                                                                                             
                                                     
   SELECT @branchCode2=branch_id FROM TBL_branch where row_id= @branchrow_id                                                                                                                     
   SET @startCode2='24'+@branchCode2                                                                                                                   
                                                                                                                                                                   
    exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode2,@series_id_numsch output  
	

    SET @CHAL_FOR2BUS_CUST = ( select cust_name from tbl_bus_cust where row_id=(SELECT bill_for2bus_cust FROM TBL_BILL_RECEIPTS WHERE row_id=@Transaction_row_id   ))                                                         
      
	  SET @voucher_remark='PAY NO.- '+@transactionId +',  RECD. FROM:- '+@CHAL_FOR2BUS_CUST  +' , '+'Mode of payment-“UPI”'                                               
                                                                                                                                              
      INSERT INTO TBL_VMASTER( ROW_ID ,IS_EDIT ,CREATE_DATE ,VCH_REMARKS ,DOC_NUM ,VCH_DATE ,VCH_BELONGS2FIN_YEAR ,VCH_CREATEDBY2USER ,VCH_CREATEDFOR2BUS_ACC                                                                                                  
  
 ,VMASTER2BUSDEPT ,VMASTER2BRANCH ,VMASTER2VOUCHERTYPE ,VCH_STATUS2APP_ELM ,VCH_DOC_TYPE2APP_ELM ,                                      
  _F_ROW_ID ,_F_OBJ_ID ,SERIES_ID,chqno,chqdate )                                                                                                                                             
                                       
                                           
     SELECT @vmaster_row_id,                                                                                          
     x.record.query('IS_EDIT').value('.','varchar(255)') ,                                                                                                                         
     GETDATE() ,                                                                                            
     @voucher_remark + x.record.query('VCH_REMARKS').value('.','varchar(255)') ,                                                    
        @transactionId,                                                                                                     
      CONVERT(date,GETDATE()),                                                              
     x.record.query('VCH_BELONGS2FIN_YEAR').value('.','varchar(255)') ,                                               
     x.record.query('VCH_CREATEDBY2USER').value('.','varchar(255)') ,                                          
     x.record.query('VCH_CREATEDFOR2BUS_ACC').value('.','varchar(255)') ,                                                                                                                                           
     x.record.query('VMASTER2BUSDEPT').value('.','varchar(255)') ,                                                                                                                                               
     x.record.query('VMASTER2BRANCH').value('.','varchar(255)') ,                                                                                                                     
     x.record.query('VMASTER2VOUCHERTYPE').value('.','varchar(255)') ,                                                                
     x.record.query('VCH_STATUS2APP_ELM').value('.','varchar(255)') ,                                                                                                                                                                                       
     x.record.query('VCH_DOC_TYPE2APP_ELM').value('.','varchar(255)') ,@Transaction_row_id  ,@_f_obj_id,@series_id_numsch ,                        
  @utr_no --@transactionId                       
  , CONVERT(date,GETDATE())                      
  --TRY_CAST(x.record.query('CHQDATE').value('.','nvarchar(10)') AS date)                                  
                                        
                  from @xmldata.nodes('VMASTERINSERT') as x(record)                                                                                                                                          
                                          
        update TBL_BILL_RECEIPTS               
  set chq_dt=CONVERT(date,GETDATE()),chq_no=@utr_no              
   where row_id=@Transaction_row_id                 
                 
    --to maintain log if voucher posted or not                     
 update tbl_payment_status set modified_date=getdate(),vmaster_row_id=@vmaster_row_id              
  where _f_row_id=@Transaction_row_id and _f_obj_id=@_f_obj_id               
                      
     -- declare @intFlag int,@totcnt int,@row_id int                        
       SET @intFlag = 1                                                                                                                                                                  
            SET @totcnt=0                                
   SELECT @totcnt =@XmlData.value('count(/VDETAILINSERT/AMOUNT)', 'int')                                                         
    WHILE (@intFlag <=@totcnt)                                                                                                                                     
       BEGIN                                                   
                 -- DECLARE @v_amount varchar(255),                                                                                                                                                                                    
                 --  @VOUCHERDETAIL2LEDGERS varchar(255),                                                           
                 --  @VCH_AMT_TYPE2APP_ELM varchar(255),                                                                                                                                                                                      
                 --@voucher_detail_row_id varchar(255)                                                
                                                                    
                 SET  @row_id =''                                                                                                                           
             SET @voucher_detail_row_id=''                                                                                                                                                                                          
EXEC [dbo].sp_CreateRowID 1,134, @voucher_detail_row_id output                                          
                  SET @v_amount =''                                                                      
                  SET  @VOUCHERDETAIL2LEDGERS =''                                                                                                                         
                  SET  @VCH_AMT_TYPE2APP_ELM =''                                                        
                                                                                                            
                     SET @val =''                                                                                         
                                                                                                                     
          set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/AMOUNT[1]'                                                                                                           
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @v_amount output                                                                                                      
                     set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VOUCHERDETAIL2LEDGERS[1]'

                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VOUCHERDETAIL2LEDGERS output                                                                                                       
                     set @val='/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VCH_AMT_TYPE2APP_ELM[1]'                                                                                                                                             
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VCH_AMT_TYPE2APP_ELM output   

                                                                                                                           
                   Insert INTO tbl_voucher_detail ( row_id ,amount ,VOUCHERDETAIL2LEDGERS ,VOUCHERDETAIL2VMASTER ,VCH_AMT_TYPE2APP_ELM ) VALUES                                          
                       (@voucher_detail_row_id ,@v_amount,@VOUCHERDETAIL2LEDGERS, @vmaster_row_id ,@VCH_AMT_TYPE2APP_ELM )                                                                
                                                    
                          IF (SELECT @xmldata.exist('(//REFERENCE)'))=1                                                                                                        
            BEGIN                                                                                                                                                                              
      -- DECLARe @tmpref TABLE (id bigint identity(1,1)  ,amount nvarchar(30), referencedate varchar(30), referenceid varchar(255),REF_BRANCH2BRANCH varchar(255), REF_TYPE2APP_ELM  varchar(30),AMT_TYPE2APP_ELM  varchar(30))                                
         
                                                                                              
       delete from @tmpref                                                                                                                       
    insert into @tmpref ( amount, referencedate, referenceid,REF_BRANCH2BRANCH,REF_TYPE2APP_ELM,AMT_TYPE2APP_ELM)                                                                                  
                                         
    select   x.record.query('AMOUNT').value('.', 'varchar(255)'),                                                                                                                                    
       x.record.query('REFERENCEDATE').value('.', 'varchar(255)'),                                                                                                                                                              
       x.record.query('REFERENCEID').value('.','varchar(255)'),                                                                                     
       x.record.query('REF_BRANCH2BRANCH').value('.', 'varchar(255)'),                                                                                                                                                   
       x.record.query('REF_TYPE2APP_ELM').value('.', 'varchar(255)'),                                                                                          
       x.record.query('AMT_TYPE2APP_ELM').value('.','varchar(255)')                                                 
    from @xmldata.nodes('REFERENCE') as x(record) WHERE x.record.query('PR_LEDGER_ID').value('.','varchar(255)') =  @VOUCHERDETAIL2LEDGERS                                                     
                                            
      --  DECLARE @refintFlag as int,  @reftotcnt as int                                                                                                                                          
                   
        SET @refintFlag = 1                                                                                                            
                    SET @reftotcnt=0                                                                                                      
        SELECT @reftotcnt =count(*) from @tmpref                                                                                                                  
                                                                                   
             WHILE (@refintFlag <=@reftotcnt)                                                                  
      BEGIN                                                                                                                                                                              
                                   -- DECLARE  @refrow_id as varchar(20)                                                                                                                                           
                                    SET @refrow_id=''                                                                                                                                           
                                    EXEC [dbo].sp_CreateRowID 1,136, @refrow_id output   
             
                   INSERT INTO  [dbo].[TBL_REFERENCE ]     ( [row_id],    [amount],   [referenceid],   referencedate,  ref_vch_no2voucherdetail,  ref_branch2branch,ref_type2app_elm,amt_type2app_elm)                                                                                     
                  VALUES (   @refrow_id,                                                                                                                                                      
            ( select amount from @tmpref where id =@refintFlag  ),    isnull((select referenceid  from @tmpref where id =@refintFlag),@transactionId)       ,                                                                                                               
         (select referencedate  from @tmpref where id =@refintFlag),   @voucher_detail_row_id,   (select REF_BRANCH2BRANCH  from @tmpref where id =@refintFlag),   (select REF_TYPE2APP_ELM  from @tmpref where id =@refintFlag),                                                                                                  
          (select AMT_TYPE2APP_ELM from @tmpref where id =@refintFlag) )                                                                                                                         
                                                                      
            SET @refintFlag=@refintFlag+1                                                                   
       END                                                                                                            
     END                                                                                                                                         
       SET @intFlag=@intFlag+1                                                                                    
                END                            
    -- posting save end                        
                        
    END                        
 end                
   COMMIT TRANSACTION;              
    END TRY              
    BEGIN CATCH               
        SET @ErrorMessage = ERROR_MESSAGE();              
        SET @ErrorSeverity = ERROR_SEVERITY();              
        SET @ErrorState = ERROR_STATE();              
                 
        IF @@TRANCOUNT > 0              
        BEGIN              
            ROLLBACK TRANSACTION;              
        END              
                 
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);              
                 
    END CATCH                      
 end 