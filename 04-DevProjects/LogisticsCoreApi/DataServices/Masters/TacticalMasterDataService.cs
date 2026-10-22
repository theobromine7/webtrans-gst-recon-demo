using LogisticsCoreApi.DataServices.Transactions.Gdm;
using Microsoft.AspNetCore.Http;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Masters
{
    public class TacticalMasterDataService : BaseUiDataServicesHandler
    {

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Tactical Master data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "saveNewVehicle":
                        oApiOutputWrap = TacticalMasterDataAccess.saveNewVehicle(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tactical Master API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }

    }
}
