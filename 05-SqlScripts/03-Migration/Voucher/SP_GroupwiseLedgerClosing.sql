------------select * from TBL_BRANCH where branch_name like 'JALNA CAS%'                                                                  
 --SELECT * FROM TBL_LEDGERS WHERE SUB_NAME LIKE '%sundry%'                 
alter procedure [dbo].[SP_GroupwiseLedgerClosing]         
   --268435493 , '01/01/2018','01/31/2018' , 268436691                         
  @LID INT,                                              
@D1 DATETIME,                                              
@D2 DATETIME ,         
 @Branch AS VARCHAR(MAX),                            
 @Currency AS VARCHAR(MAX)                           
                                           
                                                              
AS        
set ansi_warnings off                                              
--  DECLARE  @LID INT=268435493,                                              
--@D1 DATETIME='12/01/2021',                                              
--@D2 DATETIME ='12/22/2021'          
------,                            
                            
----@GODOWNID AS VARCHAR(MAX)                                          
                          
           
                        
DECLARE @TotalTable table(groupname varchar(100),sub_name varchar(100),ledgrowid int,                                              
row_id int,vchdate datetime,vchno varchar(50) , vchtype varchar(50),vchremarks varchar(1000), currency  varchar(1000),                                                                
infavour varchar(500),chqno varchar(100),chqdate datetime2,doc_num varchar(100),                                                                  
BranchName varchar(100),vmaster2branch int,vmaster2busdept int,vch_createdfor2bus_acc int,                                                                  
lid numeric,LedgerName varchar(100),                                                                 
opening float , Credit float,Debit float, closing float,oppsitLedName varchar(100)                                              
, createdUser int, username varchar(100) ,create_date datetime , sortrowid int                                            
)                                                                  
                                                                 
DECLARE @openingamt float ,@OpeningCredit float , @OpeningDebit float,@closing float                                                                                 
declare @closingDebit float, @closingCredit float      
                
if object_id ('tempdb..#tclosing') is not null      
drop table #tclosing      
                                                            
SELECT DISTINCT mg.groupname,led.sub_name as lsub_name,led.row_id lrow_id      
,v.row_id,v.vch_date,v.series_id as vchno ,VT.vt_name, v.vch_remarks  as vch_remarks ,((select currency_code from tbl_currency where row_id=v.vmaster2currency)+', '+convert(varchar,v.exchange_rate) ) as currency ,                                                 
     --+ ' ' +isnull(doc.docno,'')  as vch_remarks                                                 
  infavour,chqno,chqdate,doc_num,Branch_Name,                                                                  
     vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,l.voucherdetail2ledgers,sub_name,sub_openbal,                                                                
     case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit') then amount else 0 end as debit,                                                         
     case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit') then amount else 0 end as credit,                                                                
                         
                         
 ISNULL( (select  top 1  led.sub_name from TBL_VOUCHER_DETAIL d , tbl_ledgers Led where d.voucherdetail2ledgers = Led.row_id                                                               
     and d.voucherdetail2vmaster =l.voucherdetail2vmaster                                          
      and d.voucherdetail2ledgers <> l.voucherdetail2ledgers                        
     AND Led.ledgers2maingroup<>@LID  
     ),                       
     (select  top 1  led.sub_name from TBL_VOUCHER_DETAIL d , tbl_ledgers Led where d.voucherdetail2ledgers = Led.row_id                                                        
     and d.voucherdetail2vmaster =l.voucherdetail2vmaster                            
      and d.voucherdetail2ledgers <> l.voucherdetail2ledgers                                       
     AND Led.ledgers2maingroup=@LID))as OppsitLedgerName                       
                     
                     
                                     
     --sub_name        as OppsitLedgerName                       
     , v.vch_createdby2user                                              
     , u.login_id as Username ,v.create_date             
   into #tclosing                                       
   FROM dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                                                    
     dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                                                    
     dbo.TBL_LEDGERS AS led ON l.voucherdetail2ledgers = led.row_id INNER JOIN                                                    
     dbo.TBL_VOUCHERTYPE AS VT ON v.vmaster2vouchertype = VT.row_id INNER JOIN                                                    
     dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id LEFT OUTER JOIN                                              
     dbo.VIEW_DocNumber_forDCS_temporary AS doc ON doc.series_id = v.series_id and doc.row_id = v.row_id -- dnt remove                                                  
     --                                              
     LEFT OUTER JOIN TBL_USER AS u ON v.vch_createdby2user = u.row_id                                              
     LEFT OUTER JOIN TBL_MAINGROUP  AS mg ON led.ledgers2maingroup    = mg.row_id                                              
                                                   
   where mg.row_id  = @LID    -- AND led.row_id IN (  268441873,268441845 )                                           
     and (convert(date , vch_date) between @D1 and @D2)                      
     AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = v.vmaster2branch)                                        
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = v.vmaster2currency)                                       
     -- and v.vch_date >='05/21/2014'                                                            
   ORDER BY l.voucherdetail2ledgers,v.vch_date,v.row_id                                                 
                        
 --select * from #tclosing      
      
  if object_id ('tempdb..#tclosingsummary') is not null      
  drop table #tclosingsummary      
        
 select lrow_id , sum(debit)as debit,sum(credit) as credit into #tclosingsummary      
  from #tclosing       
 group by lrow_id      
      
 create index idxclosign  on #tclosingsummary(lrow_id)      
       
  if object_id ('tempdb..#top') is not null      
  drop table #top      
   select  isnull(row_id ,0) row_id ,isnull(sub_openbal,0) as opbal  into #top       
     from TBL_LEDGERS LED      
     where isnull(LED.ledgers2maingroup,0) IN  (@LID)      
  --SELECT     row_id   FROM  TBL_MAINGROUP          
  --WHERE    row_id  = @LID   )           
   create index idxdd on #top (row_id)           
  --select * from #top order by row_id      
  if object_id ('tempdb..#topdb') is not null      
  drop table #topdb      
  select isnull(voucherdetail2ledgers ,0) as voucherdetail2ledgers,sum(isnull(dbop,0)) as dbop, sum(isnull(crop,0)) as crop      
   into #topdb  from ( SELECT  l.voucherdetail2ledgers,      
 case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM with (nolock)       
 where elm_ref='debit')   then       
 isnull(sum(amount),0) end  as dbop,       
 case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM with (nolock)       
 where elm_ref='credit')   then       
 isnull(sum(amount),0) end  as crop      
  FROM                   
 dbo.TBL_VOUCHER_DETAIL AS l with (nolock)  INNER JOIN                      
 dbo.TBL_VMASTER AS v with (nolock) ON l.voucherdetail2vmaster = v.row_id INNER JOIN                      
 dbo.TBL_BRANCH AS Br with (nolock) ON v.vmaster2branch = Br.row_id        
 inner join   #top led on led.row_id = l.voucherdetail2ledgers                 
 where   (   convert(date , vch_date) < @D1)          
 group by l.voucherdetail2ledgers ,vch_amt_type2app_elm) as dd      
 group by  voucherdetail2ledgers      
      
 create index idxddb on #topdb (voucherdetail2ledgers)      
          --select * from #topdb where voucherdetail2ledgers =268435502      
             
 DECLARE @LedgerOpeningBal table(LID int,OpeningBal float,LedName  varchar(200))          
 insert into @LedgerOpeningBal       
 select op.row_id,      
 ROUND(isnull(op.opbal ,0)+ (isnull(amount,0))       
  + isnull(dr.dbop,0) - isnull(dr.crop,0),2),l.sub_name      
  from #top  op inner join tbl_ledgers l with (nolock) on l.row_id = op.row_id      
 left outer join  #topdb dr  with (nolock)on  dr.voucherdetail2ledgers = op.row_id       
 left outer join TBL_BRANCHLEDGER_OPENINIG v with (nolock) on v.branch_ledger2ledger =l.row_id      
          
      
      
      
                                     
DECLARE forward_cursor_x CURSOR FAST_FORWARD                                                                   
FOR   select groupname, lsub_name, lrow_id, row_id, vch_date, vchno,      
vt_name, vch_remarks,currency ,infavour ,chqno ,chqdate, doc_num, Branch_Name,      
vmaster2branch, vmaster2busdept ,vch_createdfor2bus_acc ,      
voucherdetail2ledgers, sub_name, sub_openbal, debit, credit,      
OppsitLedgerName ,vch_createdby2user ,Username ,create_date from #tclosing                                                 
   ORDER BY  voucherdetail2ledgers, vch_date, row_id           
                     
OPEN forward_cursor_x                                                                  
                      
 declare @counter as int                                  
 set @counter =1            
                                                                
DECLARE @ClosingBal float,                                                                   
  @opening float,                                                                   
  @LedOpenBal float,                                                                  
  @DebitBal float,                                                                   
  @Credit float,                                                                  
  @LegderID numeric,                                                                  
  @LedgerName varchar(100),                                                                  
  @NextLegderID numeric,                                                                  
  @vchdate datetime,                                                                  
  @rowId numeric ,@ledg numeric ,                                                                 
  @vchno varchar(50),                                                                  
  @vchtype varchar(50),                                                                  
  @vchremarks varchar(1000),
                                                                  
  @infavour varchar(500),                                                                  
  @chqno varchar(100),                                                                  
  @chqdate datetime2,                                                                  
  @doc_num varchar(100),                                                                  
  @BranchName varchar(100),                                                                  
  @vmaster2branch int,                                                                  
  @vmaster2busdept int,                                                               
  @vch_createdfor2bus_acc int,                                                   
  @OppsitLedger varchar(100)                                              
  , @createdUser int                                               
  , @username varchar(100)                                                
        ,@groupname varchar(100)                                         
    ,@sub_name varchar(100)                                              
        ,@Nextsub_name varchar(100)                                              
         ,@create_date datetime                                              
SET @ClosingBal = 0                                               
SET @opening = 0                                                                    
                                                    
FETCH NEXT FROM forward_cursor_x                                               
INTO  @groupname,@sub_name ,@ledg, @rowId, @vchdate, @vchno, @vchtype, @vchremarks,@currency, @infavour, @chqno, @chqdate, @doc_num, @BranchName,                                              
  @vmaster2branch, @vmaster2busdept ,@vch_createdfor2bus_acc, @LegderID,@LedgerName, @LedOpenBal,                                              
  @DebitBal,@Credit,@OppsitLedger , @createdUser                                                
  ,@username ,@create_date                                                    
                                                
          -------------------------        
   set @openingamt = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@LegderID   ),0)         
                                                            
           
      declare @fopeningamt as float = @openingamt               
         --select @ledg                       
                                        
WHILE (@@FETCH_STATUS = 0)                                                                  
 BEGIN         
 --select @NextLegderID,@LegderID ,@counter                                                                                    
  if @NextLegderID =@LegderID                                                       
    begin                                              
    if  @Nextsub_name =@sub_name                                               
         begin         
                                                 
             SET @opening = @ClosingBal                            
   SET @ClosingBal = @ClosingBal + (@DebitBal-@Credit)                                                           
             --SELECT @counter,@opening        
             set @closingDebit =isnull(@closingDebit ,0) + @DebitBal      
    set @closingCredit =isnull( @closingCredit,0) +@credit      
                                 
                                     
    INSERT @TotalTable  ----actual                                             
      VALUES (@groupname  ,@sub_name,@ledg,@rowId, @vchdate,@vchno,@vchtype, @vchremarks,@currency ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch ,                                                                  
      @vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName,      
    round(@opening,2), round(@Credit,2),round(@DebitBal,2),round(@ClosingBal,2),@OppsitLedger                                              
      ,@createdUser,@username,@create_date,@counter)       
  -- declare @v as varchar(30) =(select vchno from @TotalTable where sortrowid =@counter)      
  --if @v ='168310129333'       
  --  begin select 1, * from @TotalTable where  vchno='168310129333' end                                                
     end                                                     
  else                                              
     begin                                                   
                                               
  SET @ClosingBal = 0                                              
  SET @opening = 0                                              
  SET @opening = @openingamt -- @LedOpenBal                                                                
  SET @ClosingBal =@openingamt+(@DebitBal-@Credit)                                             
 set @closingDebit =isnull(@closingDebit ,0)+ @DebitBal      
 set @closingCredit = isnull(@closingCredit ,0) +@credit      
                            
        end                                              
   end                                               
                                                 
   else                                      
   begin                                              
   SET @opening = @openingamt -- @LedOpenBal                                                                  
   SET @ClosingBal =@openingamt+(@DebitBal-@Credit)       
   set @closingDebit =isnull(@closingDebit ,0)+ @DebitBal      
   set @closingCredit = isnull(@closingCredit ,0) +@credit      
              
  set @opening = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@ledg   ),0)         
                                                           
    INSERT @TotalTable  --1   --its not for jalnaa                                          
      VALUES (@groupname,@sub_name,@ledg,@rowId, @vchdate,@vchno,@vchtype, @vchremarks,@currency ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch ,                                                                  
      @vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName, round(@opening,2), round(@Credit,2),round(@DebitBal,2),round(@ClosingBal,2),@OppsitLedger                                              
      ,@createdUser,@username,@create_date,@counter)          
                                                
   end                              
                                                
                                                
    FETCH NEXT FROM forward_cursor_x                                              
              INTO @groupname,@sub_name,@ledg,@rowId, @vchdate, @vchno,@vchtype, @vchremarks,@currency ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName                                              
     ,@vmaster2branch ,@vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName,@LedOpenBal                                              
     ,@DebitBal,@Credit,@OppsitLedger                                              
     ,@createdUser                                              
     ,@username ,@create_date                 
     if @NextLegderID <> @LegderID                                                  
     begin                                                 
                
          
         -------------------------        
       set @openingamt = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@ledg   ),0)         
      --         select @openingamt,(select sub_name from tbl_ledgers where row_id = @ledg),      
      --(select sub_name from tbl_ledgers where row_id = @NextLegderID)      
      --         ,(select sub_name from tbl_ledgers where row_id = @LegderID)       
      --        , @closingDebit,@closingCredit        
      -- --set @openingamt =(@openingamt +  @OpeningDebit) - @OpeningCredit         
          
   --SELECT 1,(select sub_name from tbl_ledgers where row_id = @ledg),      
   -- @openingamt                                          
       set @counter = @counter +1                  
   --SELECT @fopeningamt        
    --select 1, @NextLegderID,@LegderID ,@counter  ,@ledg  ,@fopeningamt                          
       
   if round(@fopeningamt,0) <> 0 begin      
   set @closingCredit = (select credit from  #tclosingsummary where lrow_id = @NextLegderID)      
  set @closingDebit = (select debit from  #tclosingsummary where lrow_id = @NextLegderID)      
        
      INSERT @TotalTable                                               
      VALUES (@groupname,(select sub_name from tbl_ledgers where row_id = @NextLegderID)      
   ,@NextLegderID,@rowId, '','','', '',''  , 0   , '' ,'','','',@vmaster2branch ,@vmaster2busdept ,@vch_createdfor2bus_acc,      
    @NextLegderID,(select sub_name from tbl_ledgers where row_id = @NextLegderID)      
    + ' Opening Amount : ' +convert(varchar(20), @fopeningamt ) +char(13)+      
     '  Transaction Total:',       
    round(@fopeningamt,2),@closingCredit,@closingDebit,(round(@fopeningamt,2)+@closingDebit)-@closingCredit,''                                              
      ,'','','',@counter)       
   set @fopeningamt =0      
   set @opening =0       
   set @ClosingBal =0        
           
                         
   end         
  else begin      
set @closingCredit = (select credit from  #tclosingsummary where lrow_id = @NextLegderID)      
  set @closingDebit = (select debit from  #tclosingsummary where lrow_id = @NextLegderID)--@ledg)      
  set @openingamt = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@NextLegderID   ),0)        
   INSERT @TotalTable                                               
      VALUES (@groupname,(select sub_name from tbl_ledgers where row_id = @NextLegderID)      
   ,@NextLegderID,@rowId, '','','', '',''  , 0   , '' ,'','','',@vmaster2branch ,@vmaster2busdept ,@vch_createdfor2bus_acc,      
    @NextLegderID,(select sub_name from tbl_ledgers where row_id = @NextLegderID)      
    + 'Opening Amount : ' +convert(varchar(20), @openingamt ) +char(13)+      
     '  Transaction Total:', round(@openingamt,2)      
  ,@closingCredit,@closingDebit,      
  (round(@openingamt,2)+@closingDebit)-@closingCredit,''                                              
      ,'','','',@counter)      
   set @openingamt =0      
      
   set @openingamt = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@LegderID   ),0)        
      
    --select 2, @NextLegderID,@LegderID ,@counter  ,@ledg  ,@openingamt,(select sub_name from tbl_ledgers where row_id = @ledg)      
  end                                              
           
           
           
   ---------------------                                              
        SET @ClosingBal =@openingamt---+(@DebitBal-@Credit)  --ARC2112_21                                             
          set @closingCredit = 0       
    set @closingDebit =0              
     end                                              
     set @NextLegderID = @LegderID                                                                  
     set @Nextsub_name= @sub_name                                              
      set @counter = @counter +1                                              
                                    
 END                        
                                    
CLOSE forward_cursor_x                         
DEALLOCATE forward_cursor_x             
                                                          
           set @counter = @counter +1                  
   ----SELECT @openingamt        
   --   INSERT @TotalTable                                               
   --   VALUES (@groupname,@sub_name,@ledg,@rowId, '','','', 'Opening :'  , 0   , '' ,'','','','' ,                                                                  
   --   '' ,'' , @LegderID,@LedgerName, round(@openingamt,2),@closingCredit,@closingDebit,0,''                                              
   --   ,'','','',@counter)          
   set @openingamt = isnull((select  sum(isnull(OpeningBal,0))        
      from @LedgerOpeningBal v  where v.lid =@ledg   ),0)          
  set @closingCredit = (select credit from  #tclosingsummary where lrow_id = @ledg)      
  set @closingDebit = (select debit from  #tclosingsummary where lrow_id = @ledg)      
        
          
     INSERT @TotalTable                                               
      VALUES (@groupname,@sub_name  ,@ledg,@rowId, '','','', '',''  , 0   , '' ,'','','',      
  @vmaster2branch ,@vmaster2busdept ,@vch_createdfor2bus_acc, @LegderID,@sub_name  + ' Opening Amount : ' +convert(varchar(20), @openingamt )       
   +char(13) + ' Transaction Total : ', round(@openingamt,2),@closingCredit,@closingDebit,(round(@openingamt,2)+@closingDebit)-@closingCredit,''                                              
      ,'','','',@counter)          
  
  
  
SELECT sortrowid, groupname ,sub_name ,ledgrowid ,                                              
row_id ,vchdate ,vchno  , vchtype ,vchremarks ,currency     ,                                                             
infavour ,chqno ,chqdate ,doc_num ,                                                          
BranchName ,vmaster2branch ,vmaster2busdept ,vch_createdfor2bus_acc ,                             
lid ,LedgerName ,                                                                 
opening  , Credit ,Debit , closing ,LedgerName as oppsitLedName                                              
, createdUser , username  ,create_date   ---, CAST(ABS(closing) AS varchar(50))                                                           
-- + ' ' + CASE WHEN closing >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype         ,          
 ,CAST(FORMAT(closing, N'G') AS VARCHAR)+ ' ' + CASE WHEN closing >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype ,                                        
(SELECT   CASE WHEN ISNULL(Item,'')='' then  '' else  LTRIM( ISNULL( replace(Item,'MR NO.-', ' ' ) ,'')    )   end                             
FROM dbo.SplitString(vchremarks, ',') where item like  '%MR NO%') as Mr_no                
  ,(SELECT  CASE WHEN ISNULL(Item,'')='' then  '' else   LTRIM( ISNULL( replace(Item,'CHEQUE NO.-', ' ' ) ,'')   ) end                                   
FROM dbo.SplitString(vchremarks, ',') where item like  '%CHEQUE NO%') as Cheque_no                                                       
 FROM @TotalTable             
      order by sortrowid 