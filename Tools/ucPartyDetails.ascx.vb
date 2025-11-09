'=====================================================================================
'' Purpose : To select Clients/Vendors 
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Add this function in javascript of calling page :
''      ucPartyDetailsReturn(ptyID){
''          'Action after select the Client/Vendor
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                   Created By
'' ----------------------------------------------------------------------------------------
'' EnterInvoices.aspx               Payables/EnterInvoices      Balkis
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              24-Nov-2014            Initial
''
''  Karthik             06-Oct-2015            Splitted model file.
''
''  Kamatchi            29-May-2018            Added else if condition in imgFind_OnClientClick and hfCallingProgram value in page_Load
''        
''  Jone Selas N,       26-Mar-2018       Revisit- Changed the HeaderText Zip Ext to Ext, Changed rgPartyDetails_OnGridCreated and checked basic functionalities.
''  Anuranjana   
''================================================================================================  

Imports Telerik.Web.UI
Partial Class ucPartyDetails
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        edsPartyDetails.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayReceiv")
        If hfCallingProgram.Value = "CreateBills" Or hfCallingProgram.Value = "EnterApplyCreditDebitMemos" Then
            rgPartyDetails.MasterTableView.GetColumn("NAME_MI").Visible = True
            rgPartyDetails.MasterTableView.GetColumn("PARTY_NUM").HeaderText = "Party ID"
            rgPartyDetails.MasterTableView.GetColumn("NAME").HeaderText = "Name"
            TryCast(FindControl("imgFind"), ImageButton).ToolTip = "Search Client"
        Else
            rgPartyDetails.MasterTableView.GetColumn("NAME_MI").Visible = False
        End If
    End Sub
End Class
