if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getChargesList') and type = 'P')
begin
   drop procedure lgt_sp_getChargesList;
end

go

CREATE OR ALTER PROC [dbo].[lgt_sp_getChargesList]
AS
BEGIN

    DECLARE @ChrgeTypeBP INT,
            @ChrgeTypeBPText VARCHAR(250);

    SELECT TOP 1
        @ChrgeTypeBP = row_id,
        @ChrgeTypeBPText = name
    FROM tbl_app_list_elm
    WHERE elm_ref = 'BILLING_BP';

    SELECT
        c.title,
        c.chrg_code,
        c.row_id,
        @ChrgeTypeBP AS Charge_Type_Code,
        @ChrgeTypeBPText AS Charge_Type_Text,
        CAST(0 AS FLOAT) AS chrg_value
    FROM TBL_CHRG_TMPL_DET a
    JOIN TBL_CHRG_TMPL_DEF b
        ON a.chrg_tmpl_det2chrg_tmpl_def = b.row_id
    JOIN tbl_chrg_head c
        ON c.row_id = a.chrg_tmpl_det2chrg_head
    WHERE tml_id = 'LRCS'
    ORDER BY
        CASE
            WHEN c.title = 'CM Charges' THEN 1
            WHEN c.title = 'GRC' THEN 2
            WHEN c.title = 'Hamali..' THEN 3
            WHEN c.title = 'OSC' THEN 4
            WHEN c.title = 'DAMRAGE' THEN 5
            ELSE 999
        END;

END;
--CREATE proc [dbo].[lgt_sp_getChargesList]            
--as            
--begin        
--declare @ChrgeTypeBP int, @ChrgeTypeBPText varchar(250)        
--select top 1 @ChrgeTypeBP=row_id,@ChrgeTypeBPText=name from tbl_app_list_elm where elm_ref = 'BILLING_BP';        
        
        
--select c.title, c.chrg_code, c.row_id, @ChrgeTypeBP as Charge_Type_Code,           
--@ChrgeTypeBPText as Charge_Type_Text,cast(0 as float) as chrg_value         
--from TBL_CHRG_TMPL_DET a             
--join TBL_CHRG_TMPL_DEF b on a.chrg_tmpl_det2chrg_tmpl_def = b.row_id             
--join tbl_chrg_head c  on  c.row_id = a.chrg_tmpl_det2chrg_head            
--where tml_id ='LRCS'            
--End   

go


