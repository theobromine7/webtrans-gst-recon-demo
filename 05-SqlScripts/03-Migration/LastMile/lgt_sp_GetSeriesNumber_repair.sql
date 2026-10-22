CREATE or alter PROC [lgt_sp_GetSeriesNumber_repair]                  
@LoginBrachID int , @SeriesNumber varchar(15) output     
AS  
BEGIN  
 declare @newValue varchar(50);  
  
 while(exists(select 1 from tbl_vmaster where series_id =@SeriesNumber)) 
 -- this blok is to avoid duplicate series number error   
 begin        EXEC lgt_sp_GetSeriesNumber  @LoginBrachID,@newValue output 
 set @SeriesNumber = @newValue;  end END