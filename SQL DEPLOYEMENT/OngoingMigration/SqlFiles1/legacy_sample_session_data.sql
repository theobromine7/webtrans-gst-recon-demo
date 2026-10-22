SET QUOTED_IDENTIFIER ON

if exists (select 1 from s_legacy_session_data where legacy_session_id = 'fghg67678777jkut')
	update s_legacy_session_data
	set legacy_session_data = '
		{
			 "LoginBranch":{
				 "Code":"268435724",
				 "Text":"STR-SATARA"
			 },
			 "LoginAccount":{
				 "Code":"268435457",
				 "Text":"Poona Ranchi Cargo Movers Pvt Ltd"
			 },
			 "LoginDept":{
				 "Code":"268435502",
				 "Text":"SALES"
			 },
			 "LoginUser":{
				 "Code":"268435552",
				 "Text":"RCPL"
			 },
			 "LoginUserAccessClass":{
				 "Code":"268435520",
				 "Text":"Admin"
			 },
			 "LoginGodown":{
				 "Code":"-1",
				 "Text":""
			 },
			 "FinancialYear":"2022-2023"
		 }'
	where legacy_session_id = 'fghg67678777jkut';		 
else 	
	insert into s_legacy_session_data
	(legacy_session_id, legacy_session_data)
	values 
	 (
		 'fghg67678777jkut',
		 '{
			 "LoginBranch":{
				 "Code":"268436378",
				 "Text":"PNQ"
			 },
			 "LoginAccount":{
				 "Code":"268435457",
				 "Text":"Poona Ranchi Cargo Movers Pvt Ltd"
			 },
			 "LoginDept":{
				 "Code":"268435502",
				 "Text":"SALES"
			 },
			 "LoginUser":{
				 "Code":"268435552",
				 "Text":"RCPL"
			 },
			 "LoginUserAccessClass":{
				 "Code":"268435520",
				 "Text":"Admin"
			 },
			 "LoginGodown":{
				 "Code":"-1",
				 "Text":""
			 },
			 "FinancialYear":"2022-2023"
		 }'
	 );
 
 go
 
