
Partial Class LogOut
    Inherits System.Web.UI.Page

    Protected Sub LogOut_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim currBrowser As String = Request.Browser.Browser
        If currBrowser = "InternetExplorer" Then
            lblAlert.Text = "Accounting session is already running on IE. If you want another session, Please login into Chrome."
        ElseIf currBrowser = "Chrome" Then
            lblAlert.Text = "Accounting session is already running on Chrome. If you want another session, Please login into IE."
        Else
            lblAlert.Text = "Please login Accounting either Chrome or IE."
        End If
    End Sub

End Class
