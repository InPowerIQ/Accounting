<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PartyCharacterization.aspx.vb"
    Inherits="Maintenance_PartyCharacterization" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<body>
    <form id="frmPtyChar" runat="server">
    <telerik:RadScriptManager ID="rsmParties" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPtyChar" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPtyChar" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblParties">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl LoadingPanelID="ralpPtyChar" ControlID="tblParties" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock runat="server" ID="rsbParty">
        <script type="text/javascript" language="javascript">

            var rtbAccName, AccID, rtbDefAcc;

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbPartyID").focus();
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

            function imgFind_OnClientClick(sender) {
                if ($find("<%= rgPtyUsg.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel the changes");
                    return false;
                }
                else {
                    ucPartySearch("Party", "");
                    return false;
                }

            }

            function imgAddParty_OnClientClick(sender) {
                if ($find("<%= rgPtyUsg.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function ucPartySearchReturn(ptyID, accID, accnum, accname) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                document.getElementById("<%= hfAccID.ClientID %>").value = accID;
                $find("<%= rgParties.ClientID %>").get_masterTableView().rebind();
                $telerik.findElement($find("<%= rgParties.ClientID %>").get_element(), "imgAddParty").style.display = "inline"
            }

            function imgDefAcc_OnClientClick(sender) {
                rtbDefAcc = $find(sender.id.replace("imgDefAcc", "rtbAccNum"));
                rtbAccName = $find(sender.id.replace("imgDefAcc", "rtbAccName"));
                ucAccSearch("", "");    //call to function in user control.
                return false;
            }

            function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                document.getElementById("<%= hfAccID.ClientID %>").value = acc_id;
                rtbDefAcc.set_value(acc_num); 
                rtbAccName.set_value(acc_name);
                if (acc_id != "") {
                    if (category != "REVENUE" && category != "EXPENSE") {
                        alert("Warning: The default account should either be an Expense account or a Revenue account");
                    }
                }
            }

            function rtbAccNum_OnClientBlur(sender) {
                rtbAccName = $find(sender.get_id().replace("rtbAccNum", "rtbAccName"));
                if (sender.get_value() != "") {
                    wsAccounting.validateAccountNumber(sender.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                }
                else {
                    rtbAccName.set_value("");
                    document.getElementById("<%= hfAccID.ClientID %>").value = "";
                }

            }

            function validateAccNumSuccess(result) {
                if (result[1] == null) {
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").innerHTML = "";
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccName").innerHTML = "";
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").set_value("");
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccName").set_value("");
                    alert("Invalid Account");
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").focus();
                    return false;
                }
                else if (result[1].toString().indexOf("ERROR") != -1) {
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").set_value("");
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccName").set_value("");
                    alert(result[1].toString().split("|")[1]);
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").focus();
                }
                else {
                    document.getElementById("<%= hfAccID.ClientID %>").value = result[1];
                    $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccName").set_value(result[0]);
                    if (result[3] != "REVENUE" && result[3] != "EXPENSE") {
                        alert("Warning: The default account should either be an Expense account or a Revenue account");
                    }
                }
            }

            function validataAccNumFailure() {
                $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccNum").set_value("");
                $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbAccName").set_value("");
                alert("Problem in validating Account Number. Please contact Administrator.");
            }

            function rgPtyUsg_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (sender.get_id() == "rgPtyUsg") {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                }

            }

            function rgPtyUsg_OnCommand(sender, args) {
                if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == 0) {
                    alert("Please select Party before adding Party Usage");
                    args.set_cancel(true);
                }
            }

            function rcbPtyCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                document.getElementById(sender.get_id().replace("rcbPtyTypCode", "lblDescription")).innerHTML = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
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
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rbDelete_OnClientClicking(sender, args) {
                if ($find("<%= rgPtyUsg.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
                else if (!confirm("Are you sure you want to delete the Party Detail? -" + $telerik.findControl($find("<%= rgParties.ClientID %>").get_element(), "rtbPartyID").get_value() )) {
                    args.set_cancel(true);
                }
            }

            function rbUpdate_OnClientClicking(sender, args) {
                if ($find("<%= rgPtyUsg.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }

            function rbCancel_OnClientClicking(sender, args) {
                if ($find("<%= rgPtyUsg.ClientID %>").get_masterTableView().get_isItemInserted() == true) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
                             
        </script>
    </telerik:RadScriptBlock>
    <table id="tblParties" runat="server" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <UC:ucPartySearch ID="ucPartySearch" runat="server" />
                            <UC:ucAccounts ID="ucAccounts" runat="server" />
                            <asp:HiddenField ID="hfSelPtyID" runat="server" Value="0" />
                            <asp:HiddenField ID="hfAccID" runat="server" Value="0" />
                        </td>
                    </tr>
                </table>
                <fieldset style="width: 1100px;">
                    <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="True" CellSpacing="0"
                        DataSourceID="edsParty" Width="100%" GridLines="None" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" ShowHeader="false">
                        <ValidationSettings ValidationGroup="valParty" />
                        <MasterTableView AllowSorting="False" AutoGenerateColumns="False" EditMode="EditForms"
                            DataKeyNames="PTY_ID,PARTY_NUM" NoMasterRecordsText="" CommandItemDisplay="None">
                            <Columns>
                                <telerik:GridTemplateColumn UniqueName="Party" EditFormHeaderTextFormat="">
                                    <InsertItemTemplate>
                                        <table id="tbl" runat="server">
                                            <tr>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Party" OnClientClick="return imgFind_OnClientClick(this);" />
                                                    <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add Party"
                                                        CommandName="Add" ImageUrl="~/Picture/AddRecord.gif" Style="display: none;" />
                                                </td>
                                                <td valign="top">
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblPtyID" runat="server" Text="Party ID"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbPartyID" runat="server" Text='<%# Bind("PARTY_NUM") %>'
                                                                    TabIndex="1" Width="115px" Style="text-transform: uppercase;" MaxLength="10"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblMandNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:Label ID="lblPartyErr" runat="server" Text="" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPtyID" runat="server" ControlToValidate="rtbPartyID"
                                                                    Display="Dynamic" ErrorMessage="Please enter Party ID" ForeColor="Red" ValidationGroup="valParty">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td width="35px" align="left" valign="top">
                                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' Width="255px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="2" Style="text-transform: uppercase;" MaxLength="40">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblMandName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                                                    Display="Dynamic" ErrorMessage="Please enter Party Name" ForeColor="Red" ValidationGroup="valParty">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td width="65px" align="left" valign="top">
                                                                <asp:Label ID="lblFtName" runat="server" Text="First Name"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbFtName" runat="server" Text='<%# Bind("NAME_F") %>' Width="140px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="3" Style="text-transform: uppercase;" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="20" align="left" valign="top">
                                                                <asp:Label ID="lblMiName" runat="server" Text="MI" Width="20px"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMiName" runat="server" Text='<%# Bind("NAME_MI") %>' Width="25px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="4" Style="text-transform: uppercase;" MaxLength="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="30px" align="left" valign="top">
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" DateInput-DateFormat="MM/dd/yy"
                                                                    DbSelectedDate='<%# Bind("BIRTH_DATE") %>'>
                                                                    <DateInput ID="DIFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                            <td width="50px" align="left" valign="top" height="25px">
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadComboBox ID="rcbGender" runat="server" Width="40px" MarkFirstMatch="true"
                                                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    SelectedValue='<%# Bind("GENDER") %>' TabIndex="6">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="F" Value="F" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="M" Value="M" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top">
                                                                <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("ADDRESS") %>'
                                                                    TabIndex="7" Width="433px" Style="text-transform: uppercase;" MaxLength="40"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="65px" align="left" valign="top" height="25px">
                                                                <asp:Label ID="lblLine2" runat="server" Text="Line 2"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbLine2" runat="server" Text='<%# Bind("ADDRESS_2") %>'
                                                                    TabIndex="8" Width="432px" Style="text-transform: uppercase;" MaxLength="40"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' Width="180px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="9" Style="text-transform: uppercase;" MaxLength="15">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="2px">
                                                            </td>
                                                            <td width="30px" align="left" valign="top">
                                                                <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                            </td>
                                                            <td width="15px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' Width="30px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="10" Style="text-transform: uppercase;" MaxLength="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="60px">
                                                            </td>
                                                            <td width="20px" align="left" valign="top">
                                                                <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' Width="70px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="11" MaxLength="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="45px" align="left" valign="top">
                                                                <asp:Label ID="lblZipExt" runat="server" Text="Zip Ext"></asp:Label>
                                                            </td>
                                                            <td width="18px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZipExt" runat="server" Text='<%# Bind("ZIP_EXT") %>' Width="60px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="12" MaxLength="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="40px">
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:CheckBox ID="cbSendflag" runat="server" TabIndex="13" />
                                                            </td>
                                                            <td width="80px" valign="top" align="left">
                                                                <asp:Label ID="lblSendflag" runat="server" Text="Send 1099?"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblMPhone" runat="server" Text="Main Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMPhone" runat="server" Text='<%# Bind("PHONE_1") %>' Width="180px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="14" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="2px">
                                                            </td>
                                                            <td width="95px" align="left" valign="top">
                                                                <asp:Label ID="lblCPhone" runat="server" Text="Contact Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbCPhone" runat="server" Text='<%# Bind("PHONE_2") %>' Width="150px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="15" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="85px" align="left" valign="top">
                                                                <asp:Label ID="lblOPhone" runat="server" Text="Other Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbOPhone" runat="server" Text='<%# Bind("PHONE_3") %>' Width="175px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="16" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="38px" align="left" valign="top">
                                                                <asp:Label ID="Label1" runat="server" Text="Fax #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbFax" runat="server" Text='<%# Bind("FAX") %>' Width="188px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="17" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="100px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblDefAcc" runat="server" Text="Default Account"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                                    ToolTip="Search Account" TabIndex="18" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAccNum" runat="server" Text="" Width="148px" TabIndex="19"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    <ClientEvents OnBlur="rtbAccNum_OnClientBlur" />
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td width="90px" align="left" valign="top">
                                                                <asp:Label ID="lblAccName" runat="server" Text="Account Name"></asp:Label>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAccName" runat="server" Text="" Width="423px" ReadOnly="true"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblEmail" runat="server" Text="E-Mail"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbEmail" runat="server" Text='<%# Bind("E_M") %>' Width="435px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="21" MaxLength="50">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="58px" align="left" valign="top">
                                                                <asp:Label ID="lblWeb" runat="server" Text="Web URL"></asp:Label>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbWeb" runat="server" Text='<%# Bind("WEB") %>' Width="430px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="22" MaxLength="100">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' Width="435px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="23" MaxLength="80">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table align="center">
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="PerformInsert"
                                                                    TabIndex="24" CausesValidation="true" ValidationGroup="valParty" ToolTip="Save">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbCancel" runat="server" ToolTip="Cancel" Text="Cancel" TabIndex="25"
                                                                    CommandName="Cancel">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Party" OnClientClick="return imgFind_OnClientClick(this);" />
                                                    <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add Party"
                                                        CommandName="Add" ImageUrl="~/Picture/AddRecord.gif" OnClick="imgAddParty_OnClick "
                                                        OnClientClick="return imgAddParty_OnClientClick(this);" />
                                                </td>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblPtyID" runat="server" Text="Party ID"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbPartyID" runat="server" Text='<%# Bind("PARTY_NUM") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="1" Width="115px" Style="text-transform: uppercase;" MaxLength="10">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblMandNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPtyID" runat="server" ControlToValidate="rtbPartyID"
                                                                    Display="Dynamic" ErrorMessage="Please enter Party ID" ForeColor="Red" ValidationGroup="valParty">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td width="35px" align="left" valign="top">
                                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' Width="255px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="2" Style="text-transform: uppercase;" MaxLength="40">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblMandName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                                                    Display="Dynamic" ErrorMessage="Please enter Party Name" ForeColor="Red" ValidationGroup="valParty">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td width="65px" align="left" valign="top">
                                                                <asp:Label ID="lblFtName" runat="server" Text="First Name"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbFtName" runat="server" Text='<%# Bind("NAME_F") %>' Width="140px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="3" Style="text-transform: uppercase;" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="20" align="left" valign="top">
                                                                <asp:Label ID="lblMiName" runat="server" Text="MI" Width="20px"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMiName" runat="server" Text='<%# Bind("NAME_MI") %>' Width="25px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="4" Style="text-transform: uppercase;" MaxLength="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="30px" align="left" valign="top">
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" DateInput-DateFormat="MM/dd/yy"
                                                                    DbSelectedDate='<%# Bind("BIRTH_DATE") %>'>
                                                                    <DateInput ID="DIFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                            <td width="50px" align="left" valign="top" height="25px">
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadComboBox ID="rcbGender" runat="server" Width="40px" MarkFirstMatch="true"
                                                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    SelectedValue='<%# Bind("GENDER") %>' TabIndex="6">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="F" Value="F" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="M" Value="M" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top">
                                                                <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("ADDRESS") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="7" Width="433px" Style="text-transform: uppercase;" MaxLength="40">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="65px" align="left" valign="top" height="25px">
                                                                <asp:Label ID="lblLine2" runat="server" Text="Line 2"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbLine2" runat="server" Text='<%# Bind("ADDRESS_2") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="8" Width="432px" Style="text-transform: uppercase;" MaxLength="40">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' Width="180px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="9" Style="text-transform: uppercase;" MaxLength="15">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="2px">
                                                            </td>
                                                            <td width="30px" align="left" valign="top">
                                                                <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                            </td>
                                                            <td width="15px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' Width="30px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="10" Style="text-transform: uppercase;" MaxLength="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="60px">
                                                            </td>
                                                            <td width="20px" align="left" valign="top">
                                                                <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' Width="70px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="11" MaxLength="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="45px" align="left" valign="top">
                                                                <asp:Label ID="lblZipExt" runat="server" Text="Zip Ext"></asp:Label>
                                                            </td>
                                                            <td width="18px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZipExt" runat="server" Text='<%# Bind("ZIP_EXT") %>' Width="60px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="12" MaxLength="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="40px">
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:CheckBox ID="cbSendflag" runat="server" TabIndex="13" Checked='<%# IIF(Eval("SEND_1099_FLAG")="Y","True","False") %>' />
                                                            </td>
                                                            <td width="80px" valign="top" align="left">
                                                                <asp:Label ID="lblSendflag" runat="server" Text="Send 1099?"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblMPhone" runat="server" Text="Main Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMPhone" runat="server" Text='<%# Bind("PHONE_1") %>' Width="180px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="14" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="2px">
                                                            </td>
                                                            <td width="95px" align="left" valign="top">
                                                                <asp:Label ID="lblCPhone" runat="server" Text="Contact Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbCPhone" runat="server" Text='<%# Bind("PHONE_2") %>' Width="150px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="15" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="85px" align="left" valign="top">
                                                                <asp:Label ID="lblOPhone" runat="server" Text="Other Phone #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbOPhone" runat="server" Text='<%# Bind("PHONE_3") %>' Width="175px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="16" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="38px" align="left" valign="top">
                                                                <asp:Label ID="Label1" runat="server" Text="Fax #"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="RadTextBox1" runat="server" Text='<%# Bind("FAX") %>' Width="188px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="17" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="100px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblDefAcc" runat="server" Text="Default Account"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                                    ToolTip="Search Account" TabIndex="18" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAccNum" runat="server" Text='<%# Eval("ACCOUNT.ACC_NUM") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="19" Width="148px">
                                                                    <ClientEvents OnBlur="rtbAccNum_OnClientBlur" />
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td width="90px" align="left" valign="top">
                                                                <asp:Label ID="lblAccName" runat="server" Text="Account Name"></asp:Label>
                                                            </td>
                                                            <td width="3px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbAccName" runat="server" Text='<%# Eval("ACCOUNT.NAME") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ReadOnly="true" Width="423px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblEmail" runat="server" Text="E-Mail"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbEmail" runat="server" Text='<%# Bind("E_M") %>' Width="435px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="21" MaxLength="50">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td width="58px" align="left" valign="top">
                                                                <asp:Label ID="lblWeb" runat="server" Text="Web URL"></asp:Label>
                                                            </td>
                                                            <td width="5px">
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbWeb" runat="server" Text='<%# Bind("WEB") %>' Width="430px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="22" MaxLength="100">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td width="90px" align="left" valign="top" height="28px">
                                                                <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' Width="435px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="23" MaxLength="80">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table align="center">
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" TabIndex="24" CausesValidation="true"
                                                                    ValidationGroup="valParty" ToolTip="Update" CommandName="Update" OnClientClicking="rbUpdate_OnClientClicking">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                    TabIndex="25" ToolTip="Cancel" OnClientClicking="rbCancel_OnClientClicking">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                                    TabIndex="26" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </fieldset>
                <table width="86%">
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblUsage" runat="server" Text="Usage"></asp:Label>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPtyUsg" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsPartyUsage"
                                                GridLines="None" Width="100%">
                                                <ValidationSettings ValidationGroup="valPtyUsg" />
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <ClientEvents OnGridCreated="rgPtyUsg_OnGridCreated" OnCommand="rgPtyUsg_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                                                    EditMode="InPlace" DataKeyNames="PTY_USG_ID" DataSourceID="edsPartyUsage">
                                                    <CommandItemSettings AddNewRecordText="Add Party Type" RefreshText="" />
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PtyUsgEdit">
                                                            <HeaderStyle Width="60px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="PTY_TYP_CODE" FilterControlAltText="Filter PTY_TYP_CODE column"
                                                            HeaderText="Party Type" SortExpression="PARTY_TYPES.PTY_TYP_CODE" UniqueName="PARTY_TYPES.PTY_TYP_CODE"
                                                            FilterControlWidth="100px">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPtyTypCode" runat="server" SelectedValue='<%# Bind("PTY_TYP_ID") %>'
                                                                    TabIndex="1" OnClientSelectedIndexChanged="rcbPtyCode_OnClientSelectedIndexChanged"
                                                                    DropDownWidth="550px" DataSourceID="edsPartyTypes" DataTextField="PTY_TYP_CODE"
                                                                    MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DataValueField="PTY_TYP_ID" EmptyMessage="Select"
                                                                    Width="150px" HighlightTemplatedItems="true">
                                                                    <HeaderTemplate>
                                                                        <table width="550px">
                                                                            <tr>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblPtyTypCde" runat="server" Text="Party Type"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblPtyTypDesc" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;">
                                                                                    <asp:Label ID="lblItPtyTypCde" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_TYP_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <asp:Label ID="lblItPtyTypDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblMandPtyCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPtyCode" runat="server" ControlToValidate="rcbPtyTypCode"
                                                                    Display="Dynamic" ErrorMessage="Please select Party Type" ForeColor="Red" ValidationGroup="valPtyUsg">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPtyTypCode" runat="server" Text='<%# Eval("PARTY_TYPES.PTY_TYP_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="PARTY_TYPES.DESCRIPTION" UniqueName="PARTY_TYPES.DESCRIPTION">
                                                            <InsertItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("PARTY_TYPES.DESCRIPTION") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPtyDesc" runat="server" Text='<%# Eval("PARTY_TYPES.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PTY_USG_MODIFIER" FilterControlAltText="Filter PTY_USG_MODIFIER column"
                                                            HeaderText="Additional Information" SortExpression="PTY_USG_MODIFIER" UniqueName="PTY_USG_MODIFIER">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPtyUsgMod" runat="server" Text='<%# Bind("PTY_USG_MODIFIER") %>' MaxLength="30"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Width="250px" TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPtyUsgMod" runat="server" Text='<%# Eval("PTY_USG_MODIFIER") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="PtyUsgDeletecolumn" ConfirmTextFields="PARTY_TYPES.PTY_TYP_CODE"
                                                            ConfirmTextFormatString="Are you sure you want to delete the Party Type - {0}?">
                                                            <HeaderStyle Width="60px" />
                                                            <ItemStyle HorizontalAlign="Center" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                    <EditFormSettings>
                                                        <EditColumn UniqueName="PtyUsgEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                                                        </EditColumn>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                </table>
                <asp:EntityDataSource ID="edsParty" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" OnInserting="edsParty_CUDFunction"
                    OnUpdating="edsParty_CUDFunction" Include="ACCOUNT" OrderBy="it.NAME, it.NAME_F, it.NAME_MI"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="PARTIES" Where="it.pty_id=@P_PTY_ID ">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                        <asp:Parameter Name="SEND_1099_FLAG" DbType="String" DefaultValue="Y" />
                        <asp:ControlParameter ControlID="hfAccID" Name="ACC_ID" DbType="Int32" PropertyName="Value" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                        <asp:Parameter Name="SEND_1099_FLAG" DbType="String" DefaultValue="Y" />
                        <asp:ControlParameter ControlID="hfAccID" Name="ACC_ID" DbType="Int32" PropertyName="Value" />
                    </UpdateParameters>
                    <WhereParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="P_PTY_ID" DbType="Int32" PropertyName="Value" />
                    </WhereParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsPartyUsage" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="PARTY_USAGES" Include="PARTY,PARTY_TYPES" Where="it.pty_id=@PTY_ID"
                    OrderBy="it.PARTY_TYPES.PTY_TYP_CODE,it.PTY_USG_MODIFIER">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                    </UpdateParameters>
                    <WhereParameters>
                        <asp:ControlParameter ControlID="hfSelPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                    </WhereParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsPartyTypes" runat="server" DefaultContainerName="Maintenance2"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="PARTY_TYPES">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
