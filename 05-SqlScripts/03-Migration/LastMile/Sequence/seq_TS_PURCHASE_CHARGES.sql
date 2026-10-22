/* seq_TS_PURCHASE_CHARGES */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_TS_PURCHASE_CHARGES')	
) begin

CREATE SEQUENCE [dbo].[seq_TS_PURCHASE_CHARGES] 
 AS [int]
 START WITH 809472320
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE

	print 'new Seq `seq_TS_PURCHASE_CHARGES` created';
end else
	print 'new Seq `seq_TS_PURCHASE_CHARGES` already exists';
		
go
