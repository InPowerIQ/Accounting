'========================================================================
''Purpose : To add Attachment Types 

''Who             When          What
''--------        -------       ----------------------
'' Santhi         06-Nov-14      Initial   
''
'' Balkis         06-Oct-15      Disintegrate Model. 
''
'' Kamatchi       18-Jan-18      Revisit
''
'' Monica V K     13-Apr-20     Removed OracleClient dll for Oracle DataAccess Change
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data
Partial Class Maintenance_AttachmentTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_AttTypeInsertedCount As String = ""
    Dim l_AttTypeUpdatedCount As String = ""
    Dim AttachTypId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsAttachmentTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance1")
    End Sub

    Protected Sub rgAttachmentTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachmentTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAttachmentTypes.EditIndexes.Count > 0 Or rgAttachmentTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("AttTypeEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("AttTypeDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttachmentTypesClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Attachment Type : " + DataBinder.Eval(e.Item.DataItem, "ATT_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttachmentTypesClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Attachment Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAttachmentTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbAttachCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAttachmentTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbAttachCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachmentTypes.ItemCommand
        Dim cbVwAlData As CheckBox = DirectCast(e.Item.FindControl("cbShwHierarchy"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsAttachmentTypes.InsertParameters("SHOW_IN_HIERARCHY").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAttachmentTypes.UpdateParameters("SHOW_IN_HIERARCHY").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AttachTypId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATT_TYP_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AttachTypId = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgAttachmentTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAttachmentTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAttachmentTypes.AllowFilteringByColumn = False
            AttachmentTypesClearFilter(rgAttachmentTypes)
            rgAttachmentTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = True
            AttachmentTypesClearFilter(rgAttachmentTypes)
            rgAttachmentTypes.Rebind()
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = False
            rgAttachmentTypes.Rebind()
            AttachmentTypesClearFilter(rgAttachmentTypes)
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesClearFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesClearFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            AttachmentTypesClearFilter(rgAttachmentTypes)
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAttachmentTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAttachmentTypes.Inserted
        If e.Exception Is Nothing Then
            AttachTypId = DirectCast(e.Entity, MainModel1.ATTACHMENT_TYPES).ATT_TYP_ID
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAttachmentTypes.Inserting
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AttTypes = TryCast(e.Entity, MainModel1.ATTACHMENT_TYPES)
        If l_AttTypes IsNot Nothing Then
            Try
                con.Open()
                Dim AttTypeInsertedCount As String = "SELECT  " & _
                                                                          " COUNT(*) " & _
                                                          " FROM " & _
                                                                          " attachment_types " & _
                                                          " WHERE " & _
                                                                          " ATT_TYP_CODE = '" & l_AttTypes.ATT_TYP_CODE.Trim & "' "
                cmd = New OracleCommand(AttTypeInsertedCount, con)
                l_AttTypeInsertedCount = cmd.ExecuteScalar()
                If l_AttTypeInsertedCount <> 0 Then
                    RadAjaxManager.GetCurrent(Me).Alert("Attachment Type already exists.")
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

    Protected Sub edsAttachmentTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAttachmentTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgAttachmentTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAttachmentTypes, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAttachmentTypes.Updating
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_AttTypeUpdate = TryCast(e.Entity, MainModel1.ATTACHMENT_TYPES)
        AttachTypId = l_AttTypeUpdate.ATT_TYP_ID
        If l_AttTypeUpdate IsNot Nothing Then

            Try
                con.Open()
                Dim AttTypeUpdatedCount As String = "SELECT  " & _
                                                                                 " COUNT(*) " & _
                                                                 " FROM " & _
                                                                                 " attachment_types " & _
                                                                 " WHERE " & _
                                                                                 " ATT_TYP_CODE = '" & l_AttTypeUpdate.ATT_TYP_CODE.Trim & "' " & _
                                                                                  " AND ATT_TYP_ID <> " & l_AttTypeUpdate.ATT_TYP_ID

                cmd = New OracleCommand(AttTypeUpdatedCount, con)
                l_AttTypeUpdatedCount = cmd.ExecuteScalar()
                If l_AttTypeUpdatedCount <> 0 Then
                    RadAjaxManager.GetCurrent(Me).Alert("Attachment Type already exists. ")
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

    Protected Sub rgAttachmentTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAttachmentTypes.ItemInserted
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

    Protected Sub rgAttachmentTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAttachmentTypes.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAttachmentTypes.MasterTableView.GetColumn("ATT_TYP_CODE").CurrentFilterValue = "" Then
            rgAttachmentTypes.MasterTableView.GetColumn("ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAttachmentTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAttachmentTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAttachmentTypes.MasterTableView.GetColumn("SHOW_IN_HIERARCHY").CurrentFilterValue = "" Then
            rgAttachmentTypes.MasterTableView.GetColumn("SHOW_IN_HIERARCHY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgAttachmentTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgAttachmentTypes.PreRender
        If AttachTypId = "" Then
            If rgAttachmentTypes.MasterTableView.Items.Count > 0 And rgAttachmentTypes.SelectedIndexes.Count = 0 And rgAttachmentTypes.EditIndexes.Count = 0 And Not rgAttachmentTypes.MasterTableView.IsItemInserted Then
                rgAttachmentTypes.MasterTableView.Items(0).Selected = True
                rgAttachmentTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgAttachmentTypes.MasterTableView.FindItemByKeyValue("ATT_TYP_ID", Convert.ToInt32(AttachTypId)) IsNot Nothing Then
                rgAttachmentTypes.MasterTableView.FindItemByKeyValue("ATT_TYP_ID", Convert.ToInt32(AttachTypId)).Selected = True
            End If
        End If
        If rgAttachmentTypes.AllowFilteringByColumn Then
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAttachmentTypes.AllowFilteringByColumn Then
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachmentTypesClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub AttachmentTypesClearFilter(filtergrid As RadGrid)
        For Each AttachmentTypesCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AttachmentTypesCol Is GridColumn Then
                AttachmentTypesCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
