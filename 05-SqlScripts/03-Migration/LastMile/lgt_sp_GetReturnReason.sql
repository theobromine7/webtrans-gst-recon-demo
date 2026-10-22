if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetReturnReason') and type = 'P')
begin
   drop procedure lgt_sp_GetReturnReason;
end

go
    
CREATE proc lgt_sp_GetReturnReason        
as        
begin        
select -1 as Code, 'Please Select' as Text        
union        
select rm.row_id as Code,rm.reason as Text from TBL_REASON_DETAILS a  with (nolock)  inner join TBL_REASON_MASTER rm with (nolock) on rm.row_id=a.reason_det2reasonhead   inner join TBL_DOCUMENT_TYPES doc with (nolock)  on doc.doc_type ='SET'  and   
    
reason_det2doctype = doc.row_id      
        
end 
go


