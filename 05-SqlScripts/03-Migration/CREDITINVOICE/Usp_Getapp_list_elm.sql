
 if exists(select 1 from sys.objects where lower(name) = lower('Usp_Getapp_list_elm') and type = 'P')
begin
   drop procedure Usp_Getapp_list_elm;
end

go

CREATE PROCEDURE [dbo].[Usp_Getapp_list_elm]-- 'DELIVERY_PLANNED', 'LR_OPS_STATUS',0    
 @elm_ref nvarchar(100),           
 @list_Ref varchar(100)   ,    
 @row_id int =null out    
AS         
begin    
    
 set @row_id = (select e.row_id from TBL_APP_LIST_ELM e with (nolock) inner join    
 tbl_app_list elm      with (nolock)    
on elm.row_id = e.list_elm2app_list     
where elm.list_ref = @list_ref    
and e.elm_ref =@elm_ref)    
    
select @row_id    
end    
    
    
    
go   