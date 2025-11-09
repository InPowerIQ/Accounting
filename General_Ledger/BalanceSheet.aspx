<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BalanceSheet.aspx.vb" Inherits="General_Ledger_BalanceSheet" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmBalanceSheet" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmBalanceSheet" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpBalanceSheet" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock runat="server" ID="rsbBalSheet">
                <script type="text/javascript" language="javascript">

                    function pageLoad(sender, args) {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= rdpAsOfDate.ClientID %>").get_dateInput().focus();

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


                    function rbSubmit_OnClientClicking(sender, args) {
                        if (Page_ClientValidate("vgBalSheet") == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    function rbSubmit_OnClientClicked(sender, args) {
                        $find("<%=ralpBalanceSheet.ClientID %>").show("<%=tblBalSheet.ClientID %>");
                        wsAccounting.GetReportCount("BALANCE_SHEET", ReportCountSuccess, ReportCountfailure);
                    }
                    function ReportCountSuccess(retval) {                             
                        $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
                        var asofdate = $find("<%=rdpAsOfDate.ClientID %>").get_selectedDate();
                        asofdate = asofdate.format("MM-dd-yyyy");
                        var rdfparam, trdxparam, reportFormat;

                        if (retval.split("|")[0] == "SUCCESS") {
                            if (retval.split("|")[1] == 0) {
                                alert(" The " + " BALANCE_SHEET " + " report has not been setup.  Contact the Help Desk");
                            }
                            else if (retval.split("|")[1] > 1) {
                                alert(" More than one " + " BALANCE_SHEET " + "report has not been setup.  Contact the Help Desk");
                            }
                            else {
                                rdfparam = "+P_P_as_of_date=" + asofdate + "+P_p_report_name=BALANCE_SHEET";
                                trdxparam = "+P_AS_OF_DATE=" + asofdate + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;

                                if (document.getElementById("<%=cbDispAccDet.ClientID %>").checked == true) {
                                    rdfparam = rdfparam + "+P_p_acc_det_flag=Y";
                                    trdxparam = trdxparam + "+P_ACC_DET_FLAG=Y";
                                }
                                else {
                                    rdfparam = rdfparam + "+P_p_acc_det_flag=N";
                                    trdxparam = trdxparam + "+P_ACC_DET_FLAG=N";
                                }

                                if (document.getElementById("<%= rbPdf.ClientID%>").checked == true) {
                                    reportFormat = "PDF";
                                }
                                else {
                                    reportFormat = "XLSX";
                                }
                                $find("<%=ralpBalanceSheet.ClientID %>").show("<%=tblBalSheet.ClientID %>");
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunBalanceSheetReport(trdxparam, reportFormat, BalanceSheetReportSuccess, BalanceSheetReportFailure);
                                                // To call new trdx report via webservice call
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                                if (reportFormat == "PDF") {
                                                    wsAccounting.GetReportFileName("gl_balance_sheet", reportFormat, rdfparam, BalanceSheetReportSuccess, BalanceSheetReportFailure);
                                                }
                                                else {
                                                    PageMethods.RunBalanceSheetReport(trdxparam, reportFormat, BalanceSheetReportSuccess, BalanceSheetReportFailure);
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
                                            wsAccounting.GetReportFileName("gl_balance_sheet", reportFormat, rdfparam, BalanceSheetReportSuccess, BalanceSheetReportFailure);
                                        }
                                        else {
                                            PageMethods.RunBalanceSheetReport(trdxparam, reportFormat, BalanceSheetReportSuccess, BalanceSheetReportFailure);
                                        }
                                    }
                                    else {
                                        PageMethods.RunBalanceSheetReport(trdxparam, reportFormat, BalanceSheetReportSuccess, BalanceSheetReportFailure);
                                    }
                                }
                            }
                        }
                        else {
                            // To call new trdx report via webservice call
                            $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
                            alert(retval.split("|")[1]);
                            return false;
                        }
                    }
                    function ReportCountfailure(result) {
                        $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }
                    function BalanceSheetReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
                            alert(retval.split("|")[1]);
                            return false;
                        }
                        $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
                    }

                    function BalanceSheetReportFailure(retval) {
                        $find("<%=ralpBalanceSheet.ClientID %>").hide("<%=tblBalSheet.ClientID %>");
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
            <table id="tblBalSheet" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid; border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px">
                            <DateInput ID="diAsofDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                DateFormat="MM-dd-yyyy">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvClient" runat="server" ControlToValidate="rdpAsOfDate"
                            Display="Dynamic" ErrorMessage="Please select As Of Date" ForeColor="Red" ValidationGroup="vgBalSheet">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:CheckBox ID="cbDispAccDet" runat="server" Text="Display Account Detail?" TabIndex="2" />
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:RadioButton ID="rbPdf" runat="server" Text="Pdf" Checked="true" SkinID="rdoBold" TabIndex="3" GroupName="ReportFormat" />
                    </td>
                    <td valign="top">
                        <asp:RadioButton ID="rbXlsx" runat="server" Text="Excel" SkinID="rdoBold" TabIndex="4" GroupName="ReportFormat" />
                    </td>
                    <td valign="top" align="center" colspan="6" style="padding-right: 100px">
                        <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgBalSheet"
                            OnClientClicking="rbSubmit_OnClientClicking" OnClientClicked="rbSubmit_OnClientClicked"
                            AutoPostBack="false" TabIndex="5" ToolTip="Submit">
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
