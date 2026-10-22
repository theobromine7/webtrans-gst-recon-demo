/* 
	Date			: 09-03-2024, 10-03-2024
	Description	: For Batco two fields needed to apply last miles local delivery contract apply
*/
set quoted_identifier on

/* tbl_settlement_detail */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_settlement_detail'
	and   lower(a.name) in ('hamali_amount', 'ddr_amount', 'chrg_dtls_row_id')
)
begin
	alter table tbl_settlement_detail 
		add hamali_amount float null, ddr_amount float null, chrg_dtls_row_id int null;
	print 'new columns hamali_amount, ddr_amount, chrg_dtls_row_id added in table tbl_settlement_detail';
end else
	print 'new columns hamali_amount, ddr_amount, chrg_dtls_row_id already exists in table tbl_settlement_detail';

go

