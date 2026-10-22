IF EXISTS (SELECT 1 FROM sys.objects 
           WHERE LOWER(name) = LOWER('lgt_sp_GetPartyDetailsByGst') 
           AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_GetPartyDetailsByGst;
END
GO

CREATE PROCEDURE lgt_sp_GetPartyDetailsByGst
    @json NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        JSON_VALUE(@json, '$.PartyDetails.gstin')      AS GstCustWise,
        JSON_VALUE(@json, '$.PartyDetails.tradeName')  AS CustName,
        JSON_VALUE(@json, '$.PartyDetails.address1')   AS Line1,
        JSON_VALUE(@json, '$.PartyDetails.address2')   AS Line2,
        JSON_VALUE(@json, '$.PartyDetails.pinCode')    AS PinCode,
        JSON_VALUE(@json, '$.PartyDetails.stateCode')  AS StateCode,
		JSON_VALUE(@json, '$.PartyDetails.txpType')    AS TaxType
END