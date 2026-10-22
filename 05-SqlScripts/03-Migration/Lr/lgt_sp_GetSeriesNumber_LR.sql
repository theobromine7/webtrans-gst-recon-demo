if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_LR') and type = 'P')
begin
   drop procedure lgt_sp_GetSeriesNumber_LR;
end

go

  
-- DECLARE @SeriesNo VARCHAR(20); EXEC lgt_sp_GetSeriesNumber_LR @LoginBrachID=268436359,@SeriesNumber=@SeriesNo OUTPUT; SELECT @SeriesNo AS GeneratedSeries;      
      
--SELECT @get      
--lgt_sp_GetSeriesNumber                 
CREATE proc [dbo].lgt_sp_GetSeriesNumber_LR                
@LoginBrachID int , @SeriesNumber varchar(15) output               
as                    
begin    
PRINT 'Procedure Created';
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)                    
--set @LoginBrachID=268435724                    
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                    
                    
select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                    
                    
if(@BranchWise='0')                    
begin                    
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                    
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'                    
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH_forlr with(nolock)  WHERE src_tbl_id = 20 AND des_row_id=@des_row_id_central   
AND des_tbl_id = 33)                    
begin                    
declare @max_row_id int;declare @new_row_id int;                    
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH_forlr with(nolock) order by row_id desc                    
set @new_row_id=@max_row_id +1;                    
insert into TBL_NUM_SCH_forlr (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'20',@des_row_id_central,'12',0)                    
end                    
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH_forlr with(nolock)  WHERE src_tbl_id = 20 AND des_row_id=@des_row_id_central  AND des_tbl_id = 12                    
declare @nsrln int                    
set @nsrln=@serlen-LEN(@centralCode)                    
declare @Ccntr int ;set @Ccntr=@cntr+1                    
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                    
update TBL_NUM_SCH_forlr set cntr= @Ccntr WHERE src_tbl_id = 20 AND des_row_id=@des_row_id_central  AND des_tbl_id = 12   
        print 'BranchWise=' + ISNULL(@BranchWise, 'NULL');  
        print 'SerLen=' + ISNULL(@serlen, 'NULL');  
        print 'CentralCode=' + ISNULL(@centralCode, 'NULL');  
        print 'Ccntr=' + CAST(ISNULL(@Ccntr, 0) AS VARCHAR);  
        print 'Generated InvNum (Central)=' + ISNULL(@InvNum, 'NULL');  
end                    
else                     
begin                    
Declare @BranchCode varchar(3);Declare @Bcntr int;Declare @YearCode varchar(2);                    
select top 1 @BranchCode=right(isnull(ltrim(rtrim(branch_id)), '000'), 3) from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;   
  -- get last two digits of current year  
    set @YearCode = right(cast(year(getdate()) as varchar),2);  
if not exists (SELECT top 1 * FROM TBL_NUM_SCH_forlr with(nolock)  WHERE src_tbl_id = 20 AND des_row_id=@LoginBrachID 
AND des_tbl_id = 12 and rel_nm ='lr_frm2branch' )                    
begin                    
declare @max_row_id1 int;declare @new_row_id1 int;                    
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH_forlr with(nolock) order by row_id desc                    
set @new_row_id1=@max_row_id1 +1;                    
insert into TBL_NUM_SCH_forlr (row_id,src_tbl_id,des_row_id,des_tbl_id,rel_nm)  
values (@new_row_id1,'20',@LoginBrachID,'12','lr_frm2branch');                    
end                    
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH_forlr with(nolock)  WHERE   
src_tbl_id = 20 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12    
and rel_nm ='lr_frm2branch'  
declare @nsrln1 int                    
set @nsrln1=@serlen-LEN(@BranchCode)                    
Declare @Bncntr int; set @Bncntr=@Bcntr+1;                    
set @InvNum = @YearCode + @BranchCode +   
                  Replicate('0', @serlen - Len(@YearCode+@BranchCode) - Len(@Bncntr))   
                  + Cast(@Bncntr as varchar);                    
update TBL_NUM_SCH_forlr set cntr= @Bncntr WHERE src_tbl_id = 20   
AND des_row_id=@LoginBrachID  AND des_tbl_id = 12 and rel_nm='lr_frm2branch'  
        print 'BranchWise=' + ISNULL(@BranchWise, 'NULL');  
        print 'SerLen=' + ISNULL(@serlen, 'NULL');  
        print 'YearCode=' + ISNULL(@YearCode, 'NULL');  
        print 'BranchCode=' + ISNULL(@BranchCode, 'NULL');  
        print 'Bncntr=' + CAST(ISNULL(@Bncntr, 0) AS VARCHAR);  
        print 'Generated InvNum (Branch)=' + ISNULL(@InvNum, 'NULL');  
end             
if (@InvNum is null or ltrim(rtrim(@InvNum)) = '')  
begin  
    raiserror('Series Number generation failed', 16, 1);  
    return;  
end  
set @SeriesNumber= @InvNum     

IF EXISTS
(
    SELECT 1
    FROM tbl_lr_head
    WHERE lr_id = @SeriesNumber
)
BEGIN

    PRINT 'Duplicate LR_ID Found : ' + @SeriesNumber;

    DECLARE @LastLrId VARCHAR(20);
    DECLARE @NextCounter INT;

    SELECT @LastLrId = MAX(lr_id)
    FROM tbl_lr_head
    WHERE lr_id LIKE @YearCode + @BranchCode + '%';

    PRINT 'Last LR_ID = ' + ISNULL(@LastLrId,'NULL');

    SET @NextCounter =
        CAST(
            RIGHT(
                @LastLrId,
                LEN(@LastLrId)-LEN(@YearCode+@BranchCode)
            )
        AS INT) + 1;

    PRINT 'Next Counter = ' + CAST(@NextCounter AS VARCHAR);

    SET @SeriesNumber =
        @YearCode
        + @BranchCode
        + RIGHT(REPLICATE('0',5)+CAST(@NextCounter AS VARCHAR),5);

    PRINT 'New LR_ID = ' + @SeriesNumber;

    UPDATE TBL_NUM_SCH_forlr
    SET cntr=@NextCounter
    WHERE src_tbl_id=20
    AND des_row_id=@LoginBrachID
    AND des_tbl_id=12
    AND rel_nm='lr_frm2branch';

END

PRINT 'Generated LR_ID : ' + @SeriesNumber;

--begin    declare @newValue varchar(50); 
--EXEC lgt_sp_GetSeriesNumber_LR  @LoginBrachID,@newValue output    set @SeriesNumber = @newValue; 
--end 

Print 'Generated LR_ID: ' + @SeriesNumber;  
end