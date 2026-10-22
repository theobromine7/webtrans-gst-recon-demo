    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphWalletRecharge') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphWalletRecharge;
  end
  go
  
  --    lgt_sp_getEntityGraphWalletRecharge 2010
    
  CREATE PROCEDURE lgt_sp_getEntityGraphWalletRecharge  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
  --    SELECT TOP 1
  --      Wal.row_id,
  --     -- Wal.agent2bus_cust,
		-- Wal.agent2bus_cust as Agentparty_Code,
		--(select cust_name from tbl_bus_cust where  Wal.agent2bus_cust = row_id) as Agentparty_Text,	
  --      Wal.transaction_id,
  --      Wal.amount,
  --     -- Wal.payment_mode2app_elm,
		-- Wal.payment_mode2app_elm as PaymentMode_Code, (select top 1 name from tbl_app_list_elm where  Wal.payment_mode2app_elm = row_id) as PaymentMode_Text,
  --      Wal.QR_string,
  --      Wal.reference_no,
  --      Wal.status,
  --      Wal.created_by,
  --      Wal.created_on
  --  FROM
  --      TBL_WALLET_RECHARGE Wal WITH (NOLOCK)
  SELECT TOP 1
    Wal.row_id,
    Wal.transaction_id,
    Wal.amount,

    Wal.agent2bus_cust AS Agentparty_Code,
    cust.cust_name AS Agentparty_Text,

    Wal.payment_mode2app_elm AS PaymentMode_Code,
    elm.name AS PaymentMode_Text,

    Wal.QR_string,
    Wal.reference_no,
    Wal.status,
    Wal.created_by,
    Wal.created_on

FROM TBL_WALLET_RECHARGE Wal WITH (NOLOCK)

LEFT JOIN tbl_bus_cust cust WITH (NOLOCK)
    ON cust.row_id = Wal.agent2bus_cust

LEFT JOIN tbl_app_list_elm elm WITH (NOLOCK)
    ON elm.row_id = Wal.payment_mode2app_elm

    WHERE
        Wal.row_id = @nEntityRowId
  END










