<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucBankAccounts.ascx.vb"
    Inherits="Tools_ucBankAccounts" %>
<telerik:RadAjaxLoadingPanel ID="ralpBankAccounts" runat="server">
</telerik:RadAjaxLoadingPanel>
<link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<table>
    <tr>
        <td>
            <telerik:RadGrid ID="rgBankAcc" runat="server" CellSpacing="0" GridLines="None" Width="750px"
                DataSourceID="edsBankAccounts" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                AllowAutomaticDeletes="true">
                <ValidationSettings ValidationGroup="vgBnkAccounts" />
                <MasterTableView EditMode="EditForms" AutoGenerateColumns="False" CommandItemDisplay="None"
                    NoMasterRecordsText="" DataKeyNames="BNK_ACC_ID">
                    <Columns>
                        <telerik:GridTemplateColumn UniqueName="BankAcc" EditFormHeaderTextFormat=" ">
                            <EditItemTemplate>
                                <table>
                                    <tr>
                                        <td rowspan="2" valign="top" style="padding-top: 15px; white-space: nowrap; width: 20px;">
                                            <asp:ImageButton ID="imgBnkAccSearch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                ToolTip="Search Bank Account" Width="20px" OnClientClick="return imgBnkAccSearch_OnClientClick(this);" />
                                        </td>
                                        <td id="tdAddRecord" runat="server" rowspan="2" valign="top" style="padding-top: 15px;
                                            white-space: nowrap; width: 35px;">
                                            <asp:ImageButton ID="imgAddBnkAcc" runat="server" Width="18px" ToolTip="Add New Bank Account"
                                                CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddBnkAcc_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="white-space: nowrap; width: 140px;">
                                            <asp:Label ID="lblBankAcc" Text="Bank Account" runat="server">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" style="white-space: nowrap; width: 220px;">
                                            <asp:Label ID="lblDescription" Text="Description" runat="server">
                                            </asp:Label>
                                        </td>
                                        <td id="tdBankAcc" runat="server" valign="top" style="white-space: nowrap; width: 170px;">
                                            <asp:Label ID="lblBankAccount" Text="Bank Account #" runat="server">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" style="white-space: nowrap; width: 100px; text-align: right;">
                                            <asp:Label ID="lblBalance" Text="Balance" runat="server">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 140px;">
                                            <telerik:RadTextBox ID="rtbBankAcc" runat="server" MaxLength="10" ClientEvents-OnBlur="rtbBankAcc_OnBlur"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnLoad="rtbBankAcc_OnLoad"
                                                Width="100px" Text='<%# Bind("BNK_ACC_CODE") %>' Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblBankAccMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvBankAcc" runat="server" ControlToValidate="rtbBankAcc"
                                                ErrorMessage="Please enter Bank Account" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBnkAccounts"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 220px;">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="40" Width="190px"
                                                ClientEvents-OnLoad="rtbDescription_OnLoad" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Text='<%# Bind("DESCRIPTION") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblDescMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvBnkAccDesc" runat="server" ControlToValidate="rtbDescription"
                                                ErrorMessage="Please enter Bank Account Description" Display="Dynamic" ForeColor="Red"
                                                ValidationGroup="vgBnkAccounts"></asp:RequiredFieldValidator>
                                        </td>
                                        <td id="tdBankAccount" runat="server" valign="top" style="width: 170px;">
                                            <telerik:RadTextBox ID="rtbBankAccNum" runat="server" MaxLength="40" Width="150px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("BNK_ACC_NUM") %>'>
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="width: 100px;">
                                            <telerik:RadNumericTextBox ID="rntbBalance" runat="server" ReadOnly="true" Width="100px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Style="text-align: right">
                                                <NumberFormat PositivePattern="$n" NegativePattern="$-n" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td valign="top" rowspan="1" style="padding-left: 20px;">
                                            <telerik:RadButton ID="rbGetBalance" runat="server" Text="Get Balance" OnClientClicked="rbGetBalance_OnClientClicked"
                                                AutoPostBack="false" ToolTip="Get Balance">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td id="tdSaveDelete" runat="server" valign="top" align="center" colspan="6" style="padding-top: 8px;">
                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" ValidationGroup="vgBnkAccounts"
                                                ToolTip="Save" Width="60px" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'>
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                Width="60px" ToolTip="Cancel">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                OnClientClicking="rbDelete_OnClientClicking" Width="60px" ToolTip="Delete">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </EditItemTemplate>
                        </telerik:GridTemplateColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsBankAccounts" runat="server" DefaultContainerName="Maintenance2"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="BANK_ACCOUNTS" Where="it.bnk_acc_id=@P_BNK_ACC_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfBnkAccID" Name="P_BNK_ACC_ID" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:HiddenField ID="hfBnkAccID" runat="server" />
            <asp:HiddenField ID="hfAllowInsert" runat="server" />
            <asp:HiddenField ID="hfBnkAccCode" runat="server" />
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:HiddenField ID="hfBalance" runat="server" />
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwBankAccc" runat="server" Title="Bank Accounts" VisibleStatusbar="false"
    Width="840px" AutoSize="true" Modal="true" Behaviors="Move,Close" KeepInScreenBounds="true"
    OnClientShow="rwBankAccc_OnClientShow">
    <ContentTemplate>
        <table id="tblBnkAcc" runat="server">
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgBankAccounts" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="800px">
                        <ClientSettings Selecting-AllowRowSelect="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true"
                            ClientEvents-OnRowSelected="rgBankAccounts_OnRowSelected" ClientEvents-OnCommand="rgBankAccounts_OnCommand"
                            ClientEvents-OnGridCreated="rgBankAccounts_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No Bank Accounts to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Account Code" DataField="AccCode" SortExpression="AccCode"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="170px" ItemStyle-Width="170px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Description" DataField="AccDesc" SortExpression="AccDesc"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="300px"
                                    ItemStyle-Width="300px" ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Bank Account #" DataField="AccNum" SortExpression="AccNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="120px" ItemStyle-Width="120px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="BnkAccID" DataField="BnkAccID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="CashAccID" DataField="CashAccID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="CashAccNum" DataField="CashAccNum" Visible="false">                                 
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table> 
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbBnkAcc" runat="server">
    <script type="text/javascript">

        function rtbBankAcc_OnLoad(sender, args) {
            BankAccCode = document.getElementById("<%= hfBnkAccCode.ClientID %>").value;
            if (BankAccCode != "") {
                sender.focus();
                sender.set_value(BankAccCode);
            }
        }

        function rtbDescription_OnLoad(sender, args) {
            BankAccCode = document.getElementById("<%= hfBnkAccCode.ClientID %>").value;
            if (BankAccCode != "") {
                document.getElementById("<%= hfBnkAccCode.ClientID %>").value = "";
                sender.focus();
            }
        }

        function imgBnkAccSearch_OnClientClick(sender) {
            $find("<%= rwBankAccc.ClientID %>").show();
            $find("<%= rgBankAccounts.ClientID %>").clearSelectedItems();
            BindBnkAccntListGrid();
            return false;
        }

        function BindBnkAccntListGrid() {
            $find("<%= ralpBankAccounts.ClientID %>").show("<%= rgBankAccounts.ClientID %>");
            wsAccounting.GetBankAccountsList($find("<%= rgBankAccounts.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetBankAccountsListSuccess, GetBankAccountsListFailure);
        }

        function imgAddBnkAcc_OnClientClicked(sender) {
            document.getElementById("<%= hfBnkAccID.ClientID %>").value = "";
            document.getElementById("<%=hfBalance.ClientID %>").value = "";
            ucBankAccReturn("", "", "", "");
            $find("<%= rgBankAcc.ClientID %>").get_masterTableView().rebind();
            return false;
        }

        function rbDelete_OnClientClicking(sender, args) {
            if (document.getElementById("<%= hfBnkAccID.ClientID %>").value == "") {
                alert("Please save/select the Bank Account");
                args.set_cancel(true);
            }
        }

        function GetBankAccountsListSuccess(AccList) {
            var rgAccounts = $find("<%= rgBankAccounts.ClientID %>");
            if (AccList.length > 0) {
                if (AccList[0].ErrMsg == "SUCCESS") {
                    rgAccounts.get_masterTableView().set_dataSource(AccList);
                    rgAccounts.get_masterTableView().dataBind();
                }
                else {
                    alert(AccList[0].ErrMsg);
                }
            }
            else {
                EmptyBnkAccntGrid();
            }
            rgBankAccounts_OnGridCreated(rgAccounts, '');
            $find("<%= ralpBankAccounts.ClientID %>").hide("<%= rgBankAccounts.ClientID %>");
            return false;
        }

        function GetBankAccountsListFailure(AccList) {
            alert(AccList.get_message());
        }

        function EmptyBnkAccntGrid() {
            $find("<%= rgBankAccounts.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgBankAccounts.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwBankAccc.ClientID %>").set_height(document.getElementById("<%= tblBnkAcc.ClientID %>").clientHeight + 50);
        }

        function rgBankAccounts_OnCommand(sender, args) {
            BindBnkAccntListGrid();
            args.set_cancel(true);
        }

        function rtbBankAcc_OnBlur(sender, args) {
            if ((sender.get_value() != "") && (document.getElementById("<%= hfAllowInsert.ClientID %>").value == "False")) {
                wsAccounting.validateBankAccount(sender.get_value().toString(), validateBankAccountSuccess, validateBankAccountFailure);
                return false;
            }
            // Added by Anuranjana on 07-Feb-2018
            if (sender.get_value() == "") {
                $telerik.findControl(document, "rtbBankAcc").set_value("");
                $telerik.findControl(document, "rtbDescription").set_value("");
                $telerik.findControl(document, "rtbBankAccNum").set_value("");
                $telerik.findControl(document, "rntbBalance").set_value("");
                document.getElementById("<%= hfBnkAccID.ClientID %>").value = "0";
                document.getElementById("<%=hfBalance.ClientID %>").value = "";
                ucBankAccReturn(0, "", "", "");
                return false;
            }
        }

        function validateBankAccountSuccess(result) {
            var BankAcc = $telerik.findControl(document, "rtbBankAcc");
            var Description = $telerik.findControl(document, "rtbDescription");
            var BankAccNum = $telerik.findControl(document, "rtbBankAccNum");

            if (result[1] == null) {
                BankAcc.set_value("");
                Description.set_value("");
                BankAccNum.set_value("");
                alert("Invalid Bank Account Code. Please re-enter or use search");
                document.getElementById("<%= hfBnkAccID.ClientID %>").value = "0";
                document.getElementById("<%=hfBalance.ClientID %>").value = "";
                ucBankAccReturn(0, "", "", "");
                $find("<%= rgBankAcc.ClientID %>").get_masterTableView().rebind();
                BankAcc.focus();
            }
            else if (result[1].toString().indexOf("Failure") != -1) {
                BankAcc.set_value("");
                Description.set_value("");
                BankAccNum.set_value("");
                alert(result[1].split("|")[1]);
                BankAcc.focus();
            }
            else {
                document.getElementById("<%= hfBnkAccID.ClientID %>").value = result[0].toString();
                document.getElementById("<%=hfBalance.ClientID %>").value = "";

                if (result[4].toString() == "") {
                    alert("Warning: Cash Account not found. Posting will fail unless a GL Account is associated with this Bank Account.");
                    return false;
                }
                else {
                    ucBankAccReturn(result[0].toString(), result[1].toString(), result[4].toString(), result[5].toString());
                    $find("<%= rgBankAcc.ClientID %>").get_masterTableView().rebind();
                }
            }
        }

        function validateBankAccountFailure(result) {
            alert(result.get_message());
        }

        function rgBankAccounts_OnRowSelected(sender, args) {
            $find("<%= rwBankAccc.ClientID %>").close();
            var BnkAccID = args.get_item().get_dataItem()["BnkAccID"];
            var AccCode = args.get_item().get_dataItem()["AccCode"];
            var CashAccID = args.get_item().get_dataItem()["CashAccID"];
            var CashAccNum = args.get_item().get_dataItem()["CashAccNum"];

            document.getElementById("<%= hfBnkAccID.ClientID %>").value = BnkAccID;
            document.getElementById("<%=hfBalance.ClientID %>").value = "";

            if (CashAccID == null && document.getElementById("<%= hfAllowInsert.ClientID %>").value == "False") {
                alert("Warning: Cash Account not found. Posting will fail unless a GL Account is associated with this Bank Account.");
                return false;
            }
            else {
                ucBankAccReturn(BnkAccID, AccCode, CashAccID, CashAccNum);
                $find("<%= rgBankAcc.ClientID %>").get_masterTableView().rebind();
            }
        }

        function rbGetBalance_OnClientClicked(sender, args) {
            document.getElementById("<%=hfBalance.ClientID %>").value = "";
            if (document.getElementById("<%= hfBnkAccID.ClientID %>").value != "" && document.getElementById("<%= hfBnkAccID.ClientID %>").value != "0" && document.getElementById("<%= hfBnkAccID.ClientID %>").value != undefined) {
                wsAccounting.GetBalance(document.getElementById("<%= hfBnkAccID.ClientID %>").value, GetBalanceSuccess, GetBalanceFailure);
                return false;
            } else {
                alert("Please select Bank account");
            }
        }

        function GetBalanceSuccess(balance) {
            if (balance.toString().indexOf("Failure") != -1) {
                alert(balance.split("|")[1]);
            } else {
                $telerik.findControl(document, "rntbBalance").set_value(balance);
                document.getElementById("<%=hfBalance.ClientID %>").value = balance;
            }
        }

        // Added by Jone Selas N on 08-Jun-2018
        function GetBalanceFailure(balance) {
            alert(balance.get_message());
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

        function rgBankAccounts_OnGridCreated(sender, args) {
            var decidedHt = 250;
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
            if ($find("<%= rwBankAccc.ClientID %>") != null) {
                $find("<%= rwBankAccc.ClientID %>").set_height(document.getElementById("<%= tblBnkAcc.ClientID %>").clientHeight + 50);
            }
        }

        function rwBankAccc_OnClientShow(sender, args) {
            rgBankAccounts_OnGridCreated($find("<%= rgBankAccounts.ClientID %>"), '');
            $find("<%= rwBankAccc.ClientID %>").set_height(document.getElementById("<%= tblBnkAcc.ClientID %>").clientHeight + 70);
        }

    </script>
</telerik:RadScriptBlock>
