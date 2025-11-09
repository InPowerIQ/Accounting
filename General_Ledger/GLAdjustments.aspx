<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GLAdjustments.aspx.vb" Inherits="GeneralLedger_GLAdjustments" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RightAligned {
            text-align: right;
        }

        .RadInput, .RadInputMgr {
            vertical-align: top !important;
        }

        #rgGLAdjustments .rgBatchCurrent {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="fmGLAdjustments" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpGLAdjustment" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmGLAdjustment" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramGLAdjustment" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblGLAdjustments">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblGLAdjustments" LoadingPanelID="ralpGLAdjustment" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock runat="server" ID="rsbGLAdjustment">
                <script type="text/javascript">
                    var rtbAcc, imgDelete, currEditRow, currEditRowIndex, rtbAccName, rdpGLDate;
                    var editMode = "";
                    var saveChangesFlag = "Y";
                    var textGlobal = "";
                    var valSuccFlag = "Y";
                    var todayDate = "";
                    var populateAllRecF4 = "N";
                    var GLAdjustXml = "";
                    var clearflag = "N";
                    var deleteMode = "";

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        BindEmptyGLAdjustments();

                        wsAccounting.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            todayDate = retDate;
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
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

                    function rgGLAdjustments_OnGridCreated(sender, args) {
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
                        if (dataHeight + 200 > browserWinHeight) {
                            scrollArea.style.height = browserWinHeight - 200 + "px";
                            $find("<%= rgGLAdjustments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = scrollArea.getElementsByTagName("table")[0].clientWidth + "px";
                        }
                        else {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGLAdjustments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function imgHotKeys_OnMouseOver(sender, args) {
                        var grid = sender.id.split("_")[0];
                        var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                        radToolTip.show();
                        $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                        if (grid == "rgGLAdjustments") {
                            ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N');
                        }
                    }

                    function BindEmptyGLAdjustments() {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        rgGLAdjustments.set_virtualItemCount(0);
                        rgGLAdjustments.set_dataSource(new Array());
                        rgGLAdjustments.dataBind();
                        rgGLAdjustments_OnGridCreated($find("<%= rgGLAdjustments.ClientID %>"), "");
                        $find("<%= rntbSumCredit.ClientID %>").set_value("0");
                        $find("<%= rntbSumDebit.ClientID %>").set_value("0");
                    }

                    function lbClearFilter_OnClientClick(sender) {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        if (rgGLAdjustments.get_masterTableView().get_dataItems().length > 0) {
                            if ((rgGLAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgGLAdjustments.get_batchEditingManager().hasChanges(rgGLAdjustments.get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value = "";
                        clearFilterGLAdjustments();
                        ClearBatchEditChanges(rgGLAdjustments);
                        DeleteNegativeIndexItem(rgGLAdjustments);
                        BindGLAdjustments();
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        if (rgGLAdjustments.get_masterTableView().get_dataItems().length > 0) {
                            if ((rgGLAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgGLAdjustments.get_batchEditingManager().hasChanges(rgGLAdjustments.get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        ClearBatchEditChanges(rgGLAdjustments);
                        DeleteNegativeIndexItem(rgGLAdjustments);
                        BindGLAdjustments();
                        return false;
                    }

                    function clearFilterGLAdjustments() {
                        var grid = $find("<%= rgGLAdjustments.ClientID %>");
                        var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                        grid.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "gl_date").value = "";
                        $telerik.findElement(filterRow[0], "acc_num").value = "";
                        $telerik.findElement(filterRow[0], "alt_accnt").value = "";
                        $telerik.findElement(filterRow[0], "amt_db").value = "";
                        $telerik.findElement(filterRow[0], "amt_cr").value = "";
                        $telerik.findElement(filterRow[0], "memo").value = "";
                        $telerik.findElement(filterRow[0], "acc_name").value = "";
                        $telerik.findElement(filterRow[0], "created_by").value = "";
                        $telerik.findElement(filterRow[0], "creation_date").value = "";
                        return false;
                    }

                    function rgGLAdjustments_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        if (args.get_commandName() == "Sort") {
                            if (rgGLAdjustments.get_masterTableView().get_dataItems().length > 0) {
                                if ((rgGLAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgGLAdjustments.get_batchEditingManager().hasChanges(rgGLAdjustments.get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                                else {
                                    BindGLAdjustments();
                                }
                            }
                        }
                        //Added by Jone Selas N on 14-Jan-2019 for delete option
                        if (args.get_commandName() == "Delete") {
                            deleteMode = "Delete";
                            rgGLAdjustments_OnGridCreated($find("<%= rgGLAdjustments.ClientID %>"), "");
                        }
                    }

                    function BindGLAdjustments() {
                        clear();
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        if (rgGLAdjustments != null) {
                            $find("<%= ralpGLAdjustment.ClientID %>").show("<%= tblGLAdjustments.ClientID %>");
                            PageMethods.GetGLAdjustments(rgGLAdjustments.get_sortExpressions().toString(), rgGLAdjustments.get_filterExpressions().toList(), document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value, GetGLAdjustmentsSuccess, GetGLAdjustmentsFailure);
                        }
                    }

                    function GetGLAdjustmentsSuccess(retList) {
                        var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        if (retList.length > 0) {
                            if (retList[0].ErrMsg == "SUCCESS") {
                                $find("<%= rntbSumCredit.ClientID %>").set_value(retList[0].sum_credit);
                                $find("<%= rntbSumDebit.ClientID %>").set_value(retList[0].sum_debit);
                                masterTableView.set_dataSource(retList);
                                masterTableView.dataBind();
                                masterTableView.clearSelectedItems();
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                alert(retList[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmptyGLAdjustments();
                        }
                        rgGLAdjustments_OnGridCreated($find("<%= rgGLAdjustments.ClientID %>"), "");
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        return false;
                    }

                    function GetGLAdjustmentsFailure(result) {
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function rbGetGlAdjustments_OnClientClicked() {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        if (rgGLAdjustments.get_masterTableView().get_dataItems().length > 0) {
                            if ((rgGLAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgGLAdjustments.get_batchEditingManager().hasChanges(rgGLAdjustments.get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        var filterRow = $telerik.$(rgGLAdjustments.get_element()).find(".rgFilterRow");
                        var gl_date = $telerik.findElement(filterRow[0], "gl_date");
                        var acc_num = $telerik.findElement(filterRow[0], "acc_num");
                        var alt_accnt = $telerik.findElement(filterRow[0], "alt_accnt");
                        var amt_db = $telerik.findElement(filterRow[0], "amt_db");
                        var amt_cr = $telerik.findElement(filterRow[0], "amt_cr");
                        var memo = $telerik.findElement(filterRow[0], "memo");
                        var acc_name = $telerik.findElement(filterRow[0], "acc_name");
                        var entered_by = $telerik.findElement(filterRow[0], "created_by");
                        var entered_date = $telerik.findElement(filterRow[0], "creation_date");
                        if (gl_date.value == "" && acc_num.value == "" && alt_accnt.value == "" && amt_db.value == "" && amt_cr.value == ""
                            && memo.value == "" && acc_name.value == "" && entered_by.value == "" && entered_date.value == "") {
                            alert("Please enter some filter criteria");
                            return false;
                        }
                        else {
                            document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value = "";
                            BindGLAdjustments();
                        }
                        return false;
                    }

                    function rgGLAdjustments_OnKeyDown(event) {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView()
                        var count = rgGLAdjustments.get_dataItems().length;
                        if (count > 0) {
                            if (rgGLAdjustments.get_dataItems()[0].get_itemIndexHierarchical() >= "0") {
                                for (var index = 0; index < count; index++) {
                                    var row = rgGLAdjustments.get_dataItems()[index];
                                    if (document.getElementById(row.findElement("cbClear").id).checked == true) {
                                        return false;
                                    }
                                }
                            }
                        }
                        // For F6 ShortCut
                        if (event.keyCode == 117) {
                            //Added by Jone Selas N on 14-Jan-2019
                            document.activeElement.blur();
                            event.preventDefault();
                            setTimeout(function () {
                                AddGLAdjustments_Click();
                                event.preventDefault();
                            }, 50);
                        }

                        // For F8 Shortcut
                        if (event.keyCode == 119) {
                            var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                            if (rgGLAdjustments.get_dataItems().length > 0) {
                                if ((rgGLAdjustments.get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgGLAdjustments.ClientID %>").get_batchEditingManager().hasChanges(rgGLAdjustments) == true)) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            document.activeElement.blur();
                            setTimeout(function () {
                                var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                                var filterRow = $telerik.$(rgGLAdjustments.get_element()).find(".rgFilterRow");
                                var gl_date = $telerik.findElement(filterRow[0], "gl_date");
                                var acc_num = $telerik.findElement(filterRow[0], "acc_num");
                                var alt_accnt = $telerik.findElement(filterRow[0], "alt_accnt");
                                var amt_db = $telerik.findElement(filterRow[0], "amt_db");
                                var amt_cr = $telerik.findElement(filterRow[0], "amt_cr");
                                var memo = $telerik.findElement(filterRow[0], "memo");
                                var acc_name = $telerik.findElement(filterRow[0], "acc_name");
                                var entered_by = $telerik.findElement(filterRow[0], "created_by");
                                var entered_date = $telerik.findElement(filterRow[0], "creation_date");
                                if (gl_date.value == "" && acc_num.value == "" && alt_accnt.value == "" && amt_db.value == "" && amt_cr.value == ""
                                    && memo.value == "" && acc_name.value == "" && entered_by.value == "" && entered_date.value == "") {
                                    alert("Please enter some filter criteria");
                                    return false;
                                }
                                else {
                                    document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value = "";
                                    BindGLAdjustments();
                                }
                            }, 100);
                        }
                        // For F4 ShortCut
                        else if (event.keyCode == 115) {
                            event.preventDefault();
                            var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                            rgGLAdjustments.get_batchEditingManager()._tryClosedEdits;
                            if (rgGLAdjustments.get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            populateAllRecF4 = "Y";
                            rgGLAdjustments.get_masterTableView().fireCommand("InitInsert", "");
                            rgGLAdjustments_OnGridCreated(rgGLAdjustments, "");
                            populateAllRecF4 = "N";
                        }
                    }
                    var editFlag = "N";

                    function rgGLAdjustments_OnBatchEditOpened(sender, args) {
                        if (clearflag == "Y") {
                            return false;
                        }
                        editFlag = "Y";
                        if (populateAllRecF4 == "N") {
                            if (args.get_columnUniqueName() == "gl_date") {
                                rdpGLDate = $telerik.findControl(args.get_cell(), "rdpGLDate");
                                if (rdpGLDate) {
                                    if (rdpGLDate.get_selectedDate() == null)
                                        rdpGLDate.set_selectedDate(new Date(todayDate));
                                }
                            }
                            if (args.get_columnUniqueName() == "amt_db") {
                                if ($telerik.findControl(args.get_cell(), "rntbDebit").get_value() == "")
                                    $telerik.findControl(args.get_cell(), "rntbDebit").set_value("0.00");
                            }
                            if (args.get_columnUniqueName() == "amt_cr") {
                                if ($telerik.findControl(args.get_cell(), "rntbCredit").get_value() == "")
                                    $telerik.findControl(args.get_cell(), "rntbCredit").set_value("0.00");
                            }
                        }                      
                        if (args.get_columnUniqueName() == "acc_num") {
                            rtbAcc = $telerik.findControl(args.get_cell(), "rtbAcc");
                            if (rtbAcc != null) {
                                if (rtbAcc.get_value() != "") {
                                    rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                                    var matchItem = rlbAccInfo.findItemByValue(rtbAcc.get_value());
                                    if (matchItem != null) {
                                        textGlobal = matchItem.get_text().split("||");
                                    }
                                }
                            }
                        }
                        if (args.get_columnUniqueName() == "memo") {
                            var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                            var itemIndex = masterTableView.get_dataItems()[0].get_itemIndex();
                        }

                        if (populateAllRecF4 == "Y") {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();

                            if (args.get_columnUniqueName() == "gl_date") {
                                var gl_date;
                                gl_date = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "gl_date").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rdpGLDate").set_selectedDate(new Date(gl_date.trim()));
                            }

                            if (args.get_columnUniqueName() == "acc_num") {
                                var acc_num;
                                acc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "acc_num").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rtbAcc").set_value(acc_num.trim());
                            }

                            if (args.get_columnUniqueName() == "alt_accnt") {
                                var alt_accnt = "";
                                if (selectedItemToCopy.get_itemIndexHierarchical() < 0)
                                    alt_accnt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "alt_accnt").children[0].innerText;
                                else
                                    alt_accnt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "alt_accnt").children[0].innerText;

                                $telerik.findControl(args.get_cell(), "rtbAltAcc").set_value(alt_accnt.trim());
                            }

                            if (args.get_columnUniqueName() == "amt_db") {
                                var amt_db;
                                amt_db = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "amt_db").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rntbDebit").set_value(amt_db.trim());
                            }

                            if (args.get_columnUniqueName() == "amt_cr") {
                                var amt_cr;
                                amt_cr = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "amt_cr").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rntbCredit").set_value(amt_cr.trim());
                            }

                            if (args.get_columnUniqueName() == "memo") {
                                var memo;
                                if (selectedItemToCopy.get_itemIndexHierarchical() < 0)
                                    memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "memo").children[0].innerText;
                                else
                                    memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "memo").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rtbMemo").set_value(memo.trim());
                            }

                            if (args.get_columnUniqueName() == "acc_id") {
                                var acc_id;
                                acc_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "acc_id").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rtbAccID").set_value(acc_id.trim());
                            }

                            if (args.get_columnUniqueName() == "acc_name") {
                                var acc_name;
                                acc_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "acc_name").children[0].innerText;
                                $telerik.findControl(args.get_cell(), "rtbAccName").set_value(acc_name.trim());
                            }
                        }

                        if (args.get_row().id.split("__")[1] >= 0 || clearflag == "Y") {
                            if (args.get_columnUniqueName() == "gl_date") {       
                                $telerik.findControl(args.get_cell(), "rdpGLDate").set_enabled(false);
                            }
                            if (args.get_columnUniqueName() == "acc_id") {
                                $telerik.findControl(args.get_cell(), "rtbAccID")._textBoxElement.readOnly = true;
                            }
                            if (args.get_columnUniqueName() == "acc_num") {
                                $telerik.findControl(args.get_cell(), "rtbAcc")._textBoxElement.readOnly = true;
                                $telerik.findElement(args.get_row().control.get_element(), "imgAcc").style.display = "none";
                                $telerik.findElement(args.get_row().control.get_element(), "imgDelete").style.display = "none";
                            }
                            if (args.get_columnUniqueName() == "alt_accnt") {
                                $telerik.findControl(args.get_cell(), "rtbAltAcc")._textBoxElement.readOnly = true;
                            }
                            if (args.get_columnUniqueName() == "amt_db") {
                                $telerik.findControl(args.get_cell(), "rntbDebit")._textBoxElement.readOnly = true;
                            }
                            if (args.get_columnUniqueName() == "amt_cr") {
                                $telerik.findControl(args.get_cell(), "rntbCredit")._textBoxElement.readOnly = true;
                            }
                            if (args.get_columnUniqueName() == "acc_name") {
                                $telerik.findControl(args.get_cell(), "rtbAccName")._textBoxElement.readOnly = true;
                            }
                            if (clearflag == "Y") {
                                if (args.get_columnUniqueName() == "memo") {
                                    $telerik.findControl(args.get_cell(), "rtbMemo")._textBoxElement.readOnly = true;
                                }
                            }
                        }
                        else {
                            if (args.get_columnUniqueName() == "gl_date") {
                                $telerik.findControl(args.get_cell(), "rdpGLDate").set_enabled(true);
                            }
                            if (args.get_columnUniqueName() == "acc_id") {
                                $telerik.findControl(args.get_cell(), "rtbAccID")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "acc_num") {
                                $telerik.findControl(args.get_cell(), "rtbAcc")._textBoxElement.readOnly = false;
                                $telerik.findElement(args.get_row().control.get_element(), "imgAcc").style.display = "";
                                $telerik.findElement(args.get_row().control.get_element(), "imgDelete").style.display = "";
                            }
                            if (args.get_columnUniqueName() == "alt_accnt") {
                                $telerik.findControl(args.get_cell(), "rtbAltAcc")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "amt_db") {
                                $telerik.findControl(args.get_cell(), "rntbDebit")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "amt_cr") {
                                $telerik.findControl(args.get_cell(), "rntbCredit")._textBoxElement.readOnly = false;
                            }
                            if (args.get_columnUniqueName() == "memo") {
                                $telerik.findControl(args.get_cell(), "rtbMemo")._textBoxElement.readOnly = false;
                            }                                                       
                        }
                    }

                    function rtbAcc_OnClientBlur(sender) {
                        currEditRow = $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        rtbAcc = sender;
                        imgDelete = document.getElementById(sender.get_id().replace("rtbAcc", "imgDelete"));
                        if (rtbAcc.get_value() != "") {
                            rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                            var matchItem = rlbAccInfo.findItemByValue(sender.get_value());
                            if (matchItem == null) {
                                valSuccFlag = "N";
                                wsAccounting.validateAccountNumber(rtbAcc.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                            }
                            else {
                                text = matchItem.get_text().split("||");
                                if (matchItem.get_text().split("|")[0] != "") {
                                    if ($find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow().control.get_itemIndex() != null && $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow().control.get_itemIndex() != "") {
                                        $telerik.findControl($find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow(), "rtbAccID").set_value(matchItem.get_text().split("|")[0].trim());
                                    }
                                }
                                $find(sender.get_id().replace("acc_num_rtbAcc", "acc_name_rtbAccName")).set_value(text[1]);
                                valSuccFlag = "Y";
                            }
                        }
                    }

                    function validateAccNumSuccess(result) {
                        if (result[1] == null || result[1].toString().indexOf("ERROR") != -1) {
                            $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        }
                        if (result[1] == null) {
                            rtbAcc.set_value("");
                            alert("The Account Number you have entered does not exists.");
                            rtbAcc.focus();
                        }
                        else if (result[1].toString().indexOf("ERROR") != -1) {
                            rtbAcc.set_value("");
                            alert(result[1].split("|")[1]);
                            rtbAcc.focus();
                        }
                        else {
                            if (result[1] != null && result[1] != "") {
                                if ($telerik.findControl(document, "rtbAccID") != null) {
                                    $telerik.findControl(document, "rtbAccID").set_value(result[1].trim());
                                }
                            }
                            imgDelete.style.display = "";
                           if ($find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                if (rtbAcc != null) {
                                    if (rtbAcc.get_value() == $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow().cells[1].textContent.trim() || editMode == "Insert")
                                        $telerik.findControl(document, "rtbAccName").set_value(result[0]);
                                }
                            }
                            rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                            var matchItem = rlbAccInfo.findItemByValue(result[4]);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(result[1] + "||" + result[0]);
                                item.set_value(result[4]);
                                rlbAccInfo.trackChanges();
                                rlbAccInfo.get_items().add(item);
                                rlbAccInfo.commitChanges();
                            }
                        }
                        valSuccFlag = "Y";
                    }

                    function validataAccNumFailure() {
                        $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        rtbAcc.set_value("");
                        alert("Problem in validating Account Number. Please contact Administrator.");
                        rtbAcc.focus();
                        valSuccFlag = "Y";
                    }

                    function rgGLAdjustments_OnBatchEditClosed(sender, args) {
                        editFlag = "N";

                        if (args.get_columnUniqueName() == "amt_cr") {
                            var sumDebit = 0, sumCredit = 0;
                            var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                            var length = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().get_dataItems().length;
                            for (rowIndex = 0; rowIndex < length; rowIndex++) {
                                credit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_cr")).trim().replace(/,/g, "");
                                debit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_db")).trim().replace(/,/g, "");
                                if (credit != "")
                                    sumCredit = parseFloat(numberFormat(sumCredit)) + parseFloat(numberFormat(credit));
                                if (debit != "")
                                    sumDebit = parseFloat(numberFormat(sumDebit)) + parseFloat(numberFormat(debit));
                            }
                            $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                            $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);
                        }
                    }

                    function rgGLAdjustments_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "gl_date" || args.get_columnUniqueName() == "acc_num" || args.get_columnUniqueName() == "alt_accnt" || args.get_columnUniqueName() == "amt_db" || args.get_columnUniqueName() == "amt_cr" || args.get_columnUniqueName() == "memo" || args.get_columnUniqueName() == "acc_id" || args.get_columnUniqueName() == "acc_name") {
                                var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                                var gl_id = dataItem.getDataKeyValue("gl_id");
                                var old_gl_date = "";;
                                var old_acc_num = dataItem.getDataKeyValue("acc_num");
                                var old_alt_accnt = dataItem.getDataKeyValue("alt_accnt");
                                var old_amt_db = dataItem.getDataKeyValue("amt_db");
                                var old_amt_cr = dataItem.getDataKeyValue("amt_cr");
                                var old_memo = dataItem.getDataKeyValue("memo");
                                var old_acc_id = dataItem.getDataKeyValue("acc_id");
                                var old_acc_name = dataItem.getDataKeyValue("acc_name");
                                var new_gl_date, new_alt_accnt, new_amt_db, new_amt_cr, new_memo, new_acc_id, new_acc_name, new_acc_num;

                                if (dataItem.getDataKeyValue("gl_date") != "")
                                    old_gl_date = new Date(dataItem.getDataKeyValue("gl_date")).format("MM-dd-yyyy");

                                if (args.get_columnUniqueName() == "gl_date") {
                                    new_gl_date = args.get_editorValue();
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "acc_num") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = args.get_editorValue();
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "alt_accnt") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = args.get_editorValue();
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "amt_db") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = args.get_editorValue();
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "amt_cr") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = args.get_editorValue();
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "memo") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = args.get_editorValue();
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "acc_id") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = args.get_editorValue();
                                    new_acc_name = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_name"));
                                }
                                else if (args.get_columnUniqueName() == "acc_name") {
                                    new_gl_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "gl_date"));
                                    new_acc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_num"));
                                    new_alt_accnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "alt_accnt"));
                                    new_amt_db = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_db"));
                                    new_amt_cr = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amt_cr"));
                                    new_memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "memo"));
                                    new_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "acc_id"));
                                    new_acc_name = args.get_editorValue();
                                }
                                else {
                                    return false;
                                }
                                var rlbGLAdjustRecords = $find("<%= rlbGLAdjustRecords.ClientID %>");
                                var matchItem = rlbGLAdjustRecords.findItemByValue(gl_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();;
                                    item.set_text(new_gl_date + "|" + new_acc_id + "|" + "A" + "|" + new_alt_accnt + "|" + new_amt_db + "|" + new_amt_cr + "|" + new_memo + "|" + new_acc_num);
                                    item.set_value(gl_id);
                                    rlbGLAdjustRecords.trackChanges();
                                    rlbGLAdjustRecords.get_items().add(item);
                                    rlbGLAdjustRecords.commitChanges();
                                }
                                else {
                                    if (old_gl_date != new_gl_date || old_alt_accnt != new_alt_accnt || old_amt_db != new_amt_db || old_amt_cr != new_amt_cr || old_memo != new_memo || old_acc_id != new_acc_id || old_acc_num != new_acc_num) {
                                        matchItem.set_text(new_gl_date + "|" + new_acc_id + "|" + "A" + "|" + new_alt_accnt + "|" + new_amt_db + "|" + new_amt_cr + "|" + new_memo + "|" + new_acc_num);
                                    }
                                    else {
                                        rlbGLAdjustRecords.trackChanges();
                                        rlbGLAdjustRecords.get_items().remove(matchItem);
                                        rlbGLAdjustRecords.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    var editMode = "";
                    function rgGLAdjustments_OnBatchEditOpening(sender, args) {                       
                        var rgGLAdjust = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        var count = rgGLAdjust.get_dataItems().length;
                        if (rgGLAdjust.get_dataItems()[0].get_itemIndexHierarchical() >= "0") {
                            for (var index = 0; index < count; index++) {
                                var row = rgGLAdjust.get_dataItems()[index];
                                if (document.getElementById(row.findElement("cbClear").id).checked == true) {
                                    clearflag = "Y";
                                    args.set_cancel(true);
                                }
                                else {
                                    clearflag = "N";
                                }
                            }
                        }

                        currEditRowIndex = args.get_row().control.get_itemIndexHierarchical();
                        if (args.get_row().id.split("__")[1] >= 0 || clearflag == "Y") {
                            //                       
                            if (args.get_columnUniqueName() == "gl_date") {
                                editMode = "Edit";
                            }                            
                        }
                        else if (args.get_columnUniqueName() == "gl_date") {
                            editMode = "Insert";
                        }
                    }
                    document.oncontextmenu = function () {
                        return false;
                    }

                    function AddGLAdjustments_Click(sender) {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        var count = rgGLAdjustments.get_masterTableView().get_dataItems().length;
                        if (count > 0) {
                            if (rgGLAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() >= "0") {
                                for (var index = 0; index < count; index++) {
                                    var row = rgGLAdjustments.get_masterTableView().get_dataItems()[index];
                                    if (document.getElementById(row.findElement("cbClear").id).checked == true) {
                                        return false;
                                    }
                                }
                            }
                        }
                        rgGLAdjustments.get_masterTableView().clearSelectedItems();
                        rgGLAdjustments.ClientSettings.AllowRowSelect = false;
                        rgGLAdjustments.get_batchEditingManager().addNewRecord(rgGLAdjustments.get_masterTableView());
                        //Added by Jone Selas N on 14-Jan-2019. To display delete during insert.
                        $find("<%= rgGLAdjustments.ClientID%>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgGLAdjustments.ClientID%>").get_masterTableView().get_dataItems()[0], "GlAdjustmentsDeleteCmd").style.display = "";
                        rgGLAdjustments_OnGridCreated(rgGLAdjustments, "");
                        return false;
                    }

                    function CancelChanges_OnClientClick(sender) {
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        if (rgGLAdjustments.get_masterTableView().get_dataItems().length == 0)
                            return false;

                        if (rgGLAdjustments.get_batchEditingManager().hasChanges(rgGLAdjustments.get_masterTableView()) == true) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                                return false;
                        }
                        ClearBatchEditChanges(rgGLAdjustments);
                        DeleteNegativeIndexItem(rgGLAdjustments);
                        BindGLAdjustments();
                        return false;
                    }


                    function ClearBatchEditChanges(sender) {
                        $find("<%= rlbGLAdjustRecords.ClientId %>").get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function DeleteNegativeIndexItem(sender) {
                        var masterTableView = sender.get_masterTableView();
                        var itemCount = masterTableView.get_dataItems().length;
                        if (itemCount > 0) {
                            for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                                if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                                }
                                else
                                    break;
                            }
                        }
                    }

                    function imgAcc_OnClientClick(sender) {
                        currEditRow = $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        rtbAcc = $find(sender.id.replace("imgAcc", "rtbAcc"));
                        imgDelete = document.getElementById(sender.id.replace("imgAcc", "imgDelete"));
                        ucAccSearch("", "");
                        return false;
                    }

                    function imgDelete_OnClientClick(sender) {
                        rtbAcc = $find(sender.id.replace("imgDelete", "rtbAcc"));
                        rtbAcc.set_value(""); 
                        $find(sender.id.replace("acc_num_imgDelete", "acc_name_rtbAccName")).set_value("");
                        sender.style.display = "none";
                        return false;
                    }

                    function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                        $find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        if (acc_id != null && acc_id != "") {
                            $telerik.findControl($find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow(), "rtbAccID").set_value(acc_id.trim());
                            $telerik.findControl($find("<%= rgGLAdjustments.ClientID%>").get_batchEditingManager().get_currentlyEditedRow(), "rtbAccName").set_value(acc_name.trim());
                        }
                        rtbAcc.set_value(acc_num);
                        imgDelete.style.display = "";
                        rlbAccInfo = $find("<%= rlbAccInfo.ClientID %>");
                        var matchItem = rlbAccInfo.findItemByValue(acc_num);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(acc_id + "||" + acc_name);
                            item.set_value(acc_num);
                            rlbAccInfo.trackChanges();
                            rlbAccInfo.get_items().add(item);
                            rlbAccInfo.commitChanges();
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
                            return number;
                    }

                    function RoundNum(num, length) {
                        var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                        return number;
                    }

                    function ibSaveChanges_OnClientClick() {
                        masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        if ($find("<%= rgGLAdjustments.ClientID %>").get_batchEditingManager().hasChanges(masterTableView) == false) {
                            alert("No changes to save");
                            return false;
                        }
                        $find("<%= ralpGLAdjustment.ClientID %>").show("<%= tblGLAdjustments.ClientID %>");
                        rntbSumDebit = $find("<%= rntbSumDebit.ClientID %>").get_value();
                        rntbSumCredit = $find("<%= rntbSumCredit.ClientID %>").get_value();

                        if (rntbSumDebit != rntbSumCredit) {
                            alert("Debit and credit totals must match. Please correct before saving.");
                            $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                            return false;
                        }
                        var count = masterTableView.get_dataItems().length;
                        $find("<%= rlbDateAmountValidate.ClientID %>").get_items().clear();
                        var rlbDateAmountValidate = $find("<%= rlbDateAmountValidate.ClientID %>");

                        for (itemIndex = 0; itemIndex < count; itemIndex++) {
                            if (masterTableView.get_dataItems()[itemIndex].get_itemIndex().toString().indexOf("-") != -1) {
                                gl_date = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[itemIndex].get_cell("gl_date"));
                                credit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[itemIndex].get_cell("amt_cr")).trim().replace(/,/g, "");
                                debit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[itemIndex].get_cell("amt_db")).trim().replace(/,/g, "");

                                if (credit == "")
                                    credit = 0;
                                if (debit == "")
                                    debit = 0;
                                if (credit < 0 || debit < 0) {
                                    alert("Debits/Credits can not be less than zero");
                                    $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                    return false;
                                }
                                else if (credit != 0 && debit != 0) {
                                    alert("Both Debit and Credit can not be specified");
                                    $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                    return false;
                                }
                                else if (credit == 0 && debit == 0) {
                                    alert("Either Debit or Credit must be specified");
                                    $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                    return false;
                                }
                                var matchItem = rlbDateAmountValidate.findItemByValue(gl_date);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(debit + "||" + credit);
                                    item.set_value(gl_date);
                                    rlbDateAmountValidate.trackChanges();
                                    rlbDateAmountValidate.get_items().add(item);
                                    rlbDateAmountValidate.commitChanges();
                                }
                                else {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    text = matchItem.get_text().split("||");
                                    text[0] = RoundNum(parseFloat(numberFormat(text[0])) + parseFloat(numberFormat(debit)), 2);
                                    text[1] = RoundNum(parseFloat(numberFormat(text[1])) + parseFloat(numberFormat(credit)), 2);
                                    text = text[0] + "||" + text[1];
                                    item.set_text(text);
                                    item.set_value(gl_date);
                                    rlbDateAmountValidate.trackChanges();
                                    rlbDateAmountValidate.get_items().remove(matchItem);
                                    rlbDateAmountValidate.get_items().add(item);
                                    rlbDateAmountValidate.commitChanges();
                                }
                            }
                        }
                        PageMethods.GL_Validate(GL_ValidateSuccess, GL_ValidateFailure);
                        return false;
                    }

                    function GL_ValidateSuccess(result) {
                        saveChangesFlag = "Y";
                        var rlbDateAmountValidate = $find("<%= rlbDateAmountValidate.ClientID %>");
                        result = result.split("||");
                        var grid = $find("<%= rgGLAdjustments.ClientID %>");
                        if (result[0] == "SUCCESS") {
                            if (result.length > 1) {
                                for (count = 1; count < result.length; count++) {
                                    retValue = result[count].split("|");
                                    retValue[0] = new Date(retValue[0]).format("MM/dd/yy");
                                    var matchItem = rlbDateAmountValidate.findItemByValue(retValue[0]);
                                    if (matchItem != null) {
                                        text = matchItem.get_text().split("||");
                                        retValue[2] = RoundNum(parseFloat(numberFormat(retValue[2])) + parseFloat(numberFormat(text[1])), 2);
                                        retValue[1] = RoundNum(parseFloat(numberFormat(retValue[1])) + parseFloat(numberFormat(text[0])), 2);
                                        rlbDateAmountValidate.trackChanges();
                                        rlbDateAmountValidate.get_items().remove(matchItem);
                                        rlbDateAmountValidate.commitChanges();
                                        if (retValue[1] != retValue[2]) {
                                            alert("GL_Date '" + retValue[0] + "' Debits and Credits totals must match. Please correct before saving.");
                                            saveChangesFlag = "N";
                                        }
                                    }
                                    else {
                                        alert("GL_Date '" + retValue[0] + "' Debits and Credits totals must match. Please correct before saving.");
                                        saveChangesFlag = "N";
                                    }
                                }
                            }
                        }
                        else {
                            alert(result[0]);
                            $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                            return false;
                        }
                        count = rlbDateAmountValidate.get_items().get_count();
                        for (itemIndex = 0; itemIndex < count; itemIndex++) {
                            text = rlbDateAmountValidate.get_items()._array[itemIndex].get_text().split("||");
                            gl_date = rlbDateAmountValidate.get_items()._array[itemIndex].get_value();
                            if (text[0] != text[1]) {
                                alert("GL_Date '" + gl_date + "' Debits and Credits totals must match. Please correct before saving.");
                                saveChangesFlag = "N";
                            }
                        }
                        if (saveChangesFlag == "Y") {
                            grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                        }
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        if (saveChangesFlag == "Y") {
                            $find("<%= ralpGLAdjustment.ClientID %>").show("<%= tblGLAdjustments.ClientID %>");
                            GLAdjustXml = "";
                            if ($find("<%= rgGLAdjustments.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGLAdjustments.ClientID %>").get_masterTableView()) == true) {
                                result = FormGLAdjustXml();
                                if (result == false) {
                                    $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                    GLAdjustXml = "";
                                    return false;
                                }
                                PageMethods.ManageGLAdjustments("<gl_adjs>" + GLAdjustXml + "</gl_adjs>", ManageGLAdjustmentsSuccess, ManageGLAdjustmentsFailure);
                            }
                            else {
                                $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                GLAdjustXml = "";
                                alert("No changes to save");
                            }
                        }
                    }

                    function ManageGLAdjustmentsSuccess(retList) {
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        GLAdjustXml = "";
                        var returnList = retList.split("|");
                        if (returnList[0] != "SUCCESS") {
                            alert(retList);
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value == "" && retList.split("|")[1] != "") {
                                document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value = retList.split("|")[1];
                            }
                            else {
                                if (retList.split("|")[1] != "")
                                    document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value = document.getElementById("<%= hfInsertedGLIDs.ClientID %>").value + "," + retList.split("|")[1];
                            }
                            ClearBatchEditChanges($find("<%= rgGLAdjustments.ClientID %>"));
                            DeleteNegativeIndexItem($find("<%= rgGLAdjustments.ClientID %>"));
                            BindGLAdjustments();
                        }
                    }

                    function ManageGLAdjustmentsFailure(result) {
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function GL_ValidateFailure() {
                        $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                        alert("Problem in validating GL Adjustments. Please contact Administrator");
                        return false;
                    }

                    //Added by Jone Selas N on 14-Jan-2019. To get the inserted records count.
                    function GetAddedRecordCount() {
                        var count = 0;
                        var totalRecCount = $find("<%= rgGLAdjustments.ClientID%>").get_masterTableView().get_dataItems().length;
                        for (var index = 0; index < totalRecCount; index++) {
                            if ($find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().get_dataItems()[index].get_itemIndexHierarchical() < 0)
                                count++;
                            else
                                break;
                        }
                        return count;
                    }

                    //Added by Jone Selas N on 14-Jan-2019
                    function GetPreviousItem() {
                        var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        var currentRecIndex = $find("<%= rgGLAdjustments.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        //to find last item Index in the grid
                        var lastIndex = masterTableView.get_dataItems()[0].get_itemIndexHierarchical();
                        var length = masterTableView.get_dataItems().length;
                        var prevItemHierarchicalIndex;

                        // While editing the first record
                        if (currentRecIndex == 0) {
                            alert("No record to copy.");
                            return false;
                        }
                        // When editing the record
                        else if (currentRecIndex > 0) {
                            previousItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                        }
                        // When inserting the first record
                        else if (currentRecIndex == -1) {
                            //When there are no records in grid
                            if (length == lastIndex.replace("-", "")) {
                                alert("No record to copy.");
                                return false;
                            }
                            //When there are records in the grid, deleted one record and pressing f3 on first record
                            else if (currentRecIndex == masterTableView.get_dataItems()[length - 1].get_itemIndexHierarchical()) {
                                alert("No record to copy.");
                                return false;
                            }
                            //When there are records in the gird, pressing f3 on the first inserted record
                            else {
                                previousItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + length]
                            }

                        }
                        //When inserting the new record
                        else if (currentRecIndex < 0) {
                            //When there are no records in the grid, deleted the first record and pressing f3 on the next record
                            if (currentRecIndex == masterTableView.get_dataItems()[length - 1].get_itemIndexHierarchical()) {
                                alert("No record to copy.");
                                return false;
                            }
                            else {
                                for (var index = masterTableView.get_dataItems().length - 1; index >= 0; index--) {
                                    //When there are records in the grid, deleted the first inserted record and pressing f3 on the next record 
                                    if (prevItemHierarchicalIndex >= 0 && masterTableView.get_dataItems()[index].get_itemIndexHierarchical() == currentRecIndex) {
                                        previousItem = masterTableView.get_dataItems()[length - 1];
                                        break;
                                    }
                                    //When there are no records in the grid, inserting the new record
                                    else if (masterTableView.get_dataItems()[index].get_itemIndexHierarchical() != currentRecIndex) {
                                        previousItem = masterTableView.get_dataItems()[index];
                                        prevItemHierarchicalIndex = masterTableView.get_dataItems()[index].get_itemIndexHierarchical();
                                    }
                                    else {
                                        break;
                                    }
                                }
                            }
                        }
                    }

                    function rdpGLDate_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var glDate = "";

                            if (GetPreviousItem() == false)
                                return false;
                            glDate = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(previousItem, "gl_date").children[0].innerText;
                            sender.control.set_selectedDate(new Date(glDate.trim()));
                        }
                    }

                    function rtbAcc_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                            var acc_num = "";
                            var acc_id = "";
                            var acc_name = "";
                            if (GetPreviousItem() == false)
                                return false;
                            acc_num = masterTableView.getCellByColumnUniqueName(previousItem, "acc_num").children[0].innerText;
                            acc_id = masterTableView.getCellByColumnUniqueName(previousItem, "acc_id").children[0].innerText;
                            acc_name = masterTableView.getCellByColumnUniqueName(previousItem, "acc_name").children[0].innerText;
                            $find(sender.control.get_id().replace("acc_num_rtbAcc", "acc_id_rtbAccID")).set_value(acc_id.trim());
                            $find(sender.control.get_id().replace("acc_num_rtbAcc", "acc_name_rtbAccName")).set_value(acc_name.trim());
                            sender.control.set_value(acc_num.trim());
                        }
                    }

                    function rtbAltAcc_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var alt_accnt = "";

                            if (GetPreviousItem() == false)
                                return false;
                            alt_accnt = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(previousItem, "alt_accnt").children[0].innerText;
                            sender.control.set_value(alt_accnt.trim());
                        }
                    }

                    function rntbDebit_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var amt_db = "";

                            if (GetPreviousItem() == false)
                                return false;
                            amt_db = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(previousItem, "amt_db").children[0].innerText;
                            sender.control.set_value(amt_db.trim());
                        }
                    }

                    function rntbCredit_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var amt_cr = "";

                            if (GetPreviousItem() == false)
                                return false;
                            amt_cr = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(previousItem, "amt_cr").children[0].innerText;
                            sender.control.set_value(amt_cr.trim());
                        }
                    }


                    function rtbMemo_onkeyDown(sender, eve) {
                        if (eve.keyCode == 114) {
                            eve.preventDefault();
                            var memo = "";

                            if (GetPreviousItem() == false)
                                return false;
                            memo = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().getCellByColumnUniqueName(previousItem, "memo").children[0].innerText;
                            sender.control.set_value(memo.trim());
                        }
                    }

                    function rdpGLDate_OnDateSelected(sender, args) {
                        rdpGLDate = sender;
                        if (sender.get_selectedDate() != null)
                            wsAccounting.ValidateGLDate(sender.get_selectedDate().format("dd-MMM-yyyy"), ValidateGLDateSuccess, ValidateGLDateFailure);
                    }

                    function ValidateGLDateSuccess(returnVal) {
                        returnVal = returnVal.split("|");
                        if (returnVal[0] == "SUCCESS") {
                            if (returnVal[1] != "") {
                                alert(returnVal[1]);
                                rdpGLDate.set_selectedDate("");
                                $find(rdpGLDate.get_id().replace("rdpGLDate", "rdpGLDate_dateInput")).focus();
                            }
                        }
                        else {
                            alert(returnVal[1]);
                            rdpGLDate.set_selectedDate("");
                            $find(rdpGLDate.get_id().replace("rdpGLDate", "rdpGLDate_dateInput")).focus();
                        }
                    }

                    function ValidateGLDateFailure() {
                        alert("Problem in validating GL Date. Please Contact Administrator.");
                        rdpGLDate.set_selectedDate("");
                    }

                    function FormGLAdjustXml() {

                        // For Update GLAdjustments Item                    
                        var rlbGLAdjustRecords = $find("<%= rlbGLAdjustRecords.ClientID %>");
                        var listBoxItemCount = rlbGLAdjustRecords.get_items().get_count();
                        for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbGLAdjustRecords.getItem(listItemIndex);
                            AppendGLAdjustXml("UPDATE", item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7]);
                        }

                        // For Insert GLAdjustments Items
                        var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        GetGridFirstInsertItemIndex($find("<%= rgGLAdjustments.ClientID %>"));
                        for (var itemIndex = firstInsertItemIndex; itemIndex >= 0; itemIndex--) {
                            clearFilterGLAdjustments();
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            var gl_date, acc_id, alt_account, amt_db, amt_cr, memo, acc_num;
                            gl_date = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("gl_date"));
                            acc_id = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("acc_id"));
                            alt_account = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("alt_accnt"));
                            amt_db = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("amt_db"));
                            amt_cr = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("amt_cr"));
                            memo = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("memo"));
                            acc_num = rgGLAdjustments.get_batchEditingManager().getCellValue(dataItem.get_cell("acc_num"));
                            AppendGLAdjustXml("INSERT", "", gl_date, acc_id, "A", alt_account, amt_db, amt_cr, memo, acc_num);
                        }
                    }

                    // Modified by Vignesh Babu.S.S on 07-20-2017 to allow special characters in batchedit memo column
                    function AppendGLAdjustXml(mode, gl_id, gl_date, acc_id, gl_type, alt_accnt, amt_db, amt_cr, memo, acc_num) {
                        var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                        var FormatResolvedMemo = memo.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        if (gl_date != "")
                            gl_date = new Date(gl_date).format("dd-MMM-yyyy");

                        amt_db = amt_db.replace(/,/g, "");
                        amt_cr = amt_cr.replace(/,/g, "");

                        if (amt_db == "")
                            amt_db = 0.00;
                        if (amt_cr == "")
                            amt_cr = 0.00;

                        GLAdjustXml = GLAdjustXml + "<gl_adj>";
                        GLAdjustXml = GLAdjustXml + "<rec_mode>" + mode + "</rec_mode>";
                        GLAdjustXml = GLAdjustXml + "<gl_id>" + gl_id + "</gl_id>";
                        GLAdjustXml = GLAdjustXml + "<gl_date>" + gl_date.toUpperCase() + "</gl_date>";
                        GLAdjustXml = GLAdjustXml + "<acc_id>" + acc_id + "</acc_id>";
                        GLAdjustXml = GLAdjustXml + "<gl_type>" + gl_type + "</gl_type>";
                        GLAdjustXml = GLAdjustXml + "<alt_account>" + alt_accnt + "</alt_account>";
                        GLAdjustXml = GLAdjustXml + "<amount_db>" + amt_db + "</amount_db>";
                        GLAdjustXml = GLAdjustXml + "<amount_cr>" + amt_cr + "</amount_cr>";
                        GLAdjustXml = GLAdjustXml + "<memo>" + FormatResolvedMemo + "</memo>";
                        GLAdjustXml = GLAdjustXml + "</gl_adj>";
                    }

                    function GetGridFirstInsertItemIndex(sender) {
                        var masterTableView = sender.get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        var insertItemCount = 0;
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                insertItemCount++;
                                if (itemIndex == dataItemCount - 1) {
                                    firstInsertItemIndex = insertItemCount - 1;
                                }
                            }
                            else {
                                firstInsertItemIndex = insertItemCount - 1;
                                break;
                            }
                        }
                    }

                    // Added By Vignesh Babu.S.S on 07-14-2017
                    function rntbCredit_OnClientBlur(sender, args) {
                        var sumDebit = 0, sumCredit = 0;
                        var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                        var length = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().get_dataItems().length;
                        for (rowIndex = 0; rowIndex < length; rowIndex++) {
                            if (masterTableView.get_dataItems()[rowIndex].get_itemIndexHierarchical() != currEditRowIndex) {
                                credit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_cr")).trim().replace(/,/g, "");
                                debit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_db")).trim().replace(/,/g, "");
                            }
                            else {
                                credit = $telerik.findControl(document, "rntbCredit").get_value();
                                debit = $telerik.findControl(document, "rntbDebit").get_value()
                            }
                            if (credit != "")
                                sumCredit = parseFloat(numberFormat(sumCredit)) + parseFloat(numberFormat(credit));
                            if (debit != "")
                                sumDebit = parseFloat(numberFormat(sumDebit)) + parseFloat(numberFormat(debit));
                        }
                        $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                        $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);
                    }

                    function rgGLAdjustments_OnRowDataBound(sender, args) {
                        var Index = args.get_item().get_itemIndex();
                        if (args.get_item().findElement("Clear") != null) {
                            document.getElementById(args.get_item().findElement("Clear").id).setAttribute("Index", Index);
                            document.getElementById(args.get_item().findElement("Clear").id).setAttribute("onclick", "javascript:return cbClear(this)");
                        }
                        //Added by Jone Selas N on 14-Jan-2019
                        if (args.get_item().findElement("GlAdjustmentsDeleteCmd") != null) {
                            document.getElementById(args.get_item().findElement("GlAdjustmentsDeleteCmd").id).style.display = "none";
                        }
                    }

                    function cbClear(sender) {                   
                        if ($find("<%=rgGLAdjustments.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgGLAdjustments.ClientID %>").get_masterTableView()) == true || ($find("<%=rgGLAdjustments.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            return false;
                        }

                        if (editFlag == "Y") {
                            return false;
                        }
                        
                        var Index = sender.getAttribute("Index");
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();

                        if (sender.checked) {
                            clearflag = "Y";

                            var sumDebit = $find("<%= rntbSumDebit.ClientID %>").get_value() - parseFloat(rgGLAdjustments.get_dataItems()[Index].getDataKeyValue("amt_db").replace(/,/g, ""));
                            var sumCredit = $find("<%= rntbSumCredit.ClientID %>").get_value() - parseFloat(rgGLAdjustments.get_dataItems()[Index].getDataKeyValue("amt_cr").replace(/,/g, ""));

                            $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                            $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);

                            rgGLAdjustments.get_dataItems()[Index].get_element().style.textDecoration = "line-through";
                            rgGLAdjustments.get_dataItems()[Index].get_element().style.color = "red";

                        }
                        else {
                            clearflag = "N";

                            var sumDebit = $find("<%= rntbSumDebit.ClientID %>").get_value() + parseFloat(rgGLAdjustments.get_dataItems()[Index].getDataKeyValue("amt_db").replace(/,/g, ""));
                            var sumCredit = $find("<%= rntbSumCredit.ClientID %>").get_value() + parseFloat(rgGLAdjustments.get_dataItems()[Index].getDataKeyValue("amt_cr").replace(/,/g, ""));

                            $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                            $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);

                            rgGLAdjustments.get_dataItems()[Index].get_element().style.textDecoration = "";
                            rgGLAdjustments.get_dataItems()[Index].get_element().style.color = "black";
                        }                       
                    }

                    // to unclear the clear records
                    function clear() {
                        clearflag = "N";
                        var rgGLAdjust = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView()
                        var count = rgGLAdjust.get_dataItems().length;

                        for (var index = 0; index < count; index++) {
                            var row = rgGLAdjust.get_dataItems()[index];
                            if (document.getElementById(row.findElement("cbClear").id).checked == true) {
                                document.getElementById(row.findElement("cbClear").id).checked = false;

                                var sumDebit = $find("<%= rntbSumDebit.ClientID %>").get_value() + parseFloat(row.getDataKeyValue("amt_db"));
                                var sumCredit = $find("<%= rntbSumCredit.ClientID %>").get_value() + parseFloat(row.getDataKeyValue("amt_cr"));

                                $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                                $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);

                                rgGLAdjust.get_dataItems()[index].get_element().style.textDecoration = "";
                                rgGLAdjust.get_dataItems()[index].get_element().style.color = "black";
                            }
                        }
                    }

                    //Added by Jone Selas N on 14-Jan-2019. To get the sum credit and debit amounts during delete.
                    function rgGLAdjustments_OnRowDeleted(sender) {
                        if (deleteMode == "Delete") {
                            var sumDebit = 0, sumCredit = 0;
                            var masterTableView = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView();
                            var length = $find("<%= rgGLAdjustments.ClientID %>").get_masterTableView().get_dataItems().length;
                            for (rowIndex = 0; rowIndex < length; rowIndex++) {
                                credit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_cr")).trim().replace(/,/g, "");
                                debit = $find("rgGLAdjustments").get_batchEditingManager().getCellValue(masterTableView.get_dataItems()[rowIndex].get_cell("amt_db")).trim().replace(/,/g, "");
                                if (credit != "")
                                    sumCredit = parseFloat(numberFormat(sumCredit)) + parseFloat(numberFormat(credit));
                                if (debit != "")
                                    sumDebit = parseFloat(numberFormat(sumDebit)) + parseFloat(numberFormat(debit));
                            }
                            $find("<%= rntbSumDebit.ClientID %>").set_value(sumDebit);
                            $find("<%= rntbSumCredit.ClientID %>").set_value(sumCredit);
                        }
                        deleteMode = "";
                    }

                    function getFilterExpression() {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";
                        var rgGLAdjustments = $find("<%= rgGLAdjustments.ClientID %>");
                        var filterRow = $telerik.$(rgGLAdjustments.get_element()).find(".rgFilterRow");

                        var GlDate = $telerik.findElement(filterRow[0], "gl_date");
                        var Account = $telerik.findElement(filterRow[0], "acc_num");
                        var AccountName = $telerik.findElement(filterRow[0], "acc_name");
                        var Debit = $telerik.findElement(filterRow[0], "amt_db");
                        var Credit = $telerik.findElement(filterRow[0], "amt_cr");
                        var Memo = $telerik.findElement(filterRow[0], "memo");
                        var EnteredBy = $telerik.findElement(filterRow[0], "created_by");
                        var EnteredDate = $telerik.findElement(filterRow[0], "creation_date");

                        if (GlDate.value != "") {
                            if (GlDate.value.length == 10) {
                                FilterExpressionQuery = getFilterQuery("gl_date", new Date(GlDate.value.trim()).format("dd-MMM-yyyy"), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("gl_date").get_filterFunction());
                            }
                            else if (GlDate.value.length >= 6) {
                                FilterExpressionQuery = getFilterQuery("gl_date", new Date(GlDate.value.trim()).format("dd-MMM-yy"), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("gl_date").get_filterFunction());
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (Account.value != "") {
                            FilterExpressionQuery = getFilterQuery("acc_num", Account.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("acc_num").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (AccountName.value != "") {
                            FilterExpressionQuery = getFilterQuery("name", AccountName.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("acc_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (Debit.value != "") {
                            FilterExpressionQuery = getFilterQuery("amount_db", Debit.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("amt_db").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (Credit.value != "") {
                            FilterExpressionQuery = getFilterQuery("amount_cr", Credit.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("amt_cr").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (Memo.value != "") {
                            FilterExpressionQuery = getFilterQuery("UPPER(memo)", Memo.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("memo").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EnteredBy.value != "") {
                            FilterExpressionQuery = getFilterQuery("gls.created_by", EnteredBy.value.trim(), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("created_by").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EnteredDate.value != "") {
                            if (EnteredDate.value.length == 10) {
                                FilterExpressionQuery = getFilterQuery("gls.creation_date", new Date(EnteredDate.value.trim()).format("dd-MMM-yyyy"), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("creation_date").get_filterFunction());
                            }
                            else if (EnteredDate.value.length >= 6) {
                                FilterExpressionQuery = getFilterQuery("gls.creation_date", new Date(EnteredDate.value.trim()).format("dd-MMM-yy"), rgGLAdjustments.get_masterTableView().getColumnByUniqueName("creation_date").get_filterFunction());
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }

                    function getFilterQuery(fieldName, FieldValue, filterFunction) {
                        var FilterExpressionVal = "";
                        var strExpression;
                        switch (filterFunction) {
                            case "NoFilter":
                                FilterExpressionVal = "1 = 1";
                                break;
                            case "Contains":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                    break;
                                }
                            case "DoesNotContain":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                    break;
                                }
                            case "StartsWith":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                    break;
                                }
                            case "EndsWith":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "EqualTo":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "NotEqualTo":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "GreaterThan":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "LessThan":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "GreaterThanOrEqualTo":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "LessThanOrEqualTo":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "Between":
                                if (FieldValue != "") {
                                    strExpression = FieldValue.split(" ")
                                    FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                    break;
                                }
                            case "NotBetween":
                                if (FieldValue != "") {
                                    strExpression = FieldValue.split(" ")
                                    FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                    break;
                                }
                            case "IsEmpty":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "NotIsEmpty":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                    break;
                                }
                            case "IsNull":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                    break;
                                }
                            case "NotIsNull":
                                if (FieldValue != "") {
                                    FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                    break;
                                }
                        }
                        return FilterExpressionVal;
                    }

                    function ExportPdfExcel() {
                        var rgGlAdjustments = $find("<%= rgGLAdjustments.ClientID %>");

                        var filterRow = $telerik.$(rgGlAdjustments.get_element()).find(".rgFilterRow");
                        var gl_date = $telerik.findElement(filterRow[0], "gl_date");
                        var acc_num = $telerik.findElement(filterRow[0], "acc_num");
                        var acc_name = $telerik.findElement(filterRow[0], "acc_name");
                        var amt_db = $telerik.findElement(filterRow[0], "amt_db");
                        var amt_cr = $telerik.findElement(filterRow[0], "amt_cr");
                        var memo = $telerik.findElement(filterRow[0], "memo");
                        var entered_by = $telerik.findElement(filterRow[0], "created_by");
                        var entered_date = $telerik.findElement(filterRow[0], "creation_date");

                        if (gl_date.value == "" && acc_num.value == "" && amt_db.value == "" && amt_cr.value == ""
                            && memo.value == "" && acc_name.value == "" && entered_by.value == "" && entered_date.value == "") {
                            alert("Please enter some filter criteria");                        
                            return false;
                        }

                        if (rgGlAdjustments.get_masterTableView().get_dataItems().length > 0) {
                            $find("<%= ralpGLAdjustment.ClientID %>").show("<%= tblGLAdjustments.ClientID %>");
                            if ((rgGlAdjustments.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (rgGlAdjustments.get_batchEditingManager().hasChanges(rgGlAdjustments.get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");                               
                                $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                                return false;
                            }

                            if (gl_date.value.indexOf("-") == -1) {
                                if (gl_date.value.length >= 6) {
                                    gl_date.value = gl_date.value.substring(0, 2) + "-" + gl_date.value.substring(2, 4) + "-" + gl_date.value.substring(4);
                                }
                            }

                            if (entered_date.value.indexOf("-") == -1) {
                                if (entered_date.value.length >= 6) {
                                    entered_date.value = entered_date.value.substring(0, 2) + "-" + entered_date.value.substring(2, 4) + "-" + entered_date.value.substring(4);
                                }
                            }
                            document.getElementById("<%= hfSortExpression.ClientID %>").value = rgGlAdjustments.get_masterTableView().get_sortExpressions().toString();
                            document.getElementById("<%= hfWherecond.ClientID %>").value = getFilterExpression();
                            $find("<%= rbHiddenExportExcel.ClientID %>").click();

                            setTimeout(function () {
                                $find("<%= ralpGLAdjustment.ClientID %>").hide("<%= tblGLAdjustments.ClientID %>");
                            }, 500);
                        }
                    }

                    function ibExportToExcel_OnClientClick(sender) {
                        document.getElementById("<%= hfExportFormat.ClientID %>").value = "EXCEL";
                        ExportPdfExcel();
                        return false;
                    }


                    function ibExportToPdf_OnClientClick(sender) {
                        document.getElementById("<%= hfExportFormat.ClientID %>").value = "PDF";
                        ExportPdfExcel();
                        return false;
                    }
                </script>
            </telerik:RadScriptBlock>
            <UC:ucHotKeys ID="ucHotKeys" runat="server">
            </UC:ucHotKeys>
            <table id="tblGLAdjustments" runat="server">
                <tr>
                    <td>
                        <telerik:RadButton ID="rbGetGlAdjustments" Text="Get GL Adjustments (F8)" runat="server"
                            AutoPostBack="false" OnClientClicked="rbGetGlAdjustments_OnClientClicked" ToolTip="Get GL Adjustments (F8)">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField runat="server" ID="hfInsertedGLIDs" />
                        <telerik:RadGrid ID="rgGLAdjustments" runat="server" AllowSorting="true" Width="1280px"
                            OnKeyDown="rgGLAdjustments_OnKeyDown(event);" GroupPanelPosition="Top" AllowFilteringByColumn="true"
                            ResolvedRenderMode="Classic" GridLines="None" PageSize="300">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgGLAdjustments_OnGridCreated" OnCommand="rgGLAdjustments_OnCommand"
                                    OnBatchEditOpening="rgGLAdjustments_OnBatchEditOpening" OnBatchEditOpened="rgGLAdjustments_OnBatchEditOpened"
                                    OnBatchEditClosed="rgGLAdjustments_OnBatchEditClosed" OnBatchEditCellValueChanged="rgGLAdjustments_OnBatchEditCellValueChanged"
                                    OnRowDataBound="rgGLAdjustments_OnRowDataBound" OnRowDeleted="rgGLAdjustments_OnRowDeleted" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="validateGLAdj" />
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" TableLayout="Fixed"
                                InsertItemDisplay="Bottom" AllowMultiColumnSorting="true" EditMode="Batch" ClientDataKeyNames="gl_id,acc_id,gl_date,gl_type,acc_num,alt_accnt,amt_db,amt_cr,memo,acc_name,created_by,creation_date">
                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:ImageButton ID="ibAddNewGLAdjustments" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                    CommandName="InitInsert" OnClientClick="return AddGLAdjustments_Click(this);"
                                                    ToolTip="Add GL Adjustment" TabIndex="9" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbAddNewGLAdjustments" runat="server" Text="Add GL Adjustment"
                                                    OnClientClick="return AddGLAdjustments_Click(this);" TabIndex="10"></asp:LinkButton>
                                            </td>
                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)" ToolTip="Save changes"
                                                    TabIndex="11" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"
                                                    TabIndex="12"></asp:LinkButton>
                                            </td>
                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                    OnClientClick="return CancelChanges_OnClientClick(this);" TabIndex="13" ToolTip="Cancel changes" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return CancelChanges_OnClientClick(this);"
                                                    TabIndex="14"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 97%; white-space: nowrap;">
                                                <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lbClearFilter_OnClientClick(this);" TabIndex="15">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                    ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" TabIndex="16" />
                                            </td>
                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                    ToolTip="Refresh" CommandName="RebindGrid" TabIndex="17" />
                                            </td>
                                            <td align="right" width="5%" style="white-space:nowrap;">
                                            <asp:ImageButton ID="ibExportToPdf" runat="server" ImageUrl="~/Picture/ExportToPdf.gif" Height="20px" Width="20px"
                                                    OnClientClick="return ibExportToPdf_OnClientClick(this)" ToolTip="Export to Pdf" TabIndex="18" />
                                            </td>
                                            <td align="right" width="5%" style="white-space:nowrap;">
                                                <asp:ImageButton ID="ibExportToExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif" Height="20px" Width="20px"
                                                    OnClientClick="return ibExportToExcel_OnClientClick(this)" ToolTip="Export to Excel" TabIndex="19" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="Clear?" UniqueName="CLEAR" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbClear" runat="server" />
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="60px" Font-Bold="true"
                                            Wrap="true" />
                                        <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="gl_id" FilterControlAltText="Filter gl_id column"
                                        HeaderText="Date" SortExpression="gl_id" UniqueName="gl_id" FilterControlWidth="80px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="gl_date" DataType="System.DateTime" FilterControlAltText="Filter gl_date column"
                                        HeaderText="Date" SortExpression="gl_date" UniqueName="gl_date" FilterControlWidth="75px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadDatePicker ID="rdpGLDate" runat="server" Width="100px">
                                                <DateInput ID="diGLDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" onkeyDown="return rdpGLDate_onkeyDown(this,event);">
                                                </DateInput>
                                                <ClientEvents OnDateSelected="rdpGLDate_OnDateSelected" />
                                            </telerik:RadDatePicker>
                                            <asp:RequiredFieldValidator ID="rfvGLDate" runat="server" Display="Dynamic" ControlToValidate="rdpGLDate"
                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateGLAdj">Please select GL Date</asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                        #= gl_date #
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="acc_num" FilterControlAltText="Filter acc_num column"
                                        DataType="System.String" HeaderText="Account" SortExpression="acc_num" CurrentFilterFunction="StartsWith"
                                        UniqueName="acc_num" FilterControlWidth="110px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" style="border: 0px;">
                                                        <asp:ImageButton ID="imgAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            TabIndex="2" Width="20px" Height="20px" ToolTip="Search Account" OnClientClick="return imgAcc_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top" style="border: 0px;">
                                                        <telerik:RadTextBox ID="rtbAcc" runat="server" Width="90px" MaxLength="15" TabIndex="3"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeyDown="return rtbAcc_onkeyDown(this,event);"
                                                            Style="text-transform: uppercase">
                                                            <ClientEvents OnBlur="rtbAcc_OnClientBlur" />
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="border: 0px;">
                                                        <asp:ImageButton ID="imgDelete" runat="server" ImageUrl="~/Picture/Cancel.gif" Width="20px"
                                                            TabIndex="4" ToolTip="Delete Account" Height="20px" Style="display: none;" OnClientClick="return imgDelete_OnClientClick(this);" />
                                                        <asp:HiddenField ID="hfAccID" runat="server" Value="" />
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:RequiredFieldValidator ID="rfvAcc" runat="server" Display="Dynamic" ControlToValidate="rtbAcc"
                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateGLAdj">Please select Account</asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                    #=acc_num #
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="alt_accnt" FilterControlAltText="Filter alt_accnt column"
                                        CurrentFilterFunction="StartsWith" HeaderText="Alt Accnt" SortExpression="alt_accnt"
                                        UniqueName="alt_accnt" FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbAltAcc" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeyDown="return rtbAltAcc_onkeyDown(this,event);" TabIndex="5" MaxLength="10"
                                                Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                    #= alt_accnt #
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField ="acc_name" FilterControlAltText="Filter acc_name column" UniqueName="acc_name" SortExpression ="acc_name"
                                       DataType="System.String" AutoPostBackOnFilter="true" HeaderText="Account Name" FilterControlWidth="160px" CurrentFilterFunction="StartsWith" >
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbAccName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                      #= acc_name #
                                        </ClientItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="200px" Wrap="false" Font-Bold="true" />
                                        <ItemStyle VerticalAlign="Top" Width="200px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="amt_db" FilterControlAltText="Filter amt_db column"
                                        DataType="System.Decimal" CurrentFilterFunction="EqualTo" HeaderText="Debit"
                                        SortExpression="amt_db" UniqueName="amt_db" FilterControlWidth="70px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbDebit" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6" Width="98%" MaxLength="12"
                                                onkeyDown="return rntbDebit_onkeyDown(this,event);">
                                                <ClientEvents OnBlur="rntbCredit_OnClientBlur" />
                                            </telerik:RadNumericTextBox>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                        #= amt_db #
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="amt_cr" FilterControlAltText="Filter amt_cr column"
                                        DataType="System.Decimal" CurrentFilterFunction="EqualTo" HeaderText="Credit"
                                        SortExpression="amt_cr" UniqueName="amt_cr" FilterControlWidth="70px" AutoPostBackOnFilter="true">
                                        <InsertItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbCredit" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="7" Width="98%" MaxLength="12"
                                                onkeyDown="return rntbCredit_onkeyDown(this,event);">
                                                <ClientEvents OnBlur="rntbCredit_OnClientBlur" />
                                            </telerik:RadNumericTextBox>
                                        </InsertItemTemplate>
                                        <ClientItemTemplate>
                                        #= amt_cr #
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                        CurrentFilterFunction="StartsWith" HeaderText="Memo" SortExpression="memo" UniqueName="memo"
                                        FilterControlWidth="200px" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" Width="225px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeyDown="return rtbMemo_onkeyDown(this,event);" TabIndex="8" MaxLength="40">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ClientItemTemplate>
                                    #= memo#
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="acc_id" FilterControlAltText="Filter acc_id column"
                                        UniqueName="acc_id" DataType="System.Int32" AutoPostBackOnFilter="false">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAccID" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ClientItemTemplate>
                                        #= acc_id #
                                        </ClientItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                        <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField ="created_by" FilterControlAltText ="Filter created_by column"
                                        CurrentFilterFunction="StartsWith" HeaderText ="Entered By" SortExpression ="created_by" UniqueName="created_by"
                                        FilterControlWidth ="85px" AutoPostBackOnFilter="true">
                                        <ClientItemTemplate>
                                            #= created_by#
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="125px" Wrap="true"/>
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top"  Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField ="creation_date" FilterControlAltText ="Filter creation_date column"
                                        CurrentFilterFunction="EqualTo" HeaderText ="Entered Date" SortExpression ="creation_date" UniqueName="creation_date"
                                        FilterControlWidth ="66px" AutoPostBackOnFilter="true">
                                        <ClientItemTemplate>
                                            #= creation_date#
                                        </ClientItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="105px" Wrap ="true"/>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top"  Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="GlAdjustmentsDeleteCmd">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="true" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td style="padding-left: 530px;">
                        <telerik:RadNumericTextBox ID="rntbSumDebit" Width="107px" runat="server" CssClass="RightAligned"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                            Enabled="false">
                        </telerik:RadNumericTextBox>
                        <telerik:RadNumericTextBox ID="rntbSumCredit" Width="107px" runat="server" CssClass="RightAligned"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                            Enabled="false">
                        </telerik:RadNumericTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <UC:ucAccounts ID="ucAccounts" runat="server" />
                        <telerik:RadListBox ID="rlbDateAmountValidate" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                        <telerik:RadListBox ID="rlbAccInfo" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                        <telerik:RadListBox ID="rlbGLAdjustRecords" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfWherecond" runat="server" />
            <asp:HiddenField ID="hfSortExpression" runat="server" />
            <asp:HiddenField ID="hfExportFormat" runat="server" />
            <telerik:RadButton ID="rbHiddenExportExcel" runat="server" style="display: none;"></telerik:RadButton>
            <div id="divExport" runat="server" style="display: none;" >
                <telerik:RadGrid ID="rgExportGrid" runat="server">                    
                </telerik:RadGrid>
            </div>
        </div>
    </form>
</body>
</html>
