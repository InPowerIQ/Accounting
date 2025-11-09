<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartyDetails.ascx.vb"
    Inherits="ucPartyDetails" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<telerik:RadScriptBlock ID="rsbPartyDetails" runat="server">
    <script type="text/javascript">
        function rgPartyDetails_OnGridCreated(sender, args) {
            var browerWinHeight;
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
            }
            var providecideHt = browerWinHeight - 110;
            var rgPartyDetailsscrollArea = sender.GridDataDiv;
            var rgPartyDetailsdataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (rgPartyDetailsscrollArea != null) {
                if (providecideHt > rgPartyDetailsdataHeight) {
                    rgPartyDetailsscrollArea.style.height = rgPartyDetailsdataHeight + 17 + "px";
                }
                else {
                    rgPartyDetailsscrollArea.style.height = rgPartyDetailsdataHeight + "px";
                }
            }
        }

        function imgFind_OnClientClick(sender) {
            if (document.getElementById("<%=hfCallingProgram.ClientID %>").value == "CreateBills")
                ucPartySearch("Client", "C,G");
            else if (document.getElementById("<%=hfCallingProgram.ClientID %>").value == "EnterApplyCreditDebitMemos")
                ucPartySearch("Client", "C");
            else
                ucPartySearch("Vendor", "V");
            return false;
        }

        function ucPartySearchReturn(selPtyID, accID, accNum, accName) {
            document.getElementById("<%= hfSelPtyID.ClientID %>").value = selPtyID;
            //            if (accID != null)
            //                wsAccounting.ChkExpenseAccount(accID, ChkExpenseAccountSuccess, ChkExpenseAccountFailure);
            ucPartyDetailsReturn(selPtyID, accID, accNum, accName);
        }   
        //        function ChkExpenseAccountSuccess(result) {
        //            if (result.toString().indexOf("Failure") != -1) {
        //                alert(result.split("|")[1]);
        //            }
        //            else {
        //                if (!result)
        //                    alert("The default account should be an Expense account.");
        //            }
        //        }        

        //        function ChkExpenseAccountFailure() {
        //            alert("Problem While checking whether the account is an expense account or not.");
        //        }
       
    </script>
</telerik:RadScriptBlock>
<table cellpadding="0" cellspacing="0" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td valign="top" style="width: 2%;">
            <asp:ImageButton ID="imgFind" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                runat="server" OnClientClick="return imgFind_OnClientClick(this);" ToolTip="Search Vendor" />
        </td>
        <td>
            <telerik:RadGrid ID="rgPartyDetails" runat="server" DataSourceID="edsPartyDetails"
                GridLines="None" Width="100%">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgPartyDetails_OnGridCreated" />
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PTY_ID,ACC_ID,ACCOUNT.ACC_NUM,ACCOUNT.NAME"
                    DataSourceID="edsPartyDetails" EditMode="InPlace" Width="100%" TableLayout="Fixed"
                    NoMasterRecordsText="No records to display.">
                    <Columns>
                        <telerik:GridBoundColumn DataField="PARTY_NUM" HeaderText="Vendor ID" UniqueName="PARTY_NUM">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="90px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="NAME" HeaderText="Vendor's Name" UniqueName="NAME">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="NAME_F" HeaderText="First Name" UniqueName="NAME_F">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="NAME_MI" HeaderText="MI" UniqueName="NAME_MI">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS" HeaderText="Address" UniqueName="ADDRESS">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS_2" HeaderText="Line 2" UniqueName="ADDRESS_2">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CITY" HeaderText="City" UniqueName="CITY">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="STATE" HeaderText="State" UniqueName="STATE">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="50px" />
                            <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ZIP" HeaderText="Zip" UniqueName="ZIP">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="50px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ZIP_EXT" HeaderText="Zip Ext" UniqueName="ZIP_EXT">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="60px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACCOUNT.ACC_NUM" HeaderText="Default Account"
                            UniqueName="ACC_NUM">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACCOUNT.NAME" HeaderText="Account Name" UniqueName="ACCNAME">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfSelPtyID" runat="server" Value="0" />
<asp:HiddenField ID="hfCallingProgram" runat="server" />
<asp:EntityDataSource ID="edsPartyDetails" runat="server" DefaultContainerName="PayReceiv"
    EnableFlattening="False" EntitySetName="PARTIES" Include="ACCOUNT" Where="it.pty_id=@P_PTY_ID">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfSelPtyID" Name="P_PTY_ID" DbType="Int32" PropertyName="Value" />
    </WhereParameters>
</asp:EntityDataSource>
<UC:ucPartySearch ID="ucPartySearch" runat="server" />
