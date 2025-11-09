'=====================================================================================
'' Purpose : To generate Account Receivable Aging Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi               04-Feb-2015            Initial
''
''  Karthik              24-Aug-2015            Removed MyConnStr from connection string.
''
''  Karthik              27-Aug-2015            To show error message while the runreport function throws exception.
''
''  Karthik              02-Sep-2015            Changed the report name for aging and aging details.
''
''  Karthik              22-Sep-2015            Changed tabindex for controls, restricted enter key for checkbox.
''
''  Poorna K             06-Oct-2017            Passed Additional parameter (hfPageName) for ucPartySearch.
''
''  Kamatchi             02-Jan-2018            Added Ajax Loading panel for report button
''
''  Kavitha N            21-Nov-2018           Rdf to Trdx Conversion and TrdxReport calling via New Webservice call,
''                                             Removed ar_aging_detail Report (not in use) and its Calling funtion rbDetRep_OnClientClicking() as per Rams Instruction. 
''
''  Vijaya Vaishnavi.J.M 13-Apr-2020           Removed System.Data.OracleClient for Oracle Data Access Changes
''====================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Receivables_AccountsReceivableAging
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rdpAsOfDate.SelectedDate = Date.Today
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbSumRepxls.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAccountsReceivableAgingReport(ByVal param As String, ByVal Reportname As String, ByVal Destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", Reportname, param, Destformat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
