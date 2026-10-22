/* seq_TEMPOSHEET_HEAD */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_TEMPOSHEET_HEAD')	
) begin

CREATE SEQUENCE [dbo].[seq_TEMPOSHEET_HEAD] 
 AS [int]
 START WITH 1122334470
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE


	print 'new Seq `seq_TEMPOSHEET_HEAD` created';
end else
	print 'new Seq `seq_TEMPOSHEET_HEAD` already exists';
		
go
