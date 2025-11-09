<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartySearch.ascx.vb"
    Inherits="Tools_ucPartySearch" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<telerik:RadWindow ID="rwPartySearch" runat="server" Title="Vendors" VisibleStatusbar="false" OnClientClose="rwPartySearch_OnClientClose"
    Width="690px" Height="500px" Modal="true" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblPartySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblName" runat="server" Text="Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="150px" TabIndex="1" MaxLength="40"
                        onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblPartyID" runat="server" Text="Party ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPartyNum" runat="server" Width="150px" TabIndex="2" MaxLength="10"
                        onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblAddress" runat="server" Text="Address : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAddress1" runat="server" Width="150px" TabIndex="3" MaxLength="40"
                        onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbPartyFind_OnClientClicked" TabIndex="4">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="666px" EnableViewState="false">
                        <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgParties_OnRowSelected"
                            Scrolling-FrozenColumnsCount="3">
                            <Virtualization EnableVirtualization="true" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>                                
                                     No records to display.                                                     
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="Name" SortExpression="Name">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="250px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Party ID" DataField="PtyNum" SortExpression="PtyNum">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" Width="80px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Address" DataField="Address" SortExpression="Address">
                                    <HeaderStyle Font-Bold="true" Width="200px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" Width="200px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Line 2" DataField="Address2" SortExpression="Address2">
                                    <HeaderStyle Font-Bold="true" Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" Width="80px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="City" DataField="City" SortExpression="City">
                                    <HeaderStyle Font-Bold="true" Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="State" DataField="State" SortExpression="State">
                                    <HeaderStyle Font-Bold="true" Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="40px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Zip" DataField="Zip" SortExpression="Zip">
                                    <HeaderStyle Font-Bold="true" Width="50px" HorizontalAlign="Center"
                                        VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="50px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Zip Ext" DataField="ZipExt" SortExpression="ZipExt">
                                    <HeaderStyle Font-Bold="true" Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="50px" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="PtyID" Visible="false" DataField="PtyID">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="AccID" Visible="false" DataField="AccID">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="AccNum" Visible="false" DataField="AccNum">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="AccName" Visible="false" DataField="AccName">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<%--To add additional where condition from AccountsReceivableAging and OpenInvoiceReport--%>
<asp:HiddenField ID="hfPageName" runat="server" Value="" />
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        var partyType = "";

        function ucPartySearch(Title, PtyType) {
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rtbPartyNum.ClientID %>").set_value("");
            $find("<%= rtbAddress1.ClientID %>").set_value("");
            partyType = PtyType;
            $find("<%= rwPartySearch.ClientID %>").set_title(Title);
            $find("<%= rwPartySearch.ClientID %>").show();
            EmptyPartyGrid();
        }

        function rgParties_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }


        function rgParties_OnRowSelected(sender, args) {
            document.getElementById("<%= hfPageName.ClientID%>").value = "";
            $find("<%= rwPartySearch.ClientID %>").close();
            ucPartySearchReturn(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["AccID"], args.get_item().get_dataItem()["AccNum"], args.get_item().get_dataItem()["AccName"], args.get_item().get_dataItem()["Name"], args.get_item().get_dataItem()["PtyNum"], args.get_item().get_dataItem()["Address"], args.get_item().get_dataItem()["Address2"], args.get_item().get_dataItem()["City"], args.get_item().get_dataItem()["State"], args.get_item().get_dataItem()["Zip"], args.get_item().get_dataItem()["ZipExt"]);
        }

        function rbPartyFind_OnClientClicked(sender, args) {
            BindPartyGrid();
        }

        function BindPartyGrid() {
            $find("<%= ralpSelParty.ClientID %>").show("<%= rgParties.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgParties.ClientID %>").get_masterTableView();
            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND NAME like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPartyNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND PtyNum like '" + $find("<%= rtbPartyNum.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbAddress1.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND Address like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%' OR Address2 like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%' OR City like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%' OR State like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%' OR Zip like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%' OR ZipExt like '" + $find("<%= rtbAddress1.ClientID %>").get_value() + "%'";
            }
            wsAccounting.GetPartyList(partyType, document.getElementById("<%= hfPageName.ClientID%>").value, masterTableView.get_sortExpressions().toString(), filterCond, GetPartyListSuccess, GetPartyListFailure);
        }

        function GetPartyListSuccess(partyList) {
            var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
            if (partyList.length > 0) {
                if (partyList[0].ErrMsg == "SUCCESS") {
                    rgParties.set_virtualItemCount(partyList[0].RowCount);
                    rgParties.set_dataSource(partyList);
                    rgParties.dataBind();
                }
                else {
                    alert(partyList[0].ErrMsg);
                }
            }
            else {
                EmptyPartyGrid();
            }
            $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbName.ClientID %>").focus();
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgParties.ClientID %>");
            return false;
        }

        function GetPartyListFailure(result) {
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgParties.ClientID %>");
            alert(result.get_message());
        }

        function EmptyPartyGrid() {
            $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbName.ClientID %>").focus();
        }

        function PartyTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                BindPartyGrid();
            }
        }

        function rwPartySearch_OnClientClose(sender, args) {
            document.getElementById("<%= hfPageName.ClientID%>").value = "";
        }
    </script>
</telerik:RadScriptBlock>
