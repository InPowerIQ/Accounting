<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FiscalYearProfitandLossReport.aspx.vb"
    Inherits="General_Ledger_FiscalYearProfitandLossReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmFisProfitandLoss" runat="server">
    <telerik:RadScriptManager ID="rsmFisProfitandLoss" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFisProfitandLoss" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock runat="server" ID="rsbFisProfitandLoss">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rcbFisYear.ClientID %>").get_inputDomElement().focus();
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

            function RestrictEnterKeyAspCntrl(sender, args) {
                if ((args.keyCode == 10) || (args.keyCode == 13)) {
                    return false;
                }
            }

            function rcbFisYear_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbFisYear_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rbSubmit_OnClientClicking(sender, args) {
                if (Page_ClientValidate("vgFisPandL") == false) {
                    args.set_cancel(true);
                    return false;
                }
                else if ($find("<%= rcbFisYear.ClientID %>").get_value() == "") {
                     alert("Please select Fiscal Year");
                }
                else {
                    $find('<%= ralpFisProfitandLoss.ClientID %>').show('<%= tblFisProfitandLoss.ClientID%>');
                    wsAccounting.GetReportCount("P_AND_L", ReportCountSuccess, ReportCountfailure);
                }
            }

            function ReportCountSuccess(retval) {
                $find('<%= ralpFisProfitandLoss.ClientID %>').hide('<%= tblFisProfitandLoss.ClientID%>');
                var reportFormat = "XLSX";
                if (retval.split("|")[0] == "SUCCESS") {
                    if (retval.split("|")[1] == "0") {
                        alert(" The " + " P_AND_L " + " report has not been setup. Contact the Help Desk");
                    }
                    else if (retval.split("|")[1] > "1") {
                        alert(" More than one " + " P_AND_L " + "report has not been setup. Contact the Help Desk");
                    }
                    else {
                        if (document.getElementById("<%= rbPdf.ClientID%>").checked == true) {
                            reportFormat = "PDF";
                        }
                        $find('<%= ralpFisProfitandLoss.ClientID %>').show('<%= tblFisProfitandLoss.ClientID%>');
                        var rdfparam = "+p_p_year=" + $find("<%= rcbFisYear.ClientID %>").get_value() + "+p_p_report_name=" + "P_AND_L";
                        var trdxparam = "+P_YEAR=" + $find("<%= rcbFisYear.ClientID %>").get_value() + "+P_REPORT_NAME=" + "P_AND_L" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFiscalYearProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        if (reportFormat == "PDF") {
                                            wsAccounting.GetReportFileName("gl_fy_p_and_l", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                        }
                                        else {
                                            PageMethods.RunFiscalYearProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                        }
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                if (reportFormat == "PDF") {
                                    wsAccounting.GetReportFileName("gl_fy_p_and_l", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    // To call new trdx report via webservice call
                                    PageMethods.RunFiscalYearProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                }
                            }
                            else {
                                PageMethods.RunFiscalYearProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                return false;
            }

            function ReportCountfailure(result) {
                $find('<%= ralpFisProfitandLoss.ClientID %>').hide('<%= tblFisProfitandLoss.ClientID%>');
                alert(result.get_message());
                return false;
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpFisProfitandLoss.ClientID %>').hide('<%= tblFisProfitandLoss.ClientID%>');
                return false;
            }

            function RunReportFailure(retval) {
                $find('<%= ralpFisProfitandLoss.ClientID %>').hide('<%= tblFisProfitandLoss.ClientID%>');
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
    <table id="tblFisProfitandLoss" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
        border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
        <tr>
            <td valign="top">
                <asp:Label ID="lblFiscalYear" runat="server" Text="Fiscal Year"></asp:Label>
            </td>
            <td valign="top" width="150px">
                <telerik:RadComboBox ID="rcbFisYear" runat="server" HighlightTemplatedItems="true"
                    TabIndex="1" DataValueField="year" DataTextField="year" OnClientKeyPressing="rcbFisYear_OnClientKeyPressing"
                    EmptyMessage="Select" Width="100px" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                    EnableLoadOnDemand="true" Filter="StartsWith" OnClientItemsRequested="rcbFisYear_OnClientItemsRequested">
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td align="left" style="width: 100px;">
                                    <asp:Label ID="lblyear" runat="server" Text="Fiscal Year"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </HeaderTemplate>
                    <ClientItemTemplate>
                        <table>
                            <tr>
                                <td style="width: 100px;">
                                        #= Text #
                                 </td>
                            </tr>
                        </table>
                    </ClientItemTemplate>
                    <WebServiceSettings Path="FiscalYearProfitandLossReport.aspx" Method="GetYear">
                    </WebServiceSettings>
                </telerik:RadComboBox>
                <asp:Label ID="lblMandFisYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                <br />
                <asp:RequiredFieldValidator ID="rfvFisYear" runat="server" ControlToValidate="rcbFisYear"
                    Font-Size="10pt" Display="Dynamic" ErrorMessage="Please select Fiscal Year" ForeColor="Red"
                    ValidationGroup="vgFisPandL">
                </asp:RequiredFieldValidator>
            </td>        
        </tr>
        <tr>
            <td valign="top" align="right">
                        <asp:RadioButton ID="rbPdf" runat="server" Text="Pdf" Checked="true" TabIndex="2" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
                    <td valign="top" style="padding-left: 20px">
                        <asp:RadioButton ID="rbXlsx" runat="server" Text="Excel" TabIndex="3" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
           <td valign="top" colspan="4" align="center">
                <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgFisPandL"
                    TabIndex="4" OnClientClicking="rbSubmit_OnClientClicking" ToolTip="Submit" AutoPostBack="false">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <asp:HiddenField ID="hfparam" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />

    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </form>
</body>
</html>
