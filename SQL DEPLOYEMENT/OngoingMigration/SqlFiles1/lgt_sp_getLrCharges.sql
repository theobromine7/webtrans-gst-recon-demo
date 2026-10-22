
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getLrCharges') AND type = 'P')
BEGIN  
    DROP PROCEDURE lgt_sp_getLrCharges;
END;
GO
CREATE PROCEDURE lgt_sp_getLrCharges  
AS  
BEGIN  
    
   select  
        (b.rank * -1) AS row_id,   
        CAST(0 AS float) AS amount,   
        CAST(0 AS float) AS transporter_amount,    
        CAST(c.row_id AS varchar) AS ChargeHead_Code,   
        c.title AS ChargeHead_Text,   
        SUBSTRING(c.chrg_code, 2, LEN(c.chrg_code)) AS ChargeCode,  
        b.rank  
    FROM tbl_chrg_tmpl_def a  
    JOIN tbl_chrg_tmpl_det b ON b.chrg_tmpl_det2chrg_tmpl_def = a.row_id  
    JOIN tbl_chrg_head c ON b.chrg_tmpl_det2chrg_head = c.row_id  
    WHERE a.tml_id = 'LR';  
END;  
 