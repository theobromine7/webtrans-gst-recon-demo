using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataServices.Transactions.Indent;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.SalesContract
{
    public class SalesContractDataService : BaseUiDataServicesHandler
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
                        oApiOutputWrap.DataOutPackets = SalesContractDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.LogisticSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = SalesContractDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = SalesContractDataAccess.saveEntityGraphMain(oPostData.DataInPackets["saveEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    //case "getEntityGraph":
                    //    oApiOutputWrap = SalesContractDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.LogisticSessionData!);
                    //    break;

                    //case "saveEntityGraph":
                    //    oApiOutputWrap = SalesContractDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.LogisticSessionData!);
                    //    break;
                    case "ExcelImport":
                        oApiOutputWrap = SalesContractDataAccess.ExcelImport(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "cloneSalesContract":
                       oApiOutputWrap = SalesContractDataAccess.cloneSalesContract(oPostData.DataInPackets["EntityRowId"], oPostData.LogisticSessionData!);
                        
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, oException.InnerException.ToString());
            }
            return oApiOutputWrap;
        }
    }
}
