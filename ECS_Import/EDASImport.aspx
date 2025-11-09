<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EDASImport.aspx.vb" Inherits="ECS_Import_EDASImport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmEDASImport" runat="server">
    <telerik:RadScriptManager ID="rsmEDASImport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpEDASImport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbEDASImport" runat="server">
        <script type="text/javascript" language="javascript">
            var BatchType, bch_err = 0, bch_count = 0, alertFlag = "YES";

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= ralpEDASImport.ClientID %>").show("<%= tblEDASImport.ClientID %>");
                $find("<%= rcbECSOrg.ClientID %>").get_inputDomElement().focus();
                $find("<%= rcbECSOrg.ClientID%>").requestItems();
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

            function rcbECSOrg_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbECSOrg_OnClientItemsRequested(sender, args) {
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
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
                    else if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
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
            }

            function rcbECSOrg_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= cbInvoice.ClientID %>").checked = false;
                document.getElementById("<%= cbReceipt.ClientID %>").checked = false;
                document.getElementById("<%= cbACH.ClientID %>").checked = false;
                document.getElementById("<%= cbCheck.ClientID %>").checked = false;
                if ($find("<%= rcbECSOrg.ClientID %>").get_value() == "") {
                    alert("Please select Organization");
                }
                else {
                    document.getElementById("<%= cbInvoice.ClientID %>").checked = true;
                    document.getElementById("<%= cbReceipt.ClientID %>").checked = true;
                    document.getElementById("<%= cbACH.ClientID %>").checked = true;
                    document.getElementById("<%= cbCheck.ClientID %>").checked = true;
                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                    $find("<%= rtbTimeStamp.ClientID %>").set_value("ALL");
                    $find("<%= rtbBatchType.ClientID %>").set_value("ALL");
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

            function rbImport_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgEDASImp")) {
                    Page_BlockSubmit = false;
                    return false;
                }
                else {
                    bch_count = 0;
                    bch_err = 0;
                    var ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                    var Bch_id = document.getElementById("<%= hfBchID.ClientID%>").value;
                    var TimeStamp = $find("<%= rtbTimeStamp.ClientID%>").get_value();
                    var Batch_type = $find("<%= rtbBatchType.ClientID%>").get_value();
                    var CurrentBatch = document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML;
                    if (TimeStamp == "ALL") {
                        if (Bch_id != 0) {
                            alert("Exp Bch ID should be null if Export Batch Name = ALL. Contact the Help Desk.");
                            return false;
                        }
                    }
                    else {
                        if (Bch_id == "") {
                            alert("Exp Bch ID should be not null if Export Batch Name = ALL. Contact the help Desk.");
                            return false;
                        }
                    }
                    $find("<%= ralpEDASImport.ClientID %>").show("<%= tblEDASImport.ClientID %>");
                    if (Batch_type == "PAYROLL") {
                        CurrentBatch = "Processing PAYROLL Batch..";
                        BatchType = "PAYROLL";
                        PageMethods.Validate_PAYROLL(ecs_org_id, TimeStamp, Bch_id, (document.getElementById("<%= cbInvoice.ClientID %>").checked == true) ? "Y" : "N", Validate_PAYROLL_Success, ExpBatchTypeFailure);
                        return false;
                    }
                    else if (Batch_type == "PAY_ACH_IN") {
                        CurrentBatch = "Processing PAY_ACH_IN Batch..";
                        BatchType = "PAY_ACH_IN";
                        PageMethods.Validate_PAY_ACH_IN(ecs_org_id, TimeStamp, Bch_id, (document.getElementById("<%= cbReceipt.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_ACH_IN_Success, ExpBatchTypeFailure);
                        return false;
                    }
                    else if (Batch_type == "PAY_ACH") {
                        CurrentBatch = "Processing PAY_ACH Batch..";
                        BatchType = "PAY_ACH";
                        PageMethods.Validate_PAY_ACH(ecs_org_id, TimeStamp, Bch_id, (document.getElementById("<%= cbACH.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_ACH_Success, ExpBatchTypeFailure);
                        return false;
                    }
                    else if (Batch_type == "PAY_CHK") {
                        CurrentBatch = "Processing PAY_CHK Batch..";
                        BatchType = "PAY_CHK";
                        PageMethods.Validate_PAY_CHK(ecs_org_id, TimeStamp, Bch_id, (document.getElementById("<%= cbCheck.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_CHK_Success, ExpBatchTypeFailure);
                        return false;
                    }
                    else if (Batch_type == "ALL") {
                        CurrentBatch = "Processing ALL Batches..";
                        BatchType = "ALL";
                        PageMethods.Validate_PAYROLL(ecs_org_id, TimeStamp, Bch_id, (document.getElementById("<%= cbInvoice.ClientID %>").checked == true) ? "Y" : "N", Validate_PAYROLL_Success, ExpBatchTypeFailure);
                        return false;
                    }
                }
            }

            function Validate_PAYROLL_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if ($find("<%= rtbBatchType.ClientID%>").get_value() == "PAY_ACH_IN" || $find("<%= rtbBatchType.ClientID%>").get_value() == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH_IN Batch..";
                            BatchType = "PAY_ACH_IN";
                            PageMethods.Validate_PAY_ACH_IN($find("<%= rcbECSOrg.ClientID %>").get_value(), $find("<%= rtbTimeStamp.ClientID%>").get_value(), document.getElementById("<%= hfBchID.ClientID%>").value, (document.getElementById("<%= cbReceipt.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_ACH_IN_Success, ExpBatchTypeFailure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                                bch_count = 0;
                                bch_err = 0;
                                if (document.getElementById("<%= hfBchID.ClientID%>").value == "0") {
                                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                                }
                                return false;
                            }

                        }
                    }
                    else {
                        $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                        alert(result[0]);
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                if (document.getElementById("<%= hfBchID.ClientID%>").value == "") {
                    document.getElementById("<%= hfBchID.ClientID%>").value = 0;
                }
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                $find("<%= rtbTimeStamp.ClientID %>").set_value("ALL");
                $find("<%= rtbBatchType.ClientID %>").set_value("ALL");
            }

            function Validate_PAY_ACH_IN_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if ($find("<%= rtbBatchType.ClientID%>").get_value() == "PAY_ACH" || $find("<%= rtbBatchType.ClientID%>").get_value() == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH Batch..";
                            BatchType = "PAY_ACH";
                            PageMethods.Validate_PAY_ACH($find("<%= rcbECSOrg.ClientID %>").get_value(), $find("<%= rtbTimeStamp.ClientID%>").get_value(), document.getElementById("<%= hfBchID.ClientID%>").value, (document.getElementById("<%= cbACH.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_ACH_Success, ExpBatchTypeFailure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                                bch_count = 0;
                                bch_err = 0;
                                if (document.getElementById("<%= hfBchID.ClientID%>").value == "0") {
                                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                                }
                                return false;
                            }
                        }
                    }
                    else {
                        $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                        alert(result[0]);
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                if (document.getElementById("<%= hfBchID.ClientID%>").value == "") {
                    document.getElementById("<%= hfBchID.ClientID%>").value = 0;
                }
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                $find("<%= rtbTimeStamp.ClientID %>").set_value("ALL");
                $find("<%= rtbBatchType.ClientID %>").set_value("ALL");
            }

            function Validate_PAY_ACH_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if ($find("<%= rtbBatchType.ClientID%>").get_value() == "PAY_CHK" || $find("<%= rtbBatchType.ClientID%>").get_value() == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_CHK Batch..";
                            BatchType = "PAY_CHK";
                            PageMethods.Validate_PAY_CHK($find("<%= rcbECSOrg.ClientID %>").get_value(), $find("<%= rtbTimeStamp.ClientID%>").get_value(), document.getElementById("<%= hfBchID.ClientID%>").value, (document.getElementById("<%= cbCheck.ClientID %>").checked == true) ? "Y" : "N", Validate_PAY_CHK_Success, ExpBatchTypeFailure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                                bch_count = 0;
                                bch_err = 0;
                                if (document.getElementById("<%= hfBchID.ClientID%>").value == "0") {
                                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                                }
                                return false;
                            }
                        }
                    }
                    else {
                        $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                        alert(result[0]);
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                if (document.getElementById("<%= hfBchID.ClientID%>").value == "") {
                    document.getElementById("<%= hfBchID.ClientID%>").value = 0;
                }
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                $find("<%= rtbTimeStamp.ClientID %>").set_value("ALL");
                $find("<%= rtbBatchType.ClientID %>").set_value("ALL");
            }

            function Validate_PAY_CHK_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if (bch_err > 0) {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                            $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                            bch_count = 0;
                            bch_err = 0;
                            if (document.getElementById("<%= hfBchID.ClientID%>").value == "0") {
                                document.getElementById("<%= hfBchID.ClientID%>").value = "";
                            }
                            return false;
                        }
                    }
                    else {
                        $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                        alert(result[0]);
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                if (document.getElementById("<%= hfBchID.ClientID%>").value == "") {
                    document.getElementById("<%= hfBchID.ClientID%>").value = 0;
                }
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                $find("<%= rtbTimeStamp.ClientID %>").set_value("ALL");
                $find("<%= rtbBatchType.ClientID %>").set_value("ALL");
            }

            function ExpBatchTypeFailure() {
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                if (BatchType != "ALL") {
                    if (BatchType == "PAYROLL") {
                        alert("Problem in importing PAYROLL Batch. Please contact Administrator.");
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                    else if (BatchType == "PAY_ACH_IN") {
                        alert("Problem in importing PAY_ACH_IN Batch. Please contact Administrator.");
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                    else if (BatchType == "PAY_ACH") {
                        alert("Problem in importing PAY_ACH. Please contact Administrator.");
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                    else if (BatchType == "PAY_CHK") {
                        alert("Problem in importing PAY_CHK. Please contact Administrator.");
                        document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
                        return false;
                    }
                }
                else {
                    $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblEDASImport.ClientID %>");
                    BatchType = "PAYROLL"
                    ExpBatchTypeFailure();
                }
            }

            function rbErrRep_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgEDASImp")) {
                    Page_BlockSubmit = false;
                    return false;
                }
                else {
                    $find('<%= ralpEDASImport.ClientID %>').show('<%= tblEDASImport.ClientID%>');
                    var rdfparam = "+P_P_ECS_ORG_ID=" + $find("<%= rcbECSOrg.ClientID %>").get_value() + "+P_P_ECS_EXP_BCH_ID=" + document.getElementById("<%= hfBchID.ClientID%>").value;
                    var trdxparam = "+P_ECS_ORG_ID=" + $find("<%= rcbECSOrg.ClientID %>").get_value() + "+P_ECS_EXP_BCH_ID=" + document.getElementById("<%= hfBchID.ClientID%>").value + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value; 
                    if (document.getElementById("<%= cbErrRepDet.ClientID %>").checked == true) {
                        rdfparam = rdfparam + "+P_P_DETAIL_FLAG=Y";
                        trdxparam =trdxparam + "+P_DETAIL_FLAG=Y";
                    }
                    else {
                        rdfparam = rdfparam + "+P_P_DETAIL_FLAG=N";
                        trdxparam = trdxparam + "+P_DETAIL_FLAG=N";
                    }
                    if (document.getElementById("<%= cbDispBillAppErr.ClientID %>").checked == true) {
                        rdfparam = rdfparam + "+P_P_BILL_APP_ERRORS=Y";
                        trdxparam = trdxparam + "+P_BILL_APP_ERRORS=Y";
                    }
                    else {
                        rdfparam = rdfparam + "+P_P_BILL_APP_ERRORS=N";
                        trdxparam = trdxparam + "+P_BILL_APP_ERRORS=N";
                    }
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunEDASImportReport(trdxparam, RunReportSuccess, RunReportFailure);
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
                            PageMethods.RunEDASImportReport(trdxparam, RunReportSuccess, RunReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpEDASImport.ClientID %>').hide('<%= tblEDASImport.ClientID%>');
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find('<%= ralpEDASImport.ClientID %>').hide('<%= tblEDASImport.ClientID%>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpEDASImport.ClientID %>').hide('<%= tblEDASImport.ClientID%>');
                alert(retval.get_message());
            }

            function rgExpTimeBatch_OnRowSelected(sender, args) {
                $find("<%= rtbTimeStamp.ClientID %>").set_value(args.get_item().get_dataItem()["ExpBatDate"]);
                document.getElementById("<%= hfBchID.ClientID %>").value = args.get_item().get_dataItem()["ExpBatID"];
                $find("<%= rtbBatchType.ClientID%>").set_value(args.get_item().get_dataItem()["ExpBatType"]);
                var Bch_id = document.getElementById("<%= hfBchID.ClientID%>").value;
                var Invoice = document.getElementById("<%= cbInvoice.ClientID %>").checked;
                var Receipt = document.getElementById("<%= cbReceipt.ClientID %>").checked;
                var ACH = document.getElementById("<%= cbACH.ClientID %>").checked;
                var Check = document.getElementById("<%= cbCheck.ClientID %>").checked;
                $find("<%= rwExpTimeBatch.ClientID%>").close();
                if (args.get_item().get_dataItem()["ExpBatDate"] == null) {
                    $find("<%= rtbBatchType.ClientID%>").set_value("");
                    Bch_id = "";
                    Invoice = false;
                    Receipt = false;
                    ACH = false;
                    Check = false;
                }
                else if (args.get_item().get_dataItem()["ExpBatDate"] == "ALL") {
                    $find("<%= rtbBatchType.ClientID%>").set_value("ALL");
                    Bch_id = 0;
                    Invoice = true;
                    Receipt = true;
                    ACH = true;
                    Check = true;
                }
                else {
                    Invoice = false;
                    Receipt = false;
                    ACH = false;
                    Check = false;
                    if (args.get_item().get_dataItem()["ExpBatType"] == "PAYROLL") {
                        Invoice = true;
                    }
                    else if (args.get_item().get_dataItem()["ExpBatType"] == "PAY_ACH_IN") {
                        Receipt = true;
                    }
                    else if (args.get_item().get_dataItem()["ExpBatType"] == "PAY_ACH") {
                        ACH = true;
                    }
                    else if (args.get_item().get_dataItem()["ExpBatType"] == "PAY_CHK") {
                        Check = true;
                    }
                }
            }

            function rgExpTimeBatch_OnGridCreated(sender, args) {
                var browserWinHeight;

                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                browserWinHeight = (browserWinHeight - 50);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.75;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
            }

            function rgExpTimeBatch_OnCommand(sender, args) {
                BindExpBatchGrid();
                args.set_cancel(true);
            }

            function BindExpBatchGrid() {
                $find("<%= rwExpTimeBatch.ClientID %>").show();
                $find("<%= ralpEDASImport.ClientID %>").show("<%= tblExpTimeBatch.ClientID %>");
                PageMethods.GetExpBatTime($find("<%= rcbECSOrg.ClientID %>").get_value(), $find("<%= rgExpTimeBatch.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetExpTimeSuccess, GetExpTimeFailure);
                return false;
            }

            function GetExpTimeSuccess(BatchList) {
                var rgExpTimeBatch = $find("<%= rgExpTimeBatch.ClientID%>").get_masterTableView();
                rgExpTimeBatch.clearSelectedItems();
                if (BatchList.length > 0) {
                    if (BatchList[0].errMsg == "SUCCESS") {
                        rgExpTimeBatch.set_dataSource(BatchList);
                        rgExpTimeBatch.dataBind();
                        rgExpTimeBatch_OnGridCreated(rgExpTimeBatch, '');
                        $find("<%= rwExpTimeBatch.ClientID %>").set_height(document.getElementById("<%= tblExpTimeBatch.ClientID %>").clientHeight + 70);
                    }
                    else {
                        alert(BatchList[0].errMsg);
                    }
                }
                else {
                    BindExpBatchEmptyGrid();
                }
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblExpTimeBatch.ClientID %>");
                return false;
            }

            function GetExpTimeFailure(result) {
                $find("<%= ralpEDASImport.ClientID %>").hide("<%= tblExpTimeBatch.ClientID %>");
                alert(result.get_message());
                return false;
            }

            function BindExpBatchEmptyGrid() {
                var rgExpTimeBatch = $find("<%= rgExpTimeBatch.ClientID %>").get_masterTableView();
                rgExpTimeBatch.clearSelectedItems();
                rgExpTimeBatch.set_virtualItemCount(0);
                rgExpTimeBatch.set_dataSource(new Array());
                rgExpTimeBatch.dataBind();
                rgExpTimeBatch_OnGridCreated($find("<%= rgExpTimeBatch.ClientID %>"), '');
                $find("<%= rwExpTimeBatch.ClientID %>").set_height(document.getElementById("<%= tblExpTimeBatch.ClientID %>").clientHeight + 70);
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
    <fieldset style="margin: 5px; padding: 5px; width: 450px;">
        <table id="tblEDASImport" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblECSOrg" runat="server" Text="ECS Organization">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbECSOrg" runat="server" Width="300px" ChangeTextOnKeyBoardNavigation="true"
                        OnClientKeyPressing="rcbECSOrg_OnClientKeyPressing" MarkFirstMatch="true" DataValueField="org_id"
                        DataTextField="name" DropDownWidth="300px" OnClientItemsRequested="rcbECSOrg_OnClientItemsRequested"
                        OnClientSelectedIndexChanged="rcbECSOrg_OnClientSelectedIndexChanged">
                        <ClientItemTemplate>
                    <tr>
                        <td>
                            #= Text #
                        </td>
                    </tr>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="EDASImport.aspx" Method="GetEDASImport">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblMandECSOrg" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvECSOrg" runat="server" ControlToValidate="rcbECSOrg"
                        Display="Dynamic" ErrorMessage="Please select Organization" ForeColor="Red" ValidationGroup="vgEDASImp">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblTimeStamp" runat="server" Text="Export Batch TimeStamp?"></asp:Label>
                </td>
                <td valign="top">
                    <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                        Width="20px" ValidationGroup="vgEDASImp" OnClientClick="return imgSearch_OnClientClick(this, '');" ToolTip="Search Export Batch TimeStamp"/>
                    <telerik:RadTextBox ID="rtbTimeStamp" runat="server" Width="275px" Text="ALL" ReadOnly="true"
                        Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblBatchType" runat="server" Text="Batch Type"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbBatchType" runat="server" ReadOnly="true" Width="300px"
                        Text="ALL" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="2" valign="top">
                    <asp:CheckBox ID="cbInvoice" runat="server" Text="Invoice?" Width="100px" Checked="true" />
                    <asp:CheckBox ID="cbReceipt" runat="server" Text="Receipt?" Width="100px" Checked="true" />
                    <asp:CheckBox ID="cbACH" runat="server" Text="ACH?" Width="100px" Checked="true" />
                    <asp:CheckBox ID="cbCheck" runat="server" Text="Check?" Width="100px" Checked="true" />
                    <asp:CheckBox ID="cbApplications" runat="server" Text="Applications?" Checked="false"
                        Style="display: none;" />
                </td>
            </tr>
            <tr>
                <td align="center" colspan="2" valign="top">
                    <telerik:RadButton ID="rbImport" runat="server" Text="Import" Width="100px" ValidationGroup="vgEDASImp"
                        AutoPostBack="false" OnClientClicking="rbImport_OnClientClicking" ToolTip="Enter value for Import">
                    </telerik:RadButton>
                    &nbsp;<telerik:RadButton ID="rbErrRep" runat="server" Text="Error Report" Width="100px"
                        ValidationGroup="vgEDASImp" AutoPostBack="false" OnClientClicking="rbErrRep_OnClientClicking" ToolTip="Enter value for Error Report">
                    </telerik:RadButton>
                    <asp:CheckBox ID="cbErrRepDet" runat="server" Text="Error Rpt Details?" Style="display: none;"
                        Checked="true" />
                    <asp:CheckBox ID="cbDispBillAppErr" runat="server" Text="Display Bill App Errors?"
                        Style="display: none;" Checked="true" />
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblCurrBatchTit" runat="server" Text="Current Batch..."></asp:Label>
                </td>
                <td style="width: 320px" valign="top">
                    <asp:Label ID="lblCurrBatch" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="2" valign="top">
                    <telerik:RadWindow ID="rwExpTimeBatch" runat="server" Behaviors="Close,Move" EnableShadow="true"
                        Modal="true" VisibleStatusbar="false" Opacity="100" Width="600px" KeepInScreenBounds="true"
                        Height="400px" AutoSize="true">
                        <ContentTemplate>
                            <table id="tblExpTimeBatch" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgExpTimeBatch" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="false"
                                            AllowSorting="true" Width="550px" Height="350px">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <ClientEvents OnRowSelected="rgExpTimeBatch_OnRowSelected" OnGridCreated="rgExpTimeBatch_OnGridCreated"
                                                    OnCommand="rgExpTimeBatch_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true">
                                                <NoRecordsTemplate>k
                                                    <center>
                                                        No records to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="ExpBatID" FilterControlAltText="Filter column column"
                                                        HeaderText="ExpBatID" UniqueName="ExpBatID" Visible="false" SortExpression="ExpBatID">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ExpBatDate" FilterControlAltText="Filter column column"
                                                        HeaderText="Batch Timestamp" UniqueName="ExpBatDate" SortExpression="ExpBatDate">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ExpBatType" FilterControlAltText="Filter column column"
                                                        HeaderText="Batch Type" UniqueName="ExpBatType" SortExpression="ExpBatType">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" Width="100px" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                                        HeaderText="Description" UniqueName="Description" SortExpression="Description">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Left" />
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
            <tr>
                <td valign="top">
                    <asp:HiddenField ID="hfBchID" runat="server" Value="" />
                    <asp:HiddenField ID="hfReportParam" runat="server" Value="" />
                    <asp:HiddenField ID="hfLogoPath" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                </td>
            </tr>
        </table>
    </fieldset>
    </form>
</body>
</html>
