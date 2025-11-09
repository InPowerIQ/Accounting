<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NamedAccounts.aspx.vb" Inherits="Maintenance_NamedAccounts" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNmdAccounts" runat="server">
    <telerik:RadScriptManager ID="rsmNmdAccounts" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpNmdAcc" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramNmdAcc" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgNmdAccounts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgNmdAccounts" LoadingPanelID="ralpNmdAcc" />
                    <telerik:AjaxUpdatedControl ControlID ="hfAccID" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock runat="server" ID="rsbNmdAccounts">
        <script type="text/javascript" language="javascript">

            var lblAccName, lblAccType, lblAccCategory, hfAccID;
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

            function imgDefAcc_OnClientClick(sender) {
                rtbAccNum = $find(sender.id.replace("imgDefAcc", "rtbDefAcc"));
                lblAccName = document.getElementById(sender.id.replace("imgDefAcc", "lblAccNameEdit"));
                lblAccType = document.getElementById(sender.id.replace("imgDefAcc", "lblAccTypEdit"));
                lblAccCategory = document.getElementById(sender.id.replace("imgDefAcc", "lblAccCtgEdit"));

                ucAccSearch("", "");    //call to function in user control.
                return false;
            }

            function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                document.getElementById("<%= hfAccID.ClientID %>").value = acc_id;
                rtbAccNum.set_value(acc_num);
                lblAccName.innerHTML = acc_name;
                lblAccType.innerHTML = acc_type;
                lblAccCategory.innerHTML = category;
            }

            function rtbDefAcc_OnClientBlur(sender) {
                rtbAccNum = sender;
                hfAccID = document.getElementById("<%= hfAccID.ClientID %>");
                lblAccName = document.getElementById(sender.get_id().replace("rtbDefAcc", "lblAccNameEdit"));
                lblAccType = document.getElementById(sender.get_id().replace("rtbDefAcc", "lblAccTypEdit"));
                lblAccCategory = document.getElementById(sender.get_id().replace("rtbDefAcc", "lblAccCtgEdit"));

                if (rtbAccNum.get_value() != "") {
                    wsAccounting.validateAccountNumber(rtbAccNum.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                }
                else {
                    lblAccName.innerHTML = "";
                    lblAccType.innerHTML = "";
                    lblAccCategory.innerHTML = "";
                    rtbAccNum.set_value("");
                }
            }

            function validateAccNumSuccess(result) {
                if (result[1] == null) {
                    lblAccName.innerHTML = "";
                    lblAccType.innerHTML = "";
                    lblAccCategory.innerHTML = "";
                    rtbAccNum.set_value("");
                    alert("The Account Number you have entered does not exists.");
                    rtbAccNum.focus();
                }
                else if (result[1].toString().indexOf("ERROR") != -1) {
                    lblAccName.innerHTML = "";
                    lblAccType.innerHTML = "";
                    lblAccCategory.innerHTML = "";
                    rtbAccNum.set_value("");
                    alert(result[1].toString().split("|")[1]);
                    rtbAccNum.focus();
                }
                else {
                    hfAccID.value = result[1];
                    lblAccName.innerHTML = result[0];
                    lblAccType.innerHTML = result[2];
                    lblAccCategory.innerHTML = result[3];
                }
            }

            function validataAccNumFailure() {
                rtbAccNum.set_value("");
                lblAccName.innerHTML = "";
                lblAccType.innerHTML = "";
                lblAccCategory.innerHTML = "";
                alert("Problem in validating Account Number. Please contact Administrator.");
            }

            //rgNmdAccounts
            function rgNmdAccounts_OnGridCreated(sender, args) {
                var browserWinHeight;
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
                var otherCtrlHt = 155;
                var scrollArea = sender.GridDataDiv;
                var DecidedHt = (browserWinHeight - otherCtrlHt) * 0.50;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (DecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = DecidedHt + "px";
                }
            }

            function rcbAccNameCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                if (sender.get_value() != "") {                    
                    document.getElementById(sender.get_element().id.replace("rcbAccNameCode", "lblDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblAccDescription").innerHTML;
                }
                else {
                    sender.set_value("");
                    document.getElementById(sender.get_element().id.replace("rcbAccNameCode", "lblDescription")).innerHTML = "";
                }
            }

            function rcbAccNameCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_text("");
                    document.getElementById(sender.get_element().id.replace("rcbAccNameCode", "lblDescription")).innerHTML = "";
                }
            }

            function rcbBnkAccCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.set_value("");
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblNmdAcc" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <telerik:RadGrid ID="rgNmdAccounts" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    Width="100%" CellSpacing="0" DataSourceID="edsNamedAccounts" GridLines="None">
                    <GroupingSettings CaseSensitive="false" />
                    <ValidationSettings ValidationGroup="vgNmdAccounts" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" />
                        <ClientEvents OnGridCreated="rgNmdAccounts_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="NA_ID,ACC_ID"
                        EditMode="InPlace" AllowMultiColumnSorting="true">
                        <CommandItemTemplate>
                            <table id="tblItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Named Account" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Named Account"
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="NmdAccountsEdit" InsertText="Save">
                                <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <%--  NAMED ACOUNTS--%>
                            <telerik:GridTemplateColumn DataField="ACC_NAME_CODE" FilterControlAltText="Filter ACC_NAME_CODE column"
                                HeaderText="Acc Name Code" SortExpression="ACC_NAME_CODE" UniqueName="ACC_NAME_CODE"
                                AutoPostBackOnFilter="true" FilterControlWidth="100px">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbAccNameCode" runat="server" SelectedValue='<%# Bind("ACC_NAME_CODE") %>'
                                        TabIndex="1" OnClientSelectedIndexChanged="rcbAccNameCode_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbAccNameCode_OnClientDropDownClosed" DropDownWidth="550px"
                                        DataSourceID="edsAccountNames" DataTextField="ACC_NAME_CODE" EnableLoadOnDemand="true"
                                        MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientKeyPressing="OnClientKeyPressing" DataValueField="ACC_NAME_CODE" EmptyMessage="Select"
                                        Width="135px" HighlightTemplatedItems="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 175px;">
                                                        <asp:Label ID="lblNameCode" runat="server" Text="Acc Name Code"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblAccDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 175px;">
                                                        <asp:Label ID="lblAccNameCode" runat="server" SkinID="NoBold" Text='<%# Eval("ACC_NAME_CODE") %>'></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblMandAccCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAccCode" runat="server" ControlToValidate="rcbAccNameCode"
                                        Display="Dynamic" ErrorMessage="Please select Acc Name Code" ForeColor="Red"
                                        ValidationGroup="vgNmdAccounts">
                                    </asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccountNameCode" runat="server" Text='<%# Bind("ACC_NAME_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="175px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="175px" />
                            </telerik:GridTemplateColumn>
                            <%--ACCOUNT_NAMES--%>
                            <telerik:GridTemplateColumn DataField="ACCOUNT_NAMES.DESCRIPTION" FilterControlAltText="Filter ACCOUNT_NAMES.DESCRIPTION column"
                                FilterControlWidth="220px" HeaderText="Account Name Description" SortExpression="ACCOUNT_NAMES.DESCRIPTION"
                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" ></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("ACCOUNT_NAMES.DESCRIPTION")%>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccountDesc" runat="server" Text='<%# Eval("ACCOUNT_NAMES.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="300px" />
                            </telerik:GridTemplateColumn>
                            <%--  NAMED ACOUNTS--%>
                            <telerik:GridTemplateColumn DataField="OTHER_CRITERIA" FilterControlAltText="Filter OTHER_CRITERIA column"
                                AutoPostBackOnFilter="true" HeaderText="Other Criteria" SortExpression="OTHER_CRITERIA"
                                UniqueName="OTHER_CRITERIA" FilterControlWidth="100px">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbBnkAccCode" runat="server" SelectedValue='<%# Bind("OTHER_CRITERIA") %>'
                                        TabIndex="2" DropDownWidth="550px" DataSourceID="edsBankAccounts" DataTextField="BNK_ACC_CODE"
                                        MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientKeyPressing="OnClientKeyPressing" DataValueField="BNK_ACC_CODE" EmptyMessage="Select"
                                        Width="130px" HighlightTemplatedItems="true" EnableLoadOnDemand="true" OnClientDropDownClosed="rcbBnkAccCode_OnClientDropDownClosed">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblBAccCode" runat="server" Text="Bank Account Code"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblAccDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblBAccount" runat="server" Text="Bank Account #"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblAccNameCode" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblBnkAcc" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblBnkAccountCode" runat="server" Text='<%# Bind("OTHER_CRITERIA") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACC_NUM" DataField="ACCOUNT.ACC_NUM"
                                FilterControlAltText="Filter ACCOUNT.ACC_NUM column" HeaderText="Account #" UniqueName="ACCOUNT.ACC_NUM"
                                FilterControlWidth="100px" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <table cellpadding="0" cellspacing="0">
                                        <tr>
                                            <td valign="top" style="border: 0px;">
                                                <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                    ToolTip="Search Account" TabIndex="3" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                            </td>
                                            <td valign="top" style="border: 0px;">
                                                <telerik:RadTextBox ID="rtbDefAcc" runat="server" Width="130px" MaxLength="15" TabIndex="4"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    <ClientEvents OnBlur="rtbDefAcc_OnClientBlur" />
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblMandAccount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAcc" runat="server" ControlToValidate="rtbDefAcc"
                                                    Display="Dynamic" ErrorMessage="Please select Account" Color="Red" ValidationGroup="vgNmdAccounts">
                                                </asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <table cellpadding="0" cellspacing="0">
                                        <tr>
                                            <td valign="top" style="border: 0px;">
                                                <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                    ToolTip="Search Account" TabIndex="3" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                            </td>
                                            <td valign="top" style="border: 0px;">
                                                <telerik:RadTextBox ID="rtbDefAcc" runat="server" Width="130px" Text='<%# Eval("ACCOUNT.ACC_NUM") %>'
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    TabIndex="4" MaxLength="15">
                                                    <ClientEvents OnBlur="rtbDefAcc_OnClientBlur" />
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblMandAccount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAcc" runat="server" ControlToValidate="rtbDefAcc"
                                                    Display="Dynamic" ErrorMessage="Please select Account" ForeColor="Red" ValidationGroup="vgNmdAccounts">
                                                </asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDefaultAcc" Text='<%# Eval("ACCOUNT.ACC_NUM") %>' runat="server"
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="250px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn SortExpression="ACCOUNT.NAME" DataField="ACCOUNT.NAME"
                                FilterControlAltText="Filter ACCOUNT.NAME column" HeaderText="Account Name" UniqueName="ACCOUNT.NAME"
                                FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblAccNameEdit" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblAccNameEdit" runat="server" SkinID="NoBold" Text='<%# Eval("ACCOUNT.NAME") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccName" Text='<%# Eval("ACCOUNT.NAME") %>' runat="server" SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="400px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="400px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE" DataField="ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE"
                                FilterControlAltText="Filter ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE column" HeaderText="Account Type"
                                UniqueName="ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE" FilterControlWidth="100px" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblAccTypEdit" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblAccTypEdit" runat="server" SkinID="NoBold" Text='<%# Eval("ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccType" Text='<%# Eval("ACCOUNT.ACCNT_TYPES.ACC_TYP_CODE") %>'
                                        runat="server" SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="160px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="160px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACCNT_TYPES.CATEGORY" DataField="ACCOUNT.ACCNT_TYPES.CATEGORY"
                                FilterControlAltText="Filter ACCOUNT.ACCNT_TYPES.CATEGORY column" HeaderText="Category"
                                UniqueName="ACCOUNT.ACCNT_TYPES.CATEGORY" FilterControlWidth="100px" AutoPostBackOnFilter="true">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblAccCtgEdit" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblAccCtgEdit" runat="server" SkinID="NoBold" Text='<%# Eval("ACCOUNT.ACCNT_TYPES.CATEGORY") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAccCategory" Text='<%# Eval("ACCOUNT.ACCNT_TYPES.CATEGORY") %>'
                                        runat="server" SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="160px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="160px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="NmdAccountsDeletecolumn" ConfirmTextFields="ACC_NAME_CODE" ConfirmTextFormatString="Are you sure you want to delete the Acc Name Code - {0}?">
                                <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsNamedAccounts" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" Include="ACCOUNT_NAMES, ACCOUNT,ACCOUNT.ACCNT_TYPES"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="NAMED_ACCOUNTS" OnInserting="edsNamedAccounts_CUDFunction"
                    OnUpdating="edsNamedAccounts_CUDFunction" OrderBy="it.ACC_NAME_CODE, it.OTHER_CRITERIA, it.ACCOUNT.ACC_NUM">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="hfAccID" Name="ACC_ID" DbType="Int32" PropertyName="Value" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:ControlParameter ControlID="hfAccID" Name="ACC_ID" DbType="Int32" PropertyName="Value" />
                    </UpdateParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsAccountNames" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="ACCOUNT_NAMES">
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsBankAccounts" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="BANK_ACCOUNTS">
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <UC:ucAccounts ID="ucAccounts" runat="server" />
                <asp:HiddenField ID="hfAccID" runat="server" Value="0" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
