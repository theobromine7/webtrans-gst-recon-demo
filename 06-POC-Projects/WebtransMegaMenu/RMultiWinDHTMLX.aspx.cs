using System;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MegaMenu : Page
{
    string var_UserName = "";
    public string UserName
    {
        get
        {
            return HttpContext.Current.Session["UserName"] == null
                ? ""
                : HttpContext.Current.Session["UserName"].ToString();
        }
        set
        {
            HttpContext.Current.Session["UserName"] = value;
        }
    }
    public string SessionId
    {
        get
        {
            return HttpContext.Current.Session["CustomSessionId"] == null
                ? "-1"
                : HttpContext.Current.Session["CustomSessionId"].ToString();
        }
        set
        {
            HttpContext.Current.Session["CustomSessionId"] = value;
        }
    }
    public string LoginBranch
    {
        get
        {
            return HttpContext.Current.Session["Branch"] == null
                ? ""
                : HttpContext.Current.Session["Branch"].ToString();
        }
        set
        {
            HttpContext.Current.Session["Branch"] = value;
        }
    }
    public string LoginDept
    {
        get
        {
            return HttpContext.Current.Session["BusDept"] == null
                ? ""
                : HttpContext.Current.Session["BusDept"].ToString();
        }
        set
        {
            HttpContext.Current.Session["BusDept"] = value;
        }
    }
    public string LoginAccount
    {
        get
        {
            return HttpContext.Current.Session["BusAcc"] == null
                ? ""
                : HttpContext.Current.Session["BusAcc"].ToString();
        }
        set
        {
            HttpContext.Current.Session["BusAcc"] = value;
        }
    }
    public string LoginYear
    {
        get
        {
            return HttpContext.Current.Session["FinYear"] == null
                ? ""
                : HttpContext.Current.Session["FinYear"].ToString();
        }
        set
        {
            HttpContext.Current.Session["FinYear"] = value;
        }
    }

    public string FileName
    {
        get
        {
            return UserName + "Menu.xml";
        }
    }
    protected void Page_Load(object sender, EventArgs e)
    {
        if (UserName == "") { Response.Redirect("FrmRloginmain.aspx"); }

        PopulateInfoChips();

        string xmlContent = LoadMenuXml();
        xmlContent = InjectSessionId(xmlContent);
        EmitMenuScript(xmlContent);

        // Also emit branch/year to JS for the home screen stat tiles
        EmitHomeStats();
    }

    // ── Topbar chips ───────────────────────────────────────────────
    private void PopulateInfoChips()
    {
        lblBranch.Text = LoginBranch;
        lblYear.Text = LoginYear;
        lblUser.Text = UserName;
        lblDept.Text = LoginDept;
        lblLog.Text = lblLog.Text + " UserName:" + UserName;
        lblLog.Text = lblLog.Text + " SessionId:" + SessionId;
        lblSessionId.Text = SessionId;

        // lnkTracking URL is static in markup; extend here if needed
    }

    // ── Load XML ───────────────────────────────────────────────────
    private string LoadMenuXml()
    {
        string fileName = UserName.ToString() + "Menu.xml";
        lblLog.Text = lblLog.Text + " - fileName:" + fileName;
        // Default path: menu.xml at site root. Change as needed.
        string xmlPath = Server.MapPath("~/" + fileName);
        lblLog.Text = lblLog.Text + " - xmlPath:" + fileName;

        if (!File.Exists(xmlPath))
            return "<?xml version=\"1.0\"?><menu></menu>";
        return File.ReadAllText(xmlPath, System.Text.Encoding.UTF8);
    }

    // ── Replace $$$$$ with real LegacySessionId ────────────────────
    private string InjectSessionId(string xmlContent)
    {
        xmlContent = xmlContent.Replace("$$$$$", SessionId);
        return xmlContent;
    }

    private string GetLegacySessionId()
    {
        if (Session["LegacySessionId"] != null && Session["LegacySessionId"].ToString() != "")
            return Session["LegacySessionId"].ToString();
        if (Session["SessionId"] != null && Session["SessionId"].ToString() != "")
            return Session["SessionId"].ToString();
        return Session.SessionID;
    }

    // ── Emit XML to JS ─────────────────────────────────────────────
    private void EmitMenuScript(string xmlContent)
    {
        xmlContent = xmlContent
            .Replace("\\", "\\\\")
            .Replace("\"", "\\\"")
            .Replace("\r\n", "\\n")
            .Replace("\r", "\\n")
            .Replace("\n", "\\n")
            .Replace("$$$$$", SessionId);

        ClientScript.RegisterStartupScript(
            this.GetType(), "menuXml",
            "window.__MENU_XML__ = \"" + xmlContent + "\";",
            true);
    }

    // ── Emit branch + year for home stats tiles ────────────────────
    private void EmitHomeStats()
    {
        string branch = LoginBranch;
        string year = LoginYear;

        branch = branch.Replace("\"", "\\\"");
        year = year.Replace("\"", "\\\"");

        string script =
            "window.__BRANCH__ = \"" + branch + "\";" +
            "window.__FIN_YEAR__ = \"" + year + "\";";

        ClientScript.RegisterStartupScript(
            this.GetType(), "homeStats", script, true);
    }
}
