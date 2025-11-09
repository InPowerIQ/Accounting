'=====================================================================================
'' Purpose : To Import from ECS
''
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Karthik,               18-Mar-2015          Initial
''  Balkis
''
''  Santhi                 25-Aug-2015          Remove MyConnStr in sdsECSOrg
''
''  Santhi                 27-Aug-2015          To show error message while the runreport function throws exception.
''
''  Santhi                 24-Sep-2015          Did Dropdown changes for tab selection.
''
''  Karthik                06-Oct-2015          Fixed issues with error message.
''
''  Kumar                  31-Oct-2016          Added Import option for PM Invoices
''
''  Anuranjana             03-Oct-2017          ClientSide Conversion.
''
'' Anuranjana              03-Jan-2017          To hide Ajax Loading Panel

'' Muthukaalai G           07-Feb-2019          To turn off ASO Import option
''
'' Deepika G               11-Feb-2019          Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''
'' Kiruthiga S             11-Feb-2019          Rdf to Trdx Conversion and TrdxReport calling via New Webservice call(EcsErrRpt)
''
'' Ramsekar K              23-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char'
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                              Function Name - ExportBills, ExportReceipts, ExportBillApp, ExportAPInvoices, ExportBillRecon
''                                              , ExportFlexRcp, ExportCobraRcp, ImportPMInvoices
''
'' Ramsekar K              27-Mar-2020          Revisit - Cloud Migration. Double the char size.
''
'' Poorna K                02-Apr-2020          To increase postback timeout in radscriptmanager.
''
'' Ramsekar K              02-Jun-2020          Remove 'System.Data.Oracleclient' and Made changes based on 'Oracle.DataAccess.Client'.
''
'' SenthilKumar R S        23-Nov-2020          Remove Skin Reference. 

''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class ECS_Import_ECSImport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rtbCurrBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        sdsECSOrg.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)> _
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

        If HttpContext.Current.Session("username") Is Nothing Then
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = "Session Expired"
            expBatchList.Add(l_expBatchList)
            Return expBatchList
        End If

        sortExpression = If(sortExpression = String.Empty, "", " ORDER BY " & sortExpression)
        Try
            '' Query changed by Kumar on 11-09-2016 to fetch PM Invoice, PM Invoice Payment and PM Invoice Application Batches also
            query = " SELECT " & _
                        " 0 exp_bch_id " & _
                        " ,'ALL' exp_bch_date " & _
                        " ,'ALL' exp_bch_type " & _
                        " ,null description " & _
                    " FROM " & _
                        " DUAL " & _
                    " UNION ALL " & _
                    " SELECT " & _
                            " exp_bch_id " & _
                            ", TO_CHAR(exp_bch_date,'DD-MON-YY HH24:MI:SS') exp_bch_date" & _
                            ", exp_bch_type " & _
                            ", description " & _
                        " FROM" & _
                            " ecs_export_batches" & _
                        " WHERE" & _
                        " org_id= '" & ecs_org_id & "'" & _
                        " AND EXISTS (SELECT null FROM ecs_bill_hdrs_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null " & _
                                    " AND EXISTS (SELECT 1 FROM ecs_bill_details_exp WHERE x.bil_hdr_exp_id = ecs_bill_details_exp.bil_hdr_exp_id AND amount <> 0)" & _
                        " UNION SELECT null FROM ecs_receipt_hdrs_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null" & _
                        " UNION SELECT null FROM ecs_bill_applications_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null" & _
                        " UNION SELECT null FROM ecs_ap_invoices_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null" & _
                        " /* PM Invoices */ " & _
                        " UNION SELECT null FROM ecs_pm_invoices_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null " & _
                                    " AND EXISTS ( SELECT 1 FROM ecs_pm_inv_details_exp WHERE x.pm_inv_exp_id = ecs_pm_inv_details_exp.pm_inv_exp_id and amount <> 0  ) " & _
                        " /* PM Invoice Payments */ " & _
                        " UNION SELECT null FROM ecs_pm_invoice_check_reg_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null " & _
                        " /* PM Invoice Applications */ " & _
                        " UNION SELECT null FROM ecs_pm_inv_rec_appl_exp x WHERE x.exp_bch_id = ecs_export_batches.exp_bch_id AND x.transmit_date is null " & _
                        ")" & sortExpression

            cmd = New OracleCommand(query, con)
            daExpBatList.SelectCommand = cmd
            daExpBatList.Fill(dsExpBatList)

            For Each row In dsExpBatList.Tables(0).Rows
                l_expBatchList = New ExportBatchList
                l_expBatchList.ExpBatID = row("exp_bch_id").ToString
                l_expBatchList.ExpBatDate = row("exp_bch_date").ToString
                l_expBatchList.ExpBatType = row("exp_bch_type").ToString
                l_expBatchList.Description = row("description").ToString
                l_expBatchList.ErrMsg = "SUCCESS"
                expBatchList.Add(l_expBatchList)
            Next
        Catch ex As Exception
            expBatchList.Clear()
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = ex.Message.ToString.Replace("""", "'")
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
    Public Shared Function ExportBills(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_bills As Boolean) As String

        Dim l_oracleConnStr As New ConnString
        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the bills */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_bill_hdrs_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                                " AND EXISTS ( " & _
                                                                    " SELECT " & _
                                                                        " 1 " & _
                                                                    " FROM " & _
                                                                        " ecs_bill_details_exp " & _
                                                                    " WHERE " & _
                                                                        " x.bil_hdr_exp_id =  ecs_bill_details_exp.bil_hdr_exp_id " & _
                                                                        " AND amount <> 0 " & _
                                                                        " ) " & _
                                                                    " ) " & _
                                                                " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                        " org_id " & _
                                                        " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'BILL' THEN " & _
                                                            " IF :P_IMP_BILLS = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_bills ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing Bills:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
                                                                        " :P_MESSAGE := 'Error importing Bills:  Err=' || SQLERRM ; " & _
                                                                       " ROLLBACK ; " & _
                                                                       " RETURN ; " & _
                                                                " END ; " & _
                                                            " END IF ; " & _
                                                        " END IF ; " & _
                                                    " IF l_bch_ret = FALSE THEN " & _
                                                        " l_bch_errs := l_bch_errs + 1 ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'Imported the Bills Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_BILLS", OracleDbType.Varchar2, 1).Value = IIf(imp_bills, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportReceipts(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_receipts As Boolean) As String

        Dim l_oracleConnStr As New ConnString
        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the Receipt */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_receipt_hdrs_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                            " ) " & _
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                        " org_id " & _
                                                        " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'RECEIPT' THEN " & _
                                                            " IF :P_IMP_RECEIPTS = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_receipts ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing Receipts:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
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
                                                " :P_MESSAGE := 'Imported the Receipts Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_RECEIPTS", OracleDbType.Varchar2, 1).Value = IIf(imp_receipts, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportBillApp(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_bill_app As Boolean) As String

        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the Bill Applications */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_bill_applications_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                            " ) " & _
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                        " org_id " & _
                                                        " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'BILL_APP' THEN " & _
                                                            " IF :P_IMP_APP = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_applications ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing Bill Applications:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
                                                                        " :P_MESSAGE := 'Error importing Bill Applications:  Err=' || SQLERRM ; " & _
                                                                       " ROLLBACK ; " & _
                                                                       " RETURN ; " & _
                                                                " END ; " & _
                                                            " END IF ; " & _
                                                        " END IF ; " & _
                                                    " IF l_bch_ret = FALSE THEN " & _
                                                        " l_bch_errs := l_bch_errs + 1 ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'Imported the Bill Applications Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_APP", OracleDbType.Varchar2, 1).Value = IIf(imp_bill_app, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportAPInvoices(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_ap_inv As Boolean) As String

        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the AP Invoices */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_ap_invoices_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                            " ) " & _
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                        " org_id " & _
                                                        " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'AP_INV' THEN " & _
                                                            " IF :P_IMP_AP_INV = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_ap_inv ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing AP Invoices:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
                                                                        " :P_MESSAGE := 'Error importing AP Invoices:  Err=' || SQLERRM ; " & _
                                                                       " ROLLBACK ; " & _
                                                                       " RETURN ; " & _
                                                                " END ; " & _
                                                            " END IF ; " & _
                                                        " END IF ; " & _
                                                    " IF l_bch_ret = FALSE THEN " & _
                                                        " l_bch_errs := l_bch_errs + 1 ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'Imported the AP Invoices Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_AP_INV", OracleDbType.Varchar2, 1).Value = IIf(imp_ap_inv, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportBillRecon(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_bill_recon As Boolean) As String

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the Bill Reconcilations */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_bill_recon_hdrs_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                            " ) " & _
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                        " org_id " & _
                                                        " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'BILL_RECON' THEN " & _
                                                            " IF :P_IMP_BILL_RECON = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_bill_recon ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing Bill Reconcilations:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
                                                                        " :P_MESSAGE := 'Error importing Bill Reconcilations:  Err=' || SQLERRM ; " & _
                                                                       " ROLLBACK ; " & _
                                                                       " RETURN ; " & _
                                                                " END ; " & _
                                                            " END IF ; " & _
                                                        " END IF ; " & _
                                                    " IF l_bch_ret = FALSE THEN " & _
                                                        " l_bch_errs := l_bch_errs + 1 ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'Imported the Bill Reconcilations Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_BILL_RECON", OracleDbType.Varchar2, 1).Value = IIf(imp_bill_recon, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ExportFlexRcp(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_flex_rcp As Boolean) As String

        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the Flex Receipts */" &
                                            " DECLARE " &
                                                " CURSOR c_exp_batches IS " &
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
                                                                " org_id = :P_ORG_ID " &
                                                            " ) " &
                                                        " AND EXISTS ( " &
                                                            " SELECT " &
                                                                " NULL " &
                                                            " FROM " &
                                                                " ecs_flex_receipts_exp x " &
                                                            " WHERE " &
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " &
                                                                " AND x.transmit_date IS NULL " &
                                                            " ) " &
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " &
                                                    " ORDER BY " &
                                                        " org_id " &
                                                        " , exp_bch_id ; " &
                                                " l_transmit_date   DATE := SYSDATE ; " &
                                                " l_bch_ret         BOOLEAN := TRUE ; " &
                                                " l_ret             BOOLEAN := TRUE ; " &
                                                " l_bch_cnt         NUMBER := 0 ; " &
                                                " l_bch_errs        NUMBER := 0 ; " &
                                            " BEGIN " &
                                                    " FOR r in c_exp_batches " &
                                                    " LOOP " &
                                                        " l_bch_cnt := l_bch_cnt + 1; " &
                                                        " IF r.exp_bch_type    = 'FLEX_RCP' THEN " &
                                                            " IF :P_IMP_FLEX = 'Y' THEN " &
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" &
                                                                "/* synchronize; */" &
                                                                " BEGIN " &
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_flex ( r.exp_bch_id, l_transmit_date ); " &
                                                                " Exception " &
                                                                    " WHEN OTHERS THEN " &
                                                                        "/* qms$forms_errors.push ( 'Error importing Flex:  Err=' || sqlerrm ); */ " &
                                                                        "/* qms$forms_errors.raise_failure; */ " &
                                                                        " :P_MESSAGE := 'Error importing Flex:  Err=' || SQLERRM ; " &
                                                                       " ROLLBACK ; " &
                                                                       " RETURN ; " &
                                                                " END ; " &
                                                            " END IF ; " &
                                                        " END IF ; " &
                                                    " IF l_bch_ret = FALSE THEN " &
                                                        " l_bch_errs := l_bch_errs + 1 ; " &
                                                    " END IF ; " &
                                                " END LOOP ; " &
                                                " :P_MESSAGE := 'Imported the Flex Successfully.' ; " &
                                                " :P_BCH_ERRS := l_bch_errs ; " &
                                                " :P_BCH_CNT := l_bch_cnt ; " &
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_FLEX", OracleDbType.Varchar2, 1).Value = IIf(imp_flex_rcp, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function

    'Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import Option
    '<WebMethod(EnableSession:=True)>
    'Public Shared Function ExportASO(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_aso As Boolean) As String

    '    Dim bch_err As New OracleParameter
    '    Dim mess As New OracleParameter
    '    Dim bch_cnt As New OracleParameter
    '    Dim cmd As New OracleCommand
    '    Dim l_oracleConnStr As New ConnString
    '    Dim con As New OracleConnection
    '    Dim exFlag As Char = "N"
    '    con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

    '    If HttpContext.Current.Session("username") Is Nothing Then
    '        Return "Session Expired"
    '    End If

    '    Try
    '        con.Open()
    '        Dim cmdStr As String = "/* Exporting the ASO */" &
    '                                        " DECLARE " &
    '                                            " CURSOR c_exp_batches IS " &
    '                                                " SELECT " &
    '                                                    " exp_bch_id " &
    '                                                    " , exp_bch_type " &
    '                                                    " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " &
    '                                                " FROM " &
    '                                                    " ecs_export_batches " &
    '                                                " WHERE " &
    '                                                    " org_id in ( " &
    '                                                        " SELECT " &
    '                                                            " org_id " &
    '                                                        " FROM " &
    '                                                            " ecs_organizations " &
    '                                                        " WHERE " &
    '                                                            " org_id = :P_ORG_ID " &
    '                                                        " ) " &
    '                                                    " AND EXISTS ( " &
    '                                                        " SELECT " &
    '                                                            " NULL " &
    '                                                        " FROM " &
    '                                                            " ecs_aso_gl_txns_exp x " &
    '                                                        " WHERE " &
    '                                                            " x.exp_bch_id = ecs_export_batches.exp_bch_id " &
    '                                                            " AND x.transmit_date IS NULL " &
    '                                                        " ) " &
    '                                                " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " &
    '                                                " ORDER BY " &
    '                                                    " org_id " &
    '                                                    " , exp_bch_id ; " &
    '                                            " l_transmit_date   DATE := SYSDATE ; " &
    '                                            " l_bch_ret         BOOLEAN := TRUE ; " &
    '                                            " l_ret             BOOLEAN := TRUE ; " &
    '                                            " l_bch_cnt         NUMBER := 0 ; " &
    '                                            " l_bch_errs        NUMBER := 0 ; " &
    '                                        " BEGIN " &
    '                                                " FOR r in c_exp_batches " &
    '                                                " LOOP " &
    '                                                    " l_bch_cnt := l_bch_cnt + 1; " &
    '                                                    " IF r.exp_bch_type    = 'EDAS' THEN " &
    '                                                        " IF :P_IMP_ASO = 'Y' THEN " &
    '                                                            "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" &
    '                                                            "/* synchronize; */" &
    '                                                            " BEGIN " &
    '                                                                " l_bch_ret := acc_ecs_pkg.imp_all_aso ( r.exp_bch_id, l_transmit_date ); " &
    '                                                            " Exception " &
    '                                                                " WHEN OTHERS THEN " &
    '                                                                    "/* qms$forms_errors.push ( 'Error importing ASO:  Err=' || sqlerrm ); */ " &
    '                                                                    "/* qms$forms_errors.raise_failure; */ " &
    '                                                                    " :P_MESSAGE := 'Error importing ASO:  Err=' || SQLERRM ; " &
    '                                                                   " ROLLBACK ; " &
    '                                                                   " RETURN ; " &
    '                                                            " END ; " &
    '                                                        " END IF ; " &
    '                                                    " END IF ; " &
    '                                                " IF l_bch_ret = FALSE THEN " &
    '                                                    " l_bch_errs := l_bch_errs + 1 ; " &
    '                                                " END IF ; " &
    '                                            " END LOOP ; " &
    '                                            " :P_MESSAGE := 'Imported the ASO Successfully.' ; " &
    '                                            " :P_BCH_ERRS := l_bch_errs ; " &
    '                                            " :P_BCH_CNT := l_bch_cnt ; " &
    '                                        " END ; "

    '        cmd = New OracleCommand(cmdStr, con)
    '        cmd.CommandType = CommandType.Text
    '        cmd.Parameters.Add("P_ORG_ID", OracleType.Number).Value = org_id
    '        cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleType.VarChar).Value = exp_bch_date
    '        If exp_bch_id = "" Then
    '            cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleType.Number).Value = 0
    '        Else
    '            cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleType.Number).Value = exp_bch_id
    '        End If
    '        cmd.Parameters.Add("P_IMP_ASO", OracleType.VarChar, 1).Value = IIf(imp_aso, "Y", "N")
    '        bch_cnt = New OracleParameter("P_BCH_CNT", OracleType.VarChar, 5)
    '        bch_err = New OracleParameter("P_BCH_ERRS", OracleType.VarChar, 5)
    '        mess = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
    '        bch_cnt.Direction = Data.ParameterDirection.Output
    '        bch_err.Direction = Data.ParameterDirection.Output
    '        mess.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(bch_err)
    '        cmd.Parameters.Add(mess)
    '        cmd.Parameters.Add(bch_cnt)
    '        cmd.ExecuteNonQuery()
    '    Catch ex As Exception
    '        mess.Value = ex.Message.ToString.Replace("""", "'")
    '        exFlag = "Y"
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    '    If exFlag = "Y" Then
    '        Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
    '    Else
    '        Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
    '    End If
    'End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportCobraRcp(ByVal org_id As String, ByVal exp_bch_date As String, ByVal exp_bch_id As String, ByVal imp_cobra_rcp As Boolean) As String
        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Dim bch_err As New OracleParameter
        Dim mess As New OracleParameter
        Dim bch_cnt As New OracleParameter
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim exFlag As Char = "N"
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim cmdStr As String = "/* Exporting the Cobra Receipts */" & _
                                            " DECLARE " & _
                                                " CURSOR c_exp_batches IS " & _
                                                    " SELECT " & _
                                                        " exp_bch_id " & _
                                                        " , exp_bch_type " & _
                                                        " , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                                                    " FROM " & _
                                                        " ecs_export_batches " & _
                                                    " WHERE " & _
                                                        " org_id in ( " & _
                                                            " SELECT " & _
                                                                " org_id " & _
                                                            " FROM " & _
                                                                " ecs_organizations " & _
                                                            " WHERE " & _
                                                                " org_id = :P_ORG_ID " & _
                                                            " ) " & _
                                                        " AND EXISTS ( " & _
                                                            " SELECT " & _
                                                                " NULL " & _
                                                            " FROM " & _
                                                                " ecs_cobra_receipts_exp x " & _
                                                            " WHERE " & _
                                                                " x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                                                                " AND x.transmit_date IS NULL " & _
                                                            " ) " & _
                                                    " AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                                                    " ORDER BY " & _
                                                         " org_id " & _
                                                         " , exp_bch_id ; " & _
                                                " l_transmit_date   DATE := SYSDATE ; " & _
                                                " l_bch_ret         BOOLEAN := TRUE ; " & _
                                                " l_ret             BOOLEAN := TRUE ; " & _
                                                " l_bch_cnt         NUMBER := 0 ; " & _
                                                " l_bch_errs        NUMBER := 0 ; " & _
                                            " BEGIN " & _
                                                    " FOR r in c_exp_batches " & _
                                                    " LOOP " & _
                                                        " l_bch_cnt := l_bch_cnt + 1; " & _
                                                        " IF r.exp_bch_type    = 'COBRA_RCP' THEN " & _
                                                            " IF :P_IMP_CBR_RECEIPTS = 'Y' THEN " & _
                                                                "/* :ctrl.progress :=  r.exp_bch_type || ' ' || r.exp_bch_date; */" & _
                                                                "/* synchronize; */" & _
                                                                " BEGIN " & _
                                                                    " l_bch_ret := acc_ecs_pkg.imp_all_cobra_rcp ( r.exp_bch_id, l_transmit_date ); " & _
                                                                " Exception " & _
                                                                    " WHEN OTHERS THEN " & _
                                                                        "/* qms$forms_errors.push ( 'Error importing Cobra Receipts:  Err=' || sqlerrm ); */ " & _
                                                                        "/* qms$forms_errors.raise_failure; */ " & _
                                                                        " :P_MESSAGE := 'Error importing Cobra Receipts:  Err=' || SQLERRM ; " & _
                                                                       " ROLLBACK ; " & _
                                                                       " RETURN ; " & _
                                                                " END ; " & _
                                                            " END IF ; " & _
                                                        " END IF ; " & _
                                                    " IF l_bch_ret = FALSE THEN " & _
                                                        " l_bch_errs := l_bch_errs + 1 ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'Imported the Cobra Receipts Successfully.' ; " & _
                                                " :P_BCH_ERRS := l_bch_errs ; " & _
                                                " :P_BCH_CNT := l_bch_cnt ; " & _
                                            " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = org_id
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = exp_bch_date
            If exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_CBR_RECEIPTS", OracleDbType.Varchar2, 1).Value = IIf(imp_cobra_rcp, "Y", "N")
            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            bch_cnt.Direction = Data.ParameterDirection.Output
            bch_err.Direction = Data.ParameterDirection.Output
            mess.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bch_err)
            cmd.Parameters.Add(mess)
            cmd.Parameters.Add(bch_cnt)
            cmd.ExecuteNonQuery()

            mess.Value = mess.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            bch_cnt.Value = bch_cnt.Value.ToString()

        Catch ex As Exception
            mess.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & mess.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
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


    Protected Sub rcbECSOrg_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbECSOrg.ItemDataBound
        If sender.items.count = 1 Then
            sender.items(0).selected = True
            cbAPInvoices.Checked = False
            cbBillsReconcilation.Checked = False
            cbFlex.Checked = False
            'Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
            'cbASO.Checked = False
            '' Added by Kumar on 11-09-2016
            cbPMInvoices.Checked = False
        End If
    End Sub

    '' Added for Importing PM Invoices by Kumar on 10-31-2016
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ImportPMInvoices(ByVal p_org_id As String, ByVal p_exp_bch_date As String, ByVal p_exp_bch_id As String, ByVal p_exp_pm_invoice As Boolean) As String
        Dim bch_cnt As New OracleParameter
        Dim bch_err As New OracleParameter
        Dim msg As New OracleParameter

        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_OracleConnStr As New ConnString

        Dim query As String
        Dim exFlag As Char = "N"

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            query = " /* Import Invoices */ " & _
                    " DECLARE " & _
                    "   CURSOR c_exp_batches IS " & _
                    "       SELECT " & _
                    "           exp_bch_id " & _
                    "           , exp_bch_type " & _
                    "           , to_char ( exp_bch_date, 'MM/DD/YYYY  HH24:MI:SS' ) exp_bch_date " & _
                    "       FROM " & _
                    "           ecs_export_batches " & _
                    "       WHERE " & _
                    "           org_id in ( " & _
                    "               SELECT " & _
                    "                   org_id " & _
                    "               FROM " & _
                    "                   ecs_organizations " & _
                    "               WHERE " & _
                    "                   org_id = :P_ORG_ID " & _
                    "           ) " & _
                    "           /* Invoice, Invoice Payment and Invoice Application */ " & _
                    "           AND exp_bch_type IN ('PM_INVOICE', 'PM_INV_PAY', 'PM_INV_APP') " & _
                    "           AND " & _
                    "           ( " & _
                    "               EXISTS ( " & _
                    "                   SELECT " & _
                    "                       NULL " & _
                    "                   FROM " & _
                    "                       ecs_pm_invoices_exp x " & _
                    "                   WHERE " & _
                    "                       x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                    "                       AND x.transmit_date IS NULL " & _
                    "               ) " & _
                    "               OR " & _
                    "               EXISTS ( " & _
                    "                   SELECT " & _
                    "                       NULL " & _
                    "                   FROM " & _
                    "                       ecs_pm_invoice_check_reg_exp x " & _
                    "                   WHERE " & _
                    "                       x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                    "                       AND x.transmit_date IS NULL " & _
                    "               ) " & _
                    "               OR " & _
                    "               EXISTS ( " & _
                    "                   SELECT " & _
                    "                       NULL " & _
                    "                   FROM " & _
                    "                       ecs_pm_inv_rec_appl_exp x " & _
                    "                   WHERE " & _
                    "                       x.exp_bch_id = ecs_export_batches.exp_bch_id " & _
                    "                       AND x.transmit_date IS NULL " & _
                    "               ) " & _
                    "           )" & _
                    "           AND exp_bch_id = DECODE(:P_ECS_EXP_BCH_DATE, 'ALL', exp_bch_id, :P_ECS_EXP_BCH_ID) " & _
                    "       ORDER BY " & _
                    "                 org_id " & _
                    "               , DECODE(exp_bch_type, 'PM_INVOICE', 1, 'PM_INV_PAY', 2, 'PM_INV_APP', 3), exp_bch_id ; " & _
                    "   " & _
                    "   l_transmit_date   DATE := SYSDATE ; " & _
                    "   l_bch_ret         BOOLEAN := TRUE ; " & _
                    "   l_ret             BOOLEAN := TRUE ; " & _
                    "   l_bch_cnt         NUMBER := 0 ; " & _
                    "   l_bch_errs        NUMBER := 0 ; " & _
                    "   " & _
                    " BEGIN " & _
                    "   FOR r IN c_exp_batches " & _
                    "   LOOP " & _
                    "       l_bch_cnt := l_bch_cnt + 1 ; " & _
                    "       IF :P_IMP_INVOICES = 'Y' THEN " & _
                    "           IF r.exp_bch_type = 'PM_INVOICE' THEN " & _
                    "               BEGIN " & _
                    "                   l_bch_ret := acc_ecs_inv_pkg.imp_all_pm_invoices ( r.exp_bch_id, l_transmit_date ) ; " & _
                    "               EXCEPTION " & _
                    "                   WHEN OTHERS THEN " & _
                    "                       :P_MESSAGE := 'Error importing PM Invoices: Err= ' || SQLERRM ; " & _
                    "                       ROLLBACK ; " & _
                    "                       RETURN ; " & _
                    "               END ; " & _
                    "           ELSIF r.exp_bch_type = 'PM_INV_PAY' THEN " & _
                    "               BEGIN " & _
                    "                   l_bch_ret := acc_ecs_inv_pkg.imp_all_pm_inv_pymts ( r.exp_bch_id, l_transmit_date ) ; " & _
                    "               EXCEPTION " & _
                    "                   WHEN OTHERS THEN " & _
                    "                       :P_MESSAGE := 'Error importing PM Invoice Payments: Err= ' || SQLERRM ; " & _
                    "                       ROLLBACK ; " & _
                    "                       RETURN ; " & _
                    "               END ; " & _
                    "           ELSIF r.exp_bch_type = 'PM_INV_APP' THEN " & _
                    "               BEGIN " & _
                    "                   l_bch_ret := acc_ecs_inv_pkg.imp_all_pm_inv_appl ( r.exp_bch_id, l_transmit_date ) ; " & _
                    "               EXCEPTION " & _
                    "                   WHEN OTHERS THEN " & _
                    "                       :P_MESSAGE := 'Error importing PM Invoice Applications: Err= ' || SQLERRM ; " & _
                    "                       ROLLBACK ; " & _
                    "                       RETURN ; " & _
                    "               END ; " & _
                    "           END IF ; " & _
                    "       END IF ; " & _
                    "       IF l_bch_ret = FALSE THEN " & _
                    "           l_bch_errs := l_bch_errs + 1 ; " & _
                    "       END IF ; " & _
                    "   END LOOP ; " & _
                    "   :P_MESSAGE := 'Imported the PM Invoices Successfully.' ; " & _
                    "   :P_BCH_ERRS := l_bch_errs ; " & _
                    "   :P_BCH_CNT := l_bch_cnt ; " & _
                    " EXCEPTION " & _
                    "   WHEN OTHERS THEN " & _
                    "       :P_MESSAGE := 'Error importing PM Invoices: Err= ' || SQLERRM ; " & _
                    "       :P_BCH_ERRS := NULL ; " & _
                    "       :P_BCH_CNT := NULL ; " & _
                    "       ROLLBACK ; " & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text

            cmd.Parameters.Add("P_ORG_ID", OracleDbType.Int64).Value = DBNull.Value
            cmd.Parameters.Add("P_ECS_EXP_BCH_DATE", OracleDbType.Varchar2).Value = p_exp_bch_date
            If p_exp_bch_id = "" Then
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = 0
            Else
                cmd.Parameters.Add("P_ECS_EXP_BCH_ID", OracleDbType.Int64).Value = p_exp_bch_id
            End If
            cmd.Parameters.Add("P_IMP_INVOICES", OracleDbType.Varchar2, 1).Value = IIf(p_exp_pm_invoice, "Y", "N")

            bch_cnt = New OracleParameter("P_BCH_CNT", OracleDbType.Varchar2, 10)
            bch_cnt.Direction = ParameterDirection.Output
            cmd.Parameters.Add(bch_cnt)

            bch_err = New OracleParameter("P_BCH_ERRS", OracleDbType.Varchar2, 10)
            bch_err.Direction = ParameterDirection.Output
            cmd.Parameters.Add(bch_err)

            msg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)

            cmd.ExecuteNonQuery()

            bch_cnt.Value = bch_cnt.Value.ToString()
            bch_err.Value = bch_err.Value.ToString()
            msg.Value = msg.Value.ToString()

        Catch ex As Exception
            msg.Value = ex.Message.ToString.Replace("""", "'")
            exFlag = "Y"
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If exFlag = "Y" Then
            Return "ERRSHOWALERT" + "||" + "Message: " & msg.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        Else
            Return "Message: " & msg.Value & "||" & IIf(bch_cnt.Value = "", 0, bch_cnt.Value) & "||" & IIf(bch_err.Value = "", 0, bch_err.Value)
        End If
    End Function
    '' Added by Deepika G on 11-Feb-2019 for calling TrdxReport via New webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunECSImport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "ECSInterfaceCheck", param, "PDF")
        Return OutFileName
    End Function
    '' Added by Kiruthiga S on 11-Feb-2019 for calling TrdxReport via New webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunECSImportReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "EcsErrRpt", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
