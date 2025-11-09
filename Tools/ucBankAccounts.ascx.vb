'=====================================================================================
'' Purpose : To select Bank Accounts
''
''  Parameters: hfAllowInsert - Valid Values are "True"(To allow insert/update/delete) or "False"(To View)
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Add this function in javascript of calling page :
''      ucBankAccReturn(BnkAccID,BnkAccCode,CashAccID, CashAccNum){
''          'Action after select the Account
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' EnterPayments.aspx               Payables/Enter Payments             Karthik
'' BankAccounts.aspx                Maintenance/Bank Accounts           Santhi
'' PrintChecks.aspx                 Payables/Print Checks               Balkis
'' CheckRegister.aspx               GeneralLedger/Check Register        Balkis
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Karthik              07-Jan-15             Initial
''  , Balkis
''  
''  Santhi               13-Jan-15              Added deleted function for Dependency Record
''
''  Karthik              06-Oct-2015            Splitted model file.
''
''  Nithya.R             10-Jan-2018            Added ToolTip for RadButtons in rgBankAcc and
''                                              Removed unused global variable BankAccntName and added OnGridCreated function
''                                              Added the condition hfAllowInsert is false or not in rgBankAccounts_OnRowSelected function
''
'' Anuranjana,           07-Feb-2018            Revisit- Added a if condition in rtbBankAcc_OnBlur.Cleared the Balance while BankAccountCode is empty - rtbBankAcc_OnBlur.
'' Nithya.R,                                    Added HorizontalAlign and VerticalAlign Property in rgBankAccounts in rwBankAccc                                              
'' Jone Selas N                                 Removed all the global variables, changed alert message in GetBankAccountsListFailure and removed hfShowWindow.
''================================================================================================  

Imports Telerik.Web.UI

Partial Class Tools_ucBankAccounts
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        edsBankAccounts.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        rgBankAccounts.DataSource = String.Empty
    End Sub

    Protected Sub rgBankAcc_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBankAcc.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfBnkAccID.Value = "0"
            hfBalance.Value = ""
            TryCast(rgBankAcc.MasterTableView.GetInsertItem.FindControl("rntbBalance"), RadNumericTextBox).Text = ""
        End If

        If e.CommandName = "Cancel" Then
            rgBankAcc.Rebind()
        End If
    End Sub

    Protected Sub rgBankAcc_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBankAcc.ItemDataBound
        rgBankAcc.MasterTableView.EditFormSettings.EditColumn.Visible = False

        If TypeOf e.Item Is GridEditFormItem Then
            Dim item As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim tdAddRecord As HtmlTableCell = TryCast(item.FindControl("tdAddRecord"), HtmlTableCell)
            Dim tdBankAcc As HtmlTableCell = TryCast(item.FindControl("tdBankAcc"), HtmlTableCell)
            Dim tdBankAccount As HtmlTableCell = TryCast(item.FindControl("tdBankAccount"), HtmlTableCell)
            Dim tdSaveDelete As HtmlTableCell = TryCast(item.FindControl("tdSaveDelete"), HtmlTableCell)
            Dim rntbBalance As RadNumericTextBox = TryCast(item.FindControl("rntbBalance"), RadNumericTextBox)
            Dim rtbBankAcc As RadTextBox = TryCast(item.FindControl("rtbBankAcc"), RadTextBox)
            Dim rtbDescription As RadTextBox = TryCast(item.FindControl("rtbDescription"), RadTextBox)

            If tdAddRecord IsNot Nothing Then
                If hfAllowInsert.Value = "False" Then
                    tdAddRecord.Style.Add("display", "none")
                    tdBankAcc.Style.Add("display", "none")
                    tdBankAccount.Style.Add("display", "none")
                    tdSaveDelete.Style.Add("display", "none")
                    rtbDescription.ReadOnly = True
                Else
                    tdAddRecord.Style.Add("display", "")
                    tdBankAcc.Style.Add("display", "")
                    tdBankAccount.Style.Add("display", "")
                    tdSaveDelete.Style.Add("display", "")
                    rtbDescription.ReadOnly = False
                End If
                rntbBalance.Text = hfBalance.Value
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsBankAccounts_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_BankAccntCode = TryCast(e.Entity, AdminModel2.BANK_ACCOUNTS)
        If l_BankAccntCode IsNot Nothing Then
            If l_BankAccntCode.BNK_ACC_CODE IsNot Nothing Then
                l_BankAccntCode.BNK_ACC_CODE = l_BankAccntCode.BNK_ACC_CODE.Trim
            End If
        End If
    End Sub

    Protected Sub rgBankAcc_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBankAcc.ItemInserted
        ''Added by Nithya on 09-Nov-17
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBankAcc_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBankAcc.ItemDeleted
        ''Added by Nithya on 09-Nov-17
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBankAcc_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBankAcc.PreRender

        ''Added by Nithya on 09-Nov-17
        If hfBnkAccID.Value <> "0" Then
            rgBankAcc.MasterTableView.IsItemInserted = False
            If rgBankAcc.MasterTableView.Items.Count > 0 Then
                rgBankAcc.Items(0).Edit = True
                rgBankAcc.Rebind()
            Else
                rgBankAcc.Rebind()
            End If
        End If
        If rgBankAcc.MasterTableView.Items.Count > 0 Then
            If rgBankAcc.MasterTableView.DataKeyValues(0)("BNK_ACC_ID").ToString <> "" Then
                For Each item As GridDataItem In rgBankAcc.MasterTableView.Items
                    rgBankAcc.EditIndexes.Add(item.ItemIndex)
                    rgBankAcc.MasterTableView.Items.Item(item.ItemIndex).Edit = True
                    rgBankAcc.Rebind()
                    If rgBankAcc.EditItems.Count <> 0 Then
                        rgBankAcc.EditItems(0).Visible = False
                    End If
                    Exit For
                Next
            End If
        Else
            rgBankAcc.MasterTableView.InsertItem()
            If (Session("BankAccCode") <> Nothing) Then
                hfBnkAccCode.Value = Session("BankAccCode")
                Session("BankAccCode") = ""
            End If
        End If
    End Sub

    ''Added by Nithya on 09-Nov-17
    Protected Sub edsBankAccounts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBankAccounts.Inserted
        If e.Exception Is Nothing Then
            Dim BnkAccId As String = DirectCast(e.Entity, AdminModel2.BANK_ACCOUNTS).BNK_ACC_ID
            hfBnkAccID.Value = BnkAccId
        End If
    End Sub

End Class
