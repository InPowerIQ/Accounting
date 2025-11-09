'==========================================================================
'' Purpose: To get the Error List

'' Who                             When                         What
''-----                         ---------                    ----------
''Santhi                       16-Feb-2015                    Initial
''
''Karthik                      06-Oct-2015                    Splitted model file.
''
''Kamatchi                     03-Jan-2018                    Revisit
''
''Ramsekar K                   17-Apr-2020                    Remove 'System.Data.Oracleclient'.
''=========================================================================

Imports Telerik.Web.UI
Imports System.Data

Partial Class ECS_Import_MaintainErrorMessages
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim ErrCode As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsMainErrMsg.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayReceiv")
    End Sub

    Protected Sub rgMainErrMsg_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMainErrMsg.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ErrCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ERROR_CODE").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ErrCode = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMainErrMsg.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgMainErrMsg.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgMainErrMsg.AllowFilteringByColumn = False
            MainErrMsgClearFilter(rgMainErrMsg)
            rgMainErrMsg.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgMainErrMsg.AllowFilteringByColumn = True
            MainErrMsgClearFilter(rgMainErrMsg)
            rgMainErrMsg.Rebind()
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMainErrMsg.AllowFilteringByColumn = False
            rgMainErrMsg.Rebind()
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgClearFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgClearFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            MainErrMsgClearFilter(rgMainErrMsg)
        End If
    End Sub

    Protected Sub rgMainErrMsg_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMainErrMsg.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button while editing
            If rgMainErrMsg.EditIndexes.Count > 0 Or rgMainErrMsg.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("MainErrMsgEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("InterfaceErrorDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewMainErrMsg"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddNewMainErrMsg"), LinkButton)
                lnkinsBtn.Text = "Edit Error Message : " + DataBinder.Eval(e.Item.DataItem, "ERROR_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMainErrMsgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddNewMainErrMsg"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddNewMainErrMsg"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMainErrMsgClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Error Message"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMainErrMsg.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ERROR_CODE").FindControl("rtbErrCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMainErrMsg.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ERROR_CODE").FindControl("rtbErrMsg"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub edsMainErrMsg_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMainErrMsg.Inserted
        If e.Exception Is Nothing Then
            ErrCode = DirectCast(e.Entity, PayReceivModel.ECS_INTERFACE_ERRORS).ERROR_CODE
        End If
    End Sub

    Protected Sub edsMainErrMsg_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMainErrMsg.Inserting
        Dim l_MainErr = TryCast(e.Entity, PayReceivModel.ECS_INTERFACE_ERRORS)
        If l_MainErr IsNot Nothing Then
            l_MainErr.ERROR_CODE = l_MainErr.ERROR_CODE.Trim
        End If
    End Sub

    Protected Sub edsMainErrMsg_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMainErrMsg.Updating
        Dim l_MainErr = TryCast(e.Entity, PayReceivModel.ECS_INTERFACE_ERRORS)
        If l_MainErr IsNot Nothing Then
            l_MainErr.ERROR_CODE = l_MainErr.ERROR_CODE.Trim
        End If
    End Sub

    ''Unique Constraint validation while inserting  
    Protected Sub rgMainErrMsg_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMainErrMsg.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMainErrMsg_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMainErrMsg.ItemUpdated
        If Not e.Exception Is Nothing Then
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
        If rgMainErrMsg.MasterTableView.GetColumn("ERROR_CODE").CurrentFilterValue = "" Then
            rgMainErrMsg.MasterTableView.GetColumn("ERROR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgMainErrMsg.MasterTableView.GetColumn("ERR_MSG").CurrentFilterValue = "" Then
            rgMainErrMsg.MasterTableView.GetColumn("ERR_MSG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgMainErrMsg_PreRender(sender As Object, e As System.EventArgs) Handles rgMainErrMsg.PreRender
        If ErrCode = "" Then
            If rgMainErrMsg.MasterTableView.Items.Count > 0 And rgMainErrMsg.SelectedIndexes.Count = 0 And rgMainErrMsg.EditIndexes.Count = 0 And Not rgMainErrMsg.MasterTableView.IsItemInserted Then
                rgMainErrMsg.MasterTableView.Items(0).Selected = True
                rgMainErrMsg.SelectedIndexes.Add(0)
            End If
        Else
            rgMainErrMsg.AllowPaging = False
            rgMainErrMsg.Rebind()
            If rgMainErrMsg.MasterTableView.FindItemByKeyValue("ERROR_CODE", ErrCode) IsNot Nothing Then
                rgMainErrMsg.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgMainErrMsg.MasterTableView.FindItemByKeyValue("ERROR_CODE", ErrCode).ItemIndex) \ rgMainErrMsg.PageSize

                rgMainErrMsg.AllowPaging = True
                rgMainErrMsg.Rebind()
                rgMainErrMsg.MasterTableView.FindItemByKeyValue("ERROR_CODE", ErrCode).Selected = True
            Else
                rgMainErrMsg.AllowPaging = True
                rgMainErrMsg.Rebind()
            End If
        End If
        If rgMainErrMsg.AllowFilteringByColumn Then
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMainErrMsg.AllowFilteringByColumn Then
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMainErrMsg.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMainErrMsgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub MainErrMsgClearFilter(filtergrid As RadGrid)
        For Each MainErrMsgCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf MainErrMsgCol Is GridColumn Then
                MainErrMsgCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsMainErrMsg_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMainErrMsg.Selecting
        If rgMainErrMsg.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgMainErrMsg, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsMainErrMsg_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMainErrMsg.Updated
        If e.Exception Is Nothing Then
            ErrCode = DirectCast(e.Entity, PayReceivModel.ECS_INTERFACE_ERRORS).ERROR_CODE
        End If
    End Sub
End Class
