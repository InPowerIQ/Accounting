'=====================================================================================
'' Purpose : To Import from ECS
''
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi                 23-Mar-2015          Initial
''  
''  Santhi                 25-Aug-2015          Remove MyConStr in sdsECSOrganizations
''
''  Santhi                 27-Aug-2015          To show error message while the runreport function throws exception.
''
''  Santhi                 24-Sep-2015          Did Dropdown changes for tab selection.
''
''  kamatchi               06-Nov-2017          Added Ajax Loading Panel for ErrorReport 
''
''  kamatchi               07-Nov-2017          To change the error message in the Validate_COMM_RCP_Success 
''
'' Kiruthiga S              11-Feb-2019          Rdf to Trdx Conversion And TrdxReport calling via New Webservice call.
''
'' Ramsekar K             23-Mar-2020           Change the datatype of oracleparameter from 'varchar' into 'char'
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                              Function Name - Validate_COMM_RCP, Validate_BILL_APP
''
'' Ramsekar K             27-Mar-2020           Revisit - Cloud Migration. Double the char size.
''
'' Poorna K               02-Apr-2020           To increase postback timeout in radscriptmanager.
''
'' Ramsekar K             17-Apr-2020           Remove 'System.Data.Oracleclient' and Made changes based on 'Oracle.DataAccess.Client'.
''
'' SenthilKumar R S       23-Nov-2020           Remove Skin Reference. 
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS


Partial Class ECS_Import_EBENImport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbErrRep.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEBENImport(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daEBEN As New OracleDataAdapter
        Dim dtEBEN As New DataTable()

        con.ConnectionString = l_connStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                        "   name         " & _
                        " , org_id       " & _
                " FROM " & _
                    " ecs_organizations "


        cmd = New OracleCommand(query, con)
        daEBEN = New OracleDataAdapter(cmd)
        dtEBEN = New DataTable()

        Try
            con.Open()
            daEBEN.Fill(dtEBEN)
            For Each dtRow As DataRow In dtEBEN.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("org_id")
                itemData.Text = dtRow("name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            cmd.Dispose()
            dtEBEN.Clear()
            daEBEN.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetExpBatTime(ByVal ecs_org_id As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of ExportBatchList)
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim expBatchList As New System.Collections.Generic.List(Of ExportBatchList)
        Dim l_expBatchList As New ExportBatchList
        Dim daExpBatList As New OracleDataAdapter
        Dim dsExpBatList As New DataSet()

        If HttpContext.Current.Session("username") Is Nothing Then
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = "Session Expired"
            expBatchList.Add(l_expBatchList)
            Return expBatchList
        End If


        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "ExpBatDate", sortExpression)

        Try
            query = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                            " q.* " & _
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                    " 0      ExpBatID" & _
                                                                    ", 'ALL'     ExpBatDate" & _
                                                                    ", 'ALL'     ExpBatType" & _
                                                                    ", null      Description" & _
                                                            " FROM " & _
                                                                    " dual " & _
                                                            " UNION ALL " & _
                                                            "SELECT" & _
                                                                    " exp_bch_id            ExpBatID" & _
                                                                    ", TO_CHAR(exp_bch_date,'DD-MON-YY HH24:MI:SS') ExpBatDate" & _
                                                                    ", exp_bch_type         ExpBatType" & _
                                                                    ", description          Description" & _
                                                             " FROM " & _
                                                                    " ecs_export_batches" & _
                                                             " WHERE " & _
                                                                    " org_id= '" & ecs_org_id & "'" & _
                                                                    " AND EXISTS (SELECT null  FROM  ecs_comm_receipt_hdrs_exp x  WHERE  x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null)" & _
                                                            " ORDER BY " & _
                                                                     " ExpBatDate " & _
                                                         " ) q " & _
                              " ) "

            cmd = New OracleCommand(query, con)
            daExpBatList.SelectCommand = cmd
            daExpBatList.Fill(dsExpBatList)

            For Each row In dsExpBatList.Tables(0).Rows
                l_expBatchList = New ExportBatchList
                l_expBatchList.ExpBatID = row("ExpBatID").ToString
                l_expBatchList.ExpBatDate = row("ExpBatDate").ToString
                l_expBatchList.ExpBatType = row("ExpBatType").ToString
                l_expBatchList.Description = row("Description").ToString
                l_expBatchList.ErrMsg = "SUCCESS"
                expBatchList.Add(l_expBatchList)
            Next
        Catch ex As Exception
            expBatchList.Clear()
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = "Problem in retrieving Batches. Please contact Administrator."
            expBatchList.Add(l_expBatchList)
        Finally
            con.Close()
            cmd.Dispose()
            daExpBatList.Dispose()
            dsExpBatList.Clear()
        End Try
        Return expBatchList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Validate_COMM_RCP(ByVal ecs_org_id As String, ByVal bch_id As String, ByVal rtbTimeStamp As String, ByVal receiptsFlag As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            result(0) = "Session Expired"
            Return result
        End If

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter
            Dim bch_errs As New OracleParameter
            Dim bch_count As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                     " CURSOR c_exp_batches IS " & _
                                         " SELECT " & _
                                                " e.exp_bch_id " & _
                                                " , e.exp_bch_type " & _
                                                " , to_char ( e.exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                         " FROM " & _
                                                " ecs_export_batches	e " & _
                                         " WHERE " & _
                                                   " org_id in ( " & _
                                                                " SELECT " & _
                                                                        " org_id " & _
                                                                " FROM " & _
                                                                        " ecs_organizations " & _
                                                                " WHERE " & _
                                                                        " org_id = :P_ECS_ORG_ID " & _
                                                    " ) " & _
                                       " AND EXISTS ( " & _
                                                        " SELECT " & _
                                                                " null " & _
                                                        " FROM " & _
                                                                 " ecs_comm_receipt_hdrs_exp x " & _
                                                        " WHERE " & _
                                                                " x.exp_bch_id = e.exp_bch_id " & _
                                                        " AND x.transmit_date is null " & _
                                                     " ) " & _
                                        "AND exp_bch_id = decode ( :P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID )" & _
                                        " ORDER BY " & _
                                                    " org_id " & _
                                                    " , exp_bch_type " & _
                                                    " , exp_bch_id ; " & _
                                             " l_transmit_date	date    	:= SYSDATE ; " & _
                                             " l_bch_ret		boolean 	:= TRUE ; " & _
                                             " l_ret		boolean 	:= TRUE ; " & _
                                                " l_bch_cnt		number  	:= 0 ; " & _
                                             " l_bch_errs	number  	:= 0 ; " & _
                                            " BEGIN " & _
                                             " :P_BCH_ERRS:= l_bch_errs ; " & _
                                            " :P_BCH_COUNT := l_bch_cnt ; " & _
                                                " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " /***RECEIPT***/ " & _
                                                        " IF r.exp_bch_type    = 'COMM_RCP' THEN " & _
                                                                " IF :P_IMP_RECEIPTS = 'Y' THEN " & _
                                                            " /* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date;*/ " & _
                                                            " /*synchronize; */" & _
                                                            " BEGIN " & _
                                                                " l_bch_ret := acc_ecs_pkg.imp_all_comm_rcp ( r.exp_bch_id, l_transmit_date ); " & _
                                                            " Exception " & _
                                                 " WHEN OTHERS THEN " & _
                                                  " :P_MESSAGE := 'Error importing Receipts:  Err=' || SQLERRM ; " & _
                                                  " ROLLBACK ; " & _
                                                  " RETURN ; " & _
                                                " END ; " & _
                                               " END IF ; " & _
                                      " END IF ; " & _
                                      " IF l_bch_ret = FALSE THEN " & _
                                       " l_bch_errs := l_bch_errs + 1 ; " & _
                                      " END IF ; " & _
                                      " END LOOP ; " & _
                                      " :P_BCH_ERRS:= l_bch_errs ; " & _
                                      " :P_BCH_COUNT := l_bch_cnt ; " & _
                                      " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " Exception " & _
                                         " WHEN OTHERS THEN " & _
                                          " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " & _
                                        " END ; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_RECEIPTS", OracleDbType.Varchar2).Value = receiptsFlag.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 400)
            bch_count = New OracleParameter("P_BCH_COUNT", OracleDbType.Int64, 100)
            message.Direction = Data.ParameterDirection.Output
            bch_errs.Direction = Data.ParameterDirection.Output
            bch_count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.Parameters.Add(bch_errs)
            cmd.Parameters.Add(bch_count)
            cmd.ExecuteNonQuery()

            result(0) = message.Value.ToString()
            result(1) = bch_errs.Value.ToString()
            result(2) = bch_count.Value.ToString()

        Catch ex As Exception
            result(0) = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Validate_BILL_APP(ByVal ecs_org_id As String, ByVal bch_id As String, ByVal rtbTimeStamp As String, ByVal receiptsFlag As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String


        If HttpContext.Current.Session("UserName") Is Nothing Then
            result(0) = "Session Expired"
            Return result
        End If

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter
            Dim bch_errs As New OracleParameter
            Dim bch_count As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                     " CURSOR c_exp_batches IS " & _
                                      " SELECT " & _
                                            " e.exp_bch_id " & _
                                            " , e.exp_bch_type " & _
                                            " , to_char ( e.exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                    " FROM " & _
                                            " ecs_export_batches	e " & _
                                    " WHERE " & _
                                   " org_id in ( " & _
                                            " SELECT " & _
                                                " org_id " & _
                                            " FROM " & _
                                                " ecs_organizations " & _
                                            " WHERE " & _
                                                " org_id = :P_ECS_ORG_ID " & _
                                                " ) " & _
                                    " AND EXISTS ( " & _
                                                " SELECT " & _
                                                        " null " & _
                                                " FROM " & _
                                                        " ecs_comm_fund_alloc_trns_exp x " & _
                                                " WHERE " & _
                                                        "  x.exp_bch_id = e.exp_bch_id " & _
                                                " AND x.transmit_date is null " & _
                                                " ) " & _
                                        "AND exp_bch_id = decode ( :P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID )" & _
                                    " ORDER BY " & _
                                           " org_id " & _
                                            " , exp_bch_type " & _
                                            " , exp_bch_id ; " & _
                                 " l_transmit_date	date    	:= SYSDATE ; " & _
                                 " l_bch_ret		boolean 	:= TRUE ; " & _
                                 " l_ret		boolean 	:= TRUE ; " & _
                                 " l_bch_cnt		number  	:= 0 ; " & _
                                 " l_bch_errs	number  	:= 0 ; " & _
                                    " BEGIN " & _
                                      " :P_BCH_ERRS:= l_bch_errs ; " & _
                                      " :P_BCH_COUNT := l_bch_cnt ; " & _
                                     " FOR r in c_exp_batches " & _
                                         " LOOP " & _
                                          " l_bch_cnt := l_bch_cnt + 1; " & _
                                          " /***RECEIPT***/ " & _
                                              " IF r.exp_bch_type    = 'BILL_APP' THEN " & _
                                               " IF :P_IMP_APPLICATIONS = 'Y' THEN " & _
                                            " /* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date;*/ " & _
                                            " /*synchronize; */ " & _
                                                " BEGIN " & _
                                                    " l_bch_ret := acc_ecs_pkg.imp_all_comm_rcp ( r.exp_bch_id, l_transmit_date ); " & _
                                                    " Exception " & _
                                                         " WHEN OTHERS THEN " & _
                                                          " :P_MESSAGE := 'Error importing Bill Applications:  Err=' || SQLERRM ; " & _
                                                          " ROLLBACK ; " & _
                                                          " RETURN ; " & _
                                        " END ; " & _
                                       " END IF ; " & _
                                          " END IF ; " & _
                                            " If l_bch_ret = False Then " & _
                                       " l_bch_errs := l_bch_errs + 1 ; " & _
                                              " END IF ; " & _
                                          " END LOOP ; " & _
                                              ":P_BCH_ERRS:= l_bch_errs ; " & _
                                          " :P_BCH_COUNT := l_bch_cnt ; " & _
                                          " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " Exception " & _
                                         " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " & _
                                             " ROLLBACK ; " & _
                                          " RETURN ; " & _
                                    " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_APPLICATIONS", OracleDbType.Varchar2).Value = receiptsFlag.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 400)
            bch_count = New OracleParameter("P_BCH_COUNT", OracleDbType.Int64, 5)
            message.Direction = Data.ParameterDirection.Output
            bch_errs.Direction = Data.ParameterDirection.Output
            bch_count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.Parameters.Add(bch_errs)
            cmd.Parameters.Add(bch_count)
            cmd.ExecuteNonQuery()

            result(0) = message.Value.ToString()
            result(1) = bch_errs.Value.ToString()
            result(2) = bch_count.Value.ToString()

        Catch ex As Exception
            result(0) = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReport.Value)
    End Sub

    Public Class ExportBatchList
        Private _ExpBatID As Int32
        Private _ExpBatDate As String
        Private _ExpBatType As String
        Private _Description As String
        Private _errMsg As String

        Public Property ExpBatDate As String
            Get
                Return Me._ExpBatDate
            End Get
            Set(ByVal value As String)
                If Me._ExpBatDate <> value Then
                    Me._ExpBatDate = value
                End If
            End Set
        End Property

        Public Property ExpBatType As String
            Get
                Return Me._ExpBatType
            End Get
            Set(ByVal value As String)
                If Me._ExpBatType <> value Then
                    Me._ExpBatType = value
                End If
            End Set
        End Property

        Public Property Description As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property ExpBatID As Int32
            Get
                Return Me._ExpBatID
            End Get
            Set(ByVal value As Int32)
                If Me._ExpBatID <> value Then
                    Me._ExpBatID = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    '' Added by Kiruthiga S on 11-Feb-2019 for calling TrdxReport via New webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEBENImportReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "EcsErrRpt", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
