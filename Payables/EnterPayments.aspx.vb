'==========================================================================
'' Purpose: To create payments(checks).

'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       05-Jan-15                   Initial
''
''Karthik                       24-Aug-2015                 Removed MyConnStr from sqldatasource.
''
''Karthik                       22-Sep-2015                 Changed tabIndex, restricted enterkey for raddatepicker.
''
''Karthik                       08-Oct-2015                 Changed where condition in sqldatasource to enhance performance.
''
''Karthika R                    07-Oct-2019                 Removed RedirectToPrintChecks() and Added GetRadWindow(), OpenWindow() functions.
''
'' Saranya A                    23-Mar-2020                 Change the datatype of oracleparameter from 'varchar' into 'char' for OrcleMigration 
''
'' Madan                        12-Jun-2020                 Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=========================================================================

Imports Telerik.Web.UI
Imports System.Data

Partial Class Payables_EnterPayments
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString
    Dim wsAccounting As New wsAccounting

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim a As System.Diagnostics.Process = System.Diagnostics.Process.GetCurrentProcess()
        sdsParties.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        Dim rgBankAcc As RadGrid = TryCast(ucBankAccounts.FindControl("rgBankAcc"), RadGrid)
        rgBankAcc.MasterTableView.IsItemInserted = True
        Dim hfAllowInsert As HiddenField = TryCast(ucBankAccounts.FindControl("hfAllowInsert"), HiddenField)
        hfAllowInsert.Value = False
        Dim editTemp As GridEditableItem = rgBankAcc.MasterTableView.GetInsertItem
        If Not Page.IsPostBack Then
            Dim retVal As String
            retVal = wsAccounting.ValidateGLDate(Format(Date.Now, "dd/MMM/yy").ToString)
            If (retVal.Contains("SUCCESS") = True) Then
                If retVal.Split("|")(1) = "" Then
                    rdpDueDate.SelectedDate = Date.Now
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(1))
                End If
            Else
                RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(1))
            End If
            rdpCheckDate.SelectedDate = Date.Now
            cbSelectAll.Checked = True
        End If
    End Sub

    Protected Sub rbCreateChecks_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateChecks.Click
        Dim dsPayments As New DataSet()
        Dim row As DataRow
        Dim ErrMsg As New OracleParameter
        Dim dsBills As New DataSet
        Dim pty_id_list As New ArrayList
        dsPayments.ReadXml(Server.MapPath("~/Payables/Payments.xml"))
        dsPayments.Clear()
        dsBills.ReadXml(Server.MapPath("~/Payables/Bills.xml"))
        dsBills.Clear()
        Session("BankAccID") = hfBnkAccID.Value

        For Each Item In rgParties.MasterTableView.GetSelectedItems
            row = dsPayments.Tables(0).NewRow
            row("pty_id") = Item.GetDataKeyValue("PTY_ID")
            row("amt_to_pay") = TryCast(Item.FindControl("hfAmtToPay"), HiddenField).Value
            If rlbBills.FindItemByText(Item.GetDataKeyValue("PTY_ID")) Is Nothing Then
                pty_id_list.Add(Item.GetDataKeyValue("PTY_ID"))
            End If
            dsPayments.Tables(0).Rows.Add(row)
        Next
        For Each Item In rlbBills.Items
            For Each bill In Split(Item.value, "//")
                row = dsBills.Tables(0).NewRow
                row("pty_id") = Item.text
                row("bil_id") = Split(bill, "||")(0)
                row("amt") = Split(bill, "||")(1)
                row("bil_sel") = "NO"
                dsBills.Tables(0).Rows.Add(row)
            Next
        Next
        For Each Item In pty_id_list
            row = dsBills.Tables(0).NewRow
            row("pty_id") = Item
            row("bil_id") = ""
            row("amt") = ""
            row("bil_sel") = "ALL"
            dsBills.Tables(0).Rows.Add(row)
        Next

        If dsPayments.Tables(0).Rows.Count > 0 Then
            Try
                con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand("acc_pkg.create_check", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CKR_DATE", OracleDbType.TimeStamp).Value = rdpCheckDate.SelectedDate
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleDbType.Int64).Value = hfBnkAccID.Value
                cmd.Parameters.Add("P_DUE_DATE", OracleDbType.TimeStamp).Value = rdpDueDate.SelectedDate
                cmd.Parameters.Add("P_PTY_XML", OracleDbType.Clob).Value = dsPayments.GetXml.ToString
                cmd.Parameters.Add("P_BIL_XML", OracleDbType.Clob).Value = dsBills.GetXml.ToString
                ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 4000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString()
                If ErrMsg.Value = "SUCCESS" Then
                    Session("BankAccCode") = hfBnkAccCode.Value
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "displayalertmessage", "OpenWindow();", True)
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString)
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                dsBills.Dispose()
                dsPayments.Dispose()
                dsPayments.Clear()
                con.Close()
                pty_id_list.Clear()
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgParties.DataBind()
        rgParties.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgParties.Columns(5).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgParties.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(7).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(8).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(9).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(10).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(11).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgParties.Columns(12).CurrentFilterFunction = GridKnownFunction.StartsWith
        rlbBills.Items.Clear()
    End Sub
End Class
