  

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCollArea' and type = 'P')
begin
   drop procedure lgt_sp_SelectCollArea;
end

go
create procedure lgt_sp_SelectCollArea(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),
 @sFromDate Date,
 @sToDate Date,
 @sFromBranches varchar(2000)
)     
as  
begin   
declare @aFromBranches table (branch_row_id int primary key);
insert into @aFromBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sFromBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);
  select distinct a.row_id as Code,name as Text
  from TBL_COLL_HEAD HD 
  inner join @aFromBranches b on b.branch_row_id=HD.coll_from_br2site
LEFT OUTER JOIN TBL_AREA a
ON a.row_id =HD.coll_to2area

where (HD.create_dt between @sFromDate and @sToDate )




end;  
  