using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Tools;
using LogisticsCoreApi.DataServices.Transactions.PurchaseOrder;
using LogisticsCoreApi.DataServices.Transactions.TyreInventory;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.TyreInventory
{
  
    public class TyreInventoryDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of TyreEntry data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = TyreInventoryDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;                    
                    case "getrEntityGraph":
                        oApiOutputWrap = TyreInventoryDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = TyreInventoryDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "ShowExistingData":
                        oApiOutputWrap = TyreInventoryDataAccess.ShowExistingData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "TyreUpload":
                        oApiOutputWrap = TyreInventoryDataAccess.TyreUpload(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                        //case "GetTyreInventoryList":
                        //    oApiOutputWrap = TyreInventoryDataAccess.GetTyreInventoryList(oPostData.DataInPackets["TyreInventoryViewListSearchParms"], oPostData.CoreSessionData!);
                        //    break;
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
