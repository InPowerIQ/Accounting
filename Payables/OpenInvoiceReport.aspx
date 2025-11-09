<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OpenInvoiceReport.aspx.vb"
    Inherits="Payables_OpenInvoiceReport" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmOpenInvReport" runat="server">
    <telerik:RadScriptManager ID="rsmOpenInvReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpOpenInvReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock runat="server" ID="rsbOpenInvReport">
        <script type="text/javascript" language="javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rtbVendor.ClientID %>").focus();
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

            function imgFind_OnClientClick(sender) {
                document.getElementById("<%= ucPartySearch.ClientID%>_hfPageName").value = "OpenInvoiceReport";
                ucPartySearch("Vendor", "V");
                return false;
            }

            function ucPartySearchReturn(ptyID, AccID, AccNum, AccName, fullname) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                $find("<%= rtbVendor.ClientID %>").set_value(fullname);
            }

            function rbSubmit_OnClientClicked(sender, args) {
                $find('<%= ralpOpenInvReport.ClientID %>').show('<%= tblOpenInvReport.ClientID%>');
                var rdfparam = "+p_p_pty_id=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value; //RDF
                var trdxparam = "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID %>").value + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;  //TRDX
                //PageMethods.RunOpenInvoiceReport(param, RunReportSuccess, RunReportFailure);
                // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunOpenInvoiceReport(trdxparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsAccounting.GetReportFileName("ap_open_inv_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsAccounting.GetReportFileName("ap_open_inv_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunOpenInvoiceReport(trdxparam, RunReportSuccess, RunReportFailure);
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpOpenInvReport.ClientID %>').hide('<%= tblOpenInvReport.ClientID%>');
                return false;
            }

            function RunReportFailure(retval) {
                $find('<%= ralpOpenInvReport.ClientID %>').hide('<%= tblOpenInvReport.ClientID%>');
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
    <table id="tblOpenInvReport" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
        border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
        <tr>
            <td>
                <asp:Label ID="lblVendor" runat="server" Text="Vendor Name"></asp:Label>
            </td>
            <td>
                &nbsp;&nbsp;<asp:ImageButton ID="imgFind" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                    runat="server" OnClientClick="return imgFind_OnClientClick(this);" ToolTip="Search Vendor" />
            </td>
            <td>
                <telerik:RadTextBox ID="rtbVendor" runat="server" Width="300px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                    TabIndex="1">
                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                </telerik:RadTextBox>
            </td>
            <td>
                <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" TabIndex="2" AutoPostBack="false"
                    OnClientClicked="rbSubmit_OnClientClicked" ToolTip="Submit">
                </telerik:RadButton>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfSelPtyID" runat="server" />
                <asp:HiddenField ID="hfParam" runat="server" />
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                <asp:HiddenField ID="hfLogoPath" runat="server" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
