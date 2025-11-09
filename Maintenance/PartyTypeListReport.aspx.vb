'=====================================================================================
'' Purpose : To generate Party Type List Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi               09-Feb-2015            Initial
''
''  Santhi               27-Aug-2015            To show error message while the runreport function throws exception.
''
''  Santhi               24-Sep-2015            Did Dropdown changes for tab selection
''
''  Balkis               06-Oct-2015            Disintegrate Model. 
''
''  Anuranjana           11-Sep-2017            Client side conversion
''
''  Kiruthiga S          14-Nov-2018            Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''
''  Madan                09-Jun-2020            Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''================================================================================================ 
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports Telerik.Reporting
Imports ReportsWS

Partial Class Maintenance_PartyTypeList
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
	
	'HttpContext.Current.Session("login_db").ToString()  
	'Dim var1 As String = "HARDCODED STRING" 
	'Dim script As String = "<script type='text/javascript'>alert(HttpUtility.JavaScriptStringEncode(var1));</script>"
	'ClientScript.RegisterStartupScript(Me.GetType(), "AlertScript", script)

        'RadAjaxManager.GetCurrent(Me.Page).Alert(HttpContext.Current.Session("login_db").ToString() )
        'RadAjaxManager.GetCurrent(Me.Page).Alert(HttpContext.Current.Session("login_pwd").ToString() )

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParty(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                        " pty_typ_id " & _
                        " , pty_typ_code " & _
                        " , description " & _
                        " FROM " & _
                          " party_types " & _
                        " ORDER BY " & _
                          " pty_typ_code asc "

        con.ConnectionString = l_connStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_typ_code").ToString()
                itemData.Value = dtRow("pty_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function
    '' Added By Kiruthiga S On 11-16-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPartyTypeListReport(ByVal param As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport

        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "PtyTypListRpt", param, RptFormat)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
