'=====================================================================================
'' Purpose : Check Register
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucPartySearch.ascx                       Balkis
'' ucBankAccounts.ascx                      Balkis
'' ucAccounts.ascx                          Balkis
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi,               27-Mar-2014           Initial.
''  Balkis
''
''  Karthik               14-Aug-2015           Added paging to restrict fetching all records in checks grid.
''
''  Karthik               27-Aug-2015           Added filter condition as mandatory to fetch records in checks grid and removed paging.
''
''  Karthik               23-Sep-2015           Changed tabindex for controls, restricted enter key in datepicker, added properties to combobox.
''
''  Balkis                06-Oct-2015           Disintegrate Model.         
''
''  Karthik               22-Oct-2015           Fixed issue with validation while saving, added RoundNum function.
''
''  Vijaya Vaishnavi.J.M  01-May-2017           Added Datepicker in filter for CHR_DATE and GL_DATE
''
''  Jone Selas N          22-May-2017           For allowing the decimal points in rgChkReg filters.
''
''  Karthik               19-Sep-2017           Fixed issue with exception handling in rgChkReg grid.
''
''  Ramsekar.K            21-Jan-2019           Fixed scrolling issue.  
''
''  Kiruthiga S           13-Jun-2019           RDF to TRDX conversion and To call a TRDX report via new new webservice call
''
''  Karthika R            08-Aug-2019           RDF to TRDX conversion for APPayChk report
''
''  Ramsekar K            07-Nov-2019           Added Account Name column and remove Alt Account.  

''  Praveen Kumar S       19-Nov-2019           To add ExportToPdf and ExportToExcel button.
''
'' Jone Selas N           23-Mar-2020           Change the datatype of oracleparameter from 'varchar' into 'char' - To fix the issue - Cut off varchar output oracle parameter in odac 12.2
''
'' Jone Selas N           15-Apr-2020           Oracle DataAccess changes.
''==========================================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class General_Ledger_CheckRegister
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_wsAccounting As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport
    Dim errGLS As String = ""
    Dim errInsert As String = ""
    Dim errUpdate As String = ""
    Dim countInsert As Int32 = 0
    Dim countUpdate As Int32 = 0
    Dim ckr_ID As String = ""
    Dim chkRegExcpMess As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        edsChkRegister.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralLedger")
        edsGLS.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralLedger")
        TryCast(ucBankAccounts.FindControl("hfAllowInsert"), HiddenField).Value = "False"


        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("ucBankAccounts$rgBankAcc") Then
                rgChkReg.Rebind()
            End If
        End If

        chkRegExcpMess = ""
        If Not Page.IsPostBack Then
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If
    End Sub

    Protected Sub rgChkReg_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkReg.ItemCommand
        If e.CommandName = "RowClick" Then
            rgGLS.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            hfInsertUpdate.Value = "Insert"
            rgChkReg.MasterTableView.ClearSelectedItems()
            rgGLS.Rebind()
            hfPtyID.Value = ""
        End If

        If e.CommandName = "Edit" Then
            hfInsertUpdate.Value = "Update"
            hfPtyID.Value = rgChkReg.MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("PTY_ID")
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Or e.CommandName = "RebindGrid" Then
            rgChkReg.MasterTableView.GetColumn("ChkRegEditCommandColumn").Display = False
            rgChkReg.ClientSettings.Selecting.AllowRowSelect = False
            rgChkReg.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgChkReg.MasterTableView.GetColumn("ChkRegEditCommandColumn").Display = True
            rgChkReg.ClientSettings.Selecting.AllowRowSelect = True
            rgChkReg.ClientSettings.EnablePostBackOnRowClick = True
            hfInsertUpdate.Value = ""
        End If

        If e.CommandName = "Filter" Then
            rgChkReg.MasterTableView.GetColumn("ChkRegEditCommandColumn").Display = False
            hfCkrId.Value = ""
        End If

        If e.CommandName = "PerformInsert" Then
            hfInsertUpdate.Value = "Insert"
        End If
        If e.CommandName = "Update" Then
            hfInsertUpdate.Value = "Update"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ckr_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CKR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ckr_ID = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgChkReg.ClientSettings.Scrolling.FrozenColumnsCount = 6
            rgChkReg.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "Update" Or e.CommandName = "PerformInsert" Then
            rgChkReg.MasterTableView.GetColumn("CKR_DATE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("CKR_TYPE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("DOC_NUM").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("AMOUNT_CHK").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("AMOUNT_DEP").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("MEMO").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("PartyID").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("NAME").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ADDRESS").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("CITY").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("STATE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ZIP").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ZIP_EXT").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("VoidChk").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.FilterExpression = ""
        End If
        If e.CommandName = "RebindGrid" And hfRefreshButtonChkReg.Value = "Yes" Then
            hfRefreshButtonChkReg.Value = "No"
            rgChkReg.MasterTableView.GetColumn("CKR_TYPE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("DOC_NUM").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("AMOUNT_CHK").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("AMOUNT_DEP").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("MEMO").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("PartyID").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("NAME").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ADDRESS").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("CITY").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("STATE").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ZIP").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("ZIP_EXT").CurrentFilterValue = ""
            rgChkReg.MasterTableView.GetColumn("VoidChk").CurrentFilterValue = ""
            hfCkrDate.Value = ""
            hfglDate.Value = ""
            rgChkReg.MasterTableView.FilterExpression = ""
            hfCkrId.Value = ""
        End If

        If e.CommandName <> "RowClick" Then
            If TypeOf e.Item Is GridFilteringItem Then
                If TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilCkrDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                    hfCkrDate.Value = ""
                    hfCkrDate.Value = TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilCkrDate"), RadDatePicker).SelectedDate
                End If
                If TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilGLDate"), RadDatePicker).SelectedDate IsNot Nothing Then
                    hfglDate.Value = ""
                    hfglDate.Value = TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilGLDate"), RadDatePicker).SelectedDate
                End If
            End If
        End If

    End Sub
    'Commented by Jone Selas 

    'Protected Sub rgChkReg_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgChkReg.ItemCreated
    '    If TypeOf e.Item Is GridFilteringItem Then
    '        Dim item As GridFilteringItem = TryCast(e.Item, GridFilteringItem)

    '        Dim DOC_NUM As TextBox = TryCast(item("DOC_NUM").Controls(0), TextBox)
    '        DOC_NUM.Attributes.Add("onkeypress", "return isNumericKey(event);")

    '        Dim AMOUNT_CHK As TextBox = TryCast(item("AMOUNT_CHK").Controls(0), TextBox)
    '        AMOUNT_CHK.Attributes.Add("onkeypress", "return isNumericKey(event);")

    '        Dim AMOUNT_DEP As TextBox = TryCast(item("AMOUNT_DEP").Controls(0), TextBox)
    '        AMOUNT_DEP.Attributes.Add("onkeypress", "return isNumericKey(event);")

    '    End If
    'End Sub

    Protected Sub rgChkReg_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgChkReg.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgChkReg.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(item("ChkRegEditCommandColumn").Controls(0), ImageButton)

            ''To hide edit and delete button  while editing
            If rgChkReg.EditIndexes.Count > 0 Or rgChkReg.MasterTableView.IsItemInserted Then
                rgChkReg.MasterTableView.GetColumn("CreateGLS").Visible = True
                rgChkReg.MasterTableView.GetColumn("Print").Visible = False
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            Else
                rgChkReg.MasterTableView.GetColumn("CreateGLS").Visible = False
                rgChkReg.MasterTableView.GetColumn("Print").Visible = True
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgChkReg.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                linkinsBtn.Text = "Edit Check Register : " + Format(DataBinder.Eval(e.Item.DataItem, "CKR_DATE"), "MM/dd/yyyy").ToString
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgChkReg.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Check register "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''Set default date ckr date and GL date and validation for GL date
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
            If rgChkReg.EditIndexes.Count = 0 Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbAmtChk"), RadNumericTextBox).Value = String.Format("{0:C}", 0)
                TryCast(item.FindControl("rtbAmtDep"), RadNumericTextBox).Value = String.Format("{0:C}", 0)

                Dim result As String = l_wsAccounting.ValidateGLDate(Format(Date.Today, "dd-MMM-yyyy"))
                If result.Split("|")(0) = "SUCCESS" Then
                    If (result.Split("|")(1) <> "") Then
                        RadAjaxManager.GetCurrent(Me).Alert(result.Split("|")(1))
                    Else
                        TryCast(item.FindControl("rdpCkrDate"), RadDatePicker).SelectedDate = Format(Date.Today, "MM/dd/yy")
                        TryCast(item.FindControl("rdpGLDate"), RadDatePicker).SelectedDate = Format(Date.Today, "MM/dd/yy")
                    End If
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(result.Split("|")(1))
                End If
            End If
        End If

        If TypeOf e.Item Is GridFilteringItem Then
            If hfCkrDate.Value <> "" Then
                TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilCkrDate"), RadDatePicker).SelectedDate = hfCkrDate.Value
            End If
            If hfglDate.Value <> "" Then
                TryCast(rgChkReg.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rdpFilGLDate"), RadDatePicker).SelectedDate = hfglDate.Value
            End If
        End If

    End Sub

    Protected Sub rgChkReg_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgChkReg.ItemInserted
        If Not e.Exception Is Nothing Then
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            chkRegExcpMess = e.Exception.InnerException.Message.Replace("""", "'")
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgChkReg_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgChkReg.ItemUpdated
        If Not e.Exception Is Nothing Then
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            chkRegExcpMess = e.Exception.InnerException.Message.Replace("""", "'")
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub rgChkReg_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgChkReg.PreRender
        If ckr_ID = "" Then
            If rgChkReg.MasterTableView.Items.Count <> 0 And rgChkReg.SelectedIndexes.Count = 0 And rgChkReg.EditIndexes.Count = 0 And Not rgChkReg.MasterTableView.IsItemInserted Then
                rgChkReg.SelectedIndexes.Add(0)
                rgChkReg.MasterTableView.Items(0).Selected = True
                rgChkReg.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgGLS.Rebind()
            End If

        Else
            If rgChkReg.MasterTableView.FindItemByKeyValue("CKR_ID", Convert.ToInt32(ckr_ID)) IsNot Nothing Then
                rgChkReg.MasterTableView.FindItemByKeyValue("CKR_ID", Convert.ToInt32(ckr_ID)).Selected = True
            End If
            rgGLS.Rebind()
        End If

        If rgChkReg.EditItems.Count <> 0 Then
            rgChkReg.SelectedIndexes.Add(rgChkReg.EditItems.Item(0).ItemIndex)
            rgChkReg.MasterTableView.Items(rgChkReg.EditItems.Item(0).ItemIndex).Selected = True
            rgGLS.Rebind()
        End If

        If rgChkReg.EditIndexes.Count = 1 Then
            rgChkReg.ClientSettings.Selecting.AllowRowSelect = False
            rgChkReg.ClientSettings.EnablePostBackOnRowClick = False
        End If
        rgChkReg.MasterTableView.CommandItemSettings.RefreshText = "Clear Filter"
        TryCast(DirectCast(rgChkReg.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RebindGridButton"), LinkButton).OnClientClick = "return RebindGridButtonChkReg_OnClientClick(this);"
        TryCast(DirectCast(rgChkReg.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RefreshButton"), Button).ToolTip = "Refresh"
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rgChkReg.MasterTableView.GetColumn("ChkRegEditCommandColumn").Display = True
        If (rgChkReg.MasterTableView.GetSelectedItems.Length > 0) Then
            ckr_ID = rgChkReg.MasterTableView.Items(rgChkReg.SelectedItems(0).ItemIndex).GetDataKeyValue("CKR_ID")
        End If
        rgChkReg.MasterTableView.IsItemInserted = False
        rgChkReg.ClientSettings.Scrolling.FrozenColumnsCount = 6
        rgChkReg.ClientSettings.Scrolling.ScrollLeft = True
        rgChkReg.MasterTableView.ClearEditItems()
        rgChkReg.DataBind()
        rgGLS.MasterTableView.IsItemInserted = False
        rgGLS.MasterTableView.ClearEditItems()
        rgGLS.DataBind()
    End Sub

    Protected Sub edsChkRegister_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsChkRegister.Inserting
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
        Else
            If TryCast(e.Entity, GLedger.CHK_REGS).PTY_ID = 0 Then
                TryCast(e.Entity, GLedger.CHK_REGS).PTY_ID = Nothing
            End If
        End If
    End Sub

    Protected Sub edsChkRegister_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsChkRegister.Inserted
        If Not e.Exception Is Nothing Then
            'e.ExceptionHandled = True
        Else
            ckr_ID = TryCast(e.Entity, GLedger.CHK_REGS).CKR_ID
            If hfCkrId.Value = "" Then
                hfCkrId.Value = ckr_ID
            Else
                hfCkrId.Value = hfCkrId.Value + "," + ckr_ID
            End If
            edsGLS.InsertParameters("CKR_ID").DefaultValue = TryCast(e.Entity, GLedger.CHK_REGS).CKR_ID
            edsGLS.InsertParameters("GL_DATE").DefaultValue = TryCast(e.Entity, GLedger.CHK_REGS).GL_DATE
        End If
    End Sub

    Protected Sub rgGLS_BatchEditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgGLS.BatchEditCommand
        If hfInsertUpdate.Value = "" Then
            edsGLS.InsertParameters("CKR_ID").DefaultValue = rgChkReg.MasterTableView.Items(rgChkReg.SelectedItems(0).ItemIndex).GetDataKeyValue("CKR_ID")
            edsGLS.InsertParameters("GL_DATE").DefaultValue = rgChkReg.MasterTableView.Items(rgChkReg.SelectedItems(0).ItemIndex).GetDataKeyValue("GL_DATE")
            If (rgChkReg.MasterTableView.GetSelectedItems.Length > 0) Then
                ckr_ID = rgChkReg.MasterTableView.Items(rgChkReg.SelectedItems(0).ItemIndex).GetDataKeyValue("CKR_ID")
            End If
        Else

            For Each item As GridEditableItem In rgChkReg.MasterTableView.GetItems(GridItemType.EditItem)
                If hfInsertUpdate.Value = "Insert" Then
                    edsChkRegister.InsertParameters("CKR_TYPE").DefaultValue = TryCast(item.FindControl("rcbCkrType"), RadComboBox).SelectedValue
                    item.FireCommandEvent("PerformInsert", String.Empty)
                End If

                If hfInsertUpdate.Value = "Update" Then
                    If rgChkReg.MasterTableView.IsItemInserted = False Then
                        edsChkRegister.UpdateParameters("CKR_TYPE").DefaultValue = TryCast(item.FindControl("lblEditCkrTypeValue"), Label).Text
                        item.FireCommandEvent("Update", String.Empty)
                    End If
                End If
            Next
        End If
    End Sub

    'To check duplicate doc num exists
    <WebMethod()>
    Public Shared Function ChkDupDocNum(ByVal docNum As String, ByVal bnkAccID As String) As String
        Dim result As String = "SUCCESS|"
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString

        con.ConnectionString = l_ConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = "SELECT count(*) FROM chk_regs WHERE doc_num = " & docNum & " AND bnk_acc_id = " & bnkAccID
            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod()>
    Public Shared Function ManageVoid(ByVal ckrID As String, ByVal cashAccID As String, ByVal AmtDep As String, ByVal AmtChk As String) As String
        Dim result As String = "SUCCESS|"
        Dim l_ap_cnt As Int32 = 0
        Dim l_ar_cnt As Int32 = 0
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString

        con.ConnectionString = l_ConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = "SELECT count(*) FROM payments p WHERE p.ckr_id=" & ckrID
            cmd = New OracleCommand(query, con)
            l_ap_cnt = cmd.ExecuteScalar

        Catch ex As Exception
            result = "ERROR|" + "Problem in getting count of payments for this check."
            cmd.Dispose()
            con.Close()
            Return result

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Try
            con.Open()
            Dim query As String = "SELECT count(*) FROM receipts r WHERE r.ckr_id=" & ckrID
            cmd = New OracleCommand(query, con)
            l_ar_cnt = cmd.ExecuteScalar

        Catch ex As Exception
            result = "ERROR|Problem in getting count of receipts for this check."
            cmd.Dispose()
            con.Close()
            Return result
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If l_ap_cnt > 0 Then
            result = "ERROR|To re-create this check use 'Enter Payments' OR to never pay the invoice(s) on this check by creating a Credit Memo."

        ElseIf l_ar_cnt > 0 Then
            result = "ERROR|To re-create this deposit use 'Deposit Slip'"
        End If

        If result.Split("|")(0) = "SUCCESS" Then
            Dim ErrMsg As New OracleParameter
            Try
                con.Open()

                Dim cmdStr As String = " DECLARE " &
                                                 " l_db	NUMBER ; " &
                                                 " l_cr	NUMBER ; " &
                                                 " l_cnt	NUMBER ; " &
                                                 " l_net	NUMBER ; " &
                                        " BEGIN " &
                                                 " BEGIN " &
                                                          " ckr_pkg.ckr_void ( " &
                                                                                " p_ckr_id         	=> :P_CKR_ID " &
                                                                                " , p_gl_Date        	=> TRUNC(SYSDATE) " &
                                                                                " , p_reissue_check	=> 'N'  /* -- No re-issue*/ " &
                                                                            " ); " &
                                                 " EXCEPTION " &
                                                          " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Failed in Voiding the Check - ' || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                                            " RETURN ; " &
                                                 " END ; " &
                                                 " /* Check debits vs credits */ " &
                                                 " SELECT   " &
                                                                " NVL(SUM(amount_db), 0) " &
                                                                " , NVL(SUM(amount_cr), 0) " &
                                                                " , COUNT(*) " &
                                             " INTO " &
                                                          " l_db " &
                                                          " , l_cr " &
                                                          " , l_cnt " &
                                               " FROM " &
                                                          " gls " &
                                               " WHERE " &
                                                          " ckr_id = :P_CKR_ID ; " &
                                                " IF l_db <> l_cr THEN " &
                                                        " :P_MESSAGE := 'CKR_PKG.CKR_GLS_VALID: Debits do not match Credits for CKR_ID ( ' || :P_CKR_ID || ' )' ; " &
                                                        " ROLLBACK ; " &
                                                        " RETURN ; " &
                                                 " ELSIF l_cnt = 0 AND (NVL(:P_CKR_AMOUNT_DEP, 0) <> 0 OR NVL(:P_CKR_AMOUNT_CHK, 0) <> 0) THEN " &
                                                        " :P_MESSAGE := 'CKR_PKG.CKR_GLS_VALID: No GLS found for CKR_ID ( ' || :P_CKR_ID || ' ) ' ; " &
                                                        " ROLLBACK ; " &
                                                        " RETURN ; " &
                                                 " END IF ; " &
                                                 " /* Check GL Transaction is balanced */ " &
                                                 " SELECT  " &
                                                          " NVL(SUM(amount_db - amount_cr), 0) " &
                                                 " INTO  " &
                                                          " l_net " &
                                                 " FROM   " &
                                                          " gls " &
                                                 " WHERE   " &
                                                          " ckr_id = :P_CKR_ID " &
                                                          " and  acc_id = :P_CASH_ACC_ID ; " &
                                                 " IF l_net <> NVL(:P_CKR_AMOUNT_DEP, 0) - NVL(:P_CKR_AMOUNT_CHK, 0) THEN " &
                                                        " :P_MESSAGE := 'CKR_PKG.CKR_GLS_VALID: Net GL Cash transactions not balanced for CKR_ID ( ' || :P_CKR_ID || ' )' ; " &
                                                        " ROLLBACK ; " &
                                                        " RETURN ; " &
                                                 " END IF ; " &
                                                 " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                                     " WHEN OTHERS THEN " &
                                                     " ROLLBACK ; " &
                                                     " :P_MESSAGE := 'Problem in Voiding Checks - ' || SQLERRM ; " &
                                        " END ; "

                cmd = New OracleCommand(cmdStr, con)
                cmd.CommandType = CommandType.Text
                cmd.Parameters.Add("P_CKR_ID", OracleDbType.Int64, 10).Value = ckrID
                cmd.Parameters.Add("P_CASH_ACC_ID", OracleDbType.Int64, 10).Value = cashAccID
                cmd.Parameters.Add("P_CKR_AMOUNT_DEP", OracleDbType.Int64).Value = 0
                cmd.Parameters.Add("P_CKR_AMOUNT_CHK", OracleDbType.Int64).Value = 0
                ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                If ErrMsg.Value <> "SUCCESS" Then
                    result = "ERROR|" + ErrMsg.Value.ToString
                End If
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return result
    End Function

    <WebMethod()>
    Public Shared Function GLSCount(ByVal ckrID As String) As String
        Dim result As String = "SUCCESS|"
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString

        con.ConnectionString = l_ConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = "SELECT count(*) FROM gls WHERE ckr_id = " & ckrID
            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rgGLS_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGLS.ItemCommand

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("ACCOUNT.NAME")
            If newValues("ACC_ID").ToString = "" Then
                newValues("ACC_ID") = hfAccID.Value
                hfAccID.Value = ""
            End If
            errGLS = "'" + newValues("ACC_ID").ToString + "'"
        End If

        If e.CommandName = "RebindGrid" And hfRefreshButton.Value = "Yes" Then
            hfRefreshButton.Value = "No"
            If hfFiltering.Value = "Yes" Then
                rgGLS.AllowFilteringByColumn = True
                hfFiltering.Value = "No"
            Else
                rgGLS.AllowFilteringByColumn = False
                rgGLS.MasterTableView.GetColumn("ACC_ID").CurrentFilterValue = ""
                rgGLS.MasterTableView.GetColumn("ACCOUNT.NAME").CurrentFilterValue = ""
                rgGLS.MasterTableView.GetColumn("ALT_ACCNT").CurrentFilterValue = ""
                rgGLS.MasterTableView.GetColumn("AMOUNT_DB").CurrentFilterValue = ""
                rgGLS.MasterTableView.GetColumn("AMOUNT_CR").CurrentFilterValue = ""
                rgGLS.MasterTableView.GetColumn("MEMO").CurrentFilterValue = ""
                hfFiltering.Value = "Yes"
            End If
        End If

        'Added by Praveen Kumar S on 19-Nov-2019, To export Excel and Pdf
        If e.CommandName = "ExportToExcel" Then
            rgGLS.AllowSorting = False
            rgGLS.ExportSettings.FileName = "CheckRegister_" + Format(DateTime.Now, "MMddyyyyhhmmss")
            rgGLS.MasterTableView.AlternatingItemStyle.BackColor = Drawing.Color.White
            rgGLS.MasterTableView.GetColumn("ALT_ACCNT").Visible = False
            rgGLS.MasterTableView.GetColumn("HIDDEN_ACC_ID").Visible = False
            If rgGLS.MasterTableView.Items.Count = 0 Then
                RadAjaxManager.GetCurrent(Page).Alert("No data to export.")
                e.Canceled = True
            Else
                rgGLS.MasterTableView.ExportToExcel()
                rgGLS.ExportSettings.ExportOnlyData = True
                rgGLS.Rebind()
            End If
        End If

        If e.CommandName = "ExportToPdf" Then
            rgGLS.AllowSorting = False
            rgGLS.ExportSettings.FileName = "CheckRegister_" + Format(DateTime.Now, "MMddyyyyhhmmss")
            rgGLS.MasterTableView.GetColumn("ALT_ACCNT").Visible = False
            rgGLS.MasterTableView.GetColumn("HIDDEN_ACC_ID").Visible = False
            rgGLS.MasterTableView.GetColumn("ACC_ID").HeaderStyle.Width = "120"
            rgGLS.MasterTableView.GetColumn("ACC_ID").ItemStyle.Width = "120"
            rgGLS.MasterTableView.GetColumn("AMOUNT_DB").HeaderStyle.Width = "120"
            rgGLS.MasterTableView.GetColumn("AMOUNT_DB").ItemStyle.Width = "120"
            rgGLS.MasterTableView.GetColumn("AMOUNT_CR").HeaderStyle.Width = "120"
            rgGLS.MasterTableView.GetColumn("AMOUNT_CR").ItemStyle.Width = "120"
            If rgGLS.MasterTableView.Items.Count = 0 Then
                RadAjaxManager.GetCurrent(Page).Alert("No data to export.")
                e.Canceled = True
            Else
                rgGLS.MasterTableView.ExportToPdf()
                rgGLS.ExportSettings.ExportOnlyData = True
                rgGLS.Rebind()
            End If
        End If
    End Sub

    Protected Sub rgGLS_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGLS.ItemDataBound
        If rgGLS.IsExporting = False Then
            Dim cmdItem As GridCommandItem = DirectCast(rgGLS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("SaveChangesIcon"), Button).Style.Add("display", "none")
            DirectCast(cmdItem.FindControl("SaveChangesButton"), LinkButton).Style.Add("display", "none")

            If TypeOf e.Item Is GridDataItem Then
                Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
                TryCast(DirectCast(rgGLS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("InitInsertButton"), LinkButton).OnClientClick = String.Format("return GLSInsert_Click(this);")
                TryCast(DirectCast(rgGLS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("AddNewRecordButton"), Button).OnClientClick = String.Format("return GLSInsert_Click(this);")

                If e.Item.OwnerTableView.IsItemInserted = False Then
                    TryCast(dataItem("DeleteGLS").Controls(0), ImageButton).Visible = False
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        Dim errMessVerbIns As String = ""
        Dim errMessVerbUpd As String = ""
        If rgChkReg.Columns(3).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChkReg.Columns(4).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(5).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChkReg.Columns(6).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChkReg.Columns(7).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChkReg.Columns(8).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(9).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(10).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(10).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(11).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(11).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(12).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(12).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(13).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(13).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(14).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(14).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(15).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(15).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(16).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(16).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChkReg.Columns(17).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(17).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChkReg.Columns(18).AndCurrentFilterValue = "" Then
            rgChkReg.Columns(18).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgGLS.Columns(0).CurrentFilterValue = "" Then
            rgGLS.Columns(0).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGLS.Columns(1).CurrentFilterValue = "" Then
            rgGLS.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGLS.Columns(2).CurrentFilterValue = "" Then
            rgGLS.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGLS.Columns(3).CurrentFilterValue = "" Then
            rgGLS.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgGLS.Columns(4).CurrentFilterValue = "" Then
            rgGLS.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgGLS.Columns(5).CurrentFilterValue = "" Then
            rgGLS.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        rgChkReg.DataBind()

        If hfFiltering.Value = "Yes" Then
            rgGLS.MasterTableView.CommandItemSettings.RefreshText = "Show Filter"
        Else
            rgGLS.MasterTableView.CommandItemSettings.RefreshText = "Hide Filter"
        End If
        rgGLS.DataBind()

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

    Protected Sub edsChkRegister_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsChkRegister.Selecting
        If rgChkReg.MasterTableView.FilterExpression = "" Then
            e.DataSource.Where = "it.ckr_id=0"
            If hfCkrId.Value <> "" Then
                e.DataSource.Where = "it.ckr_id IN {" & hfCkrId.Value & "}"
            End If
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.BNK_ACC_ID=" & If(hfBnkAccntID.Value = "", "0", hfBnkAccntID.Value)
        End If
    End Sub

    Protected Sub edsGLS_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsGLS.Inserting
        If chkRegExcpMess <> "" Then
            e.Cancel = True
        End If
    End Sub

    Protected Sub edsGLS_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsGLS.Selected
        edsGLS.Where = ""
    End Sub

    Protected Sub edsGLS_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGLS.Selecting
        If rgGLS.MasterTableView.AllowFilteringByColumn Then
            e.DataSource.Where = e.DataSource.Where.Replace("ACC_ID", "ACCOUNT.ACC_NUM")
        End If

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgGLS.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGLS, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CKR_ID=" & If(rgChkReg.SelectedValue Is Nothing, "0", rgChkReg.SelectedValue)
    End Sub
    '' Report calling method using Rdf
    Protected Sub btnRdf_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRdf.Click
        Dim param As String
        param = "+P_P_CKR_ID=" & hfCheckID.Value
        If hfCheckType.Value = "D" Then
            l_wsAccounting.RunReports("ar_dep_slip_rpt", "PDF", param)
        ElseIf hfCheckType.Value = "M" Or hfCheckType.Value = "V" Then
            l_wsAccounting.RunReports("ap_pay_chk", "PDF", param)
        End If

    End Sub
    ''  Added by Kiruthiga.S on 13-Jun-2019 for Report calling using New technology
    Protected Sub btnTelerik_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnTelerik.Click
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""
        Dim trdxparam As String = ""
        Dim param As String
        Dim APPayChktrdxparam As String = ""
        param = "+P_P_CKR_ID=" & hfCheckID.Value
        trdxparam = "+P_CKR_ID=" & hfCheckID.Value + "+P_LOGO_PATH=" & hfLogoPath.Value
        APPayChktrdxparam = "+P_CKR_ID=" & hfCheckID.Value
        If hfCheckType.Value = "D" Then
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "ARDepSlipRpt", trdxparam, "pdf")
        ElseIf hfCheckType.Value = "M" Or hfCheckType.Value = "V" Then
            ''  Added by Karthika R on 08-Aug-2019 for Report calling using New technology for APPayChk Report
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "APPayChk", APPayChktrdxparam, "pdf")
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert("A report is not available for this item in the Check Register")
        End If
        If OutFileName.Split("|")(0) = "ERROR" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
        Else
            l_wsAccounting.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
        End If
    End Sub
    <WebMethod()>
    Public Shared Function ValidateParty(ByVal ptyNum As String) As Array
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAcc As New OracleDataAdapter
        Dim dsAcc As New DataSet
        Dim result(8) As String

        Try
            con.Open()
            Dim query As String = " SELECT " &
                                                " p.pty_id         PtyID " &
                                                " , p.name || NVL2(p.name_f,', ' || p.name_f, NULL) || NVL2(p.name_mi,' ' || p.name_mi, NULL)       FullName " &
                                                " , p.party_num	PtyNum	 " &
                                                " , p.address  	Address " &
                                                " , p.address_2    Address2 " &
                                                " , p.city         City " &
                                                " , p.state        State " &
                                                " , p.zip      	Zip " &
                                                " , p.zip_ext      ZipExt " &
                                    " FROM " &
                                                " parties p " &
                                                " LEFT JOIN ( party_usages pu JOIN party_types pty ON (pty.pty_typ_id = pu.pty_typ_id) ) ON ( pu.pty_id = p.pty_id ) " &
                                    " WHERE " &
                                                " pty.pty_typ_code = 'V' " &
                                                " AND p.party_num = '" & ptyNum.ToUpper & "'"

            cmd = New OracleCommand(query, con)
            daAcc.SelectCommand = cmd
            daAcc.Fill(dsAcc)
            If dsAcc.Tables(0).Rows.Count > 0 Then
                result(0) = dsAcc.Tables(0).Rows(0)("PtyID").ToString
                result(1) = dsAcc.Tables(0).Rows(0)("FullName").ToString
                result(2) = dsAcc.Tables(0).Rows(0)("PtyNum").ToString
                result(3) = dsAcc.Tables(0).Rows(0)("Address").ToString
                result(4) = dsAcc.Tables(0).Rows(0)("Address2").ToString
                result(5) = dsAcc.Tables(0).Rows(0)("City").ToString
                result(6) = dsAcc.Tables(0).Rows(0)("State").ToString
                result(7) = dsAcc.Tables(0).Rows(0)("Zip").ToString
                result(8) = dsAcc.Tables(0).Rows(0)("ZipExt").ToString
            End If
        Catch ex As Exception
            result(1) = "Problem|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
            dsAcc.Clear()
            daAcc.Dispose()
        End Try

        Return result
    End Function

    Protected Sub edsChkRegister_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsChkRegister.Updated
        If Not e.Exception Is Nothing Then
            'e.ExceptionHandled = True
        Else
            ckr_ID = TryCast(e.Entity, GLedger.CHK_REGS).CKR_ID
            If hfCkrId.Value = "" Then
                hfCkrId.Value = ckr_ID
            Else
                hfCkrId.Value = hfCkrId.Value + "," + ckr_ID
            End If
            edsGLS.InsertParameters("CKR_ID").DefaultValue = TryCast(e.Entity, GLedger.CHK_REGS).CKR_ID
            edsGLS.InsertParameters("GL_DATE").DefaultValue = TryCast(e.Entity, GLedger.CHK_REGS).GL_DATE
        End If
    End Sub

    Protected Sub edsChkRegister_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsChkRegister.Updating
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
        Else
            If hfVoidFlag.Value = "Y" Then
                hfVoidFlag.Value = "N"
                TryCast(e.Entity, GLedger.CHK_REGS).AMOUNT_CHK = 0
                TryCast(e.Entity, GLedger.CHK_REGS).AMOUNT_DEP = 0
            End If
        End If
    End Sub

    Protected Sub rgGLS_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGLS.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If countInsert = 0 Then
                errInsert = errGLS
            Else
                errInsert = errInsert + ", " + errGLS
            End If
            countInsert = countInsert + 1
        End If
    End Sub

    Protected Sub rgGLS_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGLS.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If countUpdate = 0 Then
                errUpdate = errGLS
            Else
                errUpdate = errUpdate + ", " + errGLS
            End If
            countUpdate = countUpdate + 1
        End If
    End Sub

    Protected Sub rgGLS_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGLS.PreRender
        If rgGLS.IsExporting Then
            rgGLS.MasterTableView.NoMasterRecordsText = ""
            rgGLS.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            rgGLS.Rebind()
            For Each item As GridFilteringItem In
             rgGLS.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.Visible = False
            Next
        Else
            TryCast(DirectCast(rgGLS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RefreshButton"), Button).ToolTip = "Refresh"
            TryCast(DirectCast(rgGLS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RebindGridButton"), LinkButton).OnClientClick = "return RebindGridButton_OnClientClick(this);"
        End If
    End Sub
    'Added by Praveen Kumar S on 19-Nov-2019, To draw line in cells
    Private Sub rgGLS_InfrastructureExporting(sender As Object, e As GridInfrastructureExportingEventArgs) Handles rgGLS.InfrastructureExporting
        If e.ExportFormat = ExportType.ExcelXlsx Then
            For Each cell As Telerik.Web.UI.ExportInfrastructure.Cell In e.ExportStructure.Tables(0).Cells
                cell.Style.BorderBottomColor = Drawing.Color.LightGray
                cell.Style.BorderRightColor = Drawing.Color.LightGray
            Next
        End If
    End Sub
    'Added by Praveen Kumar S on 19-Nov-2019, To align Pdf document 
    Protected Sub rgGLS_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGLS.ItemCreated

        Dim item As GridItem
        item = e.Item
        Select Case item.GetType().Name
            Case "GridHeaderItem"
                For Each cell As TableCell In item.Cells
                    cell.Style("text-align") = "center"
                Next
                Exit Select
            Case "GridDataItem"
                If TypeOf item Is GridDataItem Then
                    Dim dataItem As GridDataItem = TryCast(item, GridDataItem)
                    For Each col As GridColumn In rgGLS.MasterTableView.RenderColumns
                        If col.DataType = GetType(String) Then
                            dataItem(col).Style("text-align") = "left"
                            dataItem(col).Style("margin-left") = Unit.Pixel(6).ToString
                        ElseIf col.DataType = GetType(Decimal) Then
                            dataItem(col).Style("text-align") = "right"
                            dataItem(col).Style("margin-left") = Unit.Pixel(6).ToString
                        End If
                    Next
                End If
                Exit Select
        End Select
    End Sub
End Class
