<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GLInitialBalances.aspx.vb"
    Inherits="General_Ledger_GLInitialBalances" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmGLIniBal" runat="server">
        <telerik:RadScriptManager ID="rsmGLIniBal" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGLInitBal" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGLInitBal" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGLInitBal">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl LoadingPanelID="ralpGLInitBal" ControlID="tblGLInitBal" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGLInitBal" runat="server">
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

            function rgGLIniBal_OnGridCreated(sender, args) {

                var browserWinHeight;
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
                var otherCtrlHt = 100;
                var decideHt = (browserWinHeight - otherCtrlHt) * 0.85;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgGLIniBal.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgGLIniBal.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    $find("<%= rgGLIniBal.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgGLIniBal.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if ($find("<%= rgGLIniBal.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                    scrollArea.scrollTop = $find("<%= rgGLIniBal.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

            }

            function imgRefresh_OnClientClick(sender) {
                clearGLIniBal();
            }

            function rntbBalance_OnBlur(sender, args) {
                if (sender.get_value().toString() != "") {
                    rlbUpdateRowIndex = $find("<%= rlbUpdateRowIndex.ClientID %>");
                    var match_item = rlbUpdateRowIndex.findItemByValue(document.getElementById(sender.get_id().replace("rntbBalance", "hfAccID")).value);
                    if (match_item != null) {
                        rlbUpdateRowIndex.trackChanges();
                        rlbUpdateRowIndex.deleteItem(match_item);
                        rlbUpdateRowIndex.commitChanges();
                    }
                    var item = new Telerik.Web.UI.RadListBoxItem();
                    item.set_text(sender.get_value());
                    item.set_value(document.getElementById(sender.get_id().replace("rntbBalance", "hfAccID")).value);
                    rlbUpdateRowIndex.trackChanges();
                    rlbUpdateRowIndex.get_items().add(item);
                    rlbUpdateRowIndex.commitChanges();
                }
            }

            function rbSave_OnClientClicking(sender, args) {
                if ($telerik.$($find("<%= rgGLIniBal.ClientID %>").get_element()).find(".rgFilterRow").length > 0) {
                    alert("Please Hide Filter");
                    args.set_cancel(true);
                    return false;
                }
                var Bal;
                var masterTableView = $find("<%=rgGLIniBal.ClientID %>").get_masterTableView();
                for (rowIndex = 0; rowIndex < masterTableView.get_dataItems().length; rowIndex++) {
                    Bal = masterTableView.get_dataItems()[rowIndex].findControl("rntbBalance").get_value();
                    if (Bal.toString() == "") {
                        alert("Cannot update Balance to NULL");
                        args.set_cancel(true);
                        document.getElementById("<%= btnRebindGL.ClientID %>").click();
                        break;
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function rbCancel_OnClientClicking(sender) {
                clearGLIniBal();
            }

            function lnkShowFilter_OnClientClick(sender, args) {
                clearGLIniBal();
            }

            function rgGLIniBal_OnCommand(sender, args) {
                if (args.get_commandName() == "Sort") {
                    clearGLIniBal();
                }
            }

            function clearGLIniBal() {
                if ($find("<%= rlbUpdateRowIndex.ClientID %>").get_items().get_count() > 0) {
                    $find("<%= rlbUpdateRowIndex.ClientID %>").trackChanges();
                    $find("<%= rlbUpdateRowIndex.ClientID %>").get_items().clear();
                    $find("<%= rlbUpdateRowIndex.ClientID %>").commitChanges();
                }
            }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblGLInitBal" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGLIniBal" runat="server" DataSourceID="sdsGLInitBal" AllowSorting="True"
                        Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic" CellSpacing="-1"
                        GridLines="None" AllowFilteringByColumn="false">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgGLIniBal_OnGridCreated" OnCommand="rgGLIniBal_OnCommand" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BALANCE_MSG" DataSourceID="sdsGLInitBal"
                            AllowMultiColumnSorting="True" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table id="tblGLInitialBal" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblGLIniBal" runat="server" Text="GL Initial Balances"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                ToolTip="Clear Filter"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                ToolTip="Show Filter" OnClientClick="return lnkShowFilter_OnClientClick(this); "></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn UniqueName="ACC_NUM" HeaderText="Account" DataField="ACC_NUM"
                                    FilterControlAltText="Filter ACC_NUM column" HeaderStyle-Font-Bold="true" SortExpression="ACC_NUM"
                                    HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top" FilterControlWidth="75%">
                                    <HeaderStyle Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%"></ItemStyle>
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn UniqueName="BALANCE" SortExpression="BALANCE" AllowFiltering="false"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" HeaderText="Balance"
                                    HeaderStyle-HorizontalAlign="Center" DataField="BALANCE">
                                    <ItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbBalance" runat="server" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnBlur="rntbBalance_OnBlur"
                                            EnabledStyle-HorizontalAlign="Right" DbValue='<%# Eval("balance") %>' Type="Currency"
                                            DataType="Decimal" MaxLength="13" NumberFormat-DecimalDigits="2">
                                        </telerik:RadNumericTextBox>
                                        <asp:HiddenField ID="hfAccID" runat="server" Value='<%# Eval("acc_id") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Width="15%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%"></ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn UniqueName="BALANCE_MSG" DataField="BALANCE_MSG" Visible="false">
                                    <HeaderStyle Width="0px" />
                                    <ItemStyle Width="0px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="NAME" HeaderText="Name" DataField="NAME" SortExpression="NAME"
                                    FilterControlAltText="Filter NAME column" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    ItemStyle-VerticalAlign="Top" FilterControlWidth="75%">
                                    <HeaderStyle Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%"></ItemStyle>
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="ACC_TYP_CODE" HeaderText="Account Type" DataField="ACC_TYP_CODE"
                                    FilterControlAltText="Filter ACC_TYP_CODE column" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true" SortExpression="ACC_TYP_CODE"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top"
                                    FilterControlWidth="75%">
                                    <HeaderStyle Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%"></ItemStyle>
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="DESCRIPTION" HeaderText="Description" DataField="DESCRIPTION"
                                    FilterControlAltText="Filter DESCRIPTION column" HeaderStyle-Font-Bold="true"
                                    SortExpression="DESCRIPTION" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top"
                                    FilterControlWidth="75%">
                                    <HeaderStyle Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%"></ItemStyle>
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="CATEGORY" HeaderText="Category" DataField="CATEGORY"
                                    FilterControlAltText="Filter CATEGORY column" HeaderStyle-Font-Bold="true" SortExpression="CATEGORY"
                                    HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top" FilterControlWidth="75%">
                                    <HeaderStyle Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%"></ItemStyle>
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsGLInitBal" runat="server" ProviderName="Oracle.DataAccess.Client"
                        SelectCommand="WITH 
                                        FUNCTION get_acc_balance (P_ACC_ID IN NUMBER) 
                                        RETURN NUMBER
                                        IS
                                            l_balance NUMBER ;
                                        BEGIN
                                            SELECT
                                                amount_db - amount_cr
                                            INTO
                                                l_balance
                                            FROM
                                                gls
                                            WHERE
                                                acc_id = P_ACC_ID
                                                AND memo = 'Initial Balance' ;
                                            RETURN l_balance ;                            
                                        EXCEPTION
                                            WHEN OTHERS THEN
                                                RETURN 0 ;                  
                                        END ;
                                        FUNCTION get_acc_balance_msg (P_ACC_ID IN NUMBER) 
                                        RETURN VARCHAR2
                                        IS
                                            l_balance NUMBER ;
                                        BEGIN
                                            SELECT
                                                amount_db - amount_cr
                                            INTO
                                                l_balance
                                            FROM
                                                gls
                                            WHERE
                                                acc_id = P_ACC_ID
                                                AND memo = 'Initial Balance' ;
                                            RETURN 'SUCCESS' ;                            
                                        EXCEPTION
                                            WHEN NO_DATA_FOUND THEN
                                                RETURN 'SUCCESS' ;                              
                                            WHEN TOO_MANY_ROWS THEN
                                                RETURN 'More than one Initial Balance found. Please correct before continuing. Defaulting Balance to zero' ;
                                            WHEN OTHERS THEN
                                                RETURN 'Problem in Getting Balance - ' || SQLERRM ;
                                        END ;
                                     SELECT
                                            acc.acc_id
                                            , acc.acc_num
                                            , acc.name
                                            , at.acc_typ_code
                                            , at.description
                                            , at.category
                                            , get_acc_balance(acc.acc_id)       balance
                                            , get_acc_balance_msg(acc.acc_id)   BALANCE_MSG
                                     FROM
                                            accounts            acc
                                            JOIN accnt_types    at ON (at.acc_typ_id = acc.acc_typ_id)                              
                                     ORDER BY
                                            acc.acc_num ASC
    "></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table align="center">
                        <tr>
                            <td valign="top">
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" AutoPostBack="true" OnClientClicking="rbSave_OnClientClicking"
                                    ToolTip="Save" Width="50px" Style="text-align: justify;">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" ToolTip="Cancel" Width="50px"
                                    Style="text-align: justify;" OnClientClicking="rbCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadListBox ID="rlbUpdateRowIndex" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:Button ID="btnRebindGL" runat="server" Style="display: none;" />
    </form>
</body>
</html>
