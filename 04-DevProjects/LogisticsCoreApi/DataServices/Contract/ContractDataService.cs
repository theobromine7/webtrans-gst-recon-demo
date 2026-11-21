using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using RafaiWFOrm;
using System.Linq.Expressions;
using RafaiWFCore.ApiLogger;
using LogisticsCoreApi.DataServices.Transactions.Poc;
using System.Text.Json;
using RafaiWFCore.Utility;
using Newtonsoft.Json;
using LogisticsCoreApi.DataServices.Transactions.Gdm;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Contract
{
    public class ContractDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of contract data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getCashMemoContractRates":
                        //oApiOutputWrap = ContractDataAccess.getCashMemoContractCharges(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in contract API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }

            return oApiOutputWrap;
        }
    }
}
