'=====================================================================================
'' Purpose : To select Clients/Vendors 
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucPartySearch() from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucPartySearchReturn(ptyID,accID){
''          'Action after select the Client/Vendor
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' ucPartyDetails.ascx                                      Balkis
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              18-Nov-2014            Initial
''
''  Saranya. A          01-May-2017            Added Address column for search
''
''  Saranya. A          05-May-2017            Added Wildcard search for Address column 
''
'' Poorna K             06-Oct-2017            Passed Additional Parameter in GetPartyList method for wsAccouting.
''
'' Kamatchi             09-Feb-2018            Added link for commonstylesheet
''
'' Jone Selas N,       26-Mar-2018            Revisit- Removed rgParties_OnGridCreated, Changed alert message in GetPartyListFailure and checked basic functionalities.
'' Nithya.R                                              Added HorizontalAlign and VerticalAlign Property in rgParties.
''================================================================================================  

Partial Class Tools_ucPartySearch
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccounting.asmx"))
        rbPartyFind.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
End Class
