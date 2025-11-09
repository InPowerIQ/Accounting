<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AttachmentTypes.aspx.vb"
    Inherits="Maintenance_AttachmentTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAttachmentTypes" runat="server">
    <telerik:RadScriptManager ID="rsmAttachmentTypes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAttachmentTypes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampAttachmentTypes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgAttachmentTypes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgAttachmentTypes" LoadingPanelID="ralpAttachmentTypes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClsDesig" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgAttachmentTypes_OnGridCreated(sender, args) {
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
                browserWinHeight = (browserWinHeight - 50);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.80;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
            }

            function rgAttachmentTypes_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valAttachTypes")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                    Page_BlockSubmit = false;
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
                     
        </script>
    </telerik:RadScriptBlock>
    <table id="tblAttachmentTypes" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgAttachmentTypes" runat="server" DataSourceID="edsAttachmentTypes"
                    AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                    AllowFilteringByColumn="false" AllowSorting="True" CellSpacing="0" Width="800px"
                    AllowPaging="true">
                    <GroupingSettings CaseSensitive="false" />
                    <ValidationSettings ValidationGroup="valAttachTypes" />
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="rgAttachmentTypes_OnGridCreated" OnCommand="rgAttachmentTypes_OnCommand" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ATT_TYP_ID" DataSourceID="edsAttachmentTypes"
                        AllowMultiColumnSorting="True" CommandItemDisplay="Top" EditMode="InPlace" InsertItemPageIndexAction="ShowItemOnCurrentPage"
                        InsertItemDisplay="Top">
                        <CommandItemTemplate>
                            <table id="tblClientDataMenu" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;" valign="top">
                                        <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Attachment Type" />
                                    </td>
                                    <td style="white-space: nowrap;" valign="top">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Attachment Type" SkinID="NoBold"
                                            CommandName="InitInsert" ToolTip="Add Attachment Type"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                        <asp:LinkButton ID="lnkAttachmentTypesClearFilter" runat="server" Text="Clear Filter"
                                            CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                        <asp:LinkButton ID="lnkAttachmentTypesShowHideFilter" runat="server" Text="Show Filter"
                                            CommandName="ShowFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AttTypeEdit"
                                InsertText="Save">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="ATT_TYP_CODE" FilterControlAltText="Filter ATT_TYP_CODE column"
                                FilterControlWidth="75%" HeaderText="Type" SortExpression="ATT_TYP_CODE" UniqueName="ATT_TYP_CODE"
                                AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAttachCode" runat="server" MaxLength="10" ValidationGroup="valAttachTypes"
                                        Text='<%#Bind("ATT_TYP_CODE") %>' TabIndex="1" Width="75%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAttachCode" runat="server" ControlToValidate="rtbAttachCode"
                                        ErrorMessage="Please enter Type" ValidationGroup="valAttachTypes" Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAttCode" runat="server" Text='<%# Eval("ATT_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20px" VerticalAlign="Top" />
                                <ItemStyle VerticalAlign="Top" Width="20px" HorizontalAlign="Left" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                FilterControlWidth="92%" HeaderText="Description" SortExpression="DESCRIPTION"
                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbAttachDesc" runat="server" MaxLength="60" ValidationGroup="valAttachTypes"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" 
                                        Text='<%#Bind("DESCRIPTION") %>' TabIndex="2" Width="92%">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAttachDesc" runat="server" ControlToValidate="rtbAttachDesc"
                                        ErrorMessage="Please enter Description" ValidationGroup="valAttachTypes" Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAttDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                <ItemStyle VerticalAlign="Top" Width="60px" HorizontalAlign="Left" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="SHOW_IN_HIERARCHY" FilterControlAltText="Filter SHOW_IN_HIERARCHY column"
                                AutoPostBackOnFilter="true" HeaderText="Show in Hierarchy?" SortExpression="SHOW_IN_HIERARCHY"
                                UniqueName="SHOW_IN_HIERARCHY" FilterControlWidth="75%">
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbShwHierarchy" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_IN_HIERARCHY").CurrentFilterValue %>'
                                        OnClientSelectedIndexChanged="rcbShwHierarchy_OnClientSelectedIndexChanged" Width="75%"
                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <telerik:RadScriptBlock ID="rsbShowInHierarchy" runat="server">
                                        <script type="text/javascript">
                                            function rcbShwHierarchy_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("SHOW_IN_HIERARCHY", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("SHOW_IN_HIERARCHY", args.get_item().get_value(), "EqualTo");
                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                </FilterTemplate>
                                <EditItemTemplate>
                                    <asp:CheckBox ID="cbShwHierarchy" runat="server" Checked='<%# IIF(Eval("SHOW_IN_HIERARCHY")="Y","True","False") %>'
                                        TabIndex="3" />
                                </EditItemTemplate>
                                <InsertItemTemplate>
                                    <asp:CheckBox ID="cbShwHierarchy" runat="server" TabIndex="3" />
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbShwHierarchy" runat="server" Checked='<%# IIF(Eval("SHOW_IN_HIERARCHY")="Y","TRUE","FALSE") %>'
                                        Enabled="False" />
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15px" VerticalAlign="Top"/>
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn UniqueName="AttTypeDeletecolumn" ButtonType="ImageButton"
                                CommandName="Delete" ConfirmTextFields="ATT_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete this Attachment Type - {0}?">
                                <HeaderStyle Width="15px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle HorizontalAlign="Center" Width="15px" VerticalAlign="Top" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsAttachmentTypes" runat="server" DefaultContainerName="Maintenance1"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="ATTACHMENT_TYPES" OrderBy="it.ATT_TYP_CODE">
                    <InsertParameters>
                        <asp:Parameter Name="SHOW_IN_HIERARCHY" DbType="String" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="SHOW_IN_HIERARCHY" DbType="String" />
                    </UpdateParameters>
                </asp:EntityDataSource>
            </td>
        </tr>        
    </table>
    </form>
</body>
</html>
