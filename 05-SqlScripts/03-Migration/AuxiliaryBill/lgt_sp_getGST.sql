

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getGST') and type = 'P')
begin
   drop procedure lgt_sp_getGST;
end

go




CREATE proc [dbo].[lgt_sp_getGST]        
as        
begin        
select cgst_reg as CGST,sgst_reg as SGST,igst_reg as IGST,ugst_reg as UGST,* from TBL_GST_TAX_DTLS with(nolock)        
end   
  