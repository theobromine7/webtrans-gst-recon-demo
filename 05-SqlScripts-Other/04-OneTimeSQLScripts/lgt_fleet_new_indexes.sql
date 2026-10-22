/* 
	Date			: 13-03-2024
	Description	: All changes to Fleet & FTL LHS data model as needed for migration from ASPX to new architecture
*/
set quoted_identifier on

/* ==== All 3 indexs for LHS FK on tbl_lr_head, tbl_lr_charges and tbl_gdm_head ===== */
declare @sFleetLhsIndexes varchar(800) = 'lr_head_lhs_head_fk,lr_charges_lhs_head_fk,gdm_head_lhs_head_fk', @nIndexCount int = 0;

select @nIndexCount = (
	select count(*)
	from sys.objects t inner join sys.indexes i on t.object_id = i.object_id
	where lower(i.name) in  (select lower(val) from dbo.fn_String_To_Table(@sFleetLhsIndexes,',',1))
);

if (@nIndexCount = 3) begin
	drop index lr_head_lhs_head_fk on tbl_lr_head;
	drop index lr_charges_lhs_head_fk on tbl_lr_charges;
	drop index gdm_head_lhs_head_fk on tbl_gdm_head;
	print 'all 3 ' + @sFleetLhsIndexes + ' indexes dropped';
end;

create index lr_head_lhs_head_fk
on tbl_lr_head (lr_head2fleet_lhs_head)
where lr_head2fleet_lhs_head is not null;

create index lr_charges_lhs_head_fk
on tbl_lr_charges (lr_charges2fleet_lhs_head)
where lr_charges2fleet_lhs_head is not null;

create index gdm_head_lhs_head_fk
on tbl_gdm_head (gdm_head2fleet_lhs_head)
where gdm_head2fleet_lhs_head is not null;

print 'all 3 ' + @sFleetLhsIndexes + ' indexes re-created';

go
