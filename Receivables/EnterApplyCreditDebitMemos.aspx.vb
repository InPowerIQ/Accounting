'==========================================================================
'' Purpose: To create and apply credit and debit memos.

'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       14-May-15                   Initial
''
''Karthik                       24-Aug-15                   Changed Number format for amount in payments grid.
''
''Karthik                       22-Sep-15                   Changed tabIndex, restricted enterkey for raddatepicker.
''
''Karthik                       06-Oct-15                   Splitted model file.
''
''Kamatchi                      29-May-18                   Changed hfCallingProgram Value
''
''Vijaya Vaishnavi.J.M          21-Apr-2020                 Removed System.Data.OracleClient for Oracle Data Access Changes
''                                                          Changed ACC_ID to ACC_NUM in lbShowFilter_OnClick function
''
''Monica V K                    14-Oct-2020                 To fix Batch edit issue - Telerik 2020 upgrade(Telerik_UI_for_ASP.NET_AJAX_2020_3_915)
''=========================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services

Partial Class Receivables_EnterApplyCreditDebitMemos
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dsBills As New DataSet
    Dim l_wsAccounting As New wsAccounting
    Dim errBill As String = ""
    Dim errInsert As String = ""
    Dim errUpdate As String = ""
    Dim countInsert As Int32 = 0
    Dim countUpdate As Int32 = 0
    Dim errInv As String = ""
    Dim errPayInsert As String = ""
    Dim errPayUpdate As String = ""
    Dim countPayInsert As Int32 = 0
    Dim countPayUpdate As Int32 = 0

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsBills.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayReceiv")
        edsBillDetails.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayReceiv")
        edsPayments.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayReceiv")
        Dim hfCallingProgram As HiddenField = TryCast(ucPartyDetails.FindControl("hfCallingProgram"), HiddenField)
        hfCallingProgram.Value = "EnterApplyCreditDebitMemos"
        If Not Page.IsPostBack Then
            Try
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim query As String = "SELECT accnt.named_account('AR') FROM DUAL"
                cmd = New OracleCommand(query, con)
                hfBillAccID.Value = cmd.ExecuteScalar.ToString
                hfDateToday.Value = Date.Today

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

    Protected Sub edsBills_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBills.Selecting
        Dim query As String
        Dim daBills As New OracleDataAdapter

        If rgBills.MasterTableView.IsItemInserted = True Then
            e.DataSource.Where = "it.PTY_ID=0"
            hfRowNum.Value = 0
            rgBillDetails.Rebind()

        ElseIf hfPtyID.Value <> 0 Then
            Try
                con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                query = "SELECT" & _
                                " b.bil_id " & _
                        " FROM " & _
                                " bills b " & _
                        " WHERE " & _
                                " b.pty_id = " & hfPtyID.Value & _
                                "AND memo_type IS NOT NULL" & _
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
                e.DataSource.Where = "it.PTY_ID=" & hfPtyID.Value & "AND it.BIL_TYPE='C' AND it.MEMO_TYPE IS NOT NULL"
            Else
                If hfRowNum.Value < 0 Then
                    e.DataSource.Where = "it.BIL_ID=" & dsBills.Tables(0).Rows(0)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(0)("bil_id")
                    hfRowNum.Value = 0

                ElseIf hfRowNum.Value > dsBills.Tables(0).Rows.Count - 1 Then
                    hfRowNum.Value = dsBills.Tables(0).Rows.Count - 1
                    e.DataSource.Where = "it.BIL_ID=" & dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")

                Else
                    e.DataSource.Where = "it.BIL_ID=" & dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                    hfBillID.Value = dsBills.Tables(0).Rows(hfRowNum.Value)("bil_id")
                End If
            End If
        Else
            e.DataSource.Where = "it.PTY_ID=0"
        End If
    End Sub

    Protected Sub imgNextRec_OnClick(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        rgBills.Rebind()
    End Sub

    Protected Sub imgPrevRec_OnClick(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        rgBills.Rebind()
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

    Protected Sub rgBills_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBills.ItemCommand
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cmdItem As GridCommandItem = DirectCast(rgBills.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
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
            If TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).SelectedValue = "D" Then
                edsBills.InsertParameters("MEMO_TYPE").DefaultValue = "D"
            Else
                edsBills.InsertParameters("MEMO_TYPE").DefaultValue = "C"
            End If
        ElseIf e.CommandName = "Update" Then
            edsBills.UpdateParameters("PTY_ID").DefaultValue = hfPtyID.Value
            edsBills.UpdateParameters("ACC_ID").DefaultValue = hfBillAccID.Value
            If TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).SelectedValue = "D" Then
                edsBills.InsertParameters("MEMO_TYPE").DefaultValue = "D"
            Else
                edsBills.InsertParameters("MEMO_TYPE").DefaultValue = "C"
            End If
        End If
    End Sub

    Protected Sub rgBills_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBills.PreRender
        If hfPtyID.Value <> "0" And rgBills.MasterTableView.IsItemInserted <> True Then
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
                        TryCast(rgBills.EditItems.Item(0).FindControl("rtbMemo"), RadTextBox).Focus()
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditInvNum"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateBilled"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateDue"), Label).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditGLDate"), Label).Visible = True

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbInvNum"), RadTextBox).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateBilled"), RadDatePicker).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateDue"), RadDatePicker).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpGLDate"), RadDatePicker).Visible = False

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManInvNum"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateBilled"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManDateDue"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblManGLDate"), Label).Visible = False
                    End If

                    TryCast(rgBills.MasterTableView.Items(0)("DeleteBills").Controls(0), ImageButton).Visible = False
                Else
                    If rgBills.EditIndexes.Count > 0 Then
                        TryCast(rgBills.EditItems.Item(0).FindControl("rtbInvNum"), RadTextBox).Focus()
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditInvNum"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateBilled"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditDateDue"), Label).Visible = False
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("lblEditGLDate"), Label).Visible = False

                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rtbInvNum"), RadTextBox).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateBilled"), RadDatePicker).Visible = True
                        TryCast(rgBills.MasterTableView.Items(0).FindControl("rdpDateDue"), RadDatePicker).Visible = True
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
                RadAjaxManager.GetCurrent(Me).Alert(TryCast(editItem.FindControl("rtbInvNum"), RadTextBox).Text + " - Invoice Number already exists.")
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            End If
        End If
    End Sub

    Protected Sub rgBills_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBills.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-00001") Then
                RadAjaxManager.GetCurrent(Me).Alert(TryCast(editItem.FindControl("rtbInvNum"), RadTextBox).Text + " - Invoice Number already exists.")
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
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
                RadAjaxManager.GetCurrent(Me).Alert(String.Format("Cannot delete the record - '{0}', since it has dependency", TryCast(dataItem.FindControl("lblInvNum"), Label).Text))
            Else
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
            End If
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInvoice(ByVal inv_num As String, ByVal pty_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retMsg As String
        Dim query As String = ""
        Dim daInv As New OracleDataAdapter
        Dim dtInv As New DataTable

        Try
            con.Open()
            query = "SELECT " & _
                            "bil_id" & _
                            ",TO_CHAR(date_billed,'MM/dd/yy') date_billed" & _
                            ",TO_CHAR(date_due,'MM/dd/yy') date_due" & _
                            ",po_num" & _
                            ",memo" & _
                            ",bil_pkg.bil_balance(bil_id,TRUNC(SYSDATE))  balance" & _
                        " FROM" & _
                            " bills" & _
                        " WHERE" & _
                            " pty_id=" & pty_id & " AND inv_num='" & inv_num & "'"

            cmd = New OracleCommand(query, con)
            daInv.SelectCommand = cmd
            daInv.Fill(dtInv)
            If dtInv.Rows.Count = 0 Then
                retMsg = "NOTEXISTS|Invoice number not exists. Please choose from the list." + inv_num
            Else
                retMsg = "SUCCESS|" + dtInv.Rows(0)("bil_id").ToString + "|" + Format(dtInv.Rows(0)("balance"), "0.00") + "|" + dtInv.Rows(0)("date_billed").ToString + "|" + dtInv.Rows(0)("date_due").ToString + "|" + dtInv.Rows(0)("po_num").ToString + "|" + dtInv.Rows(0)("memo").ToString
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
            Dim imgEdit As ImageButton = TryCast(item("EditCommandColumn").Controls(0), ImageButton)

            TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).Enabled = False
            If TryCast(e.Item.FindControl("lblMemoType"), Label).Text = "C" Then
                hfMemoType.Value = "C"
                TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).SelectedValue = "C"
            ElseIf TryCast(e.Item.FindControl("lblMemoType"), Label).Text = "D" Then
                hfMemoType.Value = "D"
                TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).SelectedValue = "D"
            Else
                TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).ClearSelection()
            End If

            ''To hide edit and delete button  while editing
            If rgBills.EditIndexes.Count > 0 Or rgBills.MasterTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("tdNextPrevRec"), HtmlTableCell).Visible = False
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(item("DeleteBills").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("tdAddBillRow"), HtmlTableCell).Visible = False
                DirectCast(cmdItem.FindControl("tdAddRecord"), HtmlTableCell).Style.Add("padding-left", "5px")

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRecord"), LinkButton)
                lnkinsBtn.Text = "Edit Bills: " + DataBinder.Eval(e.Item.DataItem, "INV_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(item("DeleteBills").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Bills - {0}?');", TryCast(item.FindControl("lblInvNum"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("tdAddBillRow"), HtmlTableCell).Visible = False
                DirectCast(cmdItem.FindControl("tdAddRecord"), HtmlTableCell).Style.Add("padding-left", "5px")
                TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).Enabled = True
                TryCast(cmdItem.FindControl("rblMemoType"), RadioButtonList).SelectedValue = "C"

                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRecord"), LinkButton)
                lnkinsBtn.Text = "Add Bills"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBills.MasterTableView.IsItemInserted Then    '' Insert
                Dim EditItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(EditItem("INV_NUM").FindControl("rtbInvNum"), RadTextBox).Focus()
                TryCast(EditItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 16
                TryCast(EditItem.FindControl("CancelButton"), ImageButton).TabIndex = 17
                TryCast(item.FindControl("rtbInvNum"), RadTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBills.MasterTableView.IsItemInserted Then    '' Update
                Dim EditItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(EditItem.FindControl("UpdateButton"), ImageButton).TabIndex = 16
                TryCast(EditItem.FindControl("CancelButton"), ImageButton).TabIndex = 17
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
                    End If

                Else
                    RadAjaxManager.GetCurrent(Me).Alert(returnMsg.Split("|")(1))
                End If
            End If
        End If
    End Sub

    Protected Sub edsBillDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBillDetails.Selecting
        If rgBillDetails.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("ACC_ID", "ACCOUNT.ACC_NUM")
        End If

        If rgBills.SelectedItems.Count = 0 Then
            e.DataSource.Where = "it.BIL_ID=0"
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.BIL_ID=" & rgBills.SelectedValue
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
                    Dim query As String = "SELECT nvl(max(line_num),0)+1 lineNum FROM bill_details WHERE bil_id = " & TryCast(rgBills.MasterTableView.Items(rgBills.SelectedIndexes(0)).FindControl("lblBilID"), Label).Text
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
    End Sub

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
                TryCast(dataItem("DeleteBillDtls").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this line num - {0}?');", TryCast(dataItem.FindControl("lblLineNum"), Label).Text)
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
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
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
                DirectCast(cmdItem.FindControl("tdibAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
                DirectCast(cmdItem.FindControl("tdlbAddNewRecord"), HtmlTableCell).Style.Add("display", "none")

                rgBillDetails.MasterTableView.GetColumn("DeleteBillDtls").Visible = False
            Else

                Dim cmdItem As GridCommandItem = DirectCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("tdibAddNewRecord"), HtmlTableCell).Style.Add("display", "")
                DirectCast(cmdItem.FindControl("tdlbAddNewRecord"), HtmlTableCell).Style.Add("display", "")

                rgBillDetails.MasterTableView.GetColumn("DeleteBillDtls").Visible = True
            End If
        Else
            rgBillDetails.Rebind()
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        Dim errMessVerbIns As String = ""
        Dim errMessVerbUpd As String = ""
        rgBillDetails.Columns(0).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillDetails.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBillDetails.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillDetails.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillDetails.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBillDetails.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBillDetails.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPayments.Columns(0).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPayments.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPayments.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPayments.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPayments.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPayments.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPayments.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPayments.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        If hfFilteringPayments.Value = "Yes" Then
            rgPayments.MasterTableView.CommandItemSettings.RefreshText = "Show Filter"
        Else
            rgPayments.MasterTableView.CommandItemSettings.RefreshText = "Hide Filter"
        End If
        rgBillDetails.DataBind()
        rgPayments.DataBind()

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
                RadAjaxManager.GetCurrent(Me).Alert(errInsert + errMessVerbIns + " not inserted. " + errUpdate + errMessVerbUpd + " not updated.")
            ElseIf countInsert > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert(errInsert + errMessVerbIns + " not inserted.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert(errUpdate + errMessVerbUpd + " not updated.")
            End If
        End If
        If countPayInsert = 1 Then
            errMessVerbIns = " is"
        ElseIf countPayInsert > 1 Then
            errMessVerbIns = " are"
        End If
        If countPayUpdate = 1 Then
            errMessVerbUpd = " is"
        ElseIf countPayUpdate > 1 Then
            errMessVerbUpd = " are"
        End If
        If countPayInsert > 0 Or countPayUpdate > 0 Then
            If countPayInsert > 0 And countPayUpdate > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("Invoice " + errPayInsert + errMessVerbIns + " not inserted. Invoice " + errPayUpdate + errMessVerbUpd + " not updated.")
            ElseIf countPayInsert > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("Invoice " + errPayInsert + errMessVerbIns + " not inserted.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Invoice " + errPayUpdate + errMessVerbUpd + " not updated.")
            End If
        End If
    End Sub

    Protected Sub edsPayments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayments.Selecting
        Dim bil_id As String
        If rgBills.SelectedValue is Nothing Then
            bil_id = 0
        Else
            bil_id = rgBills.SelectedValue.ToString
        End If
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.bil_id_applied_memo=" & bil_id
    End Sub

    Protected Sub rgPayments_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayments.DataBound
        TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("SaveChangesIcon"), Button).OnClientClick = String.Format("return PaymentsSave_Click(this);")
        TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("SaveChangesButton"), LinkButton).OnClientClick = String.Format("return PaymentsSave_Click(this);")
        TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("InitInsertButton"), LinkButton).OnClientClick = String.Format("return PaymentsInsert_Click(this);")
    End Sub

    Protected Sub rgPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayments.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues
            errInv = "'" + newValues("BILL1.INV_NUM").ToString + "'"
            If newValues("BIL_ID").ToString = "" Then
                If Not rlbInvInfo.FindItemByValue(newValues("BILL1.INV_NUM").ToString) Is Nothing Then
                    newValues("BIL_ID") = rlbInvInfo.FindItemByValue(newValues("BILL1.INV_NUM").ToString).Text.Split("|")(0)
                End If
            End If
            newValues.Remove("BILL1.PO_NUM")
            newValues.Remove("BILL1.DATE_BILLED")
            newValues.Remove("OPEN_AMOUNT")
            newValues.Remove("PO_NUM")
            newValues.Remove("BILL1.INV_NUM")
            newValues.Remove("BILL1.MEMO")
            newValues.Remove("BILL1.DATE_DUE")
            newValues("PYM_TYPE") = "V"
            newValues("BIL_ID_APPLIED_MEMO") = rgBills.SelectedValue
        End If
        If e.CommandName = "RebindGrid" And hfRefreshButton.Value = "Yes" Then
            hfRefreshButton.Value = "No"
            If hfFilteringPayments.Value = "Yes" Then
                rgPayments.AllowFilteringByColumn = True
                hfFilteringPayments.Value = "No"
            Else
                rgPayments.AllowFilteringByColumn = False
                rgPayments.MasterTableView.GetColumn("INV_NUM").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("MEMO").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("Date").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("Date_Billed").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("Date_Due").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("PO_NUM").CurrentFilterValue = ""
                rgPayments.MasterTableView.GetColumn("BILL_MEMO").CurrentFilterValue = ""
                hfFilteringPayments.Value = "Yes"
            End If
        End If
    End Sub

    Protected Sub lbShowFilter_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        If hfFiltering.Value = "Yes" Then
            rgBillDetails.AllowFilteringByColumn = True
            hfFiltering.Value = "No"
        Else
            rgBillDetails.AllowFilteringByColumn = False
            rgBillDetails.MasterTableView.GetColumn("LINE_NUM").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("ITEM_DESCRIPTION").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("QTY").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("PRICE").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("ACC_NUM").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("NAME").CurrentFilterValue = ""
            rgBillDetails.MasterTableView.GetColumn("MEMO").CurrentFilterValue = ""
            hfFiltering.Value = "Yes"
        End If
    End Sub

    Protected Sub lbShowFilter_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lbShowFilter As LinkButton = TryCast(sender, LinkButton)
        If hfFiltering.Value = "Yes" Then
            lbShowFilter.Text = "Show Filter"
        Else
            lbShowFilter.Text = "Hide Filter"
        End If
    End Sub

    Protected Sub rgPayments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim query As String = "SELECT bil_pkg.bil_balance(" & TryCast(e.Item.FindControl("lblBilID"), Label).Text & ",TRUNC(SYSDATE)) from dual"
                cmd = New OracleCommand(query, con)
                TryCast(e.Item.FindControl("lblOpenAmount"), Label).Text = Format(cmd.ExecuteScalar, "0.00")
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            
            TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("AddNewRecordButton"), Button).OnClientClick = String.Format("return PaymentsInsert_Click(this);")
            TryCast(dataItem("DeleteBillApp").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Application - {0}?');", TryCast(dataItem.FindControl("lblBill"), Label).Text)
        End If
    End Sub

    Protected Sub rgPayments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPayments.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.ToString.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgPayments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPayments.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If countPayInsert = 0 Then
                errPayInsert = errInv
            Else
                errPayInsert = errPayInsert + ", " + errInv
            End If
            countPayInsert = countPayInsert + 1
        End If
    End Sub

    Protected Sub rgPayments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPayments.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If countPayUpdate = 0 Then
                errPayUpdate = errInv
            Else
                errPayUpdate = errPayUpdate + ", " + errInv
            End If
            countPayUpdate = countPayUpdate + 1
        End If
    End Sub

    Protected Sub rgPayments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayments.PreRender
        TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RefreshButton"), Button).Visible = False
        TryCast(DirectCast(rgPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RebindGridButton"), LinkButton).OnClientClick = "return RebindGridButton_OnClientClick(this);"
    End Sub
End Class
