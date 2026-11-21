using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Masters.DriverMaster;
using LogisticsCoreApi.DataServices.Transactions.Submission;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Transactions.TollTaxDetail
{
    public class TollTaxDetailDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Submission data service with  '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = TollTaxDetailDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveEntityGraph":
                        oApiOutputWrap = TollTaxDetailDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;

                    case "getEntityGraph":
                        oApiOutputWrap = TollTaxDetailDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;

                }

            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in TollTaxDetail Api Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }

            return oApiOutputWrap;

        }
    }
}
