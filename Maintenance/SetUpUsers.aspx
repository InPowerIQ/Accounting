<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetUpUsers.aspx.vb" Inherits="Maintenance_SetUpUsers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSetUpUsers" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpSetUpUsers" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmSetUpUsers" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramSetUpUsers" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSetUpUsers">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSetUpUsers" LoadingPanelID="ralpSetUpUsers" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock runat="server" ID="rsbSetUpUsers">
            <script type="text/javascript" language="javascript">

                var selectedIndex, AllowRowSelect = "Y";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
                            if (keyCode == 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function GridCreated(sender, args) {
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
                    var DecidedHt = browserWinHeight - otherCtrlHt;
                    DecidedHt = DecidedHt * 0.48;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (DecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 10 + "px";
                        }
                        else {
                            scrollArea.style.height = DecidedHt + "px";
                        }
                    }

                    if (sender.get_id().indexOf("rgOrganizationUsers") != -1) {
                        if ($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView() != null) {
                            if ($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                $find("<%= rgOrganizationUsers.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }

                function FilterRefresh_OnClientClick(sender, args) {
                    if (($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgUsrRoles.ClientID %>").get_masterTableView().get_isItemInserted() == true)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                // rgOrganizationUsers // -----Start---------

                function imgAddOrgUser_OnClientClick(sender, args) {
                    if ($find("<%= rgUsrRoles.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function rgOrganizationUsers_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {
                        if (($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgUsrRoles.ClientID %>").get_masterTableView().get_isItemInserted() == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        if (($find('<%= rgOrganizationUsers.ClientID %>').get_masterTableView().get_dataItems().length == 0)) {
                            args.set_cancel(true);
                        }
                    }

                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgOrganizationUsers")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }

                    if (args.get_commandName() == "Filter") {
                        if (($find('<%= rgUsrRoles.ClientID %>').get_masterTableView().get_isItemInserted() == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgOrganizationUsers_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems()[0] != undefined)
                        selectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }

                function rgOrganizationUsers_OnRowSelecting(sender, args) {
                    var rgUsrRoles = $find("<%= rgUsrRoles.ClientID %>").get_masterTableView();
                    if (AllowRowSelect == "Y") {
                        if (rgUsrRoles.get_insertItem() != null) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[selectedIndex].set_selected(true);
                            AllowRowSelect = "Y";
                        }
                    }
                }

                // rgOrganizationUsers // -----End---------
                // rgUsrRoles // -----Start---------

                function imgAddUserRole_OnClientClick() {
                    if ($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if ($find('<%= rgOrganizationUsers.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select User before adding Role");
                        return false;
                    }
                }

                function rgUsrRole_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {
                        if (($find("<%= rgOrganizationUsers.ClientID %>").get_masterTableView().get_isItemInserted() == true) || ($find("<%= rgUsrRoles.ClientID %>").get_masterTableView().get_isItemInserted() == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        if (($find('<%= rgUsrRoles.ClientID %>').get_masterTableView().get_dataItems().length == 0)) {
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgUsrRoles")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                    if (args.get_commandName() == "Filter") {
                        if (($find('<%= rgOrganizationUsers.ClientID %>').get_masterTableView().get_isItemInserted() == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbRoleEdit_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.set_text("");
                    }
                }
                // rgUsrRoles // -----End---------    

                function rbCreateUser_OnClientClick(sender, args) {
                    if ($find('<%= rgOrganizationUsers.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select User");
                        sender.set_autoPostBack(false);
                    }
                    else
                        sender.set_autoPostBack(true);
                }
                                              
            </script>
        </telerik:RadScriptBlock>
        <table width="800px" id="tblSetUpUsers" runat="server">
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgOrganizationUsers" runat="server" AllowFilteringByColumn="False"
                        AllowSorting="True" CellSpacing="0" GridLines="None" DataSourceID="sdsOrgUsers"
                        AllowMultiRowSelection="false">
                        <ValidationSettings ValidationGroup="vgOrganizationUsers" />
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnRowSelecting="rgOrganizationUsers_OnRowSelecting"
                                OnCommand="rgOrganizationUsers_OnCommand" OnRowClick="rgOrganizationUsers_OnRowClick" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="false" EditMode="InPlace"
                            CommandItemDisplay="Top" DataKeyNames="USERNAME">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;" valign="top">
                                            <asp:ImageButton ID="imgAddOrgUser" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Organization User" CommandName="InitInsert" OnClientClick="return imgAddOrgUser_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;" valign="top">
                                            <asp:LinkButton ID="lbAddOrgUser" runat="server" Text="Add Organization User" CommandName="InitInsert"
                                                OnClientClick="return imgAddOrgUser_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return FilterRefresh_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return FilterRefresh_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return FilterRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" Display="false">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle Width="60px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="User Name" UniqueName="UserName" DataField="UserName"
                                    SortExpression="UserName" AutoPostBackOnFilter="true" FilterControlWidth="90%"
                                    AllowFiltering="true" FilterControlAltText="Filter UserName Column">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUserName" Text='<%# Bind("USERNAME") %>' runat="server"
                                            MaxLength="30" TabIndex="1" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="250px">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblUserNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rtbUserName"
                                            Display="Dynamic" ErrorMessage="Please enter User Name" ForeColor="Red" ValidationGroup="vgOrganizationUsers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUserName" runat="server" Text='<%# Eval("USERNAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="290px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="290px"></ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Organization Name" UniqueName="NAME" DataField="NAME"
                                    AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblOrgName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="290px" />
                                    <ItemStyle HorizontalAlign="left" Width="290px" VerticalAlign="Top"></ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Organization ID" UniqueName="ORG_ID" DataField="ORG_ID"
                                    AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblOrgID" runat="server" Text='<%# Eval("ORG_ID") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" Width="120px" VerticalAlign="Top"></ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                    ConfirmTextFields="UserName" ConfirmTextFormatString="Are you sure you want to delete the User - {0}?">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsOrgUsers" runat="server" ProviderName="Oracle.DataAccess.Client"
                        SelectCommand="SELECT 
                             ou.username,
                             ou.org_id,
                             org.name
                        FROM
                            organization_users      ou
                            JOIN organizations      org  ON  (org.org_id = ou.org_id)    
                        WHERE
                            ou.org_id = :P_OrgID                    
                        ORDER BY
                            ou.username ASC
    ">
                        <SelectParameters>
                            <asp:SessionParameter Name="P_OrgID" SessionField="OrgID" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <fieldset>
                        <table width="100%">
                            <tr>
                                <td valign="top">
                                    <telerik:RadButton ID="rbCreateUser" runat="server" Text="Create User" AutoPostBack="true"
                                        OnClientClicked="rbCreateUser_OnClientClick" ToolTip="Create User">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbReSetPwd" runat="server" Text="Reset Pwd" AutoPostBack="true"
                                        OnClientClicked="rbCreateUser_OnClientClick" ToolTip="Reset Pwd">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbdropUser" runat="server" Text="Drop User" AutoPostBack="true"
                                        OnClientClicked="rbCreateUser_OnClientClick" ToolTip="Drop User">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <table width="390px">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgUsrRoles" runat="server" AllowFilteringByColumn="False" AllowSorting="True"
                                    DataSourceID="sdsUsrRole" CellSpacing="0" GridLines="None">
                                    <ValidationSettings ValidationGroup="vgUsrRoles" />
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        <ClientEvents OnGridCreated="GridCreated" OnCommand="rgUsrRole_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="false" EditMode="InPlace"
                                        CommandItemDisplay="Top">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap; width: 20px;" valign="top">
                                                        <asp:ImageButton ID="imgAddUserRole" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add User Role" OnClientClick="return imgAddUserRole_OnClientClick(this);" />
                                                    </td>
                                                    <td align="left" style="white-space: nowrap;" valign="top">
                                                        <asp:LinkButton ID="lnkAddUserRole" runat="server" Text="Add User Role" CommandName="InitInsert"
                                                            OnClientClick="return imgAddUserRole_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return FilterRefresh_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return FilterRefresh_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return FilterRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" Display="false">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="GRANTED_ROLE" FilterControlAltText="Filter GRANTED_ROLE column"
                                                FilterControlWidth="90%" HeaderText="Role Name" SortExpression="GRANTED_ROLE"
                                                UniqueName="GRANTED_ROLE" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRoleEdit" runat="server" DataTextField="Role" DataValueField="Role"
                                                        DataSourceID="sdsInsertRole" SelectedValue='<%# Bind("GRANTED_ROLE") %>' AutoPostBack="false"
                                                        Width="250px" TabIndex="1" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        EmptyMessage="Select" OnClientDropDownClosed="rcbRoleEdit_OnClientDropDownClosed">
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblRoleImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="rcbRoleEdit"
                                                        ErrorMessage="Please select Role" Display="Dynamic" ForeColor="Red" ValidationGroup="vgUsrRoles"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRole" runat="server" SkinID="NoBold" Text='<%# Eval("GRANTED_ROLE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="290px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="290px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                ConfirmTextFields="GRANTED_ROLE" ConfirmTextFormatString="Are you sure you want to delete the Role - {0}?">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsUsrRole" ProviderName="Oracle.DataAccess.Client" runat="server"
                                    SelectCommand="SELECT
      dr.role
      , drp.granted_role
FROM
      dba_roles               dr
      JOIN dba_role_privs     drp ON (drp.granted_role = dr.role)
WHERE
      drp.grantee = :P_USERNAME
  AND
      role NOT LIKE 'CONNECT'
ORDER BY
      dr.role">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="rgOrganizationUsers" DbType="String" Name="P_USERNAME"
                                            PropertyName="SelectedValues['USERNAME']" DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsInsertRole" runat="server" ProviderName="Oracle.DataAccess.Client"
                                    SelectCommand="SELECT role FROM dba_roles WHERE role like'ACC_%' ORDER BY role ASC">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
