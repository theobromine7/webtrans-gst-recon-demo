alter PROCEDURE [dbo].[SP_GetVoucherwiseClosingBalance_ALLdetailsNEW]                                              
             
  @LID INT,                                                
@D1 DATETIME,                                                
@D2 DATETIME ,           
 @Branch AS VARCHAR(MAX),                              
 @Currency AS VARCHAR(MAX)                                               
 as    
   
   
  IF OBJECT_ID ('TEMPDB..##Gen_Ledgers') is not null                                    
drop table  #Gen_Ledgers                                                                  
  
select * into #Gen_Ledgers from TBL_LEDGERS with (nolock)  where row_id =@LID  
update  #Gen_Ledgers  set sub_openbal =0 where effective_dt > @D1  
  
                                                                  
                                                  
 DECLARE @openingamt float ,@OpeningCredit float , @OpeningDebit float,@closing float                                                                          
                                                  
 set @openingamt = isnull((select  isnull(sub_openbal,0) from #Gen_Ledgers    where row_id =@LID),0)                                                      
                                                  
 set @OpeningDebit = isnull((SELECT  isnull(sum(amount),0)FROM                                                       
 dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                                                          
 dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                                                          
 dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                     
 INNER JOIN #Gen_Ledgers lED WITH (NOLOCK) ON LED.ROW_ID =L.voucherdetail2ledgers                    
 where l.voucherdetail2ledgers = @LID and convert(date , vch_date) < @D1                      
 AND   convert(date,v.vch_date)>=isnull(led.effective_dt,convert(date,v.vch_date))                    
          AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = v.vmaster2branch)                                          
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = v.vmaster2currency)                                         
                                                                      
 and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                                                      
 group by l.voucherdetail2ledgers),0)                                                      
                                                  
 set @OpeningCredit = isnull((SELECT  isnull(sum(amount),0)FROM                                                       
 dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                                                          
 dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                                                          
 dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                                 
  INNER JOIN TBL_LEDGERS lED WITH (NOLOCK) ON LED.ROW_ID =L.voucherdetail2ledgers                    
                                          
 where l.voucherdetail2ledgers = @LID and convert(date , vch_date) < @D1                         
  AND   convert(date,v.vch_date)>=isnull(led.effective_dt,convert(date,v.vch_date))                                                                                             
 and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                                                      
 
  AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = v.vmaster2branch)                                          
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = v.vmaster2currency)                                         
      group by l.voucherdetail2ledgers),0)                                                      
                                                  
set @openingamt =@openingamt + @OpeningDebit - @OpeningCredit                           
 print('opening');                        
 print @OpeningDebit;                        
 print @OpeningCredit;                        
 print @openingamt ;                        
              
 DECLARE @TotalTable table(row_id int,vchdate datetime,vchno varchar(50) , vchtype varchar(50),vchremarks varchar(1000),                                                                      
 infavour varchar(500),chqno varchar(100),chqdate datetime2,doc_num varchar(100),                                                                    
 BranchName varchar(100),vmaster2branch int,vmaster2busdept int,vch_createdfor2bus_acc int,                                                                      
 lid numeric,LedgerName varchar(100),                                                                       
 opening float , Credit float,Debit float, closing float,oppsitLedName varchar(100),username varchar(300) ,referenceid varchar(50), sortrowid int )                                                                     
                 
 DECLARE forward_cursor CURSOR FAST_FORWARD                                                                       
 FOR                    
                                                  
 SELECT v.row_id,v.vch_date,v.series_id as vchno ,VT.vt_name, v.vch_remarks+' ref_id:'+isnull(ref.referenceid,'') as vch_remarks                                                    
 --+ ' ' +isnull(doc.docno,'')  as vch_remarks                                                      
 ,infavour,chqno,chqdate,doc_num,Branch_Name,                                                                      
 vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,l.voucherdetail2ledgers,sub_name,sub_openbal,                                                               
  case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit') then l.amount else 0 end as debit,                                       
                                   
 case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit') then l.amount else 0 end as credit,                                                              
                                  
 (select top 1 led.sub_name from TBL_VOUCHER_DETAIL d , tbl_ledgers Led where d.voucherdetail2ledgers = Led.row_id                                                                     
 and d.voucherdetail2vmaster =l.voucherdetail2vmaster and d.voucherdetail2ledgers <> l.voucherdetail2ledgers and vch_amt_type2app_elm <>l.vch_amt_type2app_elm) as OppsitLedgerName                                                                            
  
    
      
       
       ,u.login_id as username       ,  --ref.referenceid --9017                 
     case when v.vmaster2vouchertype = (select row_id from TBL_VOUCHERTYPE where vt_name='Sales') then  ref.referenceid  end as  'referenceid'                                     
 FROM                                          
 dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                                                        
 dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                                                        
 dbo.TBL_LEDGERS AS led ON l.voucherdetail2ledgers = led.row_id INNER JOIN                                                        
 dbo.TBL_VOUCHERTYPE AS VT ON v.vmaster2vouchertype = VT.row_id INNER JOIN                                                        
 dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id               
 LEFT JOIN                        
 TBL_USER as u on v.vch_createdby2user = u.row_id                    
                                                       
  LEFT OUTER JOIN  (                            
SELECT DISTINCT ORG.row_id ,                             
ISNULL(STUFF((SELECT ', ' + SSM.referenceid                             
FROM dbo.[TBL_REFERENCE ]  SSM                            
INNER JOIN TBL_VOUCHER_DETAIL on TBL_VOUCHER_DETAIL .row_id =SSM.ref_vch_no2voucherdetail                             
INNER JOIN TBL_VMASTER  on TBL_VOUCHER_DETAIL .voucherdetail2vmaster  =TBL_VMASTER.row_id                              
WHERE ORG.row_id  = TBL_VMASTER.row_id AND TBL_VOUCHER_DETAIL.voucherdetail2ledgers =@LID                            
and (convert(date , vch_date) between @D1 and @D2) 
 AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = TBL_VMASTER.vmaster2branch)                                          
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = TBL_VMASTER.vmaster2currency)                                         
                         
FOR XML PATH('')                            
), 1, 1, ''), 'Not Assigned Yet') AS referenceid                            
FROM dbo.[TBL_REFERENCE ]  STD                            
INNER JOIN TBL_VOUCHER_DETAIL on TBL_VOUCHER_DETAIL .row_id =std.ref_vch_no2voucherdetail                             
INNER JOIN TBL_VMASTER ORG on TBL_VOUCHER_DETAIL .voucherdetail2vmaster  =ORG.row_id                            
WHERE TBL_VOUCHER_DETAIL.voucherdetail2ledgers =@LID and (convert(date , vch_date) between @D1 and @D2)                             
) as ref on ref. row_id=  v.row_id                                                        
 where l.voucherdetail2ledgers = @LID and (convert(date , vch_date) between @D1 and @D2) 
  AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = v.vmaster2branch)                                          
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = v.vmaster2currency)                                         
                                                           
 -- and v.vch_date >='05/21/2014'                                                                
 ORDER BY l.voucherdetail2ledgers,v.vch_date,v.row_id                                               
                                                  
 OPEN forward_cursor                                                                       
                                                                                            
                                           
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
 @rowId numeric ,                                         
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
 @OppsitLedger varchar(100) ,              
 @username  varchar(300) ,            
  @refrence_id  varchar(300)   --9017                             
                             
 SET @ClosingBal = 0                                                                      
 SET @opening = 0                                                                        
                                                  
 FETCH NEXT FROM forward_cursor INTO @rowId, @vchdate, @vchno,                                            
 @vchtype , @vchremarks ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch ,                                                               
 @vmaster2busdept ,@vch_createdfor2bus_acc ,                                                           
 @LegderID,@LedgerName,@LedOpenBal,@DebitBal,@Credit,@OppsitLedger,@username  ,@refrence_id                                                                    
 WHILE (@@FETCH_STATUS = 0)                                                                      
                                     
 BEGIN                                                                      
    print @ClosingBal;                                              
 if @NextLegderID =@LegderID                                                                      
 begin                                                          
 SET @opening = @ClosingBal                                                                      
 SET @ClosingBal = @ClosingBal + (@DebitBal-@Credit)                                                                      
 end                                                                      
                                              
 else                                                                
 begin                                                                      
 SET @opening = @openingamt -- @LedOpenBal                                                                      
 SET @ClosingBal =@openingamt+(@DebitBal-@Credit)                                                                      
 end                   
                                                  
 INSERT  @TotalTable VALUES(@rowId, @vchdate,@vchno,@vchtype, @vchremarks ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch ,                                                                      
 @vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName,round(@opening,2), round(@Credit,2),round(@DebitBal,2),round(@ClosingBal,2),@OppsitLedger,@username,@refrence_id,@counter)                                                                 
  
    
     
                                                         
 set @NextLegderID = @LegderID                                                                      
          set @counter = @counter +1                                             
 FETCH NEXT FROM forward_cursor INTO @rowId, @vchdate, @vchno,@vchtype ,                                                                      
 @vchremarks ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch , @vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName,@LedOpenBal,@DebitBal,@Credit,@OppsitLedger,@username ,@refrence_id                                        
  
    
     
        
          
                          
               
                
                             
 END                                                                      
                                                  
 CLOSE forward_cursor                                                                      
 DEALLOCATE forward_cursor               
            
               
  --if  EXISTS ((select @rowId from @TotalTable))                                       
begin                                                                                              
 SELECT  d.row_id, d.vchdate, d.vchno, d.vchtype ,    d.vchremarks , d.infavour ,d.chqno ,d.chqdate,d.doc_num,d.BranchName,d.vmaster2branch ,            
  d.vmaster2busdept ,d.vch_createdfor2bus_acc ,d.lid,d.LedgerName,d.opening,            
 d.Credit,d.Debit,d.closing,     d.oppsitLedName  ,              
  cast(cast(ABS(d.closing) as decimal(38,2)) as varchar(100)) as clsosebalance                            
 ,cast(cast(ABS(d.closing) as bigint) as varchar(100))  + ' ' +            
  CASE WHEN d.closing >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype     ,             
            
  case  when d.vchtype='Receipt'  then                       --9017                                       
   (SELECT TOP 1 CASE WHEN ISNULL(Item,'')='' then  ''            
   else  LTRIM( ISNULL( replace(Item,'MR NO.-', ' ' ) ,'')                 
    )   end                                                         
FROM dbo.SplitString(d.vchremarks, ',') where item like  '%MR NO%')            
when vchtype='Sales'  then                                                             
   (SELECT TOP 1 CASE WHEN ISNULL(Item,'')='' then  ''            
   else  LTRIM( ISNULL( replace(Item,'BILL NO.-', ' ' ) ,'')                 
    )   end                                                         
FROM dbo.SplitString(vchremarks, ',') where item like  '%BILL NO%')             
        end  as Mr_no,            
            
(SELECT TOP 1 CASE WHEN ISNULL(Item,'')='' then  '' else   LTRIM( ISNULL( replace(Item,'CHEQUE NO.-', ' ' ) ,'')   ) end                                                         
FROM dbo.SplitString(vchremarks, ',') where item like  '%CHEQUE NO%') as Cheque_no,username         --  ,referenceid            
  ,
  ((select currency_code from tbl_currency where row_id=v.vmaster2currency)+', '+convert(varchar,v.exchange_rate) ) as currency                                    
 FROM @TotalTable   d inner join tbl_vmaster v on d.row_id=v.row_id
  order by  sortrowid                                     
               
                                                          
 end 