'======================================================================================================
'' Purpose : To ADD and VIEW Attachment 
''
'=====================================================================================================
'' Following Parameter value should be assigned in calling programs :
''
'' Parameters:
''        hfBilID                        
'================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                    Menu Name                   Created By
'' ----------------------------------------------------------------------------------------
'' EnterInvoices.aspx           Payables/Enter Invoices     Balkis  
'' 
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              09-Mar-2015            Initial
''
''  Karthik             24-Aug-2015            Removed MyConnStr from sqldatasource.
''
''  Santhi              24-Sep-2015            Did Dropdown changes for tab selection
''
'' Jone Selas N         22-Mar-2018            Revisit- To check Basic Functionalities.
''
'' Saranya A            23-Mar-2020            Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
''
'' Saranya A            27-Mar-2020            Change the OracleType.Char size(200 to 400) into double for Oracle Migration
''
'' Monica V K           15-Apr-2020            Oracle DataAccess Change
''================================================================================================  

Imports Telerik.Web.UI
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class ucAttachment
    Inherits System.Web.UI.UserControl
    Dim Attachcon As New OracleConnection
    Dim cmd As New OracleCommand
    Dim drAttach As OracleDataReader
    Dim Report_file_name As New OracleParameter
    Dim strFilePath As String
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Attachcon.ConnectionString = l_ConnStr.GetOracleConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttachment.ConnectionString = l_ConnStr.GetOracleConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttachmtType.ConnectionString = l_ConnStr.GetOracleConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        strFilePath = Session("port_blob_dir")

        If hfBilID.Value <> "" Then
            Try
                Attachcon.Open()
                Dim query As String = " SELECT " &
                                            " bil_type || ' - BILL DT: '  || TO_CHAR(date_billed, 'MM-DD-YYYY') context" &
                                            ", att_pkg.user_can_manage_att('" & Session("UserName").ToString.ToUpper & "', 'BIL_ID') user_can_manage " &
                                            ", inv_num  InvNum " &
                                       " FROM " &
                                            " bills " &
                                      " WHERE " &
                                            " bil_id = " & hfBilID.Value

                cmd = New OracleCommand(query, Attachcon)
                drAttach = cmd.ExecuteReader()
                If drAttach.HasRows Then
                    drAttach.Read()

                    lblBillsValue.Text = "TYPE: " + drAttach("context").ToString
                    If drAttach("user_can_manage").ToString = "TRUE" Then
                        rgAttachment.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
                        rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").Visible = True
                    Else
                        rgAttachment.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                        rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").Visible = False
                    End If
                    hfInvNum.Value = drAttach("InvNum").ToString
                End If
                drAttach.Close()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Page).Alert(ex.Message.ToString.Replace("""", "'"))
                cmd.Dispose()
                Attachcon.Close()
            Finally
                cmd.Dispose()
                Attachcon.Close()
            End Try
        End If

        rgAttachment.DataSourceID = sdsAttachment.ID
        rgAttachment.DataBind()
    End Sub

    Protected Sub rgAttachment_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachment.ItemDataBound

        If rgAttachment.MasterTableView.Items.Count <> 0 And rgAttachment.MasterTableView.IsItemInserted <> True Then
            If rgAttachment.SelectedIndexes.Count = 0 Then
                rgAttachment.SelectedIndexes.Add(0)
                rgAttachment.MasterTableView.Items(0).Selected = True
                e.Item.FireCommandEvent("RowClick", "")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem

            If e.Item.ItemIndex >= 0 Then
                TryCast(dataItem.FindControl("ibViewAttachment"), ImageButton).OnClientClick = String.Format("return ibViewAttachment_OnClientClick('{0}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString())
            End If

            If rgAttachment.EditIndexes.Count > 0 Then
                cmdItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("imgAddAttachment"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAttachment"), LinkButton)
                lnkinsBtn.Text = "Edit Attachment: "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
            Else
                TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).OnClientClick = String.Format("return Delete_OnClientClick('{0}')", DataBinder.Eval(e.Item.DataItem, "description").ToString)
            End If

            If rgAttachment.EditIndexes.Count > 0 Or rgAttachment.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show add linkbutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                cmdItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("imgAddAttachment"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAttachment"), LinkButton)
                lnkinsBtn.Text = "Attachment for BILL: " + hfInvNum.Value
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

        ElseIf TypeOf e.Item Is GridEditFormItem Then
            Dim editdataItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim rcbAttType As RadComboBox = TryCast(editdataItem.FindControl("rcbAttType"), RadComboBox)
            Dim rtbAttTypeDesc As RadTextBox = TryCast(editdataItem.FindControl("rtbAttTypeDesc"), RadTextBox)

            If rcbAttType IsNot Nothing Then
                If rcbAttType.SelectedItem IsNot Nothing Then
                    If TryCast(rcbAttType.SelectedItem.FindControl("lblAttTypeDescItem"), Label) IsNot Nothing Then
                        rtbAttTypeDesc.Text = TryCast(rcbAttType.SelectedItem.FindControl("lblAttTypeDescItem"), Label).Text
                    End If
                End If
            End If

        End If
    End Sub

    Protected Sub rgAttachment_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachment.ItemCommand
        Dim l_FileName As String = ""

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim att_id As String = ""
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rauAttachment As RadAsyncUpload = TryCast(editItem.FindControl("ruAttachment"), RadAsyncUpload)
            Dim rtbAttDesc As RadTextBox = TryCast(editItem.FindControl("rtbAttDesc"), RadTextBox)
            Dim rcbAttType As RadComboBox = TryCast(editItem.FindControl("rcbAttType"), RadComboBox)
            If e.CommandName = "PerformInsert" Then
            Else
                att_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString
            End If

            If e.CommandName = "PerformInsert" Then
                Try
                    Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
                    If rauAttachment.UploadedFiles.Count > 0 Then
                        Dim fName As String = rauAttachment.UploadedFiles.Item(0).FileName
                        Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                        For splchrindex = 0 To SplChr.Length - 1
                            fName = fName.Replace(SplChr(splchrindex), "_")
                        Next

                        Dim uploadAttachFile As UploadedFile = rauAttachment.UploadedFiles.Item(0)
                        l_FileName = strFilePath & fName
                        uploadAttachFile.SaveAs(l_FileName, True)

                        AttachDocument(fName, rtbAttDesc.Text, rcbAttType.SelectedValue)
                    Else
                        e.Canceled = True
                    End If

                Catch msg As FileNotFoundException
                    RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Message.ToString.Replace("""", "'"))
                    e.Canceled = True
                Catch ex As Exception
                    e.Canceled = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                End Try

            ElseIf e.CommandName = "Delete" Then
                RemoveAttachment(att_id)
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            rgAttachment.Rebind()
        End If
        rwAttachment.VisibleOnPageLoad = True
    End Sub

    ''Function to add Attachment based on the context 
    Private Sub AttachDocument(ByVal p_file_name As String, ByVal p_desc As String, ByVal p_att_typ_id As String)
        Try
            Attachcon.Open()
            cmd = New OracleCommand("att_pkg.import_attachment", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_FILE_NAME", OracleDbType.Varchar2, 60).Value = p_file_name
            cmd.Parameters.Add("P_DESCRIPTION", OracleDbType.Varchar2, 60).Value = p_desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleDbType.Int64, 10).Value = p_att_typ_id
            cmd.Parameters.Add("P_PTY_ID", OracleDbType.Int64, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_BIL_ID", OracleDbType.Int64, 10).Value = IIf(hfBilID.Value = "", DBNull.Value, hfBilID.Value)
            cmd.Parameters.Add("P_RCP_ID", OracleDbType.Int64, 10).Value = DBNull.Value
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            Attachcon.Close()
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try
    End Sub

    ''Function to delete Attachment 
    Private Sub RemoveAttachment(ByVal l_AttID As String)
        Try
            Attachcon.Open()
            Dim query As String = "DELETE FROM attachments WHERE att_id = " & l_AttID
            cmd = New OracleCommand(query, Attachcon)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            Attachcon.Close()
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try

    End Sub

    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        ViewAttachments(hfAttID.Value)
    End Sub

    ''Function to View Attachment
    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String

        Try
            'Open Database Connecton
            Attachcon.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleDbType.Varchar2, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleDbType.Varchar2, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'>alert(Problem in viewing details. Please contact administrator);</script>", False)
        Finally
            cmd.Dispose()
            'Close database connections
            Attachcon.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub
End Class
