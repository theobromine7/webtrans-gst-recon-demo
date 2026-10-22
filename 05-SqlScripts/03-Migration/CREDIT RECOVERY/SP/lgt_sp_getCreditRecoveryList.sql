if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCreditRecoveryList') and type = 'P')
begin
   drop procedure lgt_sp_getCreditRecoveryList;
end

go

  

CREATE procedure [dbo].[lgt_sp_getCreditRecoveryList]                          
 @nLoginBranch int,                          
 @sUmbrellaSearchText varchar(30),  
 @TransportMode int=-1,
 @party int=-1,
 @lIsShowOpenCreditInvoiceList bit   
 , @fromDate datetime = null,
 @toDate datetime = null
as                          
begin       
Declare @CREDITINVOICE int       
    
 --select top 1000                          
 -- a.row_id as RowId, a.recovery_id as InvoiceNo, 
 --   isnull((  tc.fname + ' ' + tc.lname) ,'')as assignePerson
 -- , isnull(format(a.recovery_date, 'dd/MM/yyyy'),'') as CreateDate
      
 --from TBL_CREDIT_RECOVERY_HEAD a                   
 --  left join TBL_CONTACT tc  on tc.row_id=a.assignperson2contact   
 --  inner join TBL_CREDIT_RECOVERY_DETAILS rd on rd.recovery_det2recovery_head=a.row_id
 --  inner join TBL_LR_HEAD lr on rd.lrid2lr=lr.row_id
 --where                        
                         
     
                        
 --  1 = case                          
 --  when @sUmbrellaSearchText ='%' then 1                          
 --  when (lr.lr_id like @sUmbrellaSearchText  ) then 1                          
                           
 --  else 0                          
 -- end    
  
 --   and  1 = case                          
 --  when @party =-1 then 1                          
 --  when a.assignperson2contact = @party then 1                          
                           
 --  else 0                          
 -- end 
 --     AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))
 --     AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))    
 --order by a.row_id desc;                  
  SELECT TOP 1000
    a.row_id AS RowId,
    a.recovery_id AS InvoiceNo,
    ISNULL(tc.fname + ' ' + tc.lname, '') AS assignePerson,
    ISNULL(FORMAT(a.recovery_date, 'dd/MM/yyyy'), '') AS CreateDate
FROM TBL_CREDIT_RECOVERY_HEAD a
LEFT JOIN TBL_CONTACT tc 
    ON tc.row_id = a.assignperson2contact
WHERE
(
    @party = -1 
    OR a.assignperson2contact = @party
)
AND
(
    @fromDate IS NULL 
    OR a.create_dt >= @fromDate
)
AND
(
    @toDate IS NULL 
    OR a.create_dt < DATEADD(DAY, 1, @toDate)
)
AND
(
    @sUmbrellaSearchText = '%'
    OR EXISTS (
        SELECT 1
        FROM TBL_CREDIT_RECOVERY_DETAILS rd
        INNER JOIN TBL_LR_HEAD lr 
            ON rd.lrid2lr = lr.row_id
        WHERE rd.recovery_det2recovery_head = a.row_id
        AND lr.lr_id LIKE @sUmbrellaSearchText
    )
)
ORDER BY a.row_id DESC;               
end; 
GO
