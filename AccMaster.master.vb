'=====================================================================================
'' Purpose : Master Page for Accounting
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Balkis              04-Nov-2014           Initial
''
''  Karthik             24-Aug-2015           Removed MyconnStr from connection string.
''
''  Saranya. A          02-May-2017           changed header text into ECS Accountion
''
'' Meenakshi            27-Sep-2019           For Restricting Multiple Instance in IE and Chrome
''
'' Poorna K             03-20-2020            Added password restriction information and added icon to show and hide password.
''
'' Poorna K             04-01-2020            Fixed issue showing password changed even if exception throws. 
'' 
'' Poorna K             04-02-2020            Restricted special characters (@, ') since they are used in connection string to run RDF report (report server).
''
'' Poorna K             15-Apr-2020           Removed 'System.Data.Oracleclient' namespace for Oracle DataAccess Client changes.
'==========================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.EntityClient

Partial Class AccMaster
    Inherits System.Web.UI.MasterPage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        rwChangePassword.VisibleOnPageLoad = False
        tdShowEyeNp.Style.Add("display", "none")
        tdShowEyeCnp.Style.Add("display", "none")

        con.ConnectionString = l_connstr.GetOracleConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Or Session("login_pwd") Is Nothing Or Session("login_db") Is Nothing Then
            Response.Redirect("~/WelcomeScreen.aspx")
        End If

        If Page.IsPostBack = False Then
            rcbUserName.Items.Insert(0, New RadComboBoxItem("User ID : " & Session("username").ToString.ToUpper, "UserName"))
            rcbUserName.SelectedValue = 0

            lblHead.Text = "ECS Accounting -  <i> " & ConfigurationManager.AppSettings("PortalTitleDB").ToString() & "</i>"
        End If

        If Session("username") IsNot Nothing And Session("login_pwd") IsNot Nothing And Session("login_db") IsNot Nothing Then
            lblUsrName.Text = Session("username").ToString.ToUpper

            If Page.IsPostBack = False Then
                Try
                    con.Open()
                    Dim query As String = " SELECT name FROM organizations WHERE org_id = " & Session("OrgID")
                    cmd = New OracleCommand(query, con)
                    lblOrganization.Text = "Organization: " + cmd.ExecuteScalar.ToString
                Catch ex As Exception
                    cmd.Dispose()
                    con.Close()
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        End If
    End Sub

    Protected Sub rcbUserName_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbUserName.SelectedIndexChanged
        If rcbUserName.SelectedValue = "ChangePassword" Then
            rwChangePassword.VisibleOnPageLoad = True
            rwChangePassword.Visible = True
            rtbNewPassword.Focus()
        ElseIf rcbUserName.SelectedValue = "Logout" Then
            Session.Abandon()
            Session.Clear()
            Response.Redirect("~/WelcomeScreen.aspx")
        End If
    End Sub

    Protected Sub rbChangePassword_Click(sender As Object, e As System.EventArgs) Handles rbChangePassword.Click
        Try
            con.Open()
            Dim userName As String = ""
            Dim selUserName As String = Session("UserName")
            cmd = New OracleCommand("ALTER USER " & selUserName &
                                     "  IDENTIFIED BY """ & rtbConfirmPassword.Text & """ REPLACE """ & Session("login_pwd") & """", con)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            lblErrMsg.Text = ex.Message.ToString().Replace("""", "'")
            rwChangePassword.Height = "385"
            Exit Sub
        Finally
            cmd.Dispose()
            con.Close()
            rwChangePassword.VisibleOnPageLoad = True
            rwChangePassword.Visible = True
        End Try

        tableResetPassword.Visible = False
        tblRedirect.Visible = True
        lblSussMsg.Text = "Your Password has been changed now. Please login back again with your new password!"
        lnkLogin.Visible = True
    End Sub

    Protected Sub rbClose_Click(sender As Object, e As System.EventArgs) Handles rbClose.Click
        rwChangePassword.VisibleOnPageLoad = False
        rwChangePassword.Visible = False
        If rcbUserName.FindItemByValue("UserName") Is Nothing Then
            rcbUserName.Items.Insert(0, New RadComboBoxItem("User ID : " & Session("username").ToString.ToUpper, "UserName"))
        End If
        rcbUserName.SelectedValue = 0
    End Sub

    'For Restricting Multiple Instance
    Protected Sub lnkLogin_Click(sender As Object, e As EventArgs) Handles lnkLogin.Click
        OracleConnection.ClearAllPools()
        Session.Clear()
        Session.Abandon()
        Response.Cache.SetCacheability(HttpCacheability.NoCache)
        Response.Cache.SetExpires(DateTime.UtcNow)
        Response.Cache.SetNoStore()
        Response.Cache.SetRevalidation(HttpCacheRevalidation.AllCaches)
        Response.Redirect("~/WelcomeScreen.aspx")
    End Sub
End Class

