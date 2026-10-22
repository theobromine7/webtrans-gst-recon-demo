


IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('sp_GetRFQEmailBody') AND type = 'P')
BEGIN
    DROP PROCEDURE sp_GetRFQEmailBody;
END
GO

CREATE PROCEDURE [dbo].[sp_GetRFQEmailBody]
    @RowId INT
AS
BEGIN
    SET NOCOUNT ON;
	--live
  DECLARE @BaseUrl NVARCHAR(MAX) = 'https://tmsin2.fmlogistic.in/angular/App/rfq-transentry?RowId=';
  --testing
    -- DECLARE @BaseUrl NVARCHAR(MAX) = 'https://testtmsin8.fmlogistic.in/angular/App/rfq-transentry?RowId=';

    DECLARE @FullLink NVARCHAR(MAX) = @BaseUrl + CAST(@RowId AS NVARCHAR);

    DECLARE @EmailBody NVARCHAR(MAX) = 
    '<div style="text-align: left;">' + 
    '<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Dear Associate,</span></p>' + 
    '<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Refer to below details, we request you to please see the link of RFQ, you need to click on the same link and provide best rates for movement.<br />You&nbsp;will get a Shipment profile &amp; other details in the same link. We are looking forward to your best quotes considering the delivery timeline.</span></p>' + 
    '<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Please provide separate per trip quote as per below movement</span></p>' + 
    '<p><span style="font-family: Verdana,sans-serif; font-size: 10pt;"><strong>' + 
    '<a href="' + @FullLink + '" target="_blank" rel="noopener">LINK : ' + @FullLink + '</a>' + 
    '</strong></span></p>' + 
    '<p><strong><u><span style="font-size: 11pt; font-family: Verdana,sans-serif;color:red;">Please ensure Availability of lash belts and tarpaulins.</span></u></strong></p>' + 
    '<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Quote Submission Date &amp; Time :- Today within 6hrs after receiving an RFQ</span></p>' + 
    '<p><strong><u><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Your immediate reply with a competitive quote will be highly appreciable.</span></u></strong></p>' + 
    '<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Any further clarity required, please revert back to us.</span></p>' + 
    '</div>' + 
    '<p><u></u><u></u> <br /><br /><strong>Thanks and regards<br />' + 
    '<img src="https://lh6.googleusercontent.com/Rfytv26tPXnC8DNlfb4m0wPTKXonCbwMQqiHs0bY9iX0WVYMVK4hNV0LHiWEgFr0dlhl_vn9I6VaylTH4j0rvSPXLEBSABOp_oWZ4M9hmajSC8Aj1-R0K0wAiHBQylo15OJN3OAW" width="171" height="48" style="border: none;" class="fr-fic fr-dii" />' + 
    '</strong></p>';

    SELECT @EmailBody AS EmailBody, @FullLink AS RFQLink;
END
