<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChartofAccountsReport.aspx.vb"
    Inherits="Maintenance_ChartofAccountsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmChartOfAccReport" runat="server">
    <telerik:RadScriptManager ID="rsmChartOfAccReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChartOfAccReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbChartOfAccReport" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rcbAccTypes.ClientID %>").get_inputDomElement().focus();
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

            function rcbAccTypes_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                    $find("<%= rtbCategory.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Category"));
                }
            }


            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbAccTypes_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rtbCategory.ClientID %>").set_value("");
                }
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

            function rbSubmit_OnClientClicked(sender, args) {
                $find('<%= ralpChartOfAccReport.ClientID %>').show('<%= tblChartOfAcc.ClientID%>');
                var rdfparam = "+p_P_acc_typ_id=" + $find("<%= rcbAccTypes.ClientID %>").get_value();  //RDF
                var trdxparam = "+P_ACC_TYP_ID=" + $find("<%= rcbAccTypes.ClientID %>").get_value() + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value ;  //TRDX
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunChartOfAccountsReport(trdxparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsAccounting.GetReportFileName("coa_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsAccounting.GetReportFileName("coa_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunChartOfAccountsReport(trdxparam, RunReportSuccess, RunReportFailure);
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpChartOfAccReport.ClientID %>').hide('<%= tblChartOfAcc.ClientID%>');
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find('<%= ralpChartOfAccReport.ClientID %>').hide('<%= tblChartOfAcc.ClientID%>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpChartOfAccReport.ClientID %>').hide('<%= tblChartOfAcc.ClientID%>');
                alert(retval.get_message());
            }


            function rcbAccTypes_OnClientItemsRequested(sender, args) {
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
    <table id="tblChartOfAcc" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
        border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
        <tr>
            <td valign="top">
                <asp:Label ID="lblAccTyp" runat="server" Text="Account Type">
                </asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblDesc" runat="server" Text="Description">
                </asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblCategory" runat="server" Text="Category">
                </asp:Label>
            </td>
        </tr>
        <tr>
            <td valign="top" align="left" width="130px">
                <telerik:RadComboBox ID="rcbAccTypes" runat="server" DataValueField="AccTypId" AppendDataBoundItems="true"
                    MarkFirstMatch="true" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                    DataTextField="AccountType" DropDownWidth="480px" TabIndex="1" Width="110px"
                    HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbAccTypes_OnClientDropDownClosed"
                    EmptyMessage="" OnClientItemsRequested="rcbAccTypes_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbAccTypes_OnClientSelectedIndexChanged"
                    Filter="StartsWith">
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td align="left" style="width: 100px;">
                                    <asp:Label ID="lblComboAccTypeCode" runat="server" Text="Account Type" />
                                </td>
                                <td align="left" style="width: 290px;">
                                    <asp:Label ID="lblComboDescription" runat="server" Text="Description" />
                                </td>
                                <td>
                                    <asp:Label ID="lblComboCategory" runat="server" Text="Category" />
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
                                    <td align="left" style="width: 290px;">                                    
                                        #= Attributes.Description # 
                                    </td>
                                    <td>
                                        #= Attributes.Category # 
                                    </td>
                                </tr>
                             </table>
                    </ClientItemTemplate>
                    <WebServiceSettings Path="ChartofAccountsReport.aspx" Method="GetChartOfAcc">
                    </WebServiceSettings>
                </telerik:RadComboBox>
            </td>
            <td valign="top" align="left" width="240px">
                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="220px" ClientEvents-OnKeyPress="RestrictEnterKey"
                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                </telerik:RadTextBox>
            </td>
            <td valign="top" align="left" width="140px">
                <telerik:RadTextBox ID="rtbCategory" runat="server" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td valign="top" align="center" colspan="3">
                <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" OnClientClicked="rbSubmit_OnClientClicked"
                    AutoPostBack="false" TabIndex="4" ToolTip="Submit">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <asp:HiddenField ID="hfparam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    <asp:HiddenField ID="hfLogoPath" runat="server" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </form>
</body>
</html>
