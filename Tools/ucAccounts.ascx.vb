'=====================================================================================
'' Purpose : To select Accounts
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucAccSearch(orderbycolumn,startAccNum) from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucAccSearchReturn(accID,accNum,accName,accType,Category){
''          'Action after select the Account
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' ClientData.aspx                  Maintenance/Client Data                 Karthik
'' EnterInvoices.ascx               Payables/Enter Invoices                 Balkis
'' VendorData.aspx                  Maintenance/Client Data                 Santhi
'' PartyCharacteization.aspx        Maintenance/Party Characterization      Santhi
'' GeneralLedgerReport.aspx         GeneralLedger/General Ledger Report     Balkis
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              18-Nov-2014            Initial
''
''  Anuranjana          31-Oct-2017            Removed the funtion AccTextBoxKeyPress.
''
''  Kamatchi            04-Jan-2018            Removed the style for selected row ,alternate row
''                                             and added link for commonstylesheet
''
'' Jone Selas N         26-Mar-2018            Revisit- To check basic functionalities.
''                                                              Removed Grid Created Function and changed the alert message in GetAccountsListFailure.
''================================================================================================  

Partial Class Tools_ucAccounts
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbFindAcc.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
End Class
