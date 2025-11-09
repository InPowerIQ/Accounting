<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EnterInvoices.aspx.vb" Inherits="Payables_EnterInvoices"
    EnableEventValidation="false" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartyDetails.ascx" TagName="ucPartyDetails" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttachment" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadInput, .RadInputMgr {
            vertical-align: top !important;
        }

        #rgBillDetails .rgBatchCurrent {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="frmEnterInvoices" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpEnterInvoices" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmEnterInvoices" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramEnterInvoices" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEnterInvoices">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEnterInvoices" LoadingPanelID="ralpEnterInvoices" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnRebind">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEnterInvoices" LoadingPanelID="ralpEnterInvoices" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnAttach">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="divAttach" LoadingPanelID="ralpEnterInvoices" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbEnterInvoices" runat="server">
                <script type="text/javascript" language="javascript">
                    var GLDate = "", dateFlag = "Y", GLDateFlag = "Y", GLSelectedDate = "", GLOldDate = "";
                    var currEditRow, AccNumSearch;
                    var repGrpRowCnt = 0;
                    var grpUsgGridMode = "", valIndex, openIndex, valSuccFlag = "Y";
                    var AllowRowSelect = "Y", SelectedIndex;

                    function pageLoad(sender, args) {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function ucPartyDetailsReturn(ptyID, accID, accNum, accName) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = ptyID;
                        document.getElementById("<%= hfPtyAccID.ClientID %>").value = accID;
                        document.getElementById("<%= hfPtyAccNum.ClientID %>").value = accNum;
                        document.getElementById("<%= hfPtyAccName.ClientID %>").value = accName;
                        document.getElementById("<%=btnRebind.ClientID %>").click();
                    }

                    function imgAddBillRow_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($telerik.findElement(rgBillDetails.get_element(), "lnkDtlShowFilter").innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                    }

                    function imgNextRec_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($telerik.findElement(rgBillDetails.get_element(), "lnkDtlShowFilter").innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                        repGrpRowCnt = ++document.getElementById('<%= hfRowNum.ClientID %>').value;
                        document.getElementById('<%= hfRowNum.ClientID %>').value = repGrpRowCnt;
                    }

                    function imgPrevRec_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($telerik.findElement(rgBillDetails.get_element(), "lnkDtlShowFilter").innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                        repGrpRowCnt = document.getElementById('<%= hfRowNum.ClientID %>').value - 1;
                        document.getElementById('<%= hfRowNum.ClientID %>').value = repGrpRowCnt;
                    }

                    function imgInvoiceFind_OnClientClick(sender) {
                        var rgBills = $find("<%= rgBills.ClientID%>");
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($telerik.findElement(rgBillDetails.get_element(), "lnkDtlShowFilter").innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                        $find("<%= rtbInvNumber.ClientID %>").set_value("");
                        $find("<%= rdpBilledDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rdpDueDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rdpDateGL.ClientID %>").set_selectedDate(null);
                        $find("<%= rgInvoiceList.ClientID %>").clearSelectedItems();
                        $find("<%= rwInvoiceList.ClientID %>").show();
                        BindInvListGrid();
                        return false;
                    }

                    function rbInvFind_OnClientClicked(sender, args) {
                        BindInvListGrid();
                    }

                    function TextBoxKeyPress(sender, event) {
                        if (event.keyCode == 13 || event.keyCode == 10) {
                            BindInvListGrid();
                        }
                    }

                    function BindInvListGrid() {
                        $find("<%= ralpEnterInvoices.ClientID %>").show("<%= rgInvoiceList.ClientID %>");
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

                        wsAccounting.GetInvoicesList(document.getElementById("<%= hfPtyID.ClientID %>").value, "", 'V', masterTableView.get_sortExpressions().toString(), filterCond, GetInvoicesListSuccess, GetInvoicesListFailure);
                    }

                    function GetInvoicesListSuccess(InvoicesList) {
                        var rgInvoiceList = $find("<%= rgInvoiceList.ClientID %>").get_masterTableView();

                        if (InvoicesList.length > 0) {
                            if (InvoicesList[0].ErrMsg == "SUCCESS") {
                                rgInvoiceList.set_dataSource(InvoicesList);
                                rgInvoiceList.dataBind();
                            }
                            else {
                                alert(InvoicesList[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyInvListGrid();
                        }
                        $find("<%= rwInvoiceList.ClientID %>").set_height(document.getElementById("<%= tblInvoiceList.ClientID %>").clientHeight + 50);
                        $find("<%= ralpEnterInvoices.ClientID %>").hide("<%= rgInvoiceList.ClientID %>");
                        return false;
                    }

                    function GetInvoicesListFailure(result) {
                        $find("<%= ralpEnterInvoices.ClientID %>").hide("<%= rgInvoiceList.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function EmptyInvListGrid() {
                        $find("<%= rgInvoiceList.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgInvoiceList.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= rwInvoiceList.ClientID %>").set_height(document.getElementById("<%= tblInvoiceList.ClientID %>").clientHeight + 50);
                    }

                    function rgInvoiceList_OnCommand(sender, args) {
                        BindInvListGrid();
                        args.set_cancel(true);
                    }

                    function rgInvoiceList_OnRowSelected(sender, args) {
                        $find("<%= rwInvoiceList.ClientID %>").close();
                        document.getElementById("<%= hfRowNum.ClientID %>").value = args.get_item().get_dataItem()["RNUM"] - 1;
                        $find("<%= rgBills.ClientID %>").get_masterTableView().rebind();
                    }

                    function rgBills_OnCommand(sender, args) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgBills")) {
                                args.set_cancel(true);
                            }
                        }
                        if (args.get_commandName() == "Edit") {
                            if (rgBillDetails.get_masterTableView().get_dataItems().length != 0) {
                                if ((rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView()))) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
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
                        var decideHt = browserWinHeight - 320;
                        if (decideHt < 50)
                            decideHt = 50;
                        if (sender.get_id() == "rgBillDetails") {
                            if ($telerik.findElement($find("<%= rgBillDetails.ClientID%>").get_element(), "lnkDtlShowFilter").innerHTML == "Show Filter") {
                                var BillDtlsGridHt = decideHt * 0.7;
                            }
                            else {
                                var BillDtlsGridHt = decideHt * 0.6;
                            }
                        }
                        var BillscrollArea = sender.GridDataDiv;
                        var BilldataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (BillscrollArea != null) {
                            if (decideHt > BilldataHeight) {
                                BillscrollArea.style.height = BilldataHeight + 17 + "px";
                            }
                            else {
                                BillscrollArea.style.height = decideHt + "px";
                            }
                        }

                        if ($find("<%= rgBillDetails.ClientID %>") != null) {
                            var BillDtlsScrollArea = $find("<%= rgBillDetails.ClientID %>").GridDataDiv;
                            var BillDtlsdataHeight = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_element().clientHeight;

                            if (BillDtlsScrollArea != null) {
                                if (decideHt > BillDtlsdataHeight) {
                                    BillDtlsScrollArea.style.height = BillDtlsdataHeight + 17 + "px";
                                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                                    $find("<%= rgBillDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    BillDtlsScrollArea.style.height = decideHt + 17 + "px";
                                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgBillDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = BillDtlsScrollArea.getElementsByTagName("table")[0].clientWidth + 20 + "px";
                                }
                            }
                        }
                    }

                    //Added by Jone Selas N on 23-Feb-2018
                    function rgBills_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    //Added by Jone Selas N on 23-Feb-2018
                    // To restrict postback and select the row in rgBills
                    function rgBills_OnRowSelecting(sender, args) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        if (AllowRowSelect == "Y") {
                            if (rgBillDetails.get_masterTableView().get_dataItems().length != 0) {
                                if ((rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                                    args.set_cancel(true);
                                    AllowRowSelect = "N";
                                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                    AllowRowSelect = "Y"
                                }
                            }
                        }
                    }

                    function rdpDateBilled_OnKeyPress(sender, args) {
                        dateFlag = "Y";
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                        if (sender.get_value() == "") {
                            rgBills_OnGridCreated($find("<%= rgBills.ClientID %>"), '');
                        }
                    }

                    function rdpDateBilled_OnPopupOpening(sender, args) {
                        dateFlag = "Y";
                    }

                    function rdpDateBilled_OnValueChanged(sender, args) {
                        if (dateFlag == "Y") {
                            GLDate = $find(sender.get_id().replace("rdpDateBilled", "rdpGLDate"));
                            if (args.get_newValue() != "") {
                                if (GLDate.get_selectedDate() == null) {
                                    PageMethods.ManageGLDate(args.get_newValue(), ManageGLDateSuccess, ManageGLDateFailure);
                                    return false;
                                }
                                else if (GLDate.get_selectedDate() != args.get_newValue()) {
                                    dateFlag = "N";
                                    sender.set_selectedDate(new Date(args.get_newValue()));
                                    alert("You have changed the Date Billed.  The Due Date and GL Date are set to " + args.get_newValue());
                                    $find(sender.get_id().replace("rdpDateBilled", "rdpDateDue")).set_selectedDate(new Date(args.get_newValue()));
                                    GLDate.set_selectedDate(new Date(args.get_newValue()));
                                }
                            }
                        }
                    }

                    function ManageGLDateSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            dateFlag = "N";
                            $telerik.findControl(document, "rdpDateBilled").set_selectedDate(new Date(result.split("|")[1]));
                            GLDate.set_selectedDate(new Date(result.split("|")[2]));
                        } else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function ManageGLDateFailure(result) {
                        alert(result.get_message());
                    }

                    function rdpGLDate_OnKeyPress(sender, args) {
                        GLDateFlag = "Y";
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }

                    function rdpGLDate_OnPopupOpening(sender, args) {
                        GLDateFlag = "Y";
                    }

                    function rdpGLDate_OnValueChanged(sender, args) {
                        if (GLDateFlag == "Y") {
                            GLDate = $find(sender.get_id());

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
                                GLDate.set_selectedDate(GLOldDate);
                            }
                            else {
                                GLDateFlag = "N";
                                GLDate.set_selectedDate(GLSelectedDate);
                            }
                        } else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function ValidateGLDateFailure(result) {
                        alert(result.get_message());
                    }

                    function rgBillDetails_OnCommand(sender, args) {
                        if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                            if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                                alert("Please select Vendor");
                                args.set_cancel(true);
                            }
                            if ($find("<%= rgBillDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBillDetails.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function OnBatchEditOpened(sender, args) {
                        if (args.get_columnUniqueName() == "QTY") {
                            openIndex = args.get_row().control.get_itemIndexHierarchical();
                            Qty = $telerik.findElement(args.get_cell(), "rntQty");
                            if ($find(Qty.id).get_value() == "")
                                $find(Qty.id).set_value(1);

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

                        if (args.get_columnUniqueName() == "ACC_NUM") {
                            var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                            AccNum = $find($telerik.findElement(args.get_cell(), "rtbAccNum").id);
                            if (AccNum.get_value() == "") {
                                AccNum.set_value(document.getElementById("<%= hfPtyAccNum.ClientID %>").value);
                                sender.get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) - parseInt(firstIndex)].get_element().cells[6].innerHTML = document.getElementById("hfPtyAccName").value;
                            }
                        }

                        if (args.get_columnUniqueName() == "LINEAMT") {
                            $telerik.findControl(args.get_row(), "rtbItemCode").get_element().focus();
                            rgBills_OnGridCreated($find("<%= rgBills.ClientID %>"), '');
                        }
                        
                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined)
                            var rntPaidAmount = $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "PaidAmount").firstElementChild.id.split("_wrapper")[0]);

                        if (grpUsgGridMode == "Edit") {
                            if (rntPaidAmount.get_value() != "" && rntPaidAmount.get_value() != "0") {
                                if (args.get_columnUniqueName() == "ITEM_CODE") {
                                    $telerik.findControl(args.get_cell(), "rtbItemCode")._textBoxElement.readOnly = true;
                                }
                                if (args.get_columnUniqueName() == "ITEM_DESCRIPTION") {
                                    $telerik.findControl(args.get_cell(), "rtbItemDesc")._textBoxElement.readOnly = true;
                                }
                                if (args.get_columnUniqueName() == "QTY") {
                                    $telerik.findControl(args.get_cell(), "rntQty")._textBoxElement.readOnly = true;
                                }
                                if (args.get_columnUniqueName() == "PRICE") {
                                    $telerik.findControl(args.get_cell(), "rntPrice")._textBoxElement.readOnly = true;
                                }
                                if (valSuccFlag = "Y") {
                                    if (args.get_columnUniqueName() == "ACC_NUM") {
                                        $telerik.findControl(args.get_cell(), "rtbAccNum")._textBoxElement.readOnly = true;
                                        $telerik.findElement(args.get_row().control.get_element(), "imgDefAcc").style.display = "none";
                                    }
                                }
                            }
                            else {
                                if (args.get_columnUniqueName() == "ITEM_CODE") {
                                    $telerik.findControl(args.get_cell(), "rtbItemCode")._textBoxElement.readOnly = false;
                                }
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
                                    $telerik.findControl(args.get_cell(), "rtbAccNum")._textBoxElement.readOnly = true;
                                    $telerik.findElement(args.get_row().control.get_element(), "imgDefAcc").style.display = "none";
                                }
                            }
                        }
                        else {
                            if (args.get_columnUniqueName() == "ITEM_CODE") {
                                $telerik.findControl(args.get_cell(), "rtbItemCode")._textBoxElement.readOnly = false;
                            }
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

                    function OnBatchEditOpening(sender, args) {
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            if (args.get_columnUniqueName() == "LINEAMT") {
                                alert("Please select Vendor");
                            }
                            args.set_cancel(true);
                        }

                        else if ($find("<%= rgBills.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            if (args.get_columnUniqueName() == "LINEAMT") {
                                alert("Please add/select Invoice");
                            }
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

                    function rgBillDetails_OnBatchEditClosed(sender, args) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        if (args.get_columnUniqueName() == "QTY") {
                            if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                                for (var i = 0; i < rgBillDetails.get_masterTableView().get_dataItems().length; i++) {
                                    var row = rgBillDetails.get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        rgBillDetails.get_masterTableView().getCellByColumnUniqueName(row, "DeleteBillDtls").style.visibility = "";
                                    else
                                        break;
                                }
                            }
                        }
                    }

                    function rntQty_OnBlur(sender, args) {
                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined) {

                            var amtValue = "0";
                            for (var i = 0; i < $find("rgBillDetails").get_masterTableView().get_dataItems().length; i++) {
                                if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice") != null) {
                                    if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value() != "") {
                                        amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("QTY_rntQty").get_value()) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value()));
                                    }
                                } else {
                                    var bilDtlRow = $find("rgBillDetails").get_masterTableView().get_dataItems()[i];
                                    var QTY_dbCell = bilDtlRow.get_cell("QTY");
                                    var QTY = $find("rgBillDetails").get_batchEditingManager().getCellValue(QTY_dbCell);

                                    var PRICE_dbCell = bilDtlRow.get_cell("PRICE");
                                    var PRICE = $find("rgBillDetails").get_batchEditingManager().getCellValue(PRICE_dbCell);

                                    amtValue = parseFloat(amtValue) + (parseFloat(QTY) * parseFloat(PRICE));
                                }
                            }

                            $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Amount").firstElementChild.id.split("_wrapper")[0]).set_value(amtValue);
                            $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Balance").firstElementChild.id.split("_wrapper")[0]).set_value(amtValue);

                            $find(sender.get_id().replace("QTY_rntQty", "LINEAMT_rntLineAmt")).set_value(parseFloat(sender.get_value()) * parseFloat($find(sender.get_id().replace("QTY_rntQty", "PRICE_rntPrice")).get_value()));
                        }
                    }

                    function rntPrice_OnBlur(sender, args) {
                        var row = $find("rgBills").get_masterTableView().get_selectedItems()[0];
                        if (row != undefined) {

                            var amtValue = "0";
                            for (var i = 0; i < $find("rgBillDetails").get_masterTableView().get_dataItems().length; i++) {
                                if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice") != null) {
                                    if ($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value() != "") {
                                        amtValue = parseFloat(amtValue) + (parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("QTY_rntQty").get_value()) * parseFloat($find("rgBillDetails").get_masterTableView().get_dataItems()[i].findControl("PRICE_rntPrice").get_value()));
                                    }
                                } else {
                                    var bilDtlRow = $find("rgBillDetails").get_masterTableView().get_dataItems()[i];
                                    var QTY_dbCell = bilDtlRow.get_cell("QTY");
                                    var QTY = $find("rgBillDetails").get_batchEditingManager().getCellValue(QTY_dbCell);

                                    var PRICE_dbCell = bilDtlRow.get_cell("PRICE");
                                    var PRICE = $find("rgBillDetails").get_batchEditingManager().getCellValue(PRICE_dbCell);

                                    amtValue = parseFloat(amtValue) + (parseFloat(QTY) * parseFloat(PRICE));
                                }
                            }

                            $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Amount").firstElementChild.id.split("_wrapper")[0]).set_value(amtValue);
                            $find($find("rgBills").get_masterTableView().getCellByColumnUniqueName(row, "Balance").firstElementChild.id.split("_wrapper")[0]).set_value(amtValue);

                            $find(sender.get_id().replace("PRICE_rntPrice", "LINEAMT_rntLineAmt")).set_value(parseFloat(sender.get_value()) * parseFloat($find(sender.get_id().replace("PRICE_rntPrice", "QTY_rntQty")).get_value()));
                        }
                    }

                    function ibAddDtl_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        var rgBills = $find("<%= rgBills.ClientID%>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if ($telerik.findElement(rgBillDetails.get_element(), "lnkDtlShowFilter").innerHTML == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        if (valSuccFlag == "Y") {
                            grpUsgGridMode = "Insert";
                            rgBillDetails.get_masterTableView().fireCommand("InitInsert", "");
                        }
                        return false;
                    }

                    function OnRowClick(sender, args) {
                        if (args.get_itemIndexHierarchical() > -1)
                            grpUsgGridMode = "Edit";
                        else
                            grpUsgGridMode = "Insert";
                    }

                    function imgDefAcc_OnClientClick(sender) {
                        currEditRow = $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        AccNumSearch = $find(sender.id.replace("imgDefAcc", "rtbAccNum"));
                        ucAccSearch("DECODE(Category,'EXPENSE',1,2),AccNum", "");
                        return false;
                    }

                    function ucAccSearchReturn(acc_id, acc_num, acc_name) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID%>");
                        if (rgBillDetails.get_batchEditingManager().get_currentlyEditedRow() == null)
                            rgBillDetails.get_batchEditingManager().openRowForEdit(currEditRow);

                        AccNumSearch.set_value(acc_num);

                        var firstIndex = rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        rgBillDetails.get_masterTableView().get_dataItems()[parseInt(openIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = acc_name;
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

                    function ibSaveChange_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        var rgBills = $find("<%= rgBills.ClientID %>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if (!rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("No Changes to save");
                            return false;
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        if (valSuccFlag == "Y") {
                            rgBillDetails.get_batchEditingManager().saveChanges(rgBillDetails.get_masterTableView());
                        }
                        return false;
                    }

                    function ibCancelChange_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        var rgBills = $find("<%= rgBills.ClientID %>");
                        valSuccFlag = "Y";
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                    }

                    function lnkDtlShowFilter_OnClientClick(sender, args) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        var rgBills = $find("<%= rgBills.ClientID %>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                    }

                    function imgRefresh_OnClientClick(sender) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        var rgBills = $find("<%= rgBills.ClientID %>");
                        if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                            alert("Please select Vendor");
                            return false;
                        }
                        else if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if ((rgBills.get_masterTableView().get_dataItems().length == 0) || (rgBills.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                    }

                    function rtbAccNum_OnClientBlur(sender, args) {
                        if (sender.get_value() != "") {
                            rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                            var matchItem = rlbAccInfo.findItemByValue(sender.get_value());
                            valIndex = openIndex;
                            if (matchItem == null) {
                                valSuccFlag = "N";
                                currEditRow = $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                                wsAccounting.validateAccountNumber(sender.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                                return false;
                            }
                            else {
                                var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                                var text = matchItem.get_text().split("|");
                                $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = text[1];
                                valSuccFlag = "Y";
                            }
                        }
                    }

                    function validateAccNumSuccess(result) {
                        var firstIndex = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();
                        var AccNum = $telerik.findControl(document, "rtbAccNum");
                        if (result[1] == null) {
                            valSuccFlag = "N";
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                            AccNum.set_value("");

                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = "";
                            alert("The Account Number you have entered does not exists.");
                            AccNum.focus();
                        }
                        else if (result[1].toString().indexOf("ERROR") != -1) {
                            valSuccFlag = "N";
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                            AccNum.set_value("");

                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = "";
                            alert(result[1].toString().split("|")[1]);
                            AccNum.focus();
                        }
                        else {
                            valSuccFlag = "Y";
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
                            $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = result[0];
                        }
                    }

                    function validataAccNumFailure(result) {
                        if ($find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null) {
                            grpUsgGridMode = "Insert";
                            $find("<%= rgBillDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        }
                        $telerik.findControl(document, "rtbAccNum").set_value("");
                        $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(valIndex) - parseInt(firstIndex)].get_element().cells[6].innerHTML = "";
                        alert(result.get_message());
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

                    function imgAttachment_OnClientClick(sender) {
                        var rgBills = $find("<%=rgBills.ClientID %>").get_masterTableView();
                        var rowindex = sender.parentElement.parentElement.rowIndex - 1;
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                        if (rgBillDetails.get_batchEditingManager().hasChanges(rgBillDetails.get_masterTableView())) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                        else if (rgBillDetails.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBillDetails.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel Changes.");
                                return false;
                            }
                        }
                        document.getElementById("<%=ucAttachment.ClientID %>_hfBilID").value = rgBills.get_dataItems()[rowindex].getDataKeyValue("BIL_ID");
                        document.getElementById("<%=btnAttach.ClientID %>").click();
                        return false;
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

                    //Added by Jone Selas N on 27-Feb-2018
                    //During Edit, setted height when validation column is cleared.
                    function BillCol_OnBlur(sender, args) {
                        if (($find("<%=rgBills.ClientID %>").get_masterTableView().get_editItems().length > 0) && (sender.get_value() == "")) {
                            $find("<%=rgBills.ClientID %>").GridDataDiv.style.height = "75px";
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblEnterInvoices" cellpadding="0" cellspacing="0" runat="server" width="100%"
                style="table-layout: fixed">
                <tr>
                    <td>
                        <UC:ucPartyDetails ID="ucPartyDetails" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <asp:Label ID="lblVendorInvoices" Text="Vendor Invoices" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <telerik:RadGrid ID="rgBills" runat="server" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                            AllowAutomaticDeletes="true" AllowSorting="false" DataSourceID="edsBills"
                            ResolvedRenderMode="Classic" GridLines="None" Width="100%" AutoGenerateColumns="false">
                            <ValidationSettings ValidationGroup="vgBills" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnGridCreated="rgBills_OnGridCreated" OnCommand="rgBills_OnCommand"
                                    OnRowSelecting="rgBills_OnRowSelecting" OnRowClick="rgBills_OnRowClick" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BIL_ID"
                                ClientDataKeyNames="BIL_ID" DataSourceID="edsBills" NoMasterRecordsText="No records to display."
                                EditMode="InPlace" Width="100%" TableLayout="Fixed">
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="left" id="tdAddBillRow" runat="server" style="height: 25px; white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgAddBillRow" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Bill" OnClientClick="return imgAddBillRow_OnClientClick(this)" ValidationGroup="vgBills"
                                                    CausesValidation="true" CommandName="InitInsert" />
                                            </td>
                                            <td align="left" id="tdAddRecord" runat="server" valign="middle" style="width: 40px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddRecord" runat="server" Text="Add Bill" ForeColor="White"
                                                    ToolTip="Add Bill" CommandName="InitInsert" OnClientClick="return imgAddBillRow_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="left" style="height: 25px; white-space: nowrap;">
                                                <asp:ImageButton ID="imgInvoiceFind" Height="20px" Width="20px" ImageUrl="~/Picture/FindImageTrans.png"
                                                    runat="server" OnClientClick="return imgInvoiceFind_OnClientClick(this);" ToolTip="Search Invoice" />
                                            </td>
                                            <td align="right" id="tdNextPrevRec" runat="server" valign="middle" style="height: 25px; width: 10%; white-space: nowrap;">
                                                <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PrevRec.png"
                                                    Width="18px" Height="18px" ToolTip="Previous Record" OnClientClick="return imgPrevRec_OnClientClick(this)"
                                                    OnClick="imgPrevRec_OnClick" />
                                                <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRec.png"
                                                    Width="18px" Height="18px" ToolTip="Next Record" OnClientClick="return imgNextRec_OnClientClick(this)"
                                                    OnClick="imgNextRec_OnClick" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <HeaderStyle Width="60px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="PlanAttachment"
                                        AllowFiltering="false" HeaderStyle-Width="35px">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="Attach" ImageUrl="~/Picture/paper_clip.png"
                                                OnClientClick="return imgAttachment_OnClientClick(this)" CommandName="Attachment"
                                                Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'
                                                Width="18px" Height="18px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="INV_NUM" HeaderText="Invoice #" UniqueName="INV_NUM"
                                        HeaderStyle-Width="100px">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvNum" runat="server" Text='<%# Eval("INV_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbInvNum" runat="server" MaxLength="10" Width="80px" Text='<%# Bind("INV_NUM") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnBlur="BillCol_OnBlur" TabIndex="11" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManInvNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditInvNum" runat="server" Text='<%# Eval("INV_NUM") %>' SkinID="NoBold"
                                                Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvInvNum" runat="server" ControlToValidate="rtbInvNum"
                                                ErrorMessage="Please enter<br/>Invoice Number" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DATE_BILLED" DataType="System.DateTime" HeaderText="Date Billed"
                                        UniqueName="DATE_BILLED" HeaderStyle-Width="120px">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateBilled" runat="server" Text='<%# Eval("DATE_BILLED","{0:MM/dd/yy}") %>'
                                                SkinID="custom"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDateBilled" runat="server" DbSelectedDate='<%# Bind("DATE_BILLED","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="rdpDateBilled_OnPopupOpening">
                                                <DateInput ID="diETDateBilled" runat="server" ClientEvents-OnValueChanged="rdpDateBilled_OnValueChanged"
                                                    TabIndex="12" ClientEvents-OnKeyPress="rdpDateBilled_OnKeyPress" DateFormat="MM/dd/yy"
                                                    ClientEvents-OnBlur="BillCol_OnBlur">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManDateBilled" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditDateBilled" runat="server" Text='<%# Eval("DATE_BILLED","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold" Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDateBilled" runat="server" ControlToValidate="rdpDateBilled"
                                                ErrorMessage="Please enter Billed<br/>Date" ForeColor="Red" ValidationGroup="vgBills"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DATE_DUE" DataType="System.DateTime" HeaderText="Due Date"
                                        UniqueName="DATE_DUE" HeaderStyle-Width="120px">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDateDue" runat="server" Text='<%# Eval("DATE_DUE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDateDue" runat="server" DbSelectedDate='<%# Bind("DATE_DUE","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy">
                                                <DateInput ID="diDateDue" runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    ClientEvents-OnBlur="BillCol_OnBlur">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManDateDue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditDateDue" runat="server" Text='<%# Eval("DATE_DUE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold" Visible="false"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDateDue" runat="server" ControlToValidate="rdpDateDue"
                                                ErrorMessage="Please enter Due<br/>Date" ForeColor="Red" ValidationGroup="vgBills"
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
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PO_NUM" HeaderText="PO Num" UniqueName="PO_NUM">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPoNum" runat="server" Text='<%# Eval("PO_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbPoNum" runat="server" Text='<%# Bind("PO_NUM") %>' MaxLength="10"
                                                Width="90px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="14" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px"
                                            Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" HeaderText="Memo" UniqueName="MEMO">
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="40" Text='<%# Bind("MEMO") %>'
                                                Width="285px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="15" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="300px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GL_DATE" DataType="System.DateTime" HeaderText="GL Date"
                                        UniqueName="GL_DATE">
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLDate" runat="server" Text='<%# Eval("GL_DATE","{0:MM/dd/yy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpGLDate" runat="server" DbSelectedDate='<%# Bind("GL_DATE","{0:MM/dd/yy}")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="rdpGLDate_OnPopupOpening"
                                                ClientEvents-OnBlur="BillCol_OnBlur">
                                                <DateInput ID="diGLDate" runat="server" ClientEvents-OnValueChanged="rdpGLDate_OnValueChanged"
                                                    ClientEvents-OnKeyPress="rdpGLDate_OnKeyPress" TabIndex="16">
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
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="120px"
                                            Font-Bold="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBills"
                                        ConfirmTextFields="INV_NUM" ConfirmTextFormatString="Are you sure you want to delete the Bill - {0}?">
                                        <HeaderStyle HorizontalAlign="Center" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsBills" runat="server" DefaultContainerName="PayReceiv"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="BILLS">
                            <InsertParameters>
                                <asp:Parameter Name="BIL_TYPE" DbType="String" DefaultValue="V" />
                                <asp:Parameter Name="PTY_ID" Type="Int32" />
                                <asp:Parameter Name="ACC_ID" Type="Int32" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="BIL_TYPE" DbType="String" DefaultValue="V" />
                                <asp:Parameter Name="PTY_ID" Type="Int32" />
                                <asp:Parameter Name="ACC_ID" Type="Int32" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <asp:Label ID="lblBillDetails" Text="Details" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px;">
                        <telerik:RadGrid ID="rgBillDetails" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsBillDetails"
                            GridLines="None" AllowFilteringByColumn="false">
                            <GroupingSettings CaseSensitive="false" />
                            <ValidationSettings ValidationGroup="vgBillDetails" />
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <ClientEvents OnGridCreated="rgBills_OnGridCreated" OnBatchEditOpened="OnBatchEditOpened"
                                    OnCommand="rgBillDetails_OnCommand" OnBatchEditOpening="OnBatchEditOpening" OnRowClick="OnRowClick"
                                    OnBatchEditClosed="rgBillDetails_OnBatchEditClosed" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="BIL_DET_ID" DataSourceID="edsBillDetails"
                                CommandItemDisplay="Top" NoMasterRecordsText="No records to display."
                                AllowMultiColumnSorting="true" EditMode="Batch">
                                <BatchEditingSettings EditType="Row" />
                                <CommandItemTemplate>
                                    <table id="tblEduCmdTemp" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibAddDtl" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Detail" OnClientClick="return ibAddDtl_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; width: 60px;">
                                                <asp:LinkButton ID="lbAddDtl" runat="server" Text="Add Detail" SkinID="NoBold" OnClientClick="return ibAddDtl_OnClientClick(this);"
                                                    ToolTip="Add Detail"></asp:LinkButton>
                                            </td>
                                            <td style="width: 20px; white-space: nowrap;">
                                                <asp:ImageButton ID="ibSaveChange" runat="server" ImageUrl="~/Picture/Save.gif" OnClientClick="return ibSaveChange_OnClientClick(this)"
                                                    ToolTip="Save Changes" />
                                            </td>
                                            <td style="width: 80px; white-space: nowrap;">
                                                <asp:LinkButton ID="lbSaveChange" runat="server" Text="Save changes" OnClientClick="return ibSaveChange_OnClientClick(this)"
                                                    ToolTip="Save Changes"></asp:LinkButton>
                                            </td>
                                            <td style="width: 20px; white-space: nowrap;">
                                                <asp:ImageButton ID="ibCancelChange" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                    OnClientClick="return ibCancelChange_OnClientClick(this)" ToolTip="Cancel Changes" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbCancelChange" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChange_OnClientClick(this)"
                                                    ToolTip="Cancel Changes"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkDtlClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkDtlShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkDtlShowFilter_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="LINE_NUM" DataType="System.Int32" FilterControlAltText="Filter LINE_NUM column"
                                        HeaderText="Line#" SortExpression="LINE_NUM" UniqueName="LINE_NUM" FilterControlWidth="20px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <asp:Label ID="lbleditLineNum" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLineNum" runat="server" Text='<%# Eval("LINE_NUM") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="57px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="57px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ITEM_CODE" HeaderText="Item Code" UniqueName="ITEM_CODE"
                                        SortExpression="ITEM_CODE" FilterControlWidth="40px" FilterControlAltText=" Filter ITEM_CODE column"
                                        AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbItemCode" runat="server" MaxLength="10" Text='<%# Bind("ITEM_CODE") %>'
                                                TabIndex="20" ClientEvents-OnKeyPress="RestrictEnterKey" Width="100%">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblItemCode" Text='<%# Eval("ITEM_CODE") %>' runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="83px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="83px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ITEM_DESCRIPTION" FilterControlAltText="Filter ITEM_DESCRIPTION column"
                                        HeaderText="Item Description" SortExpression="ITEM_DESCRIPTION" UniqueName="ITEM_DESCRIPTION"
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
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="185px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="185px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="QTY" FilterControlAltText="Filter QTY column"
                                        HeaderText="Qty" SortExpression="QTY" UniqueName="QTY" FilterControlWidth="60px"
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
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PRICE" FilterControlAltText="Filter PRICE column"
                                        HeaderText="Price" SortExpression="PRICE" UniqueName="PRICE" FilterControlWidth="75px"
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
                                    <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACC_NUM" DataField="ACC_NUM"
                                        FilterControlAltText="Filter ACC_NUM column" HeaderText="Account" UniqueName="ACC_NUM"
                                        FilterControlWidth="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        DataType="System.String">
                                        <EditItemTemplate>
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" style="border: 0px; white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" Width="100px" MaxLength="15" TabIndex="24"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;">
                                                            <ClientEvents OnBlur="rtbAccNum_OnClientBlur" />
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblAccountMand" runat="server" ForeColor="Red" SkinID="custom" Text="*"
                                                            Style="vertical-align: top;"></asp:Label>
                                                        <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            TabIndex="25" ToolTip="Search Account" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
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
                                                Width="230px" TabIndex="26">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="245px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Line Amount" UniqueName="LINEAMT" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntLineAmt" runat="server" ReadOnly="true" Width="80px"
                                                TabIndex="27" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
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
                                            <asp:Label ID="lblBillID" runat="server" Text='<%# Eval("ACC_ID") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBillDtls"
                                        ConfirmTextFields="LINE_NUM">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsBillDetails" runat="server" DefaultContainerName="PayReceiv"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="BILL_DETAILS" Include="ACCOUNT" OrderBy="it.LINE_NUM">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgBills" DbType="Int32" Name="BIL_ID" PropertyName="SelectedValue" />
                                <asp:Parameter DbType="Int32" Name="ACC_ID" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfPtyID" runat="server" />
                        <asp:HiddenField ID="hfBillID" runat="server" />
                        <asp:HiddenField ID="hfRowNum" runat="server" Value="0" />
                        <asp:HiddenField ID="hfPtyAccNum" runat="server" />
                        <asp:HiddenField ID="hfPtyAccID" runat="server" />
                        <asp:HiddenField ID="hfPtyAccName" runat="server" />
                        <asp:HiddenField ID="hfBillAccID" runat="server" />
                        <UC:ucAccounts ID="ucAccounts" runat="server" />
                        <asp:Button ID="btnRebind" runat="server" Style="display: none;" />
                        <telerik:RadListBox ID="rlbAccInfo" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwInvoiceList" runat="server" Title="Vendor Invoices" VisibleStatusbar="false"
                Width="640px" Height="400px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblInvoiceList" runat="server">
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
                                    <DateInput ID="diBilledDate" runat="server" TabIndex="2">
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
                                    <DateInput ID="diDueDate" runat="server" TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblDateGL" runat="server" Text="GL Date : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpDateGL" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM/dd/yy">
                                    <DateInput ID="diDateGL" runat="server" TabIndex="4">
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
                                    Width="600px" Font-Size="8pt" EnableViewState="false">
                                    <ClientSettings ClientEvents-OnCommand="rgInvoiceList_OnCommand" Selecting-AllowRowSelect="true"
                                        Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgInvoiceList_OnRowSelected">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Invoice #" DataField="InvNum" SortExpression="InvNum"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="130px" ItemStyle-Width="130px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date Billed" DataField="DateBilled" SortExpression="DateBilled"
                                                DataType="System.DateTime" DataFormatString="{0:MM/dd/yy}" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount" DataField="Amount" SortExpression="Amount"
                                                DataFormatString="{0:C}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date Due" DataField="DateDue" SortExpression="DateDue"
                                                DataType="System.DateTime" DataFormatString="{0:MM/dd/yy}" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center">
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
            <asp:Button ID="btnAttach" runat="server" Style="display: none" />
            <div id="divAttach" runat="server">
                <UC:ucAttachment ID="ucAttachment" runat="server" />
            </div>
        </div>
    </form>
</body>
</html>
