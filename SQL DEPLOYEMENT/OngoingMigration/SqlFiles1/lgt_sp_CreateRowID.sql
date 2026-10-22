 
    if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_CreateRowID') and type = 'P')
	drop procedure lgt_sp_CreateRowID;

go	           
create PROCEDURE [dbo].[lgt_sp_CreateRowID]                  
(                  
@site_id int,                  
@tbl_id INT,                        --Input parameter ,  Studentid of the student                  
@row_id BIGINT  OUT        -- Out parameter declared with the help of OUT keyword                  
)                  
AS                  
BEGIN                  
 if @tbl_id in (133,134,136)        
  begin        
    SELECT @row_id= offset FROM tbl_vm_rowid with (updlock) WHERE tbl_id=@tbl_id                                  
    update tbl_vm_rowid --with(rowlock)     
    set offset=offset+1 where tbl_id=@tbl_id                                  
    Select @row_id=cast(POWER(2,29)*3+@row_id   as int)     
   end   
 else      
  begin     
        SET @site_id =1
        SELECT @row_id= offset FROM tbl_rowids WITH (updlock) WHERE tbl_id=@tbl_id                    
        update tbl_rowids-- with(rowlock) --commented on 1705_23  
        set offset=offset+1 where tbl_id=@tbl_id                    
        Select @row_id=cast(POWER(2,28)*@site_id+@row_id as int)     
    end       
     
END 