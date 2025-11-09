'========================================================================
''Purpose : To Give Initial Balances 

''Who             When          What
''--------        -------       ----------------------
''Santhi          13-Feb-15      Initial  
''
''Karthik         24-Aug-15     Removed MyConnStr from sqldatasource.
''
''Santhi          12-Oct-15     Changed sqldatasource query for enhance performance.

''Nithya.R        24-Oct-17     Revisit
''
''Jone Selas N    23-Mar-2020   Change the datatype of oracleparameter from 'varchar' into 'char' - To fix the issue - Cut off varchar output oracle parameter in odac 12.2
''
''Jone Selas N    15-Apr-2020   Oracle DataAccess changes.
''
''Suresh Kumar P  24-Nov-2020   Removed skin reference.  
''=========================================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data

Partial Class General_Ledger_GLInitialBalances
    Inherits System.Web.UI.Page
    Dim con, conTotBalance As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString
    Dim balanceMsg As String = String.Empty

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsGLInitBal.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        '' Added by Nithya.R on 24-Oct-17  
        conTotBalance.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Session("ConnGLIniBal") Is Nothing Then
            Session("ConnGLIniBal") = conTotBalance
        End If
    End Sub

    '' Added by Nithya.R on 24-Oct-17 
    Protected Sub rgGLIniBal_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGLIniBal.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgGLIniBal.AllowFilteringByColumn = True
            rgGLIniBal.Rebind()

        ElseIf e.CommandName = "HideFilter" Then
            rgGLIniBal.AllowFilteringByColumn = False
            ClearFilterExpression(rgGLIniBal)
            rgGLIniBal.Rebind()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGLIniBal)
        End If

        If e.CommandName = "RebindGrid" Then
            rgGLIniBal.Rebind()
        End If

    End Sub

    '' Added by Nithya.R on 28-Dec-17 
    Protected Sub rgGLIniBal_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGLIniBal.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            balanceMsg = rgGLIniBal.MasterTableView.DataKeyValues(e.Item.ItemIndex)("BALANCE_MSG").ToString
            If balanceMsg <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(balanceMsg)
            End If
        End If
    End Sub

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        Dim saveQuery As String = String.Empty
        Dim TotBalance As String = String.Empty

        For Each Item In rlbUpdateRowIndex.Items

            Try
                If Session("ConnGLIniBal").ToString = "Oracle.DataAccess.Client.OracleConnection" Then
                    If Session("ConnGLIniBal").state = System.Data.ConnectionState.Closed Then
                        Session("ConnGLIniBal").open()
                        Session("TransGLIniBal") = Session("ConnGLIniBal").BeginTransaction()
                    End If
                End If

                saveQuery = " DECLARE                                               " & _
                            "   cursor c_gl_balance is                              " & _
                            " SELECT gl_id                                          " & _
                            " FROM gls                                              " & _
                            " WHERE acc_id = :P_ACC_ID                              " & _
                            " and memo = 'Initial Balance'                          " & _
                            " ;                                                     " & _
                            " t_gl_id number;                                       " & _
                            " t_amount_db number := 0;                              " & _
                            " t_amount_cr number := 0;                              " & _
                            " BEGIN                                                 " & _
                            " /* Set the Debit and Credit */                        " & _
                            "   IF  :P_BALANCE < 0                                  " & _
                            "   THEN                                                " & _
                            "       t_amount_cr := abs ( :P_BALANCE );              " & _
                            "   ELSE                                                " & _
                                    "t_amount_db := :P_BALANCE;                     " & _
                            "   END IF;                                             " & _
                            "  /*  Try yo find existing balance  */                 " & _
                            "open  c_gl_balance;                                    " & _
                            "fetch c_gl_balance into t_gl_id;                       " & _
                            "close c_gl_balance;                                    " & _
                            " /*  If existing balance, update */                    " & _
                            "   IF t_gl_id is NOT NULL                              " & _
                            "   THEN                                                " & _
                            "       UPDATE gls                                      " & _
                            "       SET  amount_db = t_amount_db                    " & _
                            "       , amount_cr = t_amount_cr                       " & _
                            "       WHERE gl_id = t_gl_id                           " & _
                            "       ;                                               " & _
                            "/* Otherwise, insert new balance */                    " & _
                            "   ELSE                                                " & _
                            "       INSERT INTO gls (                               " & _
                            "           gl_id                                       " & _
                            "           , acc_id                                    " & _
                            "           , gl_type                                   " & _
                            "           , gl_date                                   " & _
                            "           , amount_db                                 " & _
                            "           , amount_cr                                 " & _
                            "           , memo                                      " & _
                            "       )                                               " & _
                            "       SELECT gl_seq.nextval                           " & _
                            "       , :P_ACC_ID                                     " & _
                            "       , 'B' /* Beginning Balance */                   " & _
                            "       , TRUNC(sysdate)                                " & _
                            "       , t_amount_db                                   " & _
                            "       , t_amount_cr                                   " & _
                            "       , 'Initial Balance'                             " & _
                            "       FROM dual                                       " & _
                            "       ;                                               " & _
                            "   END IF;                                             " & _
                            "END;                                                   "

                cmd = New OracleCommand(saveQuery, Session("ConnGLIniBal"))
                cmd.Transaction = Session("TransGLIniBal")
                cmd.Parameters.Add("P_ACC_ID", OracleDbType.Int64, 10).Value = Item.value
                cmd.Parameters.Add("P_BALANCE", OracleDbType.Decimal, 12).Value = Item.text
                cmd.ExecuteNonQuery()

            Catch ex As Exception
                ramGLInitBal.Alert(ex.Message.ToString.Replace("""", "'"))
                Session("TransGLIniBal").RollBack()
                Session("ConnGLIniBal").Close()
            Finally
                cmd.Dispose()
            End Try
        Next

        TotBalance = ValidateTotalBalance()

        If TotBalance.Split("|")(0) = "SUCCESS" Then
            If TotBalance.Split("|")(1) = 0 Then
                Session("TransGLIniBal").Commit()
                Session("ConnGLIniBal").Close()
            Else
                Session("TransGLIniBal").RollBack()
                Session("ConnGLIniBal").Close()
                ramGLInitBal.Alert("Error: The Net Balance(" + TotBalance.Split("|")(1) + ") for all beginning balances is not zero. Please correct before saving")
            End If
        Else
            ramGLInitBal.Alert(TotBalance.Split("|")(1).ToString())
            Session("TransGLIniBal").RollBack()
            Session("ConnGLIniBal").Close()
        End If
    End Sub

    ' Added by Nithya.R on 04-jan-2017
    Public Function ValidateTotalBalance() As String
        Dim TotalAmount As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim Balance As String = String.Empty

        Try
            If Session("ConnGLIniBal").ToString = "Oracle.DataAccess.Client.OracleConnection" Then
                If Session("ConnGLIniBal").state = System.Data.ConnectionState.Closed Then
                    Session("ConnGLIniBal").open()
                    Session("TransGLIniBal") = Session("ConnGLIniBal").BeginTransaction()
                End If
            End If

            Dim query As String = " DECLARE                                                             " & _
                                  "     l_amount number;                                                " & _
                                  " BEGIN                                                               " & _
                                  "     SELECT SUM(NVL(amount_db, 0) - NVL(amount_cr, 0))               " & _
                                  "     INTO   l_amount                                                 " & _
                                  "     FROM   gls                                                      " & _
                                  "     WHERE  gl_type = 'B'                                            " & _
                                  "     AND  org_id = local_sys_context ( 'ACCT', 'ORG_ID' )            " & _
                                  "     ;                                                               " & _
                                  "         :P_AMOUNT := l_amount ;                                     " & _
                                  "         :P_MESSAGE := 'SUCCESS' ;                                   " & _
                                  " EXCEPTION                                                           " & _
                                  "     WHEN OTHERS THEN                                                " & _
                                  "         :P_MESSAGE := 'Problem in Getting Balance - ' || SQLERRM ;  " & _
                                  " END ;                                                               "

            cmd = New OracleCommand(query, Session("ConnGLIniBal"))
            cmd.Transaction = Session("TransGLIniBal")

            ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            TotalAmount = New OracleParameter("P_AMOUNT", OracleDbType.Decimal, 12)
            TotalAmount.Direction = ParameterDirection.Output
            cmd.Parameters.Add(TotalAmount)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                Balance = "SUCCESS" + "|" + TotalAmount.Value.ToString
            Else
                Balance = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If


        Catch ex As Exception
            Balance = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
        End Try

        Return Balance

    End Function

    ' Added btnRebindGL click by Nithya.R on 24-Oct-17 
    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click, btnRebindGL.Click
        rgGLIniBal.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgGLIniBal.MasterTableView.GetColumn("ACC_NUM").CurrentFilterValue = "" Then
            rgGLIniBal.MasterTableView.GetColumn("ACC_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGLIniBal.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgGLIniBal.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGLIniBal.MasterTableView.GetColumn("ACC_TYP_CODE").CurrentFilterValue = "" Then
            rgGLIniBal.MasterTableView.GetColumn("ACC_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGLIniBal.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgGLIniBal.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGLIniBal.MasterTableView.GetColumn("CATEGORY").CurrentFilterValue = "" Then
            rgGLIniBal.MasterTableView.GetColumn("CATEGORY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    '' Added by Nithya.R on 24-Oct-17 
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each GLiniBalCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf GLiniBalCol Is GridBoundColumn Then
                Dim GLIniBalclmn As GridBoundColumn = TryCast(GLiniBalCol, GridBoundColumn)
                GLIniBalclmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' Added by Nithya.R on 24-Oct-17 
    Protected Sub rgGLIniBal_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGLIniBal.PreRender
        If rgGLIniBal.AllowFilteringByColumn Then
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).ToolTip = "Hide Filter"
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "HideFilter"
        ElseIf Not rgGLIniBal.AllowFilteringByColumn Then
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).ToolTip = "Show Filter"
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGLIniBal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

End Class
