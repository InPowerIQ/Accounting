'========================================================================
''Purpose : To generate Fiscal Year Profit and Loss Report 

''Who             When          What
''--------        -------       ----------------------
''Santhi          10-Feb-15      Initial   
''
''Karthik         24-Aug-15     Removed MyConnStr from sqldatasource.
''
''Santhi          27-Aug-2015   To show error message while the runreport function throws exception.
''
''Karthik         24-Sep-2015   Added tabindex for controls, restricted enter key on checkbox, added properties on combobox.
''
''Kamatchi        25-Oct-2017   Client Side Conversation   
''
''Karthika R      03-Jan-2019   Rdf to Trdx Conversion and TrdxReport calling via New Webservice call
''
''Jone Selas N    14-Apr-2020   Removed System.Data.OracleClient namespace for Oracle DataAccess changes.

''Sathish kumar SR 07-Jul-2020  Added  Excel option for GlFyAndL report.
''
''Karthika R       08-Aug-2020  Added alert message when fiscal year combobox has no value in rbSubmit_OnClientClicking. 
''
''Pavithra R       24-Nov-2020  Removed Skin Reference.
''============================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class General_Ledger_FiscalYearProfitandLossReport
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
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetYear(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFisYear As New OracleDataAdapter
        Dim dtFisYear As New DataTable()

        con.ConnectionString = l_connStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT    " & _
                    "  DISTINCT  year   " & _
                " FROM      " & _
                    "  gl_periods       " & _
                " ORDER BY  " & _
                    " year DESC "

        cmd = New OracleCommand(query, con)
        daFisYear = New OracleDataAdapter(cmd)
        dtFisYear = New DataTable()

        Try
            con.Open()
            daFisYear.Fill(dtFisYear)
            For Each dtRow As DataRow In dtFisYear.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("year").ToString()
                itemData.Value = dtRow("year").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            cmd.Dispose()
            dtFisYear.Clear()
            dtFisYear.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFiscalYearProfitandLossReport(ByVal param As String, ByVal reportFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "GlFyPAndL", param, reportFormat)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
