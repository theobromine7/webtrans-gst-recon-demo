
alter proc SP_GET_EXCHANGE_RATE
@from varchar(100),
@to varchar(100)
as
begin

select exchange_rate as rate
 from tbl_forex_rate
 where from_currency2currency=@from and 
 to_currency2currency=@to
 end