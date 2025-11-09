'=====================================================================================
'' Purpose : To generate Chart Of Accounts Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi               06-Feb-2015            Initial
''
''  Santhi               27-Aug-2015            To show error message while the runreport function throws exception.
''
''  Santhi               24-Sep-2015            Did Dropdown changes for tab selection
''
''  Balkis               06-Oct-15              Disintegrate Model. 
''
''  kamatchi             03-Oct-17              Client Side Conversation   
''
''  karthik              03-Oct-17              Changed WebServiceSettings in rcbAccTypes (removed 'New' in path).   
''
''  Sarulatha T S        15-Nov-18              Rdf to Trdx Conversion 
''
''  Monica V K           14-Apr-20              Removed OracleClient dll for Oracle DataAccess Change
''================================================================================================ 
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Maintenance_ChartofAccountsReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfLogoPath.Value = GetLogoPath.GetServerPath()

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

    End Sub
   
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetChartOfAcc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCOA As New OracleDataAdapter
        Dim dtCOA As New DataTable()

        con.ConnectionString = l_connStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                                "   acc_typ_id          AccTypId " & _
                                " , acc_typ_code        AccountType " & _
                                " , description         Description " & _
                                " , category	        Category " & _
                    " FROM " & _
                               " accnt_types " & _
                    " ORDER BY " & _
                                   " Category, AccountType "


        cmd = New OracleCommand(query, con)
        daCOA = New OracleDataAdapter(cmd)
        dtCOA = New DataTable()

        Try
            con.Open()
            daCOA.Fill(dtCOA)
            For Each dtRow As DataRow In dtCOA.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("AccTypId")
                itemData.Text = dtRow("AccountType").ToString()
                itemData.Attributes("Description") = dtRow("Description").ToString()
                itemData.Attributes("Category") = dtRow("Category").ToString()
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
            dtCOA.Clear()
            daCOA.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    '' Added by Sarulatha (15-Nov-18) for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunChartOfAccountsReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "CoaRpt", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class