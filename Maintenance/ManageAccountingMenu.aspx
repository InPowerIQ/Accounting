<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageAccountingMenu.aspx.vb"
    Inherits="ManageAccountingMenu" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmManageMenu" runat="server">
    <telerik:RadScriptManager ID="rsmManageMenu" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
       </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpManageMenu" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampManageMenu" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblMenu">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblMenu" LoadingPanelID="ralpManageMenu" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbManageMenu" runat="server">
        <script language="javascript" type="text/javascript">
            var AllowRowSelect = "Y", SelectedIndex;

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

            //Added by Nithya.R on 12-Jun-2018
            function GridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {       //Non-IE
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                    browserWinHeight = document.body.clientHeight;
                }
                var OtherCtrlHT = 100;
                var GridHt = (browserWinHeight - OtherCtrlHT) * 0.54;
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
                }
                if ($find("<%= rgManageMenu.ClientID %>") != null) {
                    if ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= rgManageMenu.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgManageMenu_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("valMenus")) {
                        args.set_cancel(true);
                    }
                }
                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
                else if (args.get_commandName() == "Edit") {
                    if ($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "Filter") {
                    if ($find("<%= rgManageMenu.ClientID%>").get_masterTableView().get_editItems().length > 0 || $find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }
                //Added by Nithya R on 13-Jun-2018
                else if (args.get_commandName() == "Sort") {
                    if ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true || $find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true
                                || $find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgRoleAccess_OnCommand(sender, args) {
                //Added by Nithya R on 13-Jun-2018
                if (args.get_commandName() == "Sort") {
                    if ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true || $find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true
                                || $find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valMenuAccess")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rgManageMenu_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function rgManageMenu_OnRowSelecting(sender, args) {
                if (AllowRowSelect == 'Y') {
                    if ($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                        alert("Please save or cancel changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowRowSelect = "Y";
                    }
                }
            }

            function AddNewMenu_OnClientClick(sender, args) {
                if ($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
            }

            function ClearFilter_OnClientClick(sender, args) {
                if (($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true)) {
                    alert("Please save or cancel changes");
                    return false;
                }
            }

            function ShowHideFilter_OnClientClick(sender, args) {
                if (($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true)
                            || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                    alert("Please save or cancel changes");
                    return false;
                }
            }

            function Refresh_OnClientClick(sender, args) {
                if (($find("<%= rgRoleAccess.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true)
                        || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                    alert("Please save or cancel changes");
                    return false;
                }
            }

            function AddNewRole_OnClientClick(sender, args) {
                if ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_isItemInserted() == true || ($find("<%= rgManageMenu.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                    alert("Please save or cancel changes");
                    return false;
                }
                //Added by Nithya R on 13-Jun-2018
                else if ($find('<%= rgManageMenu.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select Menu before adding Role");
                    return false;
                }                
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbRole_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_text("");
                }
            }   
                        
        </script>
    </telerik:RadScriptBlock>
    <table id="tblMenu" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgManageMenu" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    Width="100%" CellSpacing="0" DataSourceID="edsAccMenu" GridLines="None">
                    <ValidationSettings ValidationGroup="valMenus" />
                    <ClientSettings EnablePostBackOnRowClick="true">
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="GridCreated" OnCommand="rgManageMenu_OnCommand" OnRowClick="rgManageMenu_OnRowClick"
                            OnRowSelecting="rgManageMenu_OnRowSelecting" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="ACC_MNU_ID"
                        DataSourceID="edsAccMenu" EditMode="InPlace" Width="100%" NoMasterRecordsText="No records to display">
                        <CommandItemTemplate>
                            <table id="tblMenuCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;" valign="top">
                                        <asp:ImageButton ID="imgAddNewMenu" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Menu" OnClientClick="return AddNewMenu_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;" valign="top">
                                        <asp:LinkButton ID="lnkAddNewMenu" runat="server" Text="Add Menu" SkinID="NoBold"
                                            CommandName="InitInsert" OnClientClick="return AddNewMenu_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 700px;" valign="top">
                                        <asp:LinkButton ID="lnkMenuClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return ClearFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                        <asp:LinkButton ID="lnkMenuShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                        <asp:ImageButton ID="imgMenuRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return Refresh_OnClientClick(this);" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="MenuEditCommandColumn"
                                ItemStyle-Wrap="false" InsertText="Save" UpdateText="Update">
                                <HeaderStyle VerticalAlign="Top" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="MENU_NAME" FilterControlAltText="Filter MENU_NAME column"
                                AutoPostBackOnFilter="true" HeaderText="Menu Name" SortExpression="MENU_NAME"
                                UniqueName="MENU_NAME" FilterControlWidth="85%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAccMenuName" runat="server" Text='<%# Bind("MENU_NAME") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" MaxLength="40" Width="185px"
                                        Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblImptMenuName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAccMenuName" runat="server" ControlToValidate="rtbAccMenuName"
                                        Display="Dynamic" ErrorMessage="Please enter Menu Name" ForeColor="Red" ValidationGroup="valMenus">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccMenuName" runat="server" Text='<%# Eval("MENU_NAME") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                AutoPostBackOnFilter="true" HeaderText="Description" FilterControlWidth="85%"
                                SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAccDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" ValidationGroup="valMenus"
                                        MaxLength="60" Width="205px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblImptDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAccDescription" runat="server" ControlToValidate="rtbAccDescription"
                                        Display="Dynamic" ErrorMessage="Please enter Description" ValidationGroup="valMenus">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="210px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="210px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="MENU_ACTION" FilterControlAltText="Filter MENU_ACTION column"
                                AutoPostBackOnFilter="true" HeaderText="Menu Action" FilterControlWidth="92%"
                                SortExpression="MENU_ACTION" UniqueName="MENU_ACTION">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAccMenuAction" runat="server" Text='<%# Bind("MENU_ACTION") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" ValidationGroup="valMenus"
                                        MaxLength="128" Width="290px">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccMenuAction" runat="server" Text='<%# Eval("MENU_ACTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Width="300px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="menu_name" DataType="System.String" FilterControlWidth="83%"
                                AutoPostBackOnFilter="true" FilterControlAltText="Filter PARENT_ACC_MNU_ID column"
                                HeaderText="Parent Menu" SortExpression="PARENT_ACC_MNU_ID" UniqueName="PARENT_ACC_MNU_ID">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbMenus" runat="server" DataSourceID="edsParentMenu" DataValueField="ACC_MNU_ID"
                                        Width="165px" TabIndex="4" ValidationGroup="valMenus" DataTextField="MENU_NAME"
                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                        SelectedValue='<%# Bind("PARENT_ACC_MNU_ID") %>' MaxLength="128" EmptyMessage="Select"
                                        DropDownWidth="300px">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Select" Selected="true" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblParentMenu" runat="server" SkinID="NoBold" Text='<%#Eval("ACCOUNTING_MENUS2.menu_name")%>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="175px">
                                </HeaderStyle>
                                <ItemStyle VerticalAlign="Top" Font-Bold="False" HorizontalAlign="Left" Width="175px"
                                    Wrap="true"></ItemStyle>
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="SHOW_RPT_TYP_SEL_OPT_FLAG" FilterControlAltText="Filter SHOW_RPT_TYP_SEL_OPT_FLAG column"
                               HeaderText="Show Report Sel Button?" SortExpression="SHOW_RPT_TYP_SEL_OPT_FLAG" UniqueName="SHOW_RPT_TYP_SEL_OPT_FLAG"
                               FilterControlWidth="65%" AutoPostBackOnFilter="true">
                               <FilterTemplate>
                               <telerik:RadComboBox ID="rcbShowRptTypSelOptFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_RPT_TYP_SEL_OPT_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbShowRptTypSelOptFlag_OnClientSelectedIndexChanged"
                                    Width="65px" MarkFirstMatch="true" OnclientKeyPressing="OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="True" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID ="rsbShowRptTypSelOptFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbShowRptTypSelOptFlag_OnClientSelectedIndexChanged(Sender, args){
                                            var tableView=$find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("SHOW_RPT_TYP_SEL_OPT_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("SHOW_RPT_TYP_SEL_OPT_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                               </telerik:RadScriptBlock>
                               </FilterTemplate>
                               <ItemTemplate>
                                  <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" Checked='<%# IIF(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                               </ItemTemplate>
                               <EditItemTemplate>
                                   <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" Checked='<%# IIF(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG")="Y","True","False") %>'
                                        TabIndex="5" />
                               </EditItemTemplate>
                               <InsertItemTemplate>
                                 <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" TabIndex="5" />
                               </InsertItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                               </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEFAULT_TO_TRDX" FilterControlAltText="Filter DEFAULT_TO_TRDX column"
                                HeaderText="Default to Trdx?" SortExpression="DEFAULT_TO_TRDX" UniqueName="DEFAULT_TO_TRDX"
                                FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                 <FilterTemplate>
                                   <telerik:RadComboBox ID="rcbDefaultToTrdx" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEFAULT_TO_TRDX").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbDefaultToTrdx_OnClientSelectedIndexChanged"
                                    Width="65px" MarkFirstMatch="true" OnclientKeyPressing="OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true">
                                      <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="True" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                      </Items>
                                   </telerik:RadComboBox>
                                   <telerik:RadScriptBlock ID ="rsbDefaultToTrdx" runat="server">
                                    <script type="text/javascript">
                                        function rcbDefaultToTrdx_OnClientSelectedIndexChanged(Sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DEFAULT_TO_TRDX", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DEFAULT_TO_TRDX", args.get_item().get_value(), "EqualTo");
                                        }
                                   </script>
                                  </telerik:RadScriptBlock>
                                 </FilterTemplate>
                                 <ItemTemplate>
                                    <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" Checked='<%# IIF(Eval("DEFAULT_TO_TRDX")="Y","True","False") %>'
                                        Enabled="false" />
                                 </ItemTemplate>
                                 <EditItemTemplate>
                                    <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" Checked='<%# IIF(Eval("DEFAULT_TO_TRDX")="Y","True","False") %>'
                                        TabIndex="6" />
                                 </EditItemTemplate>
                                 <InsertItemTemplate>
                                    <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" TabIndex="6" />
                                 </InsertItemTemplate>
                                 <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                 <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                               </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NEED_SEPERATOR_BEFORE_FLAG" FilterControlAltText="Filter NEED_SEPERATOR_BEFORE_FLAG column"
                                HeaderText="Separator?" SortExpression="NEED_SEPERATOR_BEFORE_FLAG" UniqueName="NEED_SEPERATOR_BEFORE_FLAG"
                                FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbNeedSeperator" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NEED_SEPERATOR_BEFORE_FLAG").CurrentFilterValue %>'
                                        OnClientSelectedIndexChanged="rcbNeedSeperator_OnClientSelectedIndexChanged"
                                        Width="65px" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <telerik:RadScriptBlock ID="rsbNeedSeperator" runat="server">
                                        <script type="text/javascript">
                                            function rcbNeedSeperator_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("NEED_SEPERATOR_BEFORE_FLAG", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("NEED_SEPERATOR_BEFORE_FLAG", args.get_item().get_value(), "EqualTo");
                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                </FilterTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="ChkNeedSepFlag" runat="server" Checked='<%# IIF(Eval("NEED_SEPERATOR_BEFORE_FLAG")="Y","True","False") %>'
                                        Enabled="false" />
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:CheckBox ID="ChkNeedSepFlag" runat="server" Checked='<%# IIF(Eval("NEED_SEPERATOR_BEFORE_FLAG")="Y","True","False") %>'
                                        TabIndex="7" />
                                </EditItemTemplate>
                                <InsertItemTemplate>
                                    <asp:CheckBox ID="ChkNeedSepFlag" runat="server" TabIndex="7" />
                                </InsertItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_SEQ column"
                                HeaderText="Display Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ"
                                FilterControlWidth="75%" AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadNumericTextBox ID="rtbAccDisplaySeq" runat="server" Text='<%# Bind("DISPLAY_SEQ") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="8" ValidationGroup="valMenus"
                                        MaxLength="6" Width="60px" MinValue="0" NumberFormat-DecimalDigits="0" Type="Number"
                                        NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right">
                                    </telerik:RadNumericTextBox>
                                    <asp:Label ID="lblImptDisplaySeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvBsDisplaySequence" runat="server" ControlToValidate="rtbAccDisplaySeq"
                                        Display="Dynamic" ErrorMessage="Please enter Display Seq" ValidationGroup="valMenus">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccDisplaySeq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter MenuDeleteColumn column"
                                UniqueName="MenuDeleteColumn" ConfirmTextFields="MENU_NAME" ConfirmTextFormatString="Are you sure you want to delete the Menu - {0}?">
                                <HeaderStyle Width="40px"></HeaderStyle>
                                <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top"></ItemStyle>
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsAccMenu" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" Include="ACCOUNTING_MENUS2" EnableInsert="True"
                    EnableUpdate="True" EntitySetName="ACCOUNTING_MENUS" OrderBy="it.display_seq">
                    <InsertParameters>
                        <asp:Parameter Name="NEED_SEPERATOR_BEFORE_FLAG" DbType="String" />
                        <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                        <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="NEED_SEPERATOR_BEFORE_FLAG" DbType="String" />
                        <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                        <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                    </UpdateParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsParentMenu" runat="server" DefaultContainerName="Maintenance2"
                    EnableFlattening="False" Select="it.[ACC_MNU_ID], it.[MENU_NAME], it.[DISPLAY_SEQ]"
                    EntitySetName="ACCOUNTING_MENUS" OrderBy="it.display_seq">
                </asp:EntityDataSource>
                <br />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgRoleAccess" runat="server" AllowAutomaticDeletes="True" DataSourceID="edsAccMenuAccess"
                    AllowAutomaticInserts="True" AllowSorting="True" Width="50%" CellSpacing="0"
                    GridLines="None" AllowFilteringByColumn="false">
                    <ValidationSettings ValidationGroup="valMenuAccess" />
                    <ClientSettings>
                        <ClientEvents OnCommand="rgRoleAccess_OnCommand" OnGridCreated="GridCreated" />
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACNT_MNU_ACC_ID,ACC_MNU_ID" AllowMultiColumnSorting="True"
                        CommandItemDisplay="Top" DataSourceID="edsAccMenuAccess" EditMode="InPlace">
                        <CommandItemTemplate>
                            <table id="tblRoleCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;" valign="top">
                                        <asp:ImageButton ID="imgAddNewRole" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Role" OnClientClick="return AddNewRole_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;" valign="top">
                                        <asp:LinkButton ID="lnkAddNewRole" runat="server" SkinID="NoBold" CommandName="InitInsert"
                                            Text="Add Role" OnClientClick="return AddNewRole_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 700px;" valign="top">
                                        <asp:LinkButton ID="lnkRoleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return ClearFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                        <asp:LinkButton ID="lnkRoleShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                        <asp:ImageButton ID="imgRoleRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return Refresh_OnClientClick(this);" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn UniqueName="RoleEditCommandColumn" ButtonType="ImageButton"
                                InsertText="Save">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="GRANTED_ROLE" FilterControlAltText="Filter GRANTED_ROLE column"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="Role" SortExpression="GRANTED_ROLE"
                                UniqueName="GRANTED_ROLE">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbRole" runat="server" DataSourceID="sdsRoles" DataTextField="ROLE"
                                        TabIndex="1" DataValueField="ROLE" ValidationGroup="valMenuAccess" Width="270px"
                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                        SelectedValue='<%# Bind("GRANTED_ROLE") %>' EmptyMessage="Select" AppendDataBoundItems="true"
                                        AutoPostBack="false" MaxLength="30" OnClientDropDownClosed="rcbRole_OnClientDropDownClosed">
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="rcbRole"
                                        Display="Dynamic" Style="text-align: center" ErrorMessage="Please select Role"
                                        ValidationGroup="valMenuAccess"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblRole" runat="server" Text='<%# Eval("GRANTED_ROLE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="270px" />
                                <ItemStyle VerticalAlign="Top" Width="270px" Wrap="true" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn UniqueName="RoleDeletecolumn" ButtonType="ImageButton"
                                CommandName="Delete" ConfirmTextFields="GRANTED_ROLE" ConfirmTextFormatString="Are you sure you want to delete the Role - {0}?">
                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsAccMenuAccess" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="ACCOUNT_MENU_ACCESS"
                    OrderBy="it.GRANTED_ROLE">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="rgManageMenu" DbType="Int32" Name="ACC_MNU_ID" PropertyName="SelectedValue" />
                    </InsertParameters>
                </asp:EntityDataSource>
                <asp:SqlDataSource ID="sdsRoles" runat="server" ProviderName="Oracle.DataAccess.Client"
                    SelectCommand="SELECT role FROM dba_roles WHERE role like 'ACC%'"></asp:SqlDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
