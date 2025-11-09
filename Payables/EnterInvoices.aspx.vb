'=====================================================================================
'' Purpose : To enter invoices for vendor
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucAccounts.ascx                          Balkis
'' ucPartyDetails.ascx                      Balkis
'' ucAttachments.ascx                       Balkis
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               24-Nov-2014            Initial
''
''  Karthik              21-Sep-2015            Changed tabIndex, restricted enterkey for raddatepicker.
''
''  Karthik              06-Oct-2015            Splitted model file.
''
''  Saranya. A           02-May-2017            Move account search icon to rigth
''
''  Saranya. A           25-May-2017            Move Down array icon into left side in Vendor Invoices
''
''  Saranya. A           26-May-2017            After adding “Bill” and focus set to  “Add Detail” Also here can the cursor come to first field which is Description
''
''  Vijaya Vaishnavi.J.M 10-Oct-2017            In rdpDateBilled_OnValueChanged, if Date Billed and GL Date is not same then set the Date Billed to Due Date and GL Date.
''                                              Modified the alert message. Changed the column name from Date Due to Due Date as per Jambu's advise.
''
''  Jone Selas N          15-Jan-2018            Revisit- To Check Basic Functionalities. Added Item Code Column.
''
''  Madan                 02-Jun-2020           Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''
'' Muthukaalai G          12-Oct-2020           To fix batch edit issue - Telerik Upgrade 2020 (Telerik_UI_for_ASP.NET_AJAX_2020_3_915)
''==================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services

Partial Class Payables_EnterInvoices
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_wsAccounting As New wsAccounting
    Dim dsBills As New DataSet
    Dim errBill As String = ""
    Dim errInsert As String = ""
    Dim errUpdate As String = ""
    Dim countInsert As Int32 = 0
    Dim countUpdate As Int32 = 0
    Dim AddFocusFlag As String = "N"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsBills.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayReceiv")
        edsBillDetails.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayReceiv")

        rbPartyFind.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Not Page.IsPostBack Then
            Try
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim query As String = "SELECT accnt.named_account('AP') FROM DUAL"
                cmd = New OracleCommand(query, con)
                hfBillAccID.Value = cmd.ExecuteScalar.ToString

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("btnRebind") Then
                rgBills.Rebind()
            End If
        End If
    End Sub

    Protected Sub rgBills_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBills.ItemCommand
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgBills.ClientSettings.Scrolling.FrozenColumnsCount = 5
            rgBills.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "InitInsert" Then
            hfRowNum.Value = 0
            rgBills.Rebind()
            rgBills.MasterTableView.NoMasterRecordsText = ""

        ElseIf e.CommandName = "RowClick" Then
            If rgBills.EditIndexes.Count = 1 Then
                rgBills.ClientSettings.Selecting.AllowRowSelect = False
                rgBills.ClientSettings.EnablePostBackOnRowClick = False
            End If
            rgBillDetails.Rebind()

        ElseIf e.CommandName = "PerformInsert" Then
            edsBills.InsertParameters("PTY_ID").DefaultValue = hfPtyID.Value
            edsBills.InsertParameters("ACC_ID").DefaultValue = hfBillAccID.Value
            AddFocusFlag = "Y"

        ElseIf e.CommandName = "Update" Then
            edsBills.UpdateParameters("PTY_ID").DefaultValue = hfPtyID.Value
            edsBills.UpdateParameters("ACC_ID").DefaultValue = hfBillAccID.Value
        End If
    End Sub

    Protected Sub rgBills_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBills.DataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgBills.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If hfRowNum.Value = 0 Then
            DirectCast(cmdItem.FindControl("imgPrevRec"), ImageButton).Visible = False
        ElseIf hfRowNum.Value >= dsBills.Tables(0).Rows.Count - 1 Then
            DirectCast(cmdItem.FindControl("imgNextRec"), ImageButton).Visible = False

        Else
            DirectCast(cmdItem.FindControl("imgPrevRec"), ImageButton).Visible = True
            DirectCast(cmdItem.FindControl("imgNextRec"), ImageButton).Visible = True

        End If
    End Sub

    Protected Sub rgBills_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBills.ItemDataBound
        If rgBills.MasterTableView.Items.Count <> 0 And rgBills.MasterTableView.IsItemInserted <> True Then
            If rgBills.SelectedIndexes.Count = 0 Then
                rgBills.SelectedIndexes.Add(0)
                rgBills.MasterTableView.Items(0).Selected = True
                e.Item.FireCommandEvent("RowClick", "")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBills.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBills.EditIndexes.Count > 0 Or rgBills.MasterTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("tdNextPrevRec"), HtmlTableCell).Visible = False
                If Not e.Item.IsInEditMode Then
                    TryCast(item("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(item("DeleteBills").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgBills.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("tdAddBillRow"), HtmlTableCell).Visible = False
                DirectCast(cmdItem.FindControl("tdAddRecord"), HtmlTableCell).Style.Add("padding-left", "5px")

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRecord"), LinkButton)
                lnkinsBtn.Text = "Edit Bills: " + DataBinder.Eval(e.Item.DataItem, "INV_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("tdAddBillRow"), HtmlTableCell).Visible = False
                DirectCast(cmdItem.FindControl("tdAddRecord"), HtmlTableCell).Style.Add("padding-left", "5px")

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRecord"), LinkButton)
                lnkinsBtn.Text = "Add Bills"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBills.MasterTableView.IsItemInserted Then    '' Insert
                rgBills.ClientSettings.Scrolling.FrozenColumnsCount = 0
                Dim EditItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(EditItem("INV_NUM").FindControl("rtbInvNum"), RadTextBox).Focus()
                TryCast(EditItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 17
                TryCast(EditItem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBills.MasterTableView.IsItemInserted Then    '' Update
                Dim EditItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(EditItem.FindControl("UpdateButton"), ImageButton).TabIndex = 17
                TryCast(EditItem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''Set default date for date billed, date due, GL date and  Validate ManageGLDate and ValidateGLDate
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
            If rgBills.EditIndexes.Count = 0 Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rdpDateBilled"), RadDatePicker).SelectedDate = Format(Date.Today, "MM/dd/yy")
                TryCast(item.FindControl("rdpDateDue"), RadDatePicker).SelectedDate = Format(Date.Today, "MM/dd/yy")
                Dim returnMsg = ManageGLDate(Date.Today)

                If returnMsg.Split("|")(0) = "SUCCESS" Then
                    Dim result As String = l_wsAccounting.ValidateGLDate(Format(Convert.ToDateTime(returnMsg.Split("|")(2)), "dd-MMM-yyyy"))

                    If result.Split("|")(0) = "SUCCESS" Then
                        If (result.Split("|")(1) <> "") Then
                            RadAjaxManager.GetCurrent(Me).Alert(result.Split("|")(1))
                        Else
                            TryCast(item.FindControl("rdpGLDate"), RadDatePicker).SelectedDate = Format(Convert.ToDateTime(returnMsg.Split("|")(2)), "MM/dd/yy")
                        End If
                    Else
                        RadAjaxManager.GetCurrent(Me).Alert(result.Split("|")(1))
                    End If

                Else
                    RadAjaxManager.GetCurrent(Me).Alert(returnMsg.Split("|")(1))
                End If
            End If
        End If
    End Sub

    Protected Sub rgBills_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBills.PreRender
        'To select the row in rgPartyDetails
        If TryCast(ucPartyDetails.FindControl("rgPartyDetails"), RadGrid).MasterTableView.Items.Count > 0 Then
            TryCast(ucPartyDetails.FindControl("rgPartyDetails"), RadGrid).MasterTableView.Items(0).Selected = True
        End If

        If hfPtyID.Value <> "" And rgBills.MasterTableView.IsItemInserted <> True Then
            Try
                Dim dr As OracleDataReader
                Dim billIDParam As String = ""
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()

                If hfBillID.Value <> "" Then
                    billIDParam = " AND b.bil_id= " & hfBillID.Value
                End If
                Dim query As String = " SELECT " & _
                                                   " bil_pkg.bil_paid_amount (b.bil_id, trunc(sysdate))                                                                             paid_amount " & _
                                                   " , (SELECT SUM(qty*price) FROM bill_details WHERE bil_id = b.bil_id)                                                           amount " & _
                                                   " , (SELECT SUM(qty*price) FROM bill_details WHERE bil_id = b.bil_id) - bil_pkg.bil_paid_amount ( b.bil_id, trunc(sysdate) )    balance " & _
                                                   " , bil_pkg.bil_status ( b.bil_id, trunc(sysdate) )                                                                             status " & _
                                      " FROM " & _
                                                   " bills b " & _
                                      " WHERE " & _
                                                   " b.pty_id = " & hfPtyID.Value & billIDParam
                cmd = New OracleCommand(query, con)
                dr = cmd.ExecuteReader()

                If dr.HasRows Then
                    dr.Read()
                    TryCast(rgBills.MasterTableView.Items(0).FindControl("rntAmount"), RadNumericTextBox).Text = dr("amount").ToString
                    TryCast(rgBills.MasterTableView.Items(0).FindControl("rntBalance"), RadNumericTextBox).Text = dr("balance").ToString
                    TryCast(rgBills.MasterTableView.Items(0).FindControl("rntPaidAmount"), RadNumericTextBox).Text = dr("paid_amount").ToString
                    TryCast(rgBills.MasterTableView.Items(0).FindControl("lblStatus"), Label).Text = dr("status").ToString
                End If
                dr.Close()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            If rgBills.MasterTableView.Items.Count <> 0 Then
                If TryCast(rgBills.MasterTableView.Items(0).FindControl("rntPaidAmount"), RadNumericTextBox).Text <> "" And TryCast(rgBills.MasterTableView.Items(0).FindControl("rntPaidAmount"), RadNumericTextBox).Text <> "0" Then

                    If rgBills.EditIndexes.Count > 0 Then
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditInvNum"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateBilled"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateDue"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditGLDate"), Label).Visible = True

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbInvNum"), RadTextBox).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateBilled"), RadDatePicker).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateDue"), RadDatePicker).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbPoNum"), RadTextBox).ReadOnly = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpGLDate"), RadDatePicker).Visible = False

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManInvNum"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateBilled"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateDue"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManGLDate"), Label).Visible = False
                    End If

                    TryCast(rgBills.MasterTableView.Items(0)("DeleteBills").Controls(0), ImageButton).Visible = False
                Else
                    If rgBills.EditIndexes.Count > 0 Then
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditInvNum"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateBilled"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateDue"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditGLDate"), Label).Visible = False

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbInvNum"), RadTextBox).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateBilled"), RadDatePicker).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateDue"), RadDatePicker).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbPoNum"), RadTextBox).ReadOnly = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpGLDate"), RadDatePicker).Visible = True

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManInvNum"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateBilled"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateDue"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManGLDate"), Label).Visible = True
                    End If

                    If Not rgBills.EditIndexes.Count > 0 And Not rgBills.MasterTableView.IsItemInserted Then
                        TryCast(rgBills.MasterTableView.Items(0)("DeleteBills").Controls(0), ImageButton).Visible = True
                    End If

                End If
            End If
        End If
    End Sub

    Protected Sub rgBills_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBills.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-00001") Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            End If
        End If
    End Sub

    Protected Sub rgBills_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBills.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-00001") Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            End If
        End If
    End Sub

    Protected Sub rgBills_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBills.ItemDeleted
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub imgNextRec_OnClick(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        rgBills.Rebind()
    End Sub

    Protected Sub imgPrevRec_OnClick(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        rgBills.Rebind()
    End Sub
    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsBills_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_Bill = TryCast(e.Entity, PayReceivModel.BILL)
        If l_Bill IsNot Nothing Then
            l_Bill.INV_NUM = l_Bill.INV_NUM.Trim
        End If
    End Sub

    Protected Sub edsBills_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBills.Selecting
        Dim query As String
        Dim daBills As New OracleDataAdapter

        If rgBills.MasterTableView.IsItemInserted = True Then
            e.DataSource.Where = "it.PTY_ID=0"
            hfRowNum.Value = 0
            rgBillDetails.Rebind()

        ElseIf hfPtyID.Value <> "" Then
            Try
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                query = "SELECT" & _
                                " b.bil_id " & _
                        " FROM " & _
                                " bills b " & _
                        " WHERE " & _
                                " b.pty_id = " & hfPtyID.Value & _
                                " AND b.BIL_TYPE='V' AND b.MEMO_TYPE IS NULL " & _
                        " ORDER BY " & _
                                " b.bil_id DESC "

                cmd = New OracleCommand(query, con)
                daBills.SelectCommand = cmd
                daBills.Fill(dsBills)
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                daBills.Dispose()
                dsBills.Dispose()
                con.Close()
            End Try

            If dsBills.Tables(0).Rows.Count = 0 Then
                e.DataSource.Where = "it.PTY_ID=" & hfPtyID.Value & "AND it.BIL_TYPE='V' AND it.MEMO_TYPE IS NULL"
            Else
                If hfRowNum.Value < 0 Then
                    e.DataSource.Where = "it.PTY_ID=" & hfPtyID.Value & "AND it.BIL_TYPE='V' AND it.MEMO_TYPE IS NULL " & "AND it.BIL_ID=" & dsBills.Tables(0).Rows(0)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(0)("bil_id")
                    hfRowNum.Value = 0

                ElseIf hfRowNum.Value > dsBills.Tables(0).Rows.Count - 1 Then
                    hfRowNum.Value = dsBills.Tables(0).Rows.Count - 1
                    e.DataSource.Where = "it.PTY_ID=" & hfPtyID.Value & "AND it.BIL_TYPE='V' AND it.MEMO_TYPE IS NULL " & "AND it.BIL_ID=" & dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")

                Else
                    e.DataSource.Where = "it.PTY_ID=" & hfPtyID.Value & "AND it.BIL_TYPE='V' AND it.MEMO_TYPE IS NULL " & "AND it.BIL_ID=" & dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                End If
            End If
        Else
            e.DataSource.Where = "it.PTY_ID=0"
        End If
    End Sub

    Protected Sub rgBillDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillDetails.ItemCommand

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues

            If newValues("ACC_ID").ToString = "" Then
                If rlbAccInfo.FindItemByValue(newValues("ACC_NUM").ToString) Is Nothing Then
                    newValues("ACC_ID") = hfPtyAccID.Value
                Else
                    errBill = "'" + rlbAccInfo.FindItemByValue(newValues("ACC_NUM").ToString).Text.Split("|")(1) + "'"
                    newValues("ACC_ID") = rlbAccInfo.FindItemByValue(newValues("ACC_NUM").ToString).Text.Split("|")(0)
                End If
            End If
            newValues.Remove("LINEAMT")
            newValues.Remove("ACC_NUM")

            If newValues("LINE_NUM").ToString = "" Then
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                Try
                    con.Open()
                    Dim query As String = "SELECT nvl(max(line_num),0)+1 lineNum FROM bill_details WHERE bil_id = " & rgBills.MasterTableView.Items(rgBills.SelectedIndexes(0)).GetDataKeyValue("BIL_ID").ToString
                    cmd = New OracleCommand(query, con)
                    newValues("LINE_NUM") = cmd.ExecuteScalar.ToString()
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        End If

        If e.CommandName = "Delete" Then
            con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim query As String = " DELETE FROM gls WHERE bil_det_id = " & rgBillDetails.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("BIL_DET_ID").ToString
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        ''Modified by Jone Selas on 01-24-2018 - Begin
        If e.CommandName = "ShowFilter" Then
            rgBillDetails.AllowFilteringByColumn = True
            rgBillDetails.Rebind()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillDetails.AllowFilteringByColumn = False
            ClearFilterExpression(rgBillDetails)
            rgBillDetails.Rebind()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBillDetails)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BillDtlCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BillDtlCol Is GridTemplateColumn Then
                Dim BillDtlClmn As GridTemplateColumn = TryCast(BillDtlCol, GridTemplateColumn)
                BillDtlCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    ''Modified by Jone Selas on 01-24-2018 - End
    Protected Sub rgBillDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBillDetails.ItemDataBound
        If rgBillDetails.MasterTableView.Items.Count <> 0 And rgBillDetails.MasterTableView.IsItemInserted <> True Then
            If rgBillDetails.SelectedIndexes.Count = 0 Then
                rgBillDetails.SelectedIndexes.Add(0)
                rgBillDetails.MasterTableView.Items(0).Selected = True
                e.Item.FireCommandEvent("RowClick", "")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteBillDtls").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Line# - {0}?');", TryCast(dataItem.FindControl("lblLineNum"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridEditableItem Then
            Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            If TryCast(item.FindControl("lblQty"), Label).Text <> "" And TryCast(item.FindControl("lblPrice"), Label).Text <> "" Then
                TryCast(item.FindControl("lblLineAmt"), Label).Text = String.Format("{0:C}", TryCast(item.FindControl("lblQty"), Label).Text * TryCast(item.FindControl("lblPrice"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgBillDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBillDetails.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgBillDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBillDetails.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If countInsert = 0 Then
                errInsert = errBill
            Else
                errInsert = errInsert + ", " + errBill
            End If

            countInsert = countInsert + 1
        End If
    End Sub

    Protected Sub rgBillDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBillDetails.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If countUpdate = 0 Then
                errUpdate = errBill
            Else
                errUpdate = errUpdate + ", " + errBill
            End If
            countUpdate = countUpdate + 1
        End If
    End Sub

    Protected Sub rgBillDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillDetails.PreRender
        If rgBillDetails.EditItems.Count <> 0 Then
            rgBillDetails.SelectedIndexes.Add(rgBillDetails.EditItems.Item(0).ItemIndex)
            rgBillDetails.MasterTableView.Items(rgBillDetails.EditItems.Item(0).ItemIndex).Selected = True
            rgBillDetails.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgBillDetails.EditIndexes.Count = 1 Then
            rgBillDetails.ClientSettings.Selecting.AllowRowSelect = False
            rgBillDetails.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgBills.MasterTableView.Items.Count <> 0 Then
            If TryCast(rgBills.MasterTableView.Items(0).FindControl("rntPaidAmount"), RadNumericTextBox).Text <> "" And TryCast(rgBills.MasterTableView.Items(0).FindControl("rntPaidAmount"), RadNumericTextBox).Text <> "0" Then
                Dim cmdItem As GridCommandItem = DirectCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("ibAddDtl"), ImageButton).Style.Add("display", "none")
                DirectCast(cmdItem.FindControl("lbAddDtl"), LinkButton).Style.Add("display", "none")
                rgBillDetails.MasterTableView.GetColumn("DeleteBillDtls").Visible = False
            Else
                Dim cmdItem As GridCommandItem = DirectCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("ibAddDtl"), ImageButton).Style.Add("display", "")
                DirectCast(cmdItem.FindControl("lbAddDtl"), LinkButton).Style.Add("display", "")
                rgBillDetails.MasterTableView.GetColumn("DeleteBillDtls").Visible = True
            End If
        Else
            rgBillDetails.Rebind()
        End If

        ''Modified by Jone Selas N on 01-24-2018
        If rgBillDetails.AllowFilteringByColumn Then
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDtlShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDtlShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillDetails.AllowFilteringByColumn Then
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDtlShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDtlShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDtlClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGLDate(ByVal billedDate As Date) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"
        Dim query As String = ""
        Dim accMethod As String = ""

        Try
            con.Open()
            query = "SELECT accounting_method FROM organizations WHERE org_id =" & HttpContext.Current.Session("OrgID")
            cmd = New OracleCommand(query, con)
            accMethod = cmd.ExecuteScalar.ToString.ToUpper

            If accMethod = "" Then
                retMsg = "ERROR|Unable to get the Organizations Acccounting Method."
            ElseIf accMethod = "ACCRUAL" Then
                retMsg = retMsg + billedDate + "|" + billedDate
            ElseIf accMethod = "MODIFIED_CASH" Then
                retMsg = retMsg + billedDate + "|" + Date.Today
            Else
                retMsg = "ERROR|Invalid Acccounting Method for the Organization.' "
            End If

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function

    Protected Sub btnAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttach.Click
        Dim rwAttachment As RadWindow = TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow)
        TryCast(ucAttachment.FindControl("hfBilID"), HiddenField).Value = rgBills.MasterTableView.Items(0).GetDataKeyValue("BIL_ID")
        rwAttachment.VisibleOnPageLoad = True
        rwAttachment.Visible = True
    End Sub

    Protected Sub edsBillDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBillDetails.Selecting
        If rgBillDetails.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("ACC_NUM", "ACCOUNT.ACC_NUM")
        End If

        If rgBills.SelectedItems.Count = 0 Then
            e.DataSource.Where = "it.BIL_ID=0"
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.BIL_ID=" & rgBills.SelectedValue
        End If

        If rgBillDetails.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBillDetails, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        Dim errMessVerbIns As String = ""
        Dim errMessVerbUpd As String = ""

        If rgBillDetails.MasterTableView.GetColumn("LINE_NUM").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("LINE_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgBillDetails.MasterTableView.GetColumn("ITEM_CODE").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("ITEM_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBillDetails.MasterTableView.GetColumn("ITEM_DESCRIPTION").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("ITEM_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBillDetails.MasterTableView.GetColumn("QTY").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("QTY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgBillDetails.MasterTableView.GetColumn("PRICE").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("PRICE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgBillDetails.MasterTableView.GetColumn("ACC_NUM").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("ACC_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBillDetails.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBillDetails.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If AddFocusFlag = "Y" Then
            TryCast(DirectCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("ibAddDtl"), ImageButton).Focus()
            TryCast(DirectCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("lbAddDtl"), LinkButton).Focus()
        Else
            AddFocusFlag = "N"
        End If

        If countInsert = 1 Then
            errMessVerbIns = " is"
        ElseIf countInsert > 1 Then
            errMessVerbIns = " are"
        End If
        If countUpdate = 1 Then
            errMessVerbUpd = " is"
        ElseIf countUpdate > 1 Then
            errMessVerbUpd = " are"
        End If
        If countInsert > 0 Or countUpdate > 0 Then
            If countInsert > 0 And countUpdate > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert(errInsert + errMessVerbIns + " not inserted." + errUpdate + errMessVerbUpd + " not updated.")
            ElseIf countInsert > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert(errInsert + errMessVerbIns + " not inserted.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert(errUpdate + errMessVerbUpd + " not updated.")
            End If
        End If
    End Sub

End Class

