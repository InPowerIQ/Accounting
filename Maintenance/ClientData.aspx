<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClientData.aspx.vb" Inherits="Maintenance_ClientData" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .LabelUpperCase
        {
            text-transform: uppercase;
        }
    </style>
</head>
<body>
    <form id="fmClientData" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpClientData" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmClientData" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramClientData" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClientData">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClientData" LoadingPanelID="ralpClientData" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock runat="server" ID="rsbClientData">
            <script type="text/javascript" language="javascript">
                var rtbAccNum, lblAccName, hfAccID, imgDelete, valAccNumFlag = "Y";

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

                function rgClientData_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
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
                    var decidedHt = browserWinHeight - 150;

                    decidedHt = decidedHt * 0.95;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgClientData_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("validateClientData") || valAccNumFlag == "N")
                            args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function imgDefAcc_OnClientClick(sender) {
                    hfAccID = document.getElementById(sender.id.replace("imgDefAcc", "hfAccID"));
                    rtbAccNum = $find(sender.id.replace("imgDefAcc", "rtbDefAcc"));
                    lblAccName = document.getElementById(sender.id.replace("imgDefAcc", "lblAccNameEdit"));
                    imgDelete = document.getElementById(sender.id.replace("imgDefAcc", "imgDelete"));
                    ucAccSearch("", "");    //call to function in user control.
                    return false;
                }

                function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                    hfAccID.value = acc_id;
                    rtbAccNum.set_value(acc_num);
                    lblAccName.innerHTML = acc_name;
                    if (acc_id != "") {
                        imgDelete.style.display = "";
                        if (category != "REVENUE") {
                            alert("Warning: The default account should be a Revenue account");
                        }
                    } else {
                        imgDelete.style.display = "none";
                    }
                }

                function rtbDefAcc_OnClientBlur(sender) {
                    rtbAccNum = sender;
                    hfAccID = document.getElementById(sender.get_id().replace("rtbDefAcc", "hfAccID"));
                    hfAccID.value = "";
                    lblAccName = document.getElementById(sender.get_id().replace("rtbDefAcc", "lblAccNameEdit"));
                    imgDelete = document.getElementById(sender.get_id().replace("rtbDefAcc", "imgDelete"));
                    if (rtbAccNum.get_value() != "") {
                        valAccNumFlag = "N";
                        wsAccounting.validateAccountNumber(rtbAccNum.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                    }
                }

                function validateAccNumSuccess(result) {
                    if (result[1] == null) {
                        lblAccName.innerHTML = "";
                        rtbAccNum.set_value("");
                        alert("Invalid Account");
                        rtbAccNum.focus();
                    }
                    else if (result[1].toString().indexOf("ERROR") != -1) {
                        lblAccName.innerHTML = "";
                        rtbAccNum.set_value("");
                        alert(result[1].split("|")[1]);
                        rtbAccNum.focus();
                    }
                    else {
                        hfAccID.value = result[1];
                        lblAccName.innerHTML = result[0];
                        imgDelete.style.display = "";
                        if (result[3] != "REVENUE") {
                            alert("Warning: The default account should be a Revenue account");
                        }
                    }
                    valAccNumFlag = "Y";
                }

                function validataAccNumFailure() {
                    rtbAccNum.set_value("");
                    lblAccName.innerHTML = "";
                    alert("Problem in validating Account Number. Please contact Administrator.");
                    rtbAccNum.focus();
                    valAccNumFlag = "Y";
                }

                function imgDelete_OnClientClick(sender) {
                    hfAccID = document.getElementById(sender.id.replace("imgDelete", "hfAccID"));
                    rtbAccNum = $find(sender.id.replace("imgDelete", "rtbDefAcc"));
                    lblAccName = document.getElementById(sender.id.replace("imgDelete", "lblAccNameEdit"));
                    imgDelete = document.getElementById(sender.id.replace("imgDelete", "imgDelete"));

                    hfAccID.value = "";
                    rtbAccNum.set_value("");
                    lblAccName.innerHTML = "";
                    imgDelete.style.display = "none";
                    return false;
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                                          
            </script>
        </telerik:RadScriptBlock>
        <table id="tblClientData" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClientData" runat="server" AllowFilteringByColumn="false"
                        AllowSorting="True" CellSpacing="0" DataSourceID="sdsClientData" Width="100%"
                        GroupPanelPosition="Top" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="50">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="validateClientData" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" FrozenColumnsCount="3" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgClientData_OnGridCreated" OnCommand="rgClientData_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" DataKeyNames="pty_id,acc_id" AutoGenerateColumns="false"
                            EditMode="InPlace" CommandItemDisplay="Top" InsertItemPageIndexAction="ShowItemOnCurrentPage">
                            <CommandItemTemplate>
                                <table id="tblClientDataMenu" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Client Data" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Client Data" SkinID="NoBold"
                                                CommandName="InitInsert"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClientClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkClientShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ClientDataEdit">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle Width="60px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="Client ID" UniqueName="ClientID" DataField="PARTY_NUM"
                                    SortExpression="PARTY_NUM" FilterControlAltText="Filter ClientID column" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80px">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbClientID" Text='<%# Eval("PARTY_NUM") %>' runat="server"
                                            MaxLength="10" TabIndex="1" Style="text-transform: uppercase" Width="95px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblClientIDMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvClientID" runat="server" ControlToValidate="rtbClientID"
                                            Display="Dynamic" ErrorMessage="RequiredFieldValidator" ValidationGroup="validateClientData">Please enter Client ID</asp:RequiredFieldValidator>
                                        <asp:HiddenField ID="hfPtyID" runat="server" Value='<%# Eval("PTY_ID") %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblClientID" runat="server" Text='<%# Eval("PARTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="135px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="135px"></ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME" SortExpression="NAME" FilterControlAltText="Filter Name column"
                                    HeaderText="Name" FilterControlWidth="270px" UniqueName="Name" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" Text='<%# Eval("NAME") %>' runat="server" Width="290px"
                                            MaxLength="40" TabIndex="2" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            Display="Dynamic" ErrorMessage="RequiredFieldValidator" ValidationGroup="validateClientData">Please enter Name</asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="315px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="315px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME_F" SortExpression="NAME_F" FilterControlAltText="Filter FirstName column"
                                    HeaderText="First Name" UniqueName="FirstName" FilterControlWidth="150px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFirstName" Text='<%# Eval("NAME_F") %>' runat="server"
                                            MaxLength="20" TabIndex="3" Style="text-transform: uppercase" Width="165px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("NAME_F") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="195px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="195px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME_MI" SortExpression="NAME_MI" FilterControlAltText="Filter MI column"
                                    HeaderText="MI" UniqueName="MI" FilterControlWidth="20px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMI" Text='<%# Eval("NAME_MI") %>' runat="server" Width="30px"
                                            MaxLength="1" TabIndex="4" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMiddleName" runat="server" Text='<%# Eval("NAME_MI") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="60px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS" SortExpression="ADDRESS" FilterControlAltText="Filter Address column"
                                    HeaderText="Address" UniqueName="Address" FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddress" Text='<%# Eval("ADDRESS") %>' runat="server"
                                            MaxLength="40" TabIndex="5" Style="text-transform: uppercase" Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress" runat="server" Text='<%# Eval("ADDRESS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS_2" SortExpression="ADDRESS_2" FilterControlAltText="Filter Line2 column"
                                    HeaderText="Line 2" UniqueName="Line2" FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddLine2" Text='<%# Eval("ADDRESS_2") %>' runat="server"
                                            MaxLength="40" TabIndex="6" Style="text-transform: uppercase" Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddLine2" runat="server" Text='<%# Eval("ADDRESS_2") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CITY" SortExpression="CITY" FilterControlAltText="Filter City column"
                                    HeaderText="City" UniqueName="City" FilterControlWidth="120px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCity" Text='<%# Eval("CITY") %>' runat="server" Width="130px"
                                            MaxLength="15" TabIndex="7" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="160px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="160px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE" SortExpression="STATE" FilterControlAltText="Filter State column"
                                    HeaderText="State" UniqueName="State" FilterControlWidth="25px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbState" Text='<%# Eval("STATE") %>' runat="server" Width="35px"
                                            MaxLength="2" TabIndex="8" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="65px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="65px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP" SortExpression="ZIP" FilterControlAltText="Filter Zip column"
                                    HeaderText="Zip" UniqueName="Zip" FilterControlWidth="40px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbZip" Text='<%# Eval("ZIP") %>' runat="server" Width="50px"
                                            MaxLength="5" TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="80px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP_EXT" SortExpression="ZIP_EXT" FilterControlAltText="Filter ZipExt column"
                                    HeaderText="Zip Ext" UniqueName="ZipExt" FilterControlWidth="35px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbZipExt" Text='<%# Eval("ZIP_EXT") %>' runat="server" Width="50px"
                                            MaxLength="4" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblZipExt" runat="server" Text='<%# Eval("ZIP_EXT") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="75px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="75px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PHONE_1" SortExpression="PHONE_1" FilterControlAltText="Filter MainPhone column"
                                    HeaderText="Main Phone #" UniqueName="MainPhone" FilterControlWidth="135px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMainPh" Text='<%# Eval("PHONE_1") %>' runat="server" Width="145px"
                                            MaxLength="20" TabIndex="11" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMainPh" runat="server" Text='<%# Eval("PHONE_1") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="175px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="175px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PHONE_2" SortExpression="PHONE_2" FilterControlAltText="Filter ContactPhone column"
                                    HeaderText="Contact Phone #" UniqueName="ContactPhone" FilterControlWidth="135px"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbContactPh" Text='<%# Eval("PHONE_2") %>' runat="server"
                                            MaxLength="20" TabIndex="12" Style="text-transform: uppercase" Width="145px"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblContactPh" runat="server" Text='<%# Eval("PHONE_2") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="175px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="175px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PHONE_3" SortExpression="PHONE_3" FilterControlAltText="Filter OtherPhone column"
                                    HeaderText="Other Phone #" UniqueName="OtherPhone" FilterControlWidth="135px"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbOtherPh" Text='<%# Eval("PHONE_3") %>' runat="server"
                                            MaxLength="20" TabIndex="13" Style="text-transform: uppercase" Width="145px"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblOtherPh" Text='<%# Eval("PHONE_3") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="175px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="175px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FAX" SortExpression="FAX" FilterControlAltText="Filter Fax column"
                                    HeaderText="Fax #" UniqueName="Fax" FilterControlWidth="135px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFax" Text='<%# Eval("FAX") %>' runat="server" Width="145px"
                                            MaxLength="20" TabIndex="14" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFax" Text='<%# Eval("FAX") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="175px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="175px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn SortExpression="ACC_NUM" DataField="ACC_NUM" FilterControlAltText="Filter DefaultAccount column"
                                    HeaderText="Default Account" UniqueName="DefaultAccount" FilterControlWidth="120px"
                                    AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td valign="top" style="border: 0px;">
                                                    <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                        Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);"
                                                        ToolTip="Search Account" />
                                                </td>
                                                <td valign="top" style="border: 0px;">
                                                    <telerik:RadTextBox ID="rtbDefAcc" runat="server" Width="130px" TabIndex="15" MaxLength="15"
                                                        Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        <ClientEvents OnBlur="rtbDefAcc_OnClientBlur" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="border: 0px;">
                                                    <asp:ImageButton ID="imgDelete" runat="server" ImageUrl="~/Picture/Cancel.gif" Width="20px"
                                                        ToolTip="Delete Account" Height="20px" OnClientClick="return imgDelete_OnClientClick(this);"
                                                        Style="display: none;" />
                                                    <asp:HiddenField ID="hfAccID" runat="server" Value="" />
                                                </td>
                                            </tr>
                                        </table>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td valign="top" style="border: 0px;">
                                                    <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                        ToolTip="Search Account" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                </td>
                                                <td valign="top" style="border: 0px;">
                                                    <telerik:RadTextBox ID="rtbDefAcc" runat="server" Width="130px" Text='<%# Eval("ACC_NUM") %>'
                                                        TabIndex="15" MaxLength="15" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        <ClientEvents OnBlur="rtbDefAcc_OnClientBlur" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="border: 0px;">
                                                    <asp:ImageButton ID="imgDelete" runat="server" ImageUrl="~/Picture/Cancel.gif" Width="20px"
                                                        ToolTip="Delete Account" Height="20px" OnClientClick="return imgDelete_OnClientClick(this);"
                                                        Style="display: none;" />
                                                    <asp:HiddenField ID="hfAccID" runat="server" Value='<%# Eval("ACC_ID") %>' />
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDefaultAcc" Text='<%# Eval("ACC_NUM") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="230px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="230px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn SortExpression="ACC_NAME" DataField="ACC_NAME" FilterControlAltText="Filter AccountName column"
                                    HeaderText="Account Name" UniqueName="AccountName" FilterControlWidth="270px"
                                    AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblAccNameEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAccNameEdit" Text='<%# Eval("ACC_NAME") %>' CssClass="LabelUpperCase"
                                            runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccName" Text='<%# Eval("ACC_NAME") %>' CssClass="LabelUpperCase"
                                            runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="E_M" SortExpression="E_M" FilterControlAltText="Filter Email column"
                                    HeaderText="E-mail" UniqueName="Email" FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEmail" Text='<%# Eval("E_M") %>' runat="server" Width="280px"
                                            MaxLength="50" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEmail" Text='<%# Eval("E_M") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WEB" SortExpression="WEB" FilterControlAltText="Filter WebURL column"
                                    HeaderText="Web URL" UniqueName="WebURL" FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbWebUrl" Text='<%# Eval("WEB") %>' runat="server" Width="280px"
                                            MaxLength="100" TabIndex="17" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblWebUrl" Text='<%# Eval("WEB") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEMO" SortExpression="MEMO" FilterControlAltText="Filter Memo column"
                                    HeaderText="Memo" UniqueName="Memo" FilterControlWidth="270px" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMemo" Text='<%# Eval("MEMO") %>' runat="server" Width="280px"
                                            MaxLength="80" TabIndex="18" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemo" Text='<%# Eval("MEMO") %>' runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" HorizontalAlign="Left" Width="310px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsClientData" runat="server" ProviderName="Oracle.DataAccess.Client"
                        SelectCommand="SELECT 
                             pa.pty_id,
                             pa.party_num,
                             pa.name,
                             pa.name_f,
                             pa.name_mi,
                             pa.city,
                             pa.address,
                             pa.state,
                             pa.zip,
                             pa.zip_ext,
                             pa.phone_1,
                             pa.phone_2,
                             pa.phone_3,
                             pa.fax,
                             pa.web,
                             pa.memo,
                             pa.e_m,
                             pa.address_2,
                             ac.name acc_name,
                             ac.acc_num,
                             ac.acc_id
                        FROM
                            parties              pa
                            JOIN party_usages    pu  ON  (pu.pty_id = pa.pty_id)
                            JOIN party_types     pt  ON  (pt.pty_typ_id = pu.pty_typ_id)
                            LEFT JOIN accounts        ac  ON  (ac.acc_id = pa.acc_id)
                        WHERE
                            pt.pty_typ_code IN ('C','G')
                        ORDER BY
                            pa.party_num ASC, 
                            pa.name,
                            pa.name_f,
                            pa.name_mi
    "></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ucAccounts ID="ucAccounts" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
