<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TransactionReport.aspx.vb"
    Inherits="Payables_TransactionReport" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmTransReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmTransReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpTransReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock runat="server" ID="rsbTransReport">
                <script type="text/javascript" language="javascript">

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rdpFromDate.ClientID %>").get_dateInput().focus();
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

                function imgFind_OnClientClick(sender) {
                    ucPartySearch("Vendor", "V");
                    return false;
                }

                function ucPartySearchReturn(ptyID, AccID, AccNum, AccName, fullname) {
                    document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                    $find("<%=rtbVendor.ClientID %>").set_value(fullname);

                }

                function rbSubmit_OnClientClicking(sender, args) {
                    if (Page_ClientValidate("vgTransReport") == false) {
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rbSubmit_OnClientClicked(sender, args) {
                    $find("<%=ralpTransReport.ClientID %>").show("<%=tblTransReport.ClientID %>");
                    var fromdate = $find("<%=rdpFromDate.ClientID %>").get_selectedDate();
                    var todate = $find("<%=rdpToDate.ClientID %>").get_selectedDate();
                    if (fromdate != null) {
                        fromdate = fromdate.format("MM/dd/yyyy");
                    }
                    else {
                        fromdate = "";
                    }
                    if (todate != null) {
                        todate = todate.format("MM/dd/yyyy");
                    }
                    else {
                        todate = "";
                    }
                    var trdxfromdate = "";
                    var trdxtodate = "";
                    if ($find("<%=rdpFromDate.ClientID %>").get_selectedDate() != null) {
                        trdxfromdate = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if ($find("<%=rdpToDate.ClientID %>").get_selectedDate() != null) {
                        trdxtodate = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    var rdfparam = "+p_P_pty_id=" + document.getElementById("<%=hfSelPtyID.ClientID %>").value + "+p_P_from_date=" + fromdate + "+p_P_to_date=" + todate;
                    var trdxparam = "+P_PTY_ID=" + document.getElementById("<%=hfSelPtyID.ClientID %>").value + "+P_FROM_DATE=" + trdxfromdate + "+P_TO_DATE=" + trdxtodate + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value; 
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunTransactionReport(trdxparam, TransReportSuccess, TransReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsAccounting.GetReportFileName("ap_transaction_rpt", "PDF", rdfparam, TransReportSuccess, TransReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsAccounting.GetReportFileName("ap_transaction_rpt", "PDF", rdfparam, TransReportSuccess, TransReportFailure);
                        }
                        else {
                            PageMethods.RunTransactionReport(trdxparam, TransReportSuccess, TransReportFailure);
                        }
                    }
                }

                function TransReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%=ralpTransReport.ClientID %>").hide("<%=tblTransReport.ClientID %>");
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%=ralpTransReport.ClientID %>").hide("<%=tblTransReport.ClientID %>");
                }

                function TransReportFailure(retval) {
                    $find("<%=ralpTransReport.ClientID %>").hide("<%=tblTransReport.ClientID %>");
                    alert(retval.get_message());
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
            <UC:ucPartySearch ID="ucPartySearch" runat="server" />
            <table id="tblTransReport" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid; border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
                <tr>
                    <td width="80px">
                        <asp:Label ID="lblVendor" runat="server" Text="Vendor"></asp:Label>
                    </td>
                    <td colspan="3">
                        <asp:ImageButton ID="ïmgFind" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                            TabIndex="11" runat="server" OnClientClick="return imgFind_OnClientClick(this);"
                            ToolTip="Search Vendor" />
                        <telerik:RadTextBox ID="rtbVendor" runat="server" Width="300px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                            TabIndex="12">
                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top" style="width: 70px;">
                        <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                    </td>
                    <td valign="top" style="width: 146px;">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" AutoPostBack="false"
                            MinDate="01/01/1900" MaxDate="01/01/3000">
                            <DateInput ID="diFromDate" runat="server" DateFormat="MM/dd/yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td valign="top" style="width: 70px;">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                    </td>
                    <td valign="top" style="width: 145px;">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" AutoPostBack="false"
                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy">
                            <DateInput ID="diToDate" runat="server" DateFormat="MM/dd/yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <br />
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgTransReport"
                            Type="Date" ControlToCompare="rdpFromDate" ForeColor="Red" ErrorMessage="To Date should be greater than From Date"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgTransReport"
                            OnClientClicking="rbSubmit_OnClientClicking" OnClientClicked="rbSubmit_OnClientClicked"
                            AutoPostBack="false" ToolTip="Submit" TabIndex="3">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSelPtyID" runat="server" />
                        <asp:HiddenField ID="hfparam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <asp:HiddenField ID="hfLogoPath" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
