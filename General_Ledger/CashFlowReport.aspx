<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CashFlowReport.aspx.vb"
    Inherits="General_Ledger_CashFlowReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmCashFlow" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCashFlow" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCashflow" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock runat="server" ID="rsbCashFlow">
                <script type="text/javascript" language="javascript">

                    //Redirect to WelcomeScreen
                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                    }

                    function pageLoad(sender, args) {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= rdpFrmDate.ClientID %>").get_dateInput().focus();
                    }

                    //To Restrict EnterKey
                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rbSubmit_OnClientClicking(sender, args) {
                        if (Page_ClientValidate("vgCashFlow") == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    //To GetReportCount in gl_reports
                    function rbSubmit_OnClientClicked(sender, args) {
                        $find("<%=ralpcashflow.ClientID %>").show("<%=tblCashFlow.ClientID %>");
                        wsAccounting.GetReportCount("CASH_FLOW", ReportCountSuccess, ReportCountfailure);
                    }

                    // changed the dateformat MM/dd/yy to MM-dd-yyyy On 02-Jan-2020 by Muthukaalai G
                    function ReportCountSuccess(retval) {
                        $find("<%=ralpCashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                        var fromdate = $find("<%=rdpFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var todate = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var trdxfromdate = $find("<%=rdpFrmDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var trdxtodate = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var rdfparam, trdxparam, reportFormat;

                        if (retval.split("|")[0] == "SUCCESS") {
                            if (retval.split("|")[1] == 0) {
                                alert(" The " + " CASH_FLOW " + " report has not been setup.  Contact the Help Desk");
                                return false;
                            }
                            else if (retval.split("|")[1] > 1) {
                                alert(" More than one " + " CASH_FLOW " + "report has not been setup.  Contact the Help Desk");
                                return false;
                            }
                            rdfparam = "+p_p_from_date=" + fromdate;
                            rdfparam = rdfparam + "+p_p_to_date=" + todate;

                            trdxparam = "+P_FROM_DATE=" + trdxfromdate;
                            trdxparam = trdxparam + "+P_TO_DATE=" + trdxtodate;
                            if (document.getElementById("<%=cbDisAccDet.ClientID %>").checked == true) {
                                rdfparam = rdfparam + "+P_p_acc_det_flag=Y";
                                trdxparam = trdxparam + "+P_ACC_DET_FLAG=Y";
                            }
                            else {
                                rdfparam = rdfparam + "+P_p_acc_det_flag=N";
                                trdxparam = trdxparam + "+P_ACC_DET_FLAG=N";
                            }
                            // Made changes for export to Excel option On 02-Jan-2020 by Muthukaalai G
                            if (document.getElementById("<%= rbPdf.ClientID %>").checked == true) {
                                reportFormat = "PDF";
                            } else {
                                reportFormat = "XLSX";
                            }
                            rdfparam = rdfparam + "+P_p_report_name=CASH_FLOW";
                            trdxparam = trdxparam + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;

                            $find("<%=ralpcashflow.ClientID %>").show("<%=tblCashFlow.ClientID %>");
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunGlCashFlowReport(trdxparam, "GLCashFlow", reportFormat, CashFlowReportSuccess, CashFlowReportFailure);
                                            // To call new trdx report via webservice call
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            // To Call  rdf report    
                                            if (reportFormat == "PDF") {
                                                wsAccounting.GetReportFileName("gl_cash_flow", reportFormat, rdfparam, CashFlowReportSuccess, CashFlowReportFailure);
                                            } else {
                                                PageMethods.RunGlCashFlowReport(trdxparam, "GLCashFlow", reportFormat, CashFlowReportSuccess, CashFlowReportFailure);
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
                                        wsAccounting.GetReportFileName("gl_cash_flow", reportFormat, rdfparam, CashFlowReportSuccess, CashFlowReportFailure);
                                    } else {
                                        PageMethods.RunGlCashFlowReport(trdxparam, "GLCashFlow", reportFormat, CashFlowReportSuccess, CashFlowReportFailure);
                                    }
                                }
                                else {
                                    PageMethods.RunGlCashFlowReport(trdxparam, "GLCashFlow", reportFormat, CashFlowReportSuccess, CashFlowReportFailure);
                                }
                            }
                        }
                        else {
                            // To call new trdx report via webservice call
                            $find("<%=ralpCashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                            alert(retval.split("|")[1]);
                        }
                    }

                    function ReportCountfailure(result) {
                        $find("<%=ralpcashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function CashFlowReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            $find("<%=ralpcashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                            alert(retval.split("|")[1]);
                            return false;
                        }
                        $find("<%=ralpcashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                    }

                    function CashFlowReportFailure(retval) {
                        $find("<%=ralpcashflow.ClientID %>").hide("<%=tblCashFlow.ClientID %>");
                        alert(retval.get_message());
                        return false;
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
            <table id="tblCashFlow" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid; border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblFrmDate" runat="server" Text="From Date"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpFrmDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diFromDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFrmDate"
                            Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red" ValidationGroup="vgCashFlow">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diToDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            Display="Dynamic" ErrorMessage="Please select To Date" ForeColor="Red" ValidationGroup="vgCashFlow">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgCashFlow" ForeColor="Red"
                            Type="Date" ControlToCompare="rdpFrmDate" ErrorMessage="To Date should be <br /> greater than From Date"></asp:CompareValidator>
                    </td>
                    <td valign="top">
                        <asp:CheckBox ID="cbDisAccDet" runat="server" TabIndex="3" Text="Display Account Detail?" />
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="right">
                        <asp:RadioButton ID="rbPdf" runat="server" Text="Pdf" Checked="true" TabIndex="4" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
                    <td valign="top" style="padding-left: 20px">
                        <asp:RadioButton ID="rbXlsx" runat="server" Text="Excel" TabIndex="5" SkinID="rdoBold" GroupName="ReportFormat" />
                    </td>
                    <td valign="top" align="center" style="padding-right: 190px" colspan="6">
                        <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgCashFlow"
                            OnClientClicking="rbSubmit_OnClientClicking" OnClientClicked="rbSubmit_OnClientClicked"
                            TabIndex="6" AutoPostBack="false" ToolTip="Submit">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfparam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <asp:HiddenField ID="hfLogoPath" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
