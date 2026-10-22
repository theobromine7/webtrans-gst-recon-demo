
CS num scheme migration as POC - actual source code files and deployement set:

	A) SQL Common new/changes to be deployed (090-SQL-Umbrella-Main\Code):

		lgt_all_num_scheme_tables.sql							(discuss/explain/verify)
		lgt_sp_get_current_legacy_counter.sql				(Alim/Archana)
		lgt_sp_get_next_document_no.sql
		new_num_scheme_data.sql									(Input/Review needed)

	B) SQL business logic changes to be deployed (091-SQL-Umbrella-01\CS\02-Sql)

		lgt_sp_manage_cs_doc_nos.sql							(Input/Review needed)
		...															(fetch files from SVN)
		...

	C) Dot.Net API changes (091-SQL-Umbrella-01\CS\01-Api)
		...                                            (fetch files from SVN)
		...

	D) Deployement Folder (091-SQL-Umbrella-01\CS\03-Build Files)
		cs-num-scheme.lst



							Friday 08 May 2026 - Num Scheme Migration Continue

	Agenda for discussions:
	
	A) SVN Structure (for SQL clean up to work only by Alim, Archana and Pradeep)
	
		070-SQL-Umbrella-Main  (all doc/XLS and core code files)
			Code                (all common code SQL kind of framework code)
		071-SQL-Umbrella-01	  (num scheme migration project)
			01-CS
			02-drs
		...
		072-SQL-Umbrella-02    (exception holistic design)
		...

	B) Random generator (is same size for doc types or variable length??)
		SELECT concat('dmy-',replace(cast(cast(CRYPT_GEN_RANDOM(11) as bigint) as varchar), '-','')); 
		select @@VERSION

	C) To be discussed
		1) scan all doc types to get idea on 'holistic' requirements and do design extn
		2) get legacy counter SP																								(archana/alim)
		
	D) CS (tbl_challen_head_sales.challen_id) as POC which can provide reusable code/design to 
	    next doc type
		3) Modify all SQL sps generating 'tbl_challen_head_sales.challen_id' document no convert it     (archana/alim)
    		to random or dummy doc no [this touch points may be 2, 3 or 20 it does not matter to point 5) 
			or even 4)]
		4) Identify all ASPX/JWF/angular UI & APIs which have CRUD save on 'tbl_challen_head_sales.challen_id' (archana/alim)
		5) write 'lgt_sp_manage_invoice_doc_nos' and call from all/API CRUD save                               (help on 3 points) 
		   - parameter? Only single row id of entiry or not
			- cascading of document no to which tables???
			- for main CRUD only gets called in insert or update also
			- delete action this will not be called
		
	E) Failure arrangement / design



select * from s_num_scheme_head
select * from s_num_scheme_counter

select * from sys.objects where type = 'U' and name like '%head_sales'

select len(challen_id) as challen_id_len, count(*) as len_count 
from TBL_CHALLEN_HEAD_SALES
group by len(challen_id)

select top 5 row_id, challen_id from TBL_CHALLEN_HEAD_SALES order by row_id desc

SELECT concat('dmy-',cast(CRYPT_GEN_RANDOM(11),varchar)) ; 

SELECT concat('dmy-',replace(cast( cast(CRYPT_GEN_RANDOM(11) as bigint) as varchar), '-','')); 
select @@VERSION

select * from tbl_bus_acc

	
	
	
											 Wednesday, 06 May 2026
	
	Agenda to "review execution flow" and what help needed from all:
	
	Thread 1 - Num scheme migration table by table (appear in deadlock and order has to be less spread out to 
	           more complex e.g. 'tbl_vmaster' may be most complex and 'tbl_temposheet_head' most simple but 
              we will take 1st table 'tbl_challen_head_sales' which may be medium complex 
	Thread 2 - Specific CRUD SP refactoring end to end (which appear in deadlocks more)
	Thread 3 - Surrounding tasks to facilitate execution e.g. write utility to monitor deadlocks in easy manner 
	           which will run daily 5 AM as windows service, send report to all seniors and support team
	
	~~~~~~~~~~~~~~~~~~~~ Execution flow for exceptions with 1st focus as deadlocks ~~~~~~~~~~~~~~~~~~~~
		
	Thread 1	
	1)	We have to go table by table mostly we can take 'tbl_challen_head_sales' (14 times in deadlock) 
	   - SNGT 1st focus
		- SVN 
	2) We have to identify all SQL code within all ASPX, JWF and Agnular SQL code base which is generating
	   doc no for this table and migrate "all touch points at once" from code pattern 0 to 1
     - data model (done) s_num_scheme_head, 	s_num_scheme_counter
	  - get next doc no SP (done) - 'lgt_sp_get_next_document_no'
	  - Add app variable (pending) - 'lgt_doc_type_variation' (string) Pradeep create SQL script today
	  - get legacy doc no counter SP (pending) - 'lgt_sp_wrapper_get_legacy_counter' Pradeep will give skeleton today
	
	   - identify 'tbl_challen_head_sales' CRUD touch points and proceed to next steps
		()
		- ()
		
		
		E:\04-MVP-Repository\SQL-Cleanup-01
	Thread 3
	3) Write deadlock reporting tool/utlity and place it as windows service to run daily @5 AM. This will Allow
	   us to monitor our progress on deadlocks
   
	Thread 1		
	4) Take next 2 to 3 more tables - repeat migration steps

	Thread 2
   5) Review now we can	refactor whole SPs involved in deadlocks
		
	~~~~~~~~~~~~~~~~~~~~ Check point ~~~~~~~~~~~~~~~~~~~~
		

								








													  Thursday, 29 April 2026
           (Due to some family issues need to work from Home will call Alim/Archana or Gmeet as needed)    

	1) Yesterday discussed below points on 'new document no generation design'Agenda (new document no generation design)
		a) Unique way to identify doc type series in 'tbl_num_sch'                       (not clear)
		b) See demo of new num scheme and config data 												(column 'serial_no' to 'document_type')
		c) Overall design, strategy and approach of migration from 'tbl_num_sch' to new  (looked ok to all except Finacial Year)
		d) 1st SP dead lock pair we can use this new design/migrated num generation SP   (4 doc types need to be migrated)
	
	2) Allow me to summarize and talk to Alim (as needed to Archana & Vinayak)          (summary will be updated to all) 

  
SELECT ROUTINE_DEFINITION 
FROM INFORMATION_SCHEMA.ROUTINES 
WHERE ROUTINE_NAME = 'lgt_sp_extended_postSaveReceiptEntity' 
AND ROUTINE_TYPE = 'PROCEDURE';

select top 5 * from sys.objects where type = 'P' and name like 'lgt%' order by create_date desc

SELECT definition 
FROM sys.sql_modules 
--WHERE object_id = OBJECT_ID('lgt_sp_extended_postSaveReceiptEntity')
WHERE object_id = 371505844
and  definition like '%insert%tbl_vmaster%'

select * from sys.objects where type = 'P' and name like 'lgt%' order by create_date desc

SELECT OBJECT_NAME(object_id), definition 
FROM sys.sql_modules 
WHERE definition like '%insert%tbl_vmaster%'

select lower(b.name) as sp_name, b.create_date, b.modify_date, a.definition
from sys.sql_modules a, sys.objects b
where a.object_id= b.object_id
and   b.type = 'P'
and   a.definition like '%insert%into%tbl_challen_head_sales%'
order by b.create_date desc, b.modify_date desc

select lower(b.name) as sp_name, b.create_date, b.modify_date, lower(a.definition) as defination
from sys.sql_modules a, sys.objects b
where a.object_id= b.object_id
and   b.type = 'P'
and   defination like '%insert%into%tbl_challen_head_sales%'
--and   definition like '%insert%tbl_vmaster%'
--and   definition like '%sp_getnextnumschemeforall%'
order by b.create_date desc, b.modify_date desc


code pattern vesion 0 1) begin { generated SQL { post save SP { extn SP } } end   => actual document nos in main transaction
code pattern vesion 1 1)  { gen<begin>erated SQL { post save SP { extn SP <end> begin { docs update } end } } end   => dummy to actual document nos in another

1) main save failed   (printing dummy)
2) main save success (docs updation failed)
   - option 1 - API lock meachanism (failed dummy, 


1) 4 document types (header and detail counter)
2) Two sps 
   option 1 - remove document gen SPs calls  (code pattern 1)
	   - dummy parameter to be send to both sps  (poco.document = file.getfilename())
		- write another single SP or two sps to dummy to actual sps
   option 2 - replace document SPs calls to new SPs (code pattern 0)
	
	



Agenda (new document no generation design)
	1) Unique way to identify series in 'tbl_num_sch'  
	2) See demo of new num scheme and config data (initial counter as 2 or 1)
	
	3) Overall design, strategy and approach of migration from 'tbl_num_sch' to new 
	4) 1st SP dead lock pair we can use this new design/migrated num generation SP


	select * from tbl_num_sch
	select distinct src_tbl_id,des_tbl_id,rel_nm from tbl_num_sch
	select distinct src_tbl_id,rel_nm from tbl_num_sch where cntr > 1

	select top 5
		src_tbl_id, rel_nm, count(*) as count 
	from tbl_num_sch
	group by src_tbl_id, rel_nm
	order by count(*) desc

	select top 5
		src_tbl_id, rel_nm, des_tbl_id, count(*) as count 
	from tbl_num_sch
	group by src_tbl_id, des_tbl_id, rel_nm
	order by count(*) desc

select * from tbl_nms

lgt_sp_GetCashInvoiceNumber

select * from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)
and  des_row_id = 268437094

select distinct src_tbl_id,	des_tbl_id
from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)

select distinct src_tbl_id
from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)

select * from tbl_nms where tbl_id in (133,269,1001,1003)


select * from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)
and  des_row_id = 268437094

select src_tbl_id,	des_tbl_id, cntr
from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)
and des_row_id = 268436269

select * from tbl_nms where tbl_id in (133,269,1001,1003)
select * from TBL_DOCUMENT_TYPES


select distinct src_tbl_id
from tbl_num_sch
where src_tbl_id in (
	select tbl_id from tbl_nms where name in ('challen_head_sales','settlement_head','temposheet_head','vmaster')
	)



27 April 2026

lgt_sp_postSaveCashInvoiceEntity
	1) Process notes ()
	
lgt_sp_postSaveDRSEntity
	- TBL_TEMPOSHEET_HEAD
	- TBL_CHALLEN_HEAD_SALES
	- TBL_VMASTER
lgt_sp_postSaveSettlementEntity
	 - TBL_Settlement_Head
	 - TBL_CHALLEN_HEAD_SALES
	 - TBL_VMASTER
	 
	2) Tables 
		select * from sys.objects where name in 
		('TBL_CHALLEN_HEAD_SALES','TBL_CHALLEN_DETAILS_SALES','tbl_CHALLEN_CHARGES_SALES',
		'TBL_VMASTER','TBL_VOUCHER_DETAIL',
		'TBL_LR_HEAD',
		'TBL_settlement_detail')

		-- jwf_sp_lr_postInsertLrEntry
		-- lgt_sp_postSaveDRSEntity
		-- lgt_sp_extended_postSaveSettlementEntity
		-- lgt_sp_postSaveSettlementEntity 

lgt_sp_postSaveDRSEntity



select format(creation_dt,'yyyy-MM-dd'), count(*) 
from tbl_lr_head 
where creation_dt > '2026-04-15'
group by format(creation_dt,'yyyy-MM-dd')
order by format(creation_dt,'yyyy-MM-dd') desc


select top 5 row_id, lr_id, format(creation_dt,'yyyy-MM-dd') from tbl_lr_head order by creation_dt

select count(*) from TBL_CHALLEN_HEAD_SALES

select coreqry.*
from (
select format(create_dt,'yyyy-MM-dd') as create_date, count(*) as count
from TBL_CHALLEN_HEAD_SALES 
where create_dt > '2025-11-01'
group by format(create_dt,'yyyy-MM-dd')
) coreqry
order by coreqry.create_date desc

select top 5 * from TBL_CHALLEN_HEAD_SALES order by create_dt desc


select top 5 coreqry.*
from (
select format(create_dt,'yyyy-MM-dd') as create_date, count(*) as count
from TBL_CHALLEN_HEAD_SALES 
where create_dt > '2025-11-01'
group by format(create_dt,'yyyy-MM-dd')
) coreqry
order by coreqry.count desc

select top 5 row_id, create_dt from TBL_CHALLEN_HEAD_SALES order by create_dt desc
select top 5 * from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head=589971949

select top 5 row_id, chal_charges2charg_head from TBL_CHALLEN_CHARGES_SALES where chal_charges2charg_head=589971949

SELECT CAST(event_data AS XML) AS DeadlockGraph
	FROM sys.fn_xe_file_target_read_file('system_health*.xel', NULL, NULL, NULL)
	WHERE object_name = 'xml_deadlock_report';

	
	/* count = 4 */	
	SELECT CAST(event_data AS XML) AS DeadlockXml, CAST(event_data AS text) as DeadlockStr
	FROM sys.fn_xe_file_target_read_file('system_health*.xel', NULL, NULL, NULL)
	WHERE object_name = 'xml_deadlock_report'
	and   CAST(event_data AS text) like '%postSavedrs%'

	/* count = 6 */	
	SELECT CAST(event_data AS XML) AS DeadlockXml, CAST(event_data AS text) as DeadlockStr
	FROM sys.fn_xe_file_target_read_file('system_health*.xel', NULL, NULL, NULL)
	WHERE object_name = 'xml_deadlock_report'
	and   CAST(event_data AS text) like '%postSaveCash%'	

	/* count = 2 */	
	SELECT CAST(event_data AS XML) AS DeadlockXml, CAST(event_data AS text) as DeadlockStr
	FROM sys.fn_xe_file_target_read_file('system_health*.xel', NULL, NULL, NULL)
	WHERE object_name = 'xml_deadlock_report'
	and  CAST(event_data AS text) like '%postSaveCash%' 
	and CAST(event_data AS text) like '%postSaveSettle%'

	/* count = 3 */	
	SELECT CAST(event_data AS XML) AS DeadlockXml, CAST(event_data AS text) as DeadlockStr
	FROM sys.fn_xe_file_target_read_file('system_health*.xel', NULL, NULL, NULL)
	WHERE object_name = 'xml_deadlock_report'
	and   CAST(event_data AS text) like '%SP_GETNEXTNUMSCHEMEFORALL%'




