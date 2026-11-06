if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLrDocumentData') and type = 'P')
begin
   drop procedure lgt_sp_getLrDocumentData;
end
go
 
create procedure lgt_sp_getLrDocumentData  
(                  
 @sLrNos nvarchar(max)
)
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;
 
 select  h.row_id                                  as RowId,
         h.lr_id                                   as LR_No,
         convert(varchar(10), h.creation_dt, 23)   as [Date],
         h.container_no                            as Container_No,
         h.Driver_Mobile_No                        as Driver_Mobile_No
 from    tbl_lr_head h
 where   convert(nvarchar(100), h.lr_id) in
         (
            select ltrim(rtrim(value))
            from   string_split(isnull(@sLrNos, N''), N',')
            where  ltrim(rtrim(value)) <> N''
         )
 order by h.creation_dt desc, h.lr_id;
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;
go