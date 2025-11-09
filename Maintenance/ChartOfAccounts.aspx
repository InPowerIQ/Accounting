<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChartOfAccounts.aspx.vb"
    Inherits="Maintenance_ChartOfAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmChartOfAcc" runat="server">
        <telerik:RadScriptManager ID="rsmChartOfAcc" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpChartOfAcc" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramChartOfAcc" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblChartOfAcc">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblChartOfAcc" LoadingPanelID="ralpChartOfAcc" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbChartOfAcc" runat="server">
            <script language="javascript" type="text/javascript">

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

                function rgAccounts_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("validateAccounts")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rgAccounts_OnGridCreated(sender, args) {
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
                    var provdecidedHt = browserWinHeight * 0.85;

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

                function rcbAccTypes_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("rcbAccTypes", "lblDescriptionEdit")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblComboDescriptionVal").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbAccTypes", "lblCategoryEdit")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblComboCategoryVal").innerHTML;
                    }
                }

                function rcbAccTypes_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.set_text("")
                        document.getElementById(sender.get_id().replace("rcbAccTypes", "lblDescriptionEdit")).innerHTML = " ";
                        document.getElementById(sender.get_id().replace("rcbAccTypes", "lblCategoryEdit")).innerHTML = " ";
                        $telerik.findControl($find("<%= rgAccounts.ClientID %>").get_element(), "rcbAccTypes").clearSelection();
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function ibExportToExcel_OnClientClick(sender, args) {
                    $find("<%= rbHiddenExportExcel.ClientID %>").click();
                    return false;
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblChartOfAcc" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAccounts" runat="server" DataSourceID="edsAccounts" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        Width="100%" AllowSorting="True">
                        <ValidationSettings ValidationGroup="validateAccounts"></ValidationSettings>
                        <ExportSettings Excel-Format="Xlsx" ExportOnlyData="true" OpenInNewWindow="true"></ExportSettings>
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            <ClientEvents OnCommand="rgAccounts_OnCommand" OnGridCreated="rgAccounts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsAccounts" AllowMultiColumnSorting="True"
                            CommandItemDisplay="Top" EditMode="InPlace" DataKeyNames="ACC_ID">
                            <CommandItemTemplate>
                                <table id="tblClientDataMenu" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;" valign="top">
                                            <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Account" />
                                        </td>
                                        <td style="white-space: nowrap;" valign="top">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Account" SkinID="NoBold"
                                                CommandName="InitInsert" ToolTip="Add Account"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                            <asp:LinkButton ID="lnkAccountClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                            <asp:LinkButton ID="lnkAccountShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                            <asp:ImageButton ID="ibExportToExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif" Height="18px" Width="18px"
                                                ToolTip="Export to Excel" OnClientClick="return ibExportToExcel_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="Edit" InsertText="Save">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ACC_NUM" FilterControlAltText="Filter ACC_NUM column"
                                    HeaderText="Account Number" SortExpression="ACC_NUM"
                                    UniqueName="ACC_NUM" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" MaxLength="15" Width="93%" Style="text-transform: uppercase"
                                            Text='<%# Bind("ACC_NUM") %>' SkinID="NoBold" ValidationGroup="validateAccounts"
                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAccNumMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAccNum" runat="server" ControlToValidate="rtbAccNum"
                                            Display="Dynamic" ErrorMessage="Please enter Account Number" ValidationGroup="validateAccounts"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("ACC_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" Font-Bold="True" />
                                    <ItemStyle VerticalAlign="Top" Width="100px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" AutoPostBackOnFilter="true"
                                    FilterControlWidth="85%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" Width="85%" Style="text-transform: uppercase"
                                            Text='<%# Bind("NAME") %>' ValidationGroup="validateAccounts" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            Display="Dynamic" ErrorMessage="Please enter Name" ValidationGroup="validateAccounts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="200px" Font-Bold="True" />
                                    <ItemStyle VerticalAlign="Top" Width="200px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACCNT_TYPES.ACC_TYP_CODE" FilterControlAltText="Filter ACC_TYP_CODE column"
                                    HeaderText="Account Type" SortExpression="ACCNT_TYPES.ACC_TYP_CODE" FilterControlWidth="75%"
                                    UniqueName="ACCNT_TYPES.ACC_TYP_CODE" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAccTypes" runat="server" OnClientSelectedIndexChanged="rcbAccTypes_OnClientSelectedIndexChanged"
                                            DataSourceID="edsAccTypes" SelectedValue='<%# Bind("ACC_TYP_ID") %>' DataValueField="ACC_TYP_ID"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            EmptyMessage="Select" DataTextField="ACC_TYP_CODE" DropDownWidth="480px" TabIndex="3" Filter="StartsWith"
                                            Width="75%" HighlightTemplatedItems="true" OnClientDropDownClosed="rcbAccTypes_OnClientDropDownClosed">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblComboAccTypeCode" runat="server" SkinID="NoBold" Text="Account Type" />
                                                        </td>
                                                        <td align="left" style="width: 200px;" valign="top">
                                                            <asp:Label ID="lblComboDescription" runat="server" SkinID="NoBold" Text="Description" />
                                                        </td>
                                                        <td align="left" style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblComboCategory" runat="server" SkinID="NoBold" Text="Category" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblComboAccTypeCodeVal" runat="server" SkinID="NoBold" Text='<%# Eval("ACC_TYP_CODE")%>' />
                                                        </td>
                                                        <td align="left" style="width: 200px;" valign="top">
                                                            <asp:Label ID="lblComboDescriptionVal" runat="server" SkinID="NoBold" Text='<%# Eval("Description") %>' />
                                                        </td>
                                                        <td align="left" style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblComboCategoryVal" runat="server" SkinID="NoBold" Text='<%# Eval("Category") %>' />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblAccTypeMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAccTypes" runat="server" Display="Dynamic" ControlToValidate="rcbAccTypes"
                                            ErrorMessage="Please select Account Type" ValidationGroup="validateAccounts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccTypCode" runat="server" Text='<%# Eval("ACCNT_TYPES.ACC_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" Font-Bold="True" />
                                    <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="ACCNT_TYPES.DESCRIPTION" UniqueName="ACCNT_TYPES.DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblDescriptionEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblDescriptionEdit" runat="server" Text='<%# Eval("ACCNT_TYPES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("ACCNT_TYPES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" Width="100px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CATEGORY" FilterControlAltText="Filter CATEGORY column"
                                    AllowSorting="true" HeaderText="Category" SortExpression="ACCNT_TYPES.CATEGORY"
                                    UniqueName="ACCNT_TYPES.CATEGORY" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblCategoryEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCategoryEdit" runat="server" Text='<%# Eval("ACCNT_TYPES.CATEGORY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("ACCNT_TYPES.CATEGORY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" Width="100px" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EFF_DATE" DataType="System.DateTime" FilterControlAltText="Filter EFF_DATE column"
                                    HeaderText="Effective Date" SortExpression="EFF_DATE" UniqueName="EFF_DATE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" >
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffDateEdit" DbSelectedDate='<%# Bind("EFF_DATE", "{0:MM/dd/yy}") %>'
                                            runat="server" Width="75%" MinDate="01/01/1900" MaxDate="01/01/3000">
                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM/dd/yy" DisplayDateFormat="MM/dd/yy"
                                                TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" >
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFF_DATE","{0:MM/dd/yy}") %>'
                                            SkinID="NoBold" ></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                    ConfirmTextFields="ACC_NUM" ConfirmTextFormatString="Are you sure you want to delete the Account Number - {0}?">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAccTypes" runat="server" DefaultContainerName="Maintenance1"
                        EnableFlattening="False" EntitySetName="ACCNT_TYPES" Select="it.[ACC_TYP_ID],it.[ACC_TYP_CODE], it.[DESCRIPTION], it.[CATEGORY]">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsAccounts" runat="server" OnInserting="edsAccounts_CUDFunction"
                        ConnectionString="name=Maintenance1" DefaultContainerName="Maintenance1" EnableFlattening="False"
                        EntitySetName="ACCOUNTS" OnUpdating="edsAccounts_CUDFunction" EnableDelete="True"
                        EnableInsert="True" EnableUpdate="True" Include="ACCNT_TYPES" OrderBy="it.ACC_NUM ASC">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbHiddenExportExcel" runat="server" Style="display: none;"></telerik:RadButton>
    </form>
</body>
</html>
