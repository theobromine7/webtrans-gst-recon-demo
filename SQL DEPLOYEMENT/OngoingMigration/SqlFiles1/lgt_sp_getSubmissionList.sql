--exec lgt_sp_getSubmissionList 268436333,'%','true'
--select * from TBL_BILL_SUBMISSION order by row_id desc; bill_sub2bus_cust


    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getSubmissionList') and type = 'P')
begin
   drop procedure lgt_sp_getSubmissionList;
end

go

    
CREATE procedure [dbo].[lgt_sp_getSubmissionList]                        
 @nLoginBranch int,                        
 @sUmbrellaSearchText varchar(30),                        
 @lIsShowOpenSubmissionList bit                         
as                        
begin                        
select top 1000                        
  a.row_id as RowId, a.submissionid as SubmissionID, format(a.date, 'dd/MM/yyyy') as SubmissionDate,                        
 c.cust_name as Party, d.fname+' '+d.lname as Sender, a.receivername as ReceiverName, a.receiverno as ReceiverNo, a.remarks as Remark,   
   
 case when b.name='ACKNOWLEDGED_BILLING' then  
 format(a.Bill_sub_ack_Date, 'dd/MM/yyyy')   
 else ''  
 end  
 as AcknowledgementDate, b.name as Status      
 from TBL_BILL_SUBMISSION a with(nolock) left outer join tbl_app_list_elm b with(nolock)                  
on isnull(a.bill_sub_status2app_elm,0) = b.row_id      
inner join TBL_BUS_CUST c with(nolock) on c.row_id=a.bill_sub2bus_cust     
inner join TBL_CONTACT d with(nolock) on d.row_id=a.bill_sub_sender2contact     
  where                      
     a.bill_sub2branch = @nLoginBranch                         
    and  1 = case                        
   when @sUmbrellaSearchText ='%' then 1                        
   when a.submissionid like @sUmbrellaSearchText then 1                        
                     
   else 0                        
  end                           
 order by a.row_id desc;                
               
end; 


--EXEC lgt_sp_getSubmissionList '','%',''
    