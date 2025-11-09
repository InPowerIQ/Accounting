<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintChecks.aspx.vb" Inherits="Payables_PrintChecks" %>

<%@ Register Src="~/Tools/ucBankAccounts.ascx" TagName="ucBankAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPrintChecks" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintChecks" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPrintChecks" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPrintChecks" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPrintChecks">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPrintChecks" LoadingPanelID="ralpPrintChecks" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPrintChecks" runat="server">
            <script type="text/javascript">
                var alertFlag = "N", amount = "", batch = "", memo = "";
                var showPendingMsg = "N";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RefreshPrintChk(BnkAccId) {
                    document.getElementById("<%=hfBnkAccID.ClientID %>").value = BnkAccId;
                    $find("<%= rbCheckReg.ClientID %>").click();                
                }

                function pageLoad(sender, args) {
                    if (document.getElementById("<%=hfGenReport.ClientID %>").value != "") {
                        PrintCheckReportGen(document.getElementById("<%=hfGenReport.ClientID %>").value);
                        document.getElementById("<%=hfGenReport.ClientID %>").value = "";
                    }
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

                function ucBankAccReturn(BnkAccID, BnkAccCode) {
                    document.getElementById("<%=hfBnkAccID.ClientID %>").value = BnkAccID;
                    document.getElementById("<%=hfBnkAccCode.ClientID %>").value = BnkAccCode;
                }

                function rbPrintChecks_OnClientClicking(sender, args) {
                    if (document.getElementById("<%=hfBnkAccID.ClientID %>").value == "0" || document.getElementById("<%=hfBnkAccID.ClientID %>").value == "") {
                        alertFlag = "Y";
                        alert("Please choose a Bank Account");
                    }

                    if (alertFlag == "N") {
                        var count = 0;
                        var items = $find('<%= rgCheckRegister.ClientID%>').get_masterTableView().get_dataItems();
                        for (var i = 0; i < items.length; i++) {
                            var row = items[i];
                            var PrintChksSelectCheckBox = document.getElementById(row.findElement("PrintChksSelectCheckBox").id);
                            var VoidChks = document.getElementById(row.findElement("cbVoidReIssue").id);

                            if (PrintChksSelectCheckBox.checked && !VoidChks.checked) {
                                count = count + 1;
                                break;
                            }
                        }

                        if (count == 0) {
                            alertFlag = "Y";
                            alert("Please select checks to print");
                        }
                    }

                    if (alertFlag == "N") {

                        if ($find(sender.get_id().replace("rbPrintChecks", "rntbChkBatch")).get_value() == "") {
                            alert("Check Batch not set");
                            args.set_cancel(true);
                        }
                        else if ($find(sender.get_id().replace("rbPrintChecks", "rntbNxtChkNum")).get_value() == "") {
                            alert("Next Check # not set");
                            args.set_cancel(true);
                        }
                        else {
                            sender.set_autoPostBack(false);
                            PageMethods.GetCashAccID(document.getElementById("<%=hfBnkAccCode.ClientID %>").value, function GetCashAccIDSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] == "") {
                                        alert("Manage_Check_Update: Cash Account not found");
                                        args.set_cancel(true);
                                    }
                                    else {
                                        document.getElementById("<%=hfCashAccID.ClientID %>").value = result.split("|")[1];
                                        sender.set_autoPostBack(true);
                                        sender.click();
                                    }
                                }
                                else {
                                    alert(result.split("|")[1]);
                                }
                            }
                         , function GetCashAccIDFailure(result) {
                             alert(result.get_message());
                         });
                        }
                    } else if (alertFlag == "Y") {
                        alertFlag = "N";
                        args.set_cancel(true);
                    }
                }

                function rbPreNxtChkBtch_OnClientClicking(sender, args) {
                    if (document.getElementById("<%=hfBnkAccID.ClientID %>").value == "0" || document.getElementById("<%=hfBnkAccID.ClientID %>").value == "") {
                        alert("Please choose a Bank Account");
                        args.set_cancel(true);
                    }
                    else if ($find(sender.get_id().replace("rbPreNxtChkBtch", "rbPrintChecks")).get_enabled() == false) {
                        if (document.getElementById("<%= lblErrorMsg.ClientID %>").innerHTML != "" || showPendingMsg == "Y") {
                            if (document.getElementById("<%= lblErrorMsg.ClientID %>").innerHTML != "CHK_AMT_NOT_MATCH_PAID_AMT") {
                                //If any error occurs while print checks, and then if we click prepare next batch button we need to show the following error.
                                alert("Pending changes/updates must first be cleared or saved");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 46)) {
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

                function rgCheckRegister_OnCommand(sender, args) {
                    if (document.getElementById("<%=hfBnkAccID.ClientID %>").value == "0" || document.getElementById("<%=hfBnkAccID.ClientID %>").value == "") {
                        alert("Please select Bank Account");
                        args.set_cancel(true);
                    }
                }

                function cbVoidReIssue_onclick(sender) {
                    if (document.getElementById(sender.id.replace("cbVoidReIssue", "lblDocNum")).innerHTML == "") {
                        alert("Field is protected against update");
                        return false;
                    } 
                    else {
                        if (sender.checked) {
                            showPendingMsg = "Y";
                            amount = document.getElementById(sender.id.replace("cbVoidReIssue", "lblAmtChk")).innerHTML;
                            batch = document.getElementById(sender.id.replace("cbVoidReIssue", "lblBatch")).innerHTML;
                            memo = $find(sender.id.replace("cbVoidReIssue", "rtbMemo")).get_value();

                            document.getElementById(sender.id.replace("cbVoidReIssue", "lblAmtChk")).innerHTML = "$.00";
                            document.getElementById(sender.id.replace("cbVoidReIssue", "lblBatch")).innerHTML = "";
                            $find(sender.id.replace("cbVoidReIssue", "rtbMemo")).set_value("VOID(" + amount + ") " + memo);
                        } 
                        else {
                            showPendingMsg = "N";
                            document.getElementById(sender.id.replace("cbVoidReIssue", "lblAmtChk")).innerHTML = amount;
                            document.getElementById(sender.id.replace("cbVoidReIssue", "lblBatch")).innerHTML = batch;
                            $find(sender.id.replace("cbVoidReIssue", "rtbMemo")).set_value(memo);
                        }
                    }
                }

                function rbSave_OnClientClicking(sender, args) {                   
                    if (document.getElementById("<% =hfAllowSave.ClientID %>").value == "Y") {
                        alertFlag = "N";
                        var IsAnyChgs = "N";

                        if ((document.getElementById("<%= hfBnkAccID.ClientID %>").value == "0") || (document.getElementById("<%= hfBnkAccID.ClientID %>").value == "")) {
                            alertFlag = "Y";
                            IsAnyChgs = "Y";
                            alert("Please select Bank Account");
                        }
                        else {
                            for (var i = 0; i < $find('<%= rgCheckRegister.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                var row = $find('<%= rgCheckRegister.ClientID%>').get_masterTableView().get_dataItems()[i];
                                if (document.getElementById(row.findElement("lblDocNum").id).innerHTML != "") {
                                    IsAnyChgs = "Y";
                                    var PrintChksSelectCheckBox = document.getElementById(row.findElement("PrintChksSelectCheckBox").id);
                                    var VoidChks = document.getElementById(row.findElement("cbVoidReIssue").id);

                                    if (PrintChksSelectCheckBox.checked && VoidChks.checked) {
                                        alertFlag = "Y";
                                        alert("Both Print and Void checkboxes can not be checked");
                                    }
                                    else if (!PrintChksSelectCheckBox.checked && !VoidChks.checked) {
                                        alertFlag = "Y";
                                        alert("Either Print checkbox or Void checkbox must be checked");
                                    }
                                    if (alertFlag == "Y") {
                                        break;
                                    }
                                }
                            }
                        }

                        if (IsAnyChgs == "N") {
                            alert("No changes to save");
                            args.set_cancel(true);
                        }

                        else if (alertFlag == "N") {
                            IsAnyChgs = "N";
                            showPendingMsg = "N";

                        } else if (alertFlag == "Y") {
                            alertFlag = "N";
                            IsAnyChgs = "N";
                            args.set_cancel(true);
                        }
                    } else {
                        alert("No changes to save");
                        args.set_cancel(true);
                    }
                }

                // Modified by Vignesh Babu S S on 02-Feb-2018
                function rgCheckRegister_OnGridCreated(sender, args) {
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
                    var decideHt = browserWinHeight - 250;
                    var CheckRegisterGridHt = decideHt * 0.7;
                    if (sender != null) {
                        var CheckRegisterScrollArea = sender.GridDataDiv;
                        var CheckRegisterdataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (CheckRegisterScrollArea != null) {
                            if (CheckRegisterGridHt > CheckRegisterdataHeight) {
                                CheckRegisterScrollArea.style.height = CheckRegisterdataHeight + 17 + "px";
                            }
                            else {
                                CheckRegisterScrollArea.style.height = CheckRegisterGridHt + "px";
                            }
                        }
                    }
                }

                function PrintCheckReportGen(param) {
                    if (document.getElementById("<%= lblErrorMsg.ClientID %>").innerHTML == "") {
                        var rdfparam = "+P_P_CKR_BATCH=" + param;
                        var trdxparam = "+P_CKR_BATCH=" + param;
                        $find("<%= ralpPrintChecks.ClientID %>").show("<%= tblPrintChecks.ClientID %>");
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        // To call new trdx report via webservice call
                                        PageMethods.GetPrintChecksReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                               else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsAccounting.GetReportFileName("ap_pay_chk", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsAccounting.GetReportFileName("ap_pay_chk", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                // To call new trdx report via webservice call
                                PageMethods.GetPrintChecksReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }

                function GetReportFileNameSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                        $find("<%= ralpPrintChecks.ClientID %>").hide("<%= tblPrintChecks.ClientID %>");
                    }
                    else {
                        $find("<%= ralpPrintChecks.ClientID %>").hide("<%= tblPrintChecks.ClientID %>");
                        alert(retVal.split("|")[1]);
                        return false;
                    }
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpPrintChecks.ClientID %>").hide("<%= tblPrintChecks.ClientID %>");
                    alert(result.get_message());
                    return false;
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
        <table id="tblPrintChecks" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <UC:ucBankAccounts ID="ucBankAccounts" runat="server" />
                    <asp:HiddenField ID="hfBnkAccID" runat="server" Value="0" />
                    <asp:HiddenField ID="hfBnkAccCode" runat="server" />
                    <asp:HiddenField ID="hfCashAccID" runat="server" Value="0" />
                    <asp:HiddenField ID="hfAllowSave" runat="server" Value="Y" />
                    <asp:HiddenField ID="hfGenReport" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset style="width: 753px;">
                        <telerik:RadGrid ID="rgPayChkReport" runat="server" Width="750px">
                            <MasterTableView AutoGenerateColumns="false" Width="750px">
                                <NoRecordsTemplate>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn UniqueName="PayChkReport" EditFormHeaderTextFormat=" "
                                        HeaderText="AP Pay Check Report" HeaderStyle-Font-Bold="true">
                                        <EditItemTemplate>
                                            <table>
                                                <td>
                                                    <asp:Label ID="lblNxtChkNum" Text="Next Check #" runat="server">
                                                    </asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadNumericTextBox ID="rntbNxtChkNum" runat="server" Width="80px" NumberFormat-DecimalDigits="0"
                                                        MaxLength="6" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="padding-left: 20px;">
                                                    <asp:Label ID="lblChkBatch" runat="server" Text="Check Batch #"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadNumericTextBox ID="rntbChkBatch" runat="server" ReadOnly="true" Width="80px"
                                                        NumberFormat-DecimalDigits="0" MaxLength="6" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="padding-left: 20px;">
                                                    <telerik:RadButton ID="rbPrintChecks" runat="server" Text="Print Checks" OnClientClicking="rbPrintChecks_OnClientClicking"
                                                        OnClick="rbPrintChecks_OnClick" Width="150px" AutoPostBack="true" ToolTip="Print Checks">
                                                    </telerik:RadButton>
                                                </td>
                                                <td style="padding-left: 20px;">
                                                    <telerik:RadButton ID="rbPreNxtChkBtch" runat="server" Text="Prepare Next Check Batch"
                                                        ToolTip="Prepare Next Check Batch" OnClientClicking="rbPreNxtChkBtch_OnClientClicking"
                                                        OnClick="rbPreNxtChkBtch_OnClick">
                                                    </telerik:RadButton>
                                                </td>
                                            </table>
                                        </EditItemTemplate>
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset>
                        <legend>
                            <asp:Label ID="lblCheckRegister" Text="Check Register" runat="server" /></legend>
                        <telerik:RadGrid ID="rgCheckRegister" runat="server" DataSourceID="sdsCheckRegister"
                            AutoGenerateColumns="False" AllowMultiRowSelection="True" Width="100%" AllowSorting="true"
                            AllowFilteringByColumn="false">
                            <ClientSettings>
                                <Selecting AllowRowSelect="True"></Selecting>
                                <ClientEvents OnGridCreated="rgCheckRegister_OnGridCreated" OnCommand="rgCheckRegister_OnCommand">
                                </ClientEvents>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <MasterTableView Width="100%" TableLayout="Fixed" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    There are no Checks to display.
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCmdCyleTypes" runat="server" width="100%">
                                        <tr>
                                            <td align="right" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    ToolTip="Clear Filter" Visible="false">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    ToolTip="Show Filter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefreshCheckRegister" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="PrintChks">
                                        <HeaderStyle Width="45px" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Center" Width="45px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="ckr_id" HeaderText="Check ID" UniqueName="ckr_id"
                                        Display="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="doc_num" HeaderText="Check #" UniqueName="doc_num"
                                        SortExpression="doc_num" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDocNum" runat="server" SkinID="NoBold" Text='<%# Eval("doc_num") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn DataField="ckr_date" FilterControlAltText="Filter ckr_date column"
                                        DataType="System.DateTime" HeaderText="Date" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterDateFormat="MM-dd-yyyy" SortExpression="ckr_date" UniqueName="ckr_date"
                                        PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120px" Wrap="false"
                                            Font-Bold="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="pty_name" HeaderText="Name" UniqueName="pty_name"
                                        SortExpression="pty_name" FilterControlWidth="300px" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="amount_chk" HeaderText="Amount" UniqueName="amount_chk"
                                        SortExpression="amount_chk" FilterControlWidth="60px" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblAmtChk" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk","{0:C}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Void and <br/> Re-Issue?" UniqueName="VoidChks"
                                        AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbVoidReIssue" runat="server" onclick="return cbVoidReIssue_onclick(this)" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ckr_batch" HeaderText="Batch" UniqueName="ckr_batch"
                                        SortExpression="ckr_batch" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblBatch" runat="server" SkinID="NoBold" Text='<%# Eval("ckr_batch") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="memo" HeaderText="Memo" UniqueName="memo"
                                        SortExpression="memo" FilterControlWidth="300px" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Eval("memo") %>' MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Width="100%">
                                            </telerik:RadTextBox>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </fieldset>
                    <asp:SqlDataSource ID="sdsCheckRegister" runat="server" ProviderName="Oracle.DataAccess.Client"
                        SelectCommand="SELECT 
                                        cr.ckr_id
	                                    , TO_CHAR(cr.ckr_date, 'MM/DD/YY')	ckr_date
	                                    , cr.doc_num
	                                    , cr.pty_id
                                        , (SELECT p.name || NVL2(p.name_f,', ' || p.name_f, NULL) || NVL2(p.name_mi,' ' || p.name_mi, NULL)  FROM parties p WHERE p.pty_id = cr.pty_id) pty_name 
	                                    , (SELECT p.name FROM parties p WHERE p.pty_id = cr.pty_id) pty_name
	                                    , cr.amount_chk
	                                    , cr.memo
	                                    , cr.ckr_batch
	                                    , cr.bnk_acc_id
	                                    , cr.rcncl_id
	                                    , TO_CHAR(cr.gl_date, 'MM/DD/YY')	gl_date	
                                    FROM 
                                        chk_regs cr
                                    WHERE
                                        cr.bnk_acc_id = :P_BNK_ACC_ID
	                                    AND cr.ckr_type = 'V' 
	                                    AND cr.ckr_batch IS NULL
	                                    AND cr.doc_num IS NULL
                                        AND cr.amount_chk &lt;&gt; 0
                                    ORDER BY
                                        cr.doc_num DESC
	                                ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfBnkAccID" DbType="Int32" Name="P_BNK_ACC_ID" PropertyName="value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" Width="100px" OnClientClicking="rbSave_OnClientClicking"
                        ToolTip="Save">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" ToolTip="Cancel">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblErrorMsg" runat="server" ForeColor="Red" SkinID="custom" Style="display: none;"></asp:Label>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfparam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
         <telerik:RadButton ID="rbCheckReg" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
