  create or   alter  PROCEDURE [dbo].[lgt_sp_extended_postSaveSettlementEntity]          
(          
    @settHead INT,          
    @isNew BIT,          
    @LoginBranchID INT,          
    @finYearID VARCHAR(4) = NULL,        
    @LoginUserID INT = 0,      
    @sJsonEntity VARCHAR(MAX)          
)          
AS          
BEGIN          
          
    DECLARE @HAMALIAMT FLOAT = 0,           
            @DDRAMOUNT FLOAT = 0            
          
    DECLARE @doc_typerowid INT,          
            @vmaster2vouchertype INT,          
            @_f_obj_id INT = 273          
    DECLARE @setlementtype INT          
    SELECT @setlementtype = ISNULL(settlement_by,0) FROM TBL_Settlement_Head WHERE row_id = @settHead          
    SET @doc_typerowid = (SELECT row_id FROM TBL_DOCUMENT_TYPES WITH (NOLOCK) WHERE doc_type = 'set')                   
    SET @vmaster2vouchertype = (SELECT row_id FROM TBL_VOUCHERTYPE WITH (NOLOCK) WHERE vt_name = 'Receipt')                    
          
    DECLARE @vch_status2app_elm INT = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE')                      
    DECLARE @Debit_RowID INT = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT')                       
    DECLARE @Credit_RowID INT = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT')                       
          
    DECLARE @tdate DATETIME,            
            @LoginDeptID INT,          
            @LoginAccountID INT,          
            @settlementno VARCHAR(20)          
          
    SELECT           
        @tdate = create_dt,          
        @LoginAccountID = set_createdfor2bus_acc,          
        @LoginDeptID = set_createdfor2bus_dept,          
        @settlementno = settlement_no                     
    FROM TBL_Settlement_Head            
    WHERE row_id = @settHead                       
          
    DECLARE @BranchID INT      
             
          
          
    DECLARE branch_cursor CURSOR FOR          
    SELECT DISTINCT rec_branch2branch          
    FROM TBL_settlement_detail          
    WHERE set_for2st_head = @settHead          
      AND ISNULL(is_rec,0) = 1          
      AND ISNULL(is_posting_dn,0) = 0               
      AND rec_branch2branch IS NOT NULL          
          
    OPEN branch_cursor          
    FETCH NEXT FROM branch_cursor INTO @BranchID          
          
    WHILE @@FETCH_STATUS = 0          
    BEGIN          
          
             
        SELECT           
            @HAMALIAMT = SUM(ISNULL(hamali_amount,0)),          
            @DDRAMOUNT = SUM(ISNULL(ddr_amount,0))      
        FROM TBL_settlement_detail          
        WHERE set_for2st_head = @settHead          
          AND ISNULL(is_rec,0) = 1          
          AND ISNULL(is_posting_dn,0) = 0          
          AND rec_branch2branch = @BranchID          
             AND payment_status2app_elm IN (26835635, 168436108, 268435633,268435632)       

            
          
          
           
        --IF (@setlementtype <> 1)       
        --BEGIN           
        --    DELETE VD          
        --    FROM TBL_VOUCHER_DETAIL VD          
        --    INNER JOIN TBL_VMASTER VM ON VD.voucherdetail2vmaster = VM.row_id          
        --    WHERE VM._f_obj_id = @_f_obj_id          
        --      AND VM._f_row_id = @settHead          
        --      AND VM.vmaster2branch = @BranchID          
        --      AND VM.vch_doc_type2app_elm = @doc_typerowid          
        --      AND VM.vmaster2vouchertype = @vmaster2vouchertype          
          
        --    DELETE FROM TBL_VMASTER          
        --    WHERE _f_obj_id = @_f_obj_id          
        --      AND _f_row_id = @settHead          
        --      AND vmaster2branch = @BranchID          
        --      AND vch_doc_type2app_elm = @doc_typerowid          
        --      AND vmaster2vouchertype = @vmaster2vouchertype          
        --END          
          
             
        IF (@HAMALIAMT + @DDRAMOUNT) <> 0          
        BEGIN          
          
            DECLARE @TGCno VARCHAR(MAX) = ''          
            SELECT @TGCno = COALESCE(@TGCno + ', ', '') + LH.lr_id          
            FROM TBL_settlement_detail CDS          
            INNER JOIN TBL_LR_HEAD LH ON LH.row_id = CDS.lr2lr_head          
            WHERE CDS.set_for2st_head = @settHead      
              AND CDS.rec_branch2branch = @BranchID          
              AND ISNULL(is_rec,0) = 1          
              AND ISNULL(is_posting_dn,0) = 0          

            DECLARE @series_id VARCHAR(20)          
            EXEC lgt_sp_GetSeriesNumber @BranchID, @series_id OUTPUT          
          
            DECLARE @vmaster_row_id INT          
            EXEC lgt_sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT          
          
            DECLARE @vch_remarks VARCHAR(200)          
            SET @vch_remarks = 'Settlement no ' + @settlementno + ' Lrno : ' + @TGCno          
          
                  
            INSERT INTO TBL_VMASTER          
            (          
                row_id, vch_date, vch_remarks, create_date, doc_num,          
                vmaster2vouchertype, vmaster2branch, vmaster2busdept,          
                vch_createdfor2bus_acc, vch_createdby2user,          
                vch_belongs2fin_year, vch_status2app_elm,          
                series_id, vch_doc_type2app_elm,          
                is_edit, _f_row_id, _f_obj_id, APIEntry          
            )          
            VALUES          
            (          
                @vmaster_row_id, GETDATE(), @vch_remarks, GETDATE(), @settlementno,          
                @vmaster2vouchertype, @BranchID, @LoginDeptID,          
                @LoginAccountID, @LoginUserID,           
                0, @vch_status2app_elm,          
                @series_id, @doc_typerowid,          
                0, @settHead, @_f_obj_id, 0          
            )          
          
            DECLARE @vdetails_row_id INT          
          
                 
            IF @HAMALIAMT > 0          
            BEGIN          
                EXEC lgt_sp_CreateRowID 1, 134, @vdetails_row_id OUTPUT          
                DECLARE @HamaliLedgerrowid INT = (SELECT chrg_expenses2ledger FROM tbl_chrg_head WHERE chrg_code = '@HML')          
                
                INSERT INTO TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)            
                VALUES (@vdetails_row_id, @HAMALIAMT, @vmaster_row_id, @HamaliLedgerrowid, @Credit_RowID, 'Credit')          
            END          
          
                
            IF @DDRAMOUNT > 0          
            BEGIN          
                EXEC lgt_sp_CreateRowID 1, 134, @vdetails_row_id OUTPUT          
                DECLARE @ddrLedgerrowid INT = (SELECT chrg_expenses2ledger FROM tbl_chrg_head WHERE chrg_code = '@DDR')          
          
                INSERT INTO TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)            
                VALUES (@vdetails_row_id, @DDRAMOUNT, @vmaster_row_id, @ddrLedgerrowid, @Credit_RowID, 'Credit')          
            END          
          
                 
            DECLARE @DebitsTable TABLE (      
                LedgerID INT,      
                TotalAmount FLOAT      
            )      
            DELETE FROM @DebitsTable       
      
                 
            INSERT INTO @DebitsTable (LedgerID, TotalAmount)      
            SELECT       
                ISNULL((SELECT branches2ledgers FROM tbl_branch WHERE row_id = @BranchID), 0),      
                SUM(ISNULL(hamali_amount,0) + ISNULL(ddr_amount,0))      
            FROM TBL_settlement_detail      
            WHERE set_for2st_head = @settHead      
              AND rec_branch2branch = @BranchID      
              AND payment_status2app_elm = 268435632       
              AND ISNULL(is_rec,0) = 1          
              AND ISNULL(is_posting_dn,0) = 0      
            GROUP BY rec_branch2branch      
            HAVING SUM(ISNULL(hamali_amount,0) + ISNULL(ddr_amount,0)) > 0            
                  
            INSERT INTO @DebitsTable (LedgerID, TotalAmount)      
            SELECT       
                ISNULL(bank2Ledger, 0),      
                SUM(ISNULL(hamali_amount,0) + ISNULL(ddr_amount,0))      
            FROM TBL_settlement_detail      
            WHERE set_for2st_head = @settHead      
   AND rec_branch2branch = @BranchID      
              AND payment_status2app_elm IN (26835635, 168436108, 268435633)       
              AND ISNULL(is_rec,0) = 1          
              AND ISNULL(is_posting_dn,0) = 0      
            GROUP BY bank2Ledger      
            HAVING SUM(ISNULL(hamali_amount,0) + ISNULL(ddr_amount,0)) > 0      
      
                  
            DECLARE @CurLedgerID INT, @CurDebitAmt FLOAT      
                  
            DECLARE debit_loop_cursor CURSOR LOCAL FAST_FORWARD FOR      
            SELECT LedgerID, TotalAmount FROM @DebitsTable      
      
            OPEN debit_loop_cursor      
            FETCH NEXT FROM debit_loop_cursor INTO @CurLedgerID, @CurDebitAmt      
      
            WHILE @@FETCH_STATUS = 0      
            BEGIN      
                     
                EXEC lgt_sp_CreateRowID 1, 134, @vdetails_row_id OUTPUT          
      
                     
                IF ISNULL(@CurLedgerID, 0) = 0      
                BEGIN      
                    SET @CurLedgerID = ISNULL((SELECT bank2Ledger FROM TBL_Settlement_Head WHERE row_id = @settHead),       
                                              (SELECT branches2ledgers FROM tbl_branch WHERE row_id = @BranchID))      
                END      
      
                      
                INSERT INTO TBL_VOUCHER_DETAIL (row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers, vch_amt_type2app_elm, narration)            
                VALUES (@vdetails_row_id, @CurDebitAmt, @vmaster_row_id, @CurLedgerID, @Debit_RowID, 'Debit')          
      
                FETCH NEXT FROM debit_loop_cursor INTO @CurLedgerID, @CurDebitAmt      
            END      
                  
            CLOSE debit_loop_cursor      
            DEALLOCATE debit_loop_cursor      
      
        END          
          
        FETCH NEXT FROM branch_cursor INTO @BranchID          
    END          
          
    CLOSE branch_cursor          
    DEALLOCATE branch_cursor          
          
END