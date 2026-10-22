    
        if exists(select 1 from sys.objects where lower(name) = lower('lgt_fn_generate_id') and type = 'P')
begin
   drop procedure lgt_fn_generate_id;
end

go      
    
CREATE function dbo.lgt_fn_generate_id(    
 @nBaseCounter int, @nIncreament int, @nserlen int, @sPrefix varchar(10)    
) returns varchar(50)    
as     
begin     
declare @nNewcounter int = @nBaseCounter+@nIncreament;    
    
declare @Id varchar(50) = @sPrefix+REPLICATE('0', @nserlen - LEN(@nNewcounter)) + CAST(@nNewcounter as VARCHAR)    
return @Id    
    
end  
go
