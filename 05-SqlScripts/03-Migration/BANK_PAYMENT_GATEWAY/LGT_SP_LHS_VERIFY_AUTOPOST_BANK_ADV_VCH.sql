   if exists(select 1 from sys.objects where lower(name) = lower('LGT_SP_LHS_VERIFY_AUTOPOST_BANK_ADV_VCH') and type = 'P')
begin
   drop procedure LGT_SP_LHS_VERIFY_AUTOPOST_BANK_ADV_VCH;
end

go
CREATE proc LGT_SP_LHS_VERIFY_AUTOPOST_BANK_ADV_VCH -- SP_LHS_VERIFY_AUTOPOST_BANK_ADV_VCH  268738695                          
@lhs_row_id int                             
as                            
BEGIN                
    SET NOCOUNT ON;                
    BEGIN TRY                
        BEGIN TRANSACTION;                          
----    1st check is voucher posted  delete it                 
                   
 declare @voucher_trnas_type int                
   set @voucher_trnas_type =(select row_id from tbl_app_list_elm where elm_ref='Bank_Adv' and list_elm2app_list=(select row_id from tbl_app_list where list_ref='TRANS_ADV_TYPE'))                       
                       
 declare @vmaster_id int                         
  set @vmaster_id=  (SELECT vm.row_id                          
  FROM TBL_BILL_CHALLANS_dET  bc inner join                             
 tbl_bill_Receipts br with (nolock) on br.row_id = bc.bill_chal_det2bill_receipt  inner join                             
 tbl_vmaster vm with (nolock) on vm._f_row_id =br.row_id and vm._f_obj_id=131                            
 where vmaster2vouchertype=268435457  and isnull(br.adv_type2app_list,0)=@voucher_trnas_type                  
 and br._f_row_id=@lhs_row_id and br._f_obj_id=46 and vm.Trans_type2app_list=@voucher_trnas_type)                     
 delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id FROM tbl_voucher_detail                          
WHERE voucherdetail2vmaster IN (@vmaster_id))                   
                         
DELETE FROM tbl_voucher_detail                          
WHERE voucherdetail2vmaster IN (@vmaster_id);                          
                       
                          
DELETE FROM tbl_vmaster                          
WHERE row_id =@vmaster_id;                        
                           
                         
                          
                 
  --- declare required varibales                  
                  
                  
                          
declare @row_id int                            
DECLARE @recdetrow_id varchar(255)                             
DECLARE @amount float                            
declare @recrow_id int                          
declare @vmaster_row_id as varchar(20)                          
 declare @voucher_detail_row_id_cr int                           
 declare @voucher_detail_row_id_dr int                           
  declare @crledger int                           
 declare @drledger int                           
 declare @lhsid nvarchar(100)                          
  declare @refrow_id int                          
declare @pay_no_numsch nvarchar(100)                          
DECLARE @seriesId as varchar(20)                            
declare @remark nvarchar(max)                          
declare @user int                          
declare @branch int                          
declare @dept int                          
declare @acc int                          
declare @cust int                          
 declare @custname nvarchar(1000)                          
declare @branchID nvarchar(10)                          
declare @vehno nvarchar(15)      
declare @utr_no nvarchar(100)                         
declare @chal int                          
declare @date datetime                          
declare @year int                          
                          
  --- fetch required data                          
    --   Common data                 
  select @amount = sum(amount) from tbl_lhs_charges where lhs_chrg_det2lhs_head=@lhs_row_id and lhs_chrg_hd2chrg_hd=268435501                         
 if (@amount > 0 )                
 begin                         
  select @branch =   lhs_org_br2branch from  tbl_lhs_head  where   row_id = @lhs_row_id                          
  select @lhsid =   lhs_no from  tbl_lhs_head  where   row_id = @lhs_row_id                          
                          
   select @user =   doc_approval_user from  tbl_lhs_head  where   row_id = @lhs_row_id                          
   select @dept =   lhs_created2bus_dept from  tbl_lhs_head  where   row_id = @lhs_row_id            
   select @acc =   lhs_created2bus_acc from  tbl_lhs_head  where   row_id = @lhs_row_id                          
   select @cust =   lhs_veh_vendor2bus_cust from  tbl_lhs_head  where   row_id = @lhs_row_id                           
   select @custname =   cust_name from  tbl_bus_cust  where   row_id = @cust             
   select @vehno =  rto_no from tbl_vehicle_master where row_id=(select top 1 veh_no2vehicle_master from  tbl_lhs_head  where   row_id = @lhs_row_id)                          
    select @date =   Modified_date from  tbl_bankpayment_status  where   _f_row_id = @lhs_row_id  and _f_obj_id=46 and isnull(IsActive,0)=1                        
  select @utr_no = utr_no from  tbl_bankpayment_status  where   _f_row_id = @lhs_row_id  and _f_obj_id=46  and isnull(IsActive,0)=1                      
  SELECT  @branchID = branch_id from  TBL_BRANCH where  row_id = @branch                          
  select @chal = lhs_chrg2challan_head from tbl_lhs_charges where lhs_chrg_det2lhs_head=@lhs_row_id and lhs_chrg_hd2chrg_hd=268435501                          
  select @crledger = 367200969                          
  select @drledger = bus_cust_ledger2ledgers from tbl_bus_cust where  row_id=@cust                           
  select @recrow_id = row_id from tbl_bill_receipts  where _f_row_id=@lhs_row_id and adv_type2app_list=@voucher_trnas_type                       
            
  select @pay_no_numsch= bill_number from tbl_bill_receipts  where _f_row_id=@lhs_row_id and adv_type2app_list=@voucher_trnas_type                       
            
  SET @year = (SELECT top 1 ROW_ID FROM TBL_FIN_YEAR WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(year1 AS DATE) AND CAST(year2 AS DATE));              
                
                  
   select @crledger = row_id from tbl_ledgers where row_id=@crledger                  
                      
                            
                         
 --   vmaster                          
  exec dbo.sp_CreateRowID 1, 133, @vmaster_row_id output                          
                          
   exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',                             
  @branch,                             
  '133',                             
  '12',                             
  '10',                             
  '10',                             
  @branchID,                             
  @seriesId output                            
                          
  -- voucher details                          
 EXEC [dbo].sp_CreateRowID 1, 134,@voucher_detail_row_id_cr output                          
 EXEC [dbo].sp_CreateRowID 1, 134,@voucher_detail_row_id_dr output                          
                             
                               
                          
  ---   insert into voucher vmaster                          
   set @remark = 'PAY. NO.- ' + @pay_no_numsch +',Bank Advance Paid to :-'+@custname+' for vehicle no:- '+@vehno + '  AGAINST LHS NO: ' +@lhsid                          
  INSERT INTO TBL_VMASTER(  ROW_ID, IS_EDIT, CREATE_DATE, VCH_REMARKS,  DOC_NUM, VCH_DATE, VCH_BELONGS2FIN_YEAR, VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,                     
    VMASTER2BUSDEPT, VMASTER2BRANCH,    VMASTER2VOUCHERTYPE, VCH_STATUS2APP_ELM, _F_ROW_ID, _F_OBJ_ID, SERIES_ID, chqno, chqdate,Approval_dt,Vmaster_Approval2app_elm,vmaster_Approval2user,Trans_type2app_list   )                             
values                             
  (  @vmaster_row_id,0, @date,   @remark,@lhsid  ,  @date,  @year,@user,@acc,                     
  @dept,@branch,268435457, 268435547,@recrow_id,131,@seriesId,@utr_no,null ,@date,805308800,@user  ,@voucher_trnas_type                          
  )                           
    ---   insert into voucher detials                             
                            
   -- Credit side                          
   Insert INTO tbl_voucher_detail (  row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM  )                             
VALUES ( @voucher_detail_row_id_cr,@amount,@crledger,@vmaster_row_id, 268435634 )                            
                          
    -- Debit side                        
 Insert INTO tbl_voucher_detail (row_id, amount, VOUCHERDETAIL2LEDGERS,VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM  )                             
VALUES( @voucher_detail_row_id_dr,@amount,@drledger, @vmaster_row_id,268435687 )                 
                
EXEC [dbo].sp_CreateRowID 1,135,@refrow_id output                
  INSERT INTO [dbo].[TBL_REFERENCE ] ( row_id, amount, referenceid, referencedate,                
   ref_vch_no2voucherdetail, ref_branch2branch, ref_type2app_elm, amt_type2app_elm )                   
values                   
  (                  
    @refrow_id,@amount,@lhsid,@date,@voucher_detail_row_id_dr, @branch,268435683, 268435687                  
  )                 
                                                 
end                           
                         
                          
                          
 COMMIT TRANSACTION;                
    END TRY                
    BEGIN CATCH                
       IF @@TRANCOUNT > 0                
        ROLLBACK TRANSACTION;                
                
    DECLARE @ErrorMessage NVARCHAR(4000), @ErrorSeverity INT, @ErrorState INT;                
    SELECT                 
        @ErrorMessage = ERROR_MESSAGE(),                
        @ErrorSeverity = ERROR_SEVERITY(),                
        @ErrorState = ERROR_STATE();                
                
    RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);                
    END CATCH                
END;