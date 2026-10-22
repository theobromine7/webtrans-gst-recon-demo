if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectReciept') and type = 'P')
	drop procedure lgt_sp_SelectReciept;

go	

--  select * from s_combo_dialog_config where id = 'SelectBillReciept'
--SELECT chal_for2bus_cust,* FROM TBL_CHALLEN_HEAD_SALES where chal_for2bus_cust= 269233460
 ----lgt_sp_SelectReciept  200,'%','%','',269233460,536872858,630910374
CREATE procedure lgt_sp_SelectReciept 
    @nTopRows INT ,                               
    @sUserSearchText VARCHAR(30) = NULL,                
    @sUmbrellaSearchText VARCHAR(30) = NULL,            
    @sExcludeRowIds VARCHAR(2000) = NULL  
	,@PartyRowId int
	,@BranchRowId int,
	 @ExcludeCode VARCHAR(max) = '' 
	 ,@AssigneeRowid int=-1
	 ,@isSuperBilling int=0



	-- comma-separated row_ids to exclude
AS
BEGIN
   SET NOCOUNT ON;

    -- Split @sExcludeRowIds into a table variable (assumes SQL Server 2016+ STRING_SPLIT)
    DECLARE @ExcludedIds TABLE (row_id INT);
    IF @sExcludeRowIds IS NOT NULL AND @sExcludeRowIds <> ''
    BEGIN
        INSERT INTO @ExcludedIds (row_id)
        SELECT TRY_CAST(value AS INT) 
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE ISNUMERIC(value) = 1;
    END

    SELECT DISTINCT 
	top ( @nTopRows ) 
          A.row_id as Code ,
        A.challen_id AS Text,
        A.Create_dt,
		a.grand_Total as total_amount,
        a.grand_Total - isnull(a.Total_Received_Amount,0) as Total_amount,
		a.chal_for2bus_cust,
		a.grand_Total - isnull(a.Total_Received_Amount,0) as Balance,
		(select cust_name from tbl_bus_cust where row_id=a.chal_for2bus_cust)as party,
	 ISNULL(E.sbillingparty2bus_cust, 0) AS superbillParty_rowid,
	 (select cust_name from TBL_BUS_CUST where row_id=E.sbillingparty2bus_cust) as superbillParty_Text,
  B.branch_name AS Chal_createdby_branch_BRANCH_NAME
  , (select elm_ref from tbl_app_list_elm where row_id=a.chal_type2app_elm) as ChalType
 
	FROM dbo.TBL_CHALLEN_HEAD_SALES AS A
    LEFT JOIN dbo.TBL_BRANCH AS B ON A.chal_createdby2branch = B.row_id
    LEFT JOIN dbo.TBL_BUS_ACC AS C ON A.chal_createdfor2bus_acc = C.row_id
	LEFT JOIN dbo.TBL_APP_LIST_ELM AS D ON A.chal_type2app_elm = D.row_id
    LEFT JOIN dbo.TBL_BUS_CUST AS E ON A.chal_for2bus_cust = E.row_id

    WHERE 

        (@sUserSearchText IS NULL OR A.challen_id LIKE @sUserSearchText + '%') AND
        (@sUmbrellaSearchText IS NULL OR A.challen_id LIKE @sUmbrellaSearchText + '%') AND
        (NOT EXISTS (
            SELECT 1 FROM @ExcludedIds ex WHERE ex.row_id = A.row_id
        ) OR @sExcludeRowIds IS NULL)
		
		and ((a.chal_for2bus_cust=@PartyRowId and @isSuperBilling=0 )or((a.chal_for2bus_cust=@PartyRowId or E.party_belongsto_customer=@PartyRowId )  and @isSuperBilling=1  ))
		and A.Total_amount > isnull(a.Total_Received_Amount,0)
		   and   1 = case                                                               
     when @AssigneeRowid =-1 then 1                           
   when  A.assigne2contact=@AssigneeRowid then 1                                                   
                                                               
     else 0                                                               
    end 
			 
            AND ISNULL(a.isFinal, 0) = 1
			--and isnull(a.currency2cur,0)=@CurrencyRowId
			
			and (
            ISNULL(@ExcludeCode, '') = ''
            OR A.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )--added for exclude combo row_id
	
END;


 -- select   top 1 * from TBL_CHALLEN_HEAD_SALES
   --select * from tbl_app_list_elm where name='CR'