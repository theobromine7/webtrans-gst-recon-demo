/* seq_Settlement_Head */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_Settlement_Head')	
) begin

CREATE SEQUENCE [dbo].[seq_Settlement_Head] 
 AS [int]
 START WITH 846434950
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE


	print 'new Seq `seq_Settlement_Head` created';
end else
	print 'new Seq `seq_Settlement_Head` already exists';
		
go
