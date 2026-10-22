using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Azure;

namespace LogisticsCoreApi.ExternalDataModel
{
    public class JwfMobileDataModel
    {
        public class Response
        {
            public bool IsValid { get; set; }
            public string Message { get; set; }
        }


        public class LoginRequest
        {
            public Int64 Id { get; set; }
            public string Username { get; set; }
            public string Password { get; set; }
            public string MobileNo { get; set; }
            public string Version { get; set; }

        }
        public class LoginResponse : Response
        {
            public LoginResponse()
            {
                isSaved = false;
            }
            public Int64 Id { get; set; }
            public Int64 CustId { get; set; }
            public string Username { get; set; }
            public string Password { get; set; }
            public string MobileNo { get; set; }
            public bool isSaved { get; set; }
        }
    }
}
