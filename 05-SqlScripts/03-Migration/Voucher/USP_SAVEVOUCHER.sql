   
      
-- =============================================                                            
-- Author:  <Author,,Name>                                            
-- Create date: <Create Date,,>                                            
-- Description: <Description,,>                                            
-- =============================================                                            
alter procedure [dbo].[USP_SAVEVOUCHER]                                            
 -- Add the parameters for the stored procedure here                                            
 @XmlData XML     ,                                                              
 @RetErrorMessage VARCHAR(500) OUTPUT ,                                                          
 @SuccessMsg VARCHAR(500) OUTPUT      ,                              
 @DblPrevent_Guid varchar(150)  =null                     
                                                    
AS                                            
BEGIN                                            
 -- SET NOCOUNT ON added to prevent extra result sets from                                            
 -- interfering with SELECT statements.                                            
 SET NOCOUNT ON;                                            
 BEGIN TRANSACTION                                                                                    
  BEGIN TRY               
        
              
  --insert into [TBL_Prevent_Double]                 
  --select isnull( @DblPrevent_Guid,getdate()) ,'Voucher',getdate()--arc2005_23         
                                                 
  SET DATEFORMAT DMY;                                              
    -- Insert statements for procedure here                                            
 DECLARE @val varchar(5000) , @CurDate as varchar(100)                                              
  DECLARE @intFlag INT                                                          
   DECLARE @totcnt INT,                                                      
   @row_id varchar(255)                                                          
   SET @intFlag = 1                                             
 DECLARE @vmaster_row_id varchar(255)                      
 DECLARE @Vrow_id VARCHAR(100)                                                       
IF (SELECT @xmldata.exist('(//VMASTERUPDATE)'))=1                                                    
             BEGIN                                                    
             ----voucher update                                                    
             set @val=''                                                      
            set @val='/VOUCHER[1]/VMASTERUPDATE[1]/ROW_ID[1]'                                                          
            EXECUTE [dbo].[Xpath] @XmlData,@val, @vmaster_row_id output                                             
            SET   @vmaster_row_id=   @vmaster_row_id                                              
              SET @XmlData= @XmlData; with vch as(                                                       
           SELECT  x.record.query('IS_EDIT').value('.','varchar(255)') is_edit,                                                      
                   x.record.query('CREATE_DATE').value('.','varchar(255)') create_date,                                                                         
                   x.record.query('VCH_REMARKS').value('.','varchar(255)') vch_remarks,                                                      
                   x.record.query('INFAVOUR').value('.','varchar(255)') INFAVOUR,                                                                        
                   x.record.query('VCH_DATE').value('.','varchar(255)') vch_date,                                               
                   x.record.query('CHQNO').value('.','varchar(255)') CHQNO,                                             
                   x.record.query('CHQDATE').value('.','varchar(255)') CHQDATE,                                             
                 --  x.record.query('RDATE').value('.','varchar(255)') rdate,                                             
                   x.record.query('VCH_BELONGS2FIN_YEAR').value('.','varchar(255)') VCH_BELONGS2FIN_YEAR,                                                    
                   x.record.query('VCH_CREATEDBY2USER').value('.','varchar(255)') VCH_CREATEDBY2USER,                                                      
                   x.record.query('VCH_CREATEDFOR2BUS_ACC').value('.','varchar(255)') VCH_CREATEDFOR2BUS_ACC,                                          
                   x.record.query('VMASTER2BUSDEPT').value('.','varchar(255)') VMASTER2BUSDEPT,                                                      
     x.record.query('VMASTER2BRANCH').value('.','varchar(255)') VMASTER2BRANCH,                               
                   x.record.query('VCH_STATUS2APP_ELM').value('.','varchar(255)') VCH_STATUS2APP_ELM,                                                      
                   x.record.query('VMASTER2VOUCHERTYPE').value('.','varchar(255)') VMASTER2VOUCHERTYPE,                                                     
        x.record.query('ROW_ID').value('.','int') row_id                                       
                          from @xmldata.nodes('VOUCHER/VMASTERUPDATE') as x(record))                               
     update TBL_VMASTER                                                       
     set is_edit  = vch.is_edit,                                       
     create_date=vch.create_date  ,                                                      
     vch_remarks =vch.vch_remarks,                                                  
     infavour   = vch.INFAVOUR ,                                                      
     vch_date =vch.vch_date  ,                                        
     chqno =vch.CHQNO,                                            
     chqdate =vch.CHQDATE,                                            
    -- RDATE=vch.RDATE,                                      
     vch_belongs2fin_year =vch.vch_belongs2fin_year ,                                                    
     VCH_CREATEDBY2USER  = vch.VCH_CREATEDBY2USER,                                                     
     VCH_CREATEDFOR2BUS_ACC=vch.VCH_CREATEDFOR2BUS_ACC  ,                                                      
     VMASTER2BUSDEPT =vch.VMASTER2BUSDEPT,                                                    
     --VMASTER2BRANCH  = vch.VMASTER2BRANCH,    --arc11-10-2020                                                  
     VCH_STATUS2APP_ELM=vch.VCH_STATUS2APP_ELM  ,                                                      
     VMASTER2VOUCHERTYPE =vch.VMASTER2VOUCHERTYPE                                                    
     FROM TBL_VMASTER T     with (nolock)                                                  
     JOIN vch oN vch.row_id=t.row_id                                                      
             --end update                                                    
             END                                                    
             ELSE                                                    
             BEGIN                                                    
      SET @vmaster_row_id=''                                                    
       DECLARE @branchrow_id as varchar(20)                                                          
          --exec dbo.sp_CreateRowID 1, 133,@vmaster_row_id output           
          
     SELECT @vmaster_row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=133                                          
    update tbl_vm_rowid --with(rowlock)             
    set offset=offset+1 where tbl_id=133                                          
    Select @vmaster_row_id=cast(POWER(2,29)*3+@vmaster_row_id          as int)             
                                                           
       declare @series_id_numsch varchar(20)                                                            
                                                          
            set @val=''                         
            set @val='/VOUCHER[1]/VMASTERINSERT[1]/VMASTER2BRANCH[1]'                                                          
            EXECUTE [dbo].[Xpath] @XmlData,@val, @branchrow_id output                                                             
                                                                
                                                                
             set @val=''                                                      
            set @val='/VOUCHER[1]/VMASTERINSERT[1]/VCH_BELONGS2FIN_YEAR[1]'         
            EXECUTE [dbo].[Xpath] @XmlData,@val,@CurDate output                                                             
                                                                
                                            
                                                                
         if        @CurDate =805306386                          
      begin                          
      DECLARE @startCode as varchar(10),                        
      @branchCode as varchar(10)                        
       SELECT @branchCode=branch_id FROM TBL_branch where row_id= @branchrow_id                                                        
       SET @startCode='22'+@branchCode                                        
        --exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode,@series_id_numsch output                    
  exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC_forlastFinyear 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode,@series_id_numsch output                                             
        SET @SuccessMsg=@series_id_numsch                                            
      end                  
         else                                        
        begin                                 
                                 
       SELECT @branchCode=branch_id FROM TBL_branch where row_id= @branchrow_id                                                        
       SET @startCode='22'+@branchCode                                  
      -- exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC_forlastFinyear 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode,@series_id_numsch output                                             
                    
    exec dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'vmaster2branch',@branchrow_id,'133','12','10','10',@startCode,@series_id_numsch output                                             
                
                
       SET @SuccessMsg=@series_id_numsch                                            
       end                                        
                                                 
                                      
         SELECT @SuccessMsg                                            
                                                               
      INSERT INTO TBL_VMASTER( ROW_ID ,IS_EDIT ,CREATE_DATE ,VCH_REMARKS ,infavour  ,VCH_DATE ,chqno ,chqdate , VCH_BELONGS2FIN_YEAR ,VCH_CREATEDBY2USER ,VCH_CREATEDFOR2BUS_ACC                                                    
       ,VMASTER2BUSDEPT ,VMASTER2BRANCH ,VMASTER2VOUCHERTYPE ,VCH_STATUS2APP_ELM ,VCH_DOC_TYPE2APP_ELM  ,SERIES_ID )                                                     
                     SELECT @vmaster_row_id,                                                         
                   x.record.query('IS_EDIT').value('.','varchar(255)') ,                                                      
                   x.record.query('CREATE_DATE').value('.','varchar(255)') ,                                             
                   x.record.query('VCH_REMARKS').value('.','varchar(255)') ,                                                                        
                   x.record.query('INFAVOUR').value('.','varchar(255)') ,                                       
                   x.record.query('VCH_DATE').value('.','varchar(255)') ,                                            
                   x.record.query('CHQNO').value('.','varchar(255)') ,                      
                   x.record.query('CHQDATE').value('.','varchar(255)') ,                                            
                --   x.record.query('RDATE').value('.','varchar(255)') ,                                            
                   x.record.query('VCH_BELONGS2FIN_YEAR').value('.','varchar(255)') ,                                            
                   x.record.query('VCH_CREATEDBY2USER').value('.','varchar(255)') ,                                                      
                   x.record.query('VCH_CREATEDFOR2BUS_ACC').value('.','varchar(255)') ,                                  
                   x.record.query('VMASTER2BUSDEPT').value('.','varchar(255)') ,                                
                   x.record.query('VMASTER2BRANCH').value('.','varchar(255)') ,                                                    
x.record.query('VMASTER2VOUCHERTYPE').value('.','varchar(255)') ,                                                     
             x.record.query('VCH_STATUS2APP_ELM').value('.','varchar(255)') ,                                                     
                   x.record.query('VCH_DOC_TYPE2APP_ELM').value('.','varchar(255)') ,@series_id_numsch                                                         
                  from @xmldata.nodes('VOUCHER/VMASTERINSERT') as x(record)                                                                    
             END                                                    
                                          
                                                                 
             -----delete voucher                                    
             DELETE FROM [TBL_REFERENCE ] WHERE ref_vch_no2voucherdetail           
    in (SELECT row_id FROM TBL_VOUCHER_DETAIL with (nolock)  WHERE voucherdetail2vmaster =@vmaster_row_id )                                                    
             DELETE FROM TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster =@vmaster_row_id                                                     
             DELETE FROM TBL_COST_TRANSACTIONS  WHERE cost_transc2vmaster  =@vmaster_row_id                                                     
             -----end delete                                   
                                                                 
                                                                 
 --VOUCHER DETAIL insert                        
            SET @Vrow_id= @vmaster_row_id                      
                                                              
            SET @intFlag = 1                                                          
            SET @totcnt=0                                                          
            SELECT @totcnt =@XmlData.value('count(/VOUCHER/VDETAILINSERT/AMOUNT)', 'int')                                                          
    WHILE (@intFlag <=@totcnt)                                                          
       BEGIN                                                      
                  DECLARE @v_amount varchar(255)
				  DECLARE @a_amount varchar(255),                                                          
                   @VOUCHERDETAIL2LEDGERS varchar(255),                                                          
                   @VCH_AMT_TYPE2APP_ELM varchar(255),                          
                   @voucher_detail_row_id varchar(255)                                                        
                                                         
                  SET  @row_id =''                                                      
                  SET @voucher_detail_row_id=''                                                        
          --EXEC [dbo].sp_CreateRowID 1,134, @voucher_detail_row_id output         
          
          SELECT @voucher_detail_row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=134                                       
    update tbl_vm_rowid set offset=offset+1 where tbl_id=134                                        
    Select @voucher_detail_row_id=cast(POWER(2,29)*3+@voucher_detail_row_id          as int)           
                                                               
                  SET @v_amount =''  
				  SET @a_amount =''                                                        
                  SET  @VOUCHERDETAIL2LEDGERS =''                                                          
                  SET  @VCH_AMT_TYPE2APP_ELM =''                                    
                                                                      
                     SET @val =''                                                      
                                                                               
                     set @val='/VOUCHER[1]/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/AMOUNT[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @v_amount output 
					 set @val='/VOUCHER[1]/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/ORIGINALAMOUNT[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @a_amount output                               
                     set @val='/VOUCHER[1]/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VOUCHERDETAIL2LEDGERS[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VOUCHERDETAIL2LEDGERS output                                                          
                 set @val='/VOUCHER[1]/VDETAILINSERT['+CONVERT(varchar, @intFlag)+']/VCH_AMT_TYPE2APP_ELM[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @VCH_AMT_TYPE2APP_ELM output                                                       
                                                  
                           Insert INTO tbl_voucher_detail ( row_id ,amount,actual_amount ,VOUCHERDETAIL2LEDGERS ,VOUCHERDETAIL2VMASTER ,VCH_AMT_TYPE2APP_ELM ) VALUES                                                    
                       (@voucher_detail_row_id ,@a_amount,@v_amount,@VOUCHERDETAIL2LEDGERS, @vmaster_row_id ,@VCH_AMT_TYPE2APP_ELM )                                                    
                                                                           
            IF (SELECT @xmldata.exist('(//REFERENCE)'))=1                                                    
              BEGIN                                                     
       DECLARe @tmpref TABLE (id bigint   ,amount nvarchar(30), referencedate varchar(30), referenceid varchar(255),REF_BRANCH2BRANCH varchar(255),                                                    
       REF_TYPE2APP_ELM  varchar(30),AMT_TYPE2APP_ELM  varchar(30))                                 
       DELETE FROM @tmpref                                  
    insert into @tmpref ( id, amount, referencedate, referenceid,REF_BRANCH2BRANCH,REF_TYPE2APP_ELM,AMT_TYPE2APP_ELM)                              
    select ROW_NUMBER() OVER (ORDER BY x.record.query('AMOUNT').value('.', 'varchar(255)'))as id,                              
      x.record.query('AMOUNT').value('.', 'varchar(255)'),                                                    
       x.record.query('REFERENCEDATE').value('.', 'varchar(255)'),                                                    
     x.record.query('REFERENCEID').value('.','varchar(255)'),                                                          
       x.record.query('REF_BRANCH2BRANCH').value('.', 'varchar(255)'),                                                    
       x.record.query('REF_TYPE2APP_ELM').value('.', 'varchar(255)'),                                                    
       x.record.query('AMT_TYPE2APP_ELM').value('.','varchar(255)')                                                    
    from @xmldata.nodes('VOUCHER/REFERENCE') as x(record) WHERE x.record.query('PR_LEDGER_ID').value('.','varchar(255)') =  @VOUCHERDETAIL2LEDGERS                                                    
         DECLARE @refintFlag as int,                                                    
       @reftotcnt as int                                                    
                                                           
        SET @refintFlag = 1                                                          
                    SET @reftotcnt=0                                                          
                    SELECT @reftotcnt =count(*) from @tmpref                                                     
                      
             WHILE (@refintFlag <=@reftotcnt)                                                          
                            BEGIN                                                     
    DECLARE  @refrow_id as varchar(20)                                                    
    SET @refrow_id=''                                                        
    --EXEC [dbo].sp_CreateRowID 1,136, @refrow_id output             
    SELECT @refrow_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=136                                         
    update tbl_vm_rowid set offset=offset+1 where tbl_id=136                                        
    Select @refrow_id=cast(POWER(2,29)*3+@refrow_id          as int)             
                
                                                       
   INSERT INTO  [dbo].[TBL_REFERENCE ]                                                                         
    ( [row_id],                                                                        
    [amount],           
    [referenceid],                                                                        
    referencedate,                                                                        
    ref_vch_no2voucherdetail,                                                                        
    ref_branch2branch,                                                                        
    ref_type2app_elm,                                                                        
    amt_type2app_elm)                                                                          
   VALUES                                            
     (                                                                       
     @refrow_id,                                                                        
     ( select amount from @tmpref where id =@refintFlag  ),                                                    
     (select referenceid  from @tmpref where id =@refintFlag),                              
     (select referencedate  from @tmpref where id =@refintFlag),                                                                        
     @voucher_detail_row_id,                                                                        
     (select REF_BRANCH2BRANCH  from @tmpref where id =@refintFlag),                                                                       
     (select REF_TYPE2APP_ELM  from @tmpref where id =@refintFlag),                                                                        
     (select AMT_TYPE2APP_ELM from @tmpref where id =@refintFlag)                                                                                                                               
     )                                                          
                                                           
                 SET @refintFlag=@refintFlag+1                                                          
       END                                                       
     END                                                     
                                    
                                                            
                                                                               
                                                                          
       SET @intFlag=@intFlag+1                                                          
 end                                               
                                 
 ----COST CENTER                                                    
                                                     
           IF (SELECT @xmldata.exist('(//COSTCENTER)'))=1                                                    
              BEGIN                                                    
              SET @intFlag = 1                                            
            SET @totcnt=0                                                          
            SELECT @totcnt =@XmlData.value('count(/VOUCHER/COSTCENTER/AMOUNT)', 'int')                                                          
                  WHILE (@intFlag <=@totcnt)                                                          
                         BEGIN                                                      
                           DECLARE @ref_amount varchar(255),                                                          
        @COST_TRANSC2COSTCENTERS varchar(255),                            
                                   @COST_CENTER2LEDGERS varchar(255),                                                    
                                   @ref_row_id varchar(255)  ,                                            
                                    @COST_head varchar(255)                                                      
                                                                       
                  SET  @ref_row_id =''                                                      
                  EXEC [dbo].sp_CreateRowID 1,181, @ref_row_id output              
                        
                              SET @val =''                                                      
                                                                               
                     set @val='/VOUCHER[1]/COSTCENTER['+CONVERT(varchar, @intFlag)+']/AMOUNT[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @ref_amount output                                                          
                     set @val='/VOUCHER[1]/COSTCENTER['+CONVERT(varchar, @intFlag)+']/COST_TRANSC2COSTCENTERS[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @COST_TRANSC2COSTCENTERS output                                                          
                     set @val='/VOUCHER[1]/COSTCENTER['+CONVERT(varchar, @intFlag)+']/COST_CENTER2LEDGERS[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @COST_CENTER2LEDGERS output                                            
                                                                 
                     set @val='/VOUCHER[1]/COSTCENTER['+CONVERT(varchar, @intFlag)+']/COST_TRANS2COSTHEADS[1]'                                                          
                     EXECUTE [dbo].[Xpath] @XmlData,@val, @COST_head output                                                       
                 
     INSERT INTO TBL_COST_TRANSACTIONS (row_id,amount ,cost_center2ledgers ,cost_transc2costcenters,cost_trans2costheads  ,cost_transc2vmaster )                                                    
                          VALUES(@ref_row_id,@ref_amount,@COST_CENTER2LEDGERS,@COST_TRANSC2COSTCENTERS,@COST_head,@vmaster_row_id )                                                    
                           SET @intFlag=@intFlag+1                                                    
                 END                      
              END                                                    
 ---END cost center                                                   
                                                                     
           -----END                         
 set    @SuccessMsg=@SuccessMsg+','+@Vrow_id                                            
 PRINT @SuccessMsg                                                     
         SET @RetErrorMessage  =''                                                  
                                                          
           END TRY                                                                                        
  BEGIN CATCH                                                                               
      PRINT ERROR_MESSAGE();                                                                                    
      rollback transaction                                                               
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                     
   DECLARE @ErrorSeverity INT;                                                                                    
   DECLARE @ErrorState INT;                                                                                    
   DECLARE @Errornumber1 INT;                                                                                    
   DECLARE @ErrorSP varchar(50),@Errorline int;                                        
   DECLARE @loguserid nvarchar(120);                                                         
                                                             
      SELECT                                                                                        
        @ErrorMessage = ERROR_MESSAGE(),                                                                                    
        @ErrorSeverity = ERROR_SEVERITY(),                                                                                    
        @ErrorState = ERROR_STATE(),                                                                                    
   @Errornumber1 =  ERROR_NUMBER() ,                                            
        @ErrorSP=ERROR_PROCEDURE(),                                           
        @Errorline=ERROR_LINE(),                                                                                    
        @loguserid=11                                                                                    
                                                                                      
      INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,@DblPrevent_Guid,133,'VOUCHER','VMASTER'                                                                           
         
  SET @RetErrorMessage  = @ErrorMessage                                                   
       SET @SuccessMsg=''                                                               
      PRINT @RetErrorMessage                                                                           
  END CATCH                                                                                    
                                                                                      
 IF @@TRANCOUNT > 0                                                  
 COMMIT TRANSACTION;                                                            
END 