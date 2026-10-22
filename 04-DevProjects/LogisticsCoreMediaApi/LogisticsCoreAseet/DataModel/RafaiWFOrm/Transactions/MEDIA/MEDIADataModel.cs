
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreAseet.DataModel.RafaiWFOrm.Transactions.MEDIA
{

    public class MEDIAUploadedImages
    {
        public List<MEDIAImagesList>? MEDIAImagesList { get; set; }
    }

    public class MEDIAImagesList
    {
        public string? Name { get; set; }
        public string? URL { get; set; }

    }
    public class MEDIAImages
    {
        public List<UploadImage>? UploadImage { get; set; }
    }

    public class UploadImage
    {
        public string? title { get; set; }
        public string? ImageData { get; set; }
        public string? ImgType { get; set; }
        public string? FolderID { get; set; }
          public string? RootFolderName { get; set; }
    }

}
