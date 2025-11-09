'=====================================================================================
'' Purpose : To generate Transaction Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               06-Feb-2015            Initial
''
''  Santhi               27-Aug-2015            To show error message while the runreport function throws exception.
''
''  Karthik              22-Sep-2015            Restricted enter and backspace key on radtextbox, changed tabIndex on raddatepicker.
''
''  Saranya.A            29-Aug-2017            Pass Pty_id to p_p_pty_id parameter to report(Production issue) - hfPtyID changed into hfSelPtyID.
''  
''  Anuranjana.A         13-Sept-2017           Client Side Conversion.
''
''  Sarulatha T S        11-Dec-2018            Rdf to Trdx Conversion
''
''  Madan                02-Jun-2020            Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''  
''  Suresh Kumar P       24-Nov-2020            Removed skin reference.
''================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Payables_TransactionReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added by Sarulatha (12-Dec-18) for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTransactionReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "APTransactionRpt", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class