/* seq_TEMPOSHEET_DET */
if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower('seq_TEMPOSHEET_DET')	
) begin

CREATE SEQUENCE [dbo].[seq_TEMPOSHEET_DET] 
 AS [int]
 START WITH 846434950
 INCREMENT BY 1
 MINVALUE -2147483648
 MAXVALUE 2147483647
 CACHE 


	print 'new Seq `seq_TEMPOSHEET_DET` created';
end else
	print 'new Seq `seq_TEMPOSHEET_DET` already exists';
		
go
