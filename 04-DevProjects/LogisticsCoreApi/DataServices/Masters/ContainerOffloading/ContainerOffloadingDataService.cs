using LogisticsCoreApi.DataServices.Transactions.SalesContract;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Masters.ContainerOffloading
{
    public class ContainerOffloadingDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of SalesContract data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = ContainerOffloadingDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.LogisticSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = ContainerOffloadingDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = ContainerOffloadingDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "sendLrWhatsApp":
                        try
                        {
                            string wLrNo = Convert.ToString(oPostData.DataInPackets["LrNo"]);
                            string wMobile = Convert.ToString(oPostData.DataInPackets["MobileNo"]);
                            string wMessage = Convert.ToString(oPostData.DataInPackets["Message"]);

                            var wFiles = Newtonsoft.Json.JsonConvert.DeserializeObject<List<ExternalDataServices.WaFile>>(Convert.ToString(oPostData.DataInPackets["Files"]));

                            IConfiguration oWaConfig = oHttpContext.RequestServices.GetRequiredService<IConfiguration>();

                            bool bWaSent = ExternalDataServices.WhatsAppService.ProcessLrWhatsApp( oWaConfig, wLrNo, wMobile, wMessage, wFiles);

                            oApiOutputWrap.Result = bWaSent ? 1 : -1;
                            oApiOutputWrap.ErrorMsg = bWaSent ? "" : "WhatsApp message could not be sent for LR " + wLrNo + ".";

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>
                            { { "Message", bWaSent ? "WhatsApp message sent successfully." : "WhatsApp message could not be sent for LR " + wLrNo + "." } };}
                         catch (Exception ex)
                         {
                            oApiOutputWrap.Result = -1;
                            oApiOutputWrap.ErrorMsg = ex.Message;

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string> 
                            { { "Message", ex.Message } };

                            // Log the actual exception for debugging.
                            Console.WriteLine("sendLrWhatsApp Error: " + ex);
                         }
                        break;


                    case "sendBulkLrWhatsApp":
                        try
                        {
                            string wMessage = Convert.ToString(oPostData.DataInPackets["Message"]);
                            string wRecipientsJson = Convert.ToString(oPostData.DataInPackets["Recipients"]);
                            string wFilesJson = Convert.ToString(oPostData.DataInPackets["Files"]);

                            // Validate recipients.
                            if (string.IsNullOrWhiteSpace(wRecipientsJson))
                            {
                                throw new Exception("LR recipients are required.");
                            }

                            // Validate uploaded PDF documents.
                            if (string.IsNullOrWhiteSpace(wFilesJson))
                            {
                                throw new Exception("PDF documents are required.");
                            }

                            // Deserialize recipients and files.
                            var wRecipients = Newtonsoft.Json.JsonConvert.DeserializeObject<List<ExternalDataServices.WaRecipient>>(wRecipientsJson);

                            var wFiles = Newtonsoft.Json.JsonConvert.DeserializeObject<List<ExternalDataServices.WaFile>>(wFilesJson);

                            if (wRecipients == null || wRecipients.Count == 0)
                            {
                                throw new Exception("No valid LR recipients were provided.");
                            }

                            if (wFiles == null || wFiles.Count == 0)
                            {
                                throw new Exception("No PDF documents were provided.");
                            }

                            // Get WhatsApp configuration.
                            IConfiguration oWaConfig = oHttpContext.RequestServices.GetRequiredService<IConfiguration>();

                            // Send the documents separately to each LR's respective driver.
                            List<ExternalDataServices.WaRecipientResult> wResults = ExternalDataServices.WhatsAppService.ProcessBulkLrWhatsApp( oWaConfig, wRecipients,wMessage, wFiles);

                            if (wResults == null)
                            {
                                throw new Exception("Bulk WhatsApp service returned no response.");
                            }

                            // Calculate successful and failed recipients.
                            int nSuccessCount = wResults.Count(x => x.Success);
                            int nFailureCount = wResults.Count(x => !x.Success);

                            string wSummary =$"Bulk WhatsApp processing completed. Successful: {nSuccessCount}, Failed: {nFailureCount}.";

                            oApiOutputWrap.Result = nSuccessCount > 0 ? 1 : -1;

                            oApiOutputWrap.ErrorMsg = nSuccessCount > 0 ? "" : "WhatsApp messages could not be sent to any selected LR recipient.";

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string> { { "Message", wSummary }, { "Results", Newtonsoft.Json.JsonConvert.SerializeObject(wResults) }};
                        }
                        catch (Exception ex)
                        {
                            oApiOutputWrap.Result = -1;
                            oApiOutputWrap.ErrorMsg = ex.Message;

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>{ { "Message", ex.Message }};

                            Console.WriteLine("sendBulkLrWhatsApp Error: " + ex);}
                        break;


                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in Tools API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
