<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GLReportGrouping.aspx.vb"
    Inherits="Maintenance_GLReportGrouping" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgRepGrpUsages .rgBatchCurrent {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="frmGLRepGrp" runat="server" defaultbutton="btnHiddenEnter">
        <asp:Button ID="btnHiddenEnter" runat="server" OnClientClick="return false;" Style="display: none;" />
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpRepGroup" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmGLRepGrp" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramRepGroup" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblRepGroup">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblRepGroup" LoadingPanelID="ralpRepGroup" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblRepGrps">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblRepGroup" LoadingPanelID="ralpRepGroup" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbReportGrouping" runat="server">
                <script language="javascript" type="text/javascript">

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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                            return false;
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {       //Non-IE
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                            browserWinHeight = document.body.clientHeight;
                        }
                        var OtherCtrlHT = 100;
                        var GridHt = (browserWinHeight - OtherCtrlHT) * 0.68;
                        if (sender != null) {
                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (GridHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = GridHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function imgSearch_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        $find('<%= rwSearchReports.ClientID %>').show();
                        EmptyGrid();
                        $find('<%= ralpRepGroup.ClientID %>').show('<%= rgReports.ClientID %>');
                        wsAccounting.GetReportList(GetReportListSuccess, GetReportListFailure);
                        return false;
                    }

                    function EmptyGrid() {
                        $find('<%= rgReports.ClientID %>').get_masterTableView().set_dataSource(new Array);
                        $find('<%= rgReports.ClientID %>').get_masterTableView().dataBind();
                        OnGridCreated($find("<%= rgReports.ClientID%>", ''));
                        $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgReports.ClientID %>');
                    }

                    function GetReportListSuccess(repList) {
                        var rgReports = $find('<%= rgReports.ClientID %>');
                        if (repList.length > 0) {
                            if (repList[0].ErrMsg == "SUCCESS") {
                                rgReports.get_masterTableView().clearSelectedItems();
                                rgReports.get_masterTableView().set_dataSource(repList);
                                rgReports.get_masterTableView().dataBind();
                                OnGridCreated(rgReports, "");
                                $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgReports.ClientID %>');
                        }
                        else {
                            $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgReports.ClientID %>');
                                alert(repList[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyGrid();
                        }
                        $find("<%= rwSearchReports.ClientID %>").set_height(document.getElementById("<%= tblReport.ClientID %>").clientHeight + 50);
                    }

                    function GetReportListFailure(result) {
                        $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgReports.ClientID %>');
                        alert(result.get_message());
                    }

                    function imgAddReport_OnClientClicked(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        document.getElementById('<%= hfRepID.ClientID %>').value = "0";
                    }

                    function rbQualityCheck_OnClientClicked(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            sender.set_autoPostBack(false);
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                sender.set_autoPostBack(false);
                                return false;
                            }
                        }
                        alert("Quality Check not yet implemented.");
                        sender.set_autoPostBack(false);
                    }

                    function rbReport_OnClientClicked(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            sender.set_autoPostBack(false);
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                sender.set_autoPostBack(false);
                                return false;
                            }
                        }
                        alert("Call to procedure failed.");
                        sender.set_autoPostBack(false);
                    }

                    function rbSave_OnClientClicked(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            sender.set_autoPostBack(false);
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                sender.set_autoPostBack(false);
                            }
                        }
                    }

                    function rbDelete_OnClientClicking(sender, args) {
                        sender.set_autoPostBack(true);
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            sender.set_autoPostBack(false);
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                sender.set_autoPostBack(false);
                                return false;
                            }
                        }
                        if ($find(sender.get_id().replace("rbDelete", "rtbName")).get_value() == "" ||
                            $find(sender.get_id().replace("rbDelete", "rtbTitle")).get_value() == "") {
                            alert("Please select and delete.");
                            sender.set_autoPostBack(false);
                        }
                        else {
                            if (confirm("Are you sure you want to delete the Report - " + $find(sender.get_id().replace("rbDelete", "rtbName")).get_value())) {
                                sender.set_autoPostBack(true);
                            }
                            else {
                                sender.set_autoPostBack(false);
                            }
                        }
                    }

                    function rgReportGroups_OnCommand(sender, args) {
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                            args.set_cancel(true);
                        }
                        else {
                            if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                                if (!Page_ClientValidate("vgRepGroups"))
                                    args.set_cancel(true);
                            }
                        }
                        if (args.get_commandName() == "Edit") {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                            }
                        }
                    }

                    function lnkAddRepGrp_OnClientClick() {
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                            return false;
                        }
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                    }

                    function imgSearchRepGrp_OnClientClick(sender) {
                        if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                        }
                        else {
                            $find('<%= rwSearchRepGroup.ClientID %>').show();
                        ReportGroupEmptyGrid();
                        $find('<%= ralpRepGroup.ClientID %>').show('<%= rgWndReportGroup.ClientID %>');
                        wsAccounting.GetReportGrpList(document.getElementById('<%= hfRepID.ClientID %>').value, $find("<%= rgWndReportGroup.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                GetReportGrpListSuccess, GetReportGrpListFailure);
                        }
                        return false;
                    }

                    function ReportGroupEmptyGrid() {
                        $find('<%= rgWndReportGroup.ClientID %>').get_masterTableView().set_dataSource(new Array);
                        $find('<%= rgWndReportGroup.ClientID %>').get_masterTableView().dataBind();
                        OnGridCreated($find("<%= rgWndReportGroup.ClientID%>", ''));
                        $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgWndReportGroup.ClientID %>');
                    }

                    function GetReportGrpListSuccess(repGrpList) {
                        var rgWndReportGroup = $find('<%= rgWndReportGroup.ClientID %>');
                        if (repGrpList.length > 0) {
                            if (repGrpList[0].ErrMsg == "SUCCESS") {
                                rgWndReportGroup.get_masterTableView().clearSelectedItems();
                                rgWndReportGroup.get_masterTableView().set_dataSource(repGrpList);
                                rgWndReportGroup.get_masterTableView().dataBind();
                                OnGridCreated(rgWndReportGroup, "");
                                $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgWndReportGroup.ClientID %>');
                        }
                        else {
                            $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgWndReportGroup.ClientID %>');
                                alert(repGrpList[0].ErrMsg);
                            }
                        }
                        else {
                            ReportGroupEmptyGrid();
                        }
                        $find("<%= rwSearchRepGroup.ClientID %>").set_height(document.getElementById("<%= tblRepGrps.ClientID %>").clientHeight + 50);
                    }

                    function GetReportGrpListFailure(result) {
                        $find('<%= ralpRepGroup.ClientID %>').hide('<%= rgWndReportGroup.ClientID %>');
                        alert(result.get_message());
                    }

                    function imgNextRec_OnClientClick() {
                        if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                            return false;
                        }
                        else
                            document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value = ++document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value;
                    }

                    function imgPrevRec_OnClientClick() {
                        if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                            return false;
                        }
                        else
                            document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value = document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value - 1;
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" ||
                            ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_editItems().length != 0)) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                            return false;
                        }
                        else if ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select Report Group.");
                            return false;
                        }
                    }

                    function rgRepGrpUsages_OnGridCreated(sender, args) {
                        var decidedHt, browserWinHeight;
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
                        if ($telerik.findElement($find("<%= rgRepGrpUsages.ClientID%>").get_element(), "lnkShowFilter").innerHTML == "Show Filter") {
                            decidedHt = browserWinHeight * 0.37;
                        }
                        else {
                            decidedHt = browserWinHeight - 34;
                            decidedHt = decidedHt * 0.25;
                        }
                        if (decidedHt < 50)
                            decidedHt = 50;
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
                        if (sender != undefined) {

                            var frozenScroll = $get(sender.get_id() + "_Frozen");
                            var allColumns = sender.get_masterTableView().get_columns();
                            var scrollLeftOffset = 0;
                            var allColumnsWidth = new Array;

                            for (var i = 0; i < allColumns.length; i++) {
                                allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                            }

                            $get(sender.get_id() + "_GridData").onscroll = function (e) {
                                for (var i = 0; i < allColumns.length; i++) {
                                    if (!allColumns[i].get_visible()) {
                                        scrollLeftOffset += allColumnsWidth[i];
                                    }
                                }
                                var thisScrollLeft = this.scrollLeft;
                                this.scrollLeft = 0;
                                if (thisScrollLeft > 0) {
                                    if ($find("<%= rgRepGrpUsages.ClientID%>").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                    }

                                }
                                scrollLeftOffset = 0;
                            }
                        }
                    }

                    function rgRepGrpUsages_OnCommand(sender, args) {
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            args.set_cancel(true);
                            alert("Please select Report");
                            return false;
                        }
                        else if ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                            args.set_cancel(true);
                            alert("Please select Report Group.");
                            return false;
                        }
                        if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }

                    function rgRepGrpUsages_OnBatchEditOpening(sender, args) {
                        if ($find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rgRepGrpUsages_OnBatchEditOpened(sender, args) {
                        if (args.get_row().id.split("__")[1] <= -1) {
                            if (args.get_columnUniqueName() == "AMT_CALC_FCT") {
                                if ($find($telerik.findElement(args.get_cell(), "rtbFuncCal").id).get_value() == "") {
                                    $find($telerik.findElement(args.get_cell(), "rtbFuncCal").id).set_value("gl_pkg.gl_acc_typ_sum(:p_acc_typ_id,:p_from_date,:p_to_date)");
                                }
                            }
                            if (args.get_columnUniqueName() == "ACC_TYP_ID") {
                                var rcbAccTypes = $telerik.findElement(args.get_cell(), "rcbAccTypes");
                                if (rcbAccTypes) {
                                    if ($find(rcbAccTypes.id).get_text() == "") {
                                        $find(rcbAccTypes.id).clearSelection();
                                        $find($telerik.findElement(document, "rntbDispSeq").id).set_value("");
                                    }
                                }
                            }
                            if (args.get_columnUniqueName() == "DISPLAY_MULTIPLY_FACTOR") {
                                var rcbDispFactGrpUsage = $telerik.findElement(args.get_cell(), "rcbDispFactGrpUsage");
                                var selectedValue = 1;
                                if ($find("<%= rgReportGroups.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().cells[3].textContent.trim() == "-1") {
                                    selectedValue = -1;
                                }
                                if (rcbDispFactGrpUsage) {
                                    $find(rcbDispFactGrpUsage.id).findItemByValue(selectedValue).select();
                                }
                            }
                            if (args.get_columnUniqueName() == "TOTAL_MULTIPLY_FACTOR") {
                                var rcbTotFactGrpUsage = $telerik.findElement(args.get_cell(), "rcbTotFactGrpUsage");
                                selectedValue = 1;
                                if ($find("<%= rgReportGroups.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().cells[4].textContent.trim() == "-1") {
                                    selectedValue = -1;
                                }
                                if (rcbTotFactGrpUsage) {
                                    $find(rcbTotFactGrpUsage.id).findItemByValue(selectedValue).select();
                                }
                            }
                        }
                        if (args.get_columnUniqueName() == "AMT_CALC_FCT") {
                            if (args.get_row().id.split("__")[1] >= 0) {
                                $find("<%= rtbAccTypDesc.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_row().control.get_itemIndex() -
                                (args.get_tableView().get_dataItems()[0].get_itemIndex())].getDataKeyValue("ACCNT_TYPES.DESCRIPTION"));
                            $find("<%= rtbCategory.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_row().control.get_itemIndex() -
                                    (args.get_tableView().get_dataItems()[0].get_itemIndex())].getDataKeyValue("ACCNT_TYPES.CATEGORY"));
                            }
                        }
                        rgRepGrpUsages_OnGridCreated($find("<%= rgRepGrpUsages.ClientID%>", ''));

                        if (args.get_row().id.split("__")[1] >= 0) {
                            if (args.get_columnUniqueName() == "DISPLAY_MULTIPLY_FACTOR") {
                                $telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").get_inputDomElement().readOnly = true;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").get_inputDomElement()).keydown(function (e) { return false; });
                                $telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").add_dropDownOpening(function (s, e) { e.set_cancel(true); });
                            }
                            if (args.get_columnUniqueName() == "TOTAL_MULTIPLY_FACTOR") {
                                $telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").get_inputDomElement().readOnly = true;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").get_inputDomElement()).keydown(function (e) { return false; });
                                $telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").add_dropDownOpening(function (s, e) { e.set_cancel(true); });
                            }
                            if (args.get_columnUniqueName() == "ACC_TYP_ID") {
                                $telerik.findControl(args.get_cell(), "rcbAccTypes").get_inputDomElement().readOnly = true;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbAccTypes").get_inputDomElement()).keydown(function (e) { return false; });
                                $telerik.findControl(args.get_cell(), "rcbAccTypes").add_dropDownOpening(function (s, e) { e.set_cancel(true); });
                            }
                        } else {
                            if (args.get_columnUniqueName() == "DISPLAY_MULTIPLY_FACTOR") {
                                $telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").get_inputDomElement().readOnly = false;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").get_inputDomElement()).keydown(function (e) { return true; });
                                $telerik.findControl(args.get_cell(), "rcbDispFactGrpUsage").add_dropDownOpening(function (s, e) { e.set_cancel(false); });
                            }
                            if (args.get_columnUniqueName() == "TOTAL_MULTIPLY_FACTOR") {
                                $telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").get_inputDomElement().readOnly = false;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").get_inputDomElement()).keydown(function (e) { return true; });
                                $telerik.findControl(args.get_cell(), "rcbTotFactGrpUsage").add_dropDownOpening(function (s, e) { e.set_cancel(false); });
                            }
                            if (args.get_columnUniqueName() == "ACC_TYP_ID") {
                                $telerik.findControl(args.get_cell(), "rcbAccTypes").get_inputDomElement().readOnly = false;
                                $telerik.$($telerik.findControl(args.get_cell(), "rcbAccTypes").get_inputDomElement()).keydown(function (e) { return true; });
                                $telerik.findControl(args.get_cell(), "rcbAccTypes").add_dropDownOpening(function (s, e) { e.set_cancel(false); });
                            }
                        }
                    }

                    function rgRepGrpUsages_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "DISPLAY_SEQ" && args.get_row().id.split("__")[1] >= 0) {
                            $find("<%= rtbAccTypDesc.ClientID %>").set_value("");
                            $find("<%= rtbCategory.ClientID %>").set_value("");
                        }
                        if (args.get_columnUniqueName() == "ACC_TYP_ID") {
                            $find("<%= rtbAccTypDesc.ClientID %>").set_value("");
                        $find("<%= rtbCategory.ClientID %>").set_value("");
                        }
                        rgRepGrpUsages_OnGridCreated($find("<%= rgRepGrpUsages.ClientID%>", ''));
                    }

                    function lnkAddRepGrpUsage_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_editItems().length != 0)) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please select Report");
                        }
                        else if ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Report Group.");
                    }
                    else if ($telerik.findElement($find("<%= rgRepGrpUsages.ClientID %>").get_element(), "lnkShowFilter").innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                    }
                    else {
                        $find("<%= rgRepGrpUsages.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView());
                        }
                        return false;
                    }

                    function imgSaveChanges_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || $find("<%= rgReportGroups.ClientID%>").get_masterTableView().get_editItems().length != 0) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        else if (document.getElementById("<%= hfRepID.ClientID%>").value != 0) {
                            if (!$find("<%= rgRepGrpUsages.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgRepGrpUsages.ClientID%>").get_masterTableView())) {
                                if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() >= 0) {
                                        alert("No Changes to Save");
                                        return false;
                                    }
                                }
                            }
                        }
                        $find("<%= rgRepGrpUsages.ClientID%>").get_batchEditingManager().saveChanges($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView());
                        return false;
                    }

                    function lnkCancelChanges_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" || ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_editItems().length != 0)) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        $find("<%= rgRepGrpUsages.ClientID %>").get_batchEditingManager().cancelChanges($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView());
                        return false;
                    }

                    function lnkShowFilter_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Editing" ||
                            ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_editItems().length != 0)) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgRepGrpUsages.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel changes");
                                return false;
                            }
                        }
                        if (document.getElementById('<%= hfRepID.ClientID %>').value == "0") {
                            alert("Please Select Report");
                            return false;
                        }
                        else if ($find('<%= rgReportGroups.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select Report Group.");
                            return false;
                        }
                    }

                    function rcbAccTypes_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() != "") {
                            if (sender.get_highlightedItem() != null) {
                                $find("<%= rtbAccTypDesc.ClientID %>").set_value(sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerHTML);
                                $find("<%= rtbCategory.ClientID %>").set_value(sender.get_highlightedItem().get_element().getElementsByTagName("span")[2].innerHTML);
                                var rtbDispDescID = $find(sender.get_element().id.replace("ACC_TYP_ID_rcbAccTypes", "DISPLAY_DESCRIPTION_rtbDispDesc"));
                                rtbDispDescID.set_value(sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerHTML);
                            }
                            else {
                                sender.set_text("");
                                $find("rtbAccTypDesc").set_value("");
                                $find("rtbCategory").set_value("");
                                $find(sender.get_element().id.replace("ACC_TYP_ID_rcbAccTypes", "DISPLAY_DESCRIPTION_rtbDispDesc")).set_value("");
                            }
                        }
                    }

                    function rgReports_OnCommand() {
                    }

                    function rgReports_OnRowSelected(sender, args) {
                        document.getElementById('<%= hfRepID.ClientID %>').value = args.get_item().get_dataItem()["RepID"];
                        $find('<%= rwSearchReports.ClientID %>').close();
                        document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value = 0;
                        $find("<%= rgGLRep.ClientID %>").get_masterTableView().rebind();
                    }

                    function rgWndReportGroup_OnCommand(sender, args) {
                        args.set_cancel(true);
                        //Added AjaxLoadingPanel by Nithya on 02-06-2018
                        $find("<%= ralpRepGroup.ClientID%>").show("<%= rgWndReportGroup.ClientID%>");
                        wsAccounting.GetReportGrpList(document.getElementById('<%= hfRepID.ClientID %>').value, $find("<%= rgWndReportGroup.ClientID%>").get_masterTableView().get_sortExpressions().toString(), GetReportGrpListSuccess, GetReportGrpListFailure);
                    }

                    function rgWndReportGroup_OnRowSelected(sender, args) {
                        $find('<%= rwSearchRepGroup.ClientID %>').close();
                        document.getElementById('<%= hfRepGrpRowCnt.ClientID %>').value = args.get_itemIndexHierarchical();
                        $find("<%= rgGLRep.ClientID %>").get_masterTableView().rebind();
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblRepGroup" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgGLRep" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" DataSourceID="edsGLReport" ValidationSettings-ValidationGroup="vgReport"
                            Width="100%">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="OnGridCreated" />
                            </ClientSettings>
                            <MasterTableView EditMode="EditForms" AutoGenerateColumns="false" DataKeyNames="RPT_ID"
                                NoMasterRecordsText="">
                                <Columns>
                                    <telerik:GridTemplateColumn EditFormHeaderTextFormat=" ">
                                        <EditItemTemplate>
                                            <table runat="server" style="table-layout: fixed; width: 100%;">
                                                <tr>
                                                    <td style="width: 2%;" valign="top">
                                                        <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            ToolTip="Search Report" Width="20px" OnClientClick="return imgSearch_OnClientClick(this);" />
                                                    </td>
                                                    <td style="width: 2%;" valign="top">
                                                        <asp:ImageButton ID="imgAddReport" runat="server" Width="18px" ToolTip="Add New Report"
                                                            CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddReport_OnClientClicked(this);" />
                                                    </td>
                                                    <td valign="top" style="width: 4%;">
                                                        <asp:Label ID="lblName" Text="Name:" runat="server">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 18%;">
                                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' Width="220px"
                                                            ClientEvents-onkeydown="PreventBackSpaceTemp" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            MaxLength="30" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRepNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvRepName" runat="server" ControlToValidate="rtbName"
                                                            ErrorMessage="Please enter Name" Display="Dynamic" ForeColor="Red" ValidationGroup="vgReport"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 4%;">
                                                        <asp:Label ID="lblTitle" Text="Title:" runat="server">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 18%;">
                                                        <telerik:RadTextBox ID="rtbTitle" runat="server" Text='<%# Bind("TITLE") %>' MaxLength="30"
                                                            Width="220px" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-onkeydown="PreventBackSpaceTemp">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblTitleMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="rtbTitle"
                                                            ErrorMessage="Please enter Title" Display="Dynamic" ForeColor="Red" ValidationGroup="vgReport"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 10%;" valign="top">
                                                        <telerik:RadButton ID="rbQualityCheck" runat="server" Width="120px" Text="Quality Check"
                                                            OnClientClicked="rbQualityCheck_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="width: 10%;" valign="top">
                                                        <telerik:RadButton ID="rbReport" runat="server" Width="120px" Text="Report" OnClientClicked="rbReport_OnClientClicked"
                                                            ToolTip="Press this button to run the report">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="width: 5%;" valign="top">
                                                        <telerik:RadButton ID="rbSave" runat="server" Width="60px" Text="Save" ValidationGroup="vgReport"
                                                            OnClientClicked="rbSave_OnClientClicked" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'>
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="width: 27%;" valign="top">
                                                        <telerik:RadButton ID="rbDelete" runat="server" Width="60px" Text="Delete" OnClientClicking="rbDelete_OnClientClicking"
                                                            CommandName="Delete">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                        <HeaderStyle Width="1100px" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsGLReport" runat="server" DefaultContainerName="Maintenance1"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="GL_REPORTS" Where="it.rpt_id=@P_RPT_ID" OrderBy="it.Name">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfRepID" Name="P_RPT_ID" DbType="Int32" PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblRepGrp" Font-Size="12px" Font-Bold="True" Text="Report Groups"
                                    runat="server"></asp:Label>
                            </legend>
                            <telerik:RadGrid ID="rgReportGroups" runat="server" AllowAutomaticDeletes="True"
                                Width="100%" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsReportGroup"
                                ValidationSettings-ValidationGroup="vgRepGroups">
                                <ClientSettings EnablePostBackOnRowClick="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgReportGroups_OnCommand" OnGridCreated="OnGridCreated" />
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="RG_ID" CommandItemDisplay="Top"
                                    EditMode="InPlace">
                                    <CommandItemTemplate>
                                        <table id="tblReportGroup" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap; width: 20px;" valign="top">
                                                    <asp:ImageButton ID="imgAddRepGrp" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        OnClick="lnkAddRepGrp_OnClick" ToolTip="Add Report Group" ValidationGroup="vgRepGroups"
                                                        CausesValidation="true" OnClientClick="return lnkAddRepGrp_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 10px;" valign="top">
                                                    <asp:LinkButton ID="lnkAddRepGrp" runat="server" Text="Add Report Group" OnClick="lnkAddRepGrp_OnClick"
                                                        OnClientClick="return lnkAddRepGrp_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgSearchRepGrp" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                        ToolTip="Search Report Group" Width="20px" OnClientClick="return imgSearchRepGrp_OnClientClick(this);" />
                                                </td>
                                                <td align="right" valign="top" style="height: 15px; width: 85%;">
                                                    <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRec.png"
                                                        Width="18px" Height="18px" ToolTip="Next Record" OnClientClick="return imgNextRec_OnClientClick(this);" />
                                                    <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PrevRec.png"
                                                        Width="18px" Height="18px" ToolTip="Previous Record" OnClientClick="return imgPrevRec_OnClientClick(this);" />
                                                </td>
                                                <td align="right" style="width: 10px" valign="top">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        ToolTip="Refresh" Height="18px" Width="18px" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" ItemStyle-Wrap="false" UniqueName="Edit"
                                            InsertText="Save" UpdateText="Update">
                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.UInt32" HeaderText="Disp Seq"
                                            UniqueName="DISPLAY_SEQ">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbDispSeqRepGrp" runat="server" Width="90px" MaxLength="10"
                                                    DbValue='<%# Bind("DISPLAY_SEQ") %>' DataType="Number" TabIndex="1" NumberFormat-DecimalDigits="0"
                                                    NumberFormat-GroupSeparator="">
                                                </telerik:RadNumericTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDispSeq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="NAME" HeaderText="Name" UniqueName="NAME">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbNameRepGrp" runat="server" MaxLength="60" Text='<%# Bind("NAME") %>'
                                                    SkinID="NoBold" Width="270px" TabIndex="2">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbNameRepGrp"
                                                    Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgRepGroups"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" Width="400px" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DISPLAY_MULTIPLY_FACTOR" DataType="System.Int16"
                                            HeaderText="Display Factor" UniqueName="DISPLAY_MULTIPLY_FACTOR">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbDispFact" runat="server" Width="50px" DataSourceID="sdsDispTotFact"
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    DataTextField="Value" DataValueField="Value" DropDownWidth="200px" SelectedValue='<%# Bind("DISPLAY_MULTIPLY_FACTOR") %>'
                                                    TabIndex="3">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text="Meaning"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text='<%# Eval("Value") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text='<%# Eval("Meaning") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDISPLAY_MULTIPLY_FACTOR" runat="server" Text='<%# Eval("DISPLAY_MULTIPLY_FACTOR") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="90px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TOTAL_MULTIPLY_FACTOR" DataType="System.Int16"
                                            HeaderText="Total Factor" UniqueName="TOTAL_MULTIPLY_FACTOR">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbTotFact" runat="server" Width="50px" DataSourceID="sdsDispTotFact"
                                                    DataTextField="Value" DataValueField="Value" DropDownWidth="200px" TabIndex="4"
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    SelectedValue='<%# Bind("TOTAL_MULTIPLY_FACTOR") %>'>
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text="Meaning"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text='<%# Eval("Value") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text='<%# Eval("Meaning") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTOTAL_MULTIPLY_FACTOR" runat="server" Text='<%# Eval("TOTAL_MULTIPLY_FACTOR") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="90px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RG_ID_PARENT" DataType="System.Int64" HeaderText="Parent Report Group Name"
                                            UniqueName="RG_ID_PARENT">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbParGrpName" runat="server" SelectedValue='<%# Bind("RG_ID_PARENT") %>'
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    TabIndex="5" Width="400px" DataValueField="RG_ID" EmptyMessage="Select" DataTextField="NAME"
                                                    DataSourceID="edsParentGrp" DropDownWidth="400px" HighlightTemplatedItems="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 300px;" valign="top">
                                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblDispSeq" runat="server" Text="Disp Seq"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 300px;" valign="top">
                                                                    <asp:Label ID="lblNameVal" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblDispSeqVal" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblRG_ID_PARENT" runat="server" Text='<%# Eval("GL_REPORT_GROUPS2.NAME") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="400px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="RG_ID" DataType="System.Int32" Visible="false"
                                            UniqueName="RG_ID">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="0px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsReportGroup" runat="server" Include="GL_REPORT_GROUPS2"
                                OnUpdating="edsReportGroup_CUDFunction" OnInserting="edsReportGroup_CUDFunction"
                                DefaultContainerName="Maintenance1" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="GL_REPORT_GROUPS" OrderBy="it.DISPLAY_SEQ,it.NAME">
                            </asp:EntityDataSource>
                            <asp:EntityDataSource ID="edsParentGrp" runat="server" DefaultContainerName="Maintenance1"
                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                EntitySetName="GL_REPORT_GROUPS" Where="it.rpt_id=@P_RPT_ID" OrderBy="it.display_seq,it.name">
                                <WhereParameters>
                                    <asp:ControlParameter ControlID="hfRepID" Name="P_RPT_ID" DbType="Int32" PropertyName="Value" />
                                </WhereParameters>
                            </asp:EntityDataSource>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblRepGrpUsages" runat="server" Text="Report Group Usages" Font-Name="segoe ui"
                                    fore-color="black" Font-Size="12px" Font-Bold="True"></asp:Label>
                            </legend>
                            <telerik:RadGrid ID="rgRepGrpUsages" runat="server" AllowAutomaticDeletes="True"
                                Width="100%" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                                AllowSorting="True" DataSourceID="edsReportGroupUsages">
                                <ValidationSettings ValidationGroup="validateDesc"></ValidationSettings>
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-FrozenColumnsCount="2">
                                    <ClientEvents OnCommand="rgRepGrpUsages_OnCommand" OnBatchEditOpened="rgRepGrpUsages_OnBatchEditOpened"
                                        OnBatchEditOpening="rgRepGrpUsages_OnBatchEditOpening" OnBatchEditClosed="rgRepGrpUsages_OnBatchEditClosed"
                                        OnGridCreated="rgRepGrpUsages_OnGridCreated" />
                                    <Selecting AllowRowSelect="false" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" ClientDataKeyNames="ACCNT_TYPES.DESCRIPTION,ACCNT_TYPES.CATEGORY"
                                    CommandItemDisplay="Top" EditMode="Batch" DataKeyNames="RGU_ID">
                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                    <CommandItemTemplate>
                                        <table id="tblRepGrpUsages" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap; width: 10px" valign="top">
                                                    <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Group Usage" OnClientClick="return lnkAddRepGrpUsage_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 90px" valign="top">
                                                    <asp:LinkButton ID="lnkAddRepGrpUsage" runat="server" Text="Add Group Usage" OnClientClick="return lnkAddRepGrpUsage_OnClientClick(this);"
                                                        SkinID="NoBold"></asp:LinkButton>
                                                </td>
                                                <td style="width: 10px; white-space: nowrap;" valign="top">
                                                    <asp:ImageButton ID="imgSaveChanges" runat="server" CausesValidation="true" ImageUrl="~/Picture/Save.gif"
                                                        ToolTip="Save changes" OnClientClick="return imgSaveChanges_OnClientClick(this)" />
                                                </td>
                                                <td style="white-space: nowrap; width: 75px;" valign="top">
                                                    <asp:LinkButton ID="lnkSaveChanges" runat="server" Text="Save changes" OnClientClick="return imgSaveChanges_OnClientClick(this)"
                                                        CausesValidation="true"></asp:LinkButton>
                                                </td>
                                                <td style="width: 10px; white-space: nowrap;" valign="top">
                                                    <asp:ImageButton ID="imgCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                        ToolTip="Cancel changes" OnClientClick="return lnkCancelChanges_OnClientClick(this)" />
                                                </td>
                                                <td align="left" style="white-space: nowrap;" valign="top">
                                                    <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return lnkCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td align="right" valign="top">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 60px" valign="top">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkShowFilter_OnClientClick();"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 10px" valign="top">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_SEQ column"
                                            FilterControlWidth="70%" HeaderText="Disp Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ"
                                            AllowFiltering="true" AutoPostBackOnFilter="true">
                                            <EditItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="border: 0px;">
                                                            <telerik:RadNumericTextBox ID="rntbDispSeq" runat="server" Width="70px" MaxLength="10"
                                                                DbValue='<%# Bind("DISPLAY_SEQ") %>' TabIndex="1" NumberFormat-GroupSeparator=""
                                                                NumberFormat-DecimalDigits="0">
                                                            </telerik:RadNumericTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDispSeq" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ACC_TYP_ID" FilterControlAltText="Filter ACC_TYP_ID column"
                                            HeaderText="Account Type" SortExpression="ACCNT_TYPES.ACC_TYP_CODE" UniqueName="ACC_TYP_ID"
                                            DataType="System.String" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbAccTypes" runat="server" DropDownWidth="480px" TabIndex="2"
                                                    Filter="StartsWith" AllowCustomText="false" DataValueField="ACC_TYP_ID" Width="100px"
                                                    HighlightTemplatedItems="true" MarkFirstMatch="true" DataTextField="ACC_TYP_CODE"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    DataSourceID="edsAccTypes" EmptyMessage="Select" OnClientDropDownClosed="rcbAccTypes_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    <asp:Label ID="lblComboAccTypeCode" runat="server" Text="Account Type" />
                                                                </td>
                                                                <td align="left" style="width: 290px;" valign="top">
                                                                    <asp:Label ID="lblComboDescription" runat="server" Text="Description" />
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblComboCategory" runat="server" Text="Category" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 100px;" valign="top">
                                                                    <asp:Label ID="lblComboAccTypeCodeVal" runat="server" SkinID="NoBold" Text='<%# Eval("ACC_TYP_CODE")%>' />
                                                                </td>
                                                                <td align="left" style="width: 290px;" valign="top">
                                                                    <asp:Label ID="lblComboDescriptionVal" runat="server" SkinID="NoBold" Text='<%# Eval("Description")%>' />
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblComboCategoryVal" runat="server" SkinID="NoBold" Text='<%# Eval("Category") %>' />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblAccTypeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAccType" runat="server" Display="Dynamic" ControlToValidate="rcbAccTypes"
                                                    ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="validateDesc"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAccTypCode" runat="server" Text='<%# Eval("ACCNT_TYPES.ACC_TYP_CODE") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DISPLAY_DESCRIPTION" FilterControlAltText="Filter DISPLAY_DESCRIPTION column"
                                            HeaderText="Description on Report" SortExpression="DISPLAY_DESCRIPTION" UniqueName="DISPLAY_DESCRIPTION"
                                            AutoPostBackOnFilter="true" FilterControlWidth="90%">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbDispDesc" runat="server" Width="410px" MaxLength="60"
                                                    TabIndex="3" Text='<%# Bind("DISPLAY_DESCRIPTION") %>'>
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDispDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_DESCRIPTION") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="450px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="450px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DISPLAY_MULTIPLY_FACTOR" DataType="System.Decimal"
                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter DISPLAY_MULTIPLY_FACTOR column"
                                            HeaderText="Display Factor" SortExpression="DISPLAY_MULTIPLY_FACTOR" UniqueName="DISPLAY_MULTIPLY_FACTOR"
                                            FilterControlWidth="65%">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbDispFactGrpUsage" runat="server" Width="50px" DropDownWidth="200px"
                                                    DataTextField="Value" DataValueField="Value" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" TabIndex="4" DataSourceID="sdsDispTotFact">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text="Meaning"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text='<%# Eval("Value") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text='<%# Eval("Meaning") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDispMulFact" runat="server" Text='<%# Eval("DISPLAY_MULTIPLY_FACTOR") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Width="90px" Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TOTAL_MULTIPLY_FACTOR" DataType="System.Decimal"
                                            FilterControlAltText="Filter TOTAL_MULTIPLY_FACTOR column" HeaderText="Total Factor"
                                            AutoPostBackOnFilter="true" SortExpression="TOTAL_MULTIPLY_FACTOR" UniqueName="TOTAL_MULTIPLY_FACTOR"
                                            FilterControlWidth="65%">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbTotFactGrpUsage" runat="server" Width="50px" TabIndex="5"
                                                    DropDownWidth="200px" DataValueField="Value" DataTextField="Value" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    DataSourceID="sdsDispTotFact">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text="Meaning"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblValue" runat="server" Text='<%# Eval("Value") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblMeaning" runat="server" Text='<%# Eval("Meaning") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDispTotFact" runat="server" Text='<%# Eval("TOTAL_MULTIPLY_FACTOR") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Width="90px" Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AMT_CALC_FCT" FilterControlAltText="Filter AMT_CALC_FCT column"
                                            AutoPostBackOnFilter="true" HeaderText="Function Call to Calculate Amount" SortExpression="AMT_CALC_FCT"
                                            FilterControlWidth="90%" UniqueName="AMT_CALC_FCT">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbFuncCal" runat="server" Width="410px" MaxLength="250"
                                                    DisplayText="gl_pkg.gl_acc_typ_sum(:p_acc_typ_id,:p_from_date,:p_to_date)" Text='<%# Bind("AMT_CALC_FCT") %>'
                                                    TabIndex="6">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAmtCalFnc" runat="server" SkinID="NoBold" Text='<%# Eval("AMT_CALC_FCT") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="450px" VerticalAlign="Top" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="450px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                            <HeaderStyle Width="60px" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsReportGroupUsages" runat="server" Include="ACCNT_TYPES"
                                DefaultContainerName="Maintenance1" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="GL_REPORT_GROUP_USAGES"
                                OrderBy="it.DISPLAY_SEQ,it.DISPLAY_DESCRIPTION">
                            </asp:EntityDataSource>
                            <asp:SqlDataSource ID="sdsDispTotFact" runat="server" ProviderName="Oracle.DataAccess.Client"
                                SelectCommand="SELECT
                                            1 Value,'Leave Unchanged' Meaning
                                       FROM 
                                            DUAL UNION
                                       SELECT
                                            -1 Value,'Inverse the value' Meaning
                                       FROM
                                            DUAL
                                       ORDER BY
                                            Meaning"></asp:SqlDataSource>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:HiddenField ID="hfRepID" runat="server" />
                        <asp:HiddenField ID="hfRepGrpRowCnt" runat="server" Value="" />
                        <asp:HiddenField ID="hfSaveChanges" runat="server" />
                        <asp:EntityDataSource ID="edsAccTypes" runat="server" DefaultContainerName="Maintenance1"
                            EnableFlattening="False" EntitySetName="ACCNT_TYPES" OrderBy="it.CATEGORY,it.ACC_TYP_CODE">
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr align="center">
                    <td valign="top">
                        <table>
                            <tr align="center">
                                <td valign="top">
                                    <asp:Label ID="lblAccTypDesc" runat="server" Text="Account Type Description:"></asp:Label>
                                </td>
                                <td style="padding-left: 10px;" valign="top">
                                    <telerik:RadTextBox ID="rtbAccTypDesc" runat="server" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="padding-left: 20px;" valign="top">
                                    <asp:Label ID="lblCategory" runat="server" Text="Category:"></asp:Label>
                                </td>
                                <td style="padding-left: 10px;" valign="top">
                                    <telerik:RadTextBox ID="rtbCategory" runat="server" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwSearchReports" runat="server" Behaviors="Close, Move" Title="Reports"
                Width="670px" Modal="true" KeepInScreenBounds="true" VisibleStatusbar="false">
                <ContentTemplate>
                    <table id="tblReport" runat="server" width="100%">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgReports" runat="server" Width="100%">
                                    <ClientSettings Selecting-AllowRowSelect="true" Scrolling-UseStaticHeaders="true"
                                        ClientEvents-OnCommand="rgReports_OnCommand" Scrolling-AllowScroll="true" ClientEvents-OnRowSelected="rgReports_OnRowSelected">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        Width="100%" CommandItemDisplay="None" HeaderStyle-VerticalAlign="Top">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                ItemStyle-Width="30px" HeaderStyle-VerticalAlign="Top" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="RepName" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="250px"
                                                HeaderStyle-VerticalAlign="Top" ItemStyle-Width="250px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Title" DataField="RepTitle" HeaderStyle-Font-Bold="true"
                                                ItemStyle-Width="250px" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="250px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="RepID" Visible="false" DataField="RepID">
                                                <HeaderStyle Width="0px" />
                                                <ItemStyle Width="0px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwSearchRepGroup" runat="server" Behaviors="Close, Move" Title="Reports"
                Modal="true" KeepInScreenBounds="true" VisibleStatusbar="false" Width="550px">
                <ContentTemplate>
                    <table id="tblRepGrps" runat="server">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgWndReportGroup" runat="server" AllowSorting="true" Font-Size="8pt"
                                    EnableViewState="false" Width="100%">
                                    <ClientSettings Selecting-AllowRowSelect="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true"
                                        ClientEvents-OnRowSelected="rgWndReportGroup_OnRowSelected" ClientEvents-OnCommand="rgWndReportGroup_OnCommand">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None" HeaderStyle-VerticalAlign="Top">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                ItemStyle-Width="30px" HeaderStyle-VerticalAlign="Top" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="RepGrpName" SortExpression="name"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="300px" ItemStyle-Width="300px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Display Factor" DataField="DispFact" SortExpression="display_multiply_factor"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="195px" HeaderStyle-VerticalAlign="Top"
                                                ItemStyle-Width="195px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="RepGrpID" Visible="false" DataField="RepGrpID">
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
