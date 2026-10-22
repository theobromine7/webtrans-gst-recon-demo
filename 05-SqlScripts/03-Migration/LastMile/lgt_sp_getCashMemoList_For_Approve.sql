IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getCashMemoList_For_Approve') 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getCashMemoList_For_Approve;
END
GO



Create PROCEDURE [dbo].[lgt_sp_getCashMemoList_For_Approve]     
    @FromDate DATE,                                                                                                                        
    @ToDate DATE,   
    @nLoginBranch INT = 0,   
    @nLoginUser INT = 0,   
    @sUmbrellaSearchText VARCHAR(30),    
    @lIsShowOpenCashMemoList BIT                    
AS                    
BEGIN         
    SET NOCOUNT ON;  
  
    DECLARE @ApprovechallenRowId INT = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');             
    DECLARE @InitiatedchallenRowId INT = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE');   
    DECLARE @ModeofPaymentCredit INT = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','Credit');   
    DECLARE @ModeofPaymentCash INT = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');   
    DECLARE @ToPayLr INT = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');   
   
  
    SELECT TOP 200                    
        a.row_id AS RowId,   
        a.challen_id AS InvoiceNo,  
  
        ISNULL(lrTop.lr_id, '') AS LRIDs,    
  
        FORMAT(a.create_dt, 'dd/MM/yyyy') AS CreateDate,                    
        ISNULL(a.total_amount,0) AS TotalAmount,  
        ISNULL(a.TDS,0) AS TDS,  
        ISNULL(a.Deduction,0) AS Deduction,  
        ISNULL(settlementAmounts.DoorDeliveryAmount,0) AS DoorDeliveryAmount,  
        ISNULL(settlementAmounts.HamaliAmount,0) AS HamaliAmount,  
        ISNULL(a.Total_Received_Amount,0) AS TotalReceivedAmount,  
  
        ISNULL(bc.cust_name, '') AS CustomerName,                
        ISNULL(a.chal_note,'') AS Remark,      
  
        ISNULL(b.name,'') AS ModeofReceipt,    
        ISNULL(a.receiptmode2AppElm, -1) AS ModeofReceiptCode,  
        ISNULL(a.transaction_id, '') AS ChequeTransactionNo,  
        FORMAT(a.transaction_date, 'yyyy-MM-dd') AS ChequeTransactionDate,  
        ISNULL(a.bank2ledger, -1) AS BankLedgerCode,  
        ISNULL(ledger.sub_name, '') AS BankLedger,  
        ISNULL(appStatus.name,'') AS [Approve Status],  
        ISNULL(c.name,'') AS Status   
       --, ISNULL(c.elm_ref,'') AS StatusRef  
  
    FROM TBL_CHALLEN_HEAD_SALES a WITH(NOLOCK)  
  
  
    LEFT JOIN tbl_app_list_elm b WITH(NOLOCK)   
        ON ISNULL(a.receiptmode2AppElm,0) = b.row_id       
  
    LEFT JOIN tbl_app_list_elm c WITH(NOLOCK)   
        ON ISNULL(a.chal_status,0) = c.row_id     
  
    LEFT JOIN TBL_APP_LIST_ELM appStatus WITH(NOLOCK)  
        ON appStatus.row_id = a.approvestatus2applist  
  
    LEFT JOIN TBL_BUS_CUST bc WITH(NOLOCK)  
        ON bc.row_id = a.chal_for2bus_cust  
    LEFT JOIN TBL_LEDGERS ledger WITH(NOLOCK)  
        ON ledger.row_id = a.bank2ledger  
  left join TBL_CHALLEN_DETAILS_SALES cd on cd.chal_for2chal_head=a.row_id  
  left join TBL_LR_HEAD lr on lr.row_id=cd.chal_for2challr_head  
     
    OUTER APPLY (  
        SELECT TOP 1 lr.lr_id  
        FROM TBL_CHALLEN_DETAILS_SALES d WITH(NOLOCK)  
        INNER JOIN TBL_LR_HEAD lr WITH(NOLOCK)  
            ON lr.row_id = d.chal_for2challr_head  
        WHERE d.chal_for2chal_head = a.row_id  
        ORDER BY lr.row_id DESC  
    ) lrTop  
  
    OUTER APPLY (  
        SELECT  
            SUM(ISNULL(sd.ddr_amount,0)) AS DoorDeliveryAmount,  
            SUM(ISNULL(sd.hamali_amount,0)) AS HamaliAmount  
        FROM TBL_settlement_detail sd WITH(NOLOCK)  
        WHERE sd.challen2challen_head = a.row_id  
          AND ISNULL(sd.payment_status2app_elm,0) NOT IN (@ModeofPaymentCash, @ModeofPaymentCredit)  
    ) settlementAmounts  
  
    WHERE   
        a.chal_createdby2branch = @nLoginBranch   
        AND a.chal_sale_sub_type = 'CS'  
  
          
        AND (  
            (@lIsShowOpenCashMemoList = 1   
                AND a.isFinal = 1   
                AND (a.approvestatus2applist = @InitiatedchallenRowId or  a.approvestatus2applist is null))  
            OR  
            (@lIsShowOpenCashMemoList = 0   
                AND a.isFinal = 1   
                AND a.approvestatus2applist = @ApprovechallenRowId)  
      )  
  
       
        AND (  
            @sUmbrellaSearchText = '%'   
            OR a.challen_id LIKE @sUmbrellaSearchText  
            OR CAST(a.total_amount AS VARCHAR) LIKE @sUmbrellaSearchText  
        )  
  
       
        AND CONVERT(DATE, a.create_dt) > '2025-01-25'  
  
        
        AND (  
            (ISNULL(a._F_obj_id,0) = 269   
                AND a.receiptmode2AppElm NOT IN (@ModeofPaymentCredit,  
    @ModeofPaymentCash))  
            --OR  
            --(ISNULL(a._F_obj_id,0) <> 269   
            --    AND a.receiptmode2AppElm NOT IN (@ModeofPaymentCredit))  
        )  
  
  AND ( (ISNULL(a._F_obj_id,0) <> 269 or   
            (ISNULL(a._F_obj_id,0) = 269   
                AND lr.lr_payment_type2app_elm  IN (@ToPayLr))  
              
        ))  
  
        
        AND (@FromDate IS NULL OR CAST(a.create_dt AS DATE) >= @FromDate)  
        AND (@ToDate IS NULL OR CAST(a.create_dt AS DATE) <= @ToDate)  
  
    ORDER BY a.row_id DESC;  
END