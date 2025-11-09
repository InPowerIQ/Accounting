'=====================================================================================
'' Purpose : To Print Checks
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucBankAccounts.ascx                          Balkis
''================================================================================================
'' Modification History :
''
''   Who                        When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                  09-Feb-2015            Initial
''
''  Karthik                 24-Aug-2015            Removed MyConnStr from sqldatasource.
''
''  Vignesh, Jone Selas N   08-Feb-2018            Revisit- To check basic functionalities.
''
''  Karthika R              21-Nov-2018            Rdf to Trdx Conversion and TrdxReport calling via New Webservice. 
''
''  Karthika R              08-Oct-2019            Added a hidden button and RefreshPrintChk.
''
''  Karthika R              25-Oct-2019            Enable Print Checks button in rbCheckReg_Click
''
'' Saranya A                23-Mar-2020            Change the datatype of oracleparameter from 'varchar' into 'char' for OrcleMigration 
''
'' Madan                    10-Jun-2020            Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Web.Services
Imports ReportsWS
Imports System.Web.Util.Transactions

Partial Class Payables_PrintChecks
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim wsAccounting As New wsAccounting
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsCheckRegister.ConnectionString = l_ConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            Session("connectionObject") = con
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

        TryCast(ucBankAccounts.FindControl("hfAllowInsert"), HiddenField).Value = False

        rgPayChkReport.DataSource = String.Empty
        rgPayChkReport.MasterTableView.IsItemInserted = True
        rgPayChkReport.MasterTableView.EditFormSettings.EditColumn.Visible = False

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("ucBankAccounts$rgBankAcc") Then
                If hfBnkAccID.Value <> 0 And hfBnkAccID.Value <> "" Then
                    Dim dr As OracleDataReader
                    con.ConnectionString = l_ConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    Try
                        con.Open()

                        Dim query As String = " SELECT " & _
                                                    " next_check " & _
                                                    " , ckr_batch_seq.nextval	next_batch " & _
                                               " FROM " & _
                                                         " ( " & _
                                                                 " SELECT " & _
                                                                          " NVL(max(cr.doc_num) + 1,1) next_check " & _
                                                                  " FROM " & _
                                                                          " chk_regs	cr " & _
                                                                  " WHERE " & _
                                                                    " cr.bnk_acc_id = " & hfBnkAccID.Value & _
                                                                    " AND cr.ckr_type = 'V' " & _
                                                         " )"
                        cmd = New OracleCommand(query, con)
                        dr = cmd.ExecuteReader()
                        If dr.HasRows Then
                            dr.Read()
                            TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text = dr("next_check").ToString
                            TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text = dr("next_batch").ToString
                        End If
                        dr.Close()
                    Catch ex As Exception
                        RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                        cmd.Dispose()
                        con.Close()
                    Finally
                        cmd.Dispose()
                        con.Close()
                    End Try
                    rgCheckRegister.Rebind()
                Else
                    TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text = ""
                    TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text = ""
                End If
            End If
        End If

        If hfBnkAccID.Value = "" Or hfBnkAccID.Value = "0" Then
            ClearFilterExpression(rgCheckRegister)
            rgCheckRegister.AllowFilteringByColumn = False
        End If

    End Sub

    '' Modified By Vignesh Babu S S, Jone Selas N on 02-Feb-2018 for Batch Update and Print Report
    Protected Sub rbPrintChecks_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Update_Print_Checks("PRINT_CHECKS")
        TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rbPrintChecks"), RadButton).Enabled = False

        If lblErrorMsg.Text = "" Then
            hfGenReport.Value = TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text
        End If

        For Each item As GridDataItem In rgCheckRegister.MasterTableView.Items
            If TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Checked = True Then
                TryCast(item.FindControl("lblBatch"), Label).Text = TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text
            End If

            TryCast(item, GridDataItem).Selected = False
            TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Enabled = False
            TryCast(item.FindControl("cbVoidReIssue"), CheckBox).Enabled = True

            If TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Checked Then
                If TryCast(item.FindControl("lblDocNum"), Label).Text = "" Then
                    TryCast(item.FindControl("lblDocNum"), Label).Text = TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text
                    TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text = Convert.ToInt32(TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text) + 1
                End If
                TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Checked = False
            End If
        Next
    End Sub

    Protected Sub rbPreNxtChkBtch_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        For Each item As GridDataItem In rgCheckRegister.MasterTableView.Items
            TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Enabled = True
            TryCast(item, GridDataItem).Selected = True
            TryCast(item.FindControl("cbVoidReIssue"), CheckBox).Enabled = False
        Next

        TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rbPrintChecks"), RadButton).Enabled = True

        Dim dr As OracleDataReader
        con.ConnectionString = l_ConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            Dim query As String = " SELECT " & _
                                        " next_check " & _
                                        " , ckr_batch_seq.nextval	next_batch " & _
                                   " FROM " & _
                                             " ( " & _
                                                     " SELECT " & _
                                                              " NVL(max(cr.doc_num) + 1,1) next_check " & _
                                                      " FROM " & _
                                                              " chk_regs	cr " & _
                                                      " WHERE " & _
                                                        " cr.bnk_acc_id = " & hfBnkAccID.Value & _
                                                        " AND cr.ckr_type = 'V' " & _
                                             " )"
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader()
            If dr.HasRows Then
                dr.Read()
                TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text = dr("next_check").ToString
                TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text = dr("next_batch").ToString
            End If
            dr.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        hfAllowSave.Value = "Y"
        rgCheckRegister.Rebind()
    End Sub

    Protected Sub rgCheckRegister_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCheckRegister.ItemDataBound
        If TypeOf e.Item Is GridHeaderItem Then
            Dim item As GridHeaderItem = TryCast(e.Item, GridHeaderItem)
            TryCast(TryCast(e.Item, GridHeaderItem)("PrintChks").Controls(0), CheckBox).Visible = False
            Dim lbl As New Label()
            lbl.ID = "lblPrint"
            lbl.Text = "Print?"
            item("PrintChks").Controls.Add(lbl)
        End If

        If TypeOf e.Item Is GridDataItem Then
            e.Item.Selected = True
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            TryCast(item.FindControl("cbVoidReIssue"), CheckBox).Enabled = False
        End If
    End Sub

    'To get cash account ID
    <WebMethod()>
    Public Shared Function GetCashAccID(ByVal bnkAccCode As String) As String
        Dim result As String = "SUCCESS|"
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString

        con.ConnectionString = l_ConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = "SELECT accnt.named_account('CASH','" & bnkAccCode & "') FROM dual"
            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        Update_Print_Checks("SAVE")
    End Sub

    Protected Sub Update_Print_Checks(ByVal mode As String)

        Dim docNumCount As Int32 = 0
        For Each item As GridDataItem In rgCheckRegister.MasterTableView.Items
            If TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Checked = True Or TryCast(item.FindControl("cbVoidReIssue"), CheckBox).Checked = True Then

                If Session("connectionObject").ToString = "Oracle.DataAccess.Client.OracleConnection" Then
                    If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                        Session("connectionObject").Open()
                        Session("transObject") = Session("connectionObject").BeginTransaction()
                    End If
                End If

                Try
                    cmd = New OracleCommand("ACC_PKG.PRINT_CHECKS", Session("connectionObject"))
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_CKR_ID", OracleDbType.Int64, 10).Value = item("ckr_id").Text
                    cmd.Parameters.Add("P_VOID_OR_REUSE", OracleDbType.Varchar2, 1).Value = If(TryCast(item.FindControl("cbVoidReIssue"), CheckBox).Checked, "Y", "N")
                    cmd.Parameters.Add("P_MEMO", OracleDbType.Varchar2, 40).Value = TryCast(item.FindControl("rtbMemo"), RadTextBox).Text
                    cmd.Parameters.Add("P_BNK_ACC_ID", OracleDbType.Int64, 10).Value = hfBnkAccID.Value
                    cmd.Parameters.Add("P_CASH_ACC_ID", OracleDbType.Int64, 10).Value = hfCashAccID.Value
                    cmd.Parameters.Add("P_BATCH_NUM", OracleDbType.Int64, 10).Value = TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text
                    cmd.Parameters.Add("P_DOC_NUM", OracleDbType.Int64, 10).Value = Convert.ToInt32(TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text) + docNumCount
                    cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2).Value = mode
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 4000)
                    ErrMsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.Transaction = Session("transObject")
                    cmd.ExecuteNonQuery()

                    ErrMsg.Value = ErrMsg.Value.ToString
                    If ErrMsg.Value.ToString <> "SUCCESS" Then
                        If ErrMsg.Value = "CHK_AMT_NOT_MATCH_PAID_AMT" Then
                            TryCast(TryCast(item, GridDataItem)("PrintChks").Controls(0), CheckBox).Checked = True
                            RadAjaxManager.GetCurrent(Me).Alert("AP_CHK.POST: CheckBox Amount <> Sum of Payment Amount.")
                        Else
                            RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value)
                        End If

                        lblErrorMsg.Text = ErrMsg.Value
                        Exit For

                    Else
                        lblErrorMsg.Text = ""
                        docNumCount = docNumCount + 1

                        If mode = "SAVE" Then
                            TryCast(item.FindControl("lblAmtChk"), Label).Text = "$.00"
                            TryCast(item.FindControl("lblBatch"), Label).Text = ""
                        End If
                    End If

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                    cmd.Dispose()

                Finally
                    cmd.Dispose()
                End Try
            End If
        Next

        If lblErrorMsg.Text <> "" Then
            Session("transObject").Rollback()
            Session("connectionObject").Close()
        Else
            Session("transObject").Commit()
            Session("connectionObject").Close()

            If mode = "SAVE" Then
                hfAllowSave.Value = "N"
            Else
                hfAllowSave.Value = "Y"
            End If
        End If
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbNxtChkNum"), RadNumericTextBox).Text = ""
        TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rntbChkBatch"), RadNumericTextBox).Text = ""
    End Sub

    '' Modified By Vignesh Babu.S.S, Jone Selas N 02-Feb-2018 -- Begin
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgCheckRegister.MasterTableView.GetColumn("ckr_date").CurrentFilterValue = "" Then
            rgCheckRegister.MasterTableView.GetColumn("ckr_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgCheckRegister.MasterTableView.GetColumn("pty_name").CurrentFilterValue = "" Then
            rgCheckRegister.MasterTableView.GetColumn("pty_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCheckRegister.MasterTableView.GetColumn("amount_chk").CurrentFilterValue = "" Then
            rgCheckRegister.MasterTableView.GetColumn("amount_chk").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgCheckRegister.MasterTableView.GetColumn("memo").CurrentFilterValue = "" Then
            rgCheckRegister.MasterTableView.GetColumn("memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    '' Added By Karthika R On 11-21-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPrintChecksReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "APPayChk", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsAccounting.ShowBlobDirFile(hfparam.Value)
    End Sub

    Private Sub rgCheckRegister_ItemCommand(ByVal sender As Object, ByVal e As GridCommandEventArgs) Handles rgCheckRegister.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCheckRegister.AllowFilteringByColumn = True
            rgCheckRegister.Rebind()
        ElseIf e.CommandName = "HideFilter" Then
            ClearFilterExpression(rgCheckRegister)
            rgCheckRegister.AllowFilteringByColumn = False
            rgCheckRegister.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCheckRegister)
            rgCheckRegister.Rebind()
        ElseIf e.CommandName = "RebindGrid" Then
            rgCheckRegister.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each gridCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf gridCol Is GridTemplateColumn Then
                Dim gridTemCol As GridTemplateColumn = TryCast(gridCol, GridTemplateColumn)
                gridTemCol.CurrentFilterValue = String.Empty
            ElseIf TypeOf gridCol Is GridBoundColumn Then
                Dim gridBoundCol As GridBoundColumn = TryCast(gridCol, GridBoundColumn)
                gridBoundCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Private Sub rgCheckRegister_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgCheckRegister.PreRender
        If rgCheckRegister.AllowFilteringByColumn Then
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "HideFilter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).ToolTip = "Hide Filter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = True
        ElseIf Not rgCheckRegister.AllowFilteringByColumn Then
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).ToolTip = "Show Filter"
            TryCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    '' Modified By Vignesh Babu.S.S, Jone Selas N 02-Feb-2018 -- End
    Private Sub rbCheckReg_Click(sender As Object, e As EventArgs) Handles rbCheckReg.Click
        rgCheckRegister.Rebind()
        TryCast(rgPayChkReport.MasterTableView.GetInsertItem.FindControl("rbPrintChecks"), RadButton).Enabled = True
    End Sub
End Class
