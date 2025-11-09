'========================================================================
''Purpose : To get information about Bank Account 

''Who             When          What
''--------        -------       ----------------------
''Santhi          7-Jan-15      Initial
''
'' Balkis         06-Oct-15     Disintegrate Model. 
''
'' Nithya.R       09-Nov-17     Revisit
''
'' Vijaya Vaishnavi 19-Jan-17   Changed the GridDateTimeColumn to GridTemplateColumn and added DatePicker in FilterTemplate
''
'' Monica V K      14-Apr-20    Removed OracleClient dll for Oracle DataAccess Change
''=======================================================================

Imports Telerik.Web.UI

Partial Class Maintenance_BankAccounts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsReconciliations.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        TryCast(ucBankAccounts.FindControl("hfAllowInsert"), HiddenField).Value = "True"
    End Sub

    Protected Sub rgReconciliations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReconciliations.ItemCommand

        ''Added by Nithya on 09-Nov-17
        If e.CommandName = "ShowFilter" Then
            rgReconciliations.AllowFilteringByColumn = True
            rgReconciliations.Rebind()
        ElseIf e.CommandName = "HideFilter" Then
            rgReconciliations.AllowFilteringByColumn = False
            ClearFilterExpression(rgReconciliations)
            rgReconciliations.Rebind()
            hfBnk_statement_date.Value = ""
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReconciliations)
            hfBnk_statement_date.Value = ""
        End If
        If e.CommandName = "RebindGrid" Then
            rgReconciliations.Rebind()
        End If

        If e.CommandName <> "RowClick" Then
            If TypeOf e.Item Is GridFilteringItem Then
                If TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpBnkStatementDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                    hfBnk_statement_date.Value = ""
                    hfBnk_statement_date.Value = TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpBnkStatementDate"), RadDatePicker).SelectedDate
                End If
            End If
        End If
    End Sub

    ''Added by Nithya on 09-Nov-17
    Protected Sub edsReconciliations_selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReconciliations.Selecting
        If rgReconciliations.MasterTableView.FilterExpression = "" Then
            e.DataSource.Where = "it.BNK_ACC_ID=0"
            If hfBnkAccntID.Value <> "" Then
                e.DataSource.Where = "it.BNK_ACC_ID =" & hfBnkAccntID.Value
            End If
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.BNK_ACC_ID=" & IIf(hfBnkAccntID.Value = "", "0", hfBnkAccntID.Value)
        End If
    End Sub

    ''Added by Nithya on 09-Nov-17
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Reconcol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Reconcol Is GridBoundColumn Then
                Dim RecGridBoundCol As GridBoundColumn = TryCast(Reconcol, GridBoundColumn)
                RecGridBoundCol.CurrentFilterValue = String.Empty
            ElseIf TypeOf Reconcol Is GridTemplateColumn Then
                Dim RecGridTemplateCol As GridTemplateColumn = TryCast(Reconcol, GridTemplateColumn)
                RecGridTemplateCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        ''Added by Nithya on 09-Nov-17
        If rgReconciliations.MasterTableView.GetColumn("BNK_STATEMENT_DATE").CurrentFilterValue = "" Then
            rgReconciliations.MasterTableView.GetColumn("BNK_STATEMENT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReconciliations.MasterTableView.GetColumn("BEGINNING_BALANCE").CurrentFilterValue = "" Then
            rgReconciliations.MasterTableView.GetColumn("BEGINNING_BALANCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReconciliations.MasterTableView.GetColumn("ENDING_BALANCE").CurrentFilterValue = "" Then
            rgReconciliations.MasterTableView.GetColumn("ENDING_BALANCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub rgReconciliations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReconciliations.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfBnk_statement_date.Value <> "" Then
                TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpBnkStatementDate"), RadDatePicker).SelectedDate = hfBnk_statement_date.Value
            End If
        End If
    End Sub

    Protected Sub rgReconciliations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReconciliations.PreRender
        ''Added by Nithya on 09-Nov-17
        rgReconciliations.Rebind()

        If rgReconciliations.MasterTableView.Items.Count <> 0 And rgReconciliations.SelectedIndexes.Count = 0 Then
            rgReconciliations.SelectedIndexes.Add(0)
            rgReconciliations.MasterTableView.Items(0).Selected = True
        End If

        If rgReconciliations.AllowFilteringByColumn Then
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).ToolTip = "Hide Filter"
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgReconciliations.AllowFilteringByColumn Then
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).ToolTip = "Show Filter"
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFilt_Bnk_statement_date_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFilt_Bnk_statement_date.Click
        If rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rdpFiltEffDate = TryCast(rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpBnkStatementDate"), RadDatePicker)
            If Not rdpFiltEffDate.SelectedDate Is Nothing Then
                rgReconciliations.MasterTableView.GetColumn("BNK_STATEMENT_DATE").CurrentFilterValue = rdpFiltEffDate.SelectedDate
                rgReconciliations.MasterTableView.GetColumn("BNK_STATEMENT_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
            Else
                rgReconciliations.MasterTableView.GetColumn("BNK_STATEMENT_DATE").CurrentFilterFunction = GridKnownFunction.NoFilter
                hfBnk_statement_date.Value = ""
            End If
            For Each item As GridFilteringItem In rgReconciliations.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

End Class
