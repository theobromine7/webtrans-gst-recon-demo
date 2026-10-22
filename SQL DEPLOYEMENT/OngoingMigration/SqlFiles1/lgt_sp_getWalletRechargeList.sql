
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getWalletRechargeList') and type = 'P')
begin
 drop procedure lgt_sp_getWalletRechargeList;
end
go

--   lgt_sp_getWalletRechargeList  '%%'  
    
  create PROCEDURE lgt_sp_getWalletRechargeList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
   SELECT TOP 1000
        Wal.row_id,
       -- Wal.agent2bus_cust,
		-- Wal.agent2bus_cust as Agentparty_Code,
		isnull((select cust_name from tbl_bus_cust where  Wal.agent2bus_cust = row_id), '') as Customer,	
        isnull(Wal.transaction_id, '') as 'Transaction Id',
        isnull(Wal.amount, '') as Amount,
       -- Wal.payment_mode2app_elm,
		-- Wal.payment_mode2app_elm as PaymentMode_Code, 
		 isnull((select top 1 name from tbl_app_list_elm where  Wal.payment_mode2app_elm = row_id), '') as 'Payment Mode',
       -- Wal.QR_string,
	     --PS.QR_string, 
       -- Wal.reference_no,
       -- Wal.status,
	   isnull(PS.payment_status, '') as 'Payment Status',
        isnull(Wal.created_by, '') as 'Created By',
        Wal.created_on as 'Created Date'
    FROM
        TBL_WALLET_RECHARGE Wal WITH (NOLOCK)    
    LEFT JOIN tbl_payment_status PS WITH (NOLOCK)
       ON Wal.transaction_id = PS.transaction_id
   WHERE   
    Wal.transaction_id LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY Wal.row_id DESC;  
  END;    

