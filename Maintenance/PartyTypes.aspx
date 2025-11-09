<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PartyTypes.aspx.vb" Inherits="Maintenance_PartyTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPartyTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPartyTypes" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPartyTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPartyTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPartyTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPartyTypes" LoadingPanelID="ralpPartyTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPartyTypes" runat="server">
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

                function rgPartyTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("validatePartyTypes")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }


                function rgPartyTypes_OnGridCreated(sender, args) {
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
                    DecidedHt = DecidedHt * 0.83;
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

                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblPartyTypes" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPartyTypes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        DataSourceID="edsPartyTypes" GridLines="None" Width="600px">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="validatePartyTypes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnCommand="rgPartyTypes_OnCommand" OnGridCreated="rgPartyTypes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataSourceID="edsPartyTypes"
                            EditMode="InPlace" AllowMultiColumnSorting="True" DataKeyNames="PTY_TYP_ID">
                            <CommandItemTemplate>
                                <table id="tblItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Party Type" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Party Type"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditPartyType">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PTY_TYP_CODE" FilterControlAltText="Filter PTY_TYP_CODE column"
                                    HeaderText="Code" SortExpression="PTY_TYP_CODE" UniqueName="PTY_TYP_CODE" FilterControlWidth="65%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" MaxLength="10" Width="80%" Style="text-transform: uppercase"
                                            Text='<%# Bind("PTY_TYP_CODE") %>' SkinID="NoBold" ValidationGroup="validatePartyTypes"
                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" OnKeyDown="PreventBackSpaceTemp">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblPartyTypesMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyTypes" runat="server" ControlToValidate="rtbCode"
                                            Display="Dynamic" ErrorMessage="Please enter Party Type Code" ForeColor="Red"
                                            ValidationGroup="validatePartyTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" Text='<%# Eval("PTY_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                            Width="80%" Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" SkinID="NoBold"
                                            ValidationGroup="validatePartyTypes" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            OnKeyDown="PreventBackSpaceTemp" Wrap="true">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescriptionMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="validatePartyTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="300px"/>
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    ConfirmTextFormatString="Are you sure you want to delete the Party Type Code - {0}?"
                                    UniqueName="DeletePartyType" ConfirmTextFields="PTY_TYP_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPartyTypes" runat="server" OnInserting="edsPartyTypes_CUDFunction"
                        EnableInsert="true" EnableUpdate="true" EnableDelete="true" DefaultContainerName="Maintenance2"
                        OnUpdating="edsPartyTypes_CUDFunction" EnableFlattening="False" EntitySetName="PARTY_TYPES"
                        OrderBy="it.PTY_TYP_CODE ASC">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
