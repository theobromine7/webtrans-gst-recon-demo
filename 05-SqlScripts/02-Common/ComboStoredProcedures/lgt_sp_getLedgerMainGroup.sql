/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getLedgerMainGroup
   Description   : This SP will get all site branches for passed row ids of controlling branches, optionally filters on 
	                user assigned row id (which will be normally logged in user row id)
	                22-08-2025 Updated quick way to limit site branches to user assigned branches only	                
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLedgerMainGroup' and type = 'P')
begin
   drop procedure lgt_sp_getLedgerMainGroup;
end

go

create procedure lgt_sp_getLedgerMainGroup(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
	
		
			select top (@nTopRows)
				cast(m.row_id as varchar) as Code, m.groupname as Text
				 from TBL_MAINGROUP m;		
		
end;

go

