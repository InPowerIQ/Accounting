<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EnterPayments.aspx.vb" Inherits="Payables_EnterPayments" %>

<%@ Register Src="~/Tools/ucBankAccounts.ascx" TagName="ucBankAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="fmEnterPayments" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpPayments" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmEnterPayments" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPayments" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEnterPayments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEnterPayments" LoadingPanelID="ralpPayments" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEnterPayments" runat="server">
            <script type="text/javascript">
                var rowIndex, rdpCheckDate;
                var backBtnFlag = "N";
                var pty_id, sumAmtToPay, invCount;
                var rwCloseFlag = "N";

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

                function ucBankAccReturn(BnkAccID, BnkAccCode, CashAccID, CashAccNum) {
                    if (BnkAccID == "")
                        document.getElementById("<%= hfBnkAccID.ClientID %>").value = "";
                    else {
                        document.getElementById("<%= hfBnkAccID.ClientID %>").value = BnkAccID;
                        document.getElementById("<%= hfBnkAccCode.ClientID %>").value = BnkAccCode;
                        if (CashAccID == "")
                            document.getElementById("<%= hfCashAccID.ClientID %>").value = "";
                        else
                            document.getElementById("<%= hfCashAccID.ClientID %>").value = CashAccID;
                    }
                }

                function rgParties_OnRowSelected(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var name = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "NAME").innerHTML;
                    var total_due = numberFormat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "total_due").innerHTML);
                    var fut_pay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfFutPay").value;
                    amtToPay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("lblAmtToPay");
                    hfAmtToPay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfAmtToPay");
                    lblNoOfInv = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("lblInvCount");
                    if (backBtnFlag == "N") {
                        if (total_due < 0) {
                            alert("Amount to Pay must be greater than zero");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else if (total_due == 0) {
                            alert("Amount to Pay must non-zero");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else if (fut_pay > 0) {
                            if (total_due - fut_pay <= 0) {
                                alert("Party '" + name + "' has payment on future date.");
                                masterTableView.deselectItem(args.get_itemIndexHierarchical());
                            }
                            else {
                                alert("Party '" + name + "' had already paid $" + fut_pay + " on future date. You can pay the remaining now.");
                                amtToPay.innerHTML = currencyFormat(total_due - fut_pay);
                                hfAmtToPay.value = total_due - fut_pay;
                            }
                        }
                        else {
                            amtToPay.innerHTML = currencyFormat(total_due);
                            hfAmtToPay.value = numberFormat(total_due);
                        }
                    }
                    else {
                        if (sumAmtToPay < 0) {
                            alert("Amount to Pay must be greater than zero");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else if ((sumAmtToPay < 0 && total_due > 0) || (sumAmtToPay > 0 && total_due < 0)) {
                            alert("Amount to Pay must match the positive/negative sign of the Balance");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else if (sumAmtToPay > total_due) {
                            alert("Amount to Pay must not be greater than the Balance");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else if (sumAmtToPay == 0) {
                            alert("Amount to Pay must non-zero");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                        else {
                            amtToPay.innerHTML = currencyFormat(sumAmtToPay);
                            hfAmtToPay.value = sumAmtToPay;
                            lblNoOfInv.innerHTML = invCount;
                        }
                        backBtnFlag = "N";
                    }
                }

                function rgParties_OnRowDeselected(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var row = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()];
                    var amtToPay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("lblAmtToPay");
                    var lblNoOfInv = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("lblInvCount");
                    var hfInvCount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfInvCount");
                    amtToPay.innerHTML = "";
                    lblNoOfInv.innerHTML = hfInvCount.value;
                    var pty_id = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfRowPtyID").value;
                    StoreBills(pty_id, "deselect");
                }

                function imgSrch_OnClientClick(sender, args) {
                    $find("<%= rtbInvNumber.ClientID %>").set_value("");
                    $find("<%= rdpInvDueDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpBilledDate.ClientID %>").set_selectedDate("");

                    document.getElementById("<%= hfPtyID.ClientID %>").value = document.getElementById(sender.id.replace("imgSearch", "hfRowPtyID")).value;
                    name = document.getElementById(sender.id.replace("imgSearch", "hfName")).value;
                    $find('<%= rwInvoices.ClientID %>').set_title(name + " - Invoices");
                    $find('<%= rwInvoices.ClientID %>').show();
                    rwCloseFlag = "N";
                    BindInvListGrid();

                    var row = sender.parentNode.parentNode;
                    rowIndex = row.rowIndex - 1;
                    $find('<%= rgParties.ClientID %>').get_masterTableView().deselectItem(rowIndex);
                    return false;
                }

                function BindInvListGrid() {
                    $find("<%= rtbSumAmt.ClientID %>").set_value("");
                    $find("<%= rtbSumBal.ClientID %>").set_value("");
                    $find("<%= rtbSumAmtToPay.ClientID %>").set_value("");

                    pty_id = document.getElementById("<%= hfPtyID.ClientID %>").value;
                    var date_due = $find('<%= rdpDueDate.ClientID %>').get_selectedDate().format("MM-dd-yyyy");
                    $find("<%= ralpPayments.ClientID %>").show("<%= rgInvoices.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%= rgInvoices.ClientID %>").get_masterTableView();
                    if ($find("<%= rtbInvNumber.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND InvNum like '" + $find("<%= rtbInvNumber.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpBilledDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND DateBilled = '" + $find("<%= rdpBilledDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    if ($find("<%= rdpInvDueDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND DateDue = '" + $find("<%= rdpInvDueDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    wsAccounting.GetInvoicesList(pty_id, date_due, "V", masterTableView.get_sortExpressions().toString(), filterCond, GetInvoicesListSuccess, GetInvoicesListFailure);
                }

                function GetInvoicesListSuccess(InvList) {
                    var rgInvoices = $find('<%= rgInvoices.ClientID %>');
                    var masterTable = rgInvoices.get_masterTableView();
                    tableView = $find('<%= rgInvoices.ClientID %>').get_masterTableView();
                    rowCount = tableView.get_dataItems().length;
                    if (InvList.length > 0) {
                        if (InvList[0].ErrMsg == "SUCCESS") {
                            for (i = 0; i < rowCount; i++) {
                                tableView.deselectItem(i);
                            }
                            masterTable.set_dataSource(InvList);
                            masterTable.dataBind();
                            tableView = $find('<%= rgInvoices.ClientID %>').get_masterTableView();
                            rowCount = tableView.get_dataItems().length;
                            for (i = 0; i < rowCount; i++) {
                                tableView.deselectItem(i);
                                tableView.selectItem(i);
                            }
                        }
                        else {
                            alert(InvList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    $find("<%= rwInvoices.ClientID %>").set_height(document.getElementById("<%= tblInvoices.ClientID %>").clientHeight + 50);
                    $find("<%= ralpPayments.ClientID %>").hide("<%= rgInvoices.ClientID %>");
                    validateAmount();
                }

                function StoreBills(text, value) {
                    var rlbBills = $find("<%= rlbBills.ClientID %>");
                    var matchItem = rlbBills.findItemByText(text);
                    if (value == "deselect") {
                        if (matchItem != null) {
                            rlbBills.trackChanges();
                            rlbBills.get_items().remove(matchItem);
                            rlbBills.commitChanges();
                        }
                    }
                    else {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(text);
                        item.set_value(value);
                        if (matchItem != null) {
                            rlbBills.trackChanges();
                            rlbBills.get_items().remove(matchItem);
                            rlbBills.commitChanges();
                        }
                        rlbBills.trackChanges();
                        rlbBills.get_items().add(item);
                        rlbBills.commitChanges();
                    }
                }

                function GetInvoicesListFailure() {
                    alert("Problem in retrieving Invoices List. Please contact Administrator.");
                }

                function EmptyGrid() {
                    $find('<%= rgInvoices.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgInvoices.ClientID %>').get_masterTableView().dataBind();
                }

                function rgInvoices_OnCommand(sender, args) {
                    args.set_cancel(true);
                    BindInvListGrid();
                }

                function rbBack_OnClientClicked() {
                    var validationValue = validateAmount();
                    sumAmtToPay = 0;
                    invCount = 0;
                    var bil_list;
                    tableView = $find('<%= rgInvoices.ClientID %>').get_masterTableView();
                    rowCount = tableView.get_dataItems().length;
                    for (count = 0; count < rowCount; count++) {
                        row = tableView.get_dataItems()[count];
                        if (row.get_selected() == true) {
                            bil_id = tableView.get_dataItems()[count].getDataKeyValue("BillID");
                            amt = numberFormat(tableView.get_dataItems()[count].findElement("rntbAmtToPay").value);
                            sumAmtToPay = parseFloat(sumAmtToPay) + parseFloat(amt);
                            invCount++;
                            if (bil_list == undefined)
                                bil_list = bil_id + "||" + amt;
                            else
                                bil_list = bil_list + "//" + bil_id + "||" + amt;
                        }
                    }
                    if (sumAmtToPay < 0) {
                        alert("Amount to Pay total should be greater than zero");
                        return false;
                    }
                    if (validationValue == "N")
                        return false;
                    backBtnFlag = "Y";
                    StoreBills(pty_id, bil_list);
                    $find('<%= rwInvoices.ClientID %>').close();
                    $find('<%= rgParties.ClientID %>').get_masterTableView().selectItem(rowIndex);
                    if (tableView.get_selectedItems().length > 10)
                        alert("The maximun number of invoices allowed on one check is 10.");
                }
                function validateAmount() {
                    tableView = $find('<%= rgInvoices.ClientID %>').get_masterTableView();
                    rowCount = tableView.get_dataItems().length;
                    for (count = 0; count < rowCount; count++) {
                        row = tableView.get_dataItems()[count];
                        amtToPay = parseFloat(numberFormat(tableView.get_dataItems()[count].findElement("rntbAmtToPay").value));
                        balance = parseFloat(numberFormat(tableView.get_dataItems()[count].findElement("Balance").innerHTML));
                        if ((balance < 0 && amtToPay > 0) || (balance > 0 && amtToPay < 0)) {
                            alert("Amount to Pay must match the positive/negative sign of the Balance");
                            return "N";
                        }
                        else if (amtToPay > balance) {
                            alert("Amount to Pay must not be greater than the Balance");
                            return "N";
                        }
                        else if (amtToPay == 0) {
                            alert("Amount to Pay must non-zero");
                            return "N";
                        }
                        else if (amtToPay < 0) {
                            alert("The Amount to Pay must be greater than zero");
                            return "N";
                        }
                    }
                    return "Y";
                }

                function rgInvoices_OnRowSelected(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var row = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()];
                    var inv_num = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "InvNum").innerHTML;
                    var balance = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("Balance").innerHTML;
                    var amtToPay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("rntbAmtToPay");
                    amtToPay.disabled = false;
                    var fut_pay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfInvFutPay").value;
                    bal_num = numberFormat(balance);
                    if (fut_pay == balance)
                        alert("Invoice " + inv_num + " has payment on future date.");
                    else if (fut_pay > 0) {
                        if (bal_num - fut_pay > 0) {
                            alert("Invoice " + inv_num + " had already paid $" + fut_pay + " on future date. You can pay the remaining now.");
                            amtToPay.value = currencyFormat(bal_num - fut_pay);
                            rgInvoices_SumAmount();
                        }
                        else {
                            alert("Invoice " + inv_num + " has payment on future date.");
                            masterTableView.deselectItem(args.get_itemIndexHierarchical());
                        }
                    }
                    else {
                        amtToPay.value = balance;
                        rgInvoices_SumAmount();
                    }
                }

                function rgInvoices_OnRowDeselected(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var row = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()];
                    var amtToPay = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("rntbAmtToPay");
                    amtToPay.disabled = true;
                    amtToPay.value = "";
                    rgInvoices_SumAmount();
                }

                function rgInvoices_SumAmount() {
                    var sumAmount = 0, sumBalance = 0, sumAmtToPay = 0;
                    tableView = $find('<%= rgInvoices.ClientID %>').get_masterTableView();
                    rowCount = tableView.get_dataItems().length;
                    for (count = 0; count < rowCount; count++) {
                        row = tableView.get_dataItems()[count];
                        amount = numberFormat(tableView.getCellByColumnUniqueName(row, "Amount").innerHTML);
                        sumAmount = parseFloat(sumAmount) + parseFloat(amount);
                        balance = numberFormat(tableView.get_dataItems()[count].findElement("Balance").innerHTML);
                        sumBalance = parseFloat(sumBalance) + parseFloat(balance);
                        if (row.get_selected() == true) {
                            AmtToPay = numberFormat(tableView.get_dataItems()[count].findElement("rntbAmtToPay").value);
                            sumAmtToPay = parseFloat(sumAmtToPay) + parseFloat(AmtToPay);
                        }
                    }
                    $find("<%= rtbSumAmt.ClientID %>").set_value(currencyFormat(sumAmount));
                    $find("<%= rtbSumBal.ClientID %>").set_value(currencyFormat(sumBalance));
                    $find("<%= rtbSumAmtToPay.ClientID %>").set_value(currencyFormat(sumAmtToPay));
                }

                function rgInvoices_OnGridCreated(sender, args) {
                    EmptyGrid();
                }

                function rgParties_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if ((browserWinHeight - 400) > dataHeight)
                        scrollArea.style.height = dataHeight + "px";
                    else
                        scrollArea.style.height = (browserWinHeight - 400) + "px";

                    var tableView = $find("<%= rgParties.ClientID %>").get_masterTableView();

                    var count = tableView.get_dataItems().length;
                    for (rowIndex = 0; rowIndex < count; rowIndex++) {
                        row = tableView.get_dataItems()[rowIndex];
                        invCount = tableView.get_dataItems()[rowIndex].findElement("lblInvCount").innerHTML;
                        total_due = numberFormat(tableView.getCellByColumnUniqueName(row, "total_due").innerHTML);
                        name = tableView.getCellByColumnUniqueName(row, "NAME").innerHTML;
                        if (parseFloat(total_due) < 0)
                            alert("The Balance Due for this vendor (" + name + ") is less than zero. A payment will not be created for this vendor.");
                        if (invCount > 10)
                            alert("The maximun number of invoices allowed on one check is 10.");
                    }
                }

                function rntbAmtToPay_OnBlur(sender, args) {
                    if (rwCloseFlag == "N") {
                        rntbAmtToPay = sender;
                        balance = document.getElementById(sender.get_id().replace("rntbAmtToPay", "Balance")).innerHTML;
                        fut_pay = document.getElementById(sender.get_id().replace("rntbAmtToPay", "hfInvFutPay")).value;
                        amtToPay = sender.get_value();
                        balance = numberFormat(balance);
                        if ((balance < 0 && amtToPay > 0) || (balance > 0 && amtToPay < 0)) {
                            alert("Amount to Pay must match the positive/negative sign of the Balance");
                            sender.focus();
                        }
                        else if (amtToPay > balance) {
                            alert("Amount to Pay must not be greater than the Balance");
                            sender.focus();
                        }
                        else if (amtToPay == 0) {
                            alert("Amount to Pay must non-zero");
                            sender.focus();
                        }
                        else if (amtToPay < 0) {
                            alert("The Amount to Pay must be greater than zero");
                            sender.focus();
                        }
                        else if (amtToPay > balance - fut_pay) {
                            alert("The amount cannot be more than the difference between balance and future paid amount");
                            sender.focus();
                        }
                        rgInvoices_SumAmount();
                    }
                }

                function rgInvoices_OnRowDataBound(sender, args) {
                    var balance = args.get_item().findElement("Balance");
                    balance.innerHTML = currencyFormat(args.get_dataItem()["Balance"]);
                    var future_pay = args.get_item().findElement("hfInvFutPay");
                    future_pay.value = args.get_dataItem()["future_pay"];
                    if (args.get_dataItem()["future_pay"] == args.get_dataItem()["Balance"]) {
                        var rntbAmtToPay = args.get_item().findElement("rntbAmtToPay");
                        rntbAmtToPay.disabled = true;
                    }
                }

                function rbCreateChecks_OnClientClicking(sender, args) {                    
                    sender.set_autoPostBack(true);
                    var tableView = $find("<%= rgParties.ClientID %>").get_masterTableView();
                    if (tableView.get_selectedItems().length == 0) {
                        alert("Please select Party.");
                        sender.set_autoPostBack(false);
                    }
                    else if (document.getElementById("<%= hfCashAccID.ClientID %>").value == "" && document.getElementById("<%= hfBnkAccID.ClientID %>").value != "") {
                        alert("Cash Account not found. Cannot create payments unless a GL Account is associated with this Bank Account");
                        sender.set_autoPostBack(false);
                    }
                    else {
                        var chk_due = $find('<%= rdpCheckDate.ClientID %>').get_selectedDate();
                        var due_date = $find('<%= rdpDueDate.ClientID %>').get_selectedDate();
                        var hfBnkAccID = document.getElementById("<%= hfBnkAccID.ClientID %>");
                        if (chk_due == null) {
                            alert("Check Date must be provided before creating Checks");
                            sender.set_autoPostBack(false);
                        }
                        if (due_date == null) {
                            alert("Due Date must be provided before creating Checks");
                            sender.set_autoPostBack(false);
                        }
                        if (hfBnkAccID.value == "") {
                            alert("Please select Bank before creating Checks");
                            sender.set_autoPostBack(false);
                        }
                        var count = tableView.get_dataItems().length;
                        for (rowIndex = 0; rowIndex < count; rowIndex++) {
                            row = tableView.get_dataItems()[rowIndex];
                            if (row.get_selected() == true) {
                                invCount = tableView.get_dataItems()[rowIndex].findElement("lblInvCount").innerHTML;
                                if (invCount > 10) {
                                    alert("The maximun number of invoices allowed on check is 10.");
                                    sender.set_autoPostBack(false);
                                }
                            }
                        }
                    }
                }

                function currencyFormat(number) {
                    var num = number.toString().split(".");
                    var wholeNum;
                    if (num[0].indexOf("-") != -1) {
                        wholeNum = num[0].replace("-", "");
                    }
                    else
                        wholeNum = num[0];
                    var decimal;
                    if (num[1] != undefined)
                        decimal = num[1];
                    else
                        decimal = "00";
                    if (num[0].indexOf("-") != -1)
                        return "-$" + wholeNum.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",") + "." + decimal;
                    else
                        return "$" + wholeNum.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",") + "." + decimal;
                }

                function numberFormat(currency) {
                    var curr = currency.toString().split(".");
                    var number = curr[0].replace(/[^0-9]/g, '');
                    if (curr[0].indexOf("-") != -1)
                        number = "-" + number;
                    if (curr[1] != undefined)
                        return number + "." + curr[1];
                    else
                        return number;
                }

                function rwInvoices_OnClientClose() {
                    rwCloseFlag = "Y";
                }

                function rbInvFind_OnClientClicked(sender, args) {
                    BindInvListGrid();
                }

                function rdpCheckDate_OnDateSelected(sender, args) {
                    rdpCheckDate = sender;
                    if (sender.get_selectedDate() != null)
                        wsAccounting.ValidateGLDate(sender.get_selectedDate().format("dd-MMM-yyyy"), ValidateGLDateSuccess, ValidateGLDateFailure);
                }

                function ValidateGLDateSuccess(returnVal) {
                    returnVal = returnVal.split("|");
                    if (returnVal[0] == "SUCCESS") {
                        if (returnVal[1] != "") {
                            alert(returnVal[1]);
                            rdpCheckDate.set_selectedDate("");
                        }
                    }
                    else {
                        alert(returnVal[1]);
                        rdpCheckDate.set_selectedDate("");
                    }
                }

                function ValidateGLDateFailure() {
                    alert("Problem in validating GL Date. Please Contact Administrator.");
                    rdpCheckDate.set_selectedDate("");
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                //Added GetRadWindow(), OpenWindow() functions by Karthika R on 07-Oct-2019
                function GetRadWindow() {
                    var oWindow = null;
                    if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                    else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                    return oWindow;
                }

                function OpenWindow() {
                    GetRadWindow().BrowserWindow.pageLoad();
                    var page = GetRadWindow().BrowserWindow.CheckWindowOpen("Payables/PrintChecks.aspx?Context=Redirect&FormValue=" + "" + document.getElementById("<%= hfBnkAccID.ClientID %>").value, document.getElementById("<%= hfBnkAccID.ClientID %>").value);
                    if (page != "already_exist")
                        GetRadWindow().BrowserWindow.openNewWindow("Payables/PrintChecks.aspx?Context=Redirect&Formvalue=" + "" + document.getElementById("<%= hfBnkAccID.ClientID %>").value, "Print Checks", null);
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadWindowManager ID="rwmEnterPymts" runat="server" Behaviors="Minimize, Close, Maximize">
        </telerik:RadWindowManager>
        <table id="tblEnterPayments" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <UC:ucBankAccounts ID="ucBankAccounts" runat="server" />
                    <asp:HiddenField ID="hfBnkAccID" runat="server" Value="" />
                    <asp:HiddenField ID="hfCashAccID" runat="server" Value="" />
                </td>
            </tr>
            <tr>
                <td style="padding-left: 125px;">
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblDueDate" runat="server" Text="Due Date:"></asp:Label>
                                &nbsp;<telerik:RadDatePicker ID="rdpDueDate" runat="server" Width="100px" AutoPostBack="true"
                                    MinDate="01/01/1900" MaxDate="01/01/3000">
                                    <DateInput ID="diDueDate" runat="server" DateFormat="MM/dd/yy" DisplayDateFormat="MM/dd/yy" TabIndex="11">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                &nbsp;&nbsp;&nbsp;<asp:CheckBox ID="cbSelectAll" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblSelectAll" runat="server" Text="Select All"></asp:Label>
                            </td>
                            <td>
                                &nbsp;&nbsp;&nbsp;<asp:Label ID="lblChkDate" runat="server" Text="Check Date:"></asp:Label>
                                &nbsp;<telerik:RadDatePicker ID="rdpCheckDate" runat="server" Width="100px" ClientEvents-OnDateSelected="rdpCheckDate_OnDateSelected"
                                    MinDate="01/01/1900" MaxDate="01/01/3000">
                                    <DateInput ID="diCheckDate" runat="server" DateFormat="MM/dd/yy" DisplayDateFormat="MM/dd/yy" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgParties" runat="server" DataSourceID="sdsParties" Width="100%" AllowSorting="true"
                        GroupPanelPosition="Top" AutoGenerateColumns="False" AllowMultiRowSelection="True"
                        AllowFilteringByColumn="true" ResolvedRenderMode="Classic">
                        <ClientSettings ClientEvents-OnRowSelected="rgParties_OnRowSelected" ClientEvents-OnRowDeselected="rgParties_OnRowDeselected"
                            ClientEvents-OnGridCreated="rgParties_OnGridCreated">
                            <Selecting AllowRowSelect="True"></Selecting>
                            <Scrolling AllowScroll="true" FrozenColumnsCount="5" UseStaticHeaders="true" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView Width="100%" DataKeyNames="PTY_ID">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlWidth="250px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Name" UniqueName="NAME">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="total_due" FilterControlWidth="90px" DataFormatString="{0:C}"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter column column" HeaderText="Total Due"
                                    UniqueName="total_due">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bil_paid_amount" FilterControlWidth="90px" Visible="false"
                                    FilterControlAltText="Filter column column" HeaderText="bil_paid_amount" UniqueName="bil_paid_amount">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn1 column"
                                    AllowFiltering="false" FilterControlWidth="90px" HeaderText="Amount to Pay" UniqueName="AmtToPay">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmtToPay" runat="server" SkinID="NoBold"></asp:Label>
                                        <asp:HiddenField ID="hfAmtToPay" runat="server" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="invoice_count" FilterControlAltText="Filter TemplateColumn2 column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="90px" HeaderText="# of Invoices"
                                    UniqueName="NoOfInv">
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvCount" runat="server" Text='<%# Eval("invoice_count") %>' SkinID="custom"
                                            Style="vertical-align: top;"></asp:Label>
                                        <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                            Width="20px" OnClientClick="return imgSrch_OnClientClick(this, '');" ToolTip="Search Invoice" />
                                        <asp:HiddenField ID="hfRowPtyID" runat="server" Value='<%# Eval("PTY_ID") %>' />
                                        <asp:HiddenField ID="hfInvCount" runat="server" Value='<%# Eval("invoice_count") %>' />
                                        <asp:HiddenField ID="hfFutPay" runat="server" Value='<%# Eval("future_pay") %>' />
                                        <asp:HiddenField ID="hfName" runat="server" Value='<%# Eval("name") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="PARTY_NUM" FilterControlWidth="90px" FilterControlAltText="Filter column1 column"
                                    AutoPostBackOnFilter="true" HeaderText="Vendor ID" UniqueName="PARTY_NUM">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ADDRESS" FilterControlWidth="250px" FilterControlAltText="Filter column2 column"
                                    AutoPostBackOnFilter="true" HeaderText="Address" UniqueName="ADDRESS">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ADDRESS_2" FilterControlWidth="250px" FilterControlAltText="Filter column3 column"
                                    AutoPostBackOnFilter="true" HeaderText="Line 2" UniqueName="ADDRESS_2">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CITY" FilterControlWidth="110px" FilterControlAltText="Filter column4 column"
                                    AutoPostBackOnFilter="true" HeaderText="City" UniqueName="CITY">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="STATE" FilterControlWidth="90px" FilterControlAltText="Filter column5 column"
                                    AutoPostBackOnFilter="true" HeaderText="State" UniqueName="STATE">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ZIP" FilterControlWidth="90px" FilterControlAltText="Filter column6 column"
                                    AutoPostBackOnFilter="true" HeaderText="Zip" UniqueName="ZIP">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ZIP_EXT" FilterControlWidth="90px" FilterControlAltText="Filter column7 column"
                                    AutoPostBackOnFilter="true" HeaderText="Zip Ext" UniqueName="ZIP_EXT">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsParties" runat="server" ProviderName="Oracle.DataAccess.Client"
                        SelectCommand=" SELECT 
                                        name || NVL2(name_f,', ' || name_f, NULL) || NVL2(name_mi,' ' || name_mi, NULL) name,                                                                                                                    
                                        party_num,
                                        pty_id,
                                        SUM(total_due) total_due,
                                        SUM(invoice_count) invoice_count,
                                        SUM(bil_paid_amount) bil_paid_amount,
                                        address,
                                        address_2,
                                        city,
                                        state,
                                        zip,
                                        zip_ext,
                                        SUM(bil_paid_amount) future_pay
                                       FROM 
                                        (SELECT 
                                        p.name,
                                        p.name_f,
                                        p.name_mi, 
                                        p.party_num, 
                                        (SELECT SUM(bil_pkg.bil_balance(bs.bil_id, SYSDATE)) FROM bills	bs WHERE bs.bil_id = b.bil_id) total_due,
                                        (SELECT COUNT(inv_num) FROM bills bs WHERE bs.bil_id = b.bil_id) invoice_count,
                                        (SELECT SUM(py.amount)
                                            FROM    
                                                payments    py
                                                JOIN bills  bb  ON (bb.bil_id=py.bil_id)
                                            WHERE
                                                bb.bil_id=b.bil_id                                                
                                                AND py.pym_date = (SELECT MAX(py.pym_date) FROM payments pys WHERE pys.pym_id=py.pym_id AND pys.pym_date &gt; SYSDATE)) bil_paid_amount,
                                        p.address, 
                                        p.address_2, 
                                        p.city, 
                                        p.state, 
                                        p.zip, 
                                        p.zip_ext, 
                                        p.pty_id                                        
                                    FROM
                                        parties p   
                                        JOIN bills b ON (b.pty_id=p.pty_id)                                    
                                    WHERE
                                        b.bil_type='V'
                                        AND b.date_due BETWEEN '01-JAN-07' AND :P_DUE_DATE
                                        AND b.memo_type is NULL
                                        AND (SELECT SUM(ROUND(NVL(qty * price,0),2)) FROM bill_details WHERE bil_id = b.bil_id) -
                                            (
                                                (SELECT NVL(SUM(p.amount),0) FROM payments p JOIN receipts r ON (r.rcp_id = p.rcp_id) WHERE p.bil_id = b.bil_id AND r.gl_date &lt;= SYSDATE AND p.pym_type='C') +
                                                (SELECT NVL(SUM(p.amount),0) FROM payments p JOIN bills bil ON (bil.bil_id = p.bil_id) WHERE p.bil_id_applied_memo = b.bil_id AND bil.gl_date &lt;= SYSDATE AND p.pym_type IN('C','V')) +
                                                (SELECT NVL(SUM(p.amount),0) FROM payments p JOIN bills bb ON (bb.bil_id = p.bil_id) WHERE p.bil_id_applied_memo = b.bil_id AND bb.gl_date &lt;= SYSDATE AND p.pym_type IN('C','V')) +
                                                (SELECT NVL(SUM(p.amount),0) FROM payments p JOIN chk_regs c ON (c.ckr_id = p.ckr_id) WHERE p.bil_id = b.bil_id AND c.gl_date &lt;= SYSDATE AND p.pym_type='V')
                                            ) &gt; 0)                                       
                                     GROUP BY
                                        name, name_f, name_mi, party_num, address, address_2, city, state, zip, zip_ext, pty_id
                                     ORDER BY name, name_f, name_mi">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rdpDueDate" PropertyName="SelectedDate" Name=":P_DUE_DATE" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>           
            <tr>
                <td align="center">
                    <br />
                    <telerik:RadButton ID="rbCreateChecks" runat="server" Text="Create Select Checks" TabIndex="13"
                        Font-Bold="true" Width="200px" AutoPostBack="true" OnClientClicking="rbCreateChecks_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwInvoices" runat="server" Behaviors="Close,Move" EnableShadow="true"
                        Modal="true" VisibleStatusbar="false" Opacity="100" Width="730px" OnClientClose="rwInvoices_OnClientClose">
                        <ContentTemplate>
                            <table id="tblInvoices" runat="server">
                                <tr>
                                    <td align="right">
                                        <asp:Label ID="lblInvNumber" runat="server" Text="Invoice # : "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbInvNumber" runat="server" Width="100px" TabIndex="1" MaxLength="10"
                                            Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td align="right">
                                        <asp:Label ID="lblBilledDate" runat="server" Text="Date Billed : "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpBilledDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yyyy" >
                                            <DateInput ID="diBilledDate" runat="server" TabIndex="2">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td align="right">
                                        <asp:Label ID="lblInvDueDate" runat="server" Text="Date Due : "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpInvDueDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy" >
                                            <DateInput ID="diInvDueDate" runat="server" TabIndex="3">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6" align="center">
                                        <telerik:RadButton ID="rbInvFind" runat="server" Text="Find" AutoPostBack="false"
                                            OnClientClicked="rbInvFind_OnClientClicked" TabIndex="4">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6">
                                        <telerik:RadGrid ID="rgInvoices" runat="server" AutoGenerateColumns="false" Width="100%"
                                            AllowSorting="true" AllowMultiRowSelection="true" PageSize="100">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnCommand="rgInvoices_OnCommand" OnRowSelected="rgInvoices_OnRowSelected"
                                                    OnRowDeselected="rgInvoices_OnRowDeselected" OnGridCreated="rgInvoices_OnGridCreated"
                                                    OnRowDataBound="rgInvoices_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView ClientDataKeyNames="BillID">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="InvNum" FilterControlAltText="Filter column column"
                                                        HeaderText="Invoice #" UniqueName="InvNum">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DateBilled" FilterControlAltText="Filter column column"
                                                        HeaderText="Date Billed" DataFormatString="{0:MM/dd/yy}" UniqueName="DateBilled">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DateDue" FilterControlAltText="Filter column column"
                                                        HeaderText="Date Due" DataFormatString="{0:MM/dd/yy}" UniqueName="DateDue">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Amount" DataFormatString="{0:C}" FilterControlAltText="Filter column column"
                                                        HeaderText="Amount">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="Balance" HeaderText="Balance" UniqueName="Balance">
                                                        <ItemTemplate>
                                                            <asp:Label ID="Balance" runat="server" SkinID="NoBold"></asp:Label>
                                                            <asp:HiddenField ID="hfInvFutPay" runat="server" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Amount to Pay" UniqueName="AmtToPay">
                                                        <ItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbAmtToPay" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                Width="95px" Type="Currency">
                                                                <ClientEvents OnBlur="rntbAmtToPay_OnBlur" OnKeyPress="RestrictEnterKey" />
                                                            </telerik:RadNumericTextBox>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="bil_paid_amount" DataFormatString="{0:C}" FilterControlAltText="Filter column column"
                                                        HeaderText="bil_paid_amount" Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridClientSelectColumn HeaderText="Select?">
                                                        <HeaderStyle Width="15px" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridClientSelectColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6" style="padding-left: 343px;">
                                        <telerik:RadTextBox ID="rtbSumAmt" Width="100px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                            Enabled="false">
                                        </telerik:RadTextBox>
                                        <telerik:RadTextBox ID="rtbSumBal" Width="98px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                            Enabled="false">
                                        </telerik:RadTextBox>
                                        <telerik:RadTextBox ID="rtbSumAmtToPay" Width="100px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                            Enabled="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr align="center">
                                    <td colspan="6">
                                        <telerik:RadButton ID="rbBack" runat="server" Text="Back" Font-Bold="true" Width="100px" TabIndex="5"
                                            AutoPostBack="false" OnClientClicked="rbBack_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadListBox ID="rlbBills" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfPtyID" runat="server" Value="" />
        <asp:HiddenField ID="hfBnkAccCode" runat="server" Value="" />
    </div>
    </form>
</body>
</html>
