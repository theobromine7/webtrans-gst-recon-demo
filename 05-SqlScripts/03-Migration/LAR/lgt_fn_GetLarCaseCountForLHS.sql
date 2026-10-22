IF OBJECT_ID('dbo.lgt_fn_GetLarCaseCountForLHS', 'FN') IS NOT NULL
    DROP FUNCTION dbo.lgt_fn_GetLarCaseCountForLHS;
GO
-- select dbo.lgt_fn_GetLarCaseCountForLHS(45578)
CREATE FUNCTION dbo.lgt_fn_GetLarCaseCountForLHS
(
    @nDocRowId int
)
RETURNS INT
AS
BEGIN
 
-- Get LAR Case count for LHS
--declare @nDocRowId int = 77;

declare @nShortQuantity int, @sLrId varchar(500), @nIsFinal int, @nCaseDef int, @nObjId int, @nCaseStatus int, @nCount int;
select  @nCaseDef=24, @nObjId=119, @nCaseStatus=4;

select @nCount=count(caseId) from [Cases] where case2casedefinition=@nCaseDef and   doc_obj_id=@nObjId and StatusId <> @nCaseStatus 
and doc_foc_row_id  in (select a.row_id from TBL_LAR_HEAD a where a.lar_lhs2lhs_head = @nDocRowId)

return isnull(@nCount,0)
END