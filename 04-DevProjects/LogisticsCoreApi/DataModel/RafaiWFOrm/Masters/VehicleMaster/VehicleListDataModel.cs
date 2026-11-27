using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster
{
    internal class VehicleList
    {
        public int RowId { get; set; }
        public string VehicleNumber { get; set; } 
        public string? ChassisNumber { get; set; }
        public string PermitDate { get; set; }
        public string RtoRegisterationNumber { get; set; }
        public string PucDate { get; set; }
        public string FitnessCheckDate { get; set; }
        public string VehicleType { get; set; }
        public string Nature { get; set; }
        public string Vendor { get; set; }
        public string Status { get; set; }
    }
}
