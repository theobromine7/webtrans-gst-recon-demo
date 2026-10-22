
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getTransactionDateLockList') and type = 'P')
begin
 drop procedure lgt_sp_getTransactionDateLockList;
end
go

create PROCEDURE lgt_sp_getTransactionDateLockList
    (
        @sUmbrellaSearchText VARCHAR(30)
    )
AS
BEGIN
    SELECT TOP 1000
        t.row_id,
        isnull(a.title,'') AS Role,
        isnull(b.branch_name,'') AS Branch,
        t.lock_date,
        isnull(d.doc_type,'') AS DocumentType

    FROM tbl_transaction_date_lock t
    left JOIN tbl_access_class a WITH (NOLOCK) ON a.row_id = t.role2access_class
    left JOIN tbl_branch b WITH (NOLOCK) ON b.row_id = t.branch2branch
    left JOIN TBL_document_types d WITH (NOLOCK) ON d.row_id = t.document_type2document_types
    WHERE (a.title LIKE '%' + @sUmbrellaSearchText + '%')
        OR (b.branch_name LIKE '%' + @sUmbrellaSearchText + '%')
        OR (d.doc_type LIKE '%' + @sUmbrellaSearchText + '%')
    ORDER BY t.row_id DESC;
	  
    PRINT 'Query executed successfully: SELECT TOP 1000 ...';
END;