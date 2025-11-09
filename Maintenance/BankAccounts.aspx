<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BankAccounts.aspx.vb" Inherits="Maintenance_BankAccounts" %>

<%@ Register Src="~/Tools/ucBankAccounts.ascx" TagName="ucBankAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBankAccounts" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpBnkAcc" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmBankAccounts" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramBnkAcc" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblBnkAcc">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl LoadingPanelID="ralpBnkAcc" ControlID="tblBnkAcc" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbBnkAcc" runat="server">
        <script type="text/javascript">

            // Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgReconciliations_OnGridCreated(sender, args) {
                if (typeof (window.innerWidth) == 'number') {       //Non-IE
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                    browserWinHeight = document.body.clientHeight;
                }
                var OtherCtrlHT = 100;
                var GridHt = (browserWinHeight - OtherCtrlHT) * 0.67;
                if (sender != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (GridHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = GridHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element();
                    }
                }
            }

            function ucBankAccReturn(BnkAccID, AccCode, CashAccID, CashAccNum) {
                document.getElementById("<%= hfBnkAccntID.ClientID  %>").value = (BnkAccID == "") ? 0 : BnkAccID;
            }

            function FilterRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.control.get_element().blur();
                    if (document.activeElement.className == "riTextBox riFocused")
                        document.activeElement.control.get_element().blur();
                    args.set_cancel(true);
                }
            }

            function FilterDatePickerOnBlur(sender,args) {
                $find("<%= rbFilt_Bnk_statement_date.ClientID %>").click();
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblBnkAcc" runat="server">
        <tr>
            <td>
                <UC:ucBankAccounts ID="ucBankAccounts" runat="server" />
                <asp:HiddenField ID="hfBnkAccntID" runat="server" Value="0" />
                <telerik:RadButton ID="rbFilt_Bnk_statement_date" runat="server" Style="display: none;">
                    </telerik:RadButton>
                     <asp:HiddenField ID="hfBnk_statement_date" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgReconciliations" runat="server" AllowFilteringByColumn="False"
                    AllowSorting="True" DataSourceID="edsReconciliations" GroupPanelPosition="Top"
                    ResolvedRenderMode="Classic" Width="750px">
                    <ClientSettings>
                        <ClientEvents OnGridCreated="rgReconciliations_OnGridCreated" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top">
                        <NoRecordsTemplate>
                            No Reconciliation records to display
                        </NoRecordsTemplate>
                        <CommandItemTemplate>
                            <table id="tblRecon" runat="server" width="100%">
                                <tr>
                                    <td align="left" valign="top">
                                        <asp:Label ID="lblRecon" runat="server" Text="Reconciliations">
                                        </asp:Label>
                                    </td>
                                    <td align="right" style="width: 70px; white-space: nowrap">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            ToolTip="Clear Filter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 63px; white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                            ToolTip="Show Filter"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="20px">
                                        <asp:ImageButton ID="imgRefresh" runat="server" Height="18px" Width="18px" ToolTip="Refresh"
                                            ImageUrl="~/Picture/Refresh.png" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridTemplateColumn DataField ="BNK_STATEMENT_DATE" FilterControlAltText ="Filter BNK_STATEMENT_DATE column" HeaderText ="Bank Statement Date" 
                                SortExpression ="BNK_STATEMENT_DATE" UniqueName ="BNK_STATEMENT_DATE" AutoPostBackOnFilter="true"
                                FilterControlWidth ="70%" DataType ="System.DateTime">
                                <ItemTemplate >
                                    <asp:Label ID="lblBnkStatement" runat ="server" Text='<%# Eval("BNK_STATEMENT_DATE","{0:MM/dd/yy}") %>' SkinID ="NoBold" ></asp:Label>
                                </ItemTemplate>
                                <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpBnkStatementDate" runat="server" Width="110px" DateInput-DateFormat="MM/dd/yyyy"
                                            DatePopupButton-Visible="false">
                                            <DateInput ID="diBnkStatementDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                ClientEvents-OnBlur ="FilterDatePickerOnBlur">
                                            </DateInput>
                                        </telerik:RadDatePicker>                                        
                                    </FilterTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridNumericColumn DataField="BEGINNING_BALANCE" DecimalDigits="4" DataType="System.Decimal"
                                NumericType="Currency" FilterControlAltText="Filter BEGINNING_BALANCE column"
                                HeaderText="Beginning Balance" SortExpression="BEGINNING_BALANCE" UniqueName="BEGINNING_BALANCE"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="200px" />
                            </telerik:GridNumericColumn>
                            <telerik:GridNumericColumn DataField="ENDING_BALANCE" DataType="System.Decimal" NumericType="Currency"
                                FilterControlAltText="Filter ENDING_BALANCE column" HeaderText="Ending Balance"
                                SortExpression="ENDING_BALANCE" UniqueName="ENDING_BALANCE" AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="200px" />
                            </telerik:GridNumericColumn>
                            <telerik:GridTemplateColumn DataField="FINISHED_FLAG" FilterControlAltText="Filter FINISHED_FLAG column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Finished Flag"
                                SortExpression="FINISHED_FLAG" UniqueName="FINISHED_FLAG" FilterControlWidth="20px">
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbFinished" runat="server" Checked='<%# IIF(Eval("FINISHED_FLAG")="Y","TRUE","FALSE") %>'
                                        Enabled="False" />
                                </ItemTemplate>
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbFinishedFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FINISHED_FLAG").CurrentFilterValue %>'
                                        OnClientSelectedIndexChanged="rcbFinishedFlag_OnClientSelectedIndexChanged">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <telerik:RadScriptBlock ID="rsbFinishedFlag" runat="server">
                                        <script type="text/javascript">
                                            function rcbFinishedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("FINISHED_FLAG", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("FINISHED_FLAG", args.get_item().get_value(), "EqualTo");
                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                </FilterTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsReconciliations" runat="server" DefaultContainerName="Maintenance1"
                    EnableFlattening="False" OrderBy="it.BNK_STATEMENT_DATE" EntitySetName="RECONCILIATIONS"
                    Where="it.BNK_ACC_ID=@BNK_ACC_ID">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
