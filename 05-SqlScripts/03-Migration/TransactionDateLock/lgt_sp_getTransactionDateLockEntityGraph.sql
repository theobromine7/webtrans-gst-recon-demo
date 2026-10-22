if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getTransactionDateLockEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getTransactionDateLockEntityGraph;
end
go


create PROCEDURE lgt_sp_getTransactionDateLockEntityGraph   
(  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    PRINT 'Starting procedure execution with @nEntityRowId = ' + CAST(@nEntityRowId AS VARCHAR(10));

    SELECT   
        t.row_id,  
        t.role2access_class AS Role_Code,  
        a.title AS Role_Text,  
        t.branch2branch AS Branch_Code,  
        b.branch_name AS Branch_Text,  
        t.lock_date,  
        t.document_type2document_types AS DocumentType_Code,  
        d.doc_type AS DocumentType_Text         
    FROM   
        tbl_transaction_date_lock t  
  left join tbl_access_class a with (nolock) on a.row_id = t.role2access_class  
  left join tbl_branch b with (nolock) on b.row_id = t.branch2branch  
  left join TBL_document_types d with (nolock) on d.row_id = t.document_type2document_types  
  
    WHERE   
        t.row_id = @nEntityRowId;

  PRINT 'Query execution completed. Number of rows affected: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
END




