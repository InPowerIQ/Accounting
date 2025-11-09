''========================================================================
''Purpose : To generate Profit and Loss Report 

''Who             When          What
''--------        -------       ----------------------
''Santhi          10-Feb-15      Initial   
''
''Santhi          27-Aug-2015    To show error message while the runreport function throws exception.
''
''Karthik         24-Sep-2015    Added tabindex for controls, restricted enter key on checkbox.
''
''Anuranjana.A    21-Sept-2017   Client Side Conversion.
''
''Saranya.A       08-Dec-2017    To fix production issue(remove space in - P_p_report_name=P_AND_L) 
''
''Anuranjana A    21-Feb-2019    RDF to trdx conversion and trdx report calling via new webservice call. Removed the Excel Option.

''Yogeshkumar KG  03-Jan-2019   To add Excel option.
''
''Priyanka A      08-Jan-2020   Added AjaxLoadingPanel before Report Calling in ReportCountSuccess.
''
''Jone Selas N    14-Apr-2020   Removed System.Data.OracleClient namespace for Oracle DataAccess changes.
''
''Suresh Kumar P  24-Nov-2020   Removed skin reference.
''=========================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class General_Ledger_ProfitandLossReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''parameter - reportFormat added by Yogeshkumar KG on (01-03-2020)
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunProfitandLossReport(ByVal param As String, ByVal reportFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "GlPAndL", param, reportFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
