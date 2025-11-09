'==========================================================================
'' Purpose: To add a Party and give the Party Usage.
''=========================================================================
'' User Contros Used:
''
''      UserControl Name                          Created By
''=========================================================================
''      ucAccounts.ascx                             Balkis
''
''      ucPartySearch.ascx                          Balkis
''=========================================================================
'' Modification History:
''
'' Who              When                What
'' -----            ---------           ----------
'' Santhi           24-Nov-2014         Initial
''
'' Santhi           24-Sep-2015         Did Dropdown changes for tab selection and change the TabIndex for DatePicker.
''
'' Balkis           06-Oct-2015         Disintegrate Model. 
''
'' Karthik          07-Oct-2015         Fixed issue with update. 
''
'' Kamatchi         16-Nov-2017         Revisit
''
'' Madan            09-Jun-2020         Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''=========================================================================
'' Grid Used
'' 1.  rgParties  - EntityDataSource - edsParty
''
'' 2.  rgPtyUsg   - EntityDataSource - edsPartyUsage,edsPartyTypes
''=========================================================================

Imports Telerik.Web.UI

Partial Class Maintenance_PartyCharacterization
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsParty.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsPartyUsage.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")
        edsPartyTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "Maintenance2")

    End Sub

    Protected Sub rgParties_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgParties.ItemDataBound
        rgParties.MasterTableView.EditFormSettings.EditColumn.Visible = False
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgParties.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("imgFind"), ImageButton).TabIndex = 26
                TryCast(item.FindControl("imgAddParty"), ImageButton).TabIndex = 27
                TryCast(item.FindControl("imgAddParty"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgParties.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("imgFind"), ImageButton).TabIndex = 26
                TryCast(item.FindControl("imgAddParty"), ImageButton).TabIndex = 27
                TryCast(item.FindControl("imgAddParty"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgParties_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgParties.ItemCommand
        Dim cbSendFlag As CheckBox = DirectCast(e.Item.FindControl("cbSendflag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsParty.InsertParameters("SEND_1099_FLAG").DefaultValue = IIf(cbSendFlag.Checked = True, "Y", "N")
            edsParty.InsertParameters("ACC_ID").DefaultValue = hfAccID.Value
            edsParty.InsertParameters("PTY_ID").DefaultValue = hfSelPtyID.Value
        ElseIf e.CommandName = "Update" Then
            edsParty.UpdateParameters("SEND_1099_FLAG").DefaultValue = IIf(cbSendFlag.Checked = True, "Y", "N")
            edsParty.UpdateParameters("ACC_ID").DefaultValue = hfAccID.Value
            edsParty.UpdateParameters("PTY_ID").DefaultValue = hfSelPtyID.Value
        ElseIf e.CommandName = "Delete" Then
            hfAccID.Value = "0"
        End If
    End Sub

    Protected Sub rgParties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgParties.PreRender
        rgParties.MasterTableView.IsItemInserted = True
        If hfSelPtyID.Value <> "0" Then
            If rgParties.MasterTableView.Items.Count > 0 Then
                rgParties.MasterTableView.IsItemInserted = False
                rgParties.Items(0).Edit = True
                rgParties.Rebind()
            Else
                rgParties.MasterTableView.IsItemInserted = False
                rgParties.Rebind()
            End If
        End If

        If rgParties.MasterTableView.Items.Count > 0 Then
            If rgParties.MasterTableView.DataKeyValues(0)("PTY_ID").ToString <> "" Then                '
                For Each item As GridDataItem In rgParties.MasterTableView.Items
                    Dim PTY_ID As Integer = item.GetDataKeyValue("PTY_ID")
                    rgParties.EditIndexes.Add(item.ItemIndex)
                    rgParties.MasterTableView.Items.Item(item.ItemIndex).Edit = True
                    rgParties.Rebind()
                    rgParties.EditItems(0).Visible = False
                    Exit For
                Next
            End If
        Else
            rgParties.MasterTableView.InsertItem()
        End If
    End Sub

    Protected Sub edsParty_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_Party = TryCast(e.Entity, AdminModel2.PARTy)
        If l_Party IsNot Nothing Then
            If l_Party.PARTY_NUM IsNot Nothing Then
                l_Party.PARTY_NUM = l_Party.PARTY_NUM.Trim
                If l_Party.ACC_ID = 0 Then
                    l_Party.ACC_ID = Nothing
                End If
            End If
        End If
    End Sub

    Protected Sub rgParties_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgParties.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgParties_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgParties.ItemInserted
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

    Protected Sub rgParties_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgParties.ItemUpdated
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

    Protected Sub rgPtyUsg_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPtyUsg.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPtyUsg.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPtyUsg.EditIndexes.Count > 0 Or rgPtyUsg.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("PtyUsgEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PtyUsgDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Party Usage : " + DataBinder.Eval(e.Item.DataItem, "PARTY_TYPES.PTY_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Party Usage"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPtyUsg.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbPtyTypCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPtyUsg.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbPtyTypCode"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPtyUsg_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPtyUsg.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPtyUsg_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPtyUsg.ItemInserted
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

    Protected Sub rgPtyUsg_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPtyUsg.ItemUpdated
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub imgAddParty_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        hfSelPtyID.Value = "0"
        rgParties.Rebind()
        rgParties.MasterTableView.IsItemInserted = True
        hfAccID.Value = "0"
    End Sub

    Protected Sub edsParty_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsParty.Inserted
        If e.Exception Is Nothing Then
            hfSelPtyID.Value = DirectCast(e.Entity, AdminModel2.PARTy).PTY_ID
        End If
    End Sub
End Class
