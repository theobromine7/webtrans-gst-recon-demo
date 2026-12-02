            
            
CREATE PROCEDURE LGT_SP_ADDTIONAL_CHRG_AUTOPOST_TDS -- SP_ADDTIONAL_CHRG_AUTOPOST_TDS  274992521                  
    @chal_row_id INT                  
AS                  
BEGIN                  
    SET NOCOUNT ON;                  
    BEGIN TRY                  
        BEGIN TRANSACTION;                  
                  
        DECLARE @voucher_trnas_type INT;                  
        SET @voucher_trnas_type = (                  
            SELECT row_id                  
            FROM tbl_app_list_elm                  
            WHERE elm_ref = 'TDS'                  
              AND list_elm2app_list = (SELECT row_id FROM tbl_app_list WHERE list_ref = 'TRANS_ADV_TYPE')                  
        );                  
                  
        DECLARE @vmaster_id INT;                  
        SET @vmaster_id = (                  
            SELECT vm.row_id                  
            FROM TBL_BILL_CHALLANS_dET bc                  
            INNER JOIN tbl_bill_Receipts br WITH (NOLOCK) ON br.row_id = bc.bill_chal_det2bill_receipt                  
            INNER JOIN tbl_vmaster vm WITH (NOLOCK) ON vm._f_row_id = br.row_id AND vm._f_obj_id = 131                  
            WHERE vmaster2vouchertype = 268435460                  
              AND ISNULL(br.adv_type2app_list, 0) = @voucher_trnas_type                  
              AND br._f_row_id = @chal_row_id                  
              AND br._f_obj_id = 122        
     and isnull(vm.Trans_type2app_list,0)=@voucher_trnas_type                
        );                  
                  
        -- Delete Existing Records                  
        DELETE FROM TBL_BILL_RECEIPTS                  
        WHERE ISNULL(adv_type2app_list, 0) = @voucher_trnas_type                  
          AND row_id IN (                  
              SELECT _f_row_id FROM tbl_vmaster WHERE _f_obj_id = 131 AND row_id = @vmaster_id                  
          );                  
                  
        DELETE FROM tbl_BILL_CHALLANS_DET                  
        WHERE bill_chal_det2bill_receipt IN (                  
              SELECT _f_row_id FROM tbl_vmaster WHERE _f_obj_id = 131 AND row_id = @vmaster_id                  
          );                  
                  
        DELETE FROM [TBL_REFERENCE]                  
        WHERE ref_vch_no2voucherdetail IN (                  
              SELECT row_id FROM tbl_voucher_detail WHERE voucherdetail2vmaster = @vmaster_id                  
          );                  
                  
        DELETE FROM tbl_voucher_detail WHERE voucherdetail2vmaster = @vmaster_id;                  
        DELETE FROM tbl_vmaster WHERE row_id = @vmaster_id;                  
                  
                        
                  
        -- Declarations                  
        DECLARE @row_id INT,                  
                @recdetrow_id VARCHAR(255),                  
                @amount FLOAT,            
    @total_amt FLOAT,             
    @tds_per FLOAT,                 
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
                @year INT;                  
                  
        -- Fetch Data                  
        SELECT @total_amt = SUM(isnull(charges_amount,0))                  
        FROM tbl_challen_details                  
        WHERE chal_for2chal_head = @chal_row_id ;                  
                
                      
            SELECT                  
                @branch = chal_createdby2branch,                  
                @chal_id = challen_id,                  
                @user = doc_approval_user,                  
                @dept = chal_createdfor2bus_dept,                  
                @acc = chal_createdfor2bus_acc,                  
                @cust = chal_for2bus_cust,                  
                @date = fin_date                  
            FROM tbl_challen_head                  
            WHERE row_id = @chal_row_id;                  
                  
            SELECT @custname = cust_name FROM tbl_bus_cust WHERE row_id = @cust;                  
                              
            SELECT @branchID = branch_id FROM TBL_BRANCH WHERE row_id = @branch;                  
            SELECT @chal = @chal_row_id             
                  
            SELECT @crledger = tds_nature2ledger FROM getTDSData WHERE tdsvendor2bus_cust = @cust;            
               
   SELECT @tds_per = tds FROM getTDSData WHERE tdsvendor2bus_cust = @cust;                  
            SELECT @drledger = bus_cust_ledger2ledgers FROM tbl_bus_cust WHERE row_id = @cust;                  
           SET @year = (SELECT top 1 ROW_ID FROM TBL_FIN_YEAR WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(year1 AS DATE) AND CAST(year2 AS DATE));            
            
                  
   select @crledger = row_id from tbl_ledgers where row_id=@crledger                    
      -- validations                  
     IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @crledger)                    
    THROW 51000, 'TDS Credit Ledger is not assigned. Please link the ledger.', 1;                    
                    
     IF NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @drledger)                    
        THROW 51001, 'Party Ledger  is not assigned. Please link the vendor ledger.', 1;                  
                   
    set @amount = round((isnull(@total_amt,0)*isnull(@tds_per,0))/100 ,2)           
            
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
            EXEC dbo.sp_CreateRowID 1, 134, @voucher_detail_row_id_dr OUTPUT;                  
                  
            SET @remark = 'PAY. NO.- ' + @pay_no_numsch + ', TDS PAID TO : ' + @custname +                  
                           ',  AGAINST OTHERPURCHASE NO: ' + @chal_id;                  
      print @remark            
            -- Insert Records                  
            INSERT INTO TBL_BILL_RECEIPTS (                  
                row_id, billdate, receipt_type, bill_number, receipt_type2app_elm, bill_for2bus_cust,                  
                bill_type2app_elm, bill_createdfor2bus_acc, bill_createdfor2bus_dept,                  
                bill_createdby2user, total_inv_rec_amt, bill_recfor2branch, _f_row_id, _f_obj_id,                  
                bill_remarks, adv_type2app_list,doc_approval_date,doc_approval_status2app_elm,doc_approval_user                  
            )                  
            VALUES (                  
                @recrow_id, @date, 'P1PAY', @pay_no_numsch, 268435632, @cust, 268435631, @acc,                  
                @dept, @user, @amount, @branch, @chal_row_id, 122, 'TDS', @voucher_trnas_type,@date,805308800,@user                  
            );                  
                  
            INSERT INTO tbl_BILL_CHALLANS_DET (                  
                row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan, recd_amt                  
            )                  
            VALUES (                  
                @recdetrow_id, @amount, @recrow_id, @chal, @amount                  
            );                  
                  
            INSERT INTO TBL_VMASTER (                  
                ROW_ID, IS_EDIT, CREATE_DATE, VCH_REMARKS, DOC_NUM, VCH_DATE,                  
                VCH_BELONGS2FIN_YEAR, VCH_CREATEDBY2USER, VCH_CREATEDFOR2BUS_ACC,                  
                VMASTER2BUSDEPT, VMASTER2BRANCH, VMASTER2VOUCHERTYPE, VCH_STATUS2APP_ELM,                  
                _F_ROW_ID, _F_OBJ_ID, SERIES_ID, chqno, chqdate,Approval_dt,Vmaster_Approval2app_elm,vmaster_Approval2user  ,Trans_type2app_list                   
            )                  
            VALUES (                  
                @vmaster_row_id, 0, @date, @remark, @chal_id, @date, @year, @user, @acc,               
                @dept, @branch, 268435460, 268435547, @recrow_id, 131, @seriesId, NULL, NULL,@date,805308800,@user  ,@voucher_trnas_type                
            );                  
                  
            INSERT INTO tbl_voucher_detail (                  
                row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM                  
            )                  
            VALUES (                  
                @voucher_detail_row_id_cr, @amount, @crledger, @vmaster_row_id, 268435634                  
            );                  
                  
            INSERT INTO tbl_voucher_detail (                  
                row_id, amount, VOUCHERDETAIL2LEDGERS, VOUCHERDETAIL2VMASTER, VCH_AMT_TYPE2APP_ELM                  
            )                  
            VALUES (                  
                @voucher_detail_row_id_dr, @amount, @drledger, @vmaster_row_id, 268435687                  
            );                  
                  
            EXEC dbo.sp_CreateRowID 1, 135, @refrow_id OUTPUT;                  
                  
            INSERT INTO [dbo].[TBL_REFERENCE] (                  
                row_id, amount, referenceid, referencedate, ref_vch_no2voucherdetail,                  
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm                  
            )                  
            VALUES (                  
                @refrow_id, @amount, @chal_id, @date, @voucher_detail_row_id_dr,                  
                @branch, 268435683, 268435687                  
            );              
             
   update tbl_challen_head set TDS_AMT=@amount where row_id= @chal_row_id             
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