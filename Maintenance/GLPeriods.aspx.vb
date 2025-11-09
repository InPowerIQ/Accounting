'==========================================================================
'' Purpose: To add and retreive adjustments in General Ledger.
'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       11-Nov-14                     Initial
''
''Balkis                        06-Oct-15                     Disintegrate Model. 
''
''Anuranjana                    06-Nov-17                     Revisit 
''
''Madan                         16-Jun-2020                   Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=========================================================================

Imports Telerik.Web.UI
Partial Class Maintenance_GLPeriods
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim glpid As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsGLPeriods.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
    End Sub

    Protected Sub rgGLPeriods_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGLPeriods.ItemCommand

        If e.CommandName = "PerformInsert" Then
            Dim cbClsdFlgEditIns As CheckBox = DirectCast(e.Item.FindControl("cbClsdFlgEditIns"), CheckBox)
            edsGLPeriods.InsertParameters("CLOSED_FLAG").DefaultValue = IIf(cbClsdFlgEditIns.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            Dim cbClsdFlgEditIns As CheckBox = DirectCast(e.Item.FindControl("cbClsdFlgEditIns"), CheckBox)
            edsGLPeriods.UpdateParameters("CLOSED_FLAG").DefaultValue = IIf(cbClsdFlgEditIns.Checked = True, "Y", "N")
        End If
        ''Added by A.Anu
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                glpid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GLP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            glpid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgGLPeriods.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGLPeriods.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgGLPeriods.AllowFilteringByColumn = False
            ClearFilterExpression(rgGLPeriods)
            rgGLPeriods.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgGLPeriods.AllowFilteringByColumn = True
            ClearFilterExpression(rgGLPeriods)
            rgGLPeriods.Rebind()
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf e.CommandName = "HideFilter" Then
            rgGLPeriods.AllowFilteringByColumn = False
            rgGLPeriods.Rebind()
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGLPeriods)
        End If

    End Sub
    ''Added by A.Anu
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    ''Added by A.Anu
    Protected Sub rgGLPeriods_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGLPeriods.PreRender
        If glpid = "" Then
            If rgGLPeriods.MasterTableView.Items.Count <> 0 And rgGLPeriods.SelectedIndexes.Count = 0 And rgGLPeriods.EditIndexes.Count = 0 And Not rgGLPeriods.MasterTableView.IsItemInserted Then
                rgGLPeriods.SelectedIndexes.Add(0)
                rgGLPeriods.MasterTableView.Items(0).Selected = True
            End If
        Else
            rgGLPeriods.Rebind()
            If rgGLPeriods.MasterTableView.FindItemByKeyValue("GLP_ID", Convert.ToInt32(glpid)) IsNot Nothing Then
                rgGLPeriods.Rebind()
                rgGLPeriods.MasterTableView.FindItemByKeyValue("GLP_ID", Convert.ToInt32(glpid)).Selected = True
            Else
                rgGLPeriods.Rebind()
            End If
        End If
        If rgGLPeriods.AllowFilteringByColumn Then
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgGLPeriods.AllowFilteringByColumn Then
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgGLPeriods_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGLPeriods.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGLPeriods.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button while editing
            If rgGLPeriods.EditIndexes.Count > 0 Or rgGLPeriods.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditGLPeriods").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Period: " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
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
                lnkinsBtn.Text = "Add GL Period"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGLPeriods.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGLPeriods.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsGLPeriods_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_Period = TryCast(e.Entity, MainModel1.GL_PERIODS)
        l_Period.START_DATE = hfStrtDate.Value
        l_Period.END_DATE = hfEndDate.Value
        l_Period.QUARTER = hfQuarter.Value
        If l_Period IsNot Nothing Then
            l_Period.NAME = l_Period.NAME.Trim
        End If
    End Sub

    '' To check referential integrity while deleting a record
    Protected Sub rgGLPeriods_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGLPeriods.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    ''Unique Constraint validation while Inserting in GLPeriods
    Protected Sub rgGLPeriods_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGLPeriods.ItemInserted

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

    ''Unique Constraint validation while Updating in GLPeriods
    Protected Sub rgGLPeriods_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGLPeriods.ItemUpdated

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

        If rgGLPeriods.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgGLPeriods.MasterTableView.GetColumn("YEAR").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("YEAR").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGLPeriods.MasterTableView.GetColumn("MONTH").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("MONTH").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGLPeriods.MasterTableView.GetColumn("CLOSED_FLAG").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("CLOSED_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgGLPeriods.MasterTableView.GetColumn("START_DATE").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("START_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGLPeriods.MasterTableView.GetColumn("END_DATE").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGLPeriods.MasterTableView.GetColumn("QUARTER").CurrentFilterValue = "" Then
            rgGLPeriods.MasterTableView.GetColumn("QUARTER").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub
    ''Added BY A.Anu
    Protected Sub edsGLPeriods_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGLPeriods.Selecting
        If rgGLPeriods.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgGLPeriods, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsGLPeriods_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGLPeriods.Inserted
        If e.Exception Is Nothing Then
            glpid = DirectCast(e.Entity, MainModel1.GL_PERIODS).GLP_ID
        End If
    End Sub

    Protected Sub edsGLPeriods_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGLPeriods.Updated
        If e.Exception Is Nothing Then
            glpid = DirectCast(e.Entity, MainModel1.GL_PERIODS).GLP_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
