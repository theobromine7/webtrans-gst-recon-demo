CREATE PROCEDURE [dbo].[USP_GETSETUPLOADDIRPATH_VOUCHER]                
@v_row_id AS NVARCHAR(50) ,              
@call_type AS NVARCHAR(50)  ,        
@uploaddir_path AS NVARCHAR(200)  = null            
AS                                                                                                                                
BEGIN                                                                                                                                     
SET NOCOUNT ON;                
BEGIN TRY                                                 
IF LEN(ISNULL(@v_row_id,'')) > 0              
BEGIN          
If @call_type = 'GET_DATA'        
begin             
SELECT upload_directory, 'Success' as [message] FROM TBL_VMASTER WHERE row_id = @v_row_id         
end               
If @call_type = 'SET_DATA'        
begin                     
UPDATE TBL_VMASTER SET upload_directory = @uploaddir_path          
WHERE row_id = @v_row_id           
SELECT upload_directory, 'Success' as [message] FROM TBL_VMASTER WHERE row_id = @v_row_id        
end             
END              
             
END TRY                
BEGIN CATCH                
SELECT                      
'Fail' AS [message],                      
ERROR_NUMBER() AS ErrorNumber,                      
ERROR_STATE() AS ErrorState,                      
ERROR_SEVERITY() AS ErrorSeverity,                      
ERROR_PROCEDURE() AS ErrorProcedure,                      
ERROR_LINE() AS ErrorLine,                      
ERROR_MESSAGE() AS ErrorMessage;                
END CATCH                
                
END

