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

using LogisticsCoreApi.DomainDesign;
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
                oApiOutputWrap = ApiResult.Failed(oException, "Error in Tools API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
