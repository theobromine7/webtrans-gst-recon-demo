/* seq_CHALLEN_CHARGES_SALES */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_CHALLEN_CHARGES_SALES')	
) begin

CREATE SEQUENCE [dbo].[seq_CHALLEN_CHARGES_SALES] 
 AS [int]
 START WITH 809472285
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 



	print 'new Seq `seq_CHALLEN_CHARGES_SALES` created';
end else
	print 'new Seq `seq_CHALLEN_CHARGES_SALES` already exists';
		
go
