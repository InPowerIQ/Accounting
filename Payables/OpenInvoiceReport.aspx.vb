'=====================================================================================
'' Purpose : To generate Open Invoice Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -----------------------------------------------------------------------------------------------
''  Balkis               06-Feb-2015            Initial
''
''  Santhi               27-Aug-2015            To show error message while the runreport function throws exception.
''
''  Karthik              22-Sep-2015            Restricted enter and backspace key on radtextbox.
''
''  Kamatchi             13-Sep-2017            To change the Hidden field from hfPtyId to hfSelPtyId in rbSubmit_Click
''
''  Poorna K             06-Oct-2017            Passed Additional parameter (hfPageName) for ucPartySearch
''
''  Kamatchi             12-Oct-2017            Ajax Loading Panel for Submit
''  
''  Priyanka A           19-Nov-2018            Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 	
''
''  Madan                03-Jun-2020            Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''================================================================================================  

Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Payables_OpenInvoiceReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub
    '' Added By Priyanka A On 19-Nov-2018-Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 	
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunOpenInvoiceReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "ApOpenInvRpt", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
   
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
