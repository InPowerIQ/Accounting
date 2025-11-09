''=======================================================================================================
'' Purpose: To manage Menus
''
'    Who          When              Purpose
''--------        -------           ------
'' Santhi         11-10-2014        Initial
'' 
'' Karthik        24-Aug-2015       Removed MyconnStr from connection string.
''
'' Santhi         24-Sep-2015       Did Dropdown changes for tab selection.
''
'' Balkis         06-Oct-2015       Disintegrate Model. 
''
'' Kamatchi,      05-Feb-2018       Revisit
'' Nithya R
'' 
'' Kiruthiga S    07-Nov-2018       Added two columns(Show Report Button?, Default To Trdx) for report conversion 
''
'' Madan          09-Jun-2020       Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=======================================================================================================

Imports Telerik.Web.UI
Imports System.Data

Partial Class ManageAccountingMenu
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim MNU_ID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsRoles.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsAccMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsParentMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsAccMenuAccess.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgManageMenu.MasterTableView.GetColumn("MENU_NAME").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("MENU_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("MENU_ACTION").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("MENU_ACTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("PARENT_ACC_MNU_ID").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("PARENT_ACC_MNU_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("SHOW_RPT_TYP_SEL_OPT_FLAG").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("SHOW_RPT_TYP_SEL_OPT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("DEFAULT_TO_TRDX").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("DEFAULT_TO_TRDX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("NEED_SEPERATOR_BEFORE_FLAG").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("NEED_SEPERATOR_BEFORE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgManageMenu.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgManageMenu.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRoleAccess.MasterTableView.GetColumn("GRANTED_ROLE").CurrentFilterValue = "" Then
            rgRoleAccess.MasterTableView.GetColumn("GRANTED_ROLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgManageMenu_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgManageMenu.PreRender

        If MNU_ID = "" Then
            If rgManageMenu.MasterTableView.Items.Count > 0 And rgManageMenu.SelectedIndexes.Count = 0 And rgManageMenu.EditIndexes.Count = 0 And Not rgManageMenu.MasterTableView.IsItemInserted Then
                rgManageMenu.SelectedIndexes.Add(0)
                rgManageMenu.MasterTableView.Items(0).Selected = True
                rgManageMenu.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgManageMenu.MasterTableView.FindItemByKeyValue("ACC_MNU_ID", Convert.ToInt32(MNU_ID)) IsNot Nothing Then
                rgManageMenu.MasterTableView.FindItemByKeyValue("ACC_MNU_ID", Convert.ToInt32(MNU_ID)).Selected = True
            End If
        End If

        If rgManageMenu.EditItems.Count <> 0 Then
            rgManageMenu.SelectedIndexes.Add(rgManageMenu.EditItems.Item(0).ItemIndex)
            rgManageMenu.MasterTableView.Items(rgManageMenu.EditItems.Item(0).ItemIndex).Selected = True
            rgRoleAccess.Rebind()
        End If

        If rgManageMenu.EditIndexes.Count = 1 Then
            rgManageMenu.ClientSettings.Selecting.AllowRowSelect = False
            rgManageMenu.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgManageMenu.AllowFilteringByColumn Then
            TryCast(rgManageMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgManageMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgManageMenu.AllowFilteringByColumn Then
            TryCast(rgManageMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgManageMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgManageMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsAccMenu_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccMenu.Selecting
        If rgManageMenu.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgManageMenu, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgManageMenu_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgManageMenu.ItemDataBound

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing 
            If rgManageMenu.EditIndexes.Count > 0 Or rgManageMenu.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("MenuDeleteColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("MenuEditCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("imgAddNewMenu"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).Text = "Edit Menu : " + DataBinder.Eval(e.Item.DataItem, "MENU_NAME").ToString
                ''Added by Nithya R on 11-Jun-2018 
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkMenuShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkMenuClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("imgAddNewMenu"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkMenuShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkMenuClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).Text = " Add Menu"
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAddNewMenu"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgManageMenu.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MENU_NAME").FindControl("rtbAccMenuName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgManageMenu.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MENU_NAME").FindControl("rtbAccMenuName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 9
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgManageMenu_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgManageMenu.ItemCommand
        Dim cbNeedSepFlag As CheckBox = DirectCast(e.Item.FindControl("ChkNeedSepFlag"), CheckBox)
        Dim cbShowRptTypSelOptFlag As CheckBox = DirectCast(e.Item.FindControl("ChkShowRptTypSelOptFlag"), CheckBox)
        Dim cbDefaultToTrdx As CheckBox = DirectCast(e.Item.FindControl("ChkDefaultToTrdx"), CheckBox)

        ''Added by Nithya.R on 12-Jun-2018
        If e.CommandName = "Filter" Then
            rgManageMenu.MasterTableView.ClearSelectedItems()
            rgRoleAccess.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                MNU_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACC_MNU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MNU_ID = ""
        End If

        If e.CommandName = "RowClick" Then
            rgRoleAccess.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgManageMenu.ClientSettings.Selecting.AllowRowSelect = False
            rgManageMenu.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgManageMenu.ClientSettings.Selecting.AllowRowSelect = True
            rgManageMenu.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If e.CommandName = "PerformInsert" Then
            edsAccMenu.InsertParameters("NEED_SEPERATOR_BEFORE_FLAG").DefaultValue = IIf(cbNeedSepFlag.Checked = True, "Y", "N")
            edsAccMenu.InsertParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(cbShowRptTypSelOptFlag.Checked = True, "Y", "N")
            edsAccMenu.InsertParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(cbDefaultToTrdx.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAccMenu.UpdateParameters("NEED_SEPERATOR_BEFORE_FLAG").DefaultValue = IIf(cbNeedSepFlag.Checked = True, "Y", "N")
            edsAccMenu.UpdateParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(cbShowRptTypSelOptFlag.Checked = True, "Y", "N")
            edsAccMenu.UpdateParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(cbDefaultToTrdx.Checked = True, "Y", "N")
        End If
        ''Added by Nithya R on 11-Jun-2018 
        If e.CommandName = "InitInsert" Then
            rgManageMenu.AllowFilteringByColumn = False
            ClearFilter(rgManageMenu)
            rgManageMenu.MasterTableView.ClearSelectedItems()
            rgManageMenu.Rebind()
            rgRoleAccess.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgManageMenu.AllowFilteringByColumn = True
            rgManageMenu.Rebind()
            ClearFilter(rgManageMenu)

        ElseIf e.CommandName = "RemoveFilter" Then
            rgManageMenu.AllowFilteringByColumn = False
            rgManageMenu.Rebind()
            ClearFilter(rgManageMenu)

        ElseIf e.CommandName = "ClearFilter" Then
            rgManageMenu.Rebind()
            ClearFilter(rgManageMenu)
        End If
    End Sub

    Protected Sub ClearFilter(filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridColumn Then
                Col.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsAccMenu_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAccMenu.Inserting
        Dim con As New OracleConnection
        Dim l_AccountingMenuInsertCount As String = ""
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AccountNew As AdminModel2.ACCOUNTING_MENUS = TryCast(e.Entity, AdminModel2.ACCOUNTING_MENUS)
        l_AccountNew.MENU_NAME = l_AccountNew.MENU_NAME.Trim.ToUpper
        If l_AccountNew IsNot Nothing Then
            Try
                con.Open()
                Dim AccountingQuery As String = "SELECT  " & _
                                                        " COUNT(*) " & _
                                               " FROM " & _
                                                          " ACCOUNTING_MENUS " & _
                                               " WHERE " & _
                                                          "MENU_NAME =  '" & l_AccountNew.MENU_NAME & "' "


                cmd = New OracleCommand(AccountingQuery, con)
                l_AccountingMenuInsertCount = cmd.ExecuteScalar()
                If l_AccountingMenuInsertCount <> "0" Then
                    RadAjaxManager.GetCurrent(Me).Alert(l_AccountNew.MENU_NAME + " - Menu Name already exists")
                    e.Cancel = True
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))

            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsAccMenu_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccMenu.Inserted
        If e.Exception Is Nothing Then
            MNU_ID = DirectCast(e.Entity, AdminModel2.ACCOUNTING_MENUS).ACC_MNU_ID
        End If
    End Sub

    Protected Sub rgManageMenu_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgManageMenu.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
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

    Protected Sub edsAccMenu_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAccMenu.Updating
        Dim con As New OracleConnection
        Dim l_AccountingMenuUpdateCount As String = ""
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AccountUpdate As AdminModel2.ACCOUNTING_MENUS = TryCast(e.Entity, AdminModel2.ACCOUNTING_MENUS)
        l_AccountUpdate.MENU_NAME = l_AccountUpdate.MENU_NAME.Trim.ToUpper
        If l_AccountUpdate IsNot Nothing Then

            Try
                con.Open()
                Dim AccountingMenuUpdateQuery As String = "SELECT  " & _
                                                                  " COUNT(*) " & _
                                                        " FROM " & _
                                                                  " ACCOUNTING_MENUS " & _
                                                        " WHERE " & _
                                                                " MENU_NAME =  '" & l_AccountUpdate.MENU_NAME.Trim.ToUpper & "' " & _
                                                                " AND ACC_MNU_ID <> " & l_AccountUpdate.ACC_MNU_ID & ""

                cmd = New OracleCommand(AccountingMenuUpdateQuery, con)
                l_AccountingMenuUpdateCount = cmd.ExecuteScalar()
                If l_AccountingMenuUpdateCount <> "0" Then
                    RadAjaxManager.GetCurrent(Me).Alert(l_AccountUpdate.MENU_NAME + " - Menu Name already exists")
                    e.Cancel = True
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub edsAccMenu_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccMenu.Updated
        If e.Exception Is Nothing Then
            MNU_ID = DirectCast(e.Entity, AdminModel2.ACCOUNTING_MENUS).ACC_MNU_ID
        End If
    End Sub

    Protected Sub rgManageMenu_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgManageMenu.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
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

    Protected Sub rgManageMenu_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgManageMenu.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRoleAccess_PreRender(sender As Object, e As System.EventArgs) Handles rgRoleAccess.PreRender
        If rgRoleAccess.MasterTableView.Items.Count <> 0 And Not rgManageMenu.MasterTableView.IsItemInserted Then
            rgRoleAccess.MasterTableView.Items(0).Selected = True
        End If
        If rgRoleAccess.AllowFilteringByColumn Then
            TryCast(rgRoleAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoleAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRoleAccess.AllowFilteringByColumn Then
            TryCast(rgRoleAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRoleAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoleAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsAccMenuAccess_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccMenuAccess.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.ACC_MNU_ID=" & If(rgManageMenu.SelectedValue Is Nothing, "0", rgManageMenu.SelectedValue)

        If rgRoleAccess.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRoleAccess, e.DataSource.Where).ToUpper
        End If
    End Sub

    ''Added by Nithya.R on 11-Jun-2018
    Protected Sub edsAccMenuAccess_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsAccMenuAccess.Selected
        edsAccMenuAccess.Where = ""
    End Sub

    Protected Sub rgRoleAccess_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRoleAccess.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("RoleEditCommandColumn").Controls(0), ImageButton)


            If rgRoleAccess.EditIndexes.Count > 0 Or rgRoleAccess.MasterTableView.IsItemInserted = True Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("RoleDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode Then
                imgEdit.Visible = True
            Else
                imgEdit.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("imgAddNewRole"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddNewRole"), LinkButton).Text = " Add Role"
                DirectCast(cmditem.FindControl("lnkAddNewRole"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAddNewRole"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRoleAccess.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbRole"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgRoleAccess_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRoleAccess.ItemCommand

        If e.CommandName = "InitInsert" Then
            rgRoleAccess.MasterTableView.GetColumn("RoleEditCommandColumn").Display = True
            rgRoleAccess.AllowFilteringByColumn = False
            ClearFilter(rgRoleAccess)
        End If

        If e.CommandName = "ShowFilter" Then
            rgRoleAccess.AllowFilteringByColumn = True
            rgRoleAccess.Rebind()
            ClearFilter(rgRoleAccess)

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRoleAccess.AllowFilteringByColumn = False
            rgRoleAccess.Rebind()
            ClearFilter(rgRoleAccess)

        ElseIf e.CommandName = "ClearFilter" Then
            rgRoleAccess.Rebind()
            ClearFilter(rgRoleAccess)
        End If
    End Sub

    Protected Sub edsAccMenuAccess_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAccMenuAccess.Inserting
        Dim con As New OracleConnection
        Dim l_AccountingRoleCount As String = ""
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AccountingRoleNew As AdminModel2.ACCOUNT_MENU_ACCESS = TryCast(e.Entity, AdminModel2.ACCOUNT_MENU_ACCESS)

        If l_AccountingRoleNew IsNot Nothing Then
            l_AccountingRoleNew.GRANTED_ROLE = l_AccountingRoleNew.GRANTED_ROLE
            l_AccountingRoleNew.ACC_MNU_ID = l_AccountingRoleNew.ACC_MNU_ID

            Try
                con.Open()

                Dim AccountingRoleQuery As String = "SELECT  " & _
                                                           " COUNT(*) " & _
                                                   " FROM " & _
                                                            " ACCOUNT_MENU_ACCESS " & _
                                                  " WHERE " & _
                                                            " GRANTED_ROLE =  '" & l_AccountingRoleNew.GRANTED_ROLE & "'  " & _
                                                            "AND ACC_MNU_ID = " & l_AccountingRoleNew.ACC_MNU_ID & ""


                cmd = New OracleCommand(AccountingRoleQuery, con)
                l_AccountingRoleCount = cmd.ExecuteScalar()
                If l_AccountingRoleCount <> "0" Then
                    RadAjaxManager.GetCurrent(Me).Alert(l_AccountingRoleNew.GRANTED_ROLE + " - Role already exists")
                    e.Cancel = True
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgRoleAccess_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRoleAccess.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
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

    Protected Sub rgRoleAccess_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRoleAccess.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class