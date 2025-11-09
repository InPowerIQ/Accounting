<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VendorDataClientSide.aspx.vb"
    Inherits="Dev_VendorDataClientSide" %>

<%@ Register Src="~/Tools/ucAccounts.ascx" TagName="ucAccounts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmVendorData" runat="server">
    <telerik:RadScriptManager ID="rsmVendorData" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpVendorData" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock runat="server" ID="rsbVendorData">
        <script type="text/javascript" language="javascript">

            var VendorType = "", hfAccID;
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
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function pageLoad(sender, args) {
                BindEmpVendorData();
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgVendorData_OnGridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var gridHeight = browserWinHeight * 0.6;
                if (scrollArea != null) {
                    if (gridHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                    }
                    else {
                        scrollArea.style.height = gridHeight + "px";
                    }
                }
            }

            function rgVendorData_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter")
                    BindVendorData();
                if (args.get_commandName() == "Sort") {
                    if (sender.get_masterTableView().get_dataItems().length == 0)
                        BindEmpVendorData();
                    else
                        BindVendorData();
                }
                if (args.get_commandName() == "Edit") {
                    VendorType = "UPDATE";
                    sender.clearSelectedItems();
                    sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    document.getElementById("<%= hfVendorData.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["pty_id"];
                    $find("<%= rtbVendorId.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("party_num"));
                    $find("<%= rtbVendorName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name"));
                    $find("<%= rtbAddress.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address"));
                    $find("<%= rtbLine2.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address2"));
                    $find("<%= rtbCity.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("city"));
                    $find("<%= rtbState.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state"));
                    $find("<%= rtbZip.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("zip"));
                    $find("<%= rtbZipExt.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("zip_ext"));
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("send_1099_flag") == "Y")
                        document.getElementById("<%= cbSend1099.ClientID %>").checked = true
                    else
                        document.getElementById("<%= cbSend1099.ClientID %>").checked = false
                    $find("<%= rtbMainPh.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("phone1"));
                    $find("<%= rtbContactPh.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("phone2"));
                    $find("<%= rtbOtherPh.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("phone3"));
                    $find("<%= rtbFax.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fax"));
                    $find("<%= rtbDefAcc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("acc_num"));
                    $find("<%= rtbAccountName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("acc_name"));
                    $find("<%= rtbEmail.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("e_m"));
                    $find("<%= rtbWebURL.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("web"));
                    $find("<%= rtbMemo.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("memo"));

                    $find("<%= rwVendorData.ClientID %>").set_title("Edit Vendor Data : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("party_num"));
                    $find("<%= rwVendorData.ClientID %>").show();
                    $find("<%= rtbVendorId.ClientID %>").focus();
                }
            }

            function rgVendorData_OnRowDataBound(sender, args) {
                var lblAddress = args.get_item().findElement("lblAddress");
                var lblAddress2 = args.get_item().findElement("lblAddress2");
                var lblCity = args.get_item().findElement("lblCity");
                var lblState = args.get_item().findElement("lblState");
                var lblZip = args.get_item().findElement("lblZip");
                var lblZipExt = args.get_item().findElement("lblZipExt");
                var cbSend = args.get_item().findElement("cbSend");
                var lblMPhone = args.get_item().findElement("lblMPhone");
                var lblCPhone = args.get_item().findElement("lblCPhone");
                var lblOPhone = args.get_item().findElement("lblOPhone");
                var lblFax = args.get_item().findElement("lblFax");
                var lblDefaultAcc = args.get_item().findElement("lblDefaultAcc");
                var lblAccName = args.get_item().findElement("lblAccName");
                var lblEmail = args.get_item().findElement("lblEmail");
                var lblWeb = args.get_item().findElement("lblWeb");
                var lblMemo = args.get_item().findElement("lblMemo");

                if (args.get_item().get_dataItem().address != null)
                    lblAddress.innerHTML = args.get_dataItem()["address"];
                else
                    lblAddress.innerHTML = "";

                if (args.get_item().get_dataItem().address2 != null)
                    lblAddress2.innerHTML = args.get_dataItem()["address2"];
                else
                    lblAddress2.innerHTML = "";

                if (args.get_item().get_dataItem().city != null)
                    lblCity.innerHTML = args.get_dataItem()["city"];
                else
                    lblCity.innerHTML = "";

                if (args.get_item().get_dataItem().state != null)
                    lblState.innerHTML = args.get_dataItem()["state"];
                else
                    lblState.innerHTML = "";

                if (args.get_item().get_dataItem().zip != null)
                    lblZip.innerHTML = args.get_dataItem()["zip"];
                else
                    lblZip.innerHTML = "";

                if (args.get_item().get_dataItem().zip_ext != null)
                    lblZipExt.innerHTML = args.get_dataItem()["zip_ext"];
                else
                    lblZipExt.innerHTML = "";

                if (args.get_item().get_dataItem().send_1099_flag == "Y")
                    cbSend.checked = true;
                else
                    cbSend.checked = false;

                if (args.get_item().get_dataItem().phone1 != null)
                    lblMPhone.innerHTML = args.get_dataItem()["phone1"];
                else
                    lblMPhone.innerHTML = "";

                if (args.get_item().get_dataItem().phone2 != null)
                    lblCPhone.innerHTML = args.get_dataItem()["phone2"];
                else
                    lblCPhone.innerHTML = "";

                if (args.get_item().get_dataItem().phone3 != null)
                    lblOPhone.innerHTML = args.get_dataItem()["phone3"];
                else
                    lblOPhone.innerHTML = "";

                if (args.get_item().get_dataItem().fax != null)
                    lblFax.innerHTML = args.get_dataItem()["fax"];
                else
                    lblFax.innerHTML = "";

                if (args.get_item().get_dataItem().acc_num != null)
                    lblDefaultAcc.innerHTML = args.get_dataItem()["acc_num"];
                else
                    lblDefaultAcc.innerHTML = "";

                if (args.get_item().get_dataItem().acc_name != null)
                    lblAccName.innerHTML = args.get_dataItem()["acc_name"];
                else
                    lblAccName.innerHTML = "";

                if (args.get_item().get_dataItem().e_m != null)
                    lblEmail.innerHTML = args.get_dataItem()["e_m"];
                else
                    lblEmail.innerHTML = "";

                if (args.get_item().get_dataItem().web != null)
                    lblWeb.innerHTML = args.get_dataItem()["web"];
                else
                    lblWeb.innerHTML = "";

                if (args.get_item().get_dataItem().memo != null)
                    lblMemo.innerHTML = args.get_dataItem()["memo"];
                else
                    lblMemo.innerHTML = "";
            }

            function BindVendorData() {
                $find("<%= ralpVendorData.ClientID %>").show("<%= tblVendorData.ClientID %>");
                var FilterExp = getFilterExpression();
                var rgVendorData = $find("<%= rgVendorData.ClientID %>").get_masterTableView();
                PageMethods.GetVendorData(rgVendorData.get_currentPageIndex(), rgVendorData.get_pageSize(), rgVendorData.get_sortExpressions().toString(),
                                                FilterExp, GetVendorDataSuccess, GetVendorDataFailure);
                return false;
            }

            function GetVendorDataSuccess(result) {
                var rgVendorData = $find("<%= rgVendorData.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgVendorData.set_virtualItemCount(result[0].RowCount);
                        rgVendorData.set_dataSource(result);
                        rgVendorData.clearSelectedItems();
                        rgVendorData.dataBind();
                        rgVendorData_OnGridCreated($find("<%= rgVendorData.ClientID %>"), '');
                        if (rgVendorData.get_selectedItems().length == 0)
                            rgVendorData.selectItem(rgVendorData.get_dataItems()[0].get_element());
                    }
                    else
                        alert(result[0].ErrMsg);
                }
                else {
                    BindEmpVendorData();
                    $find("<%= ralpVendorData.ClientID %>").hide("<%= tblVendorData.ClientID %>");
                    return false;
                }
                $find("<%= ralpVendorData.ClientID %>").hide("<%= tblVendorData.ClientID %>");
            }

            function GetVendorDataFailure(result) {
                $find("<%= ralpVendorData.ClientID %>").hide("<%= tblVendorData.ClientID %>");
                alert(result.get_message());
            }

            function BindEmpVendorData() {
                var rgVendorData = $find("<%= rgVendorData.ClientID %>").get_masterTableView();
                rgVendorData.clearSelectedItems();
                rgVendorData.set_virtualItemCount(0);
                rgVendorData.set_dataSource(new Array());
                rgVendorData.dataBind();
                rgVendorData_OnGridCreated($find("<%= rgVendorData.ClientID %>"), '');
            }

            function getFilterExpression() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";

                var rgVendorData = $find("<%= rgVendorData.ClientID %>");
                var filterRow = $telerik.$(rgVendorData.get_element()).find(".rgFilterRow");
                if (filterRow.length >= 1) {                    
                    var party_num = $telerik.findElement(filterRow[0], "party_num");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var city = $telerik.findElement(filterRow[0], "city");
                    var address = $telerik.findElement(filterRow[0], "address");
                    var address2 = $telerik.findElement(filterRow[0], "address2");
                    var state = $telerik.findElement(filterRow[0], "state");
                    var zip = $telerik.findElement(filterRow[0], "zip");
                    var zip_ext = $telerik.findElement(filterRow[0], "zip_ext");
                    var send_1099_flag = $telerik.findControl(filterRow[0], "rcbsend_1099_flag");
                    var phone1 = $telerik.findElement(filterRow[0], "phone1");
                    var phone2 = $telerik.findElement(filterRow[0], "phone2");
                    var phone3 = $telerik.findElement(filterRow[0], "phone3");
                    var fax = $telerik.findElement(filterRow[0], "fax");
                    var web = $telerik.findElement(filterRow[0], "web");
                    var memo = $telerik.findElement(filterRow[0], "memo");
                    var e_m = $telerik.findElement(filterRow[0], "e_m");
                    var acc_name = $telerik.findElement(filterRow[0], "acc_name");
                    var acc_num = $telerik.findElement(filterRow[0], "acc_num");

                    if (party_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("party_num", party_num.value, rgVendorData.get_masterTableView().getColumnByUniqueName("party_num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (name.value != "") {
                        FilterExpressionQuery = getFilterQuery("name", name.value, rgVendorData.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (city.value != "") {
                        FilterExpressionQuery = getFilterQuery("city", city.value, rgVendorData.get_masterTableView().getColumnByUniqueName("city").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (address.value != "") {
                        FilterExpressionQuery = getFilterQuery("address", address.value, rgVendorData.get_masterTableView().getColumnByUniqueName("address").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (address2.value != "") {
                        FilterExpressionQuery = getFilterQuery("address2", address2.value, rgVendorData.get_masterTableView().getColumnByUniqueName("address2").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (state.value != "") {
                        FilterExpressionQuery = getFilterQuery("state", state.value, rgVendorData.get_masterTableView().getColumnByUniqueName("state").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (zip.value != "") {
                        FilterExpressionQuery = getFilterQuery("zip", zip.value, rgVendorData.get_masterTableView().getColumnByUniqueName("zip").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (zip_ext.value != "") {
                        FilterExpressionQuery = getFilterQuery("zip_ext", zip_ext.value, rgVendorData.get_masterTableView().getColumnByUniqueName("zip_ext").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (send_1099_flag.get_value() != "All") {
                        FilterExpressionQuery = getFilterQuery("send_1099_flag", send_1099_flag.get_value(), rgVendorData.get_masterTableView().getColumnByUniqueName("send_1099_flag").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (phone1.value != "") {
                        FilterExpressionQuery = getFilterQuery("phone1", phone1.value, rgVendorData.get_masterTableView().getColumnByUniqueName("phone1").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (phone2.value != "") {
                        FilterExpressionQuery = getFilterQuery("phone2", phone2.value, rgVendorData.get_masterTableView().getColumnByUniqueName("phone2").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (phone3.value != "") {
                        FilterExpressionQuery = getFilterQuery("phone3", phone3.value, rgVendorData.get_masterTableView().getColumnByUniqueName("phone3").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (fax.value != "") {
                        FilterExpressionQuery = getFilterQuery("fax", fax.value, rgVendorData.get_masterTableView().getColumnByUniqueName("fax").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (web.value != "") {
                        FilterExpressionQuery = getFilterQuery("web", web.value, rgVendorData.get_masterTableView().getColumnByUniqueName("web").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (memo.value != "") {
                        FilterExpressionQuery = getFilterQuery("memo", memo.value, rgVendorData.get_masterTableView().getColumnByUniqueName("memo").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (e_m.value != "") {
                        FilterExpressionQuery = getFilterQuery("e_m", e_m.value, rgVendorData.get_masterTableView().getColumnByUniqueName("e_m").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (acc_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("acc_name", acc_name.value, rgVendorData.get_masterTableView().getColumnByUniqueName("acc_name").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (acc_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("acc_num", acc_num.value, rgVendorData.get_masterTableView().getColumnByUniqueName("acc_num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    return l_filterExpression;
                }
                else {
                    return l_filterExpression;
                }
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

            function lnkRptClearFilter_OnClientClick(sender, args) {
                ClearFilterVendorData();
                return false;
            }

            function ClearFilterVendorData() {
                var rgVendorData = $find("<%= rgVendorData.ClientID%>");
                var filterRow = $telerik.$(rgVendorData.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "party_num").value = "";
                $telerik.findElement(filterRow[0], "name").value = "";
                $telerik.findElement(filterRow[0], "city").value = "";
                $telerik.findElement(filterRow[0], "address").value = "";
                $telerik.findElement(filterRow[0], "address2").value = "";
                $telerik.findElement(filterRow[0], "state").value = "";
                $telerik.findElement(filterRow[0], "zip").value = "";
                $telerik.findElement(filterRow[0], "zip_ext").value = "";
                $telerik.findControl(filterRow[0], "rcbsend_1099_flag").set_text("All");
                $telerik.findElement(filterRow[0], "phone1").value = "";
                $telerik.findElement(filterRow[0], "phone2").value = "";
                $telerik.findElement(filterRow[0], "phone3").value = "";
                $telerik.findElement(filterRow[0], "fax").value = "";
                $telerik.findElement(filterRow[0], "web").value = "";
                $telerik.findElement(filterRow[0], "memo").value = "";
                $telerik.findElement(filterRow[0], "e_m").value = "";
                $telerik.findElement(filterRow[0], "acc_name").value = "";
                $telerik.findElement(filterRow[0], "acc_num").value = "";
                BindEmpVendorData();
            }

            function imgRefresh_OnClientClick(sender, args) {
                if ($find("rgVendorData").get_masterTableView().get_dataItems().length == 0)
                    BindEmpVendorData();
                else
                    BindVendorData();
                return false;
            }

            function AddNewRecordButton_OnClientClick(sender, args) {
                VendorType = "INSERT";
                document.getElementById("<%= hfVendorData.ClientID %>").value = "";
                $find("<%= rwVendorData.ClientID %>").set_title("Add Vendor Data");
                $find("<%= rwVendorData.ClientID %>").show();
                $find("<%= rtbVendorId.ClientID %>").focus();
                return false;
            }

            function rwVendorData_OnClientClose(sender, args) {
                VendorType = "";
                $find("<%= rtbVendorId.ClientID %>").set_value("");
                $find("<%= rtbVendorName.ClientID %>").set_value("");
                $find("<%= rtbAddress.ClientID %>").set_value("");
                $find("<%= rtbLine2.ClientID %>").set_value("");
                $find("<%= rtbCity.ClientID %>").set_value("");
                $find("<%= rtbAddress.ClientID %>").set_value("");
                $find("<%= rtbState.ClientID %>").set_value("");
                $find("<%= rtbZip.ClientID %>").set_value("");
                $find("<%= rtbZipExt.ClientID %>").set_value("");
                document.getElementById("<%= cbSend1099.ClientID %>").checked = false;
                $find("<%= rtbMainPh.ClientID %>").set_value("");
                $find("<%= rtbContactPh.ClientID %>").set_value("");
                $find("<%= rtbOtherPh.ClientID %>").set_value("");
                $find("<%= rtbFax.ClientID %>").set_value("");
                $find("<%= rtbDefAcc.ClientID %>").set_value("");
                $find("<%= rtbAccountName.ClientID %>").set_value("");
                $find("<%= rtbEmail.ClientID %>").set_value("");
                $find("<%= rtbWebURL.ClientID %>").set_value("");
                $find("<%= rtbMemo.ClientID %>").set_value("");
            }

            function rbSave_OnClientClicked(sender, args) {
                if (!Page_ClientValidate("vgVendor")) {
                    Page_BlockSubmit = false;
                }
                else {
                    $find("<%= ralpVendorData.ClientID %>").show("<%= tblVendor.ClientID %>");
                    var cbSend = "N";
                    if (document.getElementById("<%= cbSend1099.ClientID %>").checked == true)
                        cbSend = "Y";
                    PageMethods.VendorDataSave(VendorType, document.getElementById("<%= hfVendorData.ClientID %>").value, $find("<%= rtbVendorId.ClientID %>").get_value(), $find("<%= rtbVendorName.ClientID %>").get_value(), $find("<%= rtbAddress.ClientID %>").get_value()
                , $find("<%= rtbLine2.ClientID %>").get_value(), $find("<%= rtbCity.ClientID %>").get_value(), $find("<%= rtbState.ClientID %>").get_value()
                , $find("<%= rtbZip.ClientID %>").get_value(), $find("<%= rtbZipExt.ClientID %>").get_value(), cbSend
                , $find("<%= rtbMainPh.ClientID %>").get_value(), $find("<%= rtbContactPh.ClientID %>").get_value(), $find("<%= rtbOtherPh.ClientID %>").get_value()
                , $find("<%= rtbFax.ClientID %>").get_value(), $find("<%= rtbDefAcc.ClientID %>").get_value(), $find("<%= rtbEmail.ClientID %>").get_value()
                , $find("<%= rtbWebURL.ClientID %>").get_value(), $find("<%= rtbMemo.ClientID %>").get_value(), StrSkeletonPointSuccess, StrSkeletonPointFailure);
                }
            }

            function StrSkeletonPointSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rwVendorData.ClientID %>").close();
                    document.getElementById("<%= hfVendorData.ClientID %>").value = result.split("|")[1];
                    BindVendorData();
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpVendorData.ClientID %>").hide("<%= tblVendor.ClientID %>");
            }

            function StrSkeletonPointFailure() {
                $find("<%= ralpVendorData.ClientID %>").hide("<%= tblVendor.ClientID %>");
                $find("<%= rwVendorData.ClientID %>").close();
            }

            function rbCancelRecord_OnClientClicked(sender, args) {
                $find("<%= rwVendorData.ClientID %>").close();
            }

            function imgDefAcc_OnClientClick(sender) {
                hfAccID = document.getElementById(sender.id.replace("imgDefAcc", "hfAccID"));
                rtbAccNum = $find(sender.id.replace("imgDefAcc", "rtbDefAcc"));
                rtbAccountName = $find(sender.id.replace("imgDefAcc", "rtbAccountName"));
                ucAccSearch("", "");    //call to function in user control.
                return false;
            }

            function ucAccSearchReturn(acc_id, acc_num, acc_name, acc_type, category) {
                hfAccID = acc_id;
                rtbAccNum.set_value(acc_num);
                rtbAccountName.set_value(acc_name);
                if (acc_id != "") {
                    alert("The default account should be a Expense account.");
                }
            }

            function rtbDefAcc_OnClientBlur(sender) {
                rtbAccNum = sender;
                hfAccID = document.getElementById(sender.get_id().replace("rtbDefAcc", "hfAccID"));
                rtbAccountName = $find(sender.get_id().replace("rtbDefAcc", "rtbAccountName"));
                if (rtbAccNum.get_value() != "") {
                    wsAccounting.validateAccountNumber(rtbAccNum.get_value().toString(), validateAccNumSuccess, validataAccNumFailure);
                }
                else {
                    rtbAccountName.set_value("");
                }
            }
            function validateAccNumSuccess(result) {
                if (result[1] == null) {
                    rtbAccountName.set_value("");
                    rtbAccNum.set_value("");
                    alert("The Account Number you have entered does not exists.");
                    $find("<%= rtbEmail.ClientID %>").focus();
                }
                else if (result[1].toString().indexOf("ERROR") != -1) {
                    rtbAccountName.set_value("");
                    rtbAccNum.set_value("");
                    alert(result[1].toString().split("|")[1]);                   
                }
                else {
                    document.getElementById("<%= hfAccID.ClientID %>").value = result[1];
                    rtbAccountName.set_value(result[0]);
                    alert("The default account should be a Expense account.");
                }
            }

            function validataAccNumFailure() {
                rtbAccNum.set_value("");
                rtbAccountName.set_value("");
                alert("Problem in validating Account Number. Please contact Administrator.");
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblVendorData" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgVendorData" runat="server" CellSpacing="0" Width="100%" GridLines="None"
                        AllowFilteringByColumn="true" AllowSorting="true" AutoGenerateColumns="false"
                        AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="false">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="rgVendorData_OnGridCreated" OnCommand="rgVendorData_OnCommand"
                                OnRowDataBound="rgVendorData_OnRowDataBound" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="valVendor" />
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="Top"
                            ClientDataKeyNames="pty_id,party_num,name,city,address,address2,state,zip,zip_ext,send_1099_flag,phone1,phone2,phone3,fax,web,memo,e_m,acc_name,acc_num,acc_id">
                            <CommandItemSettings AddNewRecordText="Add Vendor Data" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return AddNewRecordButton_OnClientClick(this);" ToolTip="Add Vendor Data"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Vendor Data"
                                                OnClientClick="return AddNewRecordButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkRptClearFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefresh_OnClientClick (this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="VendorDataEdit">
                                    <HeaderStyle Width="50px" Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="party_num" FilterControlAltText="Filter party_num column"
                                    FilterControlWidth="130px" HeaderText="Vendor ID" SortExpression="party_num"
                                    UniqueName="party_num" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <ClientItemTemplate>
                                        #= party_num #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" />
                                    <ItemStyle VerticalAlign="Top" Width="180px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                    FilterControlWidth="280px" HeaderText="Vendor Name" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" SortExpression="name" UniqueName="name">
                                    <ClientItemTemplate>
                                        #= name #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="address" FilterControlAltText="Filter address column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address"
                                    SortExpression="address" UniqueName="address" FilterControlWidth="280px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="address2" FilterControlAltText="Filter address2 column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Line 2"
                                    SortExpression="address2" UniqueName="address2" FilterControlWidth="280px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress2" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="380px" />
                                    <ItemStyle VerticalAlign="Top" Width="380px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="city" FilterControlAltText="Filter city column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="150px"
                                    HeaderText="City" SortExpression="city" UniqueName="city">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCity" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="state" FilterControlAltText="Filter state column"
                                    FilterControlWidth="25px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    HeaderText="State" SortExpression="state" UniqueName="state">
                                    <ItemTemplate>
                                        <asp:Label ID="lblState" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="zip" FilterControlAltText="Filter zip column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth=" 50px"
                                    HeaderText="Zip" SortExpression="zip" UniqueName="zip">
                                    <ItemTemplate>
                                        <asp:Label ID="lblZip" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="zip_ext" FilterControlAltText="Filter zip_ext column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="40px"
                                    HeaderText="Zip Ext" SortExpression="zip_ext" UniqueName="zip_ext">
                                    <ItemTemplate>
                                        <asp:Label ID="lblZipExt" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="send_1099_flag" FilterControlAltText="Filter send_1099_flag column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Send 1099?"
                                    SortExpression="send_1099_flag" UniqueName="send_1099_flag" FilterControlWidth="20px">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSend" runat="server" Enabled="false" Height="12px" Width="18px" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbsend_1099_flag" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("send_1099_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbsend_1099_flag_OnClientSelectedIndexChanged"
                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbsend_1099_flag" runat="server">
                                            <script type="text/javascript">
                                                function rcbsend_1099_flag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("send_1099_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("send_1099_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="phone1" FilterControlAltText="Filter phone1 column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Main Phone #"
                                    SortExpression="phone1" UniqueName="phone1" FilterControlWidth="150px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblMPhone" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="phone2" FilterControlAltText="Filter phone2 column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Phone #"
                                    SortExpression="phone2" UniqueName="phone2" FilterControlWidth="150px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCPhone" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="phone3" FilterControlAltText="Filter phone3 column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Other Phone #"
                                    SortExpression="phone3" UniqueName="phone3" FilterControlWidth="150px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblOPhone" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fax" FilterControlAltText="Filter fax column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Fax #"
                                    SortExpression="fax" UniqueName="fax" FilterControlWidth="150px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFax" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn SortExpression="acc_num" DataField="acc_num" FilterControlAltText="Filter acc_num column"
                                    HeaderText="Default Account" UniqueName="acc_num" FilterControlWidth="120px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">                                    
                                    <ItemTemplate>
                                        <asp:Label ID="lblDefaultAcc" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="230px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn SortExpression="acc_name" DataField="acc_name" FilterControlAltText="Filter acc_name column"
                                    HeaderText="Account Name" UniqueName="acc_name" FilterControlWidth="270px" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccName" CssClass="LabelUpperCase" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="310px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="e_m" FilterControlAltText="Filter e_m column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="E-Mail"
                                    SortExpression="e_m" UniqueName="e_m" FilterControlWidth="270px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblEmail" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="310px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="web" FilterControlAltText="Filter web column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Web URL"
                                    SortExpression="web" UniqueName="web" FilterControlWidth="270px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblWeb" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="310px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Memo"
                                    SortExpression="memo" UniqueName="memo" FilterControlWidth="270px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemo" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="310px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ucAccounts ID="ucAccounts" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwVendorData" runat="server" Modal="true" VisibleStatusbar="false"
            Height="250px" CenterIfModal="true" Behaviors="Resize,move,Close" Width="1045px"
            KeepInScreenBounds="true" OnClientClose="rwVendorData_OnClientClose">
            <ContentTemplate>
                <table id="tblVendor" runat="server">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 60px">
                                                    <asp:Label ID="lblVendId" runat="server" Text="Vendor ID"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbVendorId" runat="server" Width="150px" Style="text-transform: uppercase"
                                                        MaxLength="10" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblVenId" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvVendorId" runat="server" Display="Dynamic" ControlToValidate="rtbVendorId"
                                                        ErrorMessage="Please enter Vendor ID" ForeColor="Red" ValidationGroup="vgVendor"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 100px">
                                                    <asp:Label ID="lblProvDesc" runat="server" Text="Vendor Name"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbVendorName" runat="server" Width="160px" TabIndex="12"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblVenName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvVendorName" runat="server" Display="Dynamic" ControlToValidate="rtbVendorName"
                                                        ErrorMessage="Please enter Vendor Name" ForeColor="Red" ValidationGroup="vgVendor"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 90px">
                                                    <asp:Label ID="lblAdd" runat="server" Text="Address"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbAddress" runat="server" Width="250px" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="40" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblLine2" runat="server" Text="Line 2"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbLine2" runat="server" Width="200px" TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="40" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbCity" runat="server" Width="160px" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="15" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 90px">
                                                    <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbState" runat="server" Width="30px" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    MaxLength="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblZip" runat="server" Text="Zip" Width="25px" Style="text-align: center"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZip" runat="server" Width="60px" TabIndex="17" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    MaxLength="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblZipExt" runat="server" Text="Zip Ext" Width="45px" Style="text-align: center"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbZipExt" runat="server" Width="55px" TabIndex="18" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    MaxLength="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblSend1099" runat="server" Text="Send 1099?" Width="70px" Style="text-align: center"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:CheckBox ID="cbSend1099" runat="server" TabIndex="19" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblMainPh" runat="server" Text="Main Phone #" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbMainPh" runat="server" TabIndex="20" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="20" Width="200px" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblContactPh" runat="server" Text="Contact Phone #" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbContactPh" runat="server" Width="160px" TabIndex="21"
                                                        MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 90px">
                                                    <asp:Label ID="lblOtherPh" runat="server" Text="Other Phone #" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbOtherPh" runat="server" Width="250px" TabIndex="22" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="20" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" style="width: 60px">
                                                    <asp:Label ID="lblfax" runat="server" Text="Fax #" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbFax" runat="server" Width="200px" TabIndex="23" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="20">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 100px">
                                                    <asp:Label ID="lblDefAcc" runat="server" Text="Default Account" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgDefAcc" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                        ToolTip="Search Account" Width="20px" Height="20px" OnClientClick="return imgDefAcc_OnClientClick(this);" />
                                                    <telerik:RadTextBox ID="rtbDefAcc" runat="server" Width="133px" TabIndex="24" MaxLength="15"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Style="text-transform: uppercase">
                                                        <ClientEvents OnBlur="rtbDefAcc_OnClientBlur" />
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAccName" runat="server" Text="Account Name"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAccountName" runat="server" Width="250px" MaxLength="15"
                                                        ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" style="width: 60px">
                                                    <asp:Label ID="lblEMail" runat="server" Text="E-Mail" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbEmail" runat="server" Width="200px" TabIndex="26" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        MaxLength="50" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 100px">
                                                    <asp:Label ID="lblWebURL" runat="server" Text="Web URL" Style="text-align: center"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbWebURL" runat="server" Width="160px" TabIndex="27" MaxLength="100"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbMemo" runat="server" Width="250px" TabIndex="28" MaxLength="80"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="400px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbSave" runat="server" Text="Save" ValidationGroup="vgVendor"
                                            OnClientClicked="rbSave_OnClientClicked" AutoPostBack="false" TabIndex="29">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            OnClientClicked="rbCancelRecord_OnClientClicked" CausesValidation="false" TabIndex="30">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfVendorData" runat="server" />
        <asp:HiddenField ID="hfAccID" runat="server" Value="" />
    </div>
    </form>
</body>
</html>
