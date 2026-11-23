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
