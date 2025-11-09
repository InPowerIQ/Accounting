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
''=========================================================================
'' Grid Used
'' 1.  rgVendorData  - EntityDataSource - sdsVendorData
''=========================================================================

Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Data

Partial Class Dev_VendorDataClientSide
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
            l_sortExpression = " ORDER BY party_num ASC "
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
                l_vendordata.address = drVendorData("address").ToString
                l_vendordata.address2 = drVendorData("address2").ToString
                l_vendordata.state = drVendorData("state").ToString
                l_vendordata.zip = drVendorData("zip").ToString
                l_vendordata.zip_ext = drVendorData("zip_ext").ToString
                l_vendordata.send_1099_flag = drVendorData("send_1099_flag").ToString
                l_vendordata.phone1 = drVendorData("phone1").ToString
                l_vendordata.phone2 = drVendorData("phone2").ToString
                l_vendordata.phone3 = drVendorData("phone3").ToString
                l_vendordata.fax = drVendorData("fax").ToString
                l_vendordata.web = drVendorData("web").ToString
                l_vendordata.memo = drVendorData("memo").ToString
                l_vendordata.e_m = drVendorData("e_m").ToString
                l_vendordata.acc_name = drVendorData("acc_name").ToString
                l_vendordata.acc_num = drVendorData("acc_num").ToString
                l_vendordata.acc_id = drVendorData("acc_id").ToString
                l_vendordata.RowCount = drVendorData("VendorDataCount").ToString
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
                                          ByVal rtbOtherPhn As String, ByVal rtbfax As String, ByVal rtbDefAcc As String, ByVal rtbEmail As String, ByVal rtbWebURL As String, ByVal rtbmemo As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetOracleConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_vendor As OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If
        Try
            Dim query As String =
                " BEGIN " & _
                                    " IF :P_MODE = 'INSERT' THEN " & _
                                        " INSERT INTO parties " & _
                                            " ( " & _
                                                    "   party_num   " & _
                                                    " , name  " & _
                                                    " , city  " & _
                                                    " , address  " & _
                                                    " , address_2  " & _
                                                    " , state  " & _
                                                    " , zip  " & _
                                                    " , zip_ext	 " & _
                                                    " , send_1099_flag  " & _
                                                    " , phone_1  " & _
                                                    " , phone_2  " & _
                                                    " , phone_3  " & _
                                                    " , fax " & _
                                                    " , web " & _
                                                    " , e_m " & _
                                                    " , memo " & _
                                                    " , acc_id " & _
                                                " ) " & _
                                            " VALUES ( " & _
                                                    "   :P_PARTY_NUM " & _
                                                    " , :P_NAME " & _
                                                    " , :P_CITY " & _
                                                    " , :P_ADDRESS " & _
                                                    " , :P_ADRS " & _
                                                    " , :P_STATE " & _
                                                    " , :P_ZIP " & _
                                                    " , :P_ZIP_EXT " & _
                                                    " , :P_SEND_1099_FLAG " & _
                                                    " , :P_PHONE1 " & _
                                                    " , :P_PHONE2 " & _
                                                    " , :P_PHONE3 " & _
                                                    " , :P_FAX " & _
                                                    " , :P_WEB " & _
                                                    " , :P_E_M " & _
                                                    " , :P_MEMO " & _
                                                    " , :P_ACC_ID " & _
                                            " ) ; " & _
                                    " ELSIF :P_MODE = 'UPDATE' THEN     " & _
                                        " UPDATE  parties " & _
                                        " SET " & _
                                                "   party_num           = :P_PARTY_NUM " & _
                                                " , name	            = :P_NAME " & _
                                                " , city          	    = :P_CITY " & _
                                                " , address	            = :P_ADDRESS " & _
                                                " , address_2	        = :P_ADRS " & _
                                                " , state	            = :P_STATE " & _
                                                " , zip           	    = :P_ZIP " & _
                                                " , zip_ext	            = :P_ZIP_EXT " & _
                                                " , send_1099_flag	    = :P_SEND_1099_FLAG " & _
                                                " , phone_1	            = :P_PHONE1 " & _
                                                " , phone_2	            = :P_PHONE2 " & _
                                                " , phone_3	            = :P_PHONE3 " & _
                                                " , fax           	    = :P_FAX " & _
                                                " , web	                = :P_WEB " & _
                                                " , e_m	                = :P_E_M " & _
                                                " , memo                = :P_MEMO " & _
                                                " , acc_id        	    = :P_ACC_ID " & _
                                        " WHERE " & _
                                                " pty_id                = :P_PTY_ID ;  " & _
                                    " END IF ; " & _
                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                                " ROLLBACK ; " & _
                            " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_PARTY_NUM", OracleType.VarChar, 10).Value = vendorID
            cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = vendorName
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 15).Value = rtbcity
            cmd.Parameters.Add("P_ADDRESS", OracleType.VarChar, 40).Value = rtbaddress
            cmd.Parameters.Add("P_ADRS", OracleType.VarChar, 40).Value = rtbLine2
            cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = rtbstate
            cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 5).Value = rtbzip
            cmd.Parameters.Add("P_ZIP_EXT", OracleType.VarChar, 4).Value = rtbzipext
            cmd.Parameters.Add("P_SEND_1099_FLAG", OracleType.VarChar, 1).Value = cbsend
            cmd.Parameters.Add("P_PHONE1", OracleType.VarChar, 20).Value = rtbMainPhn
            cmd.Parameters.Add("P_PHONE2", OracleType.VarChar, 20).Value = rtbcontactphn
            cmd.Parameters.Add("P_PHONE3", OracleType.VarChar, 20).Value = rtbOtherPhn
            cmd.Parameters.Add("P_FAX", OracleType.VarChar, 20).Value = rtbfax
            cmd.Parameters.Add("P_WEB", OracleType.VarChar, 100).Value = rtbWebURL
            cmd.Parameters.Add("P_E_M", OracleType.VarChar, 50).Value = rtbEmail
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = rtbmemo
            cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = IIf(rtbDefAcc <> "", rtbDefAcc, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            l_vendor = New OracleParameter("P_PTY_ID", OracleType.Number, 10)
            l_vendor.Direction = ParameterDirection.Input
            If ptyID = "" Then
                l_vendor.Value = DBNull.Value
            Else
                l_vendor.Value = ptyID
            End If
            cmd.Parameters.Add(l_vendor)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = result + "|" + l_vendor.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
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
