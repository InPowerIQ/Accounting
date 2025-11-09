'========================================================================
''Purpose : To add Account Types 

''Who             When          What
''--------        -------       -----------------------------------------
''Santhi          05-Nov-2014      Initial   
''
''Santhi          24-Sep-2015     Did Dropdown changes for tab selection
''
''Balkis          06-Oct-15       Disintegrate Model. 
''
''Anuranjana      01-Nov-2017     Revisit
'' 
''Monica V K      13-Apr-2020     Removed OracleClient dll for Oracle DataAccess Change
''=======================================================================

Imports Telerik.Web.UI

Partial Class Maintenance_AccountTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim AccId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsAccountTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance1")
    End Sub
    Protected Sub rgAccTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("AccTypeEdit").Controls(0), ImageButton).Visible = False
            End If

            ''To hide edit and delete button  while editing
            If rgAccTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("AccTypeEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("AccTypeDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If rgAccTypes.MasterTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Account Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ACC_TYP_CODE").FindControl("rtbAccCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting funtion
    Protected Sub edsAccountTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_AccType = TryCast(e.Entity, MainModel1.ACCNT_TYPES)
        If l_AccType IsNot Nothing Then
            If l_AccType.ACC_TYP_CODE IsNot Nothing Then
                l_AccType.ACC_TYP_CODE = l_AccType.ACC_TYP_CODE.Trim
            End If
        End If
    End Sub
    '' To check referential integrity while deleting a record
    Protected Sub rgAccTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAccTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    ''Unique Constraint validation while inserting in Account Types   
    Protected Sub rgAccTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAccTypes.ItemInserted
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
    ''Added by A.ANU
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgAccTypes.MasterTableView.GetColumn("ACC_TYP_CODE").CurrentFilterValue = "" Then
            rgAccTypes.MasterTableView.GetColumn("ACC_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAccTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAccTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAccTypes.MasterTableView.GetColumn("CATEGORY").CurrentFilterValue = "" Then
            rgAccTypes.MasterTableView.GetColumn("CATEGORY").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    ''Added by A.Anu
    Protected Sub rgAccTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccTypes.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AccId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACC_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AccId = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgAccTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAccTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAccTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgAccTypes)
            rgAccTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAccTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgAccTypes)
            rgAccTypes.Rebind()
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf e.CommandName = "HideFilter" Then
            rgAccTypes.AllowFilteringByColumn = False
            rgAccTypes.Rebind()
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAccTypes)
        End If
    End Sub
    Protected Sub rgAccTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccTypes.PreRender
        If AccId = "" Then
            If rgAccTypes.MasterTableView.Items.Count <> 0 And rgAccTypes.SelectedIndexes.Count = 0 And Not rgAccTypes.MasterTableView.IsItemInserted Then
                rgAccTypes.SelectedIndexes.Add(0)
                rgAccTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgAccTypes.MasterTableView.FindItemByKeyValue("ACC_TYP_ID", Convert.ToInt32(AccId)) IsNot Nothing Then
                rgAccTypes.MasterTableView.FindItemByKeyValue("ACC_TYP_ID", Convert.ToInt32(AccId)).Selected = True
            End If
        End If

        If rgAccTypes.AllowFilteringByColumn Then
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgAccTypes.AllowFilteringByColumn Then
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If

    End Sub
    Protected Sub edsAccountTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccountTypes.Selecting
        If rgAccTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAccTypes, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsAccountTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccountTypes.Inserted
        If e.Exception Is Nothing Then
            AccId = DirectCast(e.Entity, MainModel1.ACCNT_TYPES).ACC_TYP_ID
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each AccTypCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf AccTypCol Is GridTemplateColumn Then
                Dim AccTypClmn As GridTemplateColumn = TryCast(AccTypCol, GridTemplateColumn)
                AccTypClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
