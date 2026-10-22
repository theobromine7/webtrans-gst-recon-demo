using System;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MegaMenu : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        PopulateInfoChips();

        string xmlContent = LoadMenuXml();
        xmlContent        = InjectSessionId(xmlContent);
        EmitMenuScript(xmlContent);
        EmitHomeStats();
    }

    // ── Topbar chips ───────────────────────────────────────────────
    private void PopulateInfoChips()
    {
        string branchName = Session["BranchName"] != null ? Session["BranchName"].ToString() : "—";
        string finYear    = Session["FinYear"]     != null ? Session["FinYear"].ToString()     : "—";

        lblBranch.Text = branchName;
        lblYear.Text   = finYear;
    }

    // ── Load XML ───────────────────────────────────────────────────
    private string LoadMenuXml()
    {
        string xmlPath = Server.MapPath("~/menu.xml");
        if (!File.Exists(xmlPath))
            return "<?xml version=\"1.0\"?><menu></menu>";
        return File.ReadAllText(xmlPath, System.Text.Encoding.UTF8);
    }

    // ── Replace $$$$$ with real session value ──────────────────────
    private string InjectSessionId(string xmlContent)
    {
        return xmlContent.Replace("$$$$$", GetLegacySessionId());
    }

    private string GetLegacySessionId()
    {
        if (Session["LegacySessionId"] != null && Session["LegacySessionId"].ToString() != "")
            return Session["LegacySessionId"].ToString();
        if (Session["SessionId"] != null && Session["SessionId"].ToString() != "")
            return Session["SessionId"].ToString();
        return Session.SessionID;
    }

    // ── Emit XML as JS variable ───────────────────────────────────
    private void EmitMenuScript(string xmlContent)
    {
        xmlContent = xmlContent
            .Replace("\\",  "\\\\")
            .Replace("\"",  "\\\"")
            .Replace("\r\n","\\n")
            .Replace("\r",  "\\n")
            .Replace("\n",  "\\n");

        ClientScript.RegisterStartupScript(
            this.GetType(), "menuXml",
            "window.__MENU_XML__ = \"" + xmlContent + "\";",
            true);
    }

    // ── Emit branch + year for home stat tiles ─────────────────────
    private void EmitHomeStats()
    {
        string branch = (Session["BranchName"] != null ? Session["BranchName"].ToString() : "—").Replace("\"", "\\\"");
        string year   = (Session["FinYear"]     != null ? Session["FinYear"].ToString()     : "—").Replace("\"", "\\\"");

        ClientScript.RegisterStartupScript(
            this.GetType(), "homeStats",
            "window.__BRANCH__ = \"" + branch + "\"; window.__FIN_YEAR__ = \"" + year + "\";",
            true);
    }
}
