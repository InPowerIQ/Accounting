<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PartyTypeListReport.aspx.vb"
    Inherits="Maintenance_PartyTypeList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmPartyTypeListReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPartyTypeList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralppartylist" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPtyTypList" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rcbPtyTypes.ClientID %>").get_inputDomElement().focus();
                }

                //Redirect to WelcomeScreen.aspx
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

                function rcbPtyTypes_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        sender.set_text("");
                        $find("<%= rcbPtyTypes.ClientID%>").clearItems();
                        $find("<%= rcbPtyTypes.ClientID%>").clearSelection();
                    }
                }

                function rcbPtyTypes_OnClientItemsRequested(sender, args) {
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

                function rcbPtyTypes_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbPtyTypes_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rbSubmit_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgPtyType")) {
                        args.set_cancel(true);
                    }
                }
                function rbSubmit_OnClientClicked(sender, args) {
                     $find("<%=ralppartylist.ClientID %>").show("<%=tblPtyTypList.ClientID %>");
                    var rdfparam = "+p_P_pty_typ_id=" + $find("<%=rcbPtyTypes.ClientID %>").get_value() + "+p_P_pty_typ_code=" + $find("<%= rcbPtyTypes.ClientID%>").get_text(); //RDF
                    var trdxparam = "+P_PTY_TYP_ID=" + $find("<%=rcbPtyTypes.ClientID %>").get_value() + "+P_PTY_TYP_CODE=" + $find("<%= rcbPtyTypes.ClientID%>").get_text() + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_FOR_EXCEL=N";
                    var trdxparamXls = "+P_PTY_TYP_ID=" + $find("<%=rcbPtyTypes.ClientID %>").get_value() + "+P_PTY_TYP_CODE=" + $find("<%= rcbPtyTypes.ClientID%>").get_text() + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_FOR_EXCEL=Y";
                    //TRDX
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    if (document.getElementById("<%=cbViewinEx.ClientID %>").checked == true) {
                                       PageMethods.RunPartyTypeListReport(trdxparamXls, "xlsx", RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                     PageMethods.RunPartyTypeListReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                                    }
                                    break;

                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    if (document.getElementById("<%=cbViewinEx.ClientID %>").checked == true)
                                        wsAccounting.GetReportFileName("pty_typ_list_rpt", "EXCEL", rdfparam, RunReportSuccess, RunReportFailure);
                                    else
                                        wsAccounting.GetReportFileName("pty_typ_list_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }

                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            if (document.getElementById("<%=cbViewinEx.ClientID %>").checked == true)
                                wsAccounting.GetReportFileName("pty_typ_list_rpt", "EXCEL", rdfparam, RunReportSuccess, RunReportFailure);
                            else
                                wsAccounting.GetReportFileName("pty_typ_list_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            if (document.getElementById("<%=cbViewinEx.ClientID %>").checked == true) {
                              PageMethods.RunPartyTypeListReport(trdxparamXls, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                            else {
                               PageMethods.RunPartyTypeListReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%=ralppartylist.ClientID %>').hide('<%=tblPtyTypList.ClientID %>');
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%=ralppartylist.ClientID %>").hide("<%=tblPtyTypList.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%=ralppartylist.ClientID %>").hide("<%=tblPtyTypList.ClientID %>");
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

        <table id="tblPtyTypList" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
            border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPtyTyp" runat="server" Text="Party Type">
                    </asp:Label>
                </td>
                <td valign="top">
                    <asp:Label ID="lblDesc" runat="server" Text="Description">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td align="left" width="130px">
                    <telerik:RadComboBox ID="rcbPtyTypes" runat="server" AppendDataBoundItems="true"
                        EmptyMessage="Select" Width="110px" DropDownWidth="250px" TabIndex="1" AutoPostBack="false"
                        EnableLoadOnDemand="true" DataValueField="pty_typ_id" DataTextField="pty_typ_code"
                        EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientDropDownClosed="rcbPtyTypes_OnClientDropDownClosed" OnClientItemsRequested="rcbPtyTypes_OnClientItemsRequested"
                        OnClientKeyPressing="rcbPtyTypes_OnClientKeyPressing" HighlightTemplatedItems="true"
                        OnClientSelectedIndexChanged="rcbPtyTypes_OnClientSelectedIndexChanged">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 100px;">
                                        <asp:Label ID="lblPtyTypeCode" runat="server" Text="Account Type">
                                        </asp:Label>
                                    </td>
                                    <td align="left">
                                        <asp:Label ID="lblDescription" runat="server" Text="Description">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 100px;">
                                        #= Text #
                                        </td>
                                     <td align="left">
                                        #= Attributes.description #
                                     </td>
                                 </tr>
                          </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="PartyTypeListReport.aspx" Method="GetParty">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblMandType" runat="server" Text="*" ForeColor="Red">
                    </asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvPtyTypes" runat="server" ControlToValidate="rcbPtyTypes"
                        Font-Size="10pt" Display="Dynamic" ErrorMessage=" Please select Party Type" ForeColor="Red"
                        ValidationGroup="vgPtyType">
                    </asp:RequiredFieldValidator>
                </td>
                <td valign="top" align="left" width="240px">
                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="220px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                    </telerik:RadTextBox>
                </td>
                <td valign="top">
                    <asp:CheckBox ID="cbViewinEx" runat="server" Text="View in Excel?" TabIndex="2" />
                </td>
            </tr>
            <tr>
                <td valign="top" align="center" colspan="3">
                    <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" ValidationGroup="vgPtyType"
                        TabIndex="3" AutoPostBack="false" OnClientClicking="rbSubmit_OnClientClicking"
                        OnClientClicked="rbSubmit_OnClientClicked" ToolTip="Submit">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfparam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
         <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
         </telerik:RadButton>
    </div>
    </form>
</body>
</html>
