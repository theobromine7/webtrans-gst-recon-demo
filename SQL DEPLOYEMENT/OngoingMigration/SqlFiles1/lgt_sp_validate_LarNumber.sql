
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_validate_LarNumber') and type = 'P')
begin
 drop procedure lgt_sp_validate_LarNumber;
end
go

Create PROCEDURE lgt_sp_validate_LarNumber  -- lgt_sp_validate_LarNumber '2136'
(
    @nLhsRowIds VARCHAR(MAX) 
)

AS
BEGIN

select lhsh.lhs_no as doc_id 
from tbl_lar_head larh with(nolock)
inner join tbl_lhs_head lhsh with(nolock) on lhsh.row_id=larh.lar_lhs2lhs_head
where larh.lar_lhs2lhs_head in (SELECT value FROM STRING_SPLIT(@nLhsRowIds, ','))

end





