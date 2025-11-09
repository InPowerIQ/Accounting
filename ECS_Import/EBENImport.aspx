<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EBENImport.aspx.vb" Inherits="ECS_Import_EBENImport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmEBENImport" runat="server">
    <telerik:RadScriptManager ID="rsmEBENImport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpEBENImport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbEBENImport" runat="server">
        <script type="text/javascript" language="javascript">
            var bch_err = 0, bch_count = 0, receiptsFlag, alertFlag = "YES";

            function pageLoad(sender, args) {
               $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rcbECSOrg.ClientID %>").get_inputDomElement().focus();
                $find("<%= rcbECSOrg.ClientID%>").requestItems();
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

            function rcbECSOrg_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbECSOrg_OnClientItemsRequested(sender, args) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (alertFlag == "YES") {
                        alertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else if (sender.get_items().getItem(0).get_text() == "Error") {
                    sender.hideDropDown();
                    if (alertFlag == "YES") {
                        alertFlag = "NO";
                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                        sender.get_items().clear();
                        return false;
                    }
                }
                else {
                    if (sender.get_items().get_count() == 1) {
                        sender.get_items().getItem(0).select();
                        sender.hideDropDown();
                    }
                }
            }

            function imgSearch_OnClientClick(sender) {
                if ($find("<%= rcbECSOrg.ClientID %>").get_value() == "") {
                    alert("Please select Organization");
                }
                else {
                    BindExpBatchGrid();
                }
                return false;
            }

            function rtbTimeStamp_OnBlur(sender, args) {
                if ($find("<%= rcbECSOrg.ClientID %>").get_value() == "") {
                    alert("Please select Organization");
                }
            }

            function rbImport_OnClientClicking(sender, args) {
                var ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                if (ecs_org_id == "") {
                    alert("Please select Organization");
                    return false;
                }
                receiptsFlag = (document.getElementById("<%= cbReceipts.ClientID %>").checked == true) ? "Y" : "N";
                if ($find("<%= rtbTimeStamp.ClientID%>").get_value() == "ALL") {
                    if (document.getElementById("<%= hfBchID.ClientID%>").value != "") {
                        alert("Exp Bch ID should be null if Export Batch Name = ALL. Contact the Help Desk.");
                    }
                }
                else {
                    if (document.getElementById("<%= hfBchID.ClientID%>").value == "") {
                        alert("Exp Bch ID should be not null if Export Batch Name = ALL. Contact the help Desk.");
                    }
                }
                $find("<%= ralpEBENImport.ClientID %>").show("<%= tblEBENImport.ClientID %>");
                if ($find("<%= rtbBatchType.ClientID%>").get_value() == "COMM_RCP") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing COMM_RCP Batch..";
                    PageMethods.Validate_COMM_RCP(ecs_org_id, document.getElementById("<%= hfBchID.ClientID%>").value, $find("<%= rtbTimeStamp.ClientID%>").get_value(), receiptsFlag, Validate_COMM_RCP_Success, Validate_COMM_RCP_Failure);
                    return false;
                }
                else if ($find("<%= rtbBatchType.ClientID%>").get_value() == "BILL_APP") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing BILL_APP Batch..";
                    PageMethods.Validate_BILL_APP(ecs_org_id, document.getElementById("<%= hfBchID.ClientID%>").value, $find("<%= rtbTimeStamp.ClientID%>").get_value(), receiptsFlag, Validate_BILL_APP_Success, Validate_BILL_APP_Failure);
                    return false;
                }
                else if ($find("<%= rtbBatchType.ClientID%>").get_value() == "ALL") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing ALL Batch..";
                    PageMethods.Validate_COMM_RCP(ecs_org_id, document.getElementById("<%= hfBchID.ClientID%>").value, $find("<%= rtbTimeStamp.ClientID%>").get_value(), receiptsFlag, Validate_COMM_RCP_Success, Validate_COMM_RCP_Failure);
                    return false;
                }
            }

            function Validate_COMM_RCP_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = parseInt(result[1]);
                        bch_count = parseInt(result[2]);
                        if ($find("<%= rtbBatchType.ClientID%>").get_value() == "BILL_APP" || $find("<%= rtbBatchType.ClientID%>").get_value() == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing BILL_APP Batch..";
                            PageMethods.Validate_BILL_APP($find("<%= rcbECSOrg.ClientID %>").get_value(), document.getElementById("<%= hfBchID.ClientID%>").value, $find("<%= rtbTimeStamp.ClientID%>").get_value(), receiptsFlag, Validate_BILL_APP_Success, Validate_BILL_APP_Failure);
                            return false;
                        }
                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                                return false;
                            }
                        }
                    }
                    else {
                        $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                        alert(result[0]);
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_COMM_RCP_Failure(result) {
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                alert("Problem in importing COMM_RCP Batch.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function Validate_BILL_APP_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_err + parseInt(result[2]);
                        if (bch_err > 0) {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                            $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                            return false;
                        }
                    }
                    else {
                        $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                        alert(result[0]);
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_BILL_APP_Failure(result) {
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblEBENImport.ClientID %>");
                alert("Problem in importing BILL_APP. Please contact Administrator.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function rbErrRep_OnClientClicked(sender, args) {
                var rdfparam, trdxparam;
                $find('<%= ralpEBENImport.ClientID %>').show('<%= tblEBENImport.ClientID%>');
                rdfparam = "+P_P_ECS_ORG_ID=" + $find("<%=rcbECSOrg.ClientID %>").get_value() + "+P_P_ECS_EXP_BCH_ID=" + document.getElementById("<%= hfBchID.ClientID%>").value;
                trdxparam = "+P_ECS_ORG_ID=" + $find("<%=rcbECSOrg.ClientID %>").get_value() + "+P_ECS_EXP_BCH_ID=" + document.getElementById("<%= hfBchID.ClientID%>").value  +"+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                if (document.getElementById("<%= cbErrRepDet.ClientID %>").checked == true) {
                    rdfparam = rdfparam + "+p_p_detail_flag=Y";
                    trdxparam = trdxparam + "+P_DETAIL_FLAG=Y";
                }
                if (document.getElementById("<%= cbDispBillAppErr.ClientID %>").checked == true) {
                    rdfparam = rdfparam + "+P_P_BILL_APP_ERRORS=Y";
                    trdxparam = trdxparam + "+P_BILL_APP_ERRORS=Y";
                }
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunEBENImportReport(trdxparam, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call  rdf report
                                wsAccounting.GetReportFileName("ecs_err_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsAccounting.GetReportFileName("ecs_err_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunEBENImportReport(trdxparam, RunReportSuccess, RunReportFailure);
                        // To call new trdx report via webservice call
                    }
                }
            }

          

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReport.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpEBENImport.ClientID %>').hide('<%= tblEBENImport.ClientID%>');
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find('<%= ralpEBENImport.ClientID %>').hide('<%= tblEBENImport.ClientID%>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpEBENImport.ClientID %>').hide('<%= tblEBENImport.ClientID%>');
                alert(retval.get_message());
            }

            function rgExpTimeBatch_OnRowSelected(sender, args) {
                $find("<%= rtbTimeStamp.ClientID %>").set_value(args.get_item().get_dataItem()["ExpBatDate"]);
                document.getElementById("<%= hfBchID.ClientID %>").value = args.get_item().get_dataItem()["ExpBatID"];
                $find("<%= rtbBatchType.ClientID%>").set_value(args.get_item().get_dataItem()["ExpBatType"]);
                $find("<%= rwExpTimeBatch.ClientID%>").close();
                if (document.getElementById("<%= hfBchID.ClientID%>").value == 0) {
                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                }
                if (args.get_item().get_dataItem()["ExpBatDate"] == null) {
                    $find("<%= rtbBatchType.ClientID%>").set_value("");
                    document.getElementById("<%= cbReceipts.ClientID %>").checked = false;
                }
            }

            function rgExpTimeBatch_OnGridCreated(sender, args) {
                var decidedHt = 200;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgExpTimeBatch_OnCommand(sender, args) {
                BindExpBatchGrid();
                args.set_cancel(true);
            }

            function BindExpBatchEmptyGrid() {
                var rgExpTimeBatch = $find("<%= rgExpTimeBatch.ClientID %>").get_masterTableView();
                rgExpTimeBatch.clearSelectedItems();
                rgExpTimeBatch.set_virtualItemCount(0);
                rgExpTimeBatch.set_dataSource(new Array());
                rgExpTimeBatch.dataBind();
                rgExpTimeBatch_OnGridCreated($find("<%= rgExpTimeBatch.ClientID %>"), '');
                $find("<%= rwExpTimeBatch.ClientID %>").set_height(document.getElementById("<%= tblEBENImport.ClientID %>").clientHeight + 70);
            }

            function BindExpBatchGrid() {
                $find("<%= rwExpTimeBatch.ClientID %>").show();
                $find("<%= ralpEBENImport.ClientID %>").show("<%= tblExpTimeBatch.ClientID %>");
                PageMethods.GetExpBatTime($find("<%= rcbECSOrg.ClientID %>").get_value(), $find("<%= rgExpTimeBatch.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetExpTimeSuccess, GetExpTimeFailure);
                return false;
            }

            function GetExpTimeSuccess(BatchList) {
                var rgExpTimeBatch = $find("<%= rgExpTimeBatch.ClientID%>");
                rgExpTimeBatch.get_masterTableView().clearSelectedItems();
                if (BatchList.length > 0) {
                    if (BatchList[0].ErrMsg == "SUCCESS") {
                        rgExpTimeBatch.get_masterTableView().set_dataSource(BatchList);
                        rgExpTimeBatch.get_masterTableView().dataBind();
                        rgExpTimeBatch_OnGridCreated(rgExpTimeBatch, '');
                        $find("<%= rwExpTimeBatch.ClientID %>").set_height(document.getElementById("<%= tblEBENImport.ClientID %>").clientHeight + 70);
                    }
                    else {
                        alert(BatchList[0].ErrMsg);
                    }
                }
                else {
                    BindExpBatchEmptyGrid();
                }
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblExpTimeBatch.ClientID %>");
                return false;
            }

            function GetExpTimeFailure() {
                $find("<%= ralpEBENImport.ClientID %>").hide("<%= tblExpTimeBatch.ClientID %>");
                alert("Problem in Export Batch Timestamp. Please contact Administrator.");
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
            
        </script>
    </telerik:RadScriptBlock>
    <table id="tblEBENImport" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
        border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
        <tr>
            <td>
                <asp:Label ID="lblECSOrg" runat="server" Text="ECS Organization">
                </asp:Label>
            </td>
            <td>
                <telerik:RadComboBox ID="rcbECSOrg" runat="server" Width="300px" DataValueField="org_id"
                    MarkFirstMatch="true" DataTextField="name" ChangeTextOnKeyBoardNavigation="true"
                    OnClientKeyPressing="rcbECSOrg_OnClientKeyPressing" DropDownWidth="300px" OnClientItemsRequested="rcbECSOrg_OnClientItemsRequested">
                    <ClientItemTemplate>
                            <tr>
                                <td>
                                    #= Text #
                                </td>
                            </tr>
                    </ClientItemTemplate>
                    <WebServiceSettings Path="EBENImport.aspx" Method="GetEBENImport">
                    </WebServiceSettings>
                </telerik:RadComboBox>
                <asp:Label ID="lblMandECSOrg" runat="server" Text="*" ForeColor="Red"></asp:Label>
                <br />
                <asp:RequiredFieldValidator ID="rfvECSOrg" runat="server" ControlToValidate="rcbECSOrg"
                    Display="Dynamic" ErrorMessage="Please select Organization" ForeColor="Red" ValidationGroup="vgEBENImp">
                </asp:RequiredFieldValidator>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblTimeStamp" runat="server" Text="Export Batch TimeStamp"></asp:Label>
            </td>
            <td>
                <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                    Width="20px" OnClientClick="return imgSearch_OnClientClick(this, '');" ValidationGroup="vgEBENImp"
                    ToolTip="Search Export Batch TimeStamp" />
                <telerik:RadTextBox ID="rtbTimeStamp" runat="server" Width="275px" Text="ALL" ReadOnly="true"
                    ClientEvents-OnBlur="rtbTimeStamp_OnBlur" Style="text-transform: uppercase;"
                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblBatchType" runat="server" Text="Batch Type"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbBatchType" runat="server" ReadOnly="true" Width="300px"
                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                    Text="ALL">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:CheckBox ID="cbReceipts" runat="server" Text="Receipts?" Checked="true" />
                <asp:CheckBox ID="cbApplications" runat="server" Text="Applications?" Style="display: none;"
                    Checked="true" />
                <asp:CheckBox ID="cbErrRepDet" runat="server" Text="Error Rpt Details?" Style="display: none;"
                    Checked="true" />
                <asp:CheckBox ID="cbDispBillAppErr" runat="server" Text="Display Bill App Errors?"
                    Style="display: none;" Checked="true" />
            </td>
            <td>
                <telerik:RadButton ID="rbImport" runat="server" Text="Import" Width="100px" ValidationGroup="vgEBENImp"
                    AutoPostBack="false" OnClientClicking="rbImport_OnClientClicking" ToolTip="Import">
                </telerik:RadButton>
                <telerik:RadButton ID="rbErrRep" runat="server" Text="Error Report" Width="100px"
                    ValidationGroup="vgEBENImp" OnClientClicked="rbErrRep_OnClientClicked" AutoPostBack="false"
                    ToolTip="Error Report">
                </telerik:RadButton>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblCurrBatchTit" runat="server" Text="Current Batch..."></asp:Label>
            </td>
            <td style="width: 320px">
                <asp:Label ID="lblCurrBatch" runat="server" ForeColor="Red"></asp:Label>
            </td>
        </tr>
    </table>
    <table id="tblrwExpTimeBatch" runat="server">
        <tr>
            <td>
                <telerik:RadWindow ID="rwExpTimeBatch" runat="server" Behaviors="Close,Move" EnableShadow="true"
                    Modal="true" VisibleStatusbar="false" Opacity="100" Width="600px">
                    <ContentTemplate>
                        <table id="tblExpTimeBatch" runat="server">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgExpTimeBatch" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="false"
                                        AllowSorting="true" Width="560px">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnRowSelected="rgExpTimeBatch_OnRowSelected" OnGridCreated="rgExpTimeBatch_OnGridCreated"
                                                OnCommand="rgExpTimeBatch_OnCommand" />
                                        </ClientSettings>
                                        <MasterTableView AllowMultiColumnSorting="true">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No records to display.
                                                </center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn DataField="ExpBatID" FilterControlAltText="Filter column column"
                                                    HeaderText="ExpBatID" UniqueName="ExpBatID" Visible="false" SortExpression="ExpBatID">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                    <ItemStyle VerticalAlign="Top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ExpBatDate" FilterControlAltText="Filter column column"
                                                    HeaderText="Batch Timestamp" UniqueName="ExpBatDate" SortExpression="ExpBatDate">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ExpBatType" FilterControlAltText="Filter column column"
                                                    HeaderText="Batch Type" UniqueName="ExpBatType" SortExpression="ExpBatType">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                                    HeaderText="Description" UniqueName="Description" SortExpression="Description">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn UniqueName="BatchID" Visible="false" DataField="BatchID">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    <asp:HiddenField ID="hfBchID" runat="server" Value="" />
    <asp:HiddenField ID="hfReport" runat="server" Value="" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </form>
</body>
</html>
