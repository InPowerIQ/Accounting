'==========================================================================
'' Purpose: To create and manipulate Report format.

'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       02-Dec-14                       Initial
''
''Santhi                        24-Aug-15                       Remove MyConnStr in sdsDispTotFact
''
''Santhi                        24-Sep-15                       Did Dropdown changes for tab selection
''
''Balkis                        06-Oct-15                       Disintegrate Model.
''
''Nithya.R                      15-Nov-17                       Revisit
''
''Madan                         02-Jun-2020                     Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''
''Muthukaalai G                 14-Oct-2020                     To fix batch edit issue - Telerik Upgrade 2020 (Telerik_UI_for_ASP.NET_AJAX_2020_3_915)
''=======================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data

Partial Class Maintenance_GLReportGrouping
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim accType As String
    Dim count As Int32 = 0
    Dim countUpdate As Int32 = 0
    Dim errItems As String = ""
    Dim errItemsUpdate As String = ""
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dsRptGrp As New DataSet

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        sdsDispTotFact.ConnectionString = l_connStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsGLReport.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        edsReportGroup.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        edsReportGroupUsages.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        edsAccTypes.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        edsParentGrp.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "Maintenance1")
        If Not Page.IsPostBack Then
            hfRepID.Value = "0"
        End If
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        Dim errMessVerbIns As String = ""
        Dim errMessVerbUpd As String = ""

        If rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRepGrpUsages.MasterTableView.GetColumn("ACC_TYP_ID").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("ACC_TYP_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_DESCRIPTION").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_MULTIPLY_FACTOR").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("DISPLAY_MULTIPLY_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRepGrpUsages.MasterTableView.GetColumn("TOTAL_MULTIPLY_FACTOR").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("TOTAL_MULTIPLY_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRepGrpUsages.MasterTableView.GetColumn("AMT_CALC_FCT").CurrentFilterValue = "" Then
            rgRepGrpUsages.MasterTableView.GetColumn("AMT_CALC_FCT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If count = 1 Then
            errMessVerbIns = " is"
        ElseIf count > 1 Then
            errMessVerbIns = " are"
        End If
        If countUpdate = 1 Then
            errMessVerbUpd = " is"
        ElseIf countUpdate > 1 Then
            errMessVerbUpd = " are"
        End If
        If count > 0 Or countUpdate > 0 Then
            If count > 0 And countUpdate > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert(errItems + errMessVerbIns + " not inserted." + errItemsUpdate + errMessVerbUpd + " not updated.")
            ElseIf count > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert(errItems + errMessVerbIns + " not inserted.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert(errItemsUpdate + errMessVerbUpd + " not updated.")
            End If
        End If
    End Sub

    Protected Sub rgGLRep_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGLRep.PreRender

        rgGLRep.MasterTableView.IsItemInserted = True
        If rgGLRep.MasterTableView.Items.Count > 0 Then
            If rgGLRep.MasterTableView.DataKeyValues(0)("RPT_ID").ToString <> "" Then
                rgGLRep.MasterTableView.IsItemInserted = False
                rgGLRep.EditIndexes.Clear()
                rgGLRep.MasterTableView.ClearEditItems()
                For Each item As GridDataItem In rgGLRep.MasterTableView.Items
                    rgGLRep.EditIndexes.Add(item.ItemIndex)
                    rgGLRep.MasterTableView.Items.Item(item.ItemIndex).Edit = True
                    rgGLRep.Rebind()
                    If rgGLRep.EditItems.Count <> 0 Then
                        rgGLRep.EditItems(0).Visible = False
                    End If
                    Exit For
                Next
            End If
        Else
            rgGLRep.MasterTableView.InsertItem()
        End If
        rgReportGroups.DataBind()

        If rgReportGroups.MasterTableView.Items.Count <> 0 Then
            rgReportGroups.MasterTableView.Items(0).Selected = True
        End If
    End Sub

    Protected Sub rgGLRep_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGLRep.ItemDataBound
        rgGLRep.MasterTableView.EditFormSettings.EditColumn.Visible = False
    End Sub

    Protected Sub rgGLRep_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGLRep.ItemInserted
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGLRep_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGLRep.ItemUpdated
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGLRep_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGLRep.ItemDeleted
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub lnkAddRepGrp_OnClick()
        hfSaveChanges.Value = "Editing"
        rgReportGroups.MasterTableView.IsItemInserted = True
    End Sub

    Protected Sub rgReportGroups_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReportGroups.PreRender
        rgRepGrpUsages.DataBind()
    End Sub

    Protected Sub rgReportGroups_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReportGroups.DataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgReportGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim imgPrevRec As ImageButton = DirectCast(cmdItem.FindControl("imgPrevRec"), ImageButton)
        Dim imgNextRec As ImageButton = DirectCast(cmdItem.FindControl("imgNextRec"), ImageButton)

        If rgReportGroups.EditIndexes.Count > 0 Then
            imgPrevRec.Enabled = False
            imgNextRec.Enabled = False
        End If

        If hfRepGrpRowCnt.Value = "" Or hfRepGrpRowCnt.Value = "0" Then
            imgPrevRec.Visible = False
            If rgReportGroups.MasterTableView.Items.Count = 0 Then
                imgNextRec.Visible = False
            End If
        ElseIf hfRepGrpRowCnt.Value >= dsRptGrp.Tables(0).Rows.Count - 1 Then
            imgNextRec.Visible = False
        Else
            imgPrevRec.Visible = True
            imgNextRec.Visible = True
        End If
        If rgReportGroups.MasterTableView.Items.Count = 1 Then
            If dsRptGrp.Tables(0).Rows.Count = 1 Then
                imgNextRec.Visible = False
            End If
        End If

        dsRptGrp.Clear()

    End Sub

    Protected Sub rgReportGroups_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReportGroups.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReportGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgReportGroups.EditIndexes.Count > 0 Or rgReportGroups.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("Edit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("imgAddRepGrp"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRepGrp"), LinkButton)
                lnkinsBtn.Text = "Edit Report Group: " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Report Group - {0}?');", TryCast(dataItem.FindControl("lblName"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("imgAddRepGrp"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRepGrp"), LinkButton)
                lnkinsBtn.Text = "Add Report Group"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReportGroups.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("rntbDispSeqRepGrp"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReportGroups.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("rntbDispSeqRepGrp"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsReportGroup_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportGroup.Selecting
        Dim query As String
        Dim daRptGrp As New OracleDataAdapter
        If rgReportGroups.MasterTableView.IsItemInserted = True Then
            e.DataSource.Where = "it.RPT_ID=" & 0
            hfRepGrpRowCnt.Value = 0
        Else
            Try
                con.Open()
                query = "SELECT" & _
                                " grg.rg_id" & _
                            " FROM" & _
                                " gl_report_groups grg" & _
                            " WHERE" & _
                                " rpt_id=" & hfRepID.Value & _
                            " ORDER BY" & _
                                " grg.display_seq, grg.name"
                cmd = New OracleCommand(query, con)
                daRptGrp.SelectCommand = cmd
                daRptGrp.Fill(dsRptGrp)

                If dsRptGrp.Tables(0).Rows.Count = 0 Then
                    e.DataSource.Where = "it.RPT_ID=" & hfRepID.Value
                Else
                    If hfRepGrpRowCnt.Value < 0 Then
                        e.DataSource.Where = "it.RPT_ID=" & hfRepID.Value & "AND it.rg_id=" & dsRptGrp.Tables(0).Rows(0)("rg_id")
                        hfRepGrpRowCnt.Value = 0
                    ElseIf hfRepGrpRowCnt.Value > dsRptGrp.Tables(0).Rows.Count - 1 Then
                        hfRepGrpRowCnt.Value = dsRptGrp.Tables(0).Rows.Count - 1
                        e.DataSource.Where = "it.RPT_ID=" & hfRepID.Value & "AND it.rg_id=" & dsRptGrp.Tables(0).Rows(hfRepGrpRowCnt.Value)("rg_id")
                    Else
                        e.DataSource.Where = "it.RPT_ID=" & hfRepID.Value & "AND it.rg_id=" & dsRptGrp.Tables(0).Rows(hfRepGrpRowCnt.Value)("rg_id")
                    End If
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                daRptGrp.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgReportGroups_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReportGroups.ItemInserted
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsReportGroup_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Try
            TryCast(e.Entity, MainModel1.GL_REPORT_GROUPS).RPT_ID = hfRepID.Value
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub rgReportGroups_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReportGroups.ItemUpdated
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReportGroups_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReportGroups.ItemDeleted
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRepGrpUsages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRepGrpUsages.PreRender
        ''Added by Nithya.R on 15-Nov-2017
        If rgRepGrpUsages.AllowFilteringByColumn Then
            TryCast(rgRepGrpUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRepGrpUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgRepGrpUsages.AllowFilteringByColumn Then
            TryCast(rgRepGrpUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRepGrpUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRepGrpUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgRepGrpUsages_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRepGrpUsages.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(TryCast(e.Item, GridDataItem)("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Report Group Usage - {0}?');", TryCast(TryCast(e.Item, GridDataItem).FindControl("lblAccTypCode"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub edsReportGroupUsages_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportGroupUsages.Selecting
        If rgRepGrpUsages.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("ACC_TYP_ID", "ACCNT_TYPES.ACC_TYP_CODE")
        End If
        If rgReportGroups.SelectedItems.Count = 0 Then
            e.DataSource.Where = "it.RG_ID=0"
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.RG_ID=" & rgReportGroups.SelectedValue.ToString
        End If
        If rgRepGrpUsages.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgRepGrpUsages, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgRepGrpUsages_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRepGrpUsages.ItemCommand

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues
            accType = newValues("DISPLAY_DESCRIPTION").ToString()
            hfSaveChanges.Value = "Editing"
        End If

        '' Added by Nithya.R on 15-Nov-2017
        If e.CommandName = "ShowFilter" Then
            rgRepGrpUsages.AllowFilteringByColumn = True
            rgRepGrpUsages.Rebind()

        ElseIf e.CommandName = "HideFilter" Then
            rgRepGrpUsages.AllowFilteringByColumn = False
            ClearFilterExpression(rgRepGrpUsages)
            rgRepGrpUsages.Rebind()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRepGrpUsages)

        ElseIf e.CommandName = "RebindGrid" Then
            rgRepGrpUsages.Rebind()
        End If

    End Sub

    ''Added by Nithya.R on 15-Nov-2017
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RepGrpUsageCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RepGrpUsageCol Is GridTemplateColumn Then
                Dim RepGrpUsageclmn As GridTemplateColumn = TryCast(RepGrpUsageCol, GridTemplateColumn)
                RepGrpUsageclmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsReportGroupUsages_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportGroupUsages.Inserting
        If accType = "" Then
            e.Cancel = True
        Else
            Try
                TryCast(e.Entity, MainModel1.GL_REPORT_GROUP_USAGES).RG_ID = rgReportGroups.SelectedValue.ToString
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            End Try
        End If
    End Sub

    Protected Sub rgRepGrpUsages_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRepGrpUsages.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True

            If count = 0 Then
                errItems = accType
            Else
                errItems = errItems + ", " + accType
            End If
            count = count + 1
        End If
        hfSaveChanges.Value = ""
    End Sub

    ''Added by Nithya.R on 08-Feb-2017
    Protected Sub edsReportGroupUsages_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportGroupUsages.Updating
        Dim groupusages = TryCast(e.Entity, MainModel1.GL_REPORT_GROUP_USAGES)
        If groupusages IsNot Nothing Then
            If groupusages.DISPLAY_SEQ Is Nothing Then
                groupusages.DISPLAY_SEQ = Nothing
            End If
        End If
    End Sub

    Protected Sub rgRepGrpUsages_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRepGrpUsages.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True

            If countUpdate = 0 Then
                errItemsUpdate = accType
            Else
                errItemsUpdate = errItemsUpdate + ", " + accType
            End If
            countUpdate = countUpdate + 1
        End If
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgRepGrpUsages_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRepGrpUsages.ItemDeleted
        ''Added by Nithya.R on 03-Jan-2018
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    ''Added by Nithya.R on 15-Nov-2017
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
