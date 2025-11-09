'=====================================================================================
'' Purpose : To Save and See Parties who are Clients
''
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Karthik              14-Nov-2014          Initial
''  
''  Santhi               24-Aug-15            Remove MyConnStr in sdsClientData
''
''  Kamatchi             04-Jan-2018          Revisit
''
''  Jone Selas N         23-Mar-2020          Change the datatype of oracleparameter from 'VarChar' into 'char' - To fix the issue - Cut off VarChar output oracle parameter in odac 12.2
''
''  Balkis               06-Apr-2020          Change P_PTY_ID into InputOutput parameter, Remove 'System.Data.Oracleclient' and Made changes changes based on 'Oracle.DataAccess.Client'.
''
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Data

Partial Class Maintenance_ClientData
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString
    Dim PtyId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsClientData.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgClientData_PreRender(sender As Object, e As System.EventArgs) Handles rgClientData.PreRender
        If PtyId = "" Then
            If rgClientData.MasterTableView.Items.Count > 0 And rgClientData.SelectedIndexes.Count = 0 And rgClientData.EditIndexes.Count = 0 And Not rgClientData.MasterTableView.IsItemInserted Then
                rgClientData.MasterTableView.Items(0).Selected = True
                rgClientData.SelectedIndexes.Add(0)
            End If
        Else
            rgClientData.AllowPaging = False
            rgClientData.Rebind()
            If rgClientData.MasterTableView.FindItemByKeyValue("pty_id", Convert.ToDecimal(PtyId)) IsNot Nothing Then
                rgClientData.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgClientData.MasterTableView.FindItemByKeyValue("pty_id", Convert.ToDecimal(PtyId)).ItemIndex) \ rgClientData.PageSize

                rgClientData.AllowPaging = True
                rgClientData.Rebind()
                rgClientData.MasterTableView.FindItemByKeyValue("pty_id", Convert.ToDecimal(PtyId)).Selected = True
            Else
                rgClientData.AllowPaging = True
                rgClientData.Rebind()
            End If
        End If

        If rgClientData.AllowFilteringByColumn Then
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClientData.AllowFilteringByColumn Then
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgClientData_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClientData.ItemCommand
        Dim clntID, name, name_f, name_mi, address, address_2, city, state, zip, zip_ext, main_ph, contact_ph, other_ph, fax, email, web_url, memo, mode As String
        mode = e.CommandName
        Dim rgAccounts As RadGrid = TryCast(ucAccounts.FindControl("rwAccSearch").Controls(0).FindControl("rgAccounts"), RadGrid)
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim hfAccID As HiddenField

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PtyId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pty_id").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgClientData.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClientData.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAccounts.MasterTableView.ClearSelectedItems()
            hfAccID = TryCast(editItem.FindControl("hfAccID"), HiddenField)

            If e.CommandName = "Update" Then
                PtyId = TryCast(editItem.FindControl("hfPtyID"), HiddenField).Value
            Else
                PtyId = ""
            End If

            clntID = TryCast(e.Item.FindControl("rtbClientID"), RadTextBox).Text.Trim
            name = TryCast(e.Item.FindControl("rtbName"), RadTextBox).Text
            name_f = TryCast(e.Item.FindControl("rtbFirstName"), RadTextBox).Text
            name_mi = TryCast(e.Item.FindControl("rtbMI"), RadTextBox).Text
            address = TryCast(e.Item.FindControl("rtbAddress"), RadTextBox).Text
            address_2 = TryCast(e.Item.FindControl("rtbAddLine2"), RadTextBox).Text
            city = TryCast(e.Item.FindControl("rtbCity"), RadTextBox).Text
            state = TryCast(e.Item.FindControl("rtbState"), RadTextBox).Text
            zip = TryCast(e.Item.FindControl("rtbZip"), RadTextBox).Text
            zip_ext = TryCast(e.Item.FindControl("rtbZipExt"), RadTextBox).Text
            main_ph = TryCast(e.Item.FindControl("rtbMainPh"), RadTextBox).Text
            contact_ph = TryCast(e.Item.FindControl("rtbContactPh"), RadTextBox).Text
            other_ph = TryCast(e.Item.FindControl("rtbOtherPh"), RadTextBox).Text
            fax = TryCast(e.Item.FindControl("rtbFax"), RadTextBox).Text
            email = TryCast(e.Item.FindControl("rtbEmail"), RadTextBox).Text
            web_url = TryCast(e.Item.FindControl("rtbWebUrl"), RadTextBox).Text
            memo = TryCast(e.Item.FindControl("rtbMemo"), RadTextBox).Text
            SaveClientData(PtyId, clntID, name, name_f, name_mi, address, address_2, city, state, zip, zip_ext, main_ph, contact_ph, other_ph, fax, hfAccID.Value, email, web_url, memo, mode)
        End If

        If e.CommandName = "Cancel" Then
            rgAccounts.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgClientData.AllowFilteringByColumn = True
            rgClientData.Rebind()
            ClientDataClearFilter(rgClientData)
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgClientData.AllowFilteringByColumn = False
            ClientDataClearFilter(rgClientData)
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClientShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgClientData.Rebind()

        ElseIf e.CommandName = "ClearFilter" Then
            ClientDataClearFilter(rgClientData)
        End If

        If e.CommandName = "InitInsert" Then
            rgClientData.AllowFilteringByColumn = False
            ClientDataClearFilter(rgClientData)
            rgClientData.MasterTableView.ClearSelectedItems()

        End If
    End Sub

    Protected Sub rgClientData_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClientData.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClientData.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgClientData.EditIndexes.Count > 0 Or rgClientData.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("ClientDataEdit").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClientShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Client Data : " + DataBinder.Eval(e.Item.DataItem, "PARTY_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("acc_id").ToString <> "" Then
                    TryCast(dataItem.FindControl("imgDelete"), ImageButton).Style.Add("display", "")
                Else
                    TryCast(dataItem.FindControl("imgDelete"), ImageButton).Style.Add("display", "none")
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkClientShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClientClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Client Data"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                rgClientData.MasterTableView.GetColumn("ClientDataEdit").Display = True
            End If

            ''For Tab Key while Inserting and Saving the record
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClientData.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("rtbClientID"), RadTextBox).Focus()
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClientData.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgClientData.MasterTableView.GetColumn("ClientID").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("ClientID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Name").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("FirstName").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("FirstName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("MI").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("MI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Address").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Line2").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Line2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("City").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("City").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("State").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("State").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Zip").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("ZipExt").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("ZipExt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("MainPhone").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("MainPhone").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("ContactPhone").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("ContactPhone").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("OtherPhone").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("OtherPhone").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Fax").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Fax").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("DefaultAccount").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("DefaultAccount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("AccountName").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("AccountName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Email").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Email").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("WebURL").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("WebURL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgClientData.MasterTableView.GetColumn("Memo").CurrentFilterValue = "" Then
            rgClientData.MasterTableView.GetColumn("Memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub SaveClientData(ByVal PtyId As String, ByVal clntID As String, ByVal name As String, ByVal name_f As String, ByVal name_mi As String, ByVal address As String, ByVal address_2 As String, ByVal city As String,
                                   ByVal state As String, ByVal zip As String, ByVal zip_ext As String, ByVal main_ph As String, ByVal contact_ph As String, ByVal other_ph As String, ByVal fax As String, ByVal acc_id As String,
                                   ByVal email As String, ByVal web_url As String, ByVal memo As String, ByVal mode As String)
        rgClientData.MasterTableView.FilterExpression.ToUpper()
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim ErrMsg, l_Client As OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("acc_pkg.manage_party", con)
            cmd.CommandType = CommandType.StoredProcedure

            l_Client = New OracleParameter("P_PTY_ID", OracleDbType.Int64, 10)
            l_Client.Direction = ParameterDirection.InputOutput
            If PtyId = "" Then
                l_Client.Value = DBNull.Value
            Else
                l_Client.Value = PtyId
            End If
            cmd.Parameters.Add(l_Client)
            cmd.Parameters.Add("P_PARTY_NUM", OracleDbType.Varchar2).Value = clntID
            cmd.Parameters.Add("P_NAME", OracleDbType.Varchar2).Value = name
            cmd.Parameters.Add("P_NAME_F", OracleDbType.Varchar2).Value = name_f
            cmd.Parameters.Add("P_NAME_MI", OracleDbType.Varchar2).Value = name_mi
            cmd.Parameters.Add("P_ADDRESS", OracleDbType.Varchar2).Value = address
            cmd.Parameters.Add("P_ADDRESS_2", OracleDbType.Varchar2).Value = address_2
            cmd.Parameters.Add("P_CITY", OracleDbType.Varchar2).Value = city
            cmd.Parameters.Add("P_STATE", OracleDbType.Varchar2).Value = state
            cmd.Parameters.Add("P_ZIP", OracleDbType.Varchar2).Value = zip
            cmd.Parameters.Add("P_ZIP_EXT", OracleDbType.Varchar2).Value = zip_ext
            cmd.Parameters.Add("P_PHONE_1", OracleDbType.Varchar2).Value = main_ph
            cmd.Parameters.Add("P_PHONE_2", OracleDbType.Varchar2).Value = contact_ph
            cmd.Parameters.Add("P_PHONE_3", OracleDbType.Varchar2).Value = other_ph
            cmd.Parameters.Add("P_FAX", OracleDbType.Varchar2).Value = fax
            If acc_id = "" Then
                cmd.Parameters.Add("P_ACC_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ACC_ID", OracleDbType.Int64).Value = acc_id
            End If
            cmd.Parameters.Add("P_E_M", OracleDbType.Varchar2).Value = email
            cmd.Parameters.Add("P_WEB", OracleDbType.Varchar2).Value = web_url
            cmd.Parameters.Add("P_MEMO", OracleDbType.Varchar2).Value = memo
            If mode = "PerformInsert" Then
                cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2).Value = "INSERT"
            ElseIf mode = "Update" Then
                cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2).Value = "UPDATE"
            End If
            cmd.Parameters.Add("P_PTY_TYP_CODE", OracleDbType.Varchar2).Value = "C"
            ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub ClientDataClearFilter(filtergrid As RadGrid)
        For Each ClientDataCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ClientDataCol Is GridColumn Then
                ClientDataCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

