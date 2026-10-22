alter PROCEDURE [dbo].[SP_GetVoucherwiseClosingBalance_ALLdetails]                                            
              
 @LID INT,                                              
@D1 DATETIME,                                              
@D2 DATETIME ,         
 @Branch AS VARCHAR(MAX),                            
 @Currency AS VARCHAR(MAX)                                           
              
                    --drop proc [SP_GetVoucherwiseClosingBalance_ALLdetailsNEW]                     
              
as                      
              
--DECLARE                                         
              
--@LID INT,@D1 DATETIME,@D2 DATETIME,@DEPARTMENTID AS INT,@GODOWNID AS VARCHAR(200)                                          
              
--             SET DATEFORMAT DMY;                     
              
--             SET @LID='268432564'                   
              
--             SET @D1='01/05/2017'                   
              
--             SET @D2='30/06/2017'                   
              
--             SET @DEPARTMENTID=''                   
              
--             SET @GODOWNID=''                       
              
                       
              
DECLARE @openingamt float(53) ,@OpeningCredit float(53) , @OpeningDebit float(53),@closing float(53)                                               
              
                           
              
set @openingamt = isnull((select  isnull(sub_openbal,0) from TBL_LEDGERS    where row_id =@LID),0)                           
              
                           
              
set @OpeningDebit = isnull((SELECT  isnull(sum(amount),0)FROM                            
              
  dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                               
              
                      dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                               
              
                      dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
              
where l.voucherdetail2ledgers = @LID and convert(date , vch_date) < @D1                                                 
              
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit')                           
              
group by l.voucherdetail2ledgers),0)                           
              
                           
              
set @OpeningCredit = isnull((SELECT  isnull(sum(amount),0)FROM                             
              
  dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                               
              
                      dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                               
              
                      dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                              
              
where l.voucherdetail2ledgers = @LID and convert(date , vch_date) < @D1                                                                       
              
and vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit')                           
              
group by l.voucherdetail2ledgers),0)                           
              
                           
              
set @openingamt =@openingamt + @OpeningDebit - @OpeningCredit                            
              
                         
              
                           
              
                                 
              
DECLARE @TotalTable table(row_id int,vchdate datetime,vchno varchar(50) , vchtype varchar(50),vchremarks varchar(1000), currency  varchar(1000),                                         
              
infavour varchar(500),chqno varchar(100),chqdate datetime2,doc_num varchar(100),                                           
              
BranchName varchar(100),vmaster2branch int,vmaster2busdept int,vch_createdfor2bus_acc int,                                           
              
lid numeric,LedgerName varchar(100),                                            
              
opening float(53) , Credit float(53),Debit float(53), closing float(53),oppsitLedName varchar(100),create_date datetime )                                           
              
                                        
              
          
              
DECLARE @firstData table(id int identity(1,1), row_id int,vchdate datetime,vchno varchar(50) , vchtype varchar(50),vchremarks varchar(1000),currency  varchar(1000),                           
              
infavour varchar(500),chqno varchar(100),chqdate datetime2,doc_num varchar(100),                                           
              
BranchName varchar(100),vmaster2branch int,vmaster2busdept int,vch_createdfor2bus_acc int,                                        
              
lid numeric,LedgerName varchar(100),                                            
              
opening float(53) ,Debit float(53), Credit float(53), closing float(53),oppsitLedName varchar(100),create_date datetime )                                           
              
                                           
              
--drop table LedgerDatewiseClosingBalALL                              
              
                    
              
                              
              
                                           
              
insert into @firstData                   
              
SELECT * FROM (                   
              
   SELECT v.row_id,v.vch_date,v.series_id  ,VT.vt_name, v.vch_remarks ,((select currency_code from tbl_currency where row_id=v.vmaster2currency)+', '+convert(varchar,v.exchange_rate) ) as currency                       
              
--+ ' ' +isnull(doc.docno,'')  as vch_remarks                         
              
,infavour,chqno,chqdate,doc_num,Branch_Name,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,l.voucherdetail2ledgers,led.sub_name,sub_openbal,                                      
              
 case when vch_amt_type2app_elm= (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='debit') then vamount else 0 end as debit ,                                         
              
             case when vch_amt_type2app_elm = (select top 1 row_id from TBL_APP_LIST_ELM where elm_ref='Credit') then vamount else 0 end as credit ,                                       
              
 --(select  led.sub_name from TBL_VOUCHER_DETAIL d , tbl_ledgers Led where d.voucherdetail2ledgers = Led.row_id                                        
              
 --       and d.voucherdetail2vmaster =l.voucherdetail2vmaster and d.voucherdetail2ledgers <> l.voucherdetail2ledgers and vch_amt_type2app_elm <>l.vch_amt_type2app_elm) as OppsitLedgerName                                                      
              
     0 as closing,op.sub_name  as OppsitLedgerName,isnull(v.create_date ,v.vch_date) as create_date                                                                                   
              
FROM                           
              
  dbo.TBL_VOUCHER_DETAIL AS l INNER JOIN                           
              
                      dbo.TBL_VMASTER AS v ON l.voucherdetail2vmaster = v.row_id INNER JOIN                           
              
                      dbo.TBL_LEDGERS AS led ON l.voucherdetail2ledgers = led.row_id INNER JOIN                           
              
                      dbo.TBL_VOUCHERTYPE AS VT ON v.vmaster2vouchertype = VT.row_id INNER JOIN                           
              
                      dbo.TBL_BRANCH AS Br ON v.vmaster2branch = Br.row_id                           
              
                      LEFT OUTER JOIN (select d.amount as vamount, d.voucherdetail2vmaster,d.voucherdetail2ledgers,vch_amt_type2app_elm as vcttype, led.sub_name                    
              
                      from TBL_VOUCHER_DETAIL d , tbl_ledgers Led where d.voucherdetail2ledgers = Led.row_id ) as op                       
              
                         ON op.voucherdetail2vmaster=v.row_id and op.voucherdetail2ledgers <>l.voucherdetail2ledgers                   
              
                          and op.vcttype <>l.vch_amt_type2app_elm                    
              
                      --LEFT OUTER JOIN   dbo.VIEW_DocNumber_forDCS_temporary AS doc ON doc.series_id = v.series_id and doc.row_id = v.row_id -- dnt remove                         
              
                                  
              
                                                             
              
where   (convert(date , vch_date) between @D1 and @D2)                   
 AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Branch,',',1) WHERE [val] = v.vmaster2branch)                                        
       AND  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@Currency,',',1) WHERE [val] = v.vmaster2currency)                                       
                
AND isnull(l.amount,0)>0                      
              
                     
              
   -- and v.vch_date >='05/21/2014'                                   
              
--ORDER BY l.voucherdetail2ledgers,v.vch_date,v.row_id                   
              
 ) as  tmpcur where tmpcur.OppsitLedgerName is not null                   
              
 order by   voucherdetail2ledgers,     vch_date,row_id                                  
              
                                            
              
                                         
              
                                           
              
                             
              
                 DECLARE @intFlag INT                                                                                                        
   DECLARE @totcnt INT                         
              
     DECLARE @ClosingBal float,                                            
              
    @opening float(53),                                            
              
    @LedOpenBal float(53),                                           
              
    @DebitBal float(53),                                            
              
    @Credit float(53),                         
              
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
              
 @OppsitLedger varchar(100)                                           
  ,@create_date datetime             
                                            
              
SET @ClosingBal = 0                                           
              
SET @opening = 0                      
              
              SET @intFlag = 1                                                                          
              
            SET @totcnt=0                                                                                                      
              
            SELECT @totcnt= count(*) from @firstData                   
              
    WHILE (@intFlag <=@totcnt)                                                                                                                 
              
       BEGIN                                  
              
                       
              
                    
              
SELECT @rowId=fd.row_id , @vchdate=fd.vchdate, @vchno=fd.vchno,@vchtype =fd.vchtype , @vchremarks=fd.vchremarks ,@currency=fd.currency ,@infavour =fd.infavour ,                   
              
 @chqno =fd.chqno ,@chqdate=fd.chqdate,@doc_num=fd.doc_num,@BranchName=fd.BranchName,@vmaster2branch =fd.vmaster2branch ,                                           
              
 @vmaster2busdept=fd.vmaster2busdept  ,@vch_createdfor2bus_acc =fd.vch_createdfor2bus_acc ,@LegderID=fd.lid ,                   
              
 @LedgerName=fd.LedgerName,@LedOpenBal=fd.opening  ,@DebitBal=fd.Debit ,@Credit=fd.Credit,@OppsitLedger =fd.oppsitLedName                   
  ,@create_date   =isnull(fd.create_date ,fd.vchdate)  --fd.create_date             
FROM @firstData fd where fd.id =@intFlag                   
              
                    
              
                    
              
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
              
                                           
              
                           DECLARE @iicount as int                    
              
                           select @iicount=COUNT(*) from @TotalTable it where it.vchremarks =@vchremarks     AND it.vchno= @vchno                         
              
                        if @iicount>0                    
              
                        BEGIN                    
              
                        INSERT  @TotalTable  (opening,Credit,Debit,closing,oppsitLedName )                    
              
                         VALUES(  round(isnull(@opening,0),2), round(isnull(@Credit,0),2),round(isnull(@DebitBal,0),2),round(isnull(@ClosingBal,0),2),isnull(@OppsitLedger,''))                                           
              
                          
              
                        END                    
              
                        else                    
              
                           BEGIN                    
              
  INSERT  @TotalTable VALUES(@rowId, @vchdate,@vchno,@vchtype, @vchremarks,@currency ,@infavour , @chqno ,@chqdate,@doc_num,@BranchName,@vmaster2branch ,                                           
              
                        @vmaster2busdept ,@vch_createdfor2bus_acc , @LegderID,@LedgerName,round(@opening,2), round(@Credit,2),round(@DebitBal,2),round(@ClosingBal,2),@OppsitLedger,@create_date )                                           
              
                                END                                  
              
     set @NextLegderID = @LegderID                    
              
                    
              
                              
              
                    
              
SET @intFlag=@intFlag+1                   
              
       END                   
              
                                           
              
                     
              
                                          
              
                                           
              
                                         
              
                                             
              
                    SELECT * , Str(ABS(closing), 25, 2)                                      
              
                      + ' ' + CASE WHEN closing >= 0 THEN 'Dr.' ELSE 'Cr' END AS Closingwithtype                                       
              
 FROM @TotalTable     order by     convert(date , vchdate)   ,row_id 