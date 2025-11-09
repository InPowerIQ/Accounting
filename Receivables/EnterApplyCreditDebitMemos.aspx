<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EnterApplyCreditDebitMemos.aspx.vb"
    Inherits="Receivables_EnterApplyCreditDebitMemos" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartyDetails.ascx" TagName="ucPartyDetails" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        div.RadGrid .rgSelectedRow {
            background-color: rgb(151, 184, 232) !important;
        }

        .RadInput, .RadInputMgr {
            vertical-align: top !important;
        }

        #rgBillDetails .rgBatchCurrent {
            vertical-align: top !important;
        }

        #rgPayments .rgBatchCurrent {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="fmEnterApplyCreditDebit" runat="server">
        <div>
            <telerik:RadWindowManager ID="rwmEnterApplyCreditDebit"
                runat="server" EnableShadow="true">
            </telerik:RadWindowManager>
            <telerik:RadAjaxLoadingPanel ID="ralpEnterApplyCreditDebit" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmEnterApplyCreditDebit" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramEnterApplyCreditDebit" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnRebind">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEnterApplyCreditDebit" LoadingPanelID="ralpEnterApplyCreditDebit" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEnterApplyCreditDebit">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEnterApplyCreditDebit" LoadingPanelID="ralpEnterApplyCreditDebit" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbReportGrouping" runat="server">
                <script language="javascript" type="text/javascript">
                    var rdpDateBilled = "", rdpGLDate = "", dateFlag = "Y", GLDateFlag = "Y", GLSelectedDate = "", GLOldDate = "";
                    var currEditRow, rtbAccNumSearch, rtbAccIDSearch, rtbAccountNameSearch, invMemoFlag, billBalance;
                    var repGrpRowCnt = 0;
                    var grpUsgGridMode = "", valIndex, openPayIndex, valPayIndex, openIndex, valSuccFlag = "Y", valSuccPayFlag = "Y", currEditPayRow;
                    var rtbBill, imgDelete, lblDateBilled, lblDateDue, lblPONum, lblBillMemo, lblOpenAmount, rtbBilID, editMode, rntAmount, rowIndex, sumAmount = 0;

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

                    function ucPartyDetailsReturn(ptyID, accID, accNum, accName) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = ptyID;
                        document.getElementById("<%= hfPtyAccID.ClientID %>").value = accID;
                        document.getElementById("<%= hfPtyAccNum.ClientID %>").value = accNum;
                        document.getElementById("<%= hfPtyAccName.ClientID %>").value = accName;
                        document.getElementById("<%=btnRebind.ClientID %>").click();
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

                    function imgAddBillRow_OnClientClick(sender) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        }
                    }

                    function imgInvoiceFind_OnClientClick(sender) {
                        invMemoFlag = "Y";
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        } else {
                            $find("<%= rtbInvNumber.ClientID %>").set_value("");
                            $find("<%= rdpBilledDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rdpDueDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rdpDateGL.ClientID %>").set_selectedDate(null);
                            $find("<%= rgInvoiceList.ClientID %>").clearSelectedItems();
                            $find("<%= rwInvoiceList.ClientID %>").show();
                            $find("<%= rwInvoiceList.ClientID %>").set_title("Vendor Memos");
                            BindInvListGrid();
                            return false;
                        }
                    }

                    function imgNextRec_OnClientClick(sender) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        } else {
                            var intVal = 0;
                            intVal = document.getElementById('<%= hfRowNum.ClientID %>').value;
                            repGrpRowCnt = ++intVal;
                            document.getElementById('<%= hfRowNum.ClientID %>').value = repGrpRowCnt;
                        }
                    }

                    function imgPrevRec_OnClientClick(sender) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        } else {
                            var intVal = 0;
                            intVal = document.getElementById('<%= hfRowNum.ClientID %>').value;
                            repGrpRowCnt = intVal - 1;
                            document.getElementById('<%= hfRowNum.ClientID %>').value = repGrpRowCnt;
                        }
                    }

                    function rgBills_OnCommand(sender, args) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgBills")) {
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgInvoiceList_OnCommand(sender, args) {
                        BindInvListGrid();
                        args.set_cancel(true);
                    }

                    function rgInvoiceList_OnRowSelected(sender, args) {
                        $find("<%= rwInvoiceList.ClientID %>").close();
                        valSuccFlag = "Y";
                        if (invMemoFlag == "Y") {
                            document.getElementById("<%= hfRowNum.ClientID %>").value = args.get_item().get_dataItem()["RNUM"] - 1;
                            $find("<%= rgBills.ClientID %>").get_masterTableView().rebind();
                        }
                        else {
                            if ($find("<%= rgPayments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null)
                                $find("<%= rgPayments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditPayRow);
                            var firstPayIndex = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                            imgDelete.style.display = "";
                            $find(rtbBill.get_id()).set_value(args.get_item().get_dataItem()["InvNum"]);
                            var PONum, Memo;
                            if (args.get_item().get_dataItem()["PONum"] != null)
                                PONum = args.get_item().get_dataItem()["PONum"];
                            else
                                PONum = "";
                            if (args.get_item().get_dataItem()["Memo"] != null)
                                Memo = args.get_item().get_dataItem()["Memo"];
                            else
                                Memo = "";
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openPayIndex) - parseInt(firstPayIndex)].get_element().cells[3].textContent = numberFormat(args.get_item().get_dataItem()["Balance"]);
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openPayIndex) - parseInt(firstPayIndex)].get_element().cells[7].textContent = new Date(args.get_item().get_dataItem()["DateBilled"]).format("MM/dd/yy");
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openPayIndex) - parseInt(firstPayIndex)].get_element().cells[8].textContent = new Date(args.get_item().get_dataItem()["DateDue"]).format("MM/dd/yy");
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openPayIndex) - parseInt(firstPayIndex)].get_element().cells[9].textContent = PONum;
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openPayIndex) - parseInt(firstPayIndex)].get_element().cells[10].textContent = Memo;

                            rlbInvInfo = $find("<%= rlbInvInfo.ClientID %>");
                            var matchItem = rlbInvInfo.findItemByValue(args.get_item().get_dataItem()["InvNum"]);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(args.get_item().get_dataItem()["BillID"] + "|" + args.get_item().get_dataItem()["Balance"] + "|" + new Date(args.get_item().get_dataItem()["DateBilled"]).format("MM/dd/yy") + "|" +
                                    new Date(args.get_item().get_dataItem()["DateDue"]).format("MM/dd/yy") + "|" + PONum + "|" + Memo);
                                item.set_value(args.get_item().get_dataItem()["InvNum"]);
                                rlbInvInfo.trackChanges();
                                rlbInvInfo.get_items().add(item);
                                rlbInvInfo.commitChanges();
                            }
                        }
                    }

                    function TextBoxKeyPress(sender, event) {
                        if (event.keyCode == 13 || event.keyCode == 10) {
                            BindInvListGrid();
                        }
                    }

                    function rbInvFind_OnClientClicked(sender, args) {
                        if (invMemoFlag == "Y")
                            BindInvListGrid();
                        else
                            BindClientInvGrid();
                    }

                    function BindInvListGrid() {
                        $find("<%= ralpEnterApplyCreditDebit.ClientID %>").show("<%= rgInvoiceList.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgInvoiceList.ClientID %>").get_masterTableView();
                        if ($find("<%= rtbInvNumber.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND InvNum like '" + $find("<%= rtbInvNumber.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rdpBilledDate.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND DateBilled = '" + $find("<%= rdpBilledDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        if ($find("<%= rdpDueDate.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND DateDue = '" + $find("<%= rdpDueDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        if ($find("<%= rdpDateGL.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND GLDate = '" + $find("<%= rdpDateGL.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }

                        wsAccounting.GetInvoicesList(document.getElementById("<%= hfPtyID.ClientID %>").value, "", "MEMO", masterTableView.get_sortExpressions().toString(), filterCond, GetInvoicesListSuccess, GetInvoicesListFailure);
                    }

                    function GetInvoicesListSuccess(InvoicesList) {
                        var rgInvoiceList = $find("<%= rgInvoiceList.ClientID %>").get_masterTableView();

                        if (InvoicesList.length > 0) {
                            if (InvoicesList[0].ErrMsg == "SUCCESS") {
                                rgInvoiceList.set_dataSource(InvoicesList);
                                rgInvoiceList.dataBind();
                                $find("<%= rgInvoiceList.ClientID %>").clearSelectedItems();
                            }
                            else {
                                alert(InvoicesList[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyInvListGrid();
                        }
                        $find("<%= rwInvoiceList.ClientID %>").set_height(document.getElementById("<%= tblInvoiceList.ClientID %>").clientHeight + 50);
                        $find("<%= ralpEnterApplyCreditDebit.ClientID %>").hide("<%= rgInvoiceList.ClientID %>");
                        return false;
                    }

                    function GetInvoicesListFailure(result) {
                        alert(result.get_message());
                    }

                    function EmptyInvListGrid() {
                        $find("<%= rgInvoiceList.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgInvoiceList.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= rwInvoiceList.ClientID %>").set_height(document.getElementById("<%= tblInvoiceList.ClientID %>").clientHeight + 50);
                    }

                    function rdpGLDate_OnPopupOpening(sender, args) {
                        GLDateFlag = "Y";
                    }


                    function rdpGLDate_OnValueChanged(sender, args) {
                        if (GLDateFlag == "Y") {
                            rdpGLDate = $find(sender.get_id());

                            if (args.get_oldValue() != "")
                                GLOldDate = args.get_oldDate();
                            else
                                GLOldDate = "";

                            GLSelectedDate = args.get_newDate();
                            if (args.get_newValue() != "") {
                                args.set_cancel(true);
                                wsAccounting.ValidateGLDate(args.get_newDate().format("dd-MMM-yyyy"), ValidateGLDateSuccess, ValidateGLDateFailure);
                                return false;
                            }
                        }
                    }

                    function ValidateGLDateSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] != "") {
                                alert(result.split("|")[1]);
                                GLDateFlag = "N";
                                rdpGLDate.set_selectedDate(GLOldDate);
                            }
                            else {
                                GLDateFlag = "N";
                                rdpGLDate.set_selectedDate(GLSelectedDate);
                            }
                        } else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function ValidateGLDateFailure() {
                        alert("Problem while Validating GL Date. Please contact administrator.");
                    }

                    function rdpGLDate_OnKeyPress(sender, args) {
                        GLDateFlag = "Y";
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }

                    function rdpDateBilled_OnPopupOpening(sender, args) {
                        dateFlag = "Y";
                    }

                    function rdpDateBilled_OnValueChanged(sender, args) {
                        if (dateFlag == "Y") {
                            rdpDateBilled = $find(sender.get_id());
                            rdpGLDate = $find(sender.get_id().replace("rdpDateBilled", "rdpGLDate"));

                            if (args.get_newValue() != "") {
                                if (rdpGLDate.get_selectedDate() == null) {
                                    PageMethods.ManageGLDate(args.get_newValue(), ManageGLDateSuccess, ManageGLDateFailure);
                                    return false;
                                }
                                else if (rdpGLDate.get_selectedDate() != args.get_newValue()) {
                                    dateFlag = "N";
                                    sender.set_selectedDate(new Date(args.get_newValue()));
                                    alert("You have changed the Date Billed.  You may wish to also change the GL Date.");
                                }
                            }
                        }
                    }

                    function ManageGLDateSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            dateFlag = "N";
                            rdpDateBilled.set_selectedDate(new Date(result.split("|")[1]));
                            rdpGLDate.set_selectedDate(new Date(result.split("|")[2]));
                        } else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function ManageGLDateFailure() {
                        alert("Problem while managing GL Date. Please contact administrator.");
                    }

                    function rdpDateBilled_OnKeyPress(sender, args) {
                        dateFlag = "Y";
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }

                    function OnBatchEditOpened(sender, args) {

                        if (args.get_columnUniqueName() == "QTY") {
                            openIndex = args.get_row().control.get_itemIndexHierarchical();
                            rntQty = $telerik.findElement(args.get_cell(), "rntQty");
                            if ($find(rntQty.id).get_value() == "")
                                $find(rntQty.id).set_value(1);
                        }

                        if (args.get_columnUniqueName() == "ACC_NUM") {
                            var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                            rtbAccNum = $telerik.findElement(args.get_cell(), "rtbAccNum");
                            if ($find(rtbAccNum.id).get_value() == "") {
                                $find(rtbAccNum.id).set_value(document.getElementById("<%= hfPtyAccNum.ClientID %>").value);
                                sender.get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) - parseInt(firstIndex)].get_element().cells[5].textContent = document.getElementById("hfPtyAccName").value;
                            }
                        }

                        if (args.get_columnUniqueName() == "LINEAMT") {
                            rgBills_OnGridCreated($find("<%= rgBills.ClientID %>"), '');
                            if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgBillDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgBillDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgBillDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteBillDtls").style.visibility = "hidden";
                                    else
                                        break;
                                }
                            }
                        }

                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined)
                            var rntPaidAmount = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "PaidAmount").firstElementChild.id.split("_wrapper")[0]);
                        if (grpUsgGridMode == "Edit") {
                            if (args.get_columnUniqueName() == "ACC_NUM") {
                                $telerik.findControl(args.get_cell(), "rtbAccNum")._textBoxElement.readOnly = true;
                                $telerik.findElement(args.get_row().control.get_element(), "imgDefAcc").style.display = "none";
                            }
                            if (rntPaidAmount.get_value() != "" && rntPaidAmount.get_value() != "0") {
                                if (args.get_columnUniqueName() == "ITEM_DESCRIPTION") {
                                    $telerik.findControl(args.get_cell(), "rtbItemDesc")._textBoxElement.readOnly = true;
                                }
                                if (args.get_columnUniqueName() == "QTY") {
                                    $telerik.findControl(args.get_cell(), "rntQty")._textBoxElement.readOnly = true;
                                }
                                if (args.get_columnUniqueName() == "PRICE") {
                                    $telerik.findControl(args.get_cell(), "rntPrice")._textBoxElement.readOnly = true;
                                }
                            }
                            else {
                                if (args.get_columnUniqueName() == "ITEM_DESCRIPTION") {
                                    $telerik.findControl(args.get_cell(), "rtbItemDesc")._textBoxElement.readOnly = false;
                                }
                                if (args.get_columnUniqueName() == "QTY") {
                                    $telerik.findControl(args.get_cell(), "rntQty")._textBoxElement.readOnly = false;
                                }
                                if (args.get_columnUniqueName() == "PRICE") {
                                    $telerik.findControl(args.get_cell(), "rntPrice")._textBoxElement.readOnly = false;
                                }
                            }
                        }
                        else {
                            if (args.get_columnUniqueName() == "ITEM_DESCRIPTION") {
                                $telerik.findControl(args.get_cell(), "rtbItemDesc")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "QTY") {
                                $telerik.findControl(args.get_cell(), "rntQty")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "PRICE") {
                                $telerik.findControl(args.get_cell(), "rntPrice")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "ACC_NUM") {
                                $telerik.findControl(args.get_cell(), "rtbAccNum")._textBoxElement.readOnly = false;
                                $telerik.findElement(args.get_row().control.get_element(), "imgDefAcc").style.display = "";
                            }
                        }
                    }

                    function rgBillDetails_OnCommand(sender, args) {
                        args.set_cancel(false);
                        if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                            if ($find("<%= rgBillDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBillDetails.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add/select Invoice");
                            args.set_cancel(true);
                        }
                    }

                    function OnBatchEditOpening(sender, args) {

                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            args.set_cancel(true);
                        }

                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            args.set_cancel(true);
                        }
                        else {
                            //To Restrict batch edit when there was paid amount in bills grid but we can allow memo column to edit
                            var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                            if (row != undefined)
                                var rntPaidAmount = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "PaidAmount").firstElementChild.id.split("_wrapper")[0]);
                            if (rntPaidAmount.get_value() != "" && rntPaidAmount.get_value() != "0") {
                                if (args.get_columnUniqueName() != "MEMO") {
                                    valSuccFlag = "Y";
                                }
                            }
                        }
                    }

                    function OnRowClick(sender, args) {
                        if (args.get_itemIndexHierarchical() > -1)
                            grpUsgGridMode = "Edit";
                        else
                            grpUsgGridMode = "Insert";
                    }

                    function rntQty_OnBlur(sender, args) {
                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined) {
                            var rntAmount = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Amount").firstElementChild.id.split("_wrapper")[0]);
                            var rntBalance = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Balance").firstElementChild.id.split("_wrapper")[0]);

                            var amtValue = "0";
                            for (var i = 0; i < $find("rgBillDetails").get_masterTableView().get_dataItems().length; i++) {
                                if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice") != null) {
                                    if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value() != "") {
                                        amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("QTY_rntQty").get_value()) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value()));
                                    }
                                } else {
                                    amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].get_element().cells[2].textContent) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].get_element().cells[3].textContent));
                                }
                            }

                            rntAmount.set_value(amtValue);
                            rntBalance.set_value(amtValue);

                            var price = $find(sender.get_id().replace("QTY_rntQty", "PRICE_rntPrice"));
                            var rntLineAmt = $find(sender.get_id().replace("QTY_rntQty", "LINEAMT_rntLineAmt"));
                            rntLineAmt.set_value(parseFloat(sender.get_value()) * parseFloat(price.get_value()));
                        }
                    }

                    function rtbAccNum_OnClientBlur(sender) {
                        rtbAccNum = sender;

                        if (rtbAccNum.get_value() != "") {
                            rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                            var matchItem = rlbAccInfo.findItemByValue(sender.get_value());
                            valIndex = openIndex;
                            if (matchItem == null) {
                                valSuccFlag = "N";
                                currEditRow = $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                                wsAccounting.validateAccountNumber(rtbAccNum.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                                return false;
                            }
                            else {
                                var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                                var text = matchItem.get_text().split("|");
                                $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = text[1];
                                valSuccFlag = "Y";
                            }
                        }
                    }

                    function validateAccNumSuccess(result) {
                        var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        if (result[1] == null) {
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                            rtbAccNum.set_value("");
                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = "";
                            alert("The Account Number you have entered does not exists.");
                            rtbAccNum.focus();
                            valSuccFlag = "N";
                        }
                        else if (result[1].toString().indexOf("ERROR") != -1) {
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                            rtbAccNum.set_value("");
                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = "";
                            alert(result[1].toString().split("|")[1]);
                            rtbAccNum.focus();
                            valSuccFlag = "N";
                        }
                        else {
                            rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                            var matchItem = rlbAccInfo.findItemByValue(result[4]);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(result[1] + "|" + result[0]);
                                item.set_value(result[4]);
                                rlbAccInfo.trackChanges();
                                rlbAccInfo.get_items().add(item);
                                rlbAccInfo.commitChanges();
                            }
                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = result[0];
                            valSuccFlag = "Y";
                        }
                    }

                    function validataAccNumFailure() {
                        if ($find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null) {
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        }
                        rtbAccNum.set_value("");
                        $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = "";
                        alert("Problem in validating account number.Please contact administrator.");
                    }

                    function imgDefAcc_OnClientClick(sender) {
                        currEditRow = $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        rtbAccNumSearch = $find(sender.id.replace("imgDefAcc", "rtbAccNum"));
                        ucAccSearch("DECODE(Category,'REVENUE',1,2),AccNum", "");
                        return false;
                    }

                    function ucAccSearchReturn(acc_id, acc_num, acc_name) {
                        if ($find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null)
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);

                        rtbAccNumSearch.set_value(acc_num)

                        var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(openIndex) - parseInt(firstIndex)].get_element().cells[5].textContent = acc_name;
                        rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                        var matchItem = rlbAccInfo.findItemByValue(acc_num);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(acc_id + "|" + acc_name);
                            item.set_value(acc_num);
                            rlbAccInfo.trackChanges();
                            rlbAccInfo.get_items().add(item);
                            rlbAccInfo.commitChanges();
                        }
                    }

                    function rntPrice_OnBlur(sender, args) {
                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined) {
                            var rntAmount = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Amount").firstElementChild.id.split("_wrapper")[0]);
                            var rntBalance = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Balance").firstElementChild.id.split("_wrapper")[0]);

                            var amtValue = "0";
                            for (var i = 0; i < $find("rgBillDetails").get_masterTableView().get_dataItems().length; i++) {
                                if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice") != null) {
                                    if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value() != "") {
                                        amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("QTY_rntQty").get_value()) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value()));
                                    }
                                } else {
                                    amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].get_element().cells[2].textContent) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].get_element().cells[3].textContent));
                                }
                            }

                            rntAmount.set_value(amtValue);
                            rntBalance.set_value(amtValue);

                            var Qty = $find(sender.get_id().replace("PRICE_rntPrice", "QTY_rntQty"));
                            var rntLineAmt = $find(sender.get_id().replace("PRICE_rntPrice", "LINEAMT_rntLineAmt"));
                            rntLineAmt.set_value(parseFloat(sender.get_value()) * parseFloat(Qty.get_value()));
                        }
                    }

                    function rgBills_OnGridCreated(sender, args) {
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
                        var otherCtrolHt = 250;
                        var BillsGridHt = (browserWinHeight - otherCtrolHt) * 0.2;

                        if (document.getElementById("<%= hfFiltering.ClientID %>").value == "No")
                            var BillDtlsGridHt = (browserWinHeight - otherCtrolHt) * 0.18;
                        else
                            var BillDtlsGridHt = (browserWinHeight - otherCtrolHt) * 0.25;

                        if (document.getElementById("<%= hfFilteringPayments.ClientID %>").value == "No")
                            var PaymentsGridHt = (browserWinHeight - otherCtrolHt) * 0.23;
                        else
                            var PaymentsGridHt = (browserWinHeight - otherCtrolHt) * 0.3;

                        var BillscrollArea = sender.GridDataDiv;
                        var BilldataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (BillscrollArea != null) {
                            if (BillsGridHt > BilldataHeight) {
                                BillscrollArea.style.height = BilldataHeight + 17 + "px";
                            }
                            else {
                                BillscrollArea.style.height = BillsGridHt + "px";
                            }
                        }

                        if ($find("<%= rgBillDetails.ClientID %>") != null) {
                            var BillDtlsScrollArea = $find("<%= rgBillDetails.ClientID %>").GridDataDiv;
                            var BillDtlsdataHeight = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_element().clientHeight;

                            if (BillDtlsScrollArea != null) {
                                if (BillDtlsGridHt > BillDtlsdataHeight) {
                                    BillDtlsScrollArea.style.height = BillDtlsdataHeight + 17 + "px";
                                    $find("<%= rgBillDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    BillDtlsScrollArea.style.height = BillDtlsGridHt + "px";
                                    $find("<%= rgBillDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = BillDtlsScrollArea.getElementsByTagName("table")[0].clientWidth + "px";
                                }
                            }
                        }

                        if ($find("<%= rgPayments.ClientID %>") != null) {
                            var PaymentsScrollArea = $find("<%= rgPayments.ClientID %>").GridDataDiv;
                            var PaymentsdataHeight = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_element().clientHeight;

                            if (PaymentsScrollArea != null) {
                                if (PaymentsGridHt > PaymentsdataHeight) {
                                    PaymentsScrollArea.style.height = PaymentsdataHeight + 17 + "px";
                                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                                    $find("<%= rgPayments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    PaymentsScrollArea.style.height = PaymentsGridHt + "px";
                                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgPayments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = PaymentsScrollArea.getElementsByTagName("table")[0].clientWidth + "px";
                                }
                            }
                        }
                    }

                    function PaymentsInsert_Click(sender) {
                        var grid = $find('<%= rgPayments.ClientID%>');
                        editMode = "Insert";
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                        return false;
                    }

                    function PaymentsSave_Click(sender) {
                        if (valSuccPayFlag == "Y" && valSuccFlag == "Y") {
                            bilDetailsGrid = $find("<%= rgBillDetails.ClientID %>");
                            paymentsGrid = $find("<%= rgPayments.ClientID %>");
                            if (bilDetailsGrid.get_batchEditingManager().hasChanges(bilDetailsGrid.get_masterTableView()) == true) {
                                var sumPrice = 0;
                                memoType = document.getElementById("<%= hfMemoType.ClientID %>").value;
                                tableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                                rowCount = tableView.get_dataItems().length;
                                for (itemIndex = 0; itemIndex < rowCount; itemIndex++) {
                                    price = tableView.getCellByColumnUniqueName(tableView.get_dataItems()[itemIndex], "PRICE").textContent.replace("Please enter Price", "").replace("*", "").trim();
                                    sumPrice = parseFloat(sumPrice) + parseFloat(price);
                                }
                                if (memoType == "C" && sumPrice > 0) {
                                    alert("The Amount of the Memo must be less than zero for a Credit Memo");
                                }
                                else if (memoType == "D" && sumPrice < 0) {
                                    alert("The Amount of the Memo must be greater than zero for a Debit Memo");
                                }
                                else
                                    bilDetailsGrid.get_batchEditingManager().saveTableChanges([bilDetailsGrid.get_masterTableView(), paymentsGrid.get_masterTableView()]);
                            }
                            else
                                paymentsGrid.get_batchEditingManager().saveChanges(paymentsGrid.get_masterTableView());
                        }
                        return false;
                    }

                    function imgBills_OnClientClick(sender) {
                        invMemoFlag = "N";
                        $find("<%= rwInvoiceList.ClientID %>").show();
                        $find("<%= rwInvoiceList.ClientID %>").set_title("Vendor Invoices");
                        currEditPayRow = $find("<%= rgPayments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        rtbBill = $find(sender.id.replace("imgBills", "rtbBill"));
                        imgDelete = document.getElementById(sender.id.replace("imgBills", "imgDelete"));
                        BindClientInvGrid();
                        return false;
                    }

                    function BindClientInvGrid() {
                        $find("<%= ralpEnterApplyCreditDebit.ClientID %>").show("<%= rgInvoiceList.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgInvoiceList.ClientID %>").get_masterTableView();
                        if ($find("<%= rtbInvNumber.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND InvNum like '" + $find("<%= rtbInvNumber.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rdpBilledDate.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND DateBilled = '" + $find("<%= rdpBilledDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        if ($find("<%= rdpDueDate.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND DateDue = '" + $find("<%= rdpDueDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        wsAccounting.GetInvoicesList(document.getElementById("<%= hfPtyID.ClientID %>").value, "", "C", masterTableView.get_sortExpressions().toString(), filterCond, GetInvoicesListSuccess, GetInvoicesListFailure);
                    }

                    function rgPayments_OnBatchEditOpened(sender, args) {
                        if (args.get_columnUniqueName() == "Date") {
                            rdpPaymentDate = $telerik.findElement(args.get_cell(), "rdpPaymentDate");
                            if ($find(rdpPaymentDate.id).get_selectedDate() == null) {
                                $find(rdpPaymentDate.id).set_selectedDate(new Date(document.getElementById("<%= hfDateToday.ClientID %>").value));
                            }
                        }
                        if (args.get_columnUniqueName() == "AMOUNT") {
                            if (args.get_row().id.indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgPayments.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgPayments.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgPayments.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteBillApp").style.visibility = "hidden";
                                    else
                                        break;
                                }
                            }
                        }
                        if (args.get_columnUniqueName() == "Date_Billed") {
                            lblDateBilled = $telerik.findElement(args.get_cell(), "lblDateBilledIns");
                        }
                        if (args.get_columnUniqueName() == "Date_Due") {
                            lblDateDue = $telerik.findElement(args.get_cell(), "lblDateDueIns");
                        }
                        if (args.get_columnUniqueName() == "PO_NUM") {
                            lblPONum = $telerik.findElement(args.get_cell(), "lblPONumIns");
                        }
                        if (args.get_columnUniqueName() == "BILL_MEMO") {
                            lblBillMemo = $telerik.findElement(args.get_cell(), "lblBillMemoIns");
                        }
                        if (args.get_columnUniqueName() == "HIDDEN_BIL_ID") {
                            rtbBilID = $telerik.findElement(args.get_cell(), "rtbBilID");
                        }

                        if (editMode == "Edit") {
                            if (args.get_columnUniqueName() == "INV_NUM") {
                                $telerik.findControl(args.get_cell(), "rtbBill")._textBoxElement.readOnly = true;
                                $telerik.findElement(args.get_cell(), "imgBills").style.display = "none";                                
                                $telerik.findElement(args.get_cell(), "imgDelete").style.display = "none";
                            }
                        }
                        else {
                            if (args.get_columnUniqueName() == "INV_NUM") {
                                $telerik.findControl(args.get_cell(), "rtbBill")._textBoxElement.readOnly = false;
                                $telerik.findElement(args.get_cell(), "imgBills").style.display = "";
                                $telerik.findElement(args.get_cell(), "imgDelete").style.display = "";
                                openPayIndex = args.get_row().control.get_itemIndexHierarchical();
                                rgBills_OnGridCreated($find("<%= rgPayments.ClientID %>"), '');
                                rtbBill = $find($telerik.findElement(args.get_cell(), "rtbBill").id);
                                rowIndex = args.get_row().control.get_itemIndexHierarchical();
                                if (rowIndex > -1)
                                    editMode = "Edit";
                                else
                                    editMode = "Insert";
                            }
                        }
                    }

                    function rgPayments_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "AMOUNT") {
                            if (args.get_row().id.indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgPayments.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgPayments.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgPayments.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteBillApp").style.visibility = "";
                                    else
                                        break;
                                }
                            }
                        }
                    }

                    function imgDelete_OnClientClick(sender) {
                        rtbBill = $find(sender.id.replace("imgDelete", "rtbBill"));
                        rtbBill.set_value("");
                        sender.style.display = "none";
                        return false;
                    }

                    function rgPayments_OnBatchEditOpening(sender, args) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            args.set_cancel(true);
                        }
                    }

                    function rntAmount_OnBlur(sender, args) {
                        appliedAmount = Math.abs(sender.get_value());
                        firstItemIndex = $find("rgPayments").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        row = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - firstItemIndex];
                        billBalance = $find("<%= rgPayments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(row, "OPEN_AMOUNT").textContent.trim();
                        if (row == undefined)
                            lastAppliedAmount = 0;
                        else
                            lastAppliedAmount = Math.abs($find("<%= rgPayments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(row, "HIDDEN_AMOUNT").textContent.trim());
                        if (lastAppliedAmount == "")
                            lastAppliedAmount = 0;
                        sumAmount = parseFloat(appliedAmount) - parseFloat(lastAppliedAmount);
                        row = $find("<%= rgBills.ClientID %>").get_masterTableView().get_selectedItems()[0];
                        rntBalance = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Balance").firstElementChild.id.split("_wrapper")[0]);
                        memoBalance = $find(rntBalance.get_id()).get_value();
                        var count = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                        for (itemIndex = 0; itemIndex < count; itemIndex++) {
                            if (itemIndex != (rowIndex - firstItemIndex)) {
                                row = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[itemIndex];
                                appliedAmount = Math.abs($find("<%= rgPayments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(row, "AMOUNT").textContent.trim());
                                lastAppliedAmount = Math.abs($find("<%= rgPayments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(row, "HIDDEN_AMOUNT").textContent.trim());
                                if (lastAppliedAmount == "")
                                    lastAppliedAmount = 0;
                                sumAmount = parseFloat(sumAmount) + parseFloat(appliedAmount) - parseFloat(lastAppliedAmount);
                            }
                        }
                        appliedAmount = sender.get_value();
                        if (appliedAmount != "") {
                            memoType = document.getElementById("<%= hfMemoType.ClientID %>").value;
                            if (memoType == "C" && appliedAmount < 0) {
                                alert("The Applied Amount must be greater than zero for a Credit Memo");
                                sender.set_value("");
                                sender.focus();
                            }
                            else if (memoType == "D" && appliedAmount > 0) {
                                alert("The Applied Amount must be less than zero for a Debit Memo");
                                sender.set_value("");
                                sender.focus();
                            }
                            else if (sumAmount > Math.abs(memoBalance)) {
                                alert("The Applied Amount can not be more than the Balance for the Memo");
                                sender.set_value("");
                                sender.focus();
                            }
                            else if (billBalance == "0") {
                                confVal = confirm("This will apply to a closed Invoice which will re-open the Invoice. Do you wish to continue?");
                                if (confVal != true) {
                                    sender.set_value("");
                                    sender.focus();
                                }
                            }
                            else if ((appliedAmount > Math.abs(billBalance)) && billBalance != 0) {
                                confVal = confirm("The Applied Amount is more than the Open Amount for the Invoice. Do you wish to continue?");
                                if (confVal != true) {
                                    sender.set_value("");
                                    sender.focus();
                                }
                            }
                        }
                    }

                    function rtbBill_OnBlur(sender, args) {
                        rtbBill = sender;
                        inv_num = sender.get_value();
                        pty_id = document.getElementById("<%= hfPtyID.ClientID %>").value;
                        if (inv_num != "") {
                            rlbInvInfo = $find("<%= rlbInvInfo.ClientID %>");
                            var matchItem = rlbInvInfo.findItemByValue(sender.get_value());
                            valPayIndex = openPayIndex;
                            if (matchItem == null) {
                                valSuccPayFlag = "N";
                                currEditPayRow = $find("<%= rgPayments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                                PageMethods.GetInvoice(inv_num, pty_id, GetInvoiceSuccess, GetInvoiceFailure);
                                return false;
                            }
                            else {
                                var firstPayIndex = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                                var text = matchItem.get_text().split("|");
                                $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[3].textContent = text[1];
                                $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[7].textContent = text[2];
                                $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[8].textContent = text[3];
                                if (text[4] != "")
                                    $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[9].textContent = text[4];
                                if (text[5] != "")
                                    $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[10].textContent = text[5];
                                valSuccPayFlag = "Y";
                            }
                        }
                    }

                    function GetInvoiceSuccess(retVal) {
                        var firstPayIndex = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        retVal = retVal.split("|");
                        if (retVal[0] == "SUCCESS") {
                            rlbInvInfo = $find("<%= rlbInvInfo.ClientID %>");
                            var matchItem = rlbInvInfo.findItemByValue(rtbBill.get_value());
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(retVal[1] + "|" + retVal[2] + "|" + retVal[3] + "|" + retVal[4] + "|" + retVal[5] + "|" + retVal[6]);
                                item.set_value(rtbBill.get_value());
                                rlbInvInfo.trackChanges();
                                rlbInvInfo.get_items().add(item);
                                rlbInvInfo.commitChanges();
                            }
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[3].textContent = retVal[2];
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[7].textContent = retVal[3];
                            $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[8].textContent = retVal[4];
                            if (retVal[5] != "")
                                $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[9].textContent = retVal[5];
                            if (retVal[6] != "")
                                $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valPayIndex) - parseInt(firstPayIndex)].get_element().cells[10].textContent = retVal[6];
                            valSuccPayFlag = "Y";
                        }
                        else {
                            editMode = "Insert";
                            $find("<%= rgPayments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditPayRow);
                            alert(retVal[1]);
                            rtbBill.set_value("");
                            rtbBill.focus();
                            valSuccPayFlag = "N";
                        }
                    }

                    function GetInvoiceFailure() {
                        editMode = "Insert";
                        $find("<%= rgPayments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditPayRow);
                        alert("Problem in retreiving Invoices. Please contact Administrator.");
                        rtbBill.set_value("");
                        rtbBill.focus();
                    }

                    function RebindGridButton_OnClientClick(sender) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add/select Invoice");
                            return false;
                        }
                        else
                            document.getElementById("<%= hfRefreshButton.ClientID %>").value = "Yes";
                    }

                    function rgPayments_OnCommand(sender, args) {
                        args.set_cancel(false);
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add/select Invoice");
                            args.set_cancel(true);
                        }
                    }

                    function BillDetailsInsert_Click(sender, args) {
                        if (valSuccFlag == "Y") {
                            var grid = $find('<%= rgBillDetails.ClientID%>');
                            grpUsgGridMode = "Insert";
                            grid.get_masterTableView().fireCommand("InitInsert", "");
                        }
                        return false;
                    }

                    function ibSaveChanges_OnClientClick() {
                        var sumPrice = 0;
                        bilDetailsGrid = $find("<%= rgBillDetails.ClientID %>");
                        paymentsGrid = $find("<%= rgPayments.ClientID %>");
                        memoType = document.getElementById("<%= hfMemoType.ClientID %>").value;
                        tableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        rowCount = tableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < rowCount; itemIndex++) {
                            price = tableView.getCellByColumnUniqueName(tableView.get_dataItems()[itemIndex], "PRICE").textContent.replace("Please enter Price", "").replace("*", "").trim();
                            sumPrice = parseFloat(sumPrice) + parseFloat(price);
                        }
                        if (memoType == "C" && sumPrice > 0) {
                            alert("The Amount of the Memo must be less than zero for a Credit Memo");
                        }
                        else if (memoType == "D" && sumPrice < 0) {
                            alert("The Amount of the Memo must be greater than zero for a Debit Memo");
                        }
                        else
                            if (valSuccFlag == "Y" && valSuccPayFlag == "Y") {
                                if (paymentsGrid.get_batchEditingManager().hasChanges(paymentsGrid.get_masterTableView()) == true)
                                    bilDetailsGrid.get_batchEditingManager().saveTableChanges([bilDetailsGrid.get_masterTableView(), paymentsGrid.get_masterTableView()]);
                                else
                                    bilDetailsGrid.get_batchEditingManager().saveChanges(tableView);
                            }
                        return false;
                    }


                    function ibCancelChanges_OnClientClick() {
                        valSuccFlag = "Y";
                        grid = $find("<%= rgBillDetails.ClientID %>");
                        grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                        return false;
                    }

                    function lbShowFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "0") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add/select Invoice");
                            return false;
                        }
                    }

                    function rgPayments_OnRowClick(sender, args) {
                        rowIndex = args.get_itemIndexHierarchical();
                        if (rowIndex > -1)
                            editMode = "Edit";
                        else
                            editMode = "Insert";
                    }

                    function rgBillDetails_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "LINEAMT") {
                            if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgBillDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgBillDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgBillDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteBillDtls").style.visibility = "";
                                    else
                                        break;
                                }
                            }
                        }
                    }

                    function numberFormat(currency) {
                        var curr = currency.toString().split(".");
                        var number = curr[0].replace(/[^0-9]/g, '');
                        if (curr[0].indexOf("-") != -1)
                            number = "-" + number;
                        if (curr[1] != undefined)
                            return number + "." + curr[1];
                        else
                            return number + ".00";
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblEnterApplyCreditDebit" cellpadding="0" cellspacing="0" runat="server"
                width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <UC:ucPartyDetails ID="ucPartyDetails" runat="server" />
                        <asp:Button ID="btnRebind" runat="server" Style="display: none;" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px; width: 100px;">
                        <asp:Label ID="lblVendorInvoices" Font-Name="segoe ui" fore-color="black" Font-Size="12px"
                            Font-Weight="500" Font-Bold="True" Text="Vendor Memos" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <telerik:RadGrid ID="rgBills" runat="server" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                            AllowAutomaticDeletes="true" AllowSorting="false" CellSpacing="0" DataSourceID="edsBills"
                            GridLines="None" Width="100%" AutoGenerateColumns="false">
                            <ValidationSettings ValidationGroup="vgBills" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnCommand="rgBills_OnCommand" OnGridCreated="rgBills_OnGridCreated" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" ScrollHeight="50px" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BIL_ID"
                                ClientDataKeyNames="BIL_ID" DataSourceID="edsBills" NoMasterRecordsText="No bill records to display"
                                EditMode="InPlace" Width="100%" TableLayout="Fixed">
                                <CommandItemSettings AddNewRecordText="Add Bill" />
                                <CommandItemTemplate>
                                    <table width="100%" cellspacing="0" cellpadding="0">
                                        <tr>
                                            <td align="left" id="tdAddBillRow" runat="server" style="height: 25px; white-space: nowrap; width: 30px;">&nbsp;&nbsp;<asp:ImageButton ID="imgAddBillRow" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Row" OnClientClick="return imgAddBillRow_OnClientClick(this)" ValidationGroup="vgBills"
                                                CausesValidation="true" CommandName="InitInsert" />
                                            </td>
                                            <td align="left" id="tdAddRecord" runat="server" valign="middle" style="width: 50px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddRecord" runat="server" Text="Add Bill" ForeColor="White"
                                                    ToolTip="New Bill" CommandName="InitInsert" OnClientClick="return imgAddBillRow_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="left" style="height: 25px; white-space: nowrap; width: 30px;">
                                                <asp:ImageButton ID="imgInvoiceFind" Height="20px" Width="20px" ImageUrl="~/Picture/FindImageTrans.png"
                                                    runat="server" OnClientClick="return imgInvoiceFind_OnClientClick(this);" ToolTip="Search Vendor" />
                                            </td>
                                            <td align="left">
                                                <asp:RadioButtonList ID="rblMemoType" runat="server" RepeatDirection="Horizontal"
                                                    Style="vertical-align: top; text-align: center">
                                                    <asp:ListItem Text="Credit" Value="C"></asp:ListItem>
                                                    <asp:ListItem Text="Debit" Value="D"></asp:ListItem>
                                                </asp:RadioButtonList>
                                            </td>
                                            <td align="right" id="tdNextPrevRec" runat="server" valign="middle" style="height: 25px; width: 10%; white-space: nowrap;">
                                                <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRec.png"
                                                    Width="18px" Height="18px" ToolTip="Next Record" OnClientClick="return imgNextRec_OnClientClick(this)"
                                                    OnClick="imgNextRec_OnClick" />
                                                <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PrevRec.png"
                                                    Width="18px" Height="18px" ToolTip="Previous Record" OnClientClick="return imgPrevRec_OnClientClick(this)"
                                                    OnClick="imgPrevRec_OnClick" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        <HeaderStyle Width="60px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="BIL_ID" DataType="System.Int32" FilterControlAltText="Filter BIL_ID column"
                                        SortExpression="BIL_ID" UniqueName="BIL_ID" Display="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblBilID" runat="server" Text='<%# Eval("BIL_ID") %>'></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbBilID" runat="server" Text='<%# Bind("BIL_ID") %>'>
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="0px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="INV_NUM" FilterControlAltText="Filter INV_NUM column"
                                        HeaderText="Invoice #" SortExpression="INV_NUM" UniqueName="INV_NUM">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvNum" runat="server" Text='<%# Eval("INV_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbInvNum" runat="server" MaxLength="10" Width="80px" Text='<%# Bind("INV_NUM") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="11" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManInvNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditInvNum" runat="server" Text='<%# Eval("INV_NUM") %>' SkinID="NoBold"
                                                Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvInvNum" runat="server" ControlToValidate="rtbInvNum"
                                                ErrorMessage="Please enter Invoice <br/> Number" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DATE_BILLED" DataType="System.DateTime" FilterControlAltText="Filter DATE_BILLED column"
                                        HeaderText="Date Billed" SortExpression="DATE_BILLED" UniqueName="DATE_BILLED"
                                        HeaderStyle-Width="130px">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateBilled" runat="server" Text='<%# Eval("DATE_BILLED","{0:MM/dd/yy}") %>'
                                                SkinID="custom"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDateBilled" runat="server" DbSelectedDate='<%# Bind("DATE_BILLED","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="rdpDateBilled_OnPopupOpening">
                                                <DateInput ID="DateInput1" runat="server" ClientEvents-OnValueChanged="rdpDateBilled_OnValueChanged" TabIndex="12"
                                                    ClientEvents-OnKeyPress="rdpDateBilled_OnKeyPress" DateFormat="MM/dd/yy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManDateBilled" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditDateBilled" runat="server" Text='<%# Eval("DATE_BILLED","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold" Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDateBilled" runat="server" ControlToValidate="rdpDateBilled"
                                                ErrorMessage="Please enter billed <br/> Date" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DATE_DUE" DataType="System.DateTime" FilterControlAltText="Filter DATE_DUE column"
                                        HeaderText="Date Due" SortExpression="DATE_DUE" UniqueName="DATE_DUE" HeaderStyle-Width="130px">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateDue" runat="server" Text='<%# Eval("DATE_DUE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDateDue" runat="server" DbSelectedDate='<%# Bind("DATE_DUE","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy">
                                                <DateInput ID="diDateDue" runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey"></DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManDateDue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditDateDue" runat="server" Text='<%# Eval("DATE_DUE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold" Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDateDue" runat="server" ControlToValidate="rdpDateDue"
                                                ErrorMessage="Please enter due <br/> Date" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntAmount" runat="server" ReadOnly="true" Width="130px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                                <NumberFormat PositivePattern="$n" />
                                            </telerik:RadNumericTextBox>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Balance" UniqueName="Balance" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntBalance" runat="server" ReadOnly="true" Width="130px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                                <NumberFormat PositivePattern="$n" />
                                            </telerik:RadNumericTextBox>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Paid Amount" UniqueName="PaidAmount">
                                        <ItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntPaidAmount" runat="server" ReadOnly="true" Width="130px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                                <NumberFormat PositivePattern="$n" />
                                            </telerik:RadNumericTextBox>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Status" UniqueName="Status">
                                        <ItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                        HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO">
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="40" Text='<%# Bind("MEMO") %>'
                                                Width="305px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="14" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="320px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GL_DATE" DataType="System.DateTime" FilterControlAltText="Filter GL_DATE column"
                                        HeaderText="GL Date" SortExpression="GL_DATE" UniqueName="GL_DATE">
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLDate" runat="server" Text='<%# Eval("GL_DATE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpGLDate" runat="server" DbSelectedDate='<%# Bind("GL_DATE","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="rdpGLDate_OnPopupOpening">
                                                <DateInput ID="DateInput2" runat="server" ClientEvents-OnValueChanged="rdpGLDate_OnValueChanged"
                                                    ClientEvents-OnKeyPress="rdpGLDate_OnKeyPress" TabIndex="15">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManGLDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditGLDate" runat="server" Text='<%# Eval("GL_DATE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold" Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvGLDate" runat="server" ControlToValidate="rdpGLDate"
                                                ErrorMessage="Please enter GL Date" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="120px"
                                            Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="MEMO_TYPE" UniqueName="MEMO_TYPE" HeaderStyle-Width="150px"
                                        Visible="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemoType" runat="server" Text='<%# Eval("MEMO_TYPE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBills">
                                        <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsBills" runat="server"
                            DefaultContainerName="PayReceiv" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="BILLS" OrderBy="it.bil_id DESC">
                            <InsertParameters>
                                <asp:Parameter Name="BIL_TYPE" DbType="String" DefaultValue="C" />
                                <asp:Parameter Name="PTY_ID" Type="Int32" />
                                <asp:Parameter Name="ACC_ID" Type="Int32" />
                                <asp:Parameter Name="MEMO_TYPE" Type="String" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="BIL_TYPE" DbType="String" DefaultValue="C" />
                                <asp:Parameter Name="PTY_ID" Type="Int32" />
                                <asp:Parameter Name="ACC_ID" Type="Int32" />
                                <asp:Parameter Name="MEMO_TYPE" Type="String" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:HiddenField ID="hfPtyID" runat="server" Value="0" />
                        <asp:HiddenField ID="hfRowNum" runat="server" Value="0" />
                        <asp:HiddenField ID="hfBillID" runat="server" />
                        <asp:HiddenField ID="hfBillAccID" runat="server" />
                        <asp:HiddenField ID="hfPtyAccNum" runat="server" />
                        <asp:HiddenField ID="hfPtyAccID" runat="server" />
                        <asp:HiddenField ID="hfPtyAccName" runat="server" />
                        <asp:HiddenField ID="hfFiltering" runat="server" Value="Yes" />
                        <asp:HiddenField ID="hfFilteringPayments" runat="server" Value="Yes" />
                        <asp:HiddenField ID="hfMemoType" runat="server" Value="Yes" />
                        <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
                        <asp:HiddenField ID="hfDateToday" runat="server" />
                        <telerik:RadListBox ID="rlbAccInfo" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                        <telerik:RadListBox ID="rlbInvInfo" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                        <UC:ucAccounts ID="ucAccounts" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px; width: 100px;">
                        <asp:Label ID="lblDetails" Font-Name="segoe ui" fore-color="black" Font-Size="12px"
                            Font-Weight="500" Font-Bold="True" Text="Details" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <telerik:RadGrid ID="rgBillDetails" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsBillDetails"
                            GridLines="None" AllowFilteringByColumn="false">
                            <ValidationSettings ValidationGroup="vgBillDetails" />
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <ClientEvents OnBatchEditOpened="OnBatchEditOpened" OnGridCreated="rgBills_OnGridCreated"
                                    OnCommand="rgBillDetails_OnCommand" OnBatchEditOpening="OnBatchEditOpening" OnBatchEditClosed="rgBillDetails_OnBatchEditClosed" OnRowClick="OnRowClick" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="BIL_DET_ID" DataSourceID="edsBillDetails"
                                CommandItemDisplay="Top" NoMasterRecordsText="No bill details record to display"
                                AllowMultiColumnSorting="true" EditMode="Batch">
                                <BatchEditingSettings EditType="Row" />
                                <CommandItemSettings AddNewRecordText="Add Detail" />
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td id="tdibAddNewRecord" style="width: 10px;">
                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                    OnClientClick="return BillDetailsInsert_Click(this);" />
                                            </td>
                                            <td id="tdlbAddNewRecord" style="width: 65px;">
                                                <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Details" OnClientClick="return BillDetailsInsert_Click(this);"></asp:LinkButton>
                                            </td>
                                            <td style="padding-left: 10px; width: 10px;">
                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                            </td>
                                            <td style="width: 75px;">
                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td style="padding-left: 10px; width: 10px;">
                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\CancelChg.gif"
                                                    OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                            </td>
                                            <td style="width: 90px;">
                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="padding-right: 10px;">
                                                <asp:LinkButton ID="lbShowFilter" runat="server" Text="" OnClientClick="return lbShowFilter_OnClientClick(this);" OnClick="lbShowFilter_OnClick" OnPreRender="lbShowFilter_OnPreRender"></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="LINE_NUM" DataType="System.Int32" FilterControlAltText="Filter LINE_NUM column"
                                        HeaderText="Line#" SortExpression="LINE_NUM" UniqueName="LINE_NUM" FilterControlWidth="18px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <asp:Label ID="lbleditLineNum" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLineNum" runat="server" Text='<%# Eval("LINE_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="55px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ITEM_DESCRIPTION" FilterControlAltText="Filter ITEM_DESCRIPTION column"
                                        HeaderText="Description" SortExpression="ITEM_DESCRIPTION" UniqueName="ITEM_DESCRIPTION"
                                        FilterControlWidth="150px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbItemDesc" runat="server" Text='<%# Bind("ITEM_DESCRIPTION") %>'
                                                TabIndex="21" Width="180px" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblItemDesc" SkinID="NoBold" runat="server" Text='<%# Eval("ITEM_DESCRIPTION") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="190px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="QTY" FilterControlAltText="Filter QTY column"
                                        HeaderText="Qty" SortExpression="QTY" UniqueName="QTY" FilterControlWidth="25px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntQty" runat="server" Text='<%# Bind("QTY") %>' Width="50px"
                                                TabIndex="22" NumberFormat-DecimalDigits="0" NumberFormat-AllowRounding="false"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="12" Style="text-align: right;">
                                                <ClientEvents OnBlur="rntQty_OnBlur" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblQtyMand" runat="server" ForeColor="Red" Text="*" SkinID="custom"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvQty" runat="server" ControlToValidate="rntQty"
                                                Display="Dynamic" ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="vgBillDetails"
                                                Text="Please enter Qty"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblQty" SkinID="NoBold" runat="server" Text='<%# Eval("QTY") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="85px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="85px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PRICE" FilterControlAltText="Filter PRICE column"
                                        HeaderText="Price" SortExpression="PRICE" UniqueName="PRICE" FilterControlWidth="55px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntPrice" runat="server" Width="80px" MaxLength="12"
                                                TabIndex="23" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                                <ClientEvents OnBlur="rntPrice_OnBlur" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblPriceMand" runat="server" ForeColor="Red" Text="*" SkinID="custom"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="rntPrice"
                                                Display="Dynamic" ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="vgBillDetails"
                                                Text="Please enter Price"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPrice" SkinID="NoBold" runat="server" Text='<%# Eval("PRICE","{0:F2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACC_NUM" DataField="ACC_NUM" FilterControlAltText="Filter ACC_NUM column"
                                        HeaderText="Account" UniqueName="ACC_NUM" FilterControlWidth="120px" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true" DataType="System.String">
                                        <EditItemTemplate>
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" style="border: 0px; white-space: nowrap;">
                                                        <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            TabIndex="24" ToolTip="Search Account" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" Width="100px" MaxLength="15" TabIndex="25"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;">
                                                            <ClientEvents OnBlur="rtbAccNum_OnClientBlur" />
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblAccountMand" runat="server" ForeColor="Red" SkinID="custom" Text="*"
                                                            Style="vertical-align: top;"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="border: 0px;">
                                                        <asp:RequiredFieldValidator ID="rfvAccount" runat="server" ControlToValidate="rtbAccNum"
                                                            Display="Dynamic" ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="vgBillDetails"
                                                            Text="Please enter/select account"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDefaultAcc" runat="server" Text='<%# Eval("ACCOUNT.ACC_NUM") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="160px" Wrap="false" />
                                        <ItemStyle VerticalAlign="Top" Width="160px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ACCOUNT.NAME" FilterControlAltText="Filter NAME column"
                                        HeaderText="Account Name" SortExpression="ACCOUNT.NAME" UniqueName="NAME" FilterControlWidth="135px"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblAccountName" runat="server" Text='<%# Eval("ACCOUNT.NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                        HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="200px"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Text='<%# Bind("MEMO") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Width="330px" TabIndex="26">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="270px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Line Amount" UniqueName="LINEAMT" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntLineAmt" runat="server" ReadOnly="true" Width="80px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="12" Style="text-align: right">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLineAmt" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="105px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="105px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="HIDDEN_ACC_ID" AllowFiltering="false" DataField="ACC_ID">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAccID" runat="server" MaxLength="80" Text='<%# Bind("ACC_ID") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Width="230px">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAccID" runat="server" Text='<%# Eval("ACC_ID") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBillDtls"
                                        ConfirmTextFormatString="Are you sure you want to delete this line num - {0}?"
                                        ConfirmTextFields="LINE_NUM">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsBillDetails" runat="server"
                            DefaultContainerName="PayReceiv" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="BILL_DETAILS" Include="ACCOUNT"
                            OrderBy="it.LINE_NUM">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgBills" DbType="Int32" Name="BIL_ID" PropertyName="SelectedValue" />
                                <asp:Parameter DbType="Int32" Name="ACC_ID" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px; width: 100px;">
                        <asp:Label ID="lblPayments" Font-Name="segoe ui" fore-color="black" Font-Size="12px"
                            Font-Weight="500" Font-Bold="True" Text="Apply to Invoice" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <telerik:RadGrid ID="rgPayments" runat="server" DataSourceID="edsPayments" AllowSorting="true"
                            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="true"
                            GroupPanelPosition="Top" AllowFilteringByColumn="false" ResolvedRenderMode="Classic"
                            GridLines="None">
                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-FrozenColumnsCount="3">
                                <ClientEvents OnBatchEditOpened="rgPayments_OnBatchEditOpened" OnBatchEditOpening="rgPayments_OnBatchEditOpening" OnRowClick="rgPayments_OnRowClick"
                                    OnGridCreated="rgBills_OnGridCreated" OnCommand="rgPayments_OnCommand" OnBatchEditClosed="rgPayments_OnBatchEditClosed" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="validatePayments" />
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="PYM_ID" CommandItemDisplay="Top"
                                DataSourceID="edsPayments" EditMode="Batch">
                                <CommandItemSettings AddNewRecordText="Add Payment"></CommandItemSettings>
                                <BatchEditingSettings EditType="Row" />
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="BILL1.INV_NUM" FilterControlAltText="Filter INV_NUM column"
                                        DataType="System.String" HeaderText="Invoice #" SortExpression="BILL1.INV_NUM"
                                        UniqueName="INV_NUM" FilterControlWidth="100px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" style="border: 0px;">
                                                        <asp:ImageButton ID="imgBills" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            Width="20px" Height="20px" OnClientClick="return imgBills_OnClientClick(this);"
                                                            ToolTip="Search Invoices" />
                                                    </td>
                                                    <td valign="top" style="border: 0px;">
                                                        <telerik:RadTextBox ID="rtbBill" runat="server" Width="80px" TabIndex="31" MaxLength="10"
                                                            Style="text-transform: uppercase">
                                                            <ClientEvents OnKeyPress="RestrictEnterKey" OnBlur="rtbBill_OnBlur" />
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="border: 0px;">
                                                        <asp:ImageButton ID="imgDelete" runat="server" ImageUrl="~/Picture/Cancel.gif" Width="20px"
                                                            ToolTip="Delete Invoice" Height="20px" OnClientClick="return imgDelete_OnClientClick(this);"
                                                            Style="display: none;" />
                                                        <asp:HiddenField ID="hfBillID" runat="server" Value="" />
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:RequiredFieldValidator ID="rfvAcc" runat="server" Display="Dynamic" ControlToValidate="rtbBill"
                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validatePayments">Please select Invoice</asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblBill" runat="server" Text='<%# Eval("BILL1.INV_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                        DataType="System.Decimal" HeaderText="Amount Applied" SortExpression="AMOUNT"
                                        UniqueName="AMOUNT" FilterControlWidth="110px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntAmount" runat="server" Width="110px" ClientEvents-OnBlur="rntAmount_OnBlur"
                                                TabIndex="32" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                            </telerik:RadNumericTextBox>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAmount" runat="server" Display="Dynamic" ControlToValidate="rntAmount"
                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validatePayments">Please Enter Amount</asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAmount" runat="server" Text='<%# Eval("AMOUNT","{0:F2}") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn FilterControlAltText="Filter HIDDEN_AMOUNT column" DataType="System.Decimal"
                                        HeaderText="Amount" SortExpression="HIDDEN_AMOUNT" UniqueName="HIDDEN_AMOUNT"
                                        FilterControlWidth="80px" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblHiddenAmount" runat="server" Text='<%# Eval("AMOUNT") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn FilterControlAltText="Filter OPEN_AMOUNT column" DataType="System.Decimal"
                                        HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                        FilterControlWidth="80px" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblOpenAmount" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BIL_ID" FilterControlAltText="Filter BIL_ID column"
                                        UniqueName="HIDDEN_BIL_ID" DataType="System.Int32">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbBilID" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblBilID" runat="server" Text='<%# Eval("BIL_ID") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                        <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                        HeaderText="Application Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="260px"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Text='<%# Bind("MEMO") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Width="230px" TabIndex="33">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PYM_DATE" DataType="System.DateTime" FilterControlAltText="Filter Date column"
                                        HeaderText="Date" SortExpression="Date" UniqueName="Date" FilterControlWidth="80px"
                                        AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadDatePicker ID="rdpPaymentDate" runat="server" DbSelectedDate='<%# Bind("PYM_DATE","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy">
                                                <DateInput ID="diPayDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="34"></DateInput>
                                            </telerik:RadDatePicker>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaymentDate" runat="server" Display="Dynamic"
                                                ControlToValidate="rdpPaymentDate" ErrorMessage="RequiredFieldValidator" ForeColor="Red"
                                                ValidationGroup="validatePayments">Please Select Payment Date</asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDate" runat="server" Text='<%# Eval("PYM_DATE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BILL1.DATE_BILLED" DataType="System.DateTime"
                                        FilterControlAltText="Filter Date_Billed column" HeaderText="Date Billed" SortExpression="Date_Billed"
                                        UniqueName="Date_Billed" FilterControlWidth="80px" AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateBilled" runat="server" Text='<%# Eval("BILL1.DATE_BILLED","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BILL1.DATE_DUE" DataType="System.DateTime"
                                        FilterControlAltText="Filter Date_Due column" HeaderText="Date Due" SortExpression="Date_Due"
                                        UniqueName="Date_Due" FilterControlWidth="80px" AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateDue" runat="server" Text='<%# Eval("BILL1.DATE_DUE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BILL1.PO_NUM" FilterControlAltText="Filter PO_NUM column"
                                        HeaderText="PO Num" SortExpression="PO_NUM" UniqueName="PO_NUM" FilterControlWidth="200px"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPONum" runat="server" Text='<%# Eval("BILL1.PO_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="245px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BILL1.MEMO" FilterControlAltText="Filter BILL_MEMO column"
                                        HeaderText="Memo" SortExpression="BILL_MEMO" UniqueName="BILL_MEMO" FilterControlWidth="260px"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblBillMemo" runat="server" Text='<%# Eval("BILL1.MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBillApp"
                                        ConfirmTextFormatString="Are you sure you want to delete this application - {0}?"
                                        ConfirmTextFields="BILL1.INV_NUM">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsPayments" runat="server"
                            Include="BILL1" DefaultContainerName="PayReceiv" EnableFlattening="False" EnableInsert="True"
                            EnableDelete="True" EnableUpdate="True" EntitySetName="PAYMENTS" OrderBy="it.PYM_DATE desc">
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr align="center">
                    <td>
                        <asp:Label ID="lblErrPayments" runat="server" Text="" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwInvoiceList" runat="server" Title="Vendor Invoices" VisibleStatusbar="false"
                Width="680px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblInvoiceList" runat="server" width="100%">
                        <tr>
                            <td>
                                <asp:Label ID="lblInvNumber" runat="server" Text="Invoice # : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbInvNumber" runat="server" Width="100px" TabIndex="1" MaxLength="10"
                                    Style="text-transform: uppercase;" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblBilledDate" runat="server" Text="Date Billed : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpBilledDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy">
                                    <DateInput ID="DateInput1" runat="server" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblDueDate" runat="server" Text="Date Due : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpDueDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy">
                                    <DateInput ID="DateInput4" runat="server" TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblDateGL" runat="server" Text="GL Date : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpDateGL" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy">
                                    <DateInput ID="DateInput3" runat="server" TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                                    OnClientClicked="rbInvFind_OnClientClicked" TabIndex="5">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgInvoiceList" runat="server" AllowSorting="true" AllowPaging="false"
                                    Width="100%" Font-Size="8pt" EnableViewState="false">
                                    <ClientSettings ClientEvents-OnCommand="rgInvoiceList_OnCommand" Selecting-AllowRowSelect="true"
                                        Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgInvoiceList_OnRowSelected">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Invoices to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Invoice #" DataField="InvNum" SortExpression="InvNum"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="130px" ItemStyle-Width="130px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Open Amount" DataField="Balance" SortExpression="Open_Amount"
                                                DataFormatString="{0:C}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount" DataField="Amount" SortExpression="Amount"
                                                DataFormatString="{0:C}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date Billed" DataField="DateBilled" SortExpression="DateBilled"
                                                DataType="System.DateTime" DataFormatString="{0:MM/dd/yy}" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date Due" DataField="DateDue" SortExpression="DateDue"
                                                DataType="System.DateTime" DataFormatString="{0:MM/dd/yy}" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="PO Num" DataField="PONum" SortExpression="PONum"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="GL Date" DataField="GLDate" SortExpression="GLDate"
                                                DataType="System.DateTime" DataFormatString="{0:MM/dd/yy}" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="BillID" Visible="false" DataField="BillID">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="RNUM" Visible="false" DataField="RNUM">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
