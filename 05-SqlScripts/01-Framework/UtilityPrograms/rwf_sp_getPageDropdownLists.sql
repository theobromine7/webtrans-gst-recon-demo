/* 
	Date			: 01-10-2023
	SP Name		: rwf_sp_getPageDropdownLists
	Description	: Rafai web framework utilties SP to get dropdown lists organized by list name as key
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getPageDropdownLists' and type = 'P')
begin
	drop procedure rwf_sp_getPageDropdownLists;
end

go                              
  
create procedure rwf_sp_getPageDropdownLists 
(  
 @sAppListRefNames varchar(2000),
 @lFilterOnActive bit = 0	
)   
as   
begin   
	declare @nListRowId int = 0, @lIsAppListDataCleaned bit = (select cast(def_value as bit) from TBL_APP_CONFIG_VAR where upper(var_name) = 'RWF_IS_APPLIST_ACTIVE_FLAG_CLEANED');	

	declare @aDropdownLists table (    
		AppListRowId int null,    
		AppListName varchar(150) null,    
		Code int null,    
		Text varchar(150) null,    
		RefText varchar(150) null,  
		IsDefault int null, 
		Position  int null 
	 ); 
	
	/* Either app variable not present in DB or value is null */
	set @lIsAppListDataCleaned = isnull(@lIsAppListDataCleaned,0);
	
	if (@lFilterOnActive = 1 and @lIsAppListDataCleaned = 1)
		insert into @aDropdownLists
			select  
			a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text,
			b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position  
			from tbl_app_list a, tbl_app_list_elm b  
			where b.list_elm2app_list = a.row_id  
			and isnull(b.active,1) = 1
			and a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))  
			and a.list_ref not in ('VEHICLE_TYPES');
	else 
		insert into @aDropdownLists
			select  
			a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text,
			b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position  
			from tbl_app_list a, tbl_app_list_elm b  
			where b.list_elm2app_list = a.row_id  	
			and a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))  
			and a.list_ref not in ('VEHICLE_TYPES');
	
 if charindex('BRANCH', @sAppListRefNames) > 0    
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'BRANCH' as ListName, row_id as Code, branch_name as Text, null as RefText  ,0 as IsDefault,1 as Position   
   from tbl_branch
   where branch_status2app_elm = 268435547
 --  where row_id in (    
 --   select distinct a.billing_station2branch     
 --   from tbl_bus_cust a, tbl_app_list_elm b    
 --   where  branch_status2app_elm = 268435547
	----a.bc_status2app_elm = b.row_id    
 --  -- and   b.elm_ref = 'ACTIVE'    
 --   --and   a.billing_station2branch > 0    
 --   );    
    
      IF CHARINDEX('PO_NUMBER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'PO_NUMBER' As ListName,
	 row_id As Code,
	 po_number As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_PURCHASE_ORDER_HEAD
end;


if charindex('DOC_TYPE', @sAppListRefNames) > 0 
begin

SET @nListRowId = @nListRowId + 1;
	insert into @aDropdownLists  
	select 
		@nListRowId as RowId, 
		'DOC_TYPE' as ListName,
		doc.row_id as Code, 
		CASE 
        WHEN doc.row_id = 268435633 THEN 'DRS' 
        ELSE doc.doc_type 
    END AS Text, 
		null as RefText,
		0 as IsDefault, 
		1 as Position
	from 
		TBL_DOCUMENT_TYPES doc
		where
		doc.row_id in (268435577, 268435574,268435633)
	end;

	--if charindex('MONTH', @sAppListRefNames) > 0    
 --begin    
 -- set @nListRowId = @nListRowId + 1;    
 -- insert into @aDropdownLists    
 --  select @nListRowId as RowId, 'MONTH' as ListName,Month_No as Code, Month_Name as Text, upper(Month_Name) as RefText  ,0 as IsDefault,1 as Position   
 --         from dbo.Fun_Get_ALL_Months 
 --end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST
end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST
	end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST

end;
    
 if charindex('CONTRACT_CHARGE_HEADS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;      
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'CONTRACT_CHARGE_HEADS' as ListName, row_id as Code, title as Text, null as RefText ,0 as IsDefault,1 as Position    
   from tbl_chrg_head     
   where row_id not in (    
    select c.row_id    
    from tbl_chrg_tmpl_det a, tbl_chrg_tmpl_def b, tbl_chrg_head c    
    where a.chrg_tmpl_det2chrg_tmpl_def = b.row_id    
    and   a.chrg_tmpl_det2chrg_head = c.row_id    
    and   upper(b.tml_id) = 'CONTRACT'    
    );    
 end;        
     
 if charindex('LR_CHARGE_HEADS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;     
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'LR_CHARGE_HEADS' as ListName, row_id as Code, title as Text, title as RefText   ,0 as IsDefault,1 as Position  
   from tbl_chrg_head     
   where row_id in (    
    select c.row_id    
    from tbl_chrg_tmpl_det a, tbl_chrg_tmpl_def b, tbl_chrg_head c, tbl_bus_acc d    
    where a.chrg_tmpl_det2chrg_tmpl_def = b.row_id    
    and   a.chrg_tmpl_det2chrg_head = c.row_id    
   -- and   d.row_id = @nLoginBusAccRowId    
    and   d.lr_charges2chrg_tmpl = b.row_id    
    );    
 end;    
      
 if charindex('VEHICLE_TYPES', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select 0 as RowId, 'VEHICLE_TYPES' as ListName, a.row_id as Code, a.type_id as Text, a.row_id as RefText     ,0 as IsDefault,1 as Position 
  -- select @nListRowId as RowId, 'VEHICLE_TYPES' as ListName, a.row_id as Code,  (a.type_id +' | '+ cast(a.carry_capacity as varchar)) as Text, null as RefText     
   from tbl_vehicle_type a, tbl_app_list_elm b    
   where a.vehicle_status2app_elm = b.row_id    
   and   b.elm_ref = 'ACTIVE';    
 end;    
  
  if charindex('VEHICLE_TYPES_CAPACITY', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'VEHICLE_TYPES_CAPACITY' as ListName, a.row_id as Code,  cast(a.carry_capacity as varchar) as Text, a.row_id as RefText  ,0 as IsDefault,1 as Position    
   from tbl_vehicle_type a, tbl_app_list_elm b    
   where a.vehicle_status2app_elm = b.row_id    
   and   b.elm_ref = 'ACTIVE';    
 end;  
 if charindex('TDS_NATURE', @sAppListRefNames) > 0 
 BEGIN
	insert into @aDropdownLists  
	select @nListRowId as RowId, 'TDS_NATURE' as ListName,tds.row_id as Code, tds.tds_nature as Text,null as RefText  ,0 as IsDefault,1 as Position
	from 
		TBL_TDS_NATURE tds
	 join 
		TBL_APP_LIST_ELM b ON tds.tds_nature2app_elm = b.row_id
	where 
		LTRIM(RTRIM(upper(b.elm_ref))) = 'ACTIVE'
		end;
  
 if charindex('LR_MODIFICATION_REASONS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'LR_MODIFICATION_REASONS' as ListName, a.row_id as Code, b.reason as Text, b.reason as RefText  ,0 as IsDefault,1 as Position   
   from tbl_reason_details a, tbl_reason_master b, tbl_document_types c    
   where a.reason_det2reasonhead = b.row_id    
   and   a.reason_det2doctype = c.row_id    
   and   upper(c.doc_type) = 'LR'    
 end;    
    
 if charindex('COUNTRY', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'COUNTRY' as ListName, row_id as Code, country_name as Text, upper(country_name) as RefText ,0 as IsDefault,1 as Position    
   from tbl_country    
 end;    
 --

    
 if charindex('STATE', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'STATE' as ListName, row_id as Code, state_name as Text, upper(state_name) as RefText  ,0 as IsDefault,1 as Position   
   from tbl_state    
 end;  
 

    
 if charindex('VEHICLE_AGENT', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'VEHICLE_AGENT' as ListName, a.row_id as Code, a.cust_name as Text, upper(a.cust_name) as RefText   ,0 as IsDefault,1 as Position  
   from tbl_bus_cust a, tbl_app_list_elm b    
   where a.bc_type2app_elm = b.row_id    
   and  a.bc_status2app_elm=268435547    
   and   b.row_id = (    
    select y.row_id     
    from tbl_app_list_elm y, tbl_app_list x    
    where y.list_elm2app_list = x.row_id    
    and   x.list_ref = 'ACCOUNT_TYPES'    
    and   y.elm_ref = 'VEHICLE_AGENT'    
   );       
 end;     
        
     
   if charindex('PAYMENT_MODE', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
      insert into @aDropdownLists
    select
		@nListRowId as RowId, 
        'PAYMENT_MODE' as ListName,
		ale.row_id as Code,       
    ale.name as Text,         
    ale.elm_ref as RefText ,
	 0 AS IsDefault,
        1 AS Position
FROM 
    tbl_app_list_elm ale
JOIN 
    tbl_app_list al 
    ON ale.list_elm2app_list = al.row_id
WHERE 
    al.list_ref = 'BILL_RECEIPT_TYPES'  
    AND ale.active = 1
ORDER BY 
    ale.name;
 end;

IF CHARINDEX('DOC_NOT_OK', @sAppListRefNames) > 0
BEGIN
     print'DOC_NOT_OK'
   SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT 
        @nListRowId AS RowId, 
        'DOC_NOT_OK' AS ListName, 
        ale.row_id AS Code,
        ale.name  AS Text,
        UPPER(ISNULL(ale.elm_ref, '')) AS RefText,
        0 AS IsDefault,
        1 AS Position
    from 
	
	TBL_APP_LIST_ELM ale 
	
	join 
	TBL_APP_LIST al 
	on al.row_id=ale.list_elm2app_list 
    WHERE 
         al.list_ref='REASON_TYPE' 
		 and ale.elm_ref in ('Damage','Wet') 
		 and ale.active=1   
		
		 
end;



IF CHARINDEX('DEPARTMENT', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'DEPARTMENT' As ListName,
	 row_id As Code,
	 name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_DEPT

	 where [name] = 'TPT'
end;


IF CHARINDEX('ITEM_Unit', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'ITEM_Unit' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM

	 where 
	 	 list_elm2app_list =268435489
End;

IF CHARINDEX('LIST_ITEM', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'LIST_ITEM' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where row_id in (805308392,268435657,268435533)
End;

IF CHARINDEX('DOCUMENT_TYPE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'DOCUMENT_TYPE' As ListName,
	 row_id As Code,
	 doc_type As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position

	 from TBL_DOCUMENT_TYPES
	 where doc_type in ('lhs','ts','fm')
	 
End;


--IF CHARINDEX('PO_STATUS', @sAppListRefNames) > 0 
--BEGIN

--SET @nListRowId = @nListRowId + 1;

--INSERT INTO @aDropdownLists
--    SELECT 
--	 @nListRowId AS RowId,
--	 'PO_STATUS' As ListName,
--	 row_id As Code,
--	 [name] As Text,
--	 '' As refText,
--	 0 As IsDefault,
--	 1 As Position
--	 from TBL_APP_LIST_ELM

--	 where 
--	-- elm_ref in('APPROVED','INITIATED','REJECTED','APPROVAL_PENDING')
--	list_elm2app_list in ( 268435669,268435466)
--end;  

IF CHARINDEX('Unit', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'Unit' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM

	 where 
	 	 list_elm2app_list =268435489
end;

IF CHARINDEX('NATURE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'NATURE' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 268435472
end;

IF CHARINDEX('STATUS', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'STATUS' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 268435477
end;

IF CHARINDEX('ENGINE_TYPE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'ENGINE_TYPE' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 805306584
end;


IF CHARINDEX('DEDUCTION_REASON', @sAppListRefNames) > 0 
BEGIN
    SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT 
        @nListRowId AS RowId,
        'DEDUCTION_REASON' AS ListName,
        rs.row_id AS Code,
        rs.reason AS Text,
        '' AS refText,
        0 AS IsDefault,
        1 AS Position
    FROM TBL_REASON_MASTER rs
    INNER JOIN TBL_REASON_DETAILS rd ON rs.row_id = rd.reason_det2reasonhead
    INNER JOIN tbl_document_types d ON rd.reason_det2doctype = d.row_id
    WHERE d.doc_type = 'RECPAY';
END;


IF CHARINDEX('BANK_NAME', @sAppListRefNames) > 0 
BEGIN
    SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT 
        @nListRowId AS RowId,
        'DEDUCTION_REASON' AS ListName,
        
  a.ledger_row_id as Code, a.sub_name as Text ,
   '' AS refText,
        0 AS IsDefault,
        1 AS Position
 from (select distinct ledger_row_id, sub_name from vw_getledgerswithpayreconlyselectedbanks) a  
END;

IF CHARINDEX('COMPANY', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'COMPANY' As ListName,
	 row_id As Code,
	 name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_ACC
End;

IF CHARINDEX('CONTROLLINGBRANCH', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;
Declare @nControllingBranchTypeId int;

Select top 1 @nControllingBranchTypeId = row_id 
    From TBL_APP_LIST_ELM 
    where name = 'Controlling Branch';

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'CONTROLLINGBRANCH' As ListName,
	 row_id As Code,
	 branch_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BRANCH
	  where branch_type2app_elm = @nControllingBranchTypeId;
End;


IF CHARINDEX('CORPORATE_CUSTOMER', @sAppListRefNames) > 0
BEGIN
    SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT
        @nListRowId AS RowId,
        'CORPORATE_CUSTOMER' AS ListName,
        bc.row_id AS Code,
        bc.cust_name + '  (' + CAST(bc.user_def_id AS NVARCHAR(50)) + ')' AS Text,
        '' AS refText,
        0 AS IsDefault,
        1 AS Position
    FROM TBL_BUS_CUST bc
    INNER JOIN TBL_APP_LIST_ELM elm ON elm.row_id = bc.bc_type2app_elm

    WHERE bc.bc_type2app_elm = 268435515;

END;

IF CHARINDEX('SIDEBAR_MENU_NAME', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SIDEBAR_MENU_NAME' As ListName,
	 row_id As Code,
	 name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_COMPONENT_MASTER

	 where NavManuHead is null
End;


--      IF CHARINDEX('CURRENCY', @sAppListRefNames) > 0 
--BEGIN

--SET @nListRowId = @nListRowId + 1;

--INSERT INTO @aDropdownLists
--    SELECT 
--	 @nListRowId AS RowId,
--	 'CURRENCY' As ListName,
--	 row_id As Code,
--	 currency_name As Text,
--	 '' As refText,
--	 0 As IsDefault,
--	 1 As Position
--	 from TBL_CURRENCY
--end;  


   select * from @aDropdownLists order by AppListName, Position;   

end  
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'DOCUMENT_TYPE','SUPPLIER,TDS_NATURE,DEPARTMENT,ACCOUNT_TYPES,METRICS,GST_REMARK,VEHICLE_OWNER_TYPE,GDM_STATE,GDM_OPS_STATUS,VASULI_MEMO_TYPE';
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'PO_STATUS,Unit';
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'Unit'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'ENGINE_TYPE'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'MONTH'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'SIDEBAR_MENU_NAME'
go
