<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccountsReceivableAging.aspx.vb"
    Inherits="Receivables_AccountsReceivableAging" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        .clsBorderTd
        {
            border: #cbdff2 1px solid;
        }
    </style>
</head>
<body>
    <form id="frmAccountsReceivableAging" runat="server">
    <telerik:RadScriptManager ID="rsmAccountsReceivableAging" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAccountsReceivableAging" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbAccountsReceivableAging" runat="server">
        <script type="text/javascript" language="javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rtbClient.ClientID %>").focus();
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
                if (document.getElementById("<%= cbListCliBal.ClientID %>").checked) {
                    document.getElementById("<%= ucPartySearch.ClientID%>_hfPageName").value = "AccountsReceivableReport";
                }
                ucPartySearch("Client", "C,G");
                return false;
            }

            function ucPartySearchReturn(ptyID, AccID, AccNum, AccName, fullname) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                $find("<%= rtbClient.ClientID %>").set_value(fullname);
            }

            function rbSumRep_OnClientClicking(sender, args) {
                if (Page_ClientValidate("vgAging") == false) {
                    Page_BlockSubmit = false;
                    args.set_cancel(true);
                    return false;
                }
                else {
                    $find('<%= ralpAccountsReceivableAging.ClientID %>').show('<%= tblAccountsReceivableAging.ClientID%>');
                    var rdfparam = "+P_P_as_of_date=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM/dd/yy") + "+P_P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value;
                    var trdxparam = "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value + "+P_FOR_EXCEL=N" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunAccountsReceivableAgingReport(trdxparam, "ARAgingNew", "PDF", RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsAccounting.GetReportFileName("ar_aging_new", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsAccounting.GetReportFileName("ar_aging_new", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunAccountsReceivableAgingReport(trdxparam, "ARAgingNew", "PDF", RunReportSuccess, RunReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                    args.set_cancel(true);
                }
            }

            function rbSumRepxls_OnClientClicking(sender, args) {
                if (Page_ClientValidate("vgAging") == false) {
                    Page_BlockSubmit = false;
                    args.set_cancel(true);
                    return false;
                }
                else {
                    $find('<%= ralpAccountsReceivableAging.ClientID %>').show('<%= tblAccountsReceivableAging.ClientID%>');
                    var rdfparamXls = "+P_P_as_of_date=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM/dd/yy") + "+P_P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value;
                    var trdxparamXls = "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value + "+P_FOR_EXCEL=Y" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunAccountsReceivableAgingReport(trdxparamXls, "ARAgingNew", "xlsx", RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsAccounting.GetReportFileName("ar_aging_new", "DELIMITEDDATA", rdfparamXls, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsAccounting.GetReportFileName("ar_aging_new", "DELIMITEDDATA", rdfparamXls, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunAccountsReceivableAgingReport(trdxparamXls, "ARAgingNew", "xlsx", RunReportSuccess, RunReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                    args.set_cancel(true);
                }
            }
                    

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpAccountsReceivableAging.ClientID %>').hide('<%= tblAccountsReceivableAging.ClientID%>');
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find('<%= ralpAccountsReceivableAging.ClientID %>').hide('<%= tblAccountsReceivableAging.ClientID%>');
                return false;
            }

            function RunReportFailure(retval) {
                $find('<%= ralpAccountsReceivableAging.ClientID %>').hide('<%= tblAccountsReceivableAging.ClientID%>');
                alert(retval.get_message());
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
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
    <asp:HiddenField ID="hfSelPtyID" runat="server" Value="" />
    <asp:HiddenField ID="hfparam" runat="server" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    <UC:ucPartySearch ID="ucPartySearch" runat="server" />
    <fieldset style="margin: 5px; padding: 5px; width: 800px;" class="clsBorderTd">
        <table id="tblAccountsReceivableAging" runat="server" width="800px">
            <tr>
                <td valign="top">
                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                        TabIndex="11" ToolTip="Search Party" OnClientClick="return imgFind_OnClientClick(this);" />
                </td>
                <td>
                    <table>
                        <tr>
                            <td valign="top" height="30px" width="40px">
                                <asp:Label ID="lblClient" runat="server" Text="Client" Width="30px"></asp:Label>
                            </td>
                            <td valign="top" width="260px">
                                <telerik:RadTextBox ID="rtbClient" runat="server" ReadOnly="true" Text="" Width="250px"
                                    Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="12">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" width="70px">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="As Of Date"></asp:Label>
                            </td>
                            <td valign="top" width="135px">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px" DateInput-DateFormat="MM/dd/yy">
                                    <DateInput ID="DIAsofDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="13">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandAsofDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvClient" runat="server" ControlToValidate="rdpAsOfDate"
                                    Font-Size="10pt" Display="Dynamic" ErrorMessage="Please select As Of Date" ForeColor="Red"
                                    ValidationGroup="vgAging">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="20px">
                                <asp:CheckBox ID="cbListCliBal" runat="server" TabIndex="14" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblListCliBal" runat="server" Text="List Clients with balances?">
                                </asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="300px" colspan="2" align="right">
                                <telerik:RadButton ID="rbSumRep" runat="server" Text="Summary Report" OnClientClicking="rbSumRep_OnClientClicking"
                                    TabIndex="15" AutoPostBack="false" ToolTip="Summary Report" Width="125px">
                                </telerik:RadButton>
                            </td>
                            <td valign="top" width="135px" align="right">
                                <telerik:RadButton ID="rbSumRepxls" runat="server" Text="Summary Report (xls)" OnClientClicking="rbSumRepxls_OnClientClicking"
                                    TabIndex="16" AutoPostBack="false" ToolTip="Summary Report (xls)" Width="125px">
                                </telerik:RadButton>
                            </td>                         
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center">
                     <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <asp:HiddenField ID="hfLogoPath" runat="server" />
                </td>
            </tr>
        </table>       
    </fieldset>
    </form>
</body>
</html>
