CREATE PROCEDURE LGT_SP_ADDTIONAL_CHRG_AUTOPOST_AMOUNT -- SP_ADDTIONAL_CHRG_AUTOPOST_AMOUNT  274992790                        
    @chal_row_id INT                        
AS                        
BEGIN                        
    SET NOCOUNT ON;                        
    BEGIN TRY                        
        BEGIN TRANSACTION;                        
                        
          declare @voucher_trnas_type int              
   set @voucher_trnas_type =(select row_id from tbl_app_list_elm where elm_ref='ADDITIONAL_PURCHASE' and list_elm2app_list=(select row_id from tbl_app_list where list_ref='TRANS_ADV_TYPE'))                     
                      
                        
        DECLARE @vmaster_id INT;                        
        SET @vmaster_id = (select row_id from tbl_vmaster where _f_row_id=@chal_row_id and _f_obj_id=122 and   ISNULL(Trans_type2app_list, 0) = @voucher_trnas_type)                
                        
                              
                        
        DELETE FROM [TBL_REFERENCE ]                        
        WHERE ref_vch_no2voucherdetail IN (                        
              SELECT row_id FROM tbl_voucher_detail WHERE voucherdetail2vmaster = @vmaster_id                        
          );                        
                        
        DELETE FROM tbl_voucher_detail WHERE voucherdetail2vmaster = @vmaster_id;                        
        DELETE FROM tbl_vmaster WHERE row_id = @vmaster_id;                        
                        
                              
                        
        -- Declarations                        
        DECLARE @row_id INT,                        
                @recdetrow_id VARCHAR(255),                        
                @amount DECIMAL(18,2) ,                  
                      
                @recrow_id INT,                        
                @refrow_id INT,                        
                @vmaster_row_id VARCHAR(20),                        
                @voucher_detail_row_id_cr INT,                        
                @voucher_detail_row_id_dr INT,                        
                @crledger INT,                        
                @drledger INT,                        
                @chal_id NVARCHAR(100),                        
                @pay_no_numsch NVARCHAR(100),                        
                @seriesId VARCHAR(20),                        
                @remark NVARCHAR(MAX),                        
                @user INT,                        
                @branch INT,                        
                @dept INT,                        
                @acc INT,                        
                @cust INT,                        
                @custname NVARCHAR(1000),                        
                @branchID NVARCHAR(10),                        
                @vehno NVARCHAR(15),                        
                @chal INT,                        
                @date DATETIME,                
    @state int,                
    @ISGST int,                        
                @year INT;                        
                        
        -- Fetch Data                        
        SELECT @amount = round(SUM(isnull(inv_tot_amt,0)) ,2)                       
        FROM tbl_challen_head                        
        WHERE row_id = @chal_row_id ;                        
       CREATE TABLE #chal_det (                
    chrg_hd INT,                
    chrg_amt float                    
);                
                
                
 CREATE TABLE #chal_gst (                
    chrg_hd varchar(50),                
    chrg_amt float ,                
 ledger int                   
);                
                
                
                
                
                
insert into #chal_det                
select chal_charges2charg_head,SUM(isnull(charges_amount,0))                
FROM tbl_challen_details                        
WHERE chal_for2chal_head = @chal_row_id                 
  group by chal_charges2charg_head;                
            SELECT                        
                @branch = chal_createdby2branch,                        
                @chal_id = challen_id,                        
              --  @user = doc_approval_user,          
                @dept = chal_createdfor2bus_dept,                        
                @acc = chal_createdfor2bus_acc,                        
                @cust = chal_for2bus_cust,                        
           --     @date = fin_date ,                
   -- @state=chal2state ,                
    @ISGST=@ISGST                      
            FROM TBL_CHALLEN_HEAD_SALES                        
            WHERE row_id = @chal_row_id;                        
                        
            SELECT @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;                        
                                    
            SELECT @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;           
            SELECT @chal = @chal_row_id                        
                              
            SELECT @crledger = bus_cust_ledger2ledgers FROM tbl_bus_cust WHERE row_id = @cust;                        
            SET @year = 268435476;                        
                                 
                               
                          
     IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)                          
        THROW 51001, 'Party Ledger  is not assigned. Please link the ledger.', 1;           
            
          DECLARE @dr_amt DECIMAL(18,2)           
  SELECT             
    @dr_amt = SUM(            
                  ISNULL(charges_amount, 0)             
                + ISNULL(SGST, 0)             
                + ISNULL(IGST, 0)             
                + ISNULL(CGST, 0)             
                + ISNULL(UGST, 0)            
              )            
FROM tbl_challen_details            
WHERE chal_for2chal_head = @chal_row_id;            
         
       if @amount <> @dr_amt             
    begin            
    THROW 51001, 'Error While Authorisation,Please try again.', 1;                        
                     
    end             
           declare @y int =2026  
     SET @y = CASE              WHEN @date < DATEFROMPARTS(YEAR(@date), 4, 1)                 THEN YEAR(@date) - 1             ELSE YEAR(@date)    end         
         IF @amount > 0                        
        BEGIN                    
            EXEC sp_CreateRowID 1, 131, @recrow_id OUTPUT;                        
    EXEC GENERATE_DOC_NUM_FOR_ALL_DOC                        
                @branch_row_id = @branch,                        
                @src_tbl_id = 131,                        
                @des_tbl_id = 33,                        
                @doc_type_row_id = 268435626,                        
                @rel_name = 'bill_type2app_elm',                        
                @doc_num = @pay_no_numsch OUTPUT;                        
            EXEC sp_CreateRowID 1, 126, @recdetrow_id OUTPUT;                        
            EXEC dbo.sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;                        
            EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC                        
                'vmaster2branch', @branch, '133', '12', '10', '10', @branchID, @seriesId OUTPUT,@y;                        
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_cr OUTPUT;                        
                            
                   
  declare @remarks nvarchar(max)                 
  set @remarks=(SELECT                 
    'DOC TYPE- ' + doc_type +                 
    ' , DOC NO. - ' + doc_no +                 
    ' CN NO : ' + cn_list AS FinalString                
FROM (                
    SELECT                 
        CASE                 
            WHEN elm.name = 'LRDOCTYPE' THEN 'CN'                 
            ELSE elm.name                 
        END AS doc_type,                
        cd.document_id AS doc_no,                
        STUFF((                
            SELECT DISTINCT                
                ', ' + c2.document_id                
            FROM TBL_CHALLEN_DETAILS c2                
            WHERE c2.chal_for2chal_head = c.chal_for2chal_head                
            FOR XML PATH(''), TYPE                
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS cn_list                
    FROM TBL_CHALLEN_DETAILS c                
    INNER JOIN TBL_CHALLEN_DOCUMENTS cd ON cd.chal_docs2chal_head = c.chal_for2chal_head                
    INNER JOIN tbl_app_list_elm elm ON elm.row_id = cd.document_fld                
    WHERE c.chal_for2chal_head = @chal_row_id                  
    GROUP BY cd.document_id, c.chal_for2chal_head, elm.name                
) AS t)                
                        
                        
            SET @remark = 'PUR. INV.NO. ' + @chal_id + ',  VENDOR NAME : ' + @custname +                        
                           ', ' + isnull(@remarks,'');                        
                        
                                   
                        
            INSERT INTO TBL_VMASTER (                        
                ROW_ID, IS_EDIT, CREATE_DATE, VCH_REMARKS, DOC_NUM, VCH_DATE,                        
                VCH_BELONGS2FIN_YEAR, VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,                        
                VMASTER2BUSDEPT, VMASTER2BRANCH, VMASTER2VOUCHERTYPE, VCH_STATUS2APP_ELM,                        
                _F_ROW_ID, _F_OBJ_ID, SERIES_ID, chqno, chqdate,Approval_dt,Vmaster_Approval2app_elm,vmaster_Approval2user  ,Trans_type2app_list                         
            )                        
            VALUES (                        
                @vmaster_row_id, 0, @date, @remark, @chal_id, @date, @year, @user, @acc,                        
                @dept, @branch, 268435460, 268435547, @chal_row_id, 122, @seriesId, NULL, NULL,@date,805308800,@user ,@voucher_trnas_type                       
            );                        
                        
  --   debit to charge head expense ledger            
            
              
                  
  declare @chrghd int,@chrg_amt float                
  while exists(select 1 from #chal_det)                
  begin                
set @chrghd = (select top 1 chrg_hd from #chal_det)                
  set @chrg_amt = (select top 1 chrg_amt from #chal_det)                
  set @drledger = (select top 1 Expense_row_id from vw_get_chargehead_details where row_id=@chrghd)                
                           
      IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)                          
        THROW 51001, 'Charge head Ledger is not assigned. Please link the ledger', 1;                     
     EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;                
      INSERT INTO tbl_voucher_detail (                        
                row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM                        
            )                        
            VALUES (                        
                @voucher_detail_row_id_dr, @chrg_amt, @drledger, @vmaster_row_id, 268435687                        
);                 
   delete from  #chal_det where chrg_hd= @chrghd                      
        end                
                
  --    GST                 
  if @ISGST= 1                 
  begin                
  insert into #chal_gst                
SELECT                 
    'CGST',                
    round(SUM(ISNULL(CGST, 0)),2) ,                
    (SELECT InputIGST FROM VW_STATEWISE_GST_LEDGERS WHERE StateRowID = @state)                 
FROM tbl_challen_details                
WHERE chal_for2chal_head = @chal_row_id                
GROUP BY chal_for2chal_head                
HAVING SUM(ISNULL(CGST, 0)) > 0                
insert into #chal_gst                
SELECT                 
    'SGST',                
    round(SUM(ISNULL(SGST, 0)),2) ,                
    (SELECT InputIGST FROM VW_STATEWISE_GST_LEDGERS WHERE StateRowID = @state)                 
FROM tbl_challen_details                
WHERE chal_for2chal_head = @chal_row_id                
GROUP BY chal_for2chal_head                
HAVING SUM(ISNULL(SGST, 0)) > 0                
insert into #chal_gst                
SELECT                 
    'IGST',                
    round(SUM(ISNULL(IGST, 0)),2) ,                
    (SELECT InputIGST FROM VW_STATEWISE_GST_LEDGERS WHERE StateRowID = @state) AS InputIGST                
FROM tbl_challen_details                
WHERE chal_for2chal_head = @chal_row_id                
GROUP BY chal_for2chal_head                
HAVING SUM(ISNULL(IGST, 0)) > 0              
            
            
            
              
declare @chrg nvarchar(10)                
  while exists(select 1 from #chal_gst)                
  begin                
  set @chrg = (select top 1 chrg_hd from #chal_gst)                
  set @chrg_amt = (select top 1 chrg_amt from #chal_gst)                
  set @drledger = (select top 1 ledger from #chal_gst)                
                           
      IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)                          
        THROW 51001, 'Please check for Input GST Ledgers', 1;                     
     EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;                
      INSERT INTO tbl_voucher_detail (                        
                row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM                        
            )                        
            VALUES (                        
                @voucher_detail_row_id_dr, @chrg_amt, @drledger, @vmaster_row_id, 268435687                        
            );                 
   delete from  #chal_gst where chrg_hd= @chrg                      
        end                
                
                
  end                
                
                          
  --   credit to party                
            INSERT INTO tbl_voucher_detail (                        
                row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM                        
            )                        
            VALUES (                        
                @voucher_detail_row_id_cr, @amount, @crledger, @vmaster_row_id, 268435634                      
            );                        
                        
            EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;                        
                  
            INSERT INTO [dbo].[TBL_REFERENCE] (                        
                row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail,                        
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm                        
            )                        
            VALUES (                        
                @refrow_id, @amount, @chal_id, @date, @voucher_detail_row_id_cr,                        
                @branch, 268435682, 268435634                        
            );                        
        END                        
                        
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