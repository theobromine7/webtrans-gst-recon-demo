/* seq_settlement_detail */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_settlement_detail')	
) begin

CREATE SEQUENCE [dbo].[seq_settlement_detail] 
 AS [int]
 START WITH 846434950
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 


	print 'new Seq `seq_settlement_detail` created';
end else
	print 'new Seq `seq_settlement_detail` already exists';
		
go
