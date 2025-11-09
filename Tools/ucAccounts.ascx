<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAccounts.ascx.vb" Inherits="Tools_ucAccounts" %>
<telerik:RadAjaxLoadingPanel ID="ralpAccounts" runat="server">
</telerik:RadAjaxLoadingPanel>
<link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<telerik:RadWindow ID="rwAccSearch" runat="server" Title="Accounts" VisibleStatusbar="false"
    Width="840px" Height="450px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblAccSearch" runat="server">
            <tr>
                <td style="width: 60px; padding-left: 10px;">
                    <asp:Label ID="lblAccount" runat="server" Text="Account: "></asp:Label>
                </td>
                <td style="width: 210px">
                    <telerik:RadTextBox ID="rtbAccount" runat="server" Width="200px" TabIndex="1" MaxLength="15">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 30px">
                    <asp:Label ID="lblAccName" runat="server" Text="Name: "></asp:Label>
                </td>
                <td style="width: 360px">
                    <telerik:RadTextBox ID="rtbAccName" runat="server" Width="350px" TabIndex="2" MaxLength="40">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbFindAcc" runat="server" Text="Find" AutoPostBack="false"
                        TabIndex="3" OnClientClicked="rbFindAcc_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgAccounts" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="800px" EnableViewState="false">
                        <ClientSettings ClientEvents-OnCommand="rgAccounts_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgAccounts_OnRowSelected">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None" Width="783px">
                            <NoRecordsTemplate>
                                <center>
                                    No Account records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Account Number" DataField="AccNum" SortExpression="AccNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="170px" ItemStyle-Width="170px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="AccName" SortExpression="AccName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="300px" ItemStyle-Width="300px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Account Type" DataField="AccType" SortExpression="AccType"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Category" DataField="Category" SortExpression="Category"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="AccID" Visible="false" DataField="AccID">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        var orderByColumns = "", startAccNum = "";

        function ucAccSearch(orderByCol, accNum) {
            orderByColumns = orderByCol;
            startAccNum = accNum;
            $find("<%= rtbAccount.ClientID %>").set_value("");
            $find("<%= rtbAccName.ClientID %>").set_value("");
            $find("<%= rgAccounts.ClientID %>").clearSelectedItems();
            $find("<%= rwAccSearch.ClientID %>").show();
            BindAccountsGrid();
        }

        function rgAccounts_OnCommand(sender, args) {
            BindAccountsGrid();
            args.set_cancel(true);
        }

        function rgAccounts_OnRowSelected(sender, args) {
            $find("<%= rwAccSearch.ClientID %>").close();
            ucAccSearchReturn(args.get_item().get_dataItem()["AccID"], args.get_item().get_dataItem()["AccNum"], args.get_item().get_dataItem()["AccName"], args.get_item().get_dataItem()["AccType"], args.get_item().get_dataItem()["Category"]);
        }

        function rbFindAcc_OnClientClicked(sender, args) {
            BindAccountsGrid();
        }

        function BindAccountsGrid() {
            $find("<%= ralpAccounts.ClientID %>").show("<%= rgAccounts.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgAccounts.ClientID %>").get_masterTableView();

            if ($find("<%= rtbAccount.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND AccNum like '" + $find("<%= rtbAccount.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbAccName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND UPPER(AccName) like '" + $find("<%= rtbAccName.ClientID %>").get_value() + "%'";
            }

            if (masterTableView.get_sortExpressions().toString() == "")
                wsAccounting.GetAccountsList(startAccNum, orderByColumns, filterCond, GetAccountsListSuccess, GetAccountsListFailure);
            else
                wsAccounting.GetAccountsList(startAccNum, masterTableView.get_sortExpressions().toString(), filterCond, GetAccountsListSuccess, GetAccountsListFailure);
        }

        function GetAccountsListSuccess(AccList) {
            var rgAccounts = $find("<%= rgAccounts.ClientID %>").get_masterTableView();
            if (AccList.length > 0) {
                if (AccList[0].ErrMsg == "SUCCESS") {
                    rgAccounts.set_virtualItemCount(AccList[0].RowCount);
                    rgAccounts.set_dataSource(AccList);
                    rgAccounts.dataBind();
                }
                else {
                    alert(AccList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= rwAccSearch.ClientID %>").set_height(document.getElementById("<%= tblAccSearch.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rtbAccount.ClientID %>").focus();
            $find("<%= ralpAccounts.ClientID %>").hide("<%= rgAccounts.ClientID %>");
            return false;
        }

        function GetAccountsListFailure(result) {
            $find("<%= ralpAccounts.ClientID %>").hide("<%= rgAccounts.ClientID %>");
            alert(result.get_message());
        }

        function EmptyGrid() {
            $find("<%= rgAccounts.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgAccounts.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwAccSearch.ClientID %>").set_height(document.getElementById("<%= tblAccSearch.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rtbAccount.ClientID %>").focus();
        }
                
    </script>
</telerik:RadScriptBlock>
