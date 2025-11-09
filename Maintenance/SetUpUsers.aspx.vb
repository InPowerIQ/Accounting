'=====================================================================================
'' Purpose : To Import from ECS
''
''
'' Modification History :
''
''   Who                    When                 What  
'' -------------------------------------------------------------------------------------------
''  Karthik              24-Nov-2014            Initial
''
''  Karthik             24-Aug-2015           Removed MyconnStr from connection string.
''
''  Santhi              24-Sep-2015           Did Dropdown changes for tab selection.
''
''  Anuranjana          24-Jan-2018           Revisit
''
''  Jone Selas N        23-Mar-2020           Change the datatype of oracleparameter from 'varchar' into 'char' - To fix the issue - Cut off varchar output oracle parameter in odac 12.2
''
''  Poorna K            02-Apr-2020           Changed default password on creating password for new user or reset password for existing user. 
''
''  Madan               09-Jun-2020           Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=============================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data

Partial Class Maintenance_SetUpUsers
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim itemIndex As String = ""
    Dim user_name As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim l_oracleConnStr As New ConnString
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsUsrRole.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsInsertRole.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsOrgUsers.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            itemIndex = 0
        End If
        rgUsrRoles.DataSourceID = sdsUsrRole.ID
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgOrganizationUsers.MasterTableView.GetColumn("USERNAME").CurrentFilterValue = "" Then
            rgOrganizationUsers.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgUsrRoles.MasterTableView.GetColumn("GRANTED_ROLE").CurrentFilterValue = "" Then
            rgUsrRoles.MasterTableView.GetColumn("GRANTED_ROLE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    '---------- rgOrganizationUsers -----Start----------
    Protected Sub rgOrganizationUsers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOrganizationUsers.PreRender
        If user_name <> "" Then
            rgOrganizationUsers.MasterTableView.FindItemByKeyValue("USERNAME", user_name.ToUpper).Selected = True
            user_name = ""
        Else
            If itemIndex <> "" And itemIndex <> "-1" Then
                rgOrganizationUsers.SelectedIndexes.Add(itemIndex)
            End If
        End If
        'For Sorting purpose
        If user_name = "" Then
            If rgOrganizationUsers.MasterTableView.Items.Count <> 0 And rgOrganizationUsers.SelectedIndexes.Count = 0 And Not rgOrganizationUsers.MasterTableView.IsItemInserted Then
                rgOrganizationUsers.SelectedIndexes.Add(0)
                rgOrganizationUsers.MasterTableView.Items(0).Selected = True
                rgOrganizationUsers.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgUsrRoles.Rebind()
            End If
        End If
        If rgOrganizationUsers.AllowFilteringByColumn Then
            TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgOrganizationUsers.AllowFilteringByColumn Then
            TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgOrganizationUsers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOrganizationUsers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgOrganizationUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while inserting
            If rgOrganizationUsers.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("imgAddOrgUser"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lbAddOrgUser"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Organization User"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOrganizationUsers.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("rtbUserName"), RadTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgOrganizationUsers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOrganizationUsers.ItemCommand
        Dim userName, org_id As String
        If e.CommandName = "InitInsert" Then
            rgOrganizationUsers.MasterTableView.GetColumn("EditCommandColumn").Display = True
            rgOrganizationUsers.ClientSettings.Selecting.AllowRowSelect = False
            rgOrganizationUsers.ClientSettings.EnablePostBackOnRowClick = False
            rgOrganizationUsers.AllowFilteringByColumn = False
            ClearFilterExpression(rgOrganizationUsers)
            rgOrganizationUsers.MasterTableView.ClearSelectedItems()
        Else
            rgOrganizationUsers.MasterTableView.GetColumn("EditCommandColumn").Display = False
            rgOrganizationUsers.ClientSettings.Selecting.AllowRowSelect = True
            rgOrganizationUsers.ClientSettings.EnablePostBackOnRowClick = True
        End If
       
        If e.CommandName = "PerformInsert" Then
            userName = TryCast(e.Item.FindControl("rtbUserName"), RadTextBox).Text
            org_id = Session("OrgID")
            OrgUser_Insert_Update_Delete(userName, org_id, "PerformInsert")
            itemIndex = 0
        End If
        If e.CommandName = "Delete" Then
            userName = TryCast(e.Item.FindControl("lblUserName"), Label).Text
            org_id = Session("OrgID")
            OrgUser_Insert_Update_Delete(userName, org_id, "Delete")
            itemIndex = 0
        End If
        If e.CommandName = "Cancel" Then
            itemIndex = e.Item.ItemIndex
            If itemIndex = "-1" Then
                itemIndex = 0
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "ShowFilter" Then
            itemIndex = 0
        End If
        ''Added by A.Anu
        If e.CommandName = "ShowFilter" Then
            rgOrganizationUsers.AllowFilteringByColumn = True
            ClearFilterExpression(rgOrganizationUsers)
            rgOrganizationUsers.Rebind()
        ElseIf e.CommandName = "HideFilter" Then
            rgOrganizationUsers.AllowFilteringByColumn = False
            rgOrganizationUsers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOrganizationUsers)
        End If
    End Sub

    Protected Sub OrgUser_Insert_Update_Delete(ByVal userName As String, ByVal org_id As String, ByVal mode As String)
        Dim ErrMsg As OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("acc_pkg.manage_org_users", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_USERNAME", OracleDbType.Varchar2, 30).Value = userName
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64, 10).Value = org_id
            If mode = "PerformInsert" Then
                cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2).Value = "INSERT"
            Else
                cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2).Value = "DELETE"
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString()
            If ErrMsg.Value = "DUP_EXISTS" Then
                RadAjaxManager.GetCurrent(Me).Alert("User Name already exists.")
            ElseIf ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                If mode = "PerformInsert" Then
                    user_name = userName
                End If
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    '---------- rgOrganizationUsers -----End----------
    '---------- rgUsrRoles -----Start----------
    Protected Sub rgUsrRoles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUsrRoles.PreRender
        If rgUsrRoles.AllowFilteringByColumn Then
            TryCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgUsrRoles.AllowFilteringByColumn Then
            TryCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgUsrRoles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUsrRoles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgUsrRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while Inserting
            If rgUsrRoles.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("imgAddUserRole"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddUserRole"), LinkButton)
                lnkinsBtn.Text = "Add User Role"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUsrRoles.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("rcbRoleEdit"), RadComboBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgUsrRoles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUsrRoles.ItemCommand

        If e.CommandName = "InitInsert" Then
            rgUsrRoles.MasterTableView.GetColumn("EditCommandColumn").Display = True
            rgUsrRoles.ClientSettings.Selecting.AllowRowSelect = False
            rgUsrRoles.AllowFilteringByColumn = False
            ClearFilterExpression(rgUsrRoles)
            rgUsrRoles.MasterTableView.ClearSelectedItems()
        Else
            rgUsrRoles.MasterTableView.GetColumn("EditCommandColumn").Display = False
            rgUsrRoles.ClientSettings.Selecting.AllowRowSelect = True
        End If
       
        If e.CommandName = "PerformInsert" Or e.CommandName = "Delete" Then
            Try
                e.Canceled = False
                Dim selUserName As String = TryCast(DirectCast(rgOrganizationUsers.SelectedItems(0), GridDataItem).Cells(3).Controls(1), Label).Text
                Dim query As String = "SELECT username FROM all_users WHERE username ='" & selUserName & "'"
                con.Open()
                If e.CommandName = "PerformInsert" Then
                    cmd = New OracleCommand(String.Format("GRANT {0} TO {1} ", TryCast(e.Item.FindControl("rcbRoleEdit"), RadComboBox).SelectedItem.Text, selUserName), con)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    con.Close()

                ElseIf e.CommandName = "Delete" Then
                    cmd = New OracleCommand(String.Format("REVOKE {0} FROM {1} ", TryCast(e.Item.FindControl("lblRole"), Label).Text, selUserName), con)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    con.Close()
                End If
            Catch ex As Exception
                If ex.ToString.Contains("ORA-01917") = True Then
                    ramSetUpUsers.Alert("Role Assignment failed. Please Create User First.")
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        ''Added by A.Anu
        If e.CommandName = "ShowFilter" Then
            rgUsrRoles.AllowFilteringByColumn = True
            ClearFilterExpression(rgUsrRoles)
            rgUsrRoles.Rebind()
        ElseIf e.CommandName = "HideFilter" Then
            rgUsrRoles.AllowFilteringByColumn = False
            ClearFilterExpression(rgUsrRoles)
            rgUsrRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUsrRoles)
        End If
    End Sub

    '---------- rgUsrRoles -----End----------
    Protected Sub rbCreateUser_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateUser.Click
        Try
            con.Open()
            Dim userName As String = ""
            Dim selUserName As String = TryCast(DirectCast(rgOrganizationUsers.SelectedItems(0), GridDataItem).Cells(3).Controls(1), Label).Text.Trim
            Dim query As String = "SELECT username FROM all_users WHERE username='" & selUserName & "'"
            cmd = New OracleCommand(query, con)
            userName = cmd.ExecuteScalar
            If userName = "" Then
                cmd = New OracleCommand("CREATE USER " & selUserName &
                                      " IDENTIFIED BY ChangeMe#123# " &
                                      " DEFAULT TABLESPACE USERS ", con)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                cmd = New OracleCommand("GRANT CONNECT TO " & selUserName & " ", con)
                cmd.ExecuteNonQuery()
                ramSetUpUsers.Alert("User" & userName & " created successfully and password is ChangeMe#123#")
            Else
                ramSetUpUsers.Alert("User " & userName & " already exists")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbReSetPwd_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbReSetPwd.Click
        Try
            con.Open()
            Dim userName As String = ""
            Dim selUserName As String = TryCast(DirectCast(rgOrganizationUsers.SelectedItems(0), GridDataItem).Cells(3).Controls(1), Label).Text
            Dim query As String = "SELECT username FROM all_users WHERE username = '" & selUserName & "'"
            cmd = New OracleCommand(query, con)
            userName = cmd.ExecuteScalar
            If userName <> "" Then
                query = "ALTER USER " & selUserName & " IDENTIFIED BY ChangeMe#123#"
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
                ramSetUpUsers.Alert("User " & userName & " password is reset to ChangeMe#123#")
            Else
                ramSetUpUsers.Alert("User " & selUserName & " does not exist.")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbdropUser_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbdropUser.Click
        Dim selUserName As String = TryCast(DirectCast(rgOrganizationUsers.SelectedItems(0), GridDataItem).Cells(3).Controls(1), Label).Text
        Try
            con.Open()
            Dim userName As String = ""
            Dim sQuery As String = "SELECT username FROM all_users WHERE username = '" & selUserName & "'"
            cmd = New OracleCommand(sQuery, con)
            userName = cmd.ExecuteScalar
            If userName = "" Then
                ramSetUpUsers.Alert("User " & selUserName & " does not exist.")
            Else
                cmd = New OracleCommand("DROP USER " & selUserName, con)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
                ramSetUpUsers.Alert("User " & userName & " dropped successfully")
            End If
        Catch ex As Exception
            If ex.ToString.Contains("ORA-01940") = True Then
                ramSetUpUsers.Alert("User " & selUserName & " is now connected. Cannot be dropped.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SetUpUserCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SetUpUserCol Is GridColumn Then
                Dim SetUpUserClmn As GridColumn = TryCast(SetUpUserCol, GridColumn)
                SetUpUserClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

