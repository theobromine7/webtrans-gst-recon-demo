/* seq_FIRSTMILE_HEAD */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_FIRSTMILE_HEAD')	
) begin

CREATE SEQUENCE [dbo].[seq_FIRSTMILE_HEAD] 
 AS [int]
 START WITH 1122334470
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE


	print 'new Seq `seq_FIRSTMILE_HEAD` created';
end else
	print 'new Seq `seq_FIRSTMILE_HEAD` already exists';
		
go