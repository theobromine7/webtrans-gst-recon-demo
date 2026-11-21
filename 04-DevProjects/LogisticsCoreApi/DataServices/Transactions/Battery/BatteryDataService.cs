using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.TyreInventory;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Transactions.Battery
{
    public class BatteryDataService : BaseUiDataServicesHandler
    {

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Battery Entry data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = BatteryDataAccess.getBatteryEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getrEntityGraph":
                        oApiOutputWrap = BatteryDataAccess.getBatteryEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = BatteryDataAccess.saveBatteryEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                   
                    case "BatteryUpload":
                        oApiOutputWrap = BatteryDataAccess.BatteryUpload(oPostData.DataInPackets!, oPostData.CoreSessionData!);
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
