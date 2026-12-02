IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_additional_exp_trip_posting') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_additional_exp_trip_posting;
END;
GO 

CREATE PROCEDURE lgt_additional_exp_trip_posting  
(  
     @nLhsHeadRowId VARCHAR(MAX),     
     @nLoginBranch INT,     
     @nLoginUser INT = 0    
)  
AS  
BEGIN  
    SET NOCOUNT ON;

   
    DECLARE @sCustomErrMsg VARCHAR(MAX),
            @vch_remarks VARCHAR(MAX),
            @TripAdditionalExp FLOAT = 0,
            @TripAdditionalExpLedger INT; 

    DECLARE @homeCurrency INT, 
            @TripCurrency INT, 
            @exchangeamount FLOAT = 0, 
            @tripdate DATETIME2, 
            @TripNo VARCHAR(MAX);

    DECLARE @chlndate DATETIME, 
            @DriverRowId INT,                 
            @chal_createdby2branch INT, 
            @chal_createdfor2bus_acc INT, 
            @chal_createdfor2bus_dept INT,                               
            @chal_createdby2user INT,                              
            @chal_for2bus_cust INT, 
            @lhsno VARCHAR(20);

    
    SELECT @homeCurrency = ISNULL(def_value, 0)
    FROM TBL_APP_CONFIG_VAR
    WHERE var_name = 'LGT_HOME_CURRENCY';

    
    SELECT 
        @lhsno = Lhs_no, 
        @chlndate = create_dt,
        @chal_createdby2branch = lhs_org_br2branch,                      
        @chal_createdfor2bus_acc = lhs_created2bus_acc,
        @chal_createdfor2bus_dept = lhs_created2bus_dept, 
        @chal_createdby2user = lhs_create2user,   
        @DriverRowId = driver2drivermaster,                 
        @chal_for2bus_cust = lhs_veh_vendor2bus_cust,
        @TripCurrency = ISNULL(currency2currency, 0), 
        @tripdate = create_dt,
        @TripNo = lhs_no
    FROM tbl_lhs_head WITH (NOLOCK) 
    WHERE row_id = @nLhsHeadRowId;

    -- Driver Ledger Validation Check
    DECLARE @Vendorledger INT = 0, @siteid INT = 1;                     
       
    SELECT @Vendorledger = ISNULL(emp_ledger2ledgers, 0) 
    FROM tbl_employee_master 
    WHERE row_id = @DriverRowId;
       
    IF ISNULL( @Vendorledger, 0) = 0                       
    BEGIN                      
        SET @sCustomErrMsg = REPLACE('Lhs Driver not linked with the Ledger, save process aborted', '{0}', @lhsno);                      
        GOTO Custom_Error_Exit;                      
    END;                  

  
    DECLARE @AddExpType INT = dbo.rwf_fn_getAppListElmRowId('TRANSACTION_TYPE', 'AddExp_Expence');
    DECLARE @vmaster_row_id INT = 0, @vmaster2vouchertype INT = 0, @vch_doc_type2app_elm INT = 0, @finYearID INT = 0;                      
                           
    SELECT @vch_doc_type2app_elm = row_id 
    FROM TBL_APP_LIST_ELM WITH (NOLOCK) 
    WHERE elm_ref = 'LHS'     
      AND list_elm2app_list IN (SELECT ROW_ID FROM TBL_APP_LIST WITH (NOLOCK) WHERE LIST_REF = 'CHALLAN_DOC_TYPE');                      
              
    SELECT @vmaster2vouchertype = row_id  
    FROM TBL_VOUCHERTYPE WITH (NOLOCK) 
    WHERE vt_name = 'Journal';                        
                            
    SELECT TOP 1 @finYearID = row_id 
    FROM TBL_FIN_YEAR WITH (NOLOCK) 
    WHERE (YEAR(year1)) = YEAR(@chlndate) - 1                       
      AND (YEAR(year2)) = YEAR(@chlndate);                        
                               
   
    IF (@TripCurrency <> @homeCurrency)
    BEGIN
        SELECT TOP 1 @exchangeamount = ISNULL(exchange_rate, 0)
        FROM tbl_forex_rate
        WHERE from_currency2currency = @TripCurrency
          AND to_currency2currency = @homeCurrency
          AND rate_date >= CAST(@tripdate AS DATE)
          AND rate_date < DATEADD(DAY, 1, CAST(@tripdate AS DATE))
        ORDER BY rate_date DESC;

        IF @exchangeamount = 0                      
        BEGIN                      
            SET @sCustomErrMsg = REPLACE('Selected Currency Exchange rate not available please entry for that currency, save process aborted', '{0}', @TripNo);                      
            GOTO Custom_Error_Exit;                      
        END;     
    END;
    ELSE
    BEGIN
        SET @exchangeamount = 1;
    END;

    -- Aggregate Calculation
    SELECT @TripAdditionalExp = SUM(
        CASE  
            WHEN @TripCurrency IN (1,3) THEN ISNULL(ae.amt_in_usd, 0)
            WHEN @TripCurrency = 2 THEN ISNULL(ae.amt_in_zmw, 0)
            ELSE ISNULL(ae.amount, 0)
        END
    )
    FROM TBL_LHS_ADDITIONAL_EXP ae
    WHERE ae.lhs_addexp2lhs_head = @nLhsHeadRowId;
         
    IF (ISNULL(@TripAdditionalExp, 0) <> 0)
    BEGIN
        -- Generate Header ID
        SELECT @vmaster_row_id = offset FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 133;                               
        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 133;                                                    
        SELECT @vmaster_row_id = POWER(2,28)*@siteid + ISNULL(@vmaster_row_id, 1);                                    
                              
        DECLARE @series_idAddexp VARCHAR(50);                      
        DECLARE @tblseries_idAddexp TABLE (InvoiceNumber VARCHAR(50));                      
        
        INSERT INTO @tblseries_idAddexp(InvoiceNumber) 
        EXEC lgt_sp_GetCashSeriesNumber @nLoginBranch;                            
        
        SELECT @series_idAddexp = InvoiceNumber FROM @tblseries_idAddexp;                       
                                         
        INSERT INTO tbl_vmaster (row_id, vch_date, vch_remarks, create_date, doc_num, vmaster2vouchertype, vmaster2branch, vmaster2busdept, vch_createdfor2bus_acc, vch_createdby2user, vch_belongs2fin_year, vch_status2app_elm, series_id, vch_doc_type2app_elm, is_edit, _f_row_id, _f_obj_id, exchange_rate, vmaster2currency, transactiontype2applist)       
        VALUES (@vmaster_row_id, @chlndate, @vch_remarks, GETDATE(), @lhsno, @vmaster2vouchertype, @chal_createdby2branch, @chal_createdfor2bus_dept, @chal_createdfor2bus_acc, @chal_createdby2user, @finYearID, 268435647, @series_idAddexp, @vch_doc_type2app_elm, 0, @nLhsHeadRowId, 46, @exchangeamount, @TripCurrency, @AddExpType); 

     
        DECLARE @Debit_RowID INT = 268435687, 
                @Credit_RowID INT = 268435634;   
        
        DECLARE @vdetails_row_id INT;  
        
        SELECT @vdetails_row_id = offset FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134;                                                                                                                                                                                                                                            
        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134;                                         
        SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id, 1); 

        INSERT INTO TBL_VOUCHER_DETAIL (row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers, vch_amt_type2app_elm, narration, actual_amount, exchange_rate)                                                      
        VALUES (@vdetails_row_id, @TripAdditionalExp * @exchangeamount, @vmaster_row_id, @TripAdditionalExpLedger, @Debit_RowID, 'DEBIT', @TripAdditionalExp, @exchangeamount); 

     
        IF EXISTS (SELECT 1 FROM TBL_LHS_ADDITIONAL_EXP WHERE lhs_addexp2lhs_head = @nLhsHeadRowId)
        BEGIN
            DECLARE @AddExpLedger INT,
                    @AddExpAmount FLOAT,
                    @ChargeHeadName NVARCHAR(200);

            DECLARE curAddExp CURSOR LOCAL FAST_FORWARD FOR
                SELECT  
                    ch.chrg_expenses2ledger,
                    SUM(CASE  
                        WHEN @TripCurrency IN (1,3) THEN ISNULL(ae.amt_in_usd, 0)
                        WHEN @TripCurrency = 2 THEN ISNULL(ae.amt_in_zmw, 0)
                        ELSE ISNULL(ae.amount, 0)
                    END) AS TotalAmount,
                    MAX(ch.title) 
                FROM TBL_LHS_ADDITIONAL_EXP ae
                INNER JOIN tbl_chrg_head ch ON ae.exp2chrghead = ch.row_id
                WHERE ae.lhs_addexp2lhs_head = @nLhsHeadRowId
                GROUP BY ch.chrg_expenses2ledger;

            OPEN curAddExp;
            FETCH NEXT FROM curAddExp INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;

            WHILE @@FETCH_STATUS = 0
            BEGIN
                IF @AddExpLedger IS NULL OR NOT EXISTS (SELECT 1 FROM tbl_ledgers WHERE row_id = @AddExpLedger)
                BEGIN
                    SET @sCustomErrMsg = REPLACE('Ledger Not Available for Additional Expense Charge Head {0}, save process aborted', '{0}', ISNULL(@ChargeHeadName, 'Unknown'));
                    
                    CLOSE curAddExp;
                    DEALLOCATE curAddExp;
                    GOTO Custom_Error_Exit;
                END;

                SELECT @vdetails_row_id = offset FROM tbl_rowids WITH (UPDLOCK) WHERE tbl_id = 134;
                UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134;
                SELECT @vdetails_row_id = POWER(2,28)*@siteid + ISNULL(@vdetails_row_id, 1);

                INSERT INTO TBL_VOUCHER_DETAIL (row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers, vch_amt_type2app_elm, narration, actual_amount, exchange_rate)
                VALUES (@vdetails_row_id, @AddExpAmount * @exchangeamount, @vmaster_row_id, @AddExpLedger, @Credit_RowID, 'CREDIT', @AddExpAmount, @exchangeamount);

                FETCH NEXT FROM curAddExp INTO @AddExpLedger, @AddExpAmount, @ChargeHeadName;
            END;

            CLOSE curAddExp;
            DEALLOCATE curAddExp;
        END;
    END;

   
    RETURN;


Custom_Error_Exit:
    IF ISNULL(@sCustomErrMsg, '') <> ''
    BEGIN
        RAISERROR(@sCustomErrMsg, 16, 1);
    END;
END;
GO