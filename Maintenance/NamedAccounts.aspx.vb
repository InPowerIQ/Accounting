'===========================================================================================
'' Purpose : To add Named Accounts 
''==========================================================================================
'' User Contros Used:
''
''      UserControl Name                          Created By
''==========================================================================================
''      ucAccounts.ascx                             Balkis
''
''==========================================================================================
'' Modification History:
''
'' Who             When          What
'' --------        -------       -----------------------------------------------------------
'' Santhi          18-Dec-14      Initial   
''
'' Santhi          24-Sep-15      Did Dropdown changes for tab selection
''
'' Balkis          06-Oct-15      Disintegrate Model. 
''
'' Anuranjana      17-NOV-17      Revisit
''
'' Madan           09-Jun-2020    Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''==========================================================================================
'' Grid Used:
''
'' 1.  rgNmdAccounts  - EntityDataSource - edsNamedAccounts,edsAccountNames,edsBankAccounts
''==========================================================================================

Imports Telerik.Web.UI

Partial Class Maintenance_NamedAccounts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim NamedAccID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsNamedAccounts.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsAccountNames.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsBankAccounts.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
    End Sub

    Protected Sub rgNmdAccounts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNmdAccounts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgNmdAccounts.EditIndexes.Count > 0 Or rgNmdAccounts.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("NmdAccountsEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("NmdAccountsDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Named Account : " + DataBinder.Eval(e.Item.DataItem, "ACC_NAME_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Named Account"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgNmdAccounts.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ACC_NAME_CODE").FindControl("rcbAccNameCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgNmdAccounts.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ACC_NAME_CODE").FindControl("rcbAccNameCode"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If
    End Sub

    Protected Sub rgNmdAccounts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNmdAccounts.ItemCommand

        If e.CommandName = "PerformInsert" Then
            edsNamedAccounts.InsertParameters("ACC_ID").DefaultValue = hfAccID.Value
        ElseIf e.CommandName = "Update" Then
            edsNamedAccounts.UpdateParameters("ACC_ID").DefaultValue = hfAccID.Value
        ElseIf e.CommandName = "Edit" Then
            hfAccID.Value = rgNmdAccounts.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("ACC_ID").ToString
            NamedAccID = rgNmdAccounts.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("NA_ID").ToString
        End If

        ''Added by A.Anu
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                hfAccID.Value = rgNmdAccounts.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("ACC_ID").ToString
                NamedAccID = rgNmdAccounts.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("NA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfAccID.Value = ""
            NamedAccID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgNmdAccounts.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgNmdAccounts.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgNmdAccounts.AllowFilteringByColumn = False
            ClearFilterExpression(rgNmdAccounts)
            rgNmdAccounts.MasterTableView.ClearSelectedItems()
        End If
        If e.CommandName = "ShowFilter" Then
            rgNmdAccounts.AllowFilteringByColumn = True
            ClearFilterExpression(rgNmdAccounts)
            rgNmdAccounts.Rebind()
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNmdAccounts.AllowFilteringByColumn = False
            rgNmdAccounts.Rebind()
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgNmdAccounts)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each NmdCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf NmdCol Is GridTemplateColumn Then
                Dim NmdClmn As GridTemplateColumn = TryCast(NmdCol, GridTemplateColumn)
                NmdClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgNmdAccounts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNmdAccounts.PreRender

        If hfAccID.Value <> "" Then
            rgNmdAccounts.Rebind()
            If rgNmdAccounts.MasterTableView.FindItemByKeyValue("NA_ID", Convert.ToInt32(NamedAccID)) IsNot Nothing Then
                rgNmdAccounts.MasterTableView.FindItemByKeyValue("NA_ID", Convert.ToInt32(NamedAccID)).Selected = True
            Else
                rgNmdAccounts.Rebind()
            End If
        End If

        If rgNmdAccounts.MasterTableView.Items.Count <> 0 And rgNmdAccounts.SelectedIndexes.Count = 0 And rgNmdAccounts.EditIndexes.Count = 0 And Not rgNmdAccounts.MasterTableView.IsItemInserted Then
            rgNmdAccounts.SelectedIndexes.Add(0)
            rgNmdAccounts.MasterTableView.Items(0).Selected = True
        End If

        If rgNmdAccounts.AllowFilteringByColumn Then
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNmdAccounts.AllowFilteringByColumn Then
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNmdAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsNamedAccounts_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_NmdAcc = TryCast(e.Entity, AdminModel2.NAMED_ACCOUNTS)
        If l_NmdAcc IsNot Nothing Then
            If l_NmdAcc.ACC_NAME_CODE IsNot Nothing Then
                l_NmdAcc.ACC_NAME_CODE = l_NmdAcc.ACC_NAME_CODE.Trim
                l_NmdAcc.ACC_ID = hfAccID.Value
            End If
        End If
    End Sub

    Protected Sub rgNmdAccounts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNmdAccounts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNmdAccounts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNmdAccounts.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNmdAccounts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNmdAccounts.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsNamedAccounts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNamedAccounts.Inserted
        If e.Exception Is Nothing Then
            NamedAccID = DirectCast(e.Entity, AdminModel2.NAMED_ACCOUNTS).NA_ID
        End If
    End Sub

    Protected Sub edsNamedAccounts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNamedAccounts.Updated
        If e.Exception Is Nothing Then
            NamedAccID = DirectCast(e.Entity, AdminModel2.NAMED_ACCOUNTS).NA_ID
        End If
    End Sub

    Protected Sub edsNamedAccounts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsNamedAccounts.Inserting
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AccNameInsert = TryCast(e.Entity, AdminModel2.NAMED_ACCOUNTS)
        If l_AccNameInsert.ACC_NAME_CODE IsNot Nothing And l_AccNameInsert.OTHER_CRITERIA IsNot Nothing Then
            Try
                con.Open()
                Dim AccNameInsertedCount As String = "SELECT  " & _
                                                                      " COUNT(*) " & _
                                                               " FROM " & _
                                                                      " named_accounts " & _
                                                              " WHERE " & _
                                                                      " ACC_NAME_CODE = '" & l_AccNameInsert.ACC_NAME_CODE.Trim.ToUpper & "' " & _
                                                                      " AND OTHER_CRITERIA ='" & l_AccNameInsert.OTHER_CRITERIA.Trim.ToUpper & "'"
                cmd = New OracleCommand(AccNameInsertedCount, con)
                If cmd.ExecuteScalar().ToString <> 0 Then
                    RadAjaxManager.GetCurrent(Me).Alert("Row Exists already with same Other Criteria, Account Name Code")
                    e.Cancel = True
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsNamedAccounts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsNamedAccounts.Updating
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AccNameUpdate = TryCast(e.Entity, AdminModel2.NAMED_ACCOUNTS)
        Dim NA_ID As String = ""
        If l_AccNameUpdate.ACC_NAME_CODE IsNot Nothing And l_AccNameUpdate.OTHER_CRITERIA IsNot Nothing Then
            l_AccNameUpdate.ACC_NAME_CODE = l_AccNameUpdate.ACC_NAME_CODE.Trim.ToUpper
            l_AccNameUpdate.OTHER_CRITERIA = l_AccNameUpdate.OTHER_CRITERIA.Trim.ToUpper
            NA_ID = l_AccNameUpdate.NA_ID
            Try
                con.Open()
                Dim AccNameInsertedCount As String = "SELECT  " & _
                                                                      " COUNT(*) " & _
                                                               " FROM " & _
                                                                      " named_accounts " & _
                                                              " WHERE " & _
                                                                      " ACC_NAME_CODE = '" & l_AccNameUpdate.ACC_NAME_CODE.Trim.ToUpper & "' " & _
                                                                      " AND OTHER_CRITERIA ='" & l_AccNameUpdate.OTHER_CRITERIA.Trim.ToUpper & "'" & _
                                                                      " AND NA_ID <> " & l_AccNameUpdate.NA_ID

                cmd = New OracleCommand(AccNameInsertedCount, con)
                If cmd.ExecuteScalar().ToString <> 0 Then
                    RadAjaxManager.GetCurrent(Me).Alert("Row Exists already with same Other Criteria, Account Name Code")
                    e.Cancel = True
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgNmdAccounts.MasterTableView.GetColumn("ACC_NAME_CODE").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("ACC_NAME_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("OTHER_CRITERIA").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("OTHER_CRITERIA").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACC_NUM").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACC_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.NAME").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACCNT_TYPES.CATEGORY").CurrentFilterValue = "" Then
            rgNmdAccounts.MasterTableView.GetColumn("ACCOUNT.ACCNT_TYPES.CATEGORY").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsNamedAccounts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsNamedAccounts.Selecting
        If rgNmdAccounts.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgNmdAccounts, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class




