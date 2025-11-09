
'========================================================================
''Purpose : To generate Balance Sheet Report 

''Who             When          What
''--------        -------       ----------------------
''Santhi          10-Feb-15      Initial   
''
''Santhi          27-Aug-2015    To show error message while the runreport function throws exception.
''
''Karthik         24-Sep-2015    Added tabindex for controls, restricted enter key on checkbox.
''
''Anuranjana      19-sept-2017   Client side conversion
''
''Priyanka A      26-Dec-2018    Rdf to Trdx Conversion and TrdxReport calling via New Webservice call. 
''
''Yogeshkumar KG  20-Dec-2019    To add Excel option
''
''Jone Selas N    14-Apr-2020    Removed System.Data.OracleClient namespace for Oracle DataAccess changes.

''Mahalakshmi C   24-Nov-2020    Removed Skin Reference
''============================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Partial Class General_Ledger_BalanceSheet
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
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub
    '' Added By Priyanka A On 26-Dec-2018-Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 
    '' parameter - reportFormat added by Yogeshkumar KG on (12-20-2019)
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBalanceSheetReport(ByVal trdxparam As String, ByVal reportFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWsObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWsObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "GLBalanceSheet", trdxparam, reportFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
