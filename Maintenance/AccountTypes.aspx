<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccountTypes.aspx.vb" Inherits="Maintenance_AccountTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAccTypes" runat="server">
    <telerik:RadScriptManager ID="rsmAccTypes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAccTypes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampAccTypes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgAccTypes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgAccTypes" LoadingPanelID="ralpAccTypes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbAccTypes" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgAccTypes_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valAccTypes")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rgAccTypes_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var otherCtrlHt = 150;
                var DecidedHt = (browserWinHeight - otherCtrlHt) * 0.85;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 15 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }
                }

            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rcbCategory_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_text("");
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblAccTypes" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgAccTypes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowSorting="True" Width="700px" CellSpacing="0" DataSourceID="edsAccountTypes"
                    GridLines="None" AllowFilteringByColumn="false">
                    <ValidationSettings ValidationGroup="valAccTypes" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <ClientEvents OnCommand="rgAccTypes_OnCommand" OnGridCreated="rgAccTypes_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                        DataKeyNames="ACC_TYP_ID" DataSourceID="edsAccountTypes" EditMode="InPlace">
                        <CommandItemTemplate>
                            <table id="tblItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Account Type" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Account Type"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AccTypeEdit"
                                InsertText="Save">
                                <HeaderStyle Width="15px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="ACC_TYP_CODE" FilterControlAltText="Filter ACC_TYP_CODE column"
                                HeaderText="Account Type" SortExpression="ACC_TYP_CODE" AutoPostBackOnFilter="true"
                                UniqueName="ACC_TYP_CODE" FilterControlWidth="70%">
                                <InsertItemTemplate>
                                    <telerik:RadTextBox ID="rtbAccCode" runat="server" MaxLength="10" ValidationGroup="valAccTypes"
                                        Text='<%#Bind("ACC_TYP_CODE") %>' Style="text-transform: uppercase" TabIndex="1"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="80%">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAccCode" runat="server" ControlToValidate="rtbAccCode"
                                        ErrorMessage="Please enter Account Type" ForeColor="Red" ValidationGroup="valAccTypes"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccCode" runat="server" Text='<%# Eval("ACC_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="30px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                FilterControlWidth="70%" HeaderText="Description" SortExpression="DESCRIPTION"
                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <telerik:RadTextBox ID="rtbAccDescription" runat="server" MaxLength="40" ValidationGroup="valAccTypes"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Text='<%#Bind("DESCRIPTION") %>' Style="text-transform: uppercase" TabIndex="2"
                                        Width="85%">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAccDescription" runat="server" ControlToValidate="rtbAccDescription"
                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valAccTypes"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                    Width="50px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="50px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="CATEGORY" FilterControlAltText="Filter CATEGORY column"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                HeaderText="Category" SortExpression="CATEGORY" UniqueName="CATEGORY">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbCategory" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                        SelectedValue='<%# Bind("CATEGORY") %>' TabIndex="3" Width="100px" OnClientDropDownClosed="rcbCategory_OnClientDropDownClosed">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="ASSET" Value="ASSET" />
                                            <telerik:RadComboBoxItem runat="server" Text="LIABILITY" Value="LIABILITY" />
                                            <telerik:RadComboBoxItem runat="server" Text="BALANCE" Value="BALANCE" />
                                            <telerik:RadComboBoxItem runat="server" Text="REVENUE" Value="REVENUE" />
                                            <telerik:RadComboBoxItem runat="server" Text="EXPENSE" Value="EXPENSE" />
                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblErrCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rcbCategory"
                                        ErrorMessage="Please select Category" ForeColor="Red" ValidationGroup="valAccTypes"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("CATEGORY") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="60px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AccTypeDeletecolumn"
                                ConfirmTextFields="ACC_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete the Account Type - {0}?">
                                <HeaderStyle Width="15px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsAccountTypes" runat="server" DefaultContainerName="Maintenance1"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="ACCNT_TYPES"
                    OnInserting="edsAccountTypes_CUDFunction" OrderBy="it.ACC_TYP_CODE">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
