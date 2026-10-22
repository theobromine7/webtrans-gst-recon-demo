if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_BILL_SUBMISSION')	
) begin



CREATE SEQUENCE [dbo].[seq_BILL_SUBMISSION] 
 AS [int]
 START WITH 269225270
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 

 
	print 'new Seq `seq_BILL_SUBMISSION` created';
end else
	print 'new Seq `seq_BILL_SUBMISSION` already exists';
		
go


