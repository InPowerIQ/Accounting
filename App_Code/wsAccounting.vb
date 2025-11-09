''==========================================================================================
'' Purpose :  Accounting System - Common Procedure/Function Codes
''            
'' Who          When        What
'' --------     ---------   ----------------------------------------------------------------
''
'' Balkis     18-Nov-14     Added GetPartyList WebMethod - To get list of Parties.                            
''                          Added GetAccountsList WebMethod  - To get list of accounts.
''
'' Karthik    01-Dec-14     Added validateAccountNumber - To check whether the account number is valid or not.
''
'' Karthik    05-Dec-14     Added GetReportList - To get list of Reports.
''
'' Balkis     16-Dec-14     To check whether the account is an expense account or not.
''
'' Karthik    07-Jan-15     Added GetBankAccountsList - To get list of bank accounts.
''                          Added GetBalance - To get the balance of bank account.
''
'' Balkis     12-Jan-15     Added RunReports - To generate report.
''                          Added GetInvoicesList - To get list of invoices for the selected party.
''
'' Karthik    15-Jan-15     Added GetReportGrpList - To get the list of Report Groups.
''
'' Karthik    09-Mar-15     Added ValidateGLDate - To validate whether the GL Date is in a period and open.
''
'' Balkis     24-Apr-15     Added validateBankAccount - To Check whether the bank account is valid or not.
''
'' Karthik    26-Aug-15     Increased the time for UTL_HTTP Request timeout.
''
'' Karthik    27-Aug-15     Fixed the issue with exception handling in RunReports Function.
''
'' Balkis     02-Sep-15     Added UTL_HTTP.END_RESPONSE() in RunReports Function.
''
'' Saranya. A 01-Apr-17     Based filter value record will populate in GetAccountsList()
''
''Vignesh Babu.S.S 30-May-17    Added GetFilterExpression() and GetServerCurrentDate() functions
''
'' Saranya. A 19-Sep-17    Added two new function GetReportFileName and ShowBlobDirFile for report pages.
''
'' Poorna K   06-Oct-2017   Added Additional Parameter (PageName) for GetPartyList() function.
''
'' Poorna K   09-Oct-2017   Modified the GetPartyList function wherecondition.
''
'' Saranya. A 17-Oct-2017   Added GetReportCount - To check wheather the report is available in gl_reports.
''
'' Ramsekar K 23-Mar-2020   Change the datatype of oracleparameter from 'varchar' into 'char'
''                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2. 
''                          Function Name - RunReports, GetReportFileName
''
'' Ramsekar K 27-Mar-2020   Revisit - Cloud Migration. Double the char size. 
''
'' Ramsekar K 02-Jun-2020   Remove 'System.Data.Oracleclient' and Made changes based on 'Oracle.DataAccess.Client'.  
''==========================================================================================

Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsAccounting
    Inherits System.Web.Services.WebService
    Dim l_oracleConnStr As New ConnString

    <WebMethod(EnableSession:=True)> _
    Public Function GetPartyList(ByVal PartyType As String, ByVal PageName As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Party)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim query As String = String.Empty
        Dim JoinQuery As String = ""
        Dim AdditionalWhere As String = ""

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "Name,FirstName,NameMI", sortExpression)
        If PartyType <> "" Then
            If PartyType.Contains(",") Then
                PartyType = " AND pty.pty_typ_code in ('" & PartyType.Split(",")(0) & "','" & PartyType.Split(",")(1) & "')" & " "
            Else
                PartyType = " AND pty.pty_typ_code = '" & PartyType & "'"
            End If

        Else
            PartyType = ""
        End If

        If PageName = "OpenInvoiceReport" Then
            AdditionalWhere = " AND p.pty_id in ( select pty_id from bills where bil_pkg.bil_balance ( bil_id ) <> 0 and bil_type = 'V' ) "
        ElseIf PageName = "AccountsReceivableReport" Then
            AdditionalWhere = " AND p.pty_id in ( select pty_id from bills where bil_pkg.bil_balance ( bil_id, TRUNC(SYSDATE) ) <> 0 and bil_type = 'C' ) "
        End If

        JoinQuery = If(PartyType = "", "", "LEFT JOIN ( party_usages pu JOIN party_types pty ON (pty.pty_typ_id = pu.pty_typ_id) ) ON ( pu.pty_id = p.pty_id ) ")

        If filterExpression <> "" Then
            Try
                conParty.Open()
                query = " SELECT * FROM ( " & _
                                                        " SELECT " & _
                                                                " q.* " & _
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                        " FROM ( " & _
                                                                " SELECT " & _
                                                                         " p.pty_id         PtyID " & _
                                                                         " , p.name || NVL2(p.name_f,', ' || p.name_f, NULL) || NVL2(p.name_mi,' ' || p.name_mi, NULL)       FullName " & _
                                                                         " , p.name         Name " & _
                                                                         " , p.name_f       FirstName " & _
                                                                         " , p.name_mi      NameMI " & _
                                                                         " , p.party_num	PtyNum	 " & _
                                                                         " , p.address  	Address " & _
                                                                         " , p.address_2    Address2 " & _
                                                                         " , p.city         City " & _
                                                                         " , p.state        State " & _
                                                                         " , p.zip      	Zip " & _
                                                                         " , p.zip_ext      ZipExt " & _
                                                                         " , p.acc_id       AccID " & _
                                                                         " , ( SELECT acc.acc_num FROM accounts acc WHERE acc.acc_id = p.acc_id ) accNum" & _
                                                                         " , ( SELECT acc.name FROM accounts acc WHERE acc.acc_id = p.acc_id ) accName" & _
                                                                " FROM " & _
                                                                         " parties p " & _
                                                                           JoinQuery & _
                                                                " WHERE 1 = 1 " & _
                                                                           PartyType & _
                                                                           AdditionalWhere & _
                                                                " ORDER BY " & _
                                                                         " Name,FirstName,NameMI " & _
                                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                  " ) "

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New Party
                    l_party.PtyID = drParty("PtyID").ToString
                    l_party.Name = drParty("FullName").ToString
                    l_party.PtyNum = drParty("PtyNum").ToString
                    l_party.Address = drParty("Address").ToString
                    l_party.Address2 = drParty("Address2").ToString
                    l_party.City = drParty("City").ToString
                    l_party.State = drParty("State").ToString
                    l_party.Zip = drParty("Zip").ToString
                    l_party.ZipExt = drParty("ZipExt").ToString
                    l_party.AccID = drParty("AccID").ToString
                    l_party.AccNum = drParty("accNum").ToString
                    l_party.AccName = drParty("accName").ToString
                    l_party.RowCount = drParty("rows_count")
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New Party
                l_party.ErrMsg = ex.Message.ToString.Replace("""", "'")
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return partyList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetAccountsList(ByVal accNum As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Accounts)
        Dim conAcc As New OracleConnection
        conAcc.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdAcc As New OracleCommand
        Dim daAcc As New OracleDataAdapter
        Dim dsAcc As New DataSet()
        Dim AccList As New System.Collections.Generic.List(Of Accounts)
        Dim l_accounts As New Accounts
        Dim query As String = String.Empty
        Dim whereCondition As String = ""

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "AccNum", sortExpression)
        If accNum <> "" Then
            whereCondition = " WHERE a.acc_num >= '" & accNum & "'"
        End If

        If filterExpression <> "" Then

            Try
                conAcc.Open()
                query = " SELECT * FROM ( " & _
                                                        " SELECT " & _
                                                                " q.* " & _
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                        " FROM ( " & _
                                                                " SELECT " & _
                                                                         " a.acc_id             AccID " & _
                                                                         " , a.acc_num          AccNum " & _
                                                                         " , a.name	            AccName " & _
                                                                         " , at.acc_typ_code	AccType	 " & _
                                                                         " , at.category     	Category " & _
                                                                " FROM " & _
                                                                         " accounts a" & _
                                                                         " JOIN accnt_types at ON (at.acc_typ_id = a.acc_typ_id) " & _
                                                                         whereCondition & _
                                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                  " ) "

                cmdAcc = New OracleCommand(query, conAcc)
                daAcc.SelectCommand = cmdAcc
                daAcc.Fill(dsAcc)

                For Each drAcc As DataRow In dsAcc.Tables(0).Rows
                    l_accounts = New Accounts
                    l_accounts.AccID = drAcc("AccID").ToString
                    l_accounts.AccNum = drAcc("AccNum").ToString
                    l_accounts.AccName = drAcc("AccName").ToString
                    l_accounts.AccType = drAcc("AccType").ToString
                    l_accounts.Category = drAcc("Category").ToString
                    l_accounts.RowCount = drAcc("rows_count")
                    l_accounts.ErrMsg = "SUCCESS"
                    AccList.Add(l_accounts)
                Next
            Catch ex As Exception
                l_accounts = New Accounts
                l_accounts.ErrMsg = ex.Message.ToString.Replace("""", "'")
                AccList.Add(l_accounts)
            Finally
                dsAcc.Clear()
                daAcc.Dispose()
                cmdAcc.Dispose()
                conAcc.Close()
            End Try
        End If
        Return AccList
    End Function

    '' Added by Karthik on 01-Dec-2014, To find the account number is valid. 
    <WebMethod(EnableSession:=True)>
    Public Function validateAccountNumber(ByVal accNum As String) As Array
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAcc As New OracleDataAdapter
        Dim dsAcc As New DataSet
        Dim query As String
        Dim result(4) As String

        Try
            query = " SELECT " & _
                            " acc.name           name " & _
                            ", acc.acc_id        accID " & _
                            ", at.acc_typ_code	 AccType	 " & _
                            ", at.category       Category " & _
                    " FROM " & _
                            " accounts acc " & _
                            " JOIN accnt_types at ON (at.acc_typ_id = acc.acc_typ_id) " & _
                    " WHERE acc.acc_num LIKE '" & accNum.ToUpper & "'"

            cmd = New OracleCommand(query, con)
            daAcc.SelectCommand = cmd
            daAcc.Fill(dsAcc)
            If dsAcc.Tables(0).Rows.Count > 0 Then
                result(0) = dsAcc.Tables(0).Rows(0)("name")
                result(1) = dsAcc.Tables(0).Rows(0)("accID")
                result(2) = dsAcc.Tables(0).Rows(0)("AccType")
                result(3) = dsAcc.Tables(0).Rows(0)("Category")
                result(4) = accNum
            End If
        Catch ex As Exception
            result(1) = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
            dsAcc.Clear()
            daAcc.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetBalance(ByVal BnkAccID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daBal As New OracleDataAdapter
        Dim dsBal As New DataSet
        Dim query As String
        Dim balance As String

        Try
            query = " SELECT" & _
                            " NVL(SUM(NVL(amount_dep,0) - nvl(amount_chk,0)),0) balance" & _
                        " FROM" & _
                            " chk_regs" & _
                        " WHERE" & _
                            " bnk_acc_id =" & BnkAccID & _
                            " AND TRUNC(ckr_date) <= TRUNC(SYSDATE)"

            cmd = New OracleCommand(query, con)
            daBal.SelectCommand = cmd
            daBal.Fill(dsBal)
            balance = dsBal.Tables(0).Rows(0)("balance").ToString
        Catch ex As Exception
            balance = "Failure|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
            dsBal.Clear()
            daBal.Dispose()
        End Try
        Return balance
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetReportList() As System.Collections.Generic.IList(Of Reports)
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRep As New OracleDataAdapter
        Dim dsRep As New DataSet()
        Dim RepList As New System.Collections.Generic.List(Of Reports)
        Dim l_reports As New Reports
        Dim query As String = String.Empty

        Try
            query = " SELECT " & _
                                " glr.rpt_id " & _
                                ", glr.name " & _
                                ", glr.title " & _
                    " FROM " & _
                                " gl_reports glr " & _
                    " ORDER BY " & _
                                " glr.name "

            cmd = New OracleCommand(query, con)
            daRep.SelectCommand = cmd
            daRep.Fill(dsRep)

            For Each drRep As DataRow In dsRep.Tables(0).Rows
                l_reports = New Reports
                l_reports.RepID = drRep("rpt_id").ToString
                l_reports.RepName = drRep("name").ToString
                l_reports.RepTitle = drRep("title").ToString
                l_reports.ErrMsg = "SUCCESS"
                RepList.Add(l_reports)
            Next
        Catch ex As Exception
            l_reports = New Reports
            l_reports.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepList.Add(l_reports)
        Finally
            dsRep.Clear()
            daRep.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RepList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetReportGrpList(ByVal RepID As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of ReportGroups)
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRepGrp As New OracleDataAdapter
        Dim dsRepGrp As New DataSet()
        Dim RepGrpList As New System.Collections.Generic.List(Of ReportGroups)
        Dim l_report_groups As New ReportGroups
        Dim query As String = String.Empty

        sortExpression = If(sortExpression = String.Empty, "glrg.display_seq, glrg.name", sortExpression)
        Try
            query = " SELECT " & _
                                " glrg.rg_id " & _
                                ", glrg.name " & _
                                ", glrg.display_multiply_factor " & _
                    " FROM " & _
                                " gl_report_groups glrg " & _
                    " WHERE " & _
                                " glrg.rpt_id =" & RepID & _
                    " ORDER BY " & sortExpression


            cmd = New OracleCommand(query, con)
            daRepGrp.SelectCommand = cmd
            daRepGrp.Fill(dsRepGrp)

            For Each drRep As DataRow In dsRepGrp.Tables(0).Rows
                l_report_groups = New ReportGroups
                l_report_groups.RepGrpID = drRep("rg_id").ToString
                l_report_groups.RepGrpName = drRep("name").ToString
                l_report_groups.DispFact = drRep("display_multiply_factor").ToString
                l_report_groups.ErrMsg = "SUCCESS"
                RepGrpList.Add(l_report_groups)
            Next
        Catch ex As Exception
            l_report_groups = New ReportGroups
            l_report_groups.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepGrpList.Add(l_report_groups)
        Finally
            dsRepGrp.Clear()
            daRepGrp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RepGrpList
    End Function

    '' Added by Balkis on 16-Dec-2014, To check whether the account is an expense account or not.
    <WebMethod(EnableSession:=True)>
    Public Function ChkExpenseAccount(ByVal accID As String) As Boolean
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result As Boolean = True

        Try
            con.Open()
            Dim query As String = " SELECT " & _
                                           " at.category " & _
                                  " FROM " & _
                                           " accounts acc JOIN accnt_types at ON (acc.acc_typ_id = at.acc_typ_id) " & _
                                  " WHERE " & _
                                           " acc.acc_id = " & accID

            cmd = New OracleCommand(query, con)
            If cmd.ExecuteScalar.ToString().ToUpper <> "EXPENSE" Then
                result = False
            End If

        Catch ex As Exception
            result = "Failure|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetBankAccountsList(ByVal sortExpression As String) As System.Collections.Generic.IList(Of BankAccounts)
        Dim conAcc As New OracleConnection
        conAcc.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdBnkAcc As New OracleCommand
        Dim daBnkAcc As New OracleDataAdapter
        Dim dsBnkAcc As New DataSet()
        Dim BnkAccList As New System.Collections.Generic.List(Of BankAccounts)
        Dim l_bnk_accounts As New BankAccounts
        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "AccCode", sortExpression)

        Try
            conAcc.Open()
            query = " SELECT * FROM ( " & _
                                            " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) r_num " & _
                                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                            " FROM ( " & _
                                                        " SELECT " & _
                                                                    " bnk_acc_code          AccCode " & _
                                                                    " , description         AccDesc " & _
                                                                    " , bnk_acc_num         AccNum " & _
                                                                    " , bnk_acc_id          BnkAccID " & _
                                                                    " , bnk_acc_pkg.bnk_acc_cash_account(bnk_acc_id) CashAccID " & _
                                                                    " , (SELECT a.acc_num FROM accounts a WHERE a.acc_id = bnk_acc_pkg.bnk_acc_cash_account(bnk_acc_id)) CashAccNum " & _
                                                        " FROM " & _
                                                                    " bank_accounts " & _
                                                        " ORDER BY " & _
                                                                    " bnk_acc_code " & _
                                            " ) q " & _
                                  " ) "

            cmdBnkAcc = New OracleCommand(query, conAcc)
            daBnkAcc.SelectCommand = cmdBnkAcc
            daBnkAcc.Fill(dsBnkAcc)

            For Each drAcc As DataRow In dsBnkAcc.Tables(0).Rows
                l_bnk_accounts = New BankAccounts
                l_bnk_accounts.AccCode = drAcc("AccCode").ToString
                l_bnk_accounts.AccDesc = drAcc("AccDesc").ToString
                l_bnk_accounts.AccNum = drAcc("AccNum").ToString
                l_bnk_accounts.BnkAccID = drAcc("BnkAccID").ToString
                l_bnk_accounts.CashAccID = drAcc("CashAccID").ToString
                l_bnk_accounts.CashAccNum = drAcc("CashAccNum").ToString
                l_bnk_accounts.ErrMsg = "SUCCESS"
                BnkAccList.Add(l_bnk_accounts)
            Next
        Catch ex As Exception
            l_bnk_accounts = New BankAccounts
            l_bnk_accounts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BnkAccList.Add(l_bnk_accounts)
        Finally
            dsBnkAcc.Clear()
            daBnkAcc.Dispose()
            cmdBnkAcc.Dispose()
            conAcc.Close()
        End Try

        Return BnkAccList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function RunReports(ByVal rptfiename As String, ByVal rptdesformat As String, ByVal rptparamlist As String) As String

        Dim constr As New OracleConnection
        constr.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdquery As New OracleCommand
        Dim query As String = String.Empty

        ' Local Variables for forming the URL
        Dim rptservername, rptserverip, rptexecutable, nSeqNum As OracleParameter
        Dim rptlocalservername As String = ""
        Dim rptconnstring As String = ""
        Dim rptdestformat As String = ""
        Dim rptfileextension As String = ""
        Dim path As String
        Dim retmsg As String = "Success"
        Dim desname As String = ""


        ' Get the Connection String
        If Session("UserName") Is Nothing And Session("port_blob_dir") Is Nothing Then
            Server.Transfer("~/WelcomeScreen.aspx")
        Else
            rptconnstring = Session("UserName") + "/" + Session("login_pwd") + "@" + Session("login_db")
        End If

        ' Get the Local Host Name
        Try
            constr.Open()
            cmdquery = New OracleCommand("ACC_PKG.GET_RPT_CONFIG", constr)
            cmdquery.CommandType = Data.CommandType.StoredProcedure

            rptserverip = New OracleParameter("O_HOST_NAME", OracleDbType.Varchar2, 500)
            rptserverip.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptserverip)

            rptexecutable = New OracleParameter("O_EXECUTABLE", OracleDbType.Varchar2, 500)
            rptexecutable.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptexecutable)

            nSeqNum = New OracleParameter("O_RANDOM_NUMBER", OracleDbType.Varchar2, 500)
            nSeqNum.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(nSeqNum)

            rptservername = New OracleParameter("O_REP_SERVER", OracleDbType.Varchar2, 500)
            rptservername.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptservername)

            cmdquery.ExecuteNonQuery()

            rptserverip.Value = rptserverip.Value.ToString()
            rptexecutable.Value = rptexecutable.Value.ToString()
            nSeqNum.Value = nSeqNum.Value.ToString()
            rptservername.Value = rptservername.Value.ToString()

        Catch ex As Exception
            retmsg = ex.Message.ToString.Replace("""", "'")
            cmdquery.Dispose()
            constr.Close()
            Return retmsg
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try

        ' Check the delimited format
        If rptdesformat = "DELIMITEDDATA" Then
            rptdestformat = "DELIMITED+DELIMETED_HDR=YES"
            rptfileextension = ".xls"

        ElseIf rptdesformat = "EXCEL" Then
            rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
            rptfileextension = ".xls"

        Else
            rptdestformat = rptdesformat
            rptfileextension = ".pdf"
        End If

        ' Form the destination name
        desname = rptfiename & "_" & nSeqNum.Value & rptfileextension

        'Forming the URL
        path = "http://" & rptserverip.Value & rptexecutable.Value & "?report=" & rptfiename & ".rdf+server=" & rptservername.Value & "+userid=" & rptconnstring & "+destype=FILE" & "+desformat=" & rptdestformat & "+desname=" & Session("file_blob_dir") & desname & rptparamlist


        ' Run the Job
        Dim mess As New OracleParameter
        Try
            constr.Open()
            query = " DECLARE " & _
                    "   l_http_req  UTL_HTTP.REQ ; " & _
                    "   l_http_resp UTL_HTTP.RESP ; " & _
                    " BEGIN " & _
                    "   UTL_HTTP.SET_TRANSFER_TIMEOUT(3600) ; " & _
                    "   l_http_req := UTL_HTTP.BEGIN_REQUEST('" & path & "') ; " & _
                    "   l_http_resp := UTL_HTTP.GET_RESPONSE(l_http_req) ; " & _
                    "   IF l_http_resp.status_code <> '200' THEN " & _
                    "       :P_MESSAGE := 'Status - ' || l_http_resp.status_code || ' Reason - ' || l_http_resp.reason_phrase ;" & _
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "       RETURN ; " & _
                    "   END IF ;" & _
                    "   UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "   :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                    "   WHEN OTHERS THEN " & _
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "       :P_MESSAGE := SQLERRM ;" & _
                    " END ; "

            cmdquery = New OracleCommand(query, constr)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            mess.Direction = ParameterDirection.Output
            cmdquery.Parameters.Add(mess)
            cmdquery.ExecuteNonQuery()
            mess.Value = mess.Value.ToString()
            If mess.Value <> "SUCCESS" Then
                retmsg = mess.Value.ToString.Replace("""", "'")
                Return retmsg
            End If
        Catch ex As Exception
            retmsg = ex.Message.ToString.Replace("""", "'")
            Return retmsg
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try

        ' Read from blob directory
        Dim filepath As String = Session("port_blob_dir") + desname

        If File.Exists(filepath) Then
            HttpContext.Current.Response.Clear()

            HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & desname)

            ' To make the content type into correct format as it opens as HTML file
            If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(desname, 4)) = ".PDF" Then
                HttpContext.Current.Response.ContentType = "application/pdf"
            Else
                HttpContext.Current.Response.ContentType = "application/octet-stream"
            End If
            HttpContext.Current.Response.TransmitFile(filepath)
        End If
        HttpContext.Current.Response.End()

        Return retmsg
    End Function

    '' Added by Saranya. A to get file for report pages
    <WebMethod(EnableSession:=True)>
    Public Function GetReportFileName(ByVal rptfiename As String, ByVal rptdesformat As String, ByVal rptparamlist As String) As String

        Dim constr As New OracleConnection
        constr.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdquery As New OracleCommand
        Dim query As String = String.Empty

        ' Local Variables for forming the URL
        Dim rptservername, rptserverip, rptexecutable, nSeqNum As OracleParameter
        Dim _FileName As String
        Dim rptlocalservername As String = ""
        Dim rptconnstring As String = ""
        Dim rptdestformat As String = ""
        Dim rptfileextension As String = ""
        Dim path As String
        Dim retmsg As String = "SUCCESS"
        Dim desname As String = ""
        Dim retval As String = ""


        ' Get the Connection String
        If Session("UserName") Is Nothing And Session("port_blob_dir") Is Nothing Then
            Server.Transfer("~/WelcomeScreen.aspx")
        Else
            rptconnstring = Session("UserName") + "/" + Session("login_pwd") + "@" + Session("login_db")
        End If

        ' Get the Local Host Name
        Try
            constr.Open()
            cmdquery = New OracleCommand("ACC_PKG.GET_RPT_CONFIG", constr)
            cmdquery.CommandType = Data.CommandType.StoredProcedure

            rptserverip = New OracleParameter("O_HOST_NAME", OracleDbType.Varchar2, 500)
            rptserverip.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptserverip)

            rptexecutable = New OracleParameter("O_EXECUTABLE", OracleDbType.Varchar2, 500)
            rptexecutable.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptexecutable)

            nSeqNum = New OracleParameter("O_RANDOM_NUMBER", OracleDbType.Varchar2, 500)
            nSeqNum.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(nSeqNum)

            rptservername = New OracleParameter("O_REP_SERVER", OracleDbType.Varchar2, 500)
            rptservername.Direction = Data.ParameterDirection.Output
            cmdquery.Parameters.Add(rptservername)

            cmdquery.ExecuteNonQuery()

            rptserverip.Value = rptserverip.Value.ToString()
            rptexecutable.Value = rptexecutable.Value.ToString()
            nSeqNum.Value = nSeqNum.Value.ToString()
            rptservername.Value = rptservername.Value.ToString()

        Catch ex As Exception
            retmsg = ex.Message.ToString.Replace("""", "'")
            cmdquery.Dispose()
            constr.Close()
            Return retmsg
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try
        ' Check the delimited format
        If rptdesformat = "DELIMITEDDATA" Then
            rptdestformat = "DELIMITED+DELIMETED_HDR=YES"
            rptfileextension = ".xls"

        ElseIf rptdesformat = "EXCEL" Then
            rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
            rptfileextension = ".xls"

        Else
            rptdestformat = rptdesformat
            rptfileextension = ".pdf"
        End If

        ' Form the destination name
        desname = rptfiename & "_" & nSeqNum.Value & rptfileextension

        'Forming the URL
        path = "http://" & rptserverip.Value & rptexecutable.Value & "?report=" & rptfiename & ".rdf+server=" & rptservername.Value & "+userid=" & rptconnstring & "+destype=FILE" & "+desformat=" & rptdestformat & "+desname=" & Session("file_blob_dir") & desname & rptparamlist


        ' Run the Job
        Dim mess As New OracleParameter
        Try
            constr.Open()
            query = " DECLARE " & _
                    "   l_http_req  UTL_HTTP.REQ ; " & _
                    "   l_http_resp UTL_HTTP.RESP ; " & _
                    " BEGIN " & _
                    "   UTL_HTTP.SET_TRANSFER_TIMEOUT(3600) ; " & _
                    "   l_http_req := UTL_HTTP.BEGIN_REQUEST('" & path & "') ; " & _
                    "   l_http_resp := UTL_HTTP.GET_RESPONSE(l_http_req) ; " & _
                    "   IF l_http_resp.status_code <> '200' THEN " & _
                    "       :P_MESSAGE := 'Status - ' || l_http_resp.status_code || ' Reason - ' || l_http_resp.reason_phrase ;" & _
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "       RETURN ; " & _
                    "   END IF ;" & _
                    "   UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "   :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                    "   WHEN OTHERS THEN " & _
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
                    "       :P_MESSAGE := SQLERRM ;" & _
                    " END ; "

            cmdquery = New OracleCommand(query, constr)
            mess = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            mess.Direction = ParameterDirection.Output
            cmdquery.Parameters.Add(mess)
            cmdquery.ExecuteNonQuery()
            mess.Value = mess.Value.ToString()
            If mess.Value <> "SUCCESS" Then
                retmsg = mess.Value.ToString.Replace("""", "'")
                Return retmsg
            End If
        Catch ex As Exception
            retmsg = ex.Message.ToString.Replace("""", "'")
            Return retmsg
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try


        ' Connection Open string


        '' Read from blob directory
        Dim filepath As String = Session("port_blob_dir") + desname
        If File.Exists(filepath) Then
            _FileName = desname
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        retval = String.Format("{0}|{1}", retmsg, _FileName)

        Return retval
    End Function
    '' Webmethod to show any file from Blob directory to browser
    <WebMethod(EnableSession:=True)> _
    Public Sub ShowBlobDirFile(ByVal fileNameWithExt As String)

        Dim filepath As String = Session("port_blob_dir") & fileNameWithExt

        If File.Exists(filepath) Then
            HttpContext.Current.Response.Clear()

            HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & fileNameWithExt)

            ' To make the content type into correct format as it opens as HTML file
            If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileNameWithExt, 4)) = ".PDF" Then
                HttpContext.Current.Response.ContentType = "application/pdf"
            Else
                HttpContext.Current.Response.ContentType = "application/octet-stream"
            End If
            HttpContext.Current.Response.TransmitFile(filepath)
        End If
        HttpContext.Current.Response.End()
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Function GetInvoicesList(ByVal ptyID As String, ByVal dueDate As String, ByVal bil_type As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of InvoicesList)
        Dim conInv As New OracleConnection
        conInv.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdInv As New OracleCommand
        Dim daInv As New OracleDataAdapter
        Dim dsInv As New DataSet()
        Dim InvList As New System.Collections.Generic.List(Of InvoicesList)
        Dim l_Inv_List As New InvoicesList
        Dim query As String = String.Empty
        Dim where As String
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "BillID DESC", sortExpression)

        Try
            conInv.Open()
            If dueDate = "" Then
                If bil_type = "MEMO" Then
                    where = "AND b.bil_type='C' AND b.memo_type is NOT NULL"
                ElseIf bil_type = "C" Then
                    where = "AND b.bil_type='C' AND b.memo_type is NULL"
                Else
                    where = "AND b.bil_type='V' AND b.memo_type is NULL"
                End If
                query = " SELECT * FROM ( " & _
                                            " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) r_num " & _
                                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                            " FROM ( " & _
                                                        " SELECT " & _
                                                                    " b.inv_num                 InvNum " & _
                                                                    " , b.date_billed           DateBilled " & _
                                                                    " , b.date_due              DateDue" & _
                                                                    " , b.gl_date               GLDate" & _
                                                                    " , b.bil_id                BillID" & _
                                                                    " , b.po_num                PONum" & _
                                                                    " , b.memo                  memo" & _
                                                                    " , bil_pkg.bil_amount(b.bil_id)    amount" & _
                                                                    " , bil_pkg.bil_balance(b.bil_id,TRUNC(SYSDATE))   balance" & _
                                                                    " , ROW_NUMBER() OVER (ORDER BY b.bil_id  DESC) RNUM" & _
                                                        " FROM " & _
                                                                    " bills b" & _
                                                        " WHERE " & _
                                                                    " b.pty_id = " & ptyID & where & _
                                                        " ORDER BY " & _
                                                                    " b.bil_id DESC " & _
                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                  " ) "
            Else
                query = " SELECT * FROM ( " & _
                                            " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) r_num " & _
                                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                            " FROM ( " & _
                                                        " SELECT " & _
                                                                    " b.inv_num                                     InvNum " & _
                                                                    " , b.date_billed                               DateBilled " & _
                                                                    " , b.date_due	                                DateDue " & _
                                                                    " , b.gl_date                                   GLDate " & _
                                                                    " , b.bil_id                                    BillID " & _
                                                                    " , ROW_NUMBER() OVER (ORDER BY b.bil_id  DESC) RNUM" & _
                                                                    " , bil_pkg.bil_amount(b.bil_id)                amount" & _
                                                                    " , bil_pkg.bil_balance(b.bil_id, SYSDATE)	    balance" & _
                                                                    " , (SELECT NVL(SUM(p.amount),0) FROM payments p WHERE p.bil_id=b.bil_id AND p.pym_date > SYSDATE) bil_paid_amount" & _
                                                                    " , (SELECT NVL(SUM(p.amount),0) FROM payments p WHERE p.bil_id=b.bil_id AND p.pym_date > SYSDATE) future_pay" & _
                                                        " FROM " & _
                                                                    " bills b" & _
                                                        " WHERE " & _
                                                                    " b.pty_id = " & ptyID & _
                                                                    " AND date_due <= NVL(TO_DATE('" & dueDate & "','MM-DD-YYYY'), SYSDATE) " & _
                                                                    " AND bil_pkg.bil_amount(b.bil_id) <> 0 " & _
                                                                    " AND bil_pkg.bil_balance(b.bil_id, SYSDATE) <> 0 " & _
                                                                    " AND bil_type in ('" & bil_type & "')" & _
                                                                    " AND memo_type is NULL " & _
                                                        " ORDER BY " & _
                                                                    " b.bil_id DESC " & _
                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                  " ) "
            End If


            cmdInv = New OracleCommand(query, conInv)
            daInv.SelectCommand = cmdInv
            daInv.Fill(dsInv)

            For Each drInv As DataRow In dsInv.Tables(0).Rows
                l_Inv_List = New InvoicesList
                l_Inv_List.InvNum = drInv("InvNum").ToString
                l_Inv_List.DateBilled = drInv("DateBilled").ToString
                l_Inv_List.DateDue = drInv("DateDue").ToString
                l_Inv_List.GLDate = drInv("GLDate").ToString
                l_Inv_List.BillID = drInv("BillID").ToString
                l_Inv_List.Amount = drInv("amount").ToString
                l_Inv_List.RNUM = drInv("RNUM").ToString
                If dueDate <> "" Then
                    l_Inv_List.Balance = drInv("balance").ToString
                    l_Inv_List.future_pay = drInv("future_pay").ToString
                    l_Inv_List.bil_paid_amount = drInv("bil_paid_amount").ToString
                Else
                    l_Inv_List.Balance = drInv("balance").ToString
                    l_Inv_List.PONum = drInv("PONum").ToString
                    l_Inv_List.Memo = drInv("Memo").ToString
                End If
                l_Inv_List.ErrMsg = "SUCCESS"
                InvList.Add(l_Inv_List)
            Next
        Catch ex As Exception
            l_Inv_List = New InvoicesList
            l_Inv_List.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InvList.Add(l_Inv_List)
        Finally
            dsInv.Clear()
            daInv.Dispose()
            cmdInv.Dispose()
            conInv.Close()
        End Try

        Return InvList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function ValidateGLDate(ByVal glDate As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"
        Dim query As String = ""

        Try
            con.Open()
            query = "SELECT gl_pkg.gl_date_chk_msg('" & glDate & "') FROM dual"
            cmd = New OracleCommand(query, con)
            retMsg = retMsg + cmd.ExecuteScalar.ToString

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

    ''Added by Balkis on 24-Apr-2015
    <WebMethod(EnableSession:=True)>
    Public Function validateBankAccount(ByVal BnkAccCode As String) As Array
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAcc As New OracleDataAdapter
        Dim dsAcc As New DataSet
        Dim query As String
        Dim result(5) As String

        Try
            query = " SELECT " & _
                            " ba.bnk_acc_id         BnkAccID" & _
                            " , ba.bnk_acc_code      BnkAccCode " & _
                            " , ba.description	    Description	 " & _
                            " , ba.bnk_acc_num       BnkAccNum " & _
                            " , bnk_acc_pkg.bnk_acc_cash_account(bnk_acc_id) CashAccID " & _
                            " , (SELECT a.acc_num FROM accounts a WHERE a.acc_id = bnk_acc_pkg.bnk_acc_cash_account(bnk_acc_id)) CashAccNum " & _
                    " FROM " & _
                            " bank_accounts ba " & _
                    " WHERE ba.bnk_acc_code LIKE '" & BnkAccCode.ToUpper & "'"

            cmd = New OracleCommand(query, con)
            daAcc.SelectCommand = cmd
            daAcc.Fill(dsAcc)
            If dsAcc.Tables(0).Rows.Count > 0 Then
                result(0) = dsAcc.Tables(0).Rows(0)("BnkAccID").ToString
                result(1) = dsAcc.Tables(0).Rows(0)("BnkAccCode").ToString
                result(2) = dsAcc.Tables(0).Rows(0)("Description").ToString
                result(3) = dsAcc.Tables(0).Rows(0)("BnkAccNum").ToString
                result(4) = dsAcc.Tables(0).Rows(0)("CashAccID").ToString
                result(5) = dsAcc.Tables(0).Rows(0)("CashAccNum").ToString
            End If
        Catch ex As Exception
            result(1) = "Failure|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
            dsAcc.Clear()
            daAcc.Dispose()
        End Try
        Return result
    End Function

    Public Class Party
        Private _ptyID As String
        Private _Name As String
        Private _PtyNum As String
        Private _Address As String
        Private _Address2 As String
        Private _City As String
        Private _State As String
        Private _Zip As String
        Private _ZipExt As String
        Private _accID As String
        Private _accNum As String
        Private _accName As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property

        Public Property Address() As String
            Get
                Return Me._Address
            End Get
            Set(ByVal value As String)
                If Me._Address <> value Then
                    Me._Address = value
                End If
            End Set
        End Property

        Public Property Address2() As String
            Get
                Return Me._Address2
            End Get
            Set(ByVal value As String)
                If Me._Address2 <> value Then
                    Me._Address2 = value
                End If
            End Set
        End Property

        Public Property City() As String
            Get
                Return Me._City
            End Get
            Set(ByVal value As String)
                If Me._City <> value Then
                    Me._City = value
                End If
            End Set
        End Property

        Public Property State() As String
            Get
                Return Me._State
            End Get
            Set(ByVal value As String)
                If Me._State <> value Then
                    Me._State = value
                End If
            End Set
        End Property

        Public Property Zip() As String
            Get
                Return Me._Zip
            End Get
            Set(ByVal value As String)
                If Me._Zip <> value Then
                    Me._Zip = value
                End If
            End Set
        End Property

        Public Property ZipExt() As String
            Get
                Return Me._ZipExt
            End Get
            Set(ByVal value As String)
                If Me._ZipExt <> value Then
                    Me._ZipExt = value
                End If
            End Set
        End Property

        Public Property AccID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property AccNum() As String
            Get
                Return Me._accNum
            End Get
            Set(ByVal value As String)
                If Me._accNum <> value Then
                    Me._accNum = value
                End If
            End Set
        End Property

        Public Property AccName() As String
            Get
                Return Me._accName
            End Get
            Set(ByVal value As String)
                If Me._accName <> value Then
                    Me._accName = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    Public Class Accounts
        Private _AccID As String
        Private _AccNum As String
        Private _AccName As String
        Private _AccType As String
        Private _Category As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property AccID() As String
            Get
                Return Me._AccID
            End Get
            Set(ByVal value As String)
                If Me._AccID <> value Then
                    Me._AccID = value
                End If
            End Set
        End Property

        Public Property AccNum() As String
            Get
                Return Me._AccNum
            End Get
            Set(ByVal value As String)
                If Me._AccNum <> value Then
                    Me._AccNum = value
                End If
            End Set
        End Property

        Public Property AccName() As String
            Get
                Return Me._AccName
            End Get
            Set(ByVal value As String)
                If Me._AccName <> value Then
                    Me._AccName = value
                End If
            End Set
        End Property

        Public Property AccType() As String
            Get
                Return Me._AccType
            End Get
            Set(ByVal value As String)
                If Me._AccType <> value Then
                    Me._AccType = value
                End If
            End Set
        End Property

        Public Property Category() As String
            Get
                Return Me._Category
            End Get
            Set(ByVal value As String)
                If Me._Category <> value Then
                    Me._Category = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    Public Class BankAccounts
        Private _AccCode As String
        Private _AccDesc As String
        Private _AccNum As String
        Private _ErrMsg As String
        Private _BnkAccID As String
        Private _CashAccID As String
        Private _CashAccNum As String

        Public Property AccCode As String
            Get
                Return Me._AccCode
            End Get
            Set(ByVal value As String)
                If Me._AccCode <> value Then
                    Me._AccCode = value
                End If
            End Set
        End Property

        Public Property AccDesc As String
            Get
                Return Me._AccDesc
            End Get
            Set(ByVal value As String)
                If Me._AccDesc <> value Then
                    Me._AccDesc = value
                End If
            End Set
        End Property

        Public Property AccNum As String
            Get
                Return Me._AccNum
            End Get
            Set(ByVal value As String)
                If Me._AccNum <> value Then
                    Me._AccNum = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property BnkAccID As String
            Get
                Return Me._BnkAccID
            End Get
            Set(ByVal value As String)
                If Me._BnkAccID <> value Then
                    Me._BnkAccID = value
                End If
            End Set
        End Property

        Public Property CashAccID As String
            Get
                Return Me._CashAccID
            End Get
            Set(ByVal value As String)
                If Me._CashAccID <> value Then
                    Me._CashAccID = value
                End If
            End Set
        End Property

        Public Property CashAccNum As String
            Get
                Return Me._CashAccNum
            End Get
            Set(ByVal value As String)
                If Me._CashAccNum <> value Then
                    Me._CashAccNum = value
                End If
            End Set
        End Property
    End Class

    Public Class Reports
        Private _RepID As String
        Private _RepName As String
        Private _RepTitle As String
        Private _ErrMsg As String
        Public Property RepID() As String
            Get
                Return Me._RepID
            End Get
            Set(ByVal value As String)
                If Me._RepID <> value Then
                    Me._RepID = value
                End If
            End Set
        End Property

        Public Property RepName As String
            Get
                Return _RepName
            End Get
            Set(ByVal value As String)
                If Me._RepName <> value Then
                    Me._RepName = value
                End If
            End Set
        End Property

        Public Property RepTitle As String
            Get
                Return Me._RepTitle
            End Get
            Set(ByVal value As String)
                If Me._RepTitle <> value Then
                    Me._RepTitle = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ReportGroups
        Private _RepGrpID As String
        Private _RepGrpName As String
        Private _DispFact As String
        Private _ErrMsg As String
        Public Property RepGrpID() As String
            Get
                Return Me._RepGrpID
            End Get
            Set(ByVal value As String)
                If Me._RepGrpID <> value Then
                    Me._RepGrpID = value
                End If
            End Set
        End Property

        Public Property RepGrpName As String
            Get
                Return Me._RepGrpName
            End Get
            Set(ByVal value As String)
                If Me._RepGrpName <> value Then
                    Me._RepGrpName = value
                End If
            End Set
        End Property

        Public Property DispFact As String
            Get
                Return Me._DispFact
            End Get
            Set(ByVal value As String)
                If Me._DispFact <> value Then
                    Me._DispFact = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class InvoicesList
        Private _InvNum As String
        Private _DateBilled As Date
        Private _DateDue As Date
        Private _GLDate As Date
        Private _BillID As String
        Private _PONum As String
        Private _Memo As String
        Private _RNUM As String
        Private _Amount As Double
        Private _Balance As Double
        Private _future_pay As Int32
        Private _bil_paid_amount As Double
        Private _ErrMsg As String

        Public Property InvNum As String
            Get
                Return Me._InvNum
            End Get
            Set(ByVal value As String)
                If Me._InvNum <> value Then
                    Me._InvNum = value
                End If
            End Set
        End Property

        Public Property DateBilled As Date
            Get
                Return Me._DateBilled
            End Get
            Set(ByVal value As Date)
                If Me._DateBilled <> value Then
                    Me._DateBilled = value
                End If
            End Set
        End Property

        Public Property DateDue As Date
            Get
                Return Me._DateDue
            End Get
            Set(ByVal value As Date)
                If Me._DateDue <> value Then
                    Me._DateDue = value
                End If
            End Set
        End Property

        Public Property GLDate As Date
            Get
                Return Me._GLDate
            End Get
            Set(ByVal value As Date)
                If Me._GLDate <> value Then
                    Me._GLDate = value
                End If
            End Set
        End Property

        Public Property BillID As String
            Get
                Return Me._BillID
            End Get
            Set(ByVal value As String)
                If Me._BillID <> value Then
                    Me._BillID = value
                End If
            End Set
        End Property

        Public Property PONum As String
            Get
                Return Me._PONum
            End Get
            Set(ByVal value As String)
                If Me._PONum <> value Then
                    Me._PONum = value
                End If
            End Set
        End Property

        Public Property Memo As String
            Get
                Return Me._Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
                End If
            End Set
        End Property

        Public Property RNUM As String
            Get
                Return Me._RNUM
            End Get
            Set(ByVal value As String)
                If Me._RNUM <> value Then
                    Me._RNUM = value
                End If
            End Set
        End Property

        Public Property Amount As Double
            Get
                Return Me._Amount
            End Get
            Set(ByVal value As Double)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property

        Public Property Balance As Double
            Get
                Return Me._Balance
            End Get
            Set(ByVal value As Double)
                If Me._Balance <> value Then
                    Me._Balance = value
                End If
            End Set
        End Property

        Public Property future_pay As Int32
            Get
                Return Me._future_pay
            End Get
            Set(ByVal value As Int32)
                If Me._future_pay <> value Then
                    Me._future_pay = value
                End If
            End Set
        End Property

        Public Property bil_paid_amount As Double
            Get
                Return Me._bil_paid_amount
            End Get
            Set(ByVal value As Double)
                If Me._bil_paid_amount <> value Then
                    Me._bil_paid_amount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    '' Added By Vignesh Babu.S.S on 05-30-2017
    <WebMethod()> _
    Public Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    '' Added By Vignesh Babu.S.S on 05-30-2017
    <WebMethod(EnableSession:=True)> _
    Public Function GetServerCurrentDate() As Date
        Return Date.Today
    End Function
    '' Added By Saranya.A on 10-17-2017
    <WebMethod(EnableSession:=True)> _
    Public Function GetReportCount(ByVal reportname As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim Count As Integer = 0
        Dim result As String = "SUCCESS|"

        con.ConnectionString = l_ConnStr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Try
            con.Open()
            query = " SELECT " & _
                             " count(*) " & _
                    " FROM " & _
                             " gl_reports " & _
                    " WHERE " & _
                             " name = '" & reportname.ToString & "'"

            cmd = New OracleCommand(query, con)
            Count = cmd.ExecuteScalar.ToString
            result = result + Count.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

End Class