if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAuxBillCharges') and type = 'P')
begin
   drop procedure lgt_sp_getAuxBillCharges;
end
go
CREATE  PROCEDURE lgt_sp_getAuxBillCharges  
AS  
BEGIN  
    SELECT   
        (b.rank * -1) AS row_id,  
        CAST(0 AS FLOAT) AS amount,  
        CAST(0 AS FLOAT) AS transporter_amount,  
        c.row_id AS chal_charges2charg_head,  
        c.title AS ChargeText,  
        SUBSTRING(c.chrg_code, 2, LEN(c.chrg_code)) AS ChargeCode,  
        b.rank  
    FROM tbl_chrg_tmpl_def a  
    JOIN tbl_chrg_tmpl_det b   
        ON b.chrg_tmpl_det2chrg_tmpl_def = a.row_id  
    JOIN tbl_chrg_head c   
        ON b.chrg_tmpl_det2chrg_head = c.row_id  
    WHERE a.tml_id = 'AUXBILL';  
END;


