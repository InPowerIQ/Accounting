<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GeneralLedgerReport.aspx.vb"
    Inherits="General_Ledger_GeneralLedgerReport" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmGeneralLedg" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGeneralLedg" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGeneralLedg" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock runat="server" ID="rsbGeneralLedg">
            <script type="text/javascript" language="javascript">

                var rtbAccNum;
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
                    $find("<%=rdpFromDate.ClientID %>").get_dateInput().focus();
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

                function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                    document.getElementById("<%= hfAccID.ClientID %>").value = acc_id;
                    rtbAccNum.set_value(acc_num);
                }

                function imgDefAccStart_OnClientClick(sender) {
                    rtbAccNum = $find(sender.id.replace("imgDefAccStart", "rtbAccNumStart"));
                    ucAccSearch("", "");    //call to function in user control.
                    return false;
                }

                function imgDefAccEnd_OnClientClick(sender) {
                    if ($find("<%= rtbAccNumStart.ClientID %>").get_value() == "") {
                        alert("Please Enter Account (Start #)");
                    }
                    else {
                        rtbAccNum = $find(sender.id.replace("imgDefAccEnd", "rtbAccNumEnd"));
                        ucAccSearch("", $find(sender.id.replace("imgDefAccEnd", "rtbAccNumStart")).get_value());    //call to function in user control.
                    }
                    return false;
                }

                function rtbAccNumStart_OnClientBlur(sender) {
                    if ($find("<%= rtbAccNumStart.ClientID %>").get_value() != "") {
                        wsAccounting.validateAccountNumber($find("<%= rtbAccNumStart.ClientID %>").get_value().toString(), validateStartAccNumSuccess, validateStartAccNumFailure);
                    }
                }

                function validateStartAccNumSuccess(result) {
                    if (result[1] == null) {
                        $find("<%= rtbAccNumStart.ClientID %>").set_value("");
                        $find("<%= rtbAccNumEnd.ClientID %>").set_value("");
                        alert("The Account Number you have entered does not exists.");
                        $find("<%=rtbAccNumStart.ClientID %>").focus();
                    }
                    else if (result[1].toString().indexOf("ERROR") != -1) {
                        $find("<%= rtbAccNumStart.ClientID %>").set_value("");
                        alert(result[1].toString().split("|")[1]);
                    }
                    else {
                        document.getElementById("<%= hfAccID.ClientID %>").value = result[1];
                        if ($find("<%= rtbAccNumEnd.ClientID %>").get_value() == "") {
                            $find("<%= rtbAccNumEnd.ClientID %>").set_value($find("<%= rtbAccNumStart.ClientID %>").get_value());
                        }
                    }
                }

                function validateStartAccNumFailure() {
                    rtbAccNumStart.set_value("");
                    alert("Problem in validating Account Number. Please contact Administrator.");
                }

                function rtbAccNumEnd_OnClientBlur(sender) {
                    if ($find("<%=rtbAccNumStart.ClientID %>").get_value() == "") {
                        alert("Please Enter Account (Start #)");
                        $find("<%=rtbAccNumEnd.ClientID %>").set_value("");
                         $find("<%=rtbAccNumStart.ClientID %>").focus();
                        return false;
                    }
                    else {
                        if ($find("<%= rtbAccNumEnd.ClientID %>").get_value() != "") {
                            wsAccounting.validateAccountNumber($find("<%= rtbAccNumEnd.ClientID %>").get_value().toString(), validateEndAccNumSuccess, validataEndAccNumFailure);
                        }
                    }
                }

                function validateEndAccNumSuccess(result) {
                    if (result[1] == null) {
                        $find("<%=rtbAccNumEnd.ClientID %>").set_value("");
                        alert("The Account Number you have entered does not exists.");
                    }
                    else if (result[1].toString().indexOf("ERROR") != -1) {
                        $find("<%=rtbAccNumEnd.ClientID %>").set_value("");
                        alert(result[1].toString().split("|")[1]);
                        $find("<%=rtbAccNumStart.ClientID %>").focus();
                    }
                    else {
                        document.getElementById("<%= hfAccID.ClientID %>").value = result[1];
                        if ($find("<%= rtbAccNumStart.ClientID %>").get_value() > $find("<%= rtbAccNumEnd.ClientID %>").get_value()) {
                            alert("End Account must be greater than Start Account");
                        }
                    }
                }

                function validataEndAccNumFailure() {
                    $find("<%=rtbAccNumEnd.ClientID %>").set_value("");
                    alert("Problem in validating Account Number. Please contact Administrator.");
                }

                function rbSubmit_OnClientClicking(sender, args) {
                    if (Page_ClientValidate("vgGlReport") == false) {
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rbSubmit_OnClientClicked(sender, args) {                  
                    $find('<%=ralpGeneralLedg.ClientID %>').show('<%=tblGenLedReport.ClientID %>');
                    var startAccnum = "", endAccnum = "", rdfparam = "", trdxparam = "", viewDetailFlag="", fromdate = "", todate = "";
                    startAccnum = $find("<%= rtbAccNumStart.ClientID%>").get_value();
                    endAccnum = $find("<%=rtbAccNumEnd.ClientID%>").get_value();
                    fromdate = $find("<%=rdpFromDate.ClientID %>").get_selectedDate();
                    todate = $find("<%=rdpToDate.ClientID %>").get_selectedDate();                    
                    viewDetailFlag = ((document.getElementById("<%=chkDispDtl.ClientID %>").checked == false) ? "N" : "Y");                   

                    rdfparam = "+p_p_start_acc_num=" + startAccnum + "+p_p_end_acc_num=" + endAccnum + "+p_p_from_date=" + fromdate.format("MM/dd/yyyy") + "+p_p_to_date=" + todate.format("MM/dd/yyyy");
                    trdxparam = "+P_START_ACC_NUM=" + startAccnum + "+P_END_ACC_NUM=" + endAccnum + "+P_FROM_DATE=" + fromdate.format("dd-MMM-yyyy") + "+P_TO_DATE=" + todate.format("dd-MMM-yyyy") + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                    
                    if (document.getElementById("<%=chkDispDtl.ClientID %>").checked == false) {
                        rdfparam = rdfparam + "+p_p_view_detail_flag=" + "N";                                               
                    }
                    else {
                         rdfparam = rdfparam + "+p_p_view_detail_flag=" + "Y";                                               
                    }
                    trdxparam = trdxparam + "+P_VIEW_DETAIL_FLAG=" + viewDetailFlag+ "+P_FOR_EXCEL=N"; 
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    if (document.getElementById("<%=chkExcel.ClientID %>").checked == true) {
                                        PageMethods.CallTRDXStoredProcedure(startAccnum,endAccnum,fromdate.format("dd-MMM-yyyy"),todate.format("dd-MMM-yyyy"),viewDetailFlag,GenLedgReportSuccess, GenLedgReportFailure);
                                    }
                                    else {
                                       PageMethods.RunGeneralLedgerReport(trdxparam, GenLedgReportSuccess, GenLedgReportFailure);
                                    }
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    if (document.getElementById("<%=chkExcel.ClientID %>").checked == true) {
                                        wsAccounting.GetReportFileName("gl_trial_bal_rpt", "EXCEL", rdfparam, GenLedgReportSuccess, GenLedgReportFailure);
                                    }
                                    else {
                                        wsAccounting.GetReportFileName("gl_trial_bal_rpt", "PDF", rdfparam, GenLedgReportSuccess, GenLedgReportFailure);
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
                            if ((document.getElementById("<%=chkExcel.ClientID %>").checked == true)) {
                                wsAccounting.GetReportFileName("gl_trial_bal_rpt", "EXCEL", rdfparam, GenLedgReportSuccess, GenLedgReportFailure);
                            }
                            else {
                                wsAccounting.GetReportFileName("gl_trial_bal_rpt", "PDF", rdfparam, GenLedgReportSuccess, GenLedgReportFailure);
                            }
                        }
                        else {
                            if ((document.getElementById("<%=chkExcel.ClientID %>").checked == true)) {
                                PageMethods.CallTRDXStoredProcedure(startAccnum,endAccnum,fromdate.format("dd-MMM-yyyy"),todate.format("dd-MMM-yyyy"),viewDetailFlag,GenLedgReportSuccess, GenLedgReportFailure);
                            }
                            else {                               
                                PageMethods.RunGeneralLedgerReport(trdxparam,GenLedgReportSuccess, GenLedgReportFailure);
                            }
                            // To call new trdx report via webservice call
                        }
                    }
                }
                            

                function GenLedgReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%=ralpGeneralLedg.ClientID %>').hide('<%=tblGenLedReport.ClientID %>');
                        alert(retval.split("|")[1]);                        
                    }
                    $find("<%=ralpGeneralLedg.ClientID %>").hide("<%=tblGenLedReport.ClientID %>");
                }

                function GenLedgReportFailure(retval) {
                    $find("<%=ralpGeneralLedg.ClientID %>").hide("<%=tblGenLedReport.ClientID %>");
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
        <fieldset style="width: 600px;">
            <table id="tblGenLedReport" runat="server" cellpadding="2" cellspacing="2">
                <tr>
                    <td valign="top" style="width: 110px;">
                        <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                    </td>
                    <td valign="top" colspan="3" style="width: 170px;">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" AutoPostBack="false"
                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diFromDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage=" Please enter From Date"
                            ControlToValidate="rdpFromDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGlReport"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top" style="width: 110px;">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                    </td>
                    <td valign="top" colspan="3" style="width: 170px;">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" AutoPostBack="false"
                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diToDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please enter To Date"
                            ControlToValidate="rdpToDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGlReport"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgGlReport" ControlToCompare="rdpFromDate"
                            ErrorMessage="To Date should be greater than From Date" ForeColor="Red"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" style="width: 110px;">
                        <asp:Label ID="lblAccStart" runat="server" Text="Account (Start #)"></asp:Label>
                    </td>
                    <td valign="top" style="width: 20px;">
                        <asp:ImageButton ID="imgDefAccStart" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                            TabIndex="3" Width="20px" Height="20px" OnClientClick="return imgDefAccStart_OnClientClick(this);"
                            ToolTip="Search Account(Start #)" />
                    </td>
                    <td valign="top" style="width: 30px;" colspan="2">
                        <telerik:RadTextBox ID="rtbAccNumStart" runat="server" Text="" Width="125px" TabIndex="4"
                            onKeydown="PreventBackSpaceTemp(this, event);">
                            <ClientEvents OnBlur="rtbAccNumStart_OnClientBlur" OnKeyPress="RestrictEnterKey" />
                        </telerik:RadTextBox>
                        <asp:Label ID="lblMandAccNumStart" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvAccNumStart" runat="server" ErrorMessage="Please enter Account (Start #)"
                            ControlToValidate="rtbAccNumStart" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGlReport"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top" style="width: 110px;">
                        <asp:Label ID="lblAccEnd" runat="server" Text="Account (End #)"></asp:Label>
                    </td>
                    <td valign="top" style="width: 20px;">
                        <asp:ImageButton ID="imgDefAccEnd" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                            TabIndex="5" Width="20px" Height="20px" OnClientClick="return imgDefAccEnd_OnClientClick(this);"
                            ToolTip="Search Account(End #)" />
                    </td>
                    <td valign="top" colspan="3">
                        <telerik:RadTextBox ID="rtbAccNumEnd" runat="server" Text="" Width="125px" TabIndex="6">
                            <ClientEvents OnBlur="rtbAccNumEnd_OnClientBlur" OnKeyPress="RestrictEnterKey" />
                        </telerik:RadTextBox>
                        <asp:Label ID="lblMandAccNumEnd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvAccNumEnd" runat="server" ErrorMessage="Please enter Account <br /> (End #)"
                            ControlToValidate="rtbAccNumEnd" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGlReport"></asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:CheckBox ID="chkExcel" runat="server" Text="View in Excel?" Checked="false"
                            TabIndex="7" />
                    </td>
                    <td valign="top" colspan="3">
                        <asp:CheckBox ID="chkDispDtl" runat="server" Text="Display Detail?" Checked="false"
                            TabIndex="8" />
                    </td>
                </tr>
                <tr>
                    <td colspan="8" align="center">
                        <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgGLReport"
                            TabIndex="9" OnClientClicking="rbSubmit_OnClientClicking" OnClientClicked="rbSubmit_OnClientClicked" AutoPostBack="false" ToolTip="Submit">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <UC:ucAccounts ID="ucAccounts" runat="server" />
                        <asp:HiddenField ID="hfAccID" runat="server" />
                        <asp:HiddenField ID="hfparam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                         <asp:HiddenField ID="hfLogoPath" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </fieldset>
    </div>
    </form>
    
</body>
</html>
