using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using RafaiWFCore.BaseDataServices;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using RafaiWFOrm;
using System.Linq.Expressions;
using LogisticsCoreApi.DataServices.Transactions.Poc;
using System.Text.Json;
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using Newtonsoft.Json;
using LogisticsCoreApi.DataServices.Transactions.Gdm;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Dashboards
{
    public class DashboardDataService : BaseUiDataServicesHandler
    {

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Stock data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "GetStoredProcedureData":
                        oApiOutputWrap = DashboardDataAccess.GetStoredProcedureData(oPostData.DataInPackets!["StockViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in Stock API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }

            return oApiOutputWrap;
        }
    }
}
