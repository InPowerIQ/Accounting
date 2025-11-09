'========================================================================
''Purpose : To generate Check Register Transaction Report 

''Who             When          What
''--------        -------       ----------------------
''Santhi          10-Feb-15      Initial
''
''Santhi          27-Aug-2015    To show error message while the runreport function throws exception.
''
''Karthik         23-Sep-2015    Added tabindex for controls, added properties to combobox.
''
''Kamatchi        19-Oct-2017    Added Ajax Loading Panel for Submit
''
''Karthika R      12-Jun-2019   Rdf to Trdx Conversion and TrdxReport calling via New Webservice call
''
''Jone Selas N    14-Apr-2020   Removed System.Data.OracleClient namespace for Oracle DataAccess changes.
''
''Amirtha A       24-Nov-2020   Removed Skin Reference.
''==============================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class General_Ledger_CheckRegisterTransactionsReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        TryCast(ucBankAccounts.FindControl("hfAllowInsert"), HiddenField).Value = "False"
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCheckRegisterTransactionReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "ChkTransactionRpt", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
