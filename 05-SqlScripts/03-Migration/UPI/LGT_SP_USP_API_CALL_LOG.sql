if exists(select 1 from sys.objects where lower(name) = 'LGT_SP_USP_API_CALL_LOG' and type = 'P')
begin
   drop procedure LGT_SP_USP_API_CALL_LOG;
end

go
create PROCEDURE [dbo].[LGT_SP_USP_API_CALL_LOG]                     
@document_ids nvarchar(MAX),                  
@document_row_ids nvarchar(MAX),                
@lr_row_id nvarchar(200)='',  
@lr_id nvarchar(200)='',  
@api_request nvarchar(MAX),                     
@api_response nvarchar(MAX),                    
@api_status nvarchar(05),                    
@excep_msg nvarchar(MAX),                
@document_key nvarchar(MAX)     
AS                                                                                                                                                                    
BEGIN                     
 SET NOCOUNT ON                    
 DECLARE @new_identity int = 0,@output_msg varchar(100) = '';                   
/*    
NOTE ======>Dont change this sp because it commanly used in TENDER REQ,RESPONSE AND MIlESTONE API    
*/                    
 BEGIN TRY                    
   
 INSERT INTO [dbo].[TBL_API_CALL_LOG] ( [document_id], [document_row_id], [api_request], [api_response], [status], [exception_msg], [create_dt], [document_key],lr_id,lr_row_id)                  
 VALUES( @document_ids, @document_row_ids, @api_request, @api_response, CAST(@api_status as bit), @excep_msg, getdate(), @document_key,@lr_id,@lr_row_id);  
                    
 SET @new_identity = SCOPE_IDENTITY() ;                   
 SET @output_msg = 'Record Inserted Successfully.';                    
                    
 SELECT @new_identity AS [row_id],  @output_msg AS [output_msg];                    
                    
 END TRY                    
 BEGIN CATCH                    
    SELECT ERROR_NUMBER() AS ErrorNumber,ERROR_SEVERITY() AS ErrorSeverity,ERROR_STATE() AS ErrorState,            
    ERROR_PROCEDURE() AS ErrorProcedure,ERROR_LINE() AS ErrorLine,ERROR_MESSAGE() AS ErrorMessage;                    
 END CATCH                    
END