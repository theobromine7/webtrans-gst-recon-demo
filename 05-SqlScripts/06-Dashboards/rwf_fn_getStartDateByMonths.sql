if exists(select 1 from sys.objects where lower(name) = 'rwf_fn_getStartDateByMonths' and type = 'FN')
begin
   drop function rwf_fn_getStartDateByMonths;
end   

go

create function rwf_fn_getStartDateByMonths(  
   @nNoOfMonths int  
)  
	returns datetime2  
as  
begin  
	declare @oRetDate datetime2 = null;	
	declare @nBackYear int = 0,  @nBackMonth int = 0;	
	
	set @oRetDate = (select dateadd(month, -@nNoOfMonths , getdate()));
	set @oRetDate = datefromparts(year(@oRetDate), month(@oRetDate), 1)
	
   return @oRetDate;  
end;  

/*  
	select dbo.rwf_fn_getStartDateByMonths(7);
*/