'=====================================================================================
'' Purpose : Welcome Screen for accounting
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Balkis              04-Nov-2014           Initial
''
''  Karthik             19-Jan-2017           Changed blob directory file path from 'FILE' to 'RDF_REPORT'.
''
''  Saranya. A          02-May-2017           changed the lblBackStage text into ECS Accountion
'' 
''  Surya K             11-Jun-2019           Made alignment Changes
''
''  Suganya R           21-Jun-2019           Made title Changes
''
''  Poorna K            29-Jun-2019           To restrict save password popup in browser.
''
'' Meenakshi            27-Sep-2019           For restricting Multiple instance in IE and Chrome
''
''  Poorna K            20-Mar-2020           Added icon to show and hide password.
''
''  Poorna K            15-Apr-2020           Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
'=====================================================================================================

Imports System.Data

Partial Class WelcomeScreen
    Inherits System.Web.UI.Page
    Dim cmd As New OracleCommand
    Dim con As New OracleConnection
    Dim l_oracleConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblErrMsg.Text = ""
        rtbUserName.Focus()
        rtbDatabase.Text = ConfigurationManager.AppSettings("PortalDataBase").ToString

        'Added By Meenakshi On 27-Sep-2019 For restricting Multiple instance in IE and Chrome
        If Not IsPostBack Then
            If Session("PageID") Is Nothing Then
                Dim myGuid As String = Guid.NewGuid().ToString()
                Session("PageID") = myGuid
            Else
                Response.Redirect("~/LogOut.aspx")
            End If
        End If
        rtbPassword.TextMode = TextBoxMode.Password
        tdShowHidePwd.Style.Add("display", "none")
    End Sub

    Protected Sub rbLogin_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbLogin.Click
        Dim RetVal As Boolean

        RetVal = CheckLoginCredentials()
        If (RetVal = True) Then
            Session("UserName") = rtbUserName.Text.Trim
            Session("login_pwd") = rtbPassword.Text.Trim
            Session("login_db") = rtbDatabase.Text.Trim

            '' Get Blob Directory path for reporting
            Dim drBlob As OracleDataReader
            Try
                con.Open()

                Dim Query As String = "SELECT " & _
                                            " acc_pkg.get_blob_dir('PORTAL') port_dir" & _
                                            " , acc_pkg.get_blob_dir('RDF_REPORT') file_dir " & _
                                    " FROM DUAL"

                cmd = New OracleCommand(Query, con)
                drBlob = cmd.ExecuteReader

                If Session("port_blob_dir") Is Nothing And Session("file_blob_dir") Is Nothing Then
                    If drBlob.HasRows Then
                        drBlob.Read()
                        Session("port_blob_dir") = drBlob("port_dir").ToString
                        Session("file_blob_dir") = drBlob("file_dir").ToString & "/"
                    End If

                End If

                drBlob.Close()
                drBlob.Dispose()
            Catch ex As Exception
                lblErrMsg.Text = "Problem in gettting blob directory. Please contact administrator."
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            Response.Redirect("~/AccMDI.aspx")

        Else
            lblErrMsg.Text = "Invalid Login. Please try again."
        End If
    End Sub

    Protected Function CheckLoginCredentials() As Boolean
        Dim logStatus As Boolean = False
        Try
            con.ConnectionString = l_oracleConnStr.GetOracleConnString(rtbUserName.Text.Trim, rtbPassword.Text.Trim, rtbDatabase.Text.Trim)
            con.Open()
            cmd = New OracleCommand("SELECT org_id FROM organization_users WHERE username = '" & rtbUserName.Text.ToUpper & "'", con)
            Session("OrgID") = cmd.ExecuteScalar.ToString
            logStatus = True
        Catch ex As Exception
            logStatus = False
            lblErrMsg.Text = "Invalid Login. Please try again."
        Finally
            cmd.Dispose()
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try

        Return logStatus
    End Function

End Class
