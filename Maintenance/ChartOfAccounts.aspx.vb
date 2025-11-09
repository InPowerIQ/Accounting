'=====================================================================================
'' Purpose : To get and save GL Accounts
''
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Karthik              06-Nov-2014          Initial
''  
''  Santhi               24-Sep-2015          Did Dropdown changes for tab selection
''
''  Balkis               06-Oct-15            Disintegrate Model. 
''
''  Nithya.R             17-Aug-2017          Filtering in both upper and lower cases
''
''  Kamatchi             16-Jan-2017          Revisit
''
''  Abinaya B            06-Dec-2019          Added  Export to Excel option in rgAccounts.
''
''  Monica V K           14-Apr-2020         Removed OracleClient dll for Oracle DataAccess Change
''================================================================================================ 
Imports Telerik.Web.UI
Imports System.Data

Partial Class Maintenance_ChartOfAccounts
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim AccID As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsAccounts.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        edsAccTypes.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
    End Sub

    ''Added by M.kamatchi
    Protected Sub rgAccounts_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccounts.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AccID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AccID = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgAccounts.ClientSettings.Selecting.AllowRowSelect = False
        Else

            rgAccounts.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAccounts.AllowFilteringByColumn = False
            ChartofAccountClearFilter(rgAccounts)
            rgAccounts.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAccounts.AllowFilteringByColumn = True
            rgAccounts.Rebind()
            ChartofAccountClearFilter(rgAccounts)
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccounts.AllowFilteringByColumn = False
            rgAccounts.Rebind()
            ChartofAccountClearFilter(rgAccounts)
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ChartofAccountClearFilter(rgAccounts)
        End If
    End Sub

    Protected Sub rgAccounts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccounts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgAccounts.IsExporting = False Then
                Dim cmdItem As GridCommandItem = DirectCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                ''To hide edit and delete button  while editing
                If rgAccounts.EditIndexes.Count > 0 Or rgAccounts.MasterTableView.IsItemInserted Then
                    If Not e.Item.IsInEditMode Then
                        TryCast(dataItem("Edit").Controls(0), ImageButton).Visible = False
                        TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                    End If
                End If

                '' hide add button and show edited field
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAccountShowHideFilter"), LinkButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkinsBtn.Text = "Edit Account : " + DataBinder.Eval(e.Item.DataItem, "ACC_NUM").ToString
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkAccountClearFilter"), LinkButton).Visible = False
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("imgAddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkAccountShowHideFilter"), LinkButton).Visible = False
                    lnkinsBtn.Text = "Add Account"
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If

                ''For Tab Key while Inserting and Saving the record
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccounts.MasterTableView.IsItemInserted Then    '' Insert
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(item.FindControl("rtbAccNum"), RadTextBox).Focus()
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAccounts.MasterTableView.IsItemInserted Then    '' Update
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(item.FindControl("rtbName"), RadTextBox).Focus()
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsAccounts_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_Accounts = TryCast(e.Entity, MainModel1.ACCOUNT)
        If l_Accounts.ACC_NUM IsNot Nothing Then
            l_Accounts.ACC_NUM = l_Accounts.ACC_NUM.Trim
        End If
    End Sub
    ''Added by M.kamatchi
    '' To defaultly highlight startWith filter value.
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAccounts.MasterTableView.GetColumn("ACC_NUM").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("ACC_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccounts.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.ACC_TYP_CODE").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.ACC_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.CATEGORY").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("ACCNT_TYPES.CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccounts.MasterTableView.GetColumn("EFF_DATE").CurrentFilterValue = "" Then
            rgAccounts.MasterTableView.GetColumn("EFF_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    '' To check referential integrity while deleting a record
    Protected Sub rgAccounts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAccounts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    ''Unique Constraint validation while inserting in Accounts  
    Protected Sub rgAccounts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAccounts.ItemInserted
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

    ''Unique Constraint validation while Updating in Accounts
    Protected Sub rgAccounts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAccounts.ItemUpdated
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

    Protected Sub edsAccounts_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccounts.Inserted
        If e.Exception Is Nothing Then
            AccID = DirectCast(e.Entity, MainModel1.ACCOUNT).ACC_ID
        End If
    End Sub

    ''filtering in both upper and lower cases
    Protected Sub edsAccounts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccounts.Selecting
        If rgAccounts.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("DESCRIPTION", "ACCNT_TYPES.DESCRIPTION")
            e.DataSource.Where = e.DataSource.Where.Replace("CATEGORY", "ACCNT_TYPES.CATEGORY")
        End If
        If e.DataSource.Where <> String.Empty Then
            If rgAccounts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgAccounts, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub
    ''Added by M.kamatchi
    Protected Sub ChartofAccountClearFilter(filtergrid As RadGrid)
        For Each ChartofAccountCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ChartofAccountCol Is GridColumn Then
                ChartofAccountCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    ''Added by M.kamatchi
    Protected Sub rgAccounts_PreRender(sender As Object, e As System.EventArgs) Handles rgAccounts.PreRender
        'Added by Abinaya B on 06-Dec-2019, While exporting,hide the filteRow.
        If rgAccounts.IsExporting Then
            rgAccounts.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            For Each item As GridFilteringItem In
              rgAccounts.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.Visible = False
            Next
        End If
        If AccID = "" Then
            If rgAccounts.MasterTableView.Items.Count > 0 And rgAccounts.SelectedIndexes.Count = 0 And rgAccounts.EditIndexes.Count = 0 And Not rgAccounts.MasterTableView.IsItemInserted Then
                rgAccounts.MasterTableView.Items(0).Selected = True
                rgAccounts.SelectedIndexes.Add(0)
            End If
        Else
            If rgAccounts.MasterTableView.FindItemByKeyValue("ACC_ID", Convert.ToInt32(AccID)) IsNot Nothing Then
                rgAccounts.MasterTableView.FindItemByKeyValue("ACC_ID", Convert.ToInt32(AccID)).Selected = True
            End If
        End If
        If rgAccounts.AllowFilteringByColumn Then
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAccounts.AllowFilteringByColumn Then
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAccountClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsAccounts_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccounts.Updated
        If e.Exception Is Nothing Then
            AccID = DirectCast(e.Entity, MainModel1.ACCOUNT).ACC_ID
        End If
    End Sub
    'Added by Abinaya B on 06-Dec-2019, To export the data from rgAccounts grid.
    Private Sub rbHiddenExportExcel_Click(sender As Object, e As EventArgs) Handles rbHiddenExportExcel.Click
        rgAccounts.AllowSorting = False
        If rgAccounts.MasterTableView.Items.Count = 0 Then
            rgAccounts.ExportSettings.ExportOnlyData = False
        Else
            rgAccounts.ExportSettings.ExportOnlyData = True
        End If
        rgAccounts.ExportSettings.FileName = "ChartOfAccounts_" + Format(DateTime.Now, "MMddyyyyhhmmss")
        rgAccounts.MasterTableView.AlternatingItemStyle.BackColor = Drawing.Color.White
        rgAccounts.MasterTableView.GetColumn("Edit").Visible = False
        rgAccounts.MasterTableView.GetColumn("Delete").Visible = False
        rgAccounts.MasterTableView.ExportToExcel()
        rgAccounts.Rebind()
    End Sub
    'Added by Abinaya B on 06-Dec-2019, To draw line in cells
    Private Sub rgAccounts_InfrastructureExporting(sender As Object, e As GridInfrastructureExportingEventArgs) Handles rgAccounts.InfrastructureExporting
        If e.ExportFormat = ExportType.ExcelXlsx Then
            For Each cell As Telerik.Web.UI.ExportInfrastructure.Cell In e.ExportStructure.Tables(0).Cells
                cell.Style.BorderBottomColor = Drawing.Color.LightGray
                cell.Style.BorderRightColor = Drawing.Color.LightGray
            Next

            'For format the eff_date cell while Exporting the excel
            For Each cell As Telerik.Web.UI.ExportInfrastructure.Cell In e.ExportStructure.Tables(0).Columns(6).Cells
                cell.Format = "MM/dd/yy"
            Next

        End If
    End Sub
End Class
