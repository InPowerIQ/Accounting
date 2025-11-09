'=====================================================================================
'' Purpose : To generate General Ledger Report
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucAccounts.ascx                          Balkis
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               08-Jan-2015            Initial
''
''  Santhi               20-Aug-2015            To restrict the problem while getting Accounts list on Tab click.
''
''  Karthik              26-Aug-2015            To show error message while the runreport function throws exception.
''
''  Karthik              24-Sep-2015            Added tabindex for controls, restricted enter key on checkbox, datepicker.
''
''  Anuranjana.A         26-Sep-2017            Client Side Conversion
''
''  Deepika G            30-Nov-2018            Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''
''  Jone Selas N         14-Apr-2020            Removed System.Data.OracleClient namespace for Oracle DataAccess changes.
''
''  Kiruthiga S          14-Aug-2020            Added CallTRDXStoredProcedure function to get Report OutfileName from Procedure for GLTrialBalRpt(Excel)
''
''  Pavithra R           24-Nov-2020            Removed Skin Reference.
''
''  KKSri                16-Jun-2021            Opening and Ending Balance Function localized for Retained Earnings
''
''=========================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS
Partial Class General_Ledger_GeneralLedgerReport
    Inherits System.Web.UI.Page
    Dim report As New wsAccounting
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbSubmit.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath() '' returns server path
    End Sub
    ''Added by Kiruthiga S on 14-Aug-2020 for get Report OutfileName via procedure

    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal startAccnum As String, ByVal endAccnum As String, ByVal fromdate As String, ByVal todate As String, ByVal viewDetailFlag As String) As String
        Dim l_connStr As New ConnString
        Dim Con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            p_sql_query = " WITH FUNCTION sri_gl_beginning_balance ( " &
"        p_acc_id      accounts.acc_id%TYPE, " &
"        p_as_of_date  DATE " &
"    ) RETURN NUMBER IS " &
"        l_amount     NUMBER(12, 2) := 0; " &
"        l_category   accnt_types.category%TYPE; " &
"        l_from_date  DATE; " &
"        l_retained_earning_acc_flag VARCHAR2(1) := 'N'; " &
"    BEGIN " &
"        BEGIN " &
"            SELECT " &
"                category " &
"                , NVL2(na.acc_id, 'Y', 'N' ) " &
"            INTO  " &
"                l_category " &
"                , l_retained_earning_acc_flag " &
"            FROM " &
"                accounts                    acc    " &
"                JOIN accnt_types            acc_typ ON  ( acc.acc_typ_id = acc_typ.acc_typ_id ) " &
"                LEFT JOIN named_accounts    na      ON  ( acc.acc_id = na.acc_id AND na.acc_name_code = 'RETEARN' ) " &
"            WHERE " &
"                acc.acc_id = p_acc_id " &
"                ; " &
"        EXCEPTION " &
"            WHEN no_data_found THEN " &
"                raise_application_error(-20001, 'GL_PKG.GL_BEGINNING_BALANCE:  Account not found (' " &
"                                                || p_acc_id " &
"                                                || ')'); " &
"        END; " &
"        IF l_category IN ( " &
"            'EXPENSE', " &
"            'REVENUE' " &
"        ) THEN " &
"            l_from_date := org_pkg.org_fy_start_date(p_as_of_date); " &
"            IF l_from_date IS NULL THEN " &
"                l_from_date := gl_pkg.gl_min_date; " &
"            END IF; " &
"        ELSE " &
"            l_from_date := gl_pkg.gl_min_date; " &
"        END IF; " &
"        l_amount := gl_pkg.gl_acc_sum(p_acc_id, l_from_date, p_as_of_date - 1); " &
"        IF l_retained_earning_acc_flag = 'Y' THEN  " &
"            l_amount  := ( l_amount + gl_pkg.gl_retained_earnings ( p_as_of_date-1 ) ) * - 1; " &
"        END IF; " &
"        RETURN l_amount; " &
"    END; " &
"FUNCTION sri_gl_ending_balance ( " &
"        p_acc_id     accounts.acc_id%TYPE, " &
"        p_from_date  DATE, " &
"        p_to_date    DATE " &
"    ) RETURN NUMBER IS " &
"        l_amount     NUMBER(12, 2) := 0; " &
"        l_category   accnt_types.category%TYPE; " &
"        l_from_date  DATE; " &
"        l_retained_earning_acc_flag VARCHAR2(1) := 'N'; " &
"    BEGIN " &
"        BEGIN " &
"            SELECT " &
"                category " &
"                , NVL2(na.acc_id, 'Y', 'N' ) " &
"            INTO  " &
"                l_category " &
"                , l_retained_earning_acc_flag " &
"            FROM " &
"                accounts                    acc    " &
"                JOIN accnt_types            acc_typ ON  ( acc.acc_typ_id = acc_typ.acc_typ_id ) " &
"                LEFT JOIN named_accounts    na      ON  ( acc.acc_id = na.acc_id AND na.acc_name_code = 'RETEARN' ) " &
"            WHERE " &
"                acc.acc_id = p_acc_id " &
"                ; " &
"        EXCEPTION " &
"            WHEN no_data_found THEN " &
"                raise_application_error(-20001, 'GL_PKG.GL_ENDING_BALANCE:  Account not found (' " &
"                                                || p_acc_id " &
"                                                || ')'); " &
"        END; " &
"        IF l_category IN ( " &
"            'EXPENSE', " &
"            'REVENUE' " &
"        ) THEN " &
"            l_from_date := org_pkg.org_fy_start_date(p_from_date); " &
"            IF l_from_date IS NULL THEN " &
"                l_from_date := gl_pkg.gl_min_date; " &
"            END IF; " &
"        ELSE " &
"            l_from_date := gl_pkg.gl_min_date; " &
"        END IF; " &
"        l_amount := gl_pkg.gl_acc_sum(p_acc_id, l_from_date, p_to_date); " &
"        IF l_retained_earning_acc_flag = 'Y' THEN  " &
"            l_amount  := ( l_amount + gl_pkg.gl_retained_earnings ( p_from_date-1 ) ) * - 1; " &
"        END IF; " &
"        RETURN l_amount; " &
"    END; " &
" glbals AS   " &
                                " (SELECT  /*+ MATERIALIZE */                                                                                                                                               " &
                                    " a.acc_id                                                                                                                                                              " &
                                    " , sri_gl_beginning_balance (a.acc_id , NVL('" & fromdate & "', gl_pkg.gl_min_date)) 								                                acc_beg_amt     " &
                                    " , sri_gl_ending_balance (a.acc_id , NVL('" & fromdate & "' , gl_pkg.gl_min_date), NVL('" & todate & "', TRUNC(sysdate)))    				        acc_end_amt     " &
                                    " , gl_pkg.gl_sum_amt (a.acc_id , 'DB' , NVL(TO_DATE('" & fromdate & "', 'DD-MON-YYYY') ,gl_pkg.gl_min_date), NVL('" & todate & "', TRUNC(sysdate))) 	acc_db_amt      " &
                                    " , gl_pkg.gl_sum_amt (a.acc_id , 'CR' , NVL(TO_DATE('" & fromdate & "', 'DD-MON-YYYY') ,gl_pkg.gl_min_date), NVL('" & todate & "', TRUNC(sysdate)) )	acc_cr_amt      " &
                                " FROM                                                                                                                                                                      " &
                                       " accounts a                                                                                                                                                         " &
                                " WHERE                                                                                                                                                                     " &
                                       " a.acc_num BETWEEN '" & startAccnum & "' AND '" & endAccnum & " '                                                                                                   " &
                               "  ) " &
                         " SELECT /* +INLINE */                                                                                                                     " &
                                                        "  acc.acc_num 			                                            acc_num                                 " &
                                                        " , acc.name 			                                            name                                    " &
                                                        " , gb.acc_beg_amt                                                                                          " &
                                                        " , gb.acc_db_amt                                                                                           " &
                                                        " , gb.acc_cr_amt                                                                                           " &
                                                        " , gb.acc_end_amt                                                                                          " &
                                                        " , gl.gl_id 				gl_id                                                                           " &
                                                        " , TO_CHAR(gl.gl_date,'Mon-dd-yyyy')                               gl_date                                 " &
                                                        " , gl.amount_db 				                                    amount_db                               " &
                                                        " , gl.amount_cr 				                                    amount_cr                               " &
                                                        " , SUBSTR(REPLACE(REPLACE(REPLACE(                                                                         " &
                                                               "  CASE                                                                                              " &
                                                                " WHEN gl.bil_det_id IS NOT NULL THEN                                                               " &
                                                                " ( SELECT                                                                                          " &
                                                                            " DECODE(bil.bil_type                                                                   " &
                                                                                    " , 'C', 'Bill:'                                                                " &
                                                                                    " , 'V', 'Inv:'                                                                 " &
                                                                            " )  || RPAD ( bil.inv_num, 10 )                                                        " &
                                                                " || ' Billed:'  || TO_CHAR ( bil.date_billed, 'MM/DD/YY' )                                         " &
                                                                " || ' Name:'    || RPAD ( SUBSTR ( full_name ( pty.name, pty.name_f, pty.name_mi ), 1, 25 ), 25 )  " &
                                                                " || ' Item:'    || NVL(bil_det.item_description, TRIM(bil_det.memo) )                              " &
                                                                " FROM                                                                                              " &
                                                                        " bill_details  bil_det                                                                   " &
                                                                        " JOIN bills	bil ON (bil_det.bil_id = bil.bil_id)                                        " &
                                                                        " JOIN parties	pty ON (bil.pty_id = pty.pty_id)                                            " &
                                                                " WHERE                                                                                             " &
                                                                        " bil_det.bil_det_id = gl.bil_det_id                                                        " &
                                                                " )		                                                                                            " &
                                                                " WHEN gl.rcp_id IS NOT NULL THEN                                                                   " &
                                                                " ( SELECT RPAD ( DECODE ( rcp.medium                                                               " &
                                                                                ", 'C',   'Cash Rcvd:'                                                              " &
                                                                                " , 'CK',  'CHK Rcvd:' || rcp.doc_num                                               " &
                                                                                " ,        ' '                                                                      " &
                                                                                " )                                                                                 " &
                                                                                " , 20 )                                                                            " &
                                                                                " || ' Date:'  || TO_CHAR ( rcp.rcp_date, 'MM/DD/YY' )                              " &
                                                                                " || ' Name:' || full_name ( pty.name, pty.name_f, pty.name_mi )                    " &
                                                                " FROM                                                                                              " &
                                                                                " receipts      rcp                                                                 " &
                                                                                " JOIN parties  pty ON (rcp.pty_id  = pty.pty_id)                                   " &
                                                                " WHERE                                                                                             " &
                                                                                " rcp.rcp_id = gl.rcp_id                                                            " &
                                                                " )		                                                                                            " &
                                                                " WHEN gl.ckr_id IS NOT NULL THEN                                                                   " &
                                                                "( SELECT RPAD ( DECODE ( ckr.ckr_type                                                              " &
                                                                                ", 'D',   'AR Dep:'                                                                 " &
                                                                                " , 'V',   'AP Chk:' || ckr.doc_num                                                 " &
                                                                                " , 'M',   'Misc:'   || ckr.doc_num                                                 " &
                                                                                        " )                                                                         " &
                                                                                ", 15 )                                                                             " &
                                                                                " || ' Date:'  || TO_CHAR ( ckr.ckr_date, 'MM/DD/YY' )                              " &
                                                                                " || ' Name:'  || RPAD ( SUBSTR ( full_name ( pty.name, pty.name_f, pty.name_mi ), 1, 25 ), 25 )    " &
                                                                                " || ' Memo:'  || TRIM(ckr.memo)                                                    " &
                                                                " FROM                                                                                              " &
                                                                                " chk_regs          ckr                                                             " &
                                                                                " LEFT JOIN parties pty ON (ckr.pty_id = pty.pty_id)                                " &
                                                                " WHERE                                                                                             " &
                                                                                " ckr.ckr_id = gl.ckr_id                                                            " &
                                                                " )                                                                                                 " &
                                                                " ELSE                                                                                              " &
                                                                             " DECODE(gl.gl_type                                                                    " &
                                                                             " , 'B', 'Memo: ' || TRIM(gl.memo)                                                     " &
                                                                             " , 'A', 'Adjustment: Memo: ' || TRIM(gl.memo)                                         " &
                                                                             " , '' )                                                                               " &
                                                                " END                                                                                               " &
                                                                            " , CHR(9), ''), CHR(10), ''), CHR(13), '')                                             " &
                                                                            " , 1, 255)	                                    detail_info	                            " &
                           "  FROM                                                                                                                                  " &
                                          " accounts            acc                                                                                                 " &
                                          " JOIN accnt_types 	l_acc_typ	ON (acc.acc_typ_id = l_acc_typ.acc_typ_id)                                              " &
                                          " JOIN glbals		    gb		    ON (gb.acc_id = acc.acc_id )                                                            " &
                                          " LEFT JOIN gls		gl          ON ( acc.acc_id = gl.acc_id                                                             " &
                                                                                " AND ( '" & viewDetailFlag & "' = 'Y')                                             " &
                                                                                " AND (                                                                             " &
                                                                                " gl.gl_date  BETWEEN                                                               " &
                                                                                " NVL(TO_DATE('" & fromdate & "' || ' 00:00:00 ', 'DD-MON-YYYY HH24:MI:SS '), gl_pkg.gl_min_date )     " &
                                                                                " AND NVL (TO_DATE( '" & todate & "' || ' 23:59:59', 'DD-MON-YYYY HH24:MI:SS ') , SYSDATE )            " &
                                                                                  " )                                                                               " &
                                                                              " )                                                                                   " &
                           " WHERE                                                                                                                                  " &
                                       " acc.acc_num BETWEEN '" & startAccnum & "' AND '" & endAccnum & "'                                                          " &
                           " ORDER BY                                                                                                                               " &
                                        " acc.acc_num                                                                                                               " &
                                        " , gl.gl_date                                                                                                              " &
                                        " , gl_id                                                                                                                   "

            Con.ConnectionString = l_connStr.GetOracleConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("acc_report_pkg.create_delimited_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleDbType.Varchar2, 50).Value = "GLTrialBalRpt"
            cmd.Parameters.Add("P_SQL_QUERY", OracleDbType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleDbType.Varchar2, 10).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleDbType.Varchar2, 5).Value = "ACC"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleDbType.Varchar2, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString()
            destination_file_name.Value = destination_file_name.Value.ToString()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGeneralLedgerReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "ACC", "GLTrialBalRpt", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
