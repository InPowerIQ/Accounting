<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GLPeriods.aspx.vb" Inherits="Maintenance_GLPeriods" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .AlignRight
        {
            text-align: right;
        }
    </style>
</head>
<body>
    <form id="fmGLPeriods" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGLPeriods" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGLPeriods" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGLPeriods" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGLPeriods">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGLPeriods" LoadingPanelID="ralpGLPeriods" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGLPeriods" runat="server">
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

                function rgGLPeriods_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("validateGLPeriods")) {
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("validateGLPeriods")) {
                            args.set_cancel(true);
                        }
                        var l_childControl = args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild;
                        document.getElementById("<%= hfStrtDate.ClientID %>").value = document.getElementById(l_childControl.id.replace("UpdateButton", "lblStartDateIns")).innerHTML;
                        document.getElementById("<%= hfEndDate.ClientID %>").value = document.getElementById(l_childControl.id.replace("UpdateButton", "lblEndDateIns")).innerHTML;
                        document.getElementById("<%= hfQuarter.ClientID %>").value = document.getElementById(l_childControl.id.replace("UpdateButton", "lblQuarter")).innerHTML;
                    }
                }

                function rgGLPeriods_OnGridCreated(sender, args) {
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
                    DecidedHt = DecidedHt * 0.9;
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


                function rdpStartDate_OnDateSelected(sender) {
                    if (sender.get_selectedDate() != null) {
                        var startDate = sender.get_selectedDate().format("yyyy");
                        document.getElementById(sender.get_id().replace("rdpStartDate", "lblYear")).innerHTML = startDate;
                    }
                }

                function rntbMonth_OnBlur(sender) {
                    var month, year, quarter, strt_date, end_date;
                    var end_dt;
                    var leapYrFlg = "N";
                    month = sender.get_value();
                    year = $find(sender.get_id().replace("rntbMonth", "rntbYear")).get_value();
                    if (month == "0" || month > 12 || month < 0) {
                        alert("Please enter 1 to 12 for Month.");
                        sender.clear();
                        return false;
                    }

                    if (month != "" && year != "") {
                        if ((year % 4) == 0) {
                            leapYrFlg = "Y";
                        }
                        if (month == 1 || month == 3 || month == 5 || month == 7 || month == 8 || month == 10 || month == 12)
                            end_dt = 31;
                        else if (month == 4 || month == 6 || month == 9 || month == 11)
                            end_dt = 30;
                        else if (month == 2) {
                            if (leapYrFlg == "Y")
                                end_dt = 29;
                            else
                                end_dt = 28;
                        }
                        if (month < 10) {
                            month = "0" + month;
                        }
                        if (month > 0 && month < 4)
                            quarter = 1;
                        else if (month > 3 && month < 7)
                            quarter = 2;
                        else if (month > 6 && month < 10)
                            quarter = 3;
                        else
                            quarter = 4;
                        strt_date = month + "/" + "01" + "/" + year.toString().substring(2, 4);
                        end_date = month + "/" + end_dt + "/" + year.toString().substring(2, 4);
                        document.getElementById(sender.get_id().replace("rntbMonth", "lblStartDateIns")).innerHTML = strt_date;
                        document.getElementById(sender.get_id().replace("rntbMonth", "lblEndDateIns")).innerHTML = end_date;
                        document.getElementById(sender.get_id().replace("rntbMonth", "lblQuarter")).innerHTML = quarter;
                        document.getElementById("<%= hfStrtDate.ClientID %>").value = strt_date;
                        document.getElementById("<%= hfEndDate.ClientID %>").value = end_date;
                        document.getElementById("<%= hfQuarter.ClientID %>").value = quarter;
                    }
                }

                function rntbYear_OnBlur(sender) {
                    var month, year, quarter, strt_date, end_date;
                    var end_dt;
                    var leapYrFlg = "N";
                    year = sender.get_value();
                    month = $find(sender.get_id().replace("rntbYear", "rntbMonth")).get_value();
                    if (year != "" && month != "") {
                        if ((year % 4) == 0) {
                            leapYrFlg = "Y";
                        }
                        if (month == 1 || month == 3 || month == 5 || month == 7 || month == 8 || month == 10 || month == 12)
                            end_dt = 31;
                        else if (month == 4 || month == 6 || month == 9 || month == 11)
                            end_dt = 30;
                        else if (month == 2) {
                            if (leapYrFlg == "Y")
                                end_dt = 29;
                            else
                                end_dt = 28;
                        }
                        if (month < 10) {
                            month = "0" + month;
                        }
                        if (month > 0 && month < 4)
                            quarter = 1;
                        else if (month > 3 && month < 7)
                            quarter = 2;
                        else if (month > 6 && month < 10)
                            quarter = 3;
                        else
                            quarter = 4;
                        strt_date = month + "/" + "01" + "/" + year.toString().substring(2, 4);
                        end_date = month + "/" + end_dt + "/" + year.toString().substring(2, 4);
                        document.getElementById(sender.get_id().replace("rntbYear", "lblStartDateIns")).innerHTML = strt_date;
                        document.getElementById(sender.get_id().replace("rntbYear", "lblEndDateIns")).innerHTML = end_date;
                        document.getElementById(sender.get_id().replace("rntbYear", "lblQuarter")).innerHTML = quarter;
                        document.getElementById("<%= hfStrtDate.ClientID %>").value = strt_date;
                        document.getElementById("<%= hfEndDate.ClientID %>").value = end_date;
                        document.getElementById("<%= hfQuarter.ClientID %>").value = quarter;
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
        <table id="tblGLPeriods" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGLPeriods" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        Width="100%" AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        CellSpacing="0" DataSourceID="edsGLPeriods" GridLines="None">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="validateGLPeriods" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnCommand="rgGLPeriods_OnCommand" OnGridCreated="rgGLPeriods_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="GLP_ID" DataSourceID="edsGLPeriods" EditMode="InPlace">
                            <CommandItemTemplate>
                                <table id="tblItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add GL Period" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add GL Period"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                    CancelText="Cancel" UniqueName="EditGLPeriods">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="25px" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="NAME" UniqueName="NAME"
                                    FilterControlWidth="270px">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" Text='<%# Bind("NAME") %>'
                                            Width="100px" TabIndex="1" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="validateGLPeriods"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="70px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="YEAR" DataType="System.Int16" FilterControlAltText="Filter YEAR column"
                                    HeaderText="Year" SortExpression="YEAR" UniqueName="YEAR" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbYear" runat="server" Width="40px" TabIndex="2"
                                            DataType="Double" NumberFormat-GroupSeparator="" CssClass="AlignRight" MaxLength="4"
                                            DbValue='<%# Bind("YEAR") %>' ValidationGroup="validateGLPeriods" NumberFormat-DecimalDigits="0">
                                            <ClientEvents OnBlur="rntbYear_OnBlur" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblYearMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvYear" runat="server" Display="Dynamic" ControlToValidate="rntbYear"
                                            ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateGLPeriods">Please enter Year</asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblYear" runat="server" Text='<%# Eval("YEAR") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="40px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="40px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MONTH" DataType="System.Int16" FilterControlAltText="Filter MONTH column"
                                    HeaderText="Month" SortExpression="MONTH" UniqueName="MONTH" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50px">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbMonth" runat="server" Width="40px" TabIndex="3"
                                            DataType="Double" CssClass="AlignRight" MaxLength="2" DbValue='<%# Bind("MONTH") %>'
                                            ValidationGroup="validateGLPeriods" NumberFormat-DecimalDigits="0">
                                            <ClientEvents OnBlur="rntbMonth_OnBlur" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMonthMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvMonth" runat="server" Display="Dynamic" ControlToValidate="rntbMonth"
                                            ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateGLPeriods">Please enter Month</asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMonth" runat="server" Text='<%# Eval("MONTH") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="25px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLOSED_FLAG" FilterControlAltText="Filter CLOSED_FLAG column"
                                    HeaderText="Closed?" SortExpression="CLOSED_FLAG" UniqueName="CLOSED_FLAG" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50px">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCLOSED_FLAG" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("CLOSED_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCLOSED_FLAG_OnClientSelectedIndexChanged" Width="75px"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCLOSED_FLAG" runat="server">
                                            <script type="text/javascript">
                                                function rcbCLOSED_FLAG_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("CLOSED_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("CLOSED_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbClsdFlgEditIns" runat="server" TabIndex="4" Checked='<%# IIF(Eval("CLOSED_FLAG") Is DBNull.Value,"True",IIF(Eval("CLOSED_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbClsdFlgEditIns" Checked="false" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbClsdFlgEditIns" runat="server" Checked='<%# IIF(Eval("CLOSED_FLAG")="Y", "True", "False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="25px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="START_DATE" DataType="System.DateTime" HeaderText="Start Date"
                                    SortExpression="START_DATE" UniqueName="START_DATE" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" FilterControlAltText="Filter START_DATE column" CurrentFilterFunction="Custom">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblStartDateIns" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblStartDateIns" runat="server" SkinID="NoBold" Text='<%# Bind("START_DATE","{0:MM/dd/yy}") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStartDate" runat="server" Text='<%# Bind("START_DATE","{0:MM/dd/yy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="END_DATE" DataType="System.DateTime" FilterControlAltText="Filter END_DATE column"
                                    HeaderText="End Date" SortExpression="END_DATE" UniqueName="END_DATE" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEndDateIns" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEndDateIns" runat="server" SkinID="NoBold" Text='<%# Eval("END_DATE","{0:MM/dd/yy}") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEndDate" runat="server" Text='<%# Eval("END_DATE","{0:MM/dd/yy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="QUARTER" DataType="System.Int16" FilterControlAltText="Filter QUARTER column"
                                    HeaderText="Quarter" SortExpression="QUARTER" UniqueName="QUARTER" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblQuarter" runat="server" Text='<%# Eval("QUARTER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="20px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                    ConfirmTextFields="NAME" CommandName="Delete" ButtonType="ImageButton" ConfirmTextFormatString="Are you sure you want to delete the GL - Period - {0} ?">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                    <HeaderStyle Width="25px" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsGLPeriods" runat="server" OnInserting="edsGLPeriods_CUDFunction"
                        OnUpdating="edsGLPeriods_CUDFunction" DefaultContainerName="Maintenance1" EnableDelete="True"
                        EnableFlattening="False" EnableInsert="True" EnableUpdate="True" EntitySetName="GL_PERIODS"
                        OrderBy="it.START_DATE DESC">
                        <InsertParameters>
                            <asp:Parameter Name="CLOSED_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="CLOSED_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfStrtDate" runat="server" />
                    <asp:HiddenField ID="hfEndDate" runat="server" />
                    <asp:HiddenField ID="hfQuarter" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
