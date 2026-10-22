
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_BILL_SUBM_REMARKS')	
) begin


CREATE SEQUENCE [dbo].[seq_BILL_SUBM_REMARKS] 
 AS [int]
 START WITH 270310878
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 



	print 'new Seq `seq_BILL_SUBM_REMARKS` created';
end else
	print 'new Seq `seq_BILL_SUBM_REMARKS` already exists';
		 
GO


