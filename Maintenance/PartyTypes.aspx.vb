'==========================================================================
'' Purpose: To add and retreive adjustments in General Ledger.

'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       05-Nov-14                     Initial
''
'' Balkis                       06-Oct-15                     Disintegrate Model. 
''
''Anuranjana                    30-Oct-17                     Re-Visit
''
''Madan                         09-Jun-2020                   Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=========================================================================

Imports Telerik.Web.UI
Imports System.Data
Partial Class Maintenance_PartyTypes
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim PartyTypId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPartyTypes.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance2")
    End Sub

    Protected Sub rgPartyTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPartyTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button while editing
            If rgPartyTypes.EditIndexes.Count > 0 Or rgPartyTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditPartyType").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeletePartyType").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Party Type Code : " + DataBinder.Eval(e.Item.DataItem, "PTY_TYP_CODE").ToString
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
                lnkinsBtn.Text = "Add Party Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPartyTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPartyTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub
    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsPartyTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PartyTypes = TryCast(e.Entity, AdminModel2.PARTY_TYPES)
        If l_PartyTypes IsNot Nothing Then
            l_PartyTypes.PTY_TYP_CODE = l_PartyTypes.PTY_TYP_CODE.Trim
        End If
    End Sub
    '' To check referential integrity while deleting a record
    Protected Sub rgPartyTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPartyTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    ''Unique Constraint validation while inserting in Party Types   
    Protected Sub rgPartyTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPartyTypes.ItemInserted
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
    ''Unique Constraint validation while Updating in Party Types
    Protected Sub rgPartyTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPartyTypes.ItemUpdated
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

    Protected Sub lblErrormsg_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim code As String = ""
        Dim lblErrorMsg As Label = TryCast(sender, Label)
        If code <> "" Then
            lblErrorMsg.Text = code.ToUpper + " - Party Type already exists"
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgPartyTypes.MasterTableView.GetColumn("PTY_TYP_CODE").CurrentFilterValue = "" Then
            rgPartyTypes.MasterTableView.GetColumn("PTY_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgPartyTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPartyTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    ''Added by A.Anu
    Protected Sub rgPartyTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPartyTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PartyTypId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PartyTypId = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPartyTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPartyTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPartyTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgPartyTypes)
            rgPartyTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPartyTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPartyTypes)
            rgPartyTypes.Rebind()
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf e.CommandName = "HideFilter" Then
            rgPartyTypes.AllowFilteringByColumn = False
            rgPartyTypes.Rebind()
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPartyTypes)
        End If

    End Sub
    Protected Sub rgPartyTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPartyTypes.PreRender
        If PartyTypId = "" Then
            If rgPartyTypes.MasterTableView.Items.Count <> 0 And rgPartyTypes.SelectedIndexes.Count = 0 And rgPartyTypes.EditIndexes.Count = 0 And Not rgPartyTypes.MasterTableView.IsItemInserted Then
                rgPartyTypes.SelectedIndexes.Add(0)
                rgPartyTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPartyTypes.MasterTableView.FindItemByKeyValue("PTY_TYP_ID", Convert.ToInt32(PartyTypId)) IsNot Nothing Then
                rgPartyTypes.MasterTableView.FindItemByKeyValue("PTY_TYP_ID", Convert.ToInt32(PartyTypId)).Selected = True
            End If
        End If

        If rgPartyTypes.AllowFilteringByColumn Then
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgPartyTypes.AllowFilteringByColumn Then
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsPartyTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPartyTypes.Selecting
        If rgPartyTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgPartyTypes, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsPartyTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyTypes.Inserted
        If e.Exception Is Nothing Then
            PartyTypId = DirectCast(e.Entity, AdminModel2.PARTY_TYPES).PTY_TYP_ID
        End If
    End Sub
    Protected Sub edsPartyTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyTypes.Updated
        If e.Exception Is Nothing Then
            PartyTypId = DirectCast(e.Entity, AdminModel2.PARTY_TYPES).PTY_TYP_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
