<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PEOImport.aspx.vb" Inherits="ECS_Import_PEOImport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmPEOImport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPEOImport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPEOImport" runat="server">
        <script type="text/javascript">
            var bch_id, bch_err = 0, bch_count = 0, message, ecs_org_id, rtbTimeStamp, rtbBatchType, cbInvoice, cbReceipt, cbACH, cbCheck;

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
            function rgExpTimeBatch_OnCommand(sender, args) {
                BindPartyGrid();
                args.set_cancel(true);
            }

            function BindPartyGrid() {
                $find("<%= ralpPEOImport.ClientID %>").show("<%= rgExpTimeBatch.ClientID %>");
                var masterTableView = $find("<%= rgExpTimeBatch.ClientID %>").get_masterTableView();
                $find("<%= rwExpTimeBatch.ClientID %>").show();
                PageMethods.GetExpBatTime($find("<%= rcbECSOrg.ClientID %>").get_value(), masterTableView.get_sortExpressions().toString(), GetExpTimeSuccess, GetExpTimeFailure);
                return false;
            }

            function GetExpTimeSuccess(BatchList) {
                masterTableView = $find("<%= rgExpTimeBatch.ClientID%>").get_masterTableView();
                if (BatchList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(BatchList);
                    masterTableView.dataBind();
                }
                else {
                    alert(BatchList[0].ErrMsg);
                }
                $find("<%= ralpPEOImport.ClientID %>").hide("<%= rgExpTimeBatch.ClientID %>");
                return false;
            }

            function GetExpTimeFailure() {
                alert("Problem in Export Batch Timestamp. Please contact Administrator.");
            }

            function rgExpTimeBatch_OnGridCreated(sender, args) {
                sender.get_masterTableView().set_dataSource(new Array);
                sender.get_masterTableView().dataBind();
            }

            function rgExpTimeBatch_OnRowSelected(sender, args) {
                $find("<%= rtbTimeStamp.ClientID %>").set_value(args.get_item().get_dataItem()["ExpBatDate"]);
                document.getElementById("<%= hfBchID.ClientID %>").value = args.get_item().get_dataItem()["ExpBatID"];
                $find("<%= rtbBatchType.ClientID%>").set_value(args.get_item().get_dataItem()["ExpBatType"]);
                $find("<%= rwExpTimeBatch.ClientID%>").close();
                rtbTimeStamp = $find("<%= rtbTimeStamp.ClientID%>").get_value();
                bch_id = document.getElementById("<%= hfBchID.ClientID%>").value;
                if (bch_id == 0) {
                    document.getElementById("<%= hfBchID.ClientID%>").value = "";
                }
                rtbBatchType = $find("<%= rtbBatchType.ClientID%>").get_value();
            }

            function imgSearch_OnClientClick(sender) {
                ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();

                if (ecs_org_id == "") {
                    alert("Please select Organization");
                }
                else {
                    BindPartyGrid();

                }
                return false;
            }

            function rtbTimeStamp_OnBlur(sender, args) {
                ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                if (ecs_org_id == "") {
                    alert("Please select Organization");
                }
                else {
                    rtbTimeStamp = $find("<%= rtbTimeStamp.ClientID%>").get_value();
                    bch_id = document.getElementById("<%= hfBchID.ClientID%>").value;
                    rtbBatchType = $find("<%= rtbBatchType.ClientID%>").get_value();
                }
            }

            function rbImport_OnClientClicking(sender, args) {
                ecs_org_id = $find("<%= rcbECSOrg.ClientID %>").get_value();
                if (ecs_org_id == "") {
                    alert("Please select Organization");
                    return false;
                }

                rtbTimeStamp = $find("<%= rtbTimeStamp.ClientID%>").get_value();
                bch_id = document.getElementById("<%= hfBchID.ClientID%>").value;
                rtbBatchType = $find("<%= rtbBatchType.ClientID%>").get_value();
                if (document.getElementById("<%= cbInvoice.ClientID %>").checked) {
                    cbInvoice = "Y";
                }
                else {
                    cbInvoice = "N";
                }
                if (document.getElementById("<%= cbReceipt.ClientID %>").checked) {
                    cbReceipt = "Y";
                }
                else {
                    cbReceipt = "N";
                }
                if (document.getElementById("<%= cbACH.ClientID %>").checked) {
                    cbACH = "Y";
                }
                else {
                    cbACH = "N";
                }
                if (document.getElementById("<%= cbCheck.ClientID %>").checked) {
                    cbCheck = "Y";
                }
                else {
                    cbCheck = "N";
                }
                if (rtbTimeStamp == "ALL") {
                    if (bch_id != "") {
                        alert("Exp Bch ID should be null if Export Batch Name = ALL. Contact the Help Desk.");
                    }
                }
                else {
                    if (bch_id == "") {
                        alert("Exp Bch ID should be not null if Export Batch Name = ALL. Contact the help Desk.");
                    }
                }
                $find("<%= ralpPEOImport.ClientID %>").show("<%= tblPEOImport.ClientID %>");
                if (rtbBatchType == "PAYROLL") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAYROLL Batch..";
                    PageMethods.Validate_PAYROLL(ecs_org_id, rtbTimeStamp, bch_id, cbInvoice, Validate_PAYROLL_Success, Validate_PAYROLL_Failure);
                    return false;
                }
                else if (rtbBatchType == "PAY_ACH_IN") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH Batch..";
                    PageMethods.Validate_PAY_ACH_IN(ecs_org_id, rtbTimeStamp, bch_id, cbReceipt, Validate_PAY_ACH_IN_Success, Validate_PAY_ACH_IN_Failure);
                    return false;
                }
                else if (rtbBatchType == "PAY_ACH") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH_IN Batch..";
                    PageMethods.Validate_PAY_ACH(ecs_org_id, rtbTimeStamp, bch_id, cbACH, Validate_PAY_ACH_Success, Validate_PAY_ACH_Failure);
                    return false;
                }
                else if (rtbBatchType == "PAY_CHK") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_CHK Batch..";
                    PageMethods.Validate_PAY_CHK(ecs_org_id, rtbTimeStamp, bch_id, cbCheck, Validate_PAY_CHK_Success, Validate_PAY_CHK_Failure);
                    return false;
                }
                else if (rtbBatchType == "ALL") {
                    document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing ALL Batch..";
                    PageMethods.Validate_PAYROLL(ecs_org_id, rtbTimeStamp, bch_id, cbInvoice, Validate_PAYROLL_Success, Validate_PAYROLL_Failure);
                    return false;
                }
            }

            function Validate_PAYROLL_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if (rtbBatchType == "PAY_ACH_IN" || rtbBatchType == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH Batch..";
                            PageMethods.Validate_PAY_ACH_IN(ecs_org_id, rtbTimeStamp, bch_id, cbReceipt, Validate_PAY_ACH_IN_Success, Validate_PAY_ACH_IN_Failure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                                return false;
                            }
                        }
                    }
                    else {
                        alert(result[0]);
                        $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_PAYROLL_Failure() {
                alert("Problem in importing PAYROLL Batch. Please contact Administrator.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function Validate_PAY_ACH_IN_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if (rtbBatchType == "PAY_ACH" || rtbBatchType == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_ACH_IN Batch..";
                            PageMethods.Validate_PAY_ACH(ecs_org_id, rtbTimeStamp, bch_id, cbACH, Validate_PAY_ACH_Success, Validate_PAY_ACH_Failure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                                return false;
                            }
                        }
                    }
                    else {
                        alert(result[0]);
                        $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_PAY_ACH_IN_Failure() {
                alert("Problem in importing PAY_ACH_IN Batch. Please contact Administrator.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function Validate_PAY_ACH_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_count + parseInt(result[2]);
                        if (rtbBatchType == "PAY_CHK" || rtbBatchType == "ALL") {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "Processing PAY_CHK Batch..";
                            PageMethods.Validate_PAY_CHK(ecs_org_id, rtbTimeStamp, bch_id, cbCheck, Validate_PAY_CHK_Success, Validate_PAY_CHK_Failure);
                            return false;
                        }

                        else {
                            if (bch_err > 0) {
                                $document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                                return false;
                            }
                        }
                    }
                    else {
                        alert(result[0]);
                        $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_PAY_ACH_Failure() {
                alert("Problem in importing PAY_ACH. Please contact Administrator.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function Validate_PAY_CHK_Success(result) {
                if (result.length > 0) {
                    if (result[0] == "SUCCESS") {
                        bch_err = bch_err + parseInt(result[1]);
                        bch_count = bch_err + parseInt(result[2]);
                        if (bch_err > 0) {
                            document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batches processed.. of which " + bch_err + " had at least one error in it. You might wish to run the Errors Report to view these errors.";
                            $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                            return false;
                        }
                    }
                    else {
                        alert(result[0]);
                        $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                    }
                }
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = bch_count + " batch(es) successfully imported. ";
                $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                $find("rtbTimeStamp").set_value("ALL");
                $find("rtbBatchType").set_value("ALL");
            }

            function Validate_PAY_CHK_Failure() {
                alert("Problem in importing PAY_CHK. Please contact Administrator.");
                document.getElementById("<%= lblCurrBatch.ClientID%>").innerHTML = "";
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            function Showalert() {
                alert(document.getElementById("<%= hfExceptionMess.ClientID %>").value);
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value())
                    }
                }
               }

            function rbErrRep_OnClientClicking(sender, args) {
                if ($find("<%= rcbECSOrg.ClientID %>").get_value() == null) {
                       ValidatorEnable(rfvECSOrg, true);
                       args.set_cancel(true);
                   }
                   else {
                       $find("<%= ralpPEOImport.ClientID %>").show("<%= tblPEOImport.ClientID %>");
                       var rdfparam = "+P_P_ECS_ORG_ID=" + $find("<% =rcbECSOrg.ClientID%>").get_value() + "+P_P_ECS_EXP_BCH_ID=" + document.getElementById("<%=hfBchID.ClientID%>").value;
                       var trdxparam = "+P_ECS_ORG_ID=" + $find("<%=rcbECSOrg.ClientID%>").get_value() + "+P_ECS_EXP_BCH_ID=" + document.getElementById("<%=hfBchID.ClientID%>").value + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value; 
                       if (document.getElementById("<%= cbErrRepDet.ClientID %>").checked == true) {
                           rdfparam = rdfparam + "+P_P_DETAIL_FLAG=Y";
                           trdxparam = trdxparam + "+P_DETAIL_FLAG=Y";
                       }
                       if (document.getElementById("<%=cbDispBillAppErr.ClientID %>").checked == true) {
                           rdfparam = rdfparam + "+P_P_BILL_APP_ERRORS=Y";
                           trdxparam = trdxparam + "+P_BILL_APP_ERRORS=Y";
                       }
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                           var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                           var i;
                           for (i = 0; i < radioLength; i++) {
                               if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                   if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                       PageMethods.RunPEOImportReport(trdxparam, RunReportSuccess, RunReportFailure);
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
                               PageMethods.RunPEOImportReport(trdxparam, RunReportSuccess, RunReportFailure);
                               // To call new trdx report via webservice call
                           }
                       }
                   }
                   args.set_cancel(true);
               }

                 function RunReportSuccess(retval) {
                     if (retval.split("|")[0] == "SUCCESS") {
                         document.getElementById("<%=hfparam.ClientID%>").value = retval.split("|")[1];
                         $find("<%=rbFile.ClientID %>").click();
                     }
                     else {
                         $find("<%= ralpPEOImport.ClientID %>").hide("<%= tblPEOImport.ClientID %>");
                         alert(retval.split("|")[1]);
                         return false;
                     }
                     $find("<%=ralpPEOImport.ClientID %>").hide("<%=tblPEOImport.ClientID %>");
                 } 
             function RunReportFailure(retval) {
                 $find("<%=ralpPEOImport.ClientID %>").hide("<%=tblPEOImport.ClientID %>");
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
    <table id="tblPEOImport" runat="server" cellpadding="2" cellspacing="2" style="border-right: #cbdff2 2px solid;
        border-top: #cbdff2 2px solid; border-left: #cbdff2 2px solid; border-bottom: #cbdff2 2px solid;">
        <tr>
            <td>
                <asp:Label ID="lblECSOrg" runat="server" Text="ECS Organization">
                </asp:Label>
            </td>
            <td>
                <telerik:RadComboBox ID="rcbECSOrg" runat="server" Width="300px" DataSourceID="sdsECSOrganizations"
                    DataValueField="ORG_ID" DataTextField="NAME" MarkFirstMatch="true" Filter="StartsWith"
                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                    DropDownWidth="300px">
                </telerik:RadComboBox>
                <asp:Label ID="lblMandECSOrg" runat="server" Text="*" ForeColor="Red"></asp:Label>
                <br />
                <asp:RequiredFieldValidator ID="rfvECSOrg" runat="server" ControlToValidate="rcbECSOrg"
                    Font-Size="10pt" Display="Dynamic" ErrorMessage="Please select Organization"
                    ForeColor="Red" ValidationGroup="vgEDASImp">
                </asp:RequiredFieldValidator>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblTimeStamp" runat="server" Text="Export Batch TimeStamp"></asp:Label>
            </td>
            <td>
                <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                    Width="20px" ValidationGroup="vgEDASImp" OnClientClick="return imgSearch_OnClientClick(this, '');" />
                <telerik:RadTextBox ID="rtbTimeStamp" runat="server" Width="275px" Text="ALL" ReadOnly="true"
                    Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                    onkeydown="PreventBackSpaceTemp(this, event);">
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
            <td colspan="2">
                <asp:CheckBox ID="cbInvoice" runat="server" Text="Invoice?" Width="100px" Checked="true" />
                <asp:CheckBox ID="cbReceipt" runat="server" Text="Receipt?" Width="100px" Checked="true" />
                <asp:CheckBox ID="cbACH" runat="server" Text="ACH?" Width="100px" Checked="true" />
                <asp:CheckBox ID="cbCheck" runat="server" Text="Check?" Width="100px" Checked="true" />
                <asp:CheckBox ID="cbApplications" runat="server" Text="Applications?" Checked="false"
                    Style="display: none;" />
                <asp:CheckBox ID="cbErrRepDet" runat="server" Text="Error Rpt Details?" Style="display: none;"
                    Checked="true" />
                <asp:CheckBox ID="cbDispBillAppErr" runat="server" Text="Display Bill App Errors?"
                    Style="display: none;" Checked="true" />
            </td>
        </tr>
        <tr>
            <td align="center" colspan="2">
                <telerik:RadButton ID="rbImport" runat="server" Text="Import" Width="100px" ValidationGroup="vgEDASImp"
                    AutoPostBack="false" OnClientClicking="rbImport_OnClientClicking">
                </telerik:RadButton>
               <telerik:RadButton ID="rbErrRep" runat="server" Text="Error Report" Width="100px" OnClientClicking="rbErrRep_OnClientClicking"
                    ValidationGroup="vgEDASImp"  AutoPostBack="false">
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
        <tr>
            <td colspan="2">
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
                                                    <ItemStyle VerticalAlign="Top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ExpBatType" FilterControlAltText="Filter column column"
                                                    HeaderText="Batch Type" UniqueName="ExpBatType" SortExpression="ExpBatType">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                                    HeaderText="Description" UniqueName="Description" SortExpression="Description">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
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
        <tr>
            <td colspan="2">
                <asp:SqlDataSource ID="sdsECSOrganizations" runat="server" ProviderName="Oracle.DataAccess.Client"
                    SelectCommand="SELECT name,
                              org_id
                   FROM
                          ecs_organizations"></asp:SqlDataSource>
                <asp:HiddenField ID="hfBchID" runat="server" Value="" />
                <asp:HiddenField ID="hfExceptionMess" runat="server" />
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                <asp:HiddenField ID="hfparam" runat="server" />
                <asp:HiddenField ID="hfLogoPath" runat="server" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                 </telerik:RadButton>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
