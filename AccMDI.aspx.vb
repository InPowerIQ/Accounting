'=====================================================================================
'' Purpose : To Load Menus
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Balkis              04-Nov-2014           Initial
''
''  Karthik             24-Aug-2015           Removed MyconnStr from connection string.
''
'' Vijaya Vaishnavi J M 12-Nov-2018           Added Legacy and New technology radio buttons for report conversion 
''
'' Vijaya Vaishnavi J M 16-Jan-2019           Added attributes for tab in openNewWindow function.
''
'' Dhamu                12-Mar-2019           Added Session Expired Functionality
''
'' Meenakshi            27-Sep-2019           For Restricting Multiple Instance in IE and Chrome
''
'' Ramsekar.K           03-Oct-2019           Chrome browser version no - 76.0.3809.132 - MDI window height issue fix
''
'' Karthika R,          07-Oct-2019           Added new function CheckWindowOpen() for PrintChecks page.
'' Vijaya Vaishnavi J M                       To rewrite the missing codes as like in BackstageMDI page.
''
'' Ramsekar.K           28-Nov-2019           MDI window height issue - fixed in version 78.0.3904.108.
''                                            Hence reverting previous changes.
''
'' Poorna K             15-Apr-2020           Removed 'System.Data.Oracleclient' namespace and made changes for Oracle.DataAccess.Client.
''
'' Monica V K           12-Oct-2020           To fix the RadMenu collapse issue for Telerik 2020 version update
'==========================================================================================================================================

Imports System.Data
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class AccMDI
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection()
    Dim cmd As New OracleCommand
    Dim param As New OracleParameter
    Dim menu_xml As OracleClob
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim PrevPage As String = String.Empty
        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            Get_Menu_Items()
            'Added 240 Mins for Session timeout
            Dim timeout As Integer = CInt(240) * 60
            ClientScript.RegisterStartupScript(Me.GetType(), "SessionAlert", "SessionExpireAlert(" & timeout & ");", True)

            'For Restricting Multiple Instance 
            If Request.UrlReferrer = Nothing Then
                PrevPage = ""
            Else
                PrevPage = Request.UrlReferrer.ToString()
            End If

            If PrevPage = "" Then
                Response.Redirect("~/WelcomeScreen.aspx")
            End If
        End If
    End Sub

    Protected Sub Get_Menu_Items()
        menu_xml = OracleClob.Null

        Try
            con.Open()
            cmd = New OracleCommand("acc_pkg.get_accounting_menus", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_DB_USERNAME", OracleDbType.Varchar2, 45).Value = UCase(Session("UserName"))
            param = New OracleParameter()
            param.Direction = ParameterDirection.ReturnValue
            param.OracleDbType = OracleDbType.Clob
            cmd.Parameters.Add(param)
            cmd.ExecuteNonQuery()

            menu_xml = param.Value
            rmAccounting.LoadXml(menu_xml.Value)
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in loading Menus. Please contact Administrator")
            cmd.Dispose()
            con.Close()
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
                cmd.Dispose()
            End If
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function getSessionStatus() As String
        Dim l_msg As String = "True"
        If HttpContext.Current.Session("userName") Is Nothing Then
            l_msg = "False"
        Else
        End If
        Return l_msg
    End Function
End Class
