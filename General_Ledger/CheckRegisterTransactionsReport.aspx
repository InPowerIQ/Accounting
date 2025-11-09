<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckRegisterTransactionsReport.aspx.vb"
    Inherits="General_Ledger_CheckRegisterTransactionsReport" %>

<%@ Register Src="~/Tools/ucBankAccounts.ascx" TagName="ucBankAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmChkRegTransRep" runat="server">
    <telerik:RadScriptManager ID="rsmChkRegTransRep" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChkRegTransRep" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock runat="server" ID="rsbChkRegTransRep">
        <script type="text/javascript" language="javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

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

            function rcbType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function ucBankAccReturn(BnkAccID) {
                document.getElementById("<%= hfBnkAccntID.ClientID %>").value = BnkAccID;
            }

            function rbSubmit_OnClientClicked(sender, args) {
                $find('<%= ralpChkRegTransRep.ClientID %>').show('<%= tblChkRegTransRep.ClientID%>');
                var FromDate = "";
                var ToDate = "";
                if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) {
                    FromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                    ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                var rdfparam = "+p_P_bnk_acc_id=" + document.getElementById("<%= hfBnkAccntID.ClientID %>").value + "+p_P_from_date=" + FromDate + "+p_P_to_date=" + ToDate + "+p_P_ckr_type=" + $find("<%= rcbType.ClientID %>").get_value();
                var trdxparam = "+P_BNK_ACC_ID=" + document.getElementById("<%= hfBnkAccntID.ClientID %>").value + "+P_FROM_DATE=" + FromDate + "+P_TO_DATE=" + ToDate + "+P_CKR_TYPE=" + $find("<%= rcbType.ClientID %>").get_value() + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCheckRegisterTransactionReport(trdxparam, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call  
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsAccounting.GetReportFileName( "chk_transaction_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                break;

                            }
                        }
                    }

                }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsBackStage.GetReportFileName( "chk_transaction_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunCheckRegisterTransactionReport(trdxparam, RunReportSuccess, RunReportFailure);
                        // To call new trdx report via webservice call
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find('<%= ralpChkRegTransRep.ClientID %>').hide('<%= tblChkRegTransRep.ClientID%>');
                return false;
            }

            function RunReportFailure(retval) {
                $find('<%= ralpChkRegTransRep.ClientID %>').hide('<%= tblChkRegTransRep.ClientID%>');
                alert(retval.get_message());
            }

            function rbSubmit_OnClientClicking(sender, args) {
                if (Page_ClientValidate("vgChkRegTransRep") == false) {
                    Page_BlockSubmit = false;
                    args.set_cancel(true);
                    return false;
                }
            }
             function getRadWindow() {
            var oWindow = null;
            if (window.radWindow)
                oWindow = window.radWindow;
            else if (window.frameElement.radWindow)
                oWindow = window.frameElement.radWindow;
            return oWindow;
        }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblChkRegTransRep" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <UC:ucBankAccounts ID="ucBankAccounts" runat="server" />
                            <asp:HiddenField ID="hfBnkAccntID" runat="server" Value="0" />
                            <asp:HiddenField ID="hfParam" runat="server" />
                             <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                             <asp:HiddenField ID="hfLogoPath" runat="server" />

                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 7px">
                <table cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid; border-top: #cbdff2 2px solid;
                    border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                        </td>
                        <td width="10px">
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ID="DIFromDate" TabIndex="1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ToolTip="Open the calendar popup">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                        </td>
                        <td width="10px">
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ID="DIToDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ToolTip="Open the calendar popup">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                Operator="GreaterThanEqual" ForeColor="Red" Display="Dynamic" Type="Date" ControlToCompare="rdpFromDate"
                                ErrorMessage="<br/> To Date should be <br/> greater than From Date" ValidationGroup="vgChkRegTransRep"
                                DisplayMode="BulletList">
                            </asp:CompareValidator>
                        </td>
                        <td width="10px" valign="top">
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblTyp" runat="server" Text="Type"></asp:Label>
                        </td>
                        <td width="10px" valign="top">
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbType" runat="server" Width="60px" TabIndex="3" MarkFirstMatch="true"
                                ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="rcbType_OnClientKeyPressing">
                                <Items>
                                    <telerik:RadComboBoxItem Text="M" Value="M" />
                                    <telerik:RadComboBoxItem Text="C" Value="C" />
                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                    <telerik:RadComboBoxItem Text="D" Value="D" />
                                    <telerik:RadComboBoxItem Text="" Value="" Selected="true" />
                                </Items>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                    <tr>
                        <td align="center" colspan="14" valign="top">
                            <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" TabIndex="4" AutoPostBack="false"
                                OnClientClicked="rbSubmit_OnClientClicked" ValidationGroup="vgChkRegTransRep"
                                OnClientClicking="rbSubmit_OnClientClicking" ToolTip="Submit">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
