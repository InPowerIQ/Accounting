<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ECSImport.aspx.vb" Inherits="ECS_Import_ECSImport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmECSImport" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpECSImport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmECSImport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbECSImport" runat="server">
            <script type="text/javascript">
                var org_id, exp_bch_date, exp_bch_id;
                var pageMethodCount = 0;
                var errCount = 0, bchCount = 0;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rcbECSOrg.ClientID %>").get_inputDomElement().focus();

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

                function rgExpTimBat_OnGridCreated(sender, args) {
                    sender.get_masterTableView().set_dataSource(new Array);
                    sender.get_masterTableView().dataBind();
                }

                function rgExpTimBat_OnRowSelected(sender, args) {
                    sender.get_masterTableView().deselectItem(args.get_itemIndexHierarchical());
                    document.getElementById("<%= cbBills.ClientID %>").checked = false;
                    document.getElementById("<%= cbReceipts.ClientID %>").checked = false;
                    document.getElementById("<%= cbApplications.ClientID %>").checked = false;
                    document.getElementById("<%= cbAPInvoices.ClientID %>").checked = false;
                    document.getElementById("<%= cbBillsReconcilation.ClientID %>").checked = false;
                    document.getElementById("<%= cbFlex.ClientID %>").checked = false;
                    // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                    <%-- document.getElementById("<%= cbASO.ClientID %>").checked = false;--%>
                    document.getElementById("<%= cbCobraReceipts.ClientID %>").checked = false;
                    // Added by Kumar on 11-09-2016
                    document.getElementById("<%= cbPMInvoices.ClientID %>").checked = false;
                    $find("<%= rtbExpTimBat.ClientID %>").set_value(args.get_item().get_dataItem()["ExpBatDate"]);
                    document.getElementById("<%= hfBchID.ClientID %>").value = args.get_item().get_dataItem()["ExpBatID"];
                    document.getElementById("<%= hfExpTimBat.ClientID %>").value = args.get_item().get_dataItem()["ExpBatDate"];
                    $find("<%= rtbBchType.ClientID %>").set_value(args.get_item().get_dataItem()["ExpBatType"]);
                    $find("<%= rwExpTimBat.ClientID %>").close();

                    if (args.get_item().get_dataItem()["ExpBatType"] == "ALL") {
                        document.getElementById("<%= cbBills.ClientID %>").disabled = false;
                        document.getElementById("<%= cbReceipts.ClientID %>").disabled = false;
                        document.getElementById("<%= cbApplications.ClientID %>").disabled = false;
                        document.getElementById("<%= cbAPInvoices.ClientID %>").disabled = false;
                        document.getElementById("<%= cbBillsReconcilation.ClientID %>").disabled = false;
                        document.getElementById("<%= cbFlex.ClientID %>").disabled = false;
                        // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                        <%--//document.getElementById("<%= cbASO.ClientID %>").disabled = false;--%>
                        document.getElementById("<%= cbCobraReceipts.ClientID %>").disabled = false;
                        // Added by Kumar on 11-09-2016
                        document.getElementById("<%= cbPMInvoices.ClientID %>").disabled = false;

                        document.getElementById("<%= cbBills.ClientID %>").checked = true;
                        document.getElementById("<%= cbReceipts.ClientID %>").checked = true;
                        document.getElementById("<%= cbApplications.ClientID %>").checked = true;
                        document.getElementById("<%= cbCobraReceipts.ClientID %>").checked = true;
                    }
                    else {
                        if (args.get_item().get_dataItem()["ExpBatType"] == "BILL") {
                            document.getElementById("<%= cbBills.ClientID %>").disabled = false;
                            document.getElementById("<%= cbBills.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbBills.ClientID %>").disabled = true;
                        if (args.get_item().get_dataItem()["ExpBatType"] == "RECEIPT") {
                            document.getElementById("<%= cbReceipts.ClientID %>").disabled = false;
                            document.getElementById("<%= cbReceipts.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbReceipts.ClientID %>").disabled = true;
                        if (args.get_item().get_dataItem()["ExpBatType"] == "BILL_APP") {
                            document.getElementById("<%= cbApplications.ClientID %>").disabled = false;
                            document.getElementById("<%= cbApplications.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbApplications.ClientID %>").disabled = true;
                        if (args.get_item().get_dataItem()["ExpBatType"] == "AP_INV") {
                            document.getElementById("<%= cbAPInvoices.ClientID %>").disabled = false;
                            document.getElementById("<%= cbAPInvoices.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbAPInvoices.ClientID %>").disabled = true;
                        if (args.get_item().get_dataItem()["ExpBatType"] == "BILL_RECON") {
                            document.getElementById("<%= cbBillsReconcilation.ClientID %>").disabled = false;
                            document.getElementById("<%= cbBillsReconcilation.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbBillsReconcilation.ClientID %>").disabled = true;
                        if (args.get_item().get_dataItem()["ExpBatType"] == "FLEX_RCP") {
                            document.getElementById("<%= cbFlex.ClientID %>").disabled = false;
                            document.getElementById("<%= cbFlex.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbFlex.ClientID %>").disabled = true;
                         // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                        <%--if (args.get_item().get_dataItem()["ExpBatType"] == "EDAS") {
                            document.getElementById("<%= cbASO.ClientID %>").disabled = false;
                            document.getElementById("<%= cbASO.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbASO.ClientID %>").disabled = true;--%>
                        if (args.get_item().get_dataItem()["ExpBatType"] == "COBRA_RCP") {
                            document.getElementById("<%= cbCobraReceipts.ClientID %>").disabled = false;
                            document.getElementById("<%= cbCobraReceipts.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbCobraReceipts.ClientID %>").disabled = true;
                        // Added by Kumar on 11-09-2016 for PM Invoices
                        if (args.get_item().get_dataItem()["ExpBatType"] == "PM_INVOICE"
                                || args.get_item().get_dataItem()["ExpBatType"] == "PM_INV_PAY"
                                || args.get_item().get_dataItem()["ExpBatType"] == "PM_INV_APP") {
                            document.getElementById("<%= cbPMInvoices.ClientID %>").disabled = false;
                            document.getElementById("<%= cbPMInvoices.ClientID %>").checked = true;
                        }
                        else
                            document.getElementById("<%= cbPMInvoices.ClientID %>").disabled = true;
                    }
                }

                function CallPageMethod() {
                    pageMethodCount++;
                    switch (pageMethodCount) {
                        case 1:
                            if (document.getElementById("<%= cbBills.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Bills...");
                                PageMethods.ExportBills(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbBills.ClientID %>").checked, ExportBillsSuccess, ExportBillsFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        case 2:
                            if (document.getElementById("<%= cbReceipts.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Receipts...");
                                PageMethods.ExportReceipts(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbReceipts.ClientID %>").checked, ExportReceiptsSuccess, ExportReceiptsFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        case 3:
                            if (document.getElementById("<%= cbApplications.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Bill Applications...");
                                PageMethods.ExportBillApp(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbApplications.ClientID %>").checked, ExportBillAppSuccess, ExportBillAppFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        case 4:
                            if (document.getElementById("<%= cbAPInvoices.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing AP Invoices...");
                                PageMethods.ExportAPInvoices(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbAPInvoices.ClientID %>").checked, ExportAPInvoicesSuccess, ExportAPInvoicesFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        case 5:
                            if (document.getElementById("<%= cbBillsReconcilation.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Bill Reconcilations...");
                                PageMethods.ExportBillRecon(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbBillsReconcilation.ClientID %>").checked, ExportBillReconSuccess, ExportBillReconFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        case 6:
                            if (document.getElementById("<%= cbFlex.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Flex Receipts...");
                                PageMethods.ExportFlexRcp(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbFlex.ClientID %>").checked, ExportFlexRcpSuccess, ExportFlexRcpFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                        <%--case 7:
                            if (document.getElementById("<%= cbASO.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing ASO...");
                                PageMethods.ExportASO(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbASO.ClientID %>").checked, ExportASOSuccess, ExportASOFailure);
                            }
                            else
                                CallPageMethod();
                            break;--%>
                        // Changed case 8 to case 7 by Muthukaalai G on 06-Feb-2019  
                        case 7:
                            if (document.getElementById("<%= cbCobraReceipts.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing Cobra Receipts...");
                                PageMethods.ExportCobraRcp(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbCobraReceipts.ClientID %>").checked, ExportCobraRcpSuccess, ExportCobraRcpFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        // Changed case 9 to case 8 by Muthukaalai G on 06-Feb-2019
                        // Added case 9 by Kumar on 10-31-2016 for Invoices                                     
                        case 8:
                            if (document.getElementById("<%= cbPMInvoices.ClientID %>").checked) {
                                $find("<%= rtbCurrBatch.ClientID %>").set_value("Importing PM Invoices...");
                                PageMethods.ImportPMInvoices(org_id, exp_bch_date, exp_bch_id, document.getElementById("<%= cbPMInvoices.ClientID %>").checked, ImportPMInvoicesSuccess, ImportPMInvoicesFailure);
                            }
                            else
                                CallPageMethod();
                            break;
                        // Changed case 10 to case 9 by Muthukaalai G on 06-Feb-2019
                        // Changed case 9 to case 10 due to addition of Invoice by Kumar on 10-31-2016                                     
                        case 9:
                            if (errCount > 0) {
                                $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                                alert(bchCount + " batches processed.. of which " + errCount + " had at least one error in it. You might wish to run the Error Report to view these errors");
                                $find("<%= rtbCurrBatch.ClientID %>").set_value(bchCount + " batches processed.. of which " + errCount + " had at least one error in it.");
                            }
                            else
                                $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                                $find("<%= rtbCurrBatch.ClientID %>").set_value(bchCount + " batches processed..");
                            pageMethodCount = 0;
                            errCount = 0;
                            bchCount = 0;
                    }
                }

                function imgSrch_OnClientClick(sender, args) {
                    var masterTableView = $find("<%= rgExpTimBat.ClientID %>").get_masterTableView();
                    var ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                    if (ecs_org_id == "")
                        alert("please select organization");
                    else {
                        $find("<%= rwExpTimBat.ClientID %>").show();
                        $find("<%= ralpECSImport.ClientID %>").show("<%= tblExpTimBat.ClientID %>");
                        PageMethods.GetExpBatTime($find("<%= rcbECSOrg.ClientID %>").get_value(), masterTableView.get_sortExpressions().toString(), GetExpBatTimeSuccess, GetExpBatTimeFailure);
                    }
                    return false;
                }

                function GetExpBatTimeSuccess(BatchList) {
                    var masterTableView = $find("<%= rgExpTimBat.ClientID %>").get_masterTableView();
                    if (BatchList[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_dataSource(BatchList);
                        masterTableView.dataBind();
                        $find("<%= rwExpTimBat.ClientID %>").set_height(document.getElementById("<%= tblExpTimBat.ClientID %>").clientHeight + 50);
                        $find("<%= ralpECSImport.ClientID %>").hide("<%= tblExpTimBat.ClientID %>");
                    }
                    else
                        alert(BatchList[0].ErrMsg);
                }

                function GetExpBatTimeFailure() {
                    alert("Problem in Retrieving batches. Please contact Administrator.");
                }

                function rgExpTimBat_OnCommand(sender, args) {
                    args.set_cancel(true);
                    $find("<%= ralpECSImport.ClientID %>").show("<%= tblExpTimBat.ClientID %>");
                    var masterTableView = $find("<%= rgExpTimBat.ClientID%>").get_masterTableView();
                    PageMethods.GetExpBatTime($find("<%= rcbECSOrg.ClientID %>").get_value(), masterTableView.get_sortExpressions().toString(), GetExpBatTimeSuccess, GetExpBatTimeFailure);
                }

                function rcbECSOrg_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= cbBills.ClientID %>").checked = true;
                        document.getElementById("<%= cbReceipts.ClientID %>").checked = true;
                        document.getElementById("<%= cbApplications.ClientID %>").checked = true;
                        document.getElementById("<%= cbAPInvoices.ClientID %>").checked = false;
                        document.getElementById("<%= cbBillsReconcilation.ClientID %>").checked = false;
                        document.getElementById("<%= cbFlex.ClientID %>").checked = false;
                        // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                        <%-- //document.getElementById("<%= cbASO.ClientID %>").checked = false;--%>
                        // Added by Kumar on 11-09-2016
                        document.getElementById("<%= cbPMInvoices.ClientID %>").checked = false;
                    }
                }

            function rbIntPreChkHidden_OnClientClicked(sender, args) {
                    $find("<%=ralpECSImport.ClientID %>").show("<%=tblECSImport.ClientID %>");
                    var rdfparam = "+p_p_ecs_org_id=" + $find("<%=rcbECSOrg.ClientID %>").get_value();
                    var trdxparam = "+P_ECS_ORG_ID=" + $find("<%=rcbECSOrg.ClientID %>").get_value() + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;                    
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunECSImport(trdxparam, PreCheckReportSuccess, PreCheckReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsAccounting.GetReportFileName("ecs_interface_check", "PDF", rdfparam, PreCheckReportSuccess, PreCheckReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsAccounting.GetReportFileName("ecs_interface_check", "PDF", rdfparam, PreCheckReportSuccess, PreCheckReportFailure);
                        }
                        else {
                            PageMethods.RunECSImport(trdxparam, PreCheckReportSuccess, PreCheckReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                   }
                                

                function PreCheckReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                }


                function PreCheckReportFailure(retval) {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert(retval.get_message());
                }

                function rbErrRepHidden_OnClientClicked(sender, args) {
                   var errorFlag, rdfparam, trdxparam;
                    $find("<%=ralpECSImport.ClientID %>").show("<%=tblECSImport.ClientID %>");
                    rdfparam = "+p_p_ecs_org_id=" + $find("<%=rcbECSOrg.ClientID %>").get_value() + "+p_p_detail_flag=Y";
                    trdxparam = "+P_ECS_ORG_ID=" + $find("<%=rcbECSOrg.ClientID %>").get_value()+ "+P_DETAIL_FLAG=Y" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                    if (document.getElementById("<%=hfBchID.ClientID %>").value == "") {
                        rdfparam = rdfparam + "+p_p_ecs_exp_bch_id=";
                        trdxparam = trdxparam + "+P_ECS_EXP_BCH_ID=";
                    }
                    else {
                        rdfparam = rdfparam + "+p_p_ecs_exp_bch_id=" + document.getElementById("<%=hfBchID.ClientID %>").value;
                        trdxparam = trdxparam + "+P_ECS_EXP_BCH_ID=" + document.getElementById("<%=hfBchID.ClientID %>").value;
                    }
                    errorFlag = (document.getElementById("<%= cbShowError.ClientID %>").checked == true) ? "Y" : "N";
                    rdfparam = rdfparam + "+p_p_bill_app_errors=" + errorFlag;
                    trdxparam = trdxparam + "+P_BILL_APP_ERRORS=" + errorFlag;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunECSImportReport(trdxparam, ErrReportSuccess, ErrReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsAccounting.GetReportFileName("ecs_err_rpt", "PDF", rdfparam, ErrReportSuccess, ErrReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsAccounting.GetReportFileName("ecs_err_rpt", "PDF", rdfparam, ErrReportSuccess, ErrReportFailure);
                        }
                        else {
                            PageMethods.RunECSImportReport(trdxparam, ErrReportSuccess, ErrReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                }
                    


                function ErrReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                }

                function ErrReportFailure(retval) {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert(retval.get_message());
                }

                function rbImport_OnClientClicked(sender, args) {
                    $find("<%=ralpECSImport.ClientID %>").show("<%=tblECSImport.ClientID %>");
                    org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                    exp_bch_date = $find("<%= rtbExpTimBat.ClientID %>").get_value();
                    exp_bch_id = document.getElementById("<%= hfBchID.ClientID %>").value;
                    $find("<%= rtbCurrBatch.ClientID %>").set_value("Finding batches to import.");
                    CallPageMethod();

                }

                function ImportSuccess(retval) {
                    if (retval == "SUCCESS") {
                        alert("Batch imported successfully");
                    }
                    else {
                        alert(retval);
                    }
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                }

                function ImportFailure(retval) {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert(retval.get_message());
                }

                function ExportBillsSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportBillsFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Bills. Please contact Administrator.");
                }

                function ExportReceiptsSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportReceiptsFailure() {

                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Receipts. Please contact Administrator.");
                }

                function ExportBillAppSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportBillAppFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Bill Applications. Please contact Administrator.");
                }

                function ExportAPInvoicesSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportAPInvoicesFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing AP Invoices. Please contact Administrator.");
                }

                function ExportBillReconSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportBillReconFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Bill Reconcilations. Please contact Administrator.");
                }

                function ExportFlexRcpSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportFlexRcpFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Flex Receipts. Please contact Administrator.");
                }
                 // Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option
                <%--function ExportASOSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportASOFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing ASO. Please contact Administrator.");
                }--%>

                function ExportCobraRcpSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ExportCobraRcpFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing Cobra Receipts. Please contact Administrator.");
                }

                // Added by Kumar on 11-09-2016 for Page Method - ImportPMInvoices events
                function ImportPMInvoicesSuccess(retVal) {
                    if (retVal == "Session Expired") {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert("Session Expired");
                        return false;
                    }
                    retVal = retVal.split("||");
                    if (retVal[0].indexOf("ERRSHOWALERT") != -1) {
                        $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                        alert(retVal[1]);
                        $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[1]);
                        pageMethodCount = 0;
                    }
                    else {
                        if (retVal[0].indexOf("Error") != -1)
                            $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                            alert(retVal[0]);
                        if (retVal[2] == 0 && retVal[1] > 0)
                            $find("<%= rtbCurrBatch.ClientID %>").set_value(retVal[0]);
                        bchCount = parseInt(bchCount) + parseInt(retVal[1]);
                        errCount = parseInt(errCount) + parseInt(retVal[2]);
                        CallPageMethod();
                    }
                }

                function ImportPMInvoicesFailure() {
                    $find("<%=ralpECSImport.ClientID %>").hide("<%=tblECSImport.ClientID %>");
                    alert("Problem while importing PM Invoices. Please contact Administrator.");
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().KeyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_text(sender.get_highlightedItem().get_text());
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
        <table id="tblECSImport" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
            border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblECSOrg" runat="server" Text="ECS Organization:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbECSOrg" runat="server" DataSourceID="sdsECSOrg" DataTextField="NAME"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                    DataValueField="ORG_ID" EmptyMessage="Select" Width="200px" OnClientSelectedIndexChanged="rcbECSOrg_OnClientSelectedIndexChanged">
                                </telerik:RadComboBox>
                            </td>
                            <td style="padding-left: 10px;">
                                <asp:Label ID="lblExpBatTim" runat="server" Text="Export Batch Timestamp:"></asp:Label>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                    Width="20px" OnClientClick="return imgSrch_OnClientClick(this, '');" ToolTip="Search Export Batch Timestamp" />
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbExpTimBat" runat="server" Enabled="false" Text="ALL">
                                </telerik:RadTextBox>
                            </td>
                            <td style="padding-left: 10px;">
                                <asp:Label ID="lblBatTyp" runat="server" Text="Batch Type:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbBchType" runat="server" Enabled="false" Text="ALL">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbBills" runat="server" Text="Bills?" Checked="true" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbReceipts" runat="server" Text="Receipts" Checked="true" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbApplications" runat="server" Text="Applications?" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbAPInvoices" runat="server" Text="AP Invoices?" Checked="false" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbBillsReconcilation" runat="server" Text="Bills Reconcilation?"
                                    Checked="true" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbFlex" runat="server" Text="Flex?" Checked="true" />
                            </td>
                            <%--Commented by Muthukaalai G On 06-Feb-2019 - To turn off ASO Import option--%>
                            <%--<td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbASO" runat="server" Text="ASO?" Checked="true" />
                            </td>--%>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbCobraReceipts" runat="server" Text="Cobra Receipts" Checked="true" />
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbPMInvoices" runat="server" Text="PM Invoices" Checked="true" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbIntPreChk" runat="server" Text="Interface Pre-Check" Width="150px"
                                    OnClientClicked="rbIntPreChkHidden_OnClientClicked" AutoPostBack="false" ToolTip="Interface Pre-Check">
                                </telerik:RadButton>
                            </td>
                            <td style="padding-left: 30px;">
                                <telerik:RadButton ID="rbImport" runat="server" Text="Import" Width="150px" OnClientClicked="rbImport_OnClientClicked"
                                    AutoPostBack="false" ToolTip="Import">
                                </telerik:RadButton>
                            </td>
                            <td style="padding-left: 30px;">
                                <telerik:RadButton ID="rbErrRep" runat="server" Text="Error Report" Width="150px"
                                    OnClientClicked="rbErrRepHidden_OnClientClicked" AutoPostBack="false" ToolTip="Error Report">
                                </telerik:RadButton>
                            </td>
                            <td style="padding-left: 30px;">
                                <asp:CheckBox ID="cbShowError" runat="server" Text="Show Bill Application Errors?"
                                    Checked="true" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblCurrBatch" runat="server" Text="Current Batch:"></asp:Label>
                    <telerik:RadTextBox ID="rtbCurrBatch" runat="server" Width="400px" ReadOnly="true">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwExpTimBat" runat="server" Behaviors="Close,Move" EnableShadow="true"
                        Modal="true" VisibleStatusbar="false" Opacity="100" Width="505px">
                        <ContentTemplate>
                            <table id="tblExpTimBat" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgExpTimBat" runat="server" AutoGenerateColumns="false" Width="100%"
                                            AllowSorting="true" AllowMultiRowSelection="false">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnRowSelected="rgExpTimBat_OnRowSelected" OnGridCreated="rgExpTimBat_OnGridCreated"
                                                    OnCommand="rgExpTimBat_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView>
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn>
                                                        <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="ExpBatID" FilterControlAltText="Filter column column"
                                                        HeaderText="ExpBatID" UniqueName="ExpBatID" Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ExpBatDate" FilterControlAltText="Filter column column"
                                                        HeaderText="Batch Timestamp" UniqueName="ExpBatDate" SortExpression="exp_bch_date">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ExpBatType" FilterControlAltText="Filter column column"
                                                        HeaderText="Batch Type" UniqueName="ExpBatType" SortExpression="exp_bch_type">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                                        HeaderText="Description" UniqueName="Description" SortExpression="description">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" />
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
        <telerik:RadButton ID="rbIntPreChkHidden" runat="server" Style="display: none">
        </telerik:RadButton>
        <telerik:RadButton ID="rbErrRepHidden" runat="server" Style="display: none">
        </telerik:RadButton>
         <asp:SqlDataSource ID="sdsECSOrg" runat="server" ProviderName="Oracle.DataAccess.Client"
            SelectCommand="SELECT  name
                                     ,org_id 
                                FROM 
                                    ecs_organizations
                                WHERE
                                    interface_org_id = :P_ORG_ID">
            <SelectParameters>
                <asp:SessionParameter SessionField="OrgID" Name=":P_ORG_ID"/>
            </SelectParameters>
        </asp:SqlDataSource>       
        <asp:HiddenField ID="hfBchID" runat="server" Value="" />
        <asp:HiddenField ID="hfExpTimBat" runat="server" Value="" />
        <asp:HiddenField ID="hfparam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
