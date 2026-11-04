using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.SalesContract;
using LogisticsCoreApi.DataServices.Transactions.User;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.TripClosing
{
    public class TripClosingDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = TripClosingDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getEntityGraph":
                        oApiOutputWrap = TripClosingDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;

                    case "getTripPrintData":
                        oApiOutputWrap = TripClosingDataAccess.getTripPrintData(oPostData.DataInPackets["EntityRowId"]);
                        break;

                    case "saveEntityGraph":
                        oApiOutputWrap = TripClosingDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.LogisticSessionData!);
                        break;
                    case "getVehicleKmStatus":
                        oApiOutputWrap = TripClosingDataAccess.getVehicleKmStatus(oPostData.DataInPackets["VehicleRowId"], oPostData.DataInPackets["TripRowId"]);
                        break;
                    case "ExcelImport":
                        oApiOutputWrap = TripClosingDataAccess.ExcelImport(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    //case "GetDistanceList":
                    //    oApiOutputWrap = DistanceMasterDataAccess.GetViewList(oPostData.DataInPackets["DistanceViewListSearchParms"], oPostData.CoreSessionData!);
                    //    break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            { 
                string sExceptionMsg = "Error in  API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
