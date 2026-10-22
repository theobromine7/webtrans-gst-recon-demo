if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCreditRecoveryList') and type = 'P')
begin
   drop procedure lgt_sp_getCreditRecoveryList;
end

go

  
 -- [lgt_sp_getCreditRecoveryList] 268436333,'',-1,-268900825,1,'',''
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
    
 select top 1000                          
  a.row_id as RowId, a.recovery_id as InvoiceNo, 
    isnull((  tc.fname + ' ' + tc.lname) ,'')as assignePerson
  , isnull(format(a.recovery_date, 'dd/MM/yyyy'),'') as CreateDate
      
 from TBL_CREDIT_RECOVERY_HEAD a                   
   left join TBL_CONTACT tc  on tc.row_id=a.assignperson2contact     
 where                        
                         
     
                        
   1 = case                          
   when @sUmbrellaSearchText ='%' then 1                          
   when (a.recovery_id like @sUmbrellaSearchText  ) then 1                          
                           
   else 0                          
  end    
  
    and  1 = case                          
   when @party =-1 then 1                          
   when a.assignperson2contact = @party then 1                          
                           
   else 0                          
  end 
      AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))    
 order by a.row_id desc;                  
                 
end; 
GO
