/* 
   Date          : 29-04-2024
   SP Name       : Migrate LHS and GDM id generation scheme to new migrated tables 
   Description   : This is one time script but has some logic to check that one branch should not be migrated twice 
                   if script is run twice or more times by mistake
   Special Note  : Two SPs were written to do migration one at time before save for logged in branch not needed now
   					 (a) lgt_sp_migrateBranchToNewGdmIdScheme (b) lgt_sp_migrateBranchToNewLhsNoScheme					
*/
	declare @aBranchRowIds table (  
		branch_row_id int primary key,  
		id_counter int  
	);		

	/* Migrate GDM counters for all branches */   
	begin transaction;
	
	insert into @aBranchRowIds (branch_row_id, id_counter)
	select des_row_id, cntr from tbl_num_sch 
	where src_tbl_id = 42
	and   des_tbl_id = 12 
	and   des_row_id > 0
	and   des_row_id not in (
		select des_row_id from tbl_num_sch 
		where src_tbl_id = 42
		and   des_tbl_id = 12 
		group by des_row_id
		having count(*)> 1
	);
	
	insert into s_gdm_num_scheme
		(branch_row_id, gdm_counter)
	select branch_row_id, id_counter
	from @aBranchRowIds
	where branch_row_id not in (
		select branch_row_id from s_gdm_num_scheme
	); 
	
	delete from @aBranchRowIds;
	commit;	
	
	/* Migrate LHS counters for all branches */   
	begin transaction;
	
	insert into @aBranchRowIds (branch_row_id, id_counter)
	select des_row_id, cntr from tbl_num_sch 
	where src_tbl_id = 46
	and   des_tbl_id = 12 
	and   des_row_id > 0	
	and   des_row_id not in (
		select des_row_id from tbl_num_sch 
		where src_tbl_id = 46
		and   des_tbl_id = 12 
		group by des_row_id
		having count(*)> 1
	);	
	
	insert into s_lhs_num_scheme
		(branch_row_id, lhs_counter)
	select branch_row_id, id_counter
	from @aBranchRowIds
	where branch_row_id not in (
		select branch_row_id from s_lhs_num_scheme
	);
	
	delete from @aBranchRowIds;
	commit;
