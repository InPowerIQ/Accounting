'=====================================================================================
'' Purpose : To Import from PEO
''
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''   Santhi             30-Apr-2015          Initial
''  
''   Santhi             25-Aug-2015          Remove MyConStr in sdsECSOrganizations
''
''   Santhi             27-Aug-2015          To show error message while the runreport function throws exception.
''
''   Santhi             24-Sep-2015          Did Dropdown changes for tab selection
''
''   Kiruthiga          04-Jan-2018          Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 
''
''   Ramsekar K         23-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char'
''                                           To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                           Function Name - Validate_PAYROLL, Validate_PAY_ACH_IN, Validate_PAY_ACH, Validate_PAY_CHK
'' 
''   Poorna K           02-Apr-2020          To increase postback timeout in radscriptmanager.
''
''   Ramsekar K         17-Apr-2020          Remove 'System.Data.Oracleclient' and Made changes based on 'Oracle.DataAccess.Client'.
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Reporting
Imports System.Data
Imports ReportsWS

Partial Class ECS_Import_PEOImport
    Inherits System.Web.UI.Page
    Dim l_oracleConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim wsAccounting As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsECSOrganizations.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetExpBatTime(ByVal ecs_org_id As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of ExportBatchList)
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim expBatchList As New System.Collections.Generic.List(Of ExportBatchList)
        Dim l_expBatchList As New ExportBatchList
        Dim daExpBatList As New OracleDataAdapter
        Dim dsExpBatList As New DataSet()

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "ExpBatDate", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                            " SELECT " &
                                                                    " 0      ExpBatID" &
                                                                    ", 'ALL'     ExpBatDate" &
                                                                    ", 'ALL'     ExpBatType" &
                                                                    ", null      Description" &
                                                            " FROM " &
                                                                    " dual " &
                                                            " UNION ALL " &
                                                            "SELECT" &
                                                                    " exp_bch_id            ExpBatID" &
                                                                    ", TO_CHAR(exp_bch_date,'DD-MON-YY HH24:MI:SS') ExpBatDate" &
                                                                    ", exp_bch_type         ExpBatType" &
                                                                    ", description          Description" &
                                                             " FROM " &
                                                                    " ecs_export_batches" &
                                                             " WHERE " &
                                                                    " org_id= '" & ecs_org_id & "'" &
                                                                    " AND EXISTS (SELECT null  FROM  ecs_payroll_hdrs_exp x  WHERE  x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null AND x.interface_org_id = 21 " &
                                                                                " AND EXISTS ( SELECT 1 FROM ecs_payroll_details_exp WHERE x.pay_hdr_exp_id = ecs_payroll_details_exp.pay_hdr_exp_id AND amount <> 0 ) " &
                                                                    " UNION SELECT null FROM ecs_pay_receipt_hdrs_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null AND x.interface_org_id = 21 " &
                                                                    " UNION SELECT null FROM ecs_pay_ach_payments_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND  x.transmit_date is null AND x.interface_org_id = 21 " &
                                                                    " UNION SELECT null FROM ecs_pay_chk_payment_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null AND x.interface_org_id = 21 " &
                                                                    " )" &
                                                            " ORDER BY " &
                                                                     " ExpBatDate " &
                                                         " ) q " &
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function Validate_PAYROLL(ByVal ecs_org_id As String, ByVal rtbTimeStamp As String, ByVal bch_id As String, ByVal cbInvoice As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            Dim message As OracleParameter
            Dim bch_errs As OracleParameter
            Dim bch_count As OracleParameter

            Dim cmdStr As String = " DECLARE " &
                                        " l_interface_org_id number := 21 ; " &
                                     " cursor c_exp_batches IS " &
                                          " SELECT " &
                                                " exp_bch_id " &
                                                " , exp_bch_type " &
                                                " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " &
                                           " FROM " &
                                                " ecs_export_batches " &
                                           " WHERE " &
                                               " org_id in ( " &
                                                        " SELECT " &
                                                            " org_id " &
                                                        " FROM " &
                                                            " ecs_organizations " &
                                                        " WHERE " &
                                             " org_id = :P_ECS_ORG_ID  " &
                                                " ) " &
                                               " AND EXISTS " &
                                                           " ( " &
                                                            " SELECT null " &
                                                            " FROM ecs_payroll_hdrs_exp x " &
                                                            " WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id " &
                                                            " AND x.transmit_date is null " &
                                                            " AND x.interface_org_id = l_interface_org_id 		/*-- Added on 04/10/2012*/ " &
                                                            " AND EXISTS ( " &
                                                                  " SELECT 1 " &
                                                                  " FROM ecs_payroll_details_exp " &
                                                                  " WHERE x.pay_hdr_exp_id=  ecs_payroll_details_exp.pay_hdr_exp_id " &
                                                                  " AND amount <> 0 " &
                                                                     " ) " &
                                                           " ) " &
                                                            " AND exp_bch_id = decode ( :P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID ) " &
                                                  " ORDER BY " &
                                                        " org_id " &
                                               " , DECODE ( exp_bch_type " &
                                                        " , 'PAYROLL'      , 1 " &
                                                        " , 'PAY_ACH'   , 2 " &
                                                        " , 'PAY_ACH_IN'  , 3 " &
                                                        " , 'PAY_CHK', 4 " &
                                                        " , 5 " &
                                                        "  ) " &
                                               "  , exp_bch_id ; " &
                                     " l_transmit_date date    := sysdate; " &
                                     " l_bch_ret       boolean := TRUE; " &
                                     " l_ret           boolean := TRUE; " &
                                     " l_bch_cnt       number  := 0; " &
                                     " l_bch_errs      number  := 0; " &
                                            " BEGIN " &
                                             " /* :ctrl.progress :=  'Finding batches to import...'; */ " &
                                             " /* synchronize; */ " &
                                             " FOR r in c_exp_batches " &
                                             " LOOP " &
                                              " l_bch_cnt := l_bch_cnt + 1; " &
                                              " /***PAYROLL***/ " &
                                              " IF r.exp_bch_type    = 'PAYROLL' THEN " &
                                               " IF :P_IMP_INVOICE = 'Y' THEN /* Checkbox_Checked( 'ctrl.imp_invoice' ) */ " &
                                                " /* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */ " &
                                                " /* synchronize; */ " &
                                                    " BEGIN " &
                                                            " l_bch_ret := acc_ecs_pkg.imp_all_pay_hdrs ( r.exp_bch_id, l_transmit_date, l_interface_org_id ); " &
                                                        " Exception " &
                                                             " WHEN OTHERS THEN " &
                                                              " /* qms$forms_errors.push ( 'Error importing Payroll Invoice :  Err='  || sqlerrm );*/ " &
                                                              " /* qms$forms_errors.raise_failure; */ " &
                                                              " :P_MESSAGE := 'Error importing Payroll Invoice :  Err='  || sqlerrm ; " &
                                                              " ROLLBACK ; " &
                                                              " RETURN ; " &
                                        " END ; " &
                                       " END IF ; " &
                                          " END IF ; " &
                                                " If l_bch_ret = False Then " &
                                           " l_bch_errs := l_bch_errs + 1; " &
                                              " END IF ; " &
                                             " END LOOP ; " &
                                             " :P_BCH_ERRS := l_bch_errs ; " &
                                             " :P_BCH_COUNT := l_bch_cnt ; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                        " Exception " &
                                         " WHEN OTHERS THEN " &
                                             " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " &
                                             " ROLLBACK ; " &
                                          " RETURN ; " &
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_INVOICE", OracleDbType.Varchar2).Value = cbInvoice.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Int64, 200)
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
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Validate_PAY_ACH_IN(ByVal ecs_org_id As String, ByVal rtbTimeStamp As String, ByVal bch_id As String, ByVal cbReceipt As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        Try
            Dim message As OracleParameter
            Dim bch_errs As OracleParameter
            Dim bch_count As OracleParameter

            Dim cmdStr As String = " DECLARE " &
                                        " l_interface_org_id number := 21 ; " &
                                     " cursor c_exp_batches IS " &
                                      " SELECT " &
                                            " exp_bch_id " &
                                            " , exp_bch_type " &
                                            " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " &
                                      " FROM " &
                                            " ecs_export_batches " &
                                      " WHERE " &
                                            " org_id in ( " &
                                                        " SELECT " &
                                                            " org_id " &
                                                        " FROM " &
                                                            " ecs_organizations " &
                                                        " WHERE " &
                                             " org_id = :P_ECS_ORG_ID " &
                                            " ) " &
                                     " AND EXISTS " &
                                                   " ( " &
                                                    " SELECT null " &
                                                    " FROM ecs_pay_receipt_hdrs_exp x " &
                                                    " WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id " &
                                                    " AND x.transmit_date is null " &
                                                    " AND x.interface_org_id = l_interface_org_id 	/*-- Added on 04/10/2012*/ " &
                                                   " ) " &
                                     " AND exp_bch_id = decode ( :P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID ) " &
                                     " ORDER BY " &
                                                " org_id " &
                                       " , DECODE ( exp_bch_type " &
                                                " , 'PAYROLL'      , 1 " &
                                                " , 'PAY_ACH'   , 2 " &
                                                " , 'PAY_ACH_IN'  , 3 " &
                                                " , 'PAY_CHK', 4 " &
                                                " , 5 " &
                                                " ) " &
                                       " , exp_bch_id ; " &
                         " l_transmit_date 	date    := sysdate; " &
                         " l_bch_ret       	boolean := TRUE; " &
                         " l_ret           	boolean := TRUE; " &
                         " l_bch_cnt       	number  := 0; " &
                         " l_bch_errs      	number  := 0; " &
                                        " BEGIN " &
                                         " /* :ctrl.progress :=  'Finding batches to import...'; */ " &
                                         " /* synchronize; */ " &
                                             " FOR r in c_exp_batches " &
                                                 " LOOP " &
                                                  " l_bch_cnt := l_bch_cnt + 1; " &
                                                      " /***RECIPT***/ " &
                                                      " IF r.exp_bch_type    = 'PAY_ACH_IN' THEN " &
                                                       " IF :P_IMP_RECEIPT = 'Y' THEN               /*Checkbox_Checked( 'ctrl.imp_receipt' )*/ " &
                                                            " /* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date;*/ " &
                                                            " /*synchronize;*/ " &
                                                            " BEGIN " &
                                                                " l_bch_ret := acc_ecs_pkg.imp_all_pay_rcp ( r.exp_bch_id, l_transmit_date, l_interface_org_id  ); " &
                                                            " Exception " &
                                                    " WHEN OTHERS THEN " &
                                                  " /*qms$forms_errors.push ( 'Error Importing Payroll Receipts:  Err=' || sqlerrm );*/ " &
                                                  " /*qms$forms_errors.raise_failure;*/ " &
                                                  " :P_MESSAGE := 'Error Importing Payroll Receipts:  Err=' || sqlerrm ; " &
                                                  " ROLLBACK ; " &
                                                  " RETURN ; " &
                                                " END ; " &
                                               " END IF ; " &
                                                  " END IF ; " &
                                                  " IF l_bch_ret = FALSE THEN " &
                                                   " l_bch_errs := l_bch_errs + 1; " &
                                                  " END IF ; " &
                                             " END LOOP ; " &
                                             " :P_BCH_ERRS := l_bch_errs ; " &
                                             " :P_BCH_COUNT := l_bch_cnt ; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                            " Exception " &
                                             " WHEN OTHERS THEN " &
                                                 " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " &
                                                 " ROLLBACK ; " &
                                              " RETURN ; " &
                                        " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_RECEIPT", OracleDbType.Varchar2).Value = cbReceipt.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Int64, 200)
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
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Validate_PAY_ACH(ByVal ecs_org_id As String, ByVal rtbTimeStamp As String, ByVal bch_id As String, ByVal cbACH As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        Try
            Dim message As OracleParameter
            Dim bch_errs As OracleParameter
            Dim bch_count As OracleParameter

            Dim cmdStr As String = " DECLARE " &
                                             " l_interface_org_id number := 21 ; " &
                                        " cursor c_exp_batches IS " &
                                            " SELECT  " &
                                                " exp_bch_id " &
                                                " , exp_bch_type " &
                                                " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " &
                                            " FROM " &
                                                " ecs_export_batches " &
                                            " WHERE " &
                                            " org_id in ( " &
                                                        " SELECT  " &
                                                            " org_id " &
                                                        " FROM " &
                                                            " ecs_organizations " &
                                                        " WHERE " &
                                             " org_id = :P_ECS_ORG_ID  " &
                                                        " ) " &
                                           " AND EXISTS " &
                                                       " ( " &
                                                      " SELECT null " &
                                                      " FROM ecs_pay_ach_payments_exp x " &
                                                      " WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id " &
                                                      " AND x.transmit_date is null " &
                                                      " AND x.interface_org_id = l_interface_org_id              /* -- Added on 04/10/2012*/ " &
                                                         " ) " &
                                           " AND exp_bch_id = decode ( :p_ecs_exp_bch_date, 'ALL', exp_bch_id, :p_ecs_exp_bch_id ) " &
                                           " ORDER BY " &
                                                    " org_id " &
                                           " , DECODE ( exp_bch_type " &
                                                    " , 'PAYROLL'      , 1 " &
                                                    " , 'PAY_ACH'   , 2 " &
                                                    " , 'PAY_ACH_IN'  , 3 " &
                                                    " , 'PAY_CHK', 4 " &
                                                    " , 5 " &
                                                    " )  " &
                                           " , exp_bch_id ; " &
                                 " l_transmit_date 	date    := sysdate; " &
                                 " l_bch_ret       	boolean := TRUE; " &
                                 " l_ret           	boolean := TRUE; " &
                                 " l_bch_cnt       	number  := 0; " &
                                 " l_bch_errs      	number  := 0; " &
                                            " BEGIN " &
                                             " /* :ctrl.progress :=  'Finding batches to import...'; */ " &
                                             " /* synchronize; */ " &
                                             " FOR r in c_exp_batches " &
                                                 " LOOP " &
                                                  " l_bch_cnt := l_bch_cnt + 1; " &
                                                     " /***PAY_ACH***/ " &
                                                  " IF r.exp_bch_type    = 'PAY_ACH' THEN " &
                                                   " IF :P_IMP_ACH = 'Y' THEN     /* Checkbox_Checked( 'ctrl.imp_ach' ) */ " &
                                                    " /* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */ " &
                                                    " /* synchronize; */ " &
                                                    " BEGIN " &
                                                        " l_bch_ret := acc_ecs_pkg.imp_all_pay_ach_pym ( r.exp_bch_id, l_transmit_date, l_interface_org_id  ); " &
                                                    " Exception " &
                                                         " WHEN OTHERS THEN " &
                                                         " /*qms$forms_errors.push ( 'Error Importing ACH payments  :  Err=' || sqlerrm );*/ " &
                                                         " /*qms$forms_errors.raise_failure;*/ " &
                                                        " :P_MESSAGE := 'Error importing Payroll Invoice :  Err='  || sqlerrm ; " &
                                                              " ROLLBACK ; " &
                                                              " RETURN ; " &
                                        " END ; " &
                                           " END IF ; " &
                                              " END IF ; " &
                                          " IF l_bch_ret = FALSE THEN " &
                                           " l_bch_errs := l_bch_errs + 1; " &
                                          " END IF ; " &
                                         " END LOOP ; " &
                                         " :P_BCH_ERRS := l_bch_errs ; " &
                                         " :P_BCH_COUNT := l_bch_cnt ; " &
                                         " :P_MESSAGE := 'SUCCESS' ; " &
                                            " Exception " &
                                             " WHEN OTHERS THEN " &
                                                 " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " &
                                                 " ROLLBACK ; " &
                                              " RETURN ; " &
                                    " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_ACH", OracleDbType.Varchar2).Value = cbACH.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Int64, 200)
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
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Validate_PAY_CHK(ByVal ecs_org_id As String, ByVal rtbTimeStamp As String, ByVal bch_id As String, ByVal cbCheck As String) As Array
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        Try
            Dim message As OracleParameter
            Dim bch_errs As OracleParameter
            Dim bch_count As OracleParameter

            Dim cmdStr As String = " DECLARE " &
                                             " l_interface_org_id number := 21 ; " &
                                        " cursor c_exp_batches IS " &
                                            " SELECT " &
                                                    " exp_bch_id " &
                                                    " , exp_bch_type " &
                                                    " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " &
                                            " FROM " &
                                                    " ecs_export_batches " &
                                            " WHERE " &
                                                   " org_id in ( " &
                                                            " SELECT " &
                                                                    " org_id " &
                                                            " FROM " &
                                                                    " ecs_organizations " &
                                                            " WHERE " &
                                                     " org_id = :P_ECS_ORG_ID  " &
                                                " ) " &
                                               " AND EXISTS " &
                                                           " ( " &
                                                            " SELECT NULL " &
                                                            " FROM ecs_pay_chk_payment_exp x " &
                                                            " WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id " &
                                                            " AND x.transmit_date IS NULL " &
                                                            " AND x.interface_org_id = l_interface_org_id 		/*-- Added on 04/10/2012*/ " &
                                                              " ) " &
                                                 " AND exp_bch_id = decode ( :p_ecs_exp_bch_date, 'ALL', exp_bch_id, :p_ecs_exp_bch_id ) " &
                                                     " ORDER BY  " &
                                                            " org_id " &
                                                   " , DECODE ( exp_bch_type " &
                                                            " , 'PAYROLL'      , 1 " &
                                                            " , 'PAY_ACH'   , 2 " &
                                                            " , 'PAY_ACH_IN'  , 3 " &
                                                            " , 'PAY_CHK', 4 " &
                                                            " , 5 " &
                                                            " ) " &
                                                   " , exp_bch_id ; " &
                                             " l_transmit_date 	date    := sysdate; " &
                                             " l_bch_ret       	boolean := TRUE; " &
                                             " l_ret           	boolean := TRUE; " &
                                             " l_bch_cnt       	number  := 0; " &
                                             " l_bch_errs      	number  := 0; " &
                                                    " BEGIN " &
                                                     " /* :ctrl.progress :=  'Finding batches to import...'; */ " &
                                                     " /* synchronize; */ " &
                                                 " FOR r in c_exp_batches " &
                                                     " LOOP " &
                                                      " l_bch_cnt := l_bch_cnt + 1; " &
                                                          " /***PAY_CHK***/ " &
                                                          " IF r.exp_bch_type    ='PAY_CHK' THEN " &
                                                           " IF :P_IMP_CHECK = 'Y' THEN		/*Checkbox_Checked( 'ctrl.imp_check' )*/ " &
                                                                " /*:ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date;*/ " &
                                                                " /*synchronize;*/ " &
                                                                    " BEGIN " &
                                                                        " l_bch_ret := acc_ecs_pkg.imp_all_pay_chk_pym ( r.exp_bch_id, l_transmit_date, l_interface_org_id  ); " &
                                                                    " Exception " &
                                                                         " WHEN OTHERS THEN " &
                                                                          " /*qms$forms_errors.push ( 'Error Importing ACH payments  :  Err=' || sqlerrm );*/ " &
                                                                          " /*qms$forms_errors.raise_failure;*/ " &
                                                                            " :P_MESSAGE := 'Error importing Payroll Invoice :  Err='  || sqlerrm ; " &
                                                                              " ROLLBACK ; " &
                                                                              " RETURN ; " &
                                                        " END ; " &
                                                       " END IF ; " &
                                                      " END IF ; " &
                                                  " IF l_bch_ret = FALSE THEN " &
                                                   " l_bch_errs := l_bch_errs + 1; " &
                                                  " END IF ; " &
                                                 " END LOOP ; " &
                                                 " :P_BCH_ERRS := l_bch_errs ; " &
                                                 " :P_BCH_COUNT := l_bch_cnt ; " &
                                                 " :P_MESSAGE := 'SUCCESS' ; " &
                                            " Exception " &
                                             " WHEN OTHERS THEN " &
                                                 " :P_MESSAGE := 'Problem in Importing Commission Receipts - ' || SQLERRM ; " &
                                                 " ROLLBACK ; " &
                                              " RETURN ; " &
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ECS_ORG_ID", OracleDbType.Int64).Value = ecs_org_id.ToString
            cmd.Parameters.Add("P_IMP_CHECK", OracleDbType.Varchar2).Value = cbCheck.ToString
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = rtbTimeStamp.ToString
            If bch_id.ToString = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = bch_id.ToString
            End If
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_errs = New OracleParameter("P_BCH_ERRS", OracleDbType.Int64, 200)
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
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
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

    '' Added By Kiruthiga S On 01-07-2019 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPEOImportReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "EcsErrRpt", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsAccounting.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class