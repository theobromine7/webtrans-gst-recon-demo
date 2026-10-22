IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'tbl_additional_charge_head') 
    AND type = 'U'
)
BEGIN
CREATE TABLE tbl_additional_charge_head (
	row_id int,
    	doc_no varchar(50),
	doc_date datetime2,
    	vendor2bus_cust INT,
	tds_nature2tds_nature INT,
   	payment_mode2app_elm int,
   	bank2ledgers INT,
	transaction_no varchar(50),
	transaction_date datetime2,
	remark varchar(1000),
	total_amount float,
	tds_amount float,
	rounding_amount float,
	grand_total	float	,

	branch2branch int,
	dept2bus_dept int,
	busacc2bus_acc int,
	fin_year2fin_year int,
   	create_date datetime2,
	create_user varchar(50),
	update_date datetime2,
	update_user varchar (50),
);

END
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'tbl_additional_charge_detail') 
    AND type = 'U'
)
BEGIN
CREATE TABLE tbl_additional_charge_detail (
	row_id int,
	parent2additional_charge_head int,
	doc_type2doc_type int,
	doc_row_id int,
	lr_row_ids	varchar (2000),
    	charge_head2chrg_head INT,
    	cost_center2cost_centres INT,   
    	amount FLOAT,
	is_billable bit, --- Add to bill
	billable_amount float,

);
end
