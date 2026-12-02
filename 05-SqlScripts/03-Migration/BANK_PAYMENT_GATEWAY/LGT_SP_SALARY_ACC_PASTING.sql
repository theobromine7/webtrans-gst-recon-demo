  if exists(select 1 from sys.objects where lower(name) = lower('LGT_SP_SALARY_ACC_PASTING') and type = 'P')
begin
   drop procedure LGT_SP_SALARY_ACC_PASTING;
end

go                 
  CREATE proc LGT_SP_SALARY_ACC_PASTING   --  SP_SALARY_ACC_PASTING 903518            
  @row_id int                
  as                
  begin                
                   
        declare    @VMASTER2VOUCHERTYPE varchar(20),                      
            @VCH_STATUS2APP_ELM varchar(20),                      
            @VCH_DOC_TYPE2APP_ELM varchar(20),                
   @vmaster_row_id int ,                
   @branchrow_id int,       
   @_f_row_id int,               
   @empcode varchar(500)                      
     set @_f_row_id = @row_id                             
  set @branchrow_id= (select top 1 salary2branch from tbl_salary_head where row_id=@row_id)                        
  SELECT @VMASTER2VOUCHERTYPE=row_id    FROM  TBL_VOUCHERTYPE  WHERE vt_id=2                      
  SELECT @VCH_STATUS2APP_ELM=row_id    FROM  TBL_APP_LIST_ELM   WHERE elm_ref='ACTIVE'                    
  set @empcode = (select top 1 Employee_Code from tbl_salary_head where  row_id=@row_id)                
                
  SET @vmaster_row_id=''                                                                        
                                                                                                                    
     exec dbo.sp_CreateRowID 1, 133,@vmaster_row_id output                                                                                                                                             
     declare @series_id_numsch varchar(20)                                                                                                                                                 
                                                                                                       
     DECLARE @vmastercode as varchar(20)                                                                                                                      
     ,@vcode as varchar(10)                                                                                                                     
     SELECT @vcode =branch_id from TBL_BRANCH where row_id =   @branchrow_id                         
     SET @vmastercode='16'+@vcode                                                                   
                                 
                                                                                                                           
                                    
     exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',@branchrow_id,'133','12','10','10',@vmastercode,@series_id_numsch output                                                                       
     DECLARE @voucher_remark as varchar(1000)   
  print @series_id_numsch                                                                                               
     SET @voucher_remark='salary of Employee.- '+@empcode  + ', '    + (select top 1 salaryPay_no from tbl_salary_head where row_id=@row_id)                                                                           
                                                              
              INSERT INTO TBL_VMASTER( ROW_ID ,IS_EDIT ,CREATE_DATE ,VCH_REMARKS ,DOC_NUM ,VCH_DATE ,VCH_BELONGS2FIN_YEAR ,VCH_CREATEDBY2USER ,VCH_CREATEDFOR2BUS_ACC                                 
                                      ,VMASTER2BUSDEPT ,VMASTER2BRANCH ,VMASTER2VOUCHERTYPE ,VCH_STATUS2APP_ELM ,VCH_DOC_TYPE2APP_ELM ,_F_ROW_ID ,_F_OBJ_ID ,SERIES_ID )                                                                                       
  
    
      
        
          
            
              
                              SELECT top 1 @vmaster_row_id,0, H.create_dt,@voucher_remark, @empcode,getdate() ,268435476,employee_row_id,268435482,                      
                              (select top 1 row_id_102 from tbl_m2m_m2m_brnch2dept where row_id_12=@branchrow_id),@branchrow_id,@VMASTER2VOUCHERTYPE,@VCH_STATUS2APP_ELM,null                      
                              ,H.row_id ,467,@series_id_numsch                      
                               FROM tbl_salary_head H  WHERE H.row_id=@row_id                 
                
          DECLARE @v_amount varchar(255),                                                     
      @VOUCHERDETAIL2LEDGERS varchar(255),                                                                                                                                   
      @VCH_AMT_TYPE2APP_ELM varchar(255),                                                   
      @voucher_detail_row_id varchar(255)                           
                                                                         --VOUCHER DETAIL insert                        
                       
                      
                                                                                                                                   
      SET @voucher_detail_row_id=''                                        
      EXEC [dbo].sp_CreateRowID 1,134, @voucher_detail_row_id output                       
                            
         SELECT @v_amount=isnull(SUM(net_payable),0) from tbl_salary_head where  row_id=@row_id                        
         set @VOUCHERDETAIL2LEDGERS= (select row_id  from tbl_ledgers WHERE row_id=(select bus_cust_ledger2ledgers from tbl_bus_cust where row_id= (select top 1 employee_row_id from tbl_salary_head where row_id=@row_id)))          
        SELECT @VCH_AMT_TYPE2APP_ELM =row_id  FROM  TBL_APP_LIST_ELM WHERE elm_ref='DEBIT'                
                      
      Insert INTO tbl_voucher_detail ( row_id ,amount ,VOUCHERDETAIL2LEDGERS ,VOUCHERDETAIL2VMASTER ,VCH_AMT_TYPE2APP_ELM ) VALUES                         
      (@voucher_detail_row_id ,@v_amount,@VOUCHERDETAIL2LEDGERS, @vmaster_row_id ,@VCH_AMT_TYPE2APP_ELM )                      
                                              
       SELECT @VCH_AMT_TYPE2APP_ELM =row_id  FROM  TBL_APP_LIST_ELM WHERE elm_ref='CREDIT'                                                                                                      
                                                                                                     
                  SET  @row_id =''                       
                  SET @VOUCHERDETAIL2LEDGERS=''                                                                                                                                          
                  SET @voucher_detail_row_id=''                                        
                  EXEC [dbo].sp_CreateRowID 1,134, @voucher_detail_row_id output                                                                                                                                               
                                                                                                                                              
      SET  @VOUCHERDETAIL2LEDGERS =''                                                                                                                                               
                         
                            
     SELECT @VOUCHERDETAIL2LEDGERS=367200969          
                                                                                                                                        
     Insert INTO tbl_voucher_detail ( row_id ,amount ,VOUCHERDETAIL2LEDGERS ,VOUCHERDETAIL2VMASTER ,VCH_AMT_TYPE2APP_ELM ) VALUES                         
     (@voucher_detail_row_id ,@v_amount,@VOUCHERDETAIL2LEDGERS, @vmaster_row_id ,@VCH_AMT_TYPE2APP_ELM )                            
              
update v         
set v.chqno=b.utr_no        
from tbl_vmaster  v        
inner join tbl_bankpayment_status b  on b._f_row_id=v._f_row_id and b._f_obj_id=467  and v._f_obj_id = 467        
and v.vmaster2vouchertype=268435457        
where v._f_row_id=@_f_row_id   and v._f_obj_id = 467        
    end