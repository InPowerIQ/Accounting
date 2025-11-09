<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MaintainErrorMessages.aspx.vb"
    Inherits="ECS_Import_MaintainErrorMessages" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .lblUpperCase
        {
            text-transform: uppercase;
        }
    </style>
</head>
<body>
    <form id="frmMainErrMsg" runat="server">
    <telerik:RadScriptManager ID="rsmMainErrMsg" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpMainErrMsg" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampMainErrMsg" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgMainErrMsg">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgMainErrMsg" LoadingPanelID="ralpMainErrMsg" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbMainErrMsg" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad(sender, args) {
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

            function rgMainErrMsg_OnGridCreated(sender, args) {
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
                var provdecidedHt = browserWinHeight * 0.77;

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

            function rgMainErrMsg_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("vgMainErrMsg")) {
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
                      
        </script>
    </telerik:RadScriptBlock>
    <table id="tblMainErr" runat="server" width="650px">
        <tr>
            <td>
                <telerik:RadGrid ID="rgMainErrMsg" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    Width="650px" DataSourceID="edsMainErrMsg" ResolvedRenderMode="Classic" AllowPaging="true"
                    PagerStyle-AlwaysVisible="true">
                    <GroupingSettings CaseSensitive="false" />
                    <ValidationSettings ValidationGroup="vgMainErrMsg" />
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="rgMainErrMsg_OnGridCreated" OnCommand="rgMainErrMsg_OnCommand" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                        InsertItemDisplay="Top" EditMode="InPlace" DataKeyNames="ERROR_CODE" DataSourceID="edsMainErrMsg"
                        InsertItemPageIndexAction="ShowItemOnCurrentPage">
                        <CommandItemTemplate>
                            <table id="tblClientDataMenu" runat="server" width="650px">
                                <tr>
                                    <td style="width: 20px;" valign="top">
                                        <asp:ImageButton ID="imgAddNewMainErrMsg" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Error Message" />
                                    </td>
                                    <td style="white-space: nowrap;" valign="top">
                                        <asp:LinkButton ID="lnkAddNewMainErrMsg" runat="server" Text="Add Error Message"
                                            SkinID="NoBold" CommandName="InitInsert" ToolTip="Add Error Message"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;" valign="top">
                                        <asp:LinkButton ID="lnkMainErrMsgClearFilter" runat="server" Text="Clear Filter"
                                            CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;" valign="top">
                                        <asp:LinkButton ID="lnkMainErrMsgShowHideFilter" runat="server" Text="Show Filter"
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="MainErrMsgEdit"
                                InsertText="Save">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                <ItemStyle VerticalAlign="Top" Width="50px" HorizontalAlign="Center" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="ERROR_CODE" FilterControlAltText="Filter ERROR_CODE column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Error"
                                FilterControlWidth="70%" SortExpression="ERROR_CODE" UniqueName="ERROR_CODE">
                                <InsertItemTemplate>
                                    <telerik:RadTextBox ID="rtbErrCode" runat="server" Text='<%# Bind("ERROR_CODE") %>'
                                        MaxLength="5" TabIndex="1" Width="60%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCodeMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvErrCode" runat="server" ControlToValidate="rtbErrCode"
                                        Display="Dynamic" ErrorMessage="Please enter Error Code" ValidationGroup="vgMainErrMsg"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblErrCode" runat="server" Text='<%# Eval("ERROR_CODE") %>' SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblErrCode" runat="server" Text='<%# Eval("ERROR_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="65px" />
                                <ItemStyle VerticalAlign="Top" Width="65px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ERR_MSG" FilterControlAltText="Filter ERR_MSG column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Message"
                                SortExpression="ERR_MSG" UniqueName="ERR_MSG" FilterControlWidth="90%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbErrMsg" runat="server" Text='<%# Bind("ERR_MSG") %>' Width="90%"
                                        MaxLength="80" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrMsgMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvErrMsg" runat="server" ControlToValidate="rtbErrMsg"
                                        Display="Dynamic" ErrorMessage="Please enter Error Message" ValidationGroup="vgMainErrMsg"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblErrMsg" runat="server" Text='<%# Eval("ERR_MSG") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                <ItemStyle VerticalAlign="Top" Width="250px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter InterfaceErrorDeletecolumn column"
                                UniqueName="InterfaceErrorDeletecolumn" ConfirmTextFields="ERROR_CODE" ConfirmTextFormatString="Are you sure want to delete the Error Message Code - {0}?">
                                <HeaderStyle Width="50px" HorizontalAlign="Center" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsMainErrMsg" runat="server" DefaultContainerName="PayReceiv"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="ECS_INTERFACE_ERRORS">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
