'==========================================================================
'' Purpose: To get and save Vendor Informations.
''=========================================================================
'' User Controls Used:
''
''      UserControl Name                          Created By
''=========================================================================
''      ucAccounts.ascx                             Balkis
''
''=========================================================================
'' Modification History:
''
'' Who                             When                         What
'' -----                         ---------                    ----------
'' Santhi                       17-Nov-2014                   Initial
''
'' Santhi                       24-Aug-15                     Remove MyConnStr in sdsVendorData
''
'' Vijaya Vaishnavi.J.M         18-May-2017                   Client Conversion
''
'' Vijaya Vaishnavi.J.M         17-Jul-2017                   Added P_PTY_TYP_CODE defaulf value to "V"
''
'' Saranya A                    23-Mar-2020                   Change the datatype of oracleparameter from 'varchar' into 'char' for OrcleMigration 
''
'' Vijaya Vaishnavi.J.M         13-Apr-2020                   Oracle Data Access Changes and checked all basic functionalities.
''
'' Vijaya Vaishnavi.J.M         18-Jun-2020                   To add ToString() for Oracle Data Access Changes in VendorDataSave function.
''=========================================================================
'' Grid Used
'' 1.  rgVendorData  - EntityDataSource - sdsVendorData
''=========================================================================

Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Collections.Generic
Imports System.Data

Partial Class Maintenance_VendorData
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetVendorData(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As String) As System.Collections.Generic.IList(Of VendorData)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daVendorData As New OracleDataAdapter
        Dim dsVendorData As New DataSet
        Dim l_sortExpression As String
        Dim Query As String
        Dim VendorDataList As New System.Collections.Generic.List(Of VendorData)
        Dim l_vendordata As New VendorData
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_constr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            l_vendordata = New VendorData
            l_vendordata.ErrMsg = "Session Expired"
            VendorDataList.Add(l_vendordata)
            Return VendorDataList
        End If

        If filterExpList <> "" Then
            filterExpList = Replace(filterExpList, "phone1", "UPPER(phone1)")
            filterExpList = Replace(filterExpList, "phone2", "UPPER(phone2)")
            filterExpList = Replace(filterExpList, "phone3", "UPPER(phone3)")
            filterExpList = Replace(filterExpList, "fax", "UPPER(fax)")
            filterExpList = Replace(filterExpList, "e_m", "UPPER(e_m)")
            filterExpList = Replace(filterExpList, "web", "UPPER(web)")
            filterExpList = Replace(filterExpList, "memo", "UPPER(memo)")
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " , pty_id"
        Else
            l_sortExpression = " ORDER BY party_num ASC , pty_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = "SELECT " & _
                             " * " & _
                    " FROM " & _
                            " ( " & _
                                    " SELECT " & _
                                                " q.* " & _
                                                " , Count(*) OVER()	VendorDataCount " & _
                                                " , ROW_NUMBER()   OVER ( " & l_sortExpression & " ) rnum " & _
                                                " , MAX(ROWNUM)   OVER( PARTITION BY 1 )   rows_count " & _
                                        " FROM ( " & _
                                                    " SELECT  " & _
                                                             " pa.pty_id, " & _
                                                             " pa.party_num, " & _
                                                             " pa.name, " & _
                                                             " pa.city, " & _
                                                             " pa.address, " & _
                                                             " pa.address_2                 address2 , " & _
                                                             " pa.state, " & _
                                                             " pa.zip, " & _
                                                             " pa.zip_ext, " & _
                                                             " pa.send_1099_flag, " & _
                                                             " pa.phone_1                   phone1, " & _
                                                             " pa.phone_2                   phone2, " & _
                                                             " pa.phone_3                   phone3, " & _
                                                             " pa.fax, " & _
                                                             " pa.web, " & _
                                                             " pa.memo, " & _
                                                             " pa.e_m, " & _
                                                             " ac.name  acc_name, " & _
                                                             " ac.acc_num, " & _
                                                             " ac.acc_id " & _
                                                      " FROM " & _
                                                                " parties              pa " & _
                                                                " JOIN party_usages    pu  ON  (pu.pty_id = pa.pty_id) " & _
                                                                " JOIN party_types     pt  ON  (pt.pty_typ_id = pu.pty_typ_id) " & _
                                                                " LEFT JOIN accounts        ac  ON  (ac.acc_id = pa.acc_id)  " & _
                                                      " WHERE " & _
                                                                " pt.pty_typ_code IN ('V') " & _
                                                      " ORDER BY " & _
                                                                " pa.party_num ASC " & _
                                            " ) q WHERE   1 = 1 " & filterExpList.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daVendorData.SelectCommand = cmd
            daVendorData.Fill(dsVendorData)

            For Each drVendorData As DataRow In dsVendorData.Tables(0).Rows
                l_vendordata = New VendorData
                l_vendordata.pty_id = drVendorData("pty_id").ToString
                l_vendordata.party_num = drVendorData("party_num").ToString
                l_vendordata.name = drVendorData("name").ToString
                l_vendordata.city = drVendorData("city").ToString
                l_vendordata.address = IIf(drVendorData("address").ToString <> "", drVendorData("address").ToString, "")
                l_vendordata.address2 = IIf(drVendorData("address2").ToString <> "", drVendorData("address2").ToString, "")
                l_vendordata.state = IIf(drVendorData("state").ToString <> "", drVendorData("state").ToString, "")
                l_vendordata.zip = IIf(drVendorData("zip").ToString <> "", drVendorData("zip").ToString, "")
                l_vendordata.zip_ext = IIf(drVendorData("zip_ext").ToString <> "", drVendorData("zip_ext").ToString, "")
                l_vendordata.send_1099_flag = IIf(drVendorData("send_1099_flag").ToString <> "", drVendorData("send_1099_flag").ToString, "")
                l_vendordata.phone1 = IIf(drVendorData("phone1").ToString <> "", drVendorData("phone1").ToString, "")
                l_vendordata.phone2 = IIf(drVendorData("phone2").ToString <> "", drVendorData("phone2").ToString, "")
                l_vendordata.phone3 = IIf(drVendorData("phone3").ToString <> "", drVendorData("phone3").ToString, "")
                l_vendordata.fax = IIf(drVendorData("fax").ToString <> "", drVendorData("fax").ToString, "")
                l_vendordata.web = IIf(drVendorData("web").ToString <> "", drVendorData("web").ToString, "")
                l_vendordata.memo = IIf(drVendorData("memo").ToString <> "", drVendorData("memo").ToString, "")
                l_vendordata.e_m = IIf(drVendorData("e_m").ToString <> "", drVendorData("e_m").ToString, "")
                l_vendordata.acc_name = IIf(drVendorData("acc_name").ToString <> "", drVendorData("acc_name").ToString, "")
                l_vendordata.acc_num = IIf(drVendorData("acc_num").ToString <> "", drVendorData("acc_num").ToString, "")
                l_vendordata.acc_id = IIf(drVendorData("acc_id").ToString <> "", drVendorData("acc_id").ToString, "")
                l_vendordata.RowCount = IIf(drVendorData("VendorDataCount").ToString <> "", drVendorData("VendorDataCount").ToString, "")
                l_vendordata.ErrMsg = "SUCCESS"
                VendorDataList.Add(l_vendordata)
            Next
        Catch ex As Exception
            l_vendordata = New VendorData
            l_vendordata.ErrMsg = ex.Message.ToString.Replace("""", "'")
            VendorDataList.Add(l_vendordata)
        Finally
            dsVendorData.Clear()
            daVendorData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return VendorDataList
    End Function

    Public Class VendorData
        Private _pty_id As String
        Private _party_num As String
        Private _name As String
        Private _city As String
        Private _address As String
        Private _address2 As String
        Private _state As String
        Private _zip As String
        Private _zip_ext As String
        Private _send_1099_flag As String
        Private _phone1 As String
        Private _phone2 As String
        Private _phone3 As String
        Private _fax As String
        Private _web As String
        Private _memo As String
        Private _e_m As String
        Private _acc_name As String
        Private _acc_num As String
        Private _acc_id As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property party_num() As String
            Get
                Return Me._party_num
            End Get
            Set(ByVal value As String)
                If Me._party_num <> value Then
                    Me._party_num = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property address2() As String
            Get
                Return Me._address2
            End Get
            Set(ByVal value As String)
                If Me._address2 <> value Then
                    Me._address2 = value
                End If
            End Set
        End Property

        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property

        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property zip_ext() As String
            Get
                Return Me._zip_ext
            End Get
            Set(ByVal value As String)
                If Me._zip_ext <> value Then
                    Me._zip_ext = value
                End If
            End Set
        End Property

        Public Property send_1099_flag() As String
            Get
                Return Me._send_1099_flag
            End Get
            Set(ByVal value As String)
                If Me._send_1099_flag <> value Then
                    Me._send_1099_flag = value
                End If
            End Set
        End Property

        Public Property phone1() As String
            Get
                Return Me._phone1
            End Get
            Set(ByVal value As String)
                If Me._phone1 <> value Then
                    Me._phone1 = value
                End If
            End Set
        End Property

        Public Property phone2() As String
            Get
                Return Me._phone2
            End Get
            Set(ByVal value As String)
                If Me._phone2 <> value Then
                    Me._phone2 = value
                End If
            End Set
        End Property

        Public Property phone3() As String
            Get
                Return Me._phone3
            End Get
            Set(ByVal value As String)
                If Me._phone3 <> value Then
                    Me._phone3 = value
                End If
            End Set
        End Property

        Public Property fax() As String
            Get
                Return Me._fax
            End Get
            Set(ByVal value As String)
                If Me._fax <> value Then
                    Me._fax = value
                End If
            End Set
        End Property

        Public Property web() As String
            Get
                Return Me._web
            End Get
            Set(ByVal value As String)
                If Me._web <> value Then
                    Me._web = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property e_m() As String
            Get
                Return Me._e_m
            End Get
            Set(ByVal value As String)
                If Me._e_m <> value Then
                    Me._e_m = value
                End If
            End Set
        End Property

        Public Property acc_name() As String
            Get
                Return Me._acc_name
            End Get
            Set(ByVal value As String)
                If Me._acc_name <> value Then
                    Me._acc_name = value
                End If
            End Set
        End Property

        Public Property acc_num() As String
            Get
                Return Me._acc_num
            End Get
            Set(ByVal value As String)
                If Me._acc_num <> value Then
                    Me._acc_num = value
                End If
            End Set
        End Property

        Public Property acc_id() As String
            Get
                Return Me._acc_id
            End Get
            Set(ByVal value As String)
                If Me._acc_id <> value Then
                    Me._acc_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function VendorDataSave(ByVal mode As String, ByVal ptyID As String, ByVal vendorID As String, ByVal vendorName As String, ByVal rtbaddress As String, ByVal rtbLine2 As String, ByVal rtbcity As String,
                                          ByVal rtbstate As String, ByVal rtbzip As String, ByVal rtbzipext As String, ByVal cbsend As String, ByVal rtbMainPhn As String, ByVal rtbcontactphn As String,
                                          ByVal rtbOtherPhn As String, ByVal rtbfax As String, ByVal hfAccID As String, ByVal rtbEmail As String, ByVal rtbWebURL As String, ByVal rtbmemo As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetOracleConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_vendor As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("acc_pkg.manage_party", con)
            cmd.CommandType = CommandType.StoredProcedure
            l_vendor = New OracleParameter("P_PTY_ID", OracleDbType.Int64, 10)
            l_vendor.Direction = ParameterDirection.InputOutput
            If ptyID = "" Then
                l_vendor.Value = DBNull.Value
            Else
                l_vendor.Value = ptyID
            End If
            cmd.Parameters.Add(l_vendor)
            cmd.Parameters.Add("P_PARTY_NUM", OracleDbType.Varchar2, 10).Value = vendorID
            cmd.Parameters.Add("P_NAME", OracleDbType.Varchar2, 40).Value = vendorName
            cmd.Parameters.Add("P_NAME_F", OracleDbType.Varchar2, 20).Value = ""
            cmd.Parameters.Add("P_NAME_MI", OracleDbType.Varchar2, 1).Value = ""
            cmd.Parameters.Add("P_ADDRESS", OracleDbType.Varchar2, 40).Value = rtbaddress
            cmd.Parameters.Add("P_ADDRESS_2", OracleDbType.Varchar2, 40).Value = rtbLine2
            cmd.Parameters.Add("P_CITY", OracleDbType.Varchar2, 15).Value = rtbcity
            cmd.Parameters.Add("P_STATE", OracleDbType.Varchar2, 2).Value = rtbstate
            cmd.Parameters.Add("P_ZIP", OracleDbType.Varchar2, 5).Value = rtbzip
            cmd.Parameters.Add("P_ZIP_EXT", OracleDbType.Varchar2, 4).Value = rtbzipext
            cmd.Parameters.Add("P_SEND_1099_FLAG", OracleDbType.Varchar2, 1).Value = cbsend
            cmd.Parameters.Add("P_PHONE_1", OracleDbType.Varchar2, 20).Value = rtbMainPhn
            cmd.Parameters.Add("P_PHONE_2", OracleDbType.Varchar2, 20).Value = rtbcontactphn
            cmd.Parameters.Add("P_PHONE_3", OracleDbType.Varchar2, 20).Value = rtbOtherPhn
            cmd.Parameters.Add("P_FAX", OracleDbType.Varchar2, 20).Value = rtbfax
            If hfAccID = "" Then
                cmd.Parameters.Add("P_ACC_ID", OracleDbType.Int64, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ACC_ID", OracleDbType.Int64, 10).Value = hfAccID
            End If
            cmd.Parameters.Add("P_E_M", OracleDbType.Varchar2, 50).Value = rtbEmail
            cmd.Parameters.Add("P_WEB", OracleDbType.Varchar2, 100).Value = rtbWebURL
            cmd.Parameters.Add("P_MEMO", OracleDbType.Varchar2, 80).Value = rtbmemo
            cmd.Parameters.Add("P_MODE", OracleDbType.Varchar2, 10).Value = mode
            cmd.Parameters.Add("P_PTY_TYP_CODE", OracleDbType.Varchar2, 10).Value = "V"
            ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString()
            If ErrMsg.Value = "SUCCESS" Then
                result = result + "|" + l_vendor.Value.ToString
            ElseIf ErrMsg.Value.ToString.Contains("ORA-00001") Or ErrMsg.Value.ToString.Contains("DUP_EXISTS") Then
                result = vendorID + "|"
            Else
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
