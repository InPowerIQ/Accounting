<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckRegister.aspx.vb" Inherits="General_Ledger_CheckRegister" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucBankAccounts.ascx" TagName="ucBankAccounts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        #rgChkReg .rgSelectedRow {
            background-color: rgb(151, 184, 232) !important;
        }

        .RadInput, .RadInputMgr {
            vertical-align: top !important;
        }

        #rgGLS .rgBatchCurrent {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="frmChkRegister" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpChkReg" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmChkReg" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramChkReg" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblChkReg">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblChkReg" LoadingPanelID="ralpChkReg" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgBankAcc">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblChkReg" LoadingPanelID="ralpChkReg" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbChkReg" runat="server">
            <script type="text/javascript">
                var rdpGLDate = "", rdpCkrDate = "", GLDateFlag = "Y", GLSelectedDate = "", GLOldDate = "";
                var amt_chk = "", amt_dep = "", memo = "", amt_cr = "0", amt_db = "0", cashAccntNum = "", cashAccntID = "", showAccntVal = "Y", rfvAccount = "", ManageVoidFlag = "N";
                var grpUsgGridMode = "", linkCreateGLS = "", currEditRowGLS, custValidFlag = "N";
                var allowSaveFlag = "Y", rtbAccNumSearch, rtbAccIDSearch, rtbAccName;

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ucBankAccReturn(BnkAccID, BnkAccCode, CashAccID, CashAccNum) {
                    document.getElementById("<%= hfBnkAccntID.ClientID %>").value = BnkAccID;
                    document.getElementById("<%= hfCashAccID.ClientID %>").value = CashAccID;
                    document.getElementById("<%= hfCashAccNum.ClientID %>").value = CashAccNum;
                }

                function rgChkReg_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfBnkAccntID.ClientID %>").value == 0) {
                        alert("Please select Bank Account");
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfCashAccID.ClientID %>").value == "") {
                        alert("Cash Account not found. Posting will fail unless a GL Account is associated with this Bank Account.");
                        args.set_cancel(true);
                    }
                }

                function imgFind_OnClientClick(sender) {
                    rtbPartyID = $find(sender.id.replace("imgFind", "rtbPartyID"));
                    lblPartyNameEdit = document.getElementById(sender.id.replace("imgFind", "lblPartyNameEdit"));
                    lblAddressEdit = document.getElementById(sender.id.replace("imgFind", "lblAddressEdit"));
                    lblAddress2Edit = document.getElementById(sender.id.replace("imgFind", "lblAddress2Edit"));
                    lblCityEdit = document.getElementById(sender.id.replace("imgFind", "lblCityEdit"));
                    lblStateEdit = document.getElementById(sender.id.replace("imgFind", "lblStateEdit"));
                    lblZipEdit = document.getElementById(sender.id.replace("imgFind", "lblZipEdit"));
                    lblZipExtEdit = document.getElementById(sender.id.replace("imgFind", "lblZipExtEdit"));
                    ucPartySearch("Vendor", "V");
                    return false;
                }

                function ucPartySearchReturn(ptyID, accID, accnum, accname, Name, PtyNum, Address, Address2, City, State, Zip, ZipExt) {
                    document.getElementById("<%= hfPtyID.ClientID %>").value = ptyID;
                    rtbPartyID.set_value(PtyNum);
                    lblPartyNameEdit.innerHTML = Name;

                    if (Address != null)
                        lblAddressEdit.innerHTML = Address;
                    else
                        lblAddressEdit.innerHTML = "";

                    if (Address2 != null)
                        lblAddress2Edit.innerHTML = Address2;
                    else
                        lblAddress2Edit.innerHTML = "";

                    if (City != null)
                        lblCityEdit.innerHTML = City;
                    else
                        lblCityEdit.innerHTML = "";

                    if (State != null)
                        lblStateEdit.innerHTML = State;
                    else
                        lblStateEdit.innerHTML = "";

                    if (Zip != null)
                        lblZipEdit.innerHTML = Zip;
                    else
                        lblZipEdit.innerHTML = "";

                    if (ZipExt != null)
                        lblZipExtEdit.innerHTML = ZipExt;
                    else
                        lblZipExtEdit.innerHTML = "";
                }

                function rtbPartyID_OnBlur(sender, args) {
                    rtbPartyID = $find(sender.get_id().replace("rtbPartyID", "rtbPartyID"));
                    lblPartyNameEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblPartyNameEdit"));
                    lblAddressEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblAddressEdit"));
                    lblAddress2Edit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblAddress2Edit"));
                    lblCityEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblCityEdit"));
                    lblStateEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblStateEdit"));
                    lblZipEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblZipEdit"));
                    lblZipExtEdit = document.getElementById(sender.get_id().replace("rtbPartyID", "lblZipExtEdit"));

                    if (rtbPartyID.get_value() != "") {
                        PageMethods.ValidateParty(sender.get_value().toString(), ValidatePartySuccess, ValidatePartyFailure);
                        return false;
                    }
                }

                function ValidatePartySuccess(result) {
                    if (result[1] == null) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = 0;
                        rtbPartyID.set_value("");
                        lblPartyNameEdit.innerHTML = "";
                        lblAddressEdit.innerHTML = "";
                        lblAddress2Edit.innerHTML = "";
                        lblCityEdit.innerHTML = "";
                        lblStateEdit.innerHTML = "";
                        lblZipEdit.innerHTML = "";
                        lblZipExtEdit.innerHTML = "";

                        alert("The Party you have entered does not exists.");
                        rtbPartyID.focus();
                    }
                    else if (result[1].toString().indexOf("Problem") != -1) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = 0;
                        rtbPartyID.set_value("");
                        lblPartyNameEdit.innerHTML = "";
                        lblAddressEdit.innerHTML = "";
                        lblAddress2Edit.innerHTML = "";
                        lblCityEdit.innerHTML = "";
                        lblStateEdit.innerHTML = "";
                        lblZipEdit.innerHTML = "";
                        lblZipExtEdit.innerHTML = "";

                        alert(result[1].toString().split("|")(1));
                        rtbPartyID.focus();
                    }
                    else {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = result[0].toString();
                        rtbPartyID.set_value(result[2].toString());
                        lblPartyNameEdit.innerHTML = result[1].toString();

                        if (result[3].toString() != "")
                            lblAddressEdit.innerHTML = result[3].toString();
                        else
                            lblAddressEdit.innerHTML = "";

                        if (result[4].toString() != "")
                            lblAddress2Edit.innerHTML = result[4].toString();
                        else
                            lblAddress2Edit.innerHTML = "";

                        if (result[5].toString() != "")
                            lblCityEdit.innerHTML = result[5].toString();
                        else
                            lblCityEdit.innerHTML = "";

                        if (result[6].toString() != "")
                            lblStateEdit.innerHTML = result[6].toString();
                        else
                            lblStateEdit.innerHTML = "";

                        if (result[7].toString() != "")
                            lblZipEdit.innerHTML = result[7].toString();
                        else
                            lblZipEdit.innerHTML = "";

                        if (result[8].toString() != "")
                            lblZipExtEdit.innerHTML = result[8].toString();
                        else
                            lblZipExtEdit.innerHTML = "";
                    }
                }

                function ValidatePartyFailure(result) {
                    document.getElementById("<%= hfPtyID.ClientID %>").value = 0;
                    rtbPartyID.set_value("");
                    lblPartyNameEdit.innerHTML = "";
                    lblAddressEdit.innerHTML = "";
                    lblAddress2Edit.innerHTML = "";
                    lblCityEdit.innerHTML = "";
                    lblStateEdit.innerHTML = "";
                    lblZipEdit.innerHTML = "";
                    lblZipExtEdit.innerHTML = "";
                    alert("Problem in validating party. Please contact administrator.");
                }

                function rdpCkrDate_OnValueChanged(sender, args) {
                    rdpCkrDate = $find(sender.get_id());
                    rdpGLDate = $find(sender.get_id().replace("rdpCkrDate", "rdpGLDate"));

                    if (rdpCkrDate.get_selectedDate() != null) {
                        if (rdpGLDate.get_selectedDate() == null) {
                            rdpGLDate.set_selectedDate(rdpCkrDate.get_selectedDate());
                        } else if (rdpGLDate.get_selectedDate() != rdpCkrDate.get_selectedDate()) {
                            alert("You have changed the Check Date.  You may wish to also change the GL Date.")
                        }
                    }
                }

                function rcbCkrType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() == "V" || sender.get_value() == "C") {
                        alert("You can enter only Bank or Manual type transactions here!");
                    }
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

                function cbVoidInsert_onclick(sender) {
                    alert("Field is protected against update");
                    return false;
                }

                function cbVoid_onclick(sender) {
                    if (sender.checked) {
                        amt_chk = document.getElementById(sender.id.replace("cbVoid", "lblEditAmtChk")).innerHTML;
                        amt_dep = document.getElementById(sender.id.replace("cbVoid", "lblEditAmtDep")).innerHTML;
                        memo = $find(sender.id.replace("cbVoid", "rtbMemo")).get_value();

                        if (amt_chk == "$ 0.00" && amt_dep == "$ 0.00") {
                            alert("Nothing to void");
                            return false;
                        }
                        else {
                            document.getElementById(sender.id.replace("cbVoid", "lblEditAmtChk")).innerHTML = "$.00";
                            document.getElementById(sender.id.replace("cbVoid", "lblEditAmtChkValue")).innerHTML = "0";
                            document.getElementById(sender.id.replace("cbVoid", "lblEditAmtDep")).innerHTML = "$.00";
                            document.getElementById(sender.id.replace("cbVoid", "lblEditAmtDepValue")).innerHTML = "0";


                            if (amt_chk != "" && amt_chk != "$.00")
                                $find(sender.id.replace("cbVoid", "rtbMemo")).set_value("VOID CHK(" + amt_chk + ") " + memo);
                            else if (amt_dep != "" && amt_dep != "$.00")
                                $find(sender.id.replace("cbVoid", "rtbMemo")).set_value("VOID DEP(" + amt_dep + ") " + memo);
                            ManageVoidFlag = "Y";
                            document.getElementById("<%= hfVoidFlag.ClientID %>").value = "Y";
                        }

                    } else {
                        document.getElementById(sender.id.replace("cbVoid", "lblEditAmtChk")).innerHTML = amt_chk;
                        document.getElementById(sender.id.replace("cbVoid", "lblEditAmtDep")).innerHTML = amt_dep;
                        $find(sender.id.replace("cbVoid", "rtbMemo")).set_value(memo);
                        ManageVoidFlag = "N";
                        document.getElementById("<%= hfVoidFlag.ClientID %>").value = "N";
                    }
                }

                function GridCreated(sender, args) {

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
                    var ChkRegGridHt = (browserWinHeight - otherCtrolHt) * 0.3;

                    if (document.getElementById("<%= hfFiltering.ClientID %>").value == "No")
                        var GLSGridHt = (browserWinHeight - otherCtrolHt) * 0.2;
                    else
                        var GLSGridHt = (browserWinHeight - otherCtrolHt) * 0.3;

                    var ChkRegscrollArea = sender.GridDataDiv;
                    var ChkRegdataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (ChkRegscrollArea != null) {
                        if (ChkRegGridHt > ChkRegdataHeight) {
                            ChkRegscrollArea.style.height = ChkRegdataHeight + 20 + "px";
                        }
                        else {
                            ChkRegscrollArea.style.height = ChkRegGridHt + "px";
                        }
                    }

                    if ($find("rgChkReg") != null) {
                        if ($find("<%= rgChkReg.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            $find("<%= rgChkReg.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgChkReg.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if ($find("<%= rgGLS.ClientID %>") != null) {
                        var GLSScrollArea = $find("<%= rgGLS.ClientID %>").GridDataDiv;
                        var GLSdataHeight = $find("<%= rgGLS.ClientID %>").get_masterTableView().get_element().clientHeight;

                        if (GLSScrollArea != null) {
                            if (GLSGridHt > GLSdataHeight) {
                                GLSScrollArea.style.height = GLSdataHeight + 20 + "px";
                                $find("<%= rgGLS.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            GLSScrollArea.style.height = GLSGridHt + "px";
                            $find("<%= rgGLS.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = GLSScrollArea.getElementsByTagName("table")[0].clientWidth + "px";
                            }
                        }
                    }
                }

                function lnkPrint_OnClientClick(sender) {
                    document.getElementById("<%=hfCheckID.ClientID %>").value = document.getElementById(sender.id.replace("lnkPrint", "hfCKRID")).value;
                    document.getElementById("<%=hfCheckType.ClientID %>").value = document.getElementById(sender.id.replace("lnkPrint", "hfCkrType")).value;
                    if (document.getElementById("<%=hfCheckType.ClientID %>").value == "D" || document.getElementById("<%=hfCheckType.ClientID %>").value == "M" || document.getElementById("<%=hfCheckType.ClientID %>").value == "V") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        document.getElementById("<%=btnTelerik.ClientId %>").click();
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        document.getElementById("<%= btnRdf.ClientID %>").click();
                                        break;
                                    }
                                }
                            }

                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                document.getElementById("<%= btnRdf.ClientID %>").click();
                        }
                        else {
                            document.getElementById("<%=btnTelerik.ClientId %>").click();
                                // To call new trdx report via webservice call
                            }

                        }
                    }
                    else {
                        alert("A report is not available for this item in the Check Register.");
                    }
                    return false;
                }

                function lnkCreateGLS_OnClientClick(sender) {
                    var alertFlag = "N";
                    grpUsgGridMode = "Insert";
                    if (Page_ClientValidate("vgChkReg") == false) {
                        Page_BlockSubmit = false;
                        return false;
                    }

                    if (document.getElementById("<%=hfInsertUpdate.ClientID %>").value == "Insert") {

                        if ($find(sender.id.replace("lnkCreateGLS", "rcbCkrType")).get_value() == "V" || $find(sender.id.replace("lnkCreateGLS", "rcbCkrType")).get_value() == "C") {
                            alertFlag = "Y";
                            alert("You can enter only Bank or Manual type transactions here!");
                            return false;
                        }
                        if ($find(sender.id.replace("lnkCreateGLS", "rtbDocNum")).get_value() == " " && $find(sender.id.replace("lnkCreateGLS", "rcbCkrType")).get_value() == "C") {
                            alertFlag = "Y";
                            alert("Please enter Document #") //No need. bcoz we are not allowing for type 'check'
                            return false;
                        }

                        if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() == "" && $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value() == "") {
                            alertFlag = "Y";
                            alert("One of the Amount fields must be entered");
                            return false;
                        }

                        if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() != "" && $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value() != "") {
                            alertFlag = "Y";
                            alert("Only one of the Amount fields can be entered");
                            return false;
                        }

                        if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() < 0) {
                            alertFlag = "Y";
                            alert("Check Amount must be positive");
                            return false;
                        }

                        if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value() < 0) {
                            alertFlag = "Y";
                            alert("Deposit Amount must be positive");
                            return false;
                        }

                        if (($find(sender.id.replace("lnkCreateGLS", "rcbCkrType")).get_value() == "M") && ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() > 0) && ($find(sender.id.replace("lnkCreateGLS", "rtbPartyID")).get_value() == "")) {
                            alertFlag = "Y";
                            alert("Please select Payee for the check");
                            return false;
                        }

                        if ($find(sender.id.replace("lnkCreateGLS", "rcbCkrType")).get_value() == "M") {
                            var docNum = $find(sender.id.replace("lnkCreateGLS", "rtbDocNum")).get_value();

                            if (docNum != "") {
                                PageMethods.ChkDupDocNum(docNum, document.getElementById("<%= hfBnkAccntID.ClientID %>").value, function ChkDupDocNumSuccess(result) {
                                    if (result.split("|")[0] == "SUCCESS") {
                                        if (result.split("|")[1] != "0") {
                                            alertFlag = "Y";
                                            alert("Check # : " + docNum + " already exists. Please retype.");
                                            return false;
                                        }
                                        else {

                                            if (alertFlag == "N") {

                                                cashAccntID = "";
                                                cashAccntNum = "";
                                                showAccntVal = "N";

                                                if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() > 0) {
                                                    amt_db = $find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value();
                                                    amt_cr = "0";
                                                } else {
                                                    amt_cr = $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value();
                                                    amt_db = "0";
                                                }
                                                $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                                                currEditRowGLS = $find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();

                                                cashAccntID = document.getElementById("<%= hfCashAccID.ClientID %>").value;
                                                cashAccntNum = document.getElementById("<%= hfCashAccNum.ClientID %>").value;

                                                if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() > 0) {
                                                    amt_cr = $find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value();
                                                    amt_db = "0";
                                                }
                                                else {
                                                    amt_db = $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value();
                                                    amt_cr = "0";
                                                }
                                                $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                                                $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);
                                                return false;
                                            }
                                        }
                                    }
                                    else {
                                        alert(result.split("|")[1]);
                                    }
                                }, function ChkDupDocNumFailure(result) {
                                    alertFlag = "Y";
                                    alert(result.get_message());
                                    return false;
                                });
                                return false;
                            }
                        }

                        if (alertFlag == "N") {

                            cashAccntID = "";
                            cashAccntNum = "";
                            showAccntVal = "N";

                            if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() > 0) {
                                amt_db = $find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value();
                                amt_cr = "0";
                            } else {
                                amt_cr = $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value();
                                amt_db = "0";
                            }
                            $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                            currEditRowGLS = $find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();

                            cashAccntID = document.getElementById("<%= hfCashAccID.ClientID %>").value;
                            cashAccntNum = document.getElementById("<%= hfCashAccNum.ClientID %>").value;

                            if ($find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value() > 0) {
                                amt_cr = $find(sender.id.replace("lnkCreateGLS", "rtbAmtChk")).get_value();
                                amt_db = "0";
                            }
                            else {
                                amt_db = $find(sender.id.replace("lnkCreateGLS", "rtbAmtDep")).get_value();
                                amt_cr = "0";
                            }
                            $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                            $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);
                            return false;
                        }
                    }


                    if (document.getElementById("<%=hfInsertUpdate.ClientID %>").value == "Update") {
                        linkCreateGLS = sender.id;
                        PageMethods.GLSCount($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_ID"), GLSCountSuccess, GLSCountFailure);
                        return false;
                    }
                }

                function GLSCountSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] != "0") {
                            alert("GL transactions already exist");
                        }

                        else {
                            if ($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "V") {
                                alert("This Check Register entry resulted from an Accounts Payable transction. GL changes are not allowed");
                            }
                            else if ($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "C") {
                                alert("This Check Register entry resulted from an Accounts Receivable transction. GL changes are not allowed");
                            } else {

                                cashAccntID = "";
                                cashAccntNum = "";
                                showAccntVal = "N";

                                if (parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtChk")).innerHTML.split("$")[1]) > 0) {
                                    amt_db = parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtChk")).innerHTML.split("$")[1]);
                                    amt_cr = "0";
                                } else {
                                    amt_cr = parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtDep")).innerHTML.split("$")[1]);
                                    amt_db = "0";
                                }
                                $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                                currEditRowGLS = $find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();

                                cashAccntID = document.getElementById("<%= hfCashAccID.ClientID %>").value;
                                cashAccntNum = document.getElementById("<%= hfCashAccNum.ClientID %>").value;

                                if (parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtChk")).innerHTML.split("$")[1]) > 0) {
                                    amt_cr = parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtChk")).innerHTML.split("$")[1]);
                                    amt_db = "0";
                                }
                                else {
                                    amt_db = parseFloat(document.getElementById(linkCreateGLS.replace("lnkCreateGLS", "lblEditAmtDep")).innerHTML.split("$")[1]);
                                    amt_cr = "0";
                                }
                                $find("rgGLS").get_batchEditingManager().addNewRecord($find("rgGLS").get_masterTableView());
                                $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);
                            }
                            return false;
                        }
                    } else {
                        alert(result.split("|")[1]);
                    }
                }

                function GLSCountFailure(result) {
                    alert(result.get_message());
                }

                function GLSInsert_Click(sender) {
                    var grid = $find('<%= rgGLS.ClientID%>');
                    grpUsgGridMode = "Insert";
                    grid.get_masterTableView().fireCommand("InitInsert", "");
                    return false;
                }

                function DeleteGLS_Click(sender) {
                    alert("GLS are not allowed to delete");
                    return false;
                }

                function rgGLS_OnRowClick(sender, args) {
                    if (args.get_itemIndexHierarchical() > -1)
                        grpUsgGridMode = "Edit";
                    else
                        grpUsgGridMode = "Insert";
                }

                function rgGLS_OnBatchEditOpening(sender, args) {
                    if (document.getElementById("<%= hfBnkAccntID.ClientID %>").value == 0) {
                        if (args.get_columnUniqueName() == "HIDDEN_ACC_ID") {
                            alert("Please select Bank account");
                        }
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfCashAccID.ClientID %>").value == "") {
                        if (args.get_columnUniqueName() == "HIDDEN_ACC_ID") {
                            alert("Cash Account not found. Posting will fail unless a GL Account is associated with this Bank Account.");
                        }
                        args.set_cancel(true);
                    }
                    else if (($find("<%= rgChkReg.ClientID %>").get_masterTableView().get_dataItems().length == 0) && ($find("rgChkReg").get_masterTableView().get_insertItem() == null)) {
                        if (args.get_columnUniqueName() == "HIDDEN_ACC_ID") {
                            alert("Insert of Gls must be in context of Chk Regs");
                        }
                        args.set_cancel(true);
                    }
                    else if (($find("<%= rgChkReg.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && ($find("rgChkReg").get_masterTableView().get_insertItem() == null)) {
                        if (args.get_columnUniqueName() == "HIDDEN_ACC_ID")
                            alert("Please select Check Register before adding GLS");
                        args.set_cancel(true);
                    }
                    else if (($find("<%= rgChkReg.ClientID %>").get_masterTableView().get_selectedItems().length != 0) && ($find("rgChkReg").get_masterTableView().get_insertItem() == null)) {

                        if ($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "V" || $find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "C") {
                            if (args.get_columnUniqueName() == "HIDDEN_ACC_ID") {
                                if ($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "V")
                                    alert("This Check Register entry resulted from an Accounts Payable transction. GL changes are not allowed");
                                else if ($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_TYPE").toString() == "C")
                                    alert("This Check Register entry resulted from an Accounts Receivable transction. GL changes are not allowed");
                            }
                            args.set_cancel(true);
                        }
                    }


                    if (grpUsgGridMode == "Edit") {
                        args.set_cancel(true);
                    }
                }

                function rgGLS_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "ACC_ID") {
                        rtbAccNum = $telerik.findElement(args.get_cell(), "rtbAccNum");


                        if ($find(rtbAccNum.id).get_value() == "") {
                            if (cashAccntNum == "" && showAccntVal == "N") {
                                showAccntVal = "Y";
                                rfvAccount = $telerik.findElement(args.get_cell(), "cvAccount");
                                ValidatorEnable(rfvAccount, false);
                            } else if (cashAccntNum != "") {
                                ValidatorEnable(rfvAccount, true);
                            }

                            $find(rtbAccNum.id).set_value(cashAccntNum);
                            cashAccntNum = "";
                        }
                        if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                            for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                                var row = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                                if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                    $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(row, "DeleteGLS").style.visibility = "hidden";
                                else
                                    break;
                            }
                        }
                    }

                    if (args.get_columnUniqueName() == "AMOUNT_DB") {
                        rntAmountDB = $telerik.findElement(args.get_cell(), "rntAmountDB");

                        if ($find(rntAmountDB.id).get_value() == "") {
                            $find(rntAmountDB.id).set_value(amt_db);
                            amt_db = "0";
                        }
                    }

                    if (args.get_columnUniqueName() == "AMOUNT_CR") {
                        rntAmountCR = $telerik.findElement(args.get_cell(), "rntAmountCR");

                        if ($find(rntAmountCR.id).get_value() == "") {
                            $find(rntAmountCR.id).set_value(amt_cr);
                            amt_cr = "0";
                        }
                    }


                    if (args.get_columnUniqueName() == "HIDDEN_ACC_ID") {
                        rtbAccID = $telerik.findElement(args.get_cell(), "rtbAccID");

                        if ($find(rtbAccID.id).get_value() == "") {
                            $find(rtbAccID.id).set_value(cashAccntID);
                            cashAccntID = "";
                        }

                        GridCreated($find("<%= rgChkReg.ClientID %>"), '');
                    }
                }

                function rgGLS_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "ACC_ID") {

                        if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                            for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                                var row = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                                if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                    $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(row, "DeleteGLS").style.visibility = "";
                                else
                                    break;
                            }
                        }
                    }
                }

                function imgDefAcc_OnClientClick(sender) {
                    currEditRowGLS = $find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    rtbAccNumSearch = $find(sender.id.replace("imgDefAcc", "rtbAccNum"));
                    var HiddenAccID = sender.id.replace("ACC_ID", "HIDDEN_ACC_ID");
                    rtbAccIDSearch = $find(HiddenAccID.replace("imgDefAcc", "rtbAccID"));
                    rtbAccName = $find(sender.id.replace("ACC_ID_imgDefAcc", "ACCOUNT.NAME_rtbAccName"));
                    ucAccSearch("", "");
                    return false;
                }

                function ucAccSearchReturn(acc_id, acc_num, acc_name) {
                    if ($find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null)
                        $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);

                    rtbAccNumSearch.set_value(acc_num)
                    rtbAccIDSearch.set_value(acc_id);
                    rtbAccName.set_value(acc_name)
                }

                function rtbAccNum_OnClientBlur(sender) {
                    rtbAccNumSearch = sender;
                    var HiddenAccID = sender.get_id().replace("ACC_ID", "HIDDEN_ACC_ID");
                    rtbAccIDSearch = $find(HiddenAccID.replace("rtbAccNum", "rtbAccID"));
                    rtbAccName = $find(sender.get_id().replace("ACC_ID_rtbAccNum", "ACCOUNT.NAME_rtbAccName"));

                    if (rtbAccNumSearch.get_value() != "") {
                        allowSaveFlag = "N";
                        currEditRowGLS = $find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        wsAccounting.validateAccountNumber(rtbAccNumSearch.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                    }
                }

                function validateAccNumSuccess(result) {
                    if (result[1] == null) {
                        rtbAccNumSearch.set_value("");
                        rtbAccIDSearch.set_value("");
                        rtbAccName.set_value("");
                        if ($find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null)
                            $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);

                        alert("The Account Number you have entered does not exists.");
                        rtbAccNumSearch.focus();
                    }
                    else if (result[1].toString().indexOf("Problem") != -1) {
                        rtbAccNumSearch.set_value("");
                        rtbAccIDSearch.set_value("");
                        rtbAccName.set_value("");
                        if ($find("<%= rgGLS.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null)
                            $find("<%= rgGLS.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRowGLS);

                        alert(result[1]);
                        rtbAccNumSearch.focus();
                    }
                    else {
                        rtbAccIDSearch.set_value(result[1]);
                        document.getElementById("<%=hfAccID.ClientID %>").value = result[1];
                        rtbAccNumSearch.set_value(rtbAccNumSearch.get_value().toString());
                        rtbAccName.set_value(result[0])
                        allowSaveFlag = "Y";
                    }
                }

                function validataAccNumFailure() {
                    rtbAccIDSearch.set_value("");
                    rtbAccNumSearch.set_value("");
                    alert("Problem in validating account number.Please contact administrator.");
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

                function rbSave_OnClientClicking(sender, args) {

                    if (document.getElementById("<%= hfInsertUpdate.ClientID %>").value == "Update") {
                        if (ManageVoidFlag == "Y") {
                            args.set_cancel(true);
                            PageMethods.ManageVoid($find("rgChkReg").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CKR_ID"), document.getElementById("<%= hfCashAccID.ClientID %>").value, document.getElementById($find("rgChkReg").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblEditAmtDep")).innerHTML, document.getElementById($find("rgChkReg").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblEditAmtChk")).innerHTML, ManagevoidSuccess, ManagevoidFailure);
                            return false;
                        }
                    }
                }

                function ManagevoidSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        ManageVoidFlag = "N";
                        $find("<%=rbSave.ClientID %>").click();
                    }
                }

                function ManagevoidFailure(result) {
                    alert(result.get_message());
                }

                function cvAccount_ClientValidationFunction(sender, args) {
                    var rtbAccNum = $find(sender.id.replace("cvAccount", "rtbAccNum"));

                    if (rtbAccNum.get_value() == "") {
                        sender.innerHTML = "Please enter/select account";
                        custValidFlag = "Y";
                        args.IsValid = false;
                        return false;
                    } else
                        custValidFlag = "N";
                }

                function rbSave_OnClientClicked(sender, args) {
                    if ((Page_ClientValidate("vgGL") == false) || (Page_ClientValidate("vgChkReg") == false) || (allowSaveFlag == "N")) {
                        Page_BlockSubmit = false;
                        return false;
                    }


                    if (custValidFlag == "Y")
                        valAlertFlag = "Y";
                    else
                        valAlertFlag = "N";

                    if (document.getElementById("<%= hfBnkAccntID.ClientID %>").value == 0) {
                        valAlertFlag = "Y";
                        alert("Please select Bank Account");
                        Page_BlockSubmit = false;
                        return false;
                    }


                    var ckr_amt_dep = 0, ckr_amt_chk = 0;

                    if ($find("rgChkReg").get_masterTableView().get_insertItem() != null) {
                        if ($find($find("rgChkReg").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbAmtDep")).get_value() == "")
                            ckr_amt_dep = 0;
                        else
                            ckr_amt_dep = parseFloat($find($find("rgChkReg").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbAmtDep")).get_value());

                        if ($find($find("rgChkReg").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbAmtChk")).get_value() == "")
                            ckr_amt_chk = 0;
                        else
                            ckr_amt_chk = parseFloat($find($find("rgChkReg").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbAmtChk")).get_value());
                    }

                    else if ($find("rgChkReg").get_masterTableView().get_selectedItems().length != "0") {
                        var row = $find("rgChkReg").get_masterTableView().get_selectedItems()[0];
                        if ($find("rgChkReg").get_masterTableView().get_editItems().length == 0) {
                            if (row != undefined) {
                                if (document.getElementById(row.findElement("lblAmtDep").id).innerHTML == "")
                                    ckr_amt_dep = 0;
                                else
                                    ckr_amt_dep = parseFloat(document.getElementById(row.findElement("lblAmtDep").id).innerHTML.split("$")[1].toString().replace(",", ""));

                                if (document.getElementById(row.findElement("lblAmtChk").id).innerHTML == "")
                                    ckr_amt_chk = 0;
                                else
                                    ckr_amt_chk = parseFloat(document.getElementById(row.findElement("lblAmtChk").id).innerHTML.split("$")[1].toString().replace(",", ""));
                            }
                        }

                        else {
                            if (row != undefined) {
                                if (document.getElementById(row.findElement("lblEditAmtDep").id).innerHTML == "")
                                    ckr_amt_dep = 0;
                                else
                                    ckr_amt_dep = parseFloat(document.getElementById(row.findElement("lblEditAmtDep").id).innerHTML.split("$")[1].toString().replace(",", ""));

                                if (document.getElementById(row.findElement("lblEditAmtChk").id).innerHTML == "")
                                    ckr_amt_chk = 0;
                                else
                                    ckr_amt_chk = parseFloat(document.getElementById(row.findElement("lblEditAmtChk").id).innerHTML.split("$")[1].toString().replace(",", ""));
                            }
                        }
                    }

                    var gls_amt_db = 0, gls_amt_cr = 0, gls_amt_db_cash_acc_id = 0, gls_amt_cr_cash_id = 0;
                    var valAlertFlag = "N";

                    for (var i = 0; i < $find("rgGLS").get_masterTableView().get_dataItems().length; i++) {
                        var row = $find("rgGLS").get_masterTableView().get_dataItems()[i];

                        var amount_dbCell = row.get_cell("AMOUNT_DB");
                        var amount_db = $find("rgGLS").get_batchEditingManager().getCellValue(amount_dbCell);
                        if (amount_db.split("$").length == 2) {
                            amount_db = amount_db.split("$")[1];
                        }

                        var amount_crCell = row.get_cell("AMOUNT_CR");
                        var amount_cr = $find("rgGLS").get_batchEditingManager().getCellValue(amount_crCell);
                        if (amount_cr.split("$").length == 2) {
                            amount_cr = amount_cr.split("$")[1];
                        }

                        var HIDDEN_ACC_IDCell = row.get_cell("HIDDEN_ACC_ID");
                        var HIDDEN_ACC_ID = $find("rgGLS").get_batchEditingManager().getCellValue(HIDDEN_ACC_IDCell);

                        gls_amt_db = RoundNum(parseFloat(gls_amt_db) + parseFloat(amount_db.toString().replace(",", "")), 2);
                        gls_amt_cr = RoundNum(parseFloat(gls_amt_cr) + parseFloat(amount_cr.toString().replace(",", "")), 2);

                        if (HIDDEN_ACC_ID == document.getElementById("<%= hfCashAccID.ClientID %>").value) {
                            gls_amt_db_cash_acc_id = RoundNum(parseFloat(gls_amt_db_cash_acc_id) + parseFloat(amount_db.toString().replace(",", "")), 2);
                            gls_amt_cr_cash_id = RoundNum(parseFloat(gls_amt_cr_cash_id) + parseFloat(amount_cr.toString().replace(",", "")), 2);
                        }
                    }


                    if (valAlertFlag == "N") {
                        if (gls_amt_db != gls_amt_cr) {
                            valAlertFlag = "Y";
                            alert("Debits do not match Credits");
                        }
                    }

                    if (document.getElementById("<%=hfInsertUpdate.ClientID %>").value == "Update" && (document.getElementById("<%= hfVoidFlag.ClientID %>").value == "Y") && (valAlertFlag == "N")) {
                        $find("rgGLS").get_batchEditingManager().saveChanges($find("rgGLS").get_masterTableView());
                    }
                    else if (document.getElementById("<%=hfInsertUpdate.ClientID %>").value == "Update" && (document.getElementById("<%= hfVoidFlag.ClientID %>").value == "Y") && (valAlertFlag == "Y")) {
                        valAlertFlag = "N";
                    }
                    else if ((document.getElementById("<%=hfInsertUpdate.ClientID %>").value != "Update" || document.getElementById("<%=hfInsertUpdate.ClientID %>").value == "Update") && (document.getElementById("<%= hfVoidFlag.ClientID %>").value != "Y")) {

                        if (valAlertFlag == "N") {
                            if (($find("rgGLS").get_masterTableView().get_dataItems().length == 0) && ((ckr_amt_dep != 0) || (ckr_amt_chk != 0))) {
                                valAlertFlag = "Y";
                                alert("No GLS found ");
                            }
                        }

                        if (valAlertFlag == "N") {
                            var l_net = RoundNum(parseFloat(gls_amt_db_cash_acc_id) - parseFloat(gls_amt_cr_cash_id), 2);
                            var l_ckr_net = RoundNum(parseFloat(ckr_amt_dep) - parseFloat(ckr_amt_chk), 2);

                            if (l_net != l_ckr_net) {
                                valAlertFlag = "Y";
                                alert("Net GL Cash transactions not balanced");
                            }
                        }

                        if (valAlertFlag == "N") {
                            $find("rgGLS").get_batchEditingManager().saveChanges($find("rgGLS").get_masterTableView());
                        }
                        else
                            valAlertFlag = "N";
                    }
                }

                function RebindGridButton_OnClientClick(sender) {
                    document.getElementById("<%= hfRefreshButton.ClientID %>").value = "Yes";
                }

                function RebindGridButtonChkReg_OnClientClick(sender) {
                    document.getElementById("<%= hfRefreshButtonChkReg.ClientID %>").value = "Yes";
                }

//            function isNumericKey(e) {
//                var charInp = window.event.keyCode;
//                if (charInp > 31 && (charInp < 48 || charInp > 57 )) {
//                    return false;
//                }
//                document.getElementById("<%= ucBankAccounts.ClientID %>" + "_hfShowWindow").value = "N";
                //                return true;
                //            }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function rcbFCkrType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function RestrictEnterKeyAspCntrl(sender, args) {
                    if ((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8) || (args.keyCode == 46)) {
                        return false;
                    }
                }

                function RoundNum(num, length) {
                    var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                    return number;
                }

                function FiltRestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "riTextBox riFocused")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.control.get_element().blur();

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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblChkReg" runat="server" width="100%" style="table-layout: fixed;" cellpadding="0"
            cellspacing="0">
            <tr>
                <td>
                    <UC:ucBankAccounts ID="ucBankAccounts" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblRegister" Font-Name="segoe ui" fore-color="black" Font-Size="12px"
                        Font-Weight="500" Font-Bold="True" Text="Register" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgChkReg" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" DataSourceID="edsChkRegister"
                        AutoGenerateColumns="False" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowFilteringByColumn="true">
                        <ValidationSettings ValidationGroup="vgChkReg" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" ScrollHeight="300px" />
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgChkReg_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" NoMasterRecordsText="No Register to display"
                            DataKeyNames="CKR_ID,PTY_ID,GL_DATE" ClientDataKeyNames="CKR_ID,CKR_TYPE" DataSourceID="edsChkRegister"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Register" ShowRefreshButton="true" />
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ChkRegEditCommandColumn"
                                    ItemStyle-Wrap="false" InsertText="Save" UpdateText="Save">
                                    <HeaderStyle VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="Print" UniqueName="Print" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkPrint" runat="server" ForeColor="#0000ff" OnClientClick="return lnkPrint_OnClientClick(this)"
                                            Text="Print"></asp:LinkButton>
                                        <asp:HiddenField ID="hfCKRID" runat="server" Value='<%# Eval("CKR_ID") %>' />
                                        <asp:HiddenField ID="hfCkrType" runat="server" Value='<%# Eval("CKR_TYPE") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Create GLS" Visible="false" UniqueName="CreateGLS"
                                    AllowFiltering="false">
                                    <EditItemTemplate>
                                        <asp:LinkButton ID="lnkCreateGLS" runat="server" ForeColor="#0000ff" Text="Create GLS"
                                            TabIndex="21" OnClientClick="return lnkCreateGLS_OnClientClick(this)" ValidationGroup="vgChkReg"></asp:LinkButton>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CKR_DATE" DataType="System.DateTime" FilterControlAltText="Filter CKR_DATE column"
                                    HeaderText="Date" SortExpression="CKR_DATE" UniqueName="CKR_DATE" FilterControlWidth="90px"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpCkrDate" runat="server" DbSelectedDate='<%# Bind("CKR_DATE","{0:MM/dd/yy}")%>'
                                            Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                            DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="">
                                            <DateInput ID="DateInput1" runat="server" ClientEvents-OnValueChanged="rdpCkrDate_OnValueChanged"
                                                TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblMandCkrDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCkrDate" runat="server" ControlToValidate="rdpCkrDate"
                                            ErrorMessage="Please enter Check <br/> Date" ForeColor="Red" ValidationGroup="vgChkReg"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCkrDate" runat="server" Text='<%# Eval("CKR_DATE","{0:MM/dd/yy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpFilCkrDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                            AutoPostBack="true" DatePopupButton-Visible="false">
                                            <DateInput ID="diCkrDate" runat="server" AutoPostBack="false">
                                                <ClientEvents OnKeyPress="FiltRestrictEnterKey" OnBlur="rdpFilCkrDate_OnBlur" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <script type="text/javascript">
                                            function rdpFilCkrDate_OnBlur(sender, args) {
                                                if (sender.get_value() != "") {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                    tableView.filter("CKR_DATE", date, "EqualTo");
                                                }
                                                else {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate();
                                                    document.getElementById("hfCkrDate").value = ""
                                                    tableView.filter("CKR_DATE", date, "NoFilter");
                                                }
                                            }
                                        </script>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CKR_TYPE" FilterControlAltText="Filter CKR_TYPE column"
                                    HeaderText="Type" SortExpression="CKR_TYPE" UniqueName="CKR_TYPE" FilterControlWidth="120px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFCkrType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CKR_TYPE").CurrentFilterValue %>'
                                            OnClientKeyPressing="rcbFCkrType_OnClientKeyPressing" OnClientSelectedIndexChanged="ResultIndexChanged"
                                            ErrorMessage="" Width="120px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Text="Miscellaneous" Value="M" />
                                                <telerik:RadComboBoxItem runat="server" Text="Check" Value="C" />
                                                <telerik:RadComboBoxItem runat="server" Text="Deposit" Value="D" />
                                                <telerik:RadComboBoxItem runat="server" Text="Vendor Payment" Value="V" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbResult" runat="server">
                                            <script type="text/javascript">
                                                function ResultIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("CKR_TYPE", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("CKR_TYPE", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbCkrType" runat="server" OnClientSelectedIndexChanged="rcbCkrType_OnClientSelectedIndexChanged"
                                            OnClientBlur="rcbCkrType_OnClientSelectedIndexChanged" Width="100px" DropDownWidth="130px"
                                            OnClientKeyPressing="rcbFCkrType_OnClientKeyPressing" AutoPostBack="false" MarkFirstMatch="true"
                                            TabIndex="12" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="Miscellaneous" Value="M" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Check" Value="C" />
                                                <telerik:RadComboBoxItem runat="server" Text="Deposit" Value="D" />
                                                <telerik:RadComboBoxItem runat="server" Text="Vendor Payment" Value="V" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandCkrType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCkrType" runat="server" ControlToValidate="rcbCkrType"
                                            ErrorMessage="Please select Type" ForeColor="Red" ValidationGroup="vgChkReg"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditCkrType" runat="server" Text='<%# IIF(Eval("CKR_TYPE")="M","Miscellaneous",IIF(EVAL("CKR_TYPE")="C","Check",IIF(EVAL("CKR_TYPE")="D","Deposit","Vendor Payment"))) %>'
                                            SkinID="NoBold"></asp:Label>
                                        <asp:Label ID="lblEditCkrTypeValue" runat="server" Text='<%# Eval("CKR_TYPE") %>'
                                            Style="display: none;" SkinID="custom"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCkrType" runat="server" Text='<%# IIF(Eval("CKR_TYPE")="M","Miscellaneous",IIF(EVAL("CKR_TYPE")="C","Check",IIF(EVAL("CKR_TYPE")="D","Deposit","Vendor Payment"))) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="170px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DOC_NUM" DataType="System.Int32" FilterControlAltText="Filter DOC_NUM column"
                                    HeaderText="Document #" SortExpression="DOC_NUM" UniqueName="DOC_NUM" FilterControlWidth="50px"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbDocNum" runat="server" Width="60px" Text='<%# Bind("DOC_NUM") %>'
                                            MaxLength="6" TabIndex="13">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDocNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDocNum" runat="server" ControlToValidate="rtbDocNum"
                                            ErrorMessage="Please enter Document #" ForeColor="Red" ValidationGroup="vgChkReg"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditDocNum" runat="server" Text='<%# Bind("DOC_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDocNum" runat="server" Text='<%# Eval("DOC_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_CHK" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT_CHK column"
                                    HeaderText="Payment/Debit Amount" SortExpression="AMOUNT_CHK" UniqueName="AMOUNT_CHK"
                                    FilterControlWidth="110px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbAmtChk" runat="server" Text='<%# Bind("AMOUNT_CHK","{0:C}") %>'
                                            Type="Currency" TabIndex="14" Style="text-align: right;" Width="120px">
                                            <NumberFormat PositivePattern="$n" NegativePattern="$-n" DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditAmtChk" runat="server" Text='<%# Eval("AMOUNT_CHK","{0:C}") %>'
                                            SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                        <asp:Label ID="lblEditAmtChkValue" runat="server" Text='<%# Bind("AMOUNT_CHK") %>'
                                            SkinID="custom" Style="display: none;"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmtChk" runat="server" Text='<%# Eval("AMOUNT_CHK","{0:C}") %>'
                                            SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_DEP" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT_DEP column"
                                    HeaderText="Deposit/Credit Amount" SortExpression="AMOUNT_DEP" UniqueName="AMOUNT_DEP"
                                    FilterControlWidth="110px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbAmtDep" runat="server" Text='<%# Bind("AMOUNT_DEP","{0:C}") %>'
                                            Type="Currency" TabIndex="15" Style="text-align: right;" Width="120px">
                                        </telerik:RadNumericTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditAmtDep" runat="server" Text='<%# Eval("AMOUNT_DEP","{0:C}") %>'
                                            SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                        <asp:Label ID="lblEditAmtDepValue" runat="server" Text='<%# Bind("AMOUNT_DEP") %>'
                                            SkinID="custom" Style="display: none;"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmtDep" runat="server" Text='<%# Eval("AMOUNT_DEP","{0:C}") %>'
                                            SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="200px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' Width="200px"
                                            MaxLength="40" TabIndex="16" TextMode="MultiLine">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PARTy.PARTY_NUM" FilterControlAltText="Filter PARTy.PARTY_NUM column"
                                    FilterControlWidth="130px" HeaderText="Party ID" SortExpression="PARTy.PARTY_NUM"
                                    UniqueName="PartyID" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImageTrans.png"
                                            ToolTip="Show List of Parties" TabIndex="17" OnClientClick="return imgFind_OnClientClick(this);" />
                                        <telerik:RadTextBox ID="rtbPartyID" runat="server" Width="100px" TabIndex="18" Style="text-transform: uppercase"
                                            MaxLength="10" ClientEvents-OnBlur="rtbPartyID_OnBlur">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditPartyId" runat="server" Text='<%# Eval("PARTy.PARTY_NUM") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPartyID" runat="server" Text='<%# Eval("PARTy.PARTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" />
                                    <ItemStyle VerticalAlign="Top" Width="180px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    FilterControlWidth="320px" HeaderText="Name" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    SortExpression="NAME" UniqueName="NAME">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblPartyNameEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPartyNameEdit" runat="server" Text='<%# Eval("PARTy.NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPartyName" runat="server" Text='<%# Eval("PARTy.NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS" FilterControlAltText="Filter ADDRESS column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address"
                                    SortExpression="ADDRESS" UniqueName="ADDRESS" FilterControlWidth="320px">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblAddressEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAddressEdit" runat="server" Text='<%# Eval("PARTy.ADDRESS") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress" runat="server" Text='<%# Eval("PARTy.ADDRESS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Line 2"
                                    SortExpression="ADDRESS_2" UniqueName="ADDRESS_2" FilterControlWidth="320px">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblAddress2Edit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAddress2Edit" runat="server" Text='<%# Eval("PARTy.ADDRESS_2") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("PARTy.ADDRESS_2") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="180px"
                                    HeaderText="City" SortExpression="CITY" UniqueName="CITY">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblCityEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCityEdit" runat="server" Text='<%# Eval("PARTy.CITY") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCity" runat="server" Text='<%# Eval("PARTy.CITY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                    FilterControlWidth="25px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    HeaderText="State" SortExpression="STATE" UniqueName="STATE">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblStateEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblStateEdit" runat="server" Text='<%# Eval("PARTy.STATE") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblState" runat="server" Text='<%# Eval("PARTy.STATE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth=" 50px"
                                    HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblZipEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblZipEdit" runat="server" Text='<%# Eval("PARTy.ZIP") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblZip" runat="server" Text='<%# Eval("PARTy.ZIP") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP_EXT" FilterControlAltText="Filter ZIP_EXT column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="40px"
                                    HeaderText="Zip Ext" SortExpression="ZIP_EXT" UniqueName="ZIP_EXT">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblZipExtEdit" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblZipExtEdit" runat="server" Text='<%# Eval("PARTy.ZIP_EXT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblZipExt" runat="server" Text='<%# Eval("PARTy.ZIP_EXT") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Void?" FilterControlWidth="25px" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true" UniqueName="VoidChk">
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbVoid" runat="server" TabIndex="19" onclick="return cbVoidInsert_onclick(this)"
                                            onkeydown="return RestrictEnterKeyAspCntrl(this,event);" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbVoid" runat="server" TabIndex="19" onclick="return cbVoid_onclick(this)"
                                            onkeydown="return RestrictEnterKeyAspCntrl(this,event);" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ItcbVoid" runat="server" Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GL_DATE" DataType="System.DateTime" FilterControlAltText="Filter GL_DATE column"
                                    HeaderText="GL Date" SortExpression="GL_DATE" UniqueName="GL_DATE" FilterControlWidth="90px"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpGLDate" runat="server" DbSelectedDate='<%# Bind("GL_DATE","{0:MM/dd/yy}")%>'
                                            Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                            DateInput-DateFormat="MM/dd/yy" ClientEvents-OnPopupOpening="rdpGLDate_OnPopupOpening">
                                            <DateInput ID="DateInput1" runat="server" ClientEvents-OnValueChanged="rdpGLDate_OnValueChanged"
                                                ClientEvents-OnKeyPress="rdpGLDate_OnKeyPress" TabIndex="20">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblMandGLDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLDate" runat="server" ControlToValidate="rdpGLDate"
                                            ErrorMessage="Please enter GL <br/> Date" ForeColor="Red" ValidationGroup="vgChkReg"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLDate" runat="server" Text='<%# Eval("GL_DATE","{0:MM/dd/yy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpFilGLDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                            AutoPostBack="true" DatePopupButton-Visible="false">
                                            <DateInput ID="diCkrDate" runat="server" AutoPostBack="false">
                                                <ClientEvents OnKeyPress="FiltRestrictEnterKey" OnBlur="rdpFilGLDate_OnBlur" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <script type="text/javascript">
                                            function rdpFilGLDate_OnBlur(sender, args) {
                                                if (sender.get_value() != "") {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                    tableView.filter("GL_DATE", date, "EqualTo");
                                                }
                                                else {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate();
                                                    document.getElementById("hfglDate").value = ""
                                                    tableView.filter("GL_DATE", date, "NoFilter");
                                                }
                                            }
                                        </script>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="125px" />
                                    <ItemStyle VerticalAlign="Top" Width="125px" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsChkRegister" runat="server" DefaultContainerName="GeneralLedger"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CHK_REGS" Include="PARTy" OrderBy="it.CKR_DATE DESC, it.DOC_NUM">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="hfPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                            <asp:ControlParameter ControlID="hfBnkAccntID" Name="BNK_ACC_ID" DbType="Int32" PropertyName="Value" />
                            <asp:Parameter Name="CKR_TYPE" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:ControlParameter ControlID="hfPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                            <asp:ControlParameter ControlID="hfBnkAccntID" Name="BNK_ACC_ID" DbType="Int32" PropertyName="Value" />
                            <asp:Parameter Name="CKR_TYPE" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblGLS" Font-Name="segoe ui" fore-color="black" Font-Size="12px" Font-Weight="500"
                        Font-Bold="True" Text="GLS" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGLS" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsGLS"
                        GridLines="None" AllowFilteringByColumn="false" Width="100%">
                        <ValidationSettings ValidationGroup="vgGL" EnableValidation="true" />
                        <ExportSettings OpenInNewWindow="true" Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in"
                            Pdf-PageLeftMargin="0.5in" Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
                            <Pdf PageWidth="1000" PaperSize="A4" PageHeight="900" />
                            <Excel Format="Xlsx" />
                        </ExportSettings>
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <ClientEvents OnGridCreated="GridCreated" OnBatchEditOpened="rgGLS_OnBatchEditOpened"
                                OnBatchEditClosed="rgGLS_OnBatchEditClosed" OnBatchEditOpening="rgGLS_OnBatchEditOpening"
                                OnRowClick="rgGLS_OnRowClick" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="GL_ID" DataSourceID="edsGLS"
                            CommandItemDisplay="Top" NoMasterRecordsText="No GLS Accounts to display." EditMode="Batch">
                            <BatchEditingSettings EditType="Row" />
                            <CommandItemSettings AddNewRecordText="Add GLS" ShowExportToExcelButton="true" ShowExportToPdfButton="true" />
                            <Columns>
                                <telerik:GridTemplateColumn SortExpression="ACCOUNT.ACC_NUM" DataField="ACC_ID" FilterControlAltText="Filter ACC_ID column"
                                    HeaderText="Account" UniqueName="ACC_ID" FilterControlWidth="105px" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" DataType="System.String">
                                    <EditItemTemplate>
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td valign="top" style="border: 0px; white-space: nowrap;">
                                                    <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                        TabIndex="22" ToolTip="Search Account" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                    <telerik:RadTextBox ID="rtbAccNum" runat="server" Width="100px" MaxLength="15" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="23" Style="text-transform: uppercase;">
                                                        <ClientEvents OnBlur="rtbAccNum_OnClientBlur" />
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblAccountMand" runat="server" ForeColor="Red" SkinID="custom" Text="*"
                                                        Style="vertical-align: top;"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" style="border: 0px;">
                                                    <asp:CustomValidator ID="cvAccount" runat="server" ControlToValidate="rtbAccNum"
                                                        ErrorMessage="Please enter/select account" ClientValidationFunction="cvAccount_ClientValidationFunction"
                                                        Display="Dynamic" ValidationGroup="vgGL" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDefaultAcc" runat="server" Text='<%# Eval("ACCOUNT.ACC_NUM") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" Width="150px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACCOUNT.NAME" FilterControlAltText="Filter ACCOUNT.NAME column"
                                    HeaderText="Account Name" SortExpression="ACCOUNT.NAME" UniqueName="ACCOUNT.NAME" FilterControlWidth="180px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAccName" runat="server" TabIndex="24" Width="95%" ReadOnly="true" Text='<%# Bind("ACCOUNT.NAME") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccName" runat="server" Text='<%# Eval("ACCOUNT.NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" />
                                    <ItemStyle VerticalAlign="Top" Width="220px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALT_ACCNT" FilterControlAltText="Filter ALT_ACCNT column"
                                    HeaderText="Alt Accnt" SortExpression="ALT_ACCNT" UniqueName="ALT_ACCNT" FilterControlWidth="130px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="ALT_ACCNTTextBox" runat="server" TabIndex="24" Text='<%# Bind("ALT_ACCNT") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="ALT_ACCNTLabel" runat="server" Text='<%# Eval("ALT_ACCNT") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                    <ItemStyle VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_DB" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT_DB column"
                                    HeaderText="Amount Db" SortExpression="AMOUNT_DB" UniqueName="AMOUNT_DB" FilterControlWidth="130px"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntAmountDB" TabIndex="25" Text='<%# Bind("AMOUNT_DB","{0:C}") %>'
                                            Width="80px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="12"
                                            Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblAmtDBMand" runat="server" ForeColor="Red" Text="*" SkinID="custom"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAmtDB" runat="server" ControlToValidate="rntAmountDB"
                                            ErrorMessage="Please enter Amount Db" ForeColor="Red" ValidationGroup="vgGL"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="AMOUNT_DBLabel" runat="server" Text='<%# Eval("AMOUNT_DB","{0:C}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="170px" />
                                    <ItemStyle HorizontalAlign="Right" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_CR" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT_CR column"
                                    HeaderText="Amount Cr" SortExpression="AMOUNT_CR" UniqueName="AMOUNT_CR" FilterControlWidth="130px"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntAmountCR" TabIndex="26" Text='<%# Bind("AMOUNT_CR","{0:C}") %>'
                                            Width="80px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="12"
                                            Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblAmtCRMand" runat="server" ForeColor="Red" Text="*" SkinID="custom"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAmtCR" runat="server" ControlToValidate="rntAmountCR"
                                            ErrorMessage="Please enter Amount Cr" ForeColor="Red" ValidationGroup="vgGL"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="AMOUNT_CRLabel" runat="server" Text='<%# Eval("AMOUNT_CR","{0:C}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="170px" />
                                    <ItemStyle HorizontalAlign="Right" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="250px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="MEMOTextBox" TabIndex="27" runat="server" Text='<%# Bind("MEMO") %>'
                                            MaxLength="40" Width="100%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="MEMOLabel" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACC_ID" FilterControlAltText="Filter ACC_ID column"
                                    UniqueName="HIDDEN_ACC_ID" DataType="System.Int32">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAccID" runat="server" MaxLength="80" Text='<%# Bind("ACC_ID") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="230px">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccID" runat="server" Text='<%# Eval("ACC_ID") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteGLS">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsGLS" runat="server" DefaultContainerName="GeneralLedger"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="GLS" Include="ACCOUNT" OrderBy="it.GL_ID DESC">
                        <InsertParameters>
                            <asp:Parameter Name="CKR_ID" DbType="Int32" />
                            <asp:Parameter Name="GL_TYPE" DbType="String" DefaultValue="M" />
                            <asp:Parameter Name="GL_DATE" DbType="DateTime" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ucPartySearch ID="ucPartySearch" runat="server" />
                    <UC:ucAccounts ID="ucAccounts" runat="server" />
                    <asp:HiddenField ID="hfBnkAccntID" runat="server" />
                    <asp:HiddenField ID="hfCashAccID" runat="server" />
                    <asp:HiddenField ID="hfCashAccNum" runat="server" Value="0" />
                    <asp:HiddenField ID="hfPtyID" runat="server" Value="0" />
                    <asp:HiddenField ID="hfAccID" runat="server" Value="0" />
                    <asp:HiddenField ID="hfInsertUpdate" runat="server" Value="Insert" />
                    <asp:HiddenField ID="hfCheckID" runat="server" />
                    <asp:HiddenField ID="hfCheckType" runat="server" />
                    <asp:HiddenField ID="hfVoidFlag" runat="server" />
                    <asp:HiddenField ID="hfFiltering" runat="server" Value="Yes" />
                    <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
                    <asp:HiddenField ID="hfRefreshButtonChkReg" runat="server" Value="No" />
                    <asp:HiddenField ID="hfCkrId" runat="server" Value="" />
                    <asp:HiddenField ID="hfCkrDate" runat="server" />
                    <asp:HiddenField ID="hfglDate" runat="server" />
                </td>
            </tr>
            <tr align="center">
                <td style="padding-top: 7px;">
                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" Width="100px" OnClientClicked="rbSave_OnClientClicked"
                        AutoPostBack="false" CausesValidation="true" OnClientClicking="rbSave_OnClientClicking"
                        TabIndex="28">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" TabIndex="29">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <asp:HiddenField ID="hfLogoPath" runat="server" />
                </td>
            </tr>
        </table>
        <asp:Button ID="btnRdf" runat="server" Style="display: none;" />
        <asp:Button ID="btnTelerik" runat="server" Style="display: none;" />
    </form>
</body>
</html>
