<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ProfitandLossReport.aspx.vb"
    Inherits="General_Ledger_ProfitandLossReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>    
</head>
<body>
    <form id="frmProfitLoss" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmProfitLoss" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpprofitloss" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock runat="server" ID="rsbProfitLoss">
                <script type="text/javascript" language="javascript">

                    function pageLoad(sender, args) {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%=rdpFrmDate.ClientID %>").get_dateInput().focus();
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


                    function rbSubmit_OnClientClicking(sender, args) {
                        if (Page_ClientValidate("vgPandL") == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rbSubmit_OnClientClicked(sender, args) {
                        $find("<%= ralpprofitloss.ClientID%>").show("<%= tblProfitandLoss.ClientID%>");
                        wsAccounting.GetReportCount("P_AND_L", ReportCountSuccess, ReportCountfailure);
                    }

                    function ReportCountSuccess(retval) {                        
                        $find("<%=ralpprofitloss.ClientID %>").hide("<%=tblProfitandLoss.ClientID %>");
                        var fromdate = $find("<%=rdpFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var todate = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var rdfParam, trdxparam, reportFormat;

                        if (retval.split("|")[0] == "SUCCESS") {
                            if (retval.split("|")[1] == 0) {
                                alert(" The " + " P_AND_L " + " report has not been setup.  Contact the Help Desk");
                                return false;
                            }
                            else if (retval.split("|")[1] > 1) {
                                alert(" More than one " + " P_AND_L " + " report has been setup.  Contact the Help Desk");
                                return false;
                            }
                            else {
                                rdfParam = "+p_p_from_date=" + fromdate + "+p_p_to_date=" + todate + "+P_p_report_name=P_AND_L";
                                trdxparam = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate + "+P_REPORT_NAME=P_AND_L" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;

                                if (document.getElementById("<%=cbDisAccDet.ClientID %>").checked == true) {
                                    trdxparam = trdxparam + "+P_ACC_DET_FLAG=" + "Y";
                                    rdfParam = rdfParam + "+P_p_acc_det_flag=" + "Y";
                                }
                                else {
                                    trdxparam = trdxparam + "+P_ACC_DET_FLAG=" + "N";
                                    rdfParam = rdfParam + "+P_p_acc_det_flag=" + "N";
                                }

                                if (document.getElementById("<%= rbPdf.ClientID%>").checked == true) {
                                    reportFormat = "PDF";
                                }
                                else {
                                    reportFormat = "XLSX";
                                }
                                $find("<%= ralpprofitloss.ClientID%>").show("<%= tblProfitandLoss.ClientID%>");
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                // To call new trdx report via webservice call
                                                PageMethods.RunProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                                if (reportFormat == "PDF") {
                                                    wsAccounting.GetReportFileName("gl_p_and_l", reportFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                                }
                                                else {
                                                    PageMethods.RunProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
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
                                            wsAccounting.GetReportFileName("gl_p_and_l", reportFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                        }
                                        else {
                                            PageMethods.RunProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                    else {
                                        // To call new trdx report via webservice call
                                        PageMethods.RunProfitandLossReport(trdxparam, reportFormat, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                        return false;
                    }


                    function ReportCountfailure(result) {
                        $find("<%=ralpprofitloss.ClientID %>").hide("<%=tblProfitandLoss.ClientID %>");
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
                        $find("<%=ralpprofitloss.ClientID %>").hide("<%=tblProfitandLoss.ClientID %>");
                        return false;
                    }

                    function RunReportFailure(retval) {
                        $find("<%=ralpprofitloss.ClientID %>").hide("<%=tblProfitandLoss.ClientID %>");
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
            <table id="tblProfitandLoss" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid; border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblFrmDate" runat="server" Text="From Date"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpFrmDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onKeydown="PreventBackSpaceTemp(this, event);" TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFrmDate"
                            Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red" ValidationGroup="vgPandL">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onKeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            Display="Dynamic" ErrorMessage="Please select To Date" ForeColor="Red" ValidationGroup="vgPandL">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            Operator="GreaterThanEqual" ForeColor="Red" Display="Dynamic" ValidationGroup="vgPandL"
                            Type="Date" ControlToCompare="rdpFrmDate" ErrorMessage="To date Should be<br />greater than From Date"></asp:CompareValidator>
                    </td>
                    <td valign="top">
                        <asp:CheckBox ID="cbDisAccDet" runat="server" Text="Display Account Detail?" TabIndex="3"
                            Checked="false" />
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:RadioButton ID="rbPdf" runat="server" Text="Pdf" Checked="true" TabIndex="4" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
                    <td valign="top">
                        <asp:RadioButton ID="rbXlsx" runat="server" Text="Excel" TabIndex="5" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
                    <td valign="top" align="center" colspan="5" style="padding-right: 260px">
                        <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgPandL"
                            OnClientClicking="rbSubmit_OnClientClicking" TabIndex="6" ToolTip="Submit" OnClientClicked="rbSubmit_OnClientClicked"
                            AutoPostBack="false">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfparam" runat="server" />
                        <asp:HiddenField ID="hfLogoPath" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
