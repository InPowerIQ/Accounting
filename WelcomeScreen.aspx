<%@ Page Title="Accounting" Language="VB" AutoEventWireup="false"
    CodeFile="WelcomeScreen.aspx.vb" Inherits="WelcomeScreen" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>OrchestrateHR Accounting - Welcome Screen</title>
    <link href="Styles/Acc_StyleSheet.css" rel="stylesheet" type="text/css" />
    <style type="text/css">
        .style1 {
            border: 1px solid #cbdff2;
            font-weight: bold;
            font-size: 13px;
            color: #000000;
            font-family: "segoe ui", Verdana, Arial, Helvetica, sans-serif;
            height: 9px;
        }

        .style2 {
            width: 867px;
        }

        .hidden {
            display: none;
        }

        input::-ms-clear, input::-ms-reveal {
            display: none;
        }
    </style>
</head>
<body style="background-color: White">
    <form id="form1" runat="server" autocomplete="off">
        <telerik:RadScriptManager ID="rsmAccWelcome" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAccountInfo" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampAccountInfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="divAccountInfo">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divAccountInfo" LoadingPanelID="ralpAccountInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <div class="accountInfo" style="width: 100%; height: 100%" id="divAccountInfo"
            runat="server">
            <table id="tblAccountInfo" runat="server" style="table-layout: fixed; width: 100%; vertical-align: middle; padding-bottom: 25px">
                <tr>

                    <td align="center" valign="middle">
                        <fieldset class="login" style="width: 518px; border-radius: 15px; height: 235px">

                            <table style="vertical-align: middle; height: 100%; padding-left: 10px;" border="0">
                                <tr style="padding-top: 10px">
                                    <td valign="middle" style="padding-left: 13px">
                                        <table style="vertical-align: middle; height: 170px;" border="0">
                                            <tr>
                                                <td valign="bottom">
                                                    <asp:Image ID="imgOrchrLogo" runat="server" ImageUrl="~/Picture/OHR_Logo.png" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td rowspan="2" style="vertical-align: top" align="center">
                                                    <asp:Label ID="lblBackStage" Text="ECS Accounting Production" runat="server" Width="150px" SkinID="none" ForeColor="#0D89BC"
                                                        Font-Size="17px" Font-Bold="true" Font-Names="Century Gothic"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td style="padding-left: 7px; padding-top: 50px">
                                        <table style="vertical-align: middle; padding-left: 15px; padding-top: 0px; table-layout: fixed" border="0">
                                            <tr>
                                                <td style="padding: 2px 0px 10px 10px;">
                                                    <asp:Label ID="UserNameLabel" runat="server" AssociatedControlID="rtbUserName">Username:</asp:Label>
                                                    <telerik:RadTextBox ID="rtbUserName" runat="server" Width="175px" ClientEvents-OnKeyPress="OnKeyPress">
                                                    </telerik:RadTextBox>
                                                    <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rtbUserName"
                                                        CssClass="failureNotification" ErrorMessage="User Name is required." ToolTip="User Name is required."
                                                        ValidationGroup="LoginUserValidationGroup">*</asp:RequiredFieldValidator>
                                                </td>
                                                <td></td>
                                                <td></td>
                                            </tr>
                                            <tr>
                                                <td style="padding: 2px 0px 10px 10px;">
                                                    <asp:Label ID="PasswordLabel" runat="server" AssociatedControlID="rtbPassword">Password:</asp:Label>
                                                    <telerik:RadTextBox ID="rtbPassword" runat="server" TextMode="Password" Width="175px" ClientEvents-OnKeyPress="OnKeyPress"
                                                        AutoCompleteType="Disabled" oncopy="return false" onpaste="return false" oncut="return false"
                                                        autocomplete="off" ReadOnly="true" onfocus="$(this).removeAttr('readonly');" onKeyUp="rtbPassword_OnKeyUp(this,event)">
                                                    </telerik:RadTextBox>
                                                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="rtbPassword"
                                                        CssClass="failureNotification" ErrorMessage="Password is required." ToolTip="Password is required."
                                                        ValidationGroup="LoginUserValidationGroup">*</asp:RequiredFieldValidator>
                                                    <div class="hidden">
                                                        <telerik:RadTextBox ID="RadTextBox1" TextMode="Password" runat="server" AutoCompleteType="Disabled"
                                                            autocomplete="off">
                                                        </telerik:RadTextBox>
                                                    </div>
                                                </td>
                                                <td id="tdHide" runat="server">
                                                    <asp:Label ID="lblHide" runat="server" Text="" Height="25px" Width="25px"></asp:Label>
                                                </td>
                                                <td id="tdShowHidePwd" valign="middle" style="padding-top: 8px;" runat="server">
                                                    <asp:ImageButton ID="imgShowHidePwd" runat="server" Height="25px" ImageUrl="~/Picture/ShowPwd.png" Style="cursor: pointer;" OnClientClick="return imgShowHidePwd_Click(this);" />
                                                </td>
                                            </tr>
                                            <tr style="display: none">
                                                <td>
                                                    <p>
                                                        <asp:Label ID="DatabaseLabel" runat="server" AssociatedControlID="rtbDatabase">Database:</asp:Label>
                                                        <telerik:RadTextBox ID="rtbDatabase" runat="server" Width="180px" Text="ACCDEV" ReadOnly="true"
                                                            Enabled="false" ClientEvents-OnKeyPress="OnKeyPress">
                                                        </telerik:RadTextBox>
                                                        <asp:RequiredFieldValidator ID="rfvDatabase" runat="server" ControlToValidate="rtbDatabase"
                                                            Display="Static" CssClass="failureNotification" ErrorMessage="Database name is required."
                                                            ToolTip="Database name is required." ValidationGroup="LoginUserValidationGroup">*</asp:RequiredFieldValidator>
                                                    </p>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left" style="height: 20px; padding-left: 61px" valign="middle">
                                                    <telerik:RadButton ID="rbLogin" runat="server" Text="Login" Width="80px" ValidationGroup="LoginUserValidationGroup" OnClientClicking="rbLogin_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="bottom" align="center">
                                                    <table>
                                                        <tr id="trCapsLock" runat="server" style="display: none;">
                                                            <td id="tdCapsLock" runat="server" align="right">
                                                                <asp:ImageButton ID="imgCapsLock" runat="server" Width="18px" Height="18px" ImageUrl="~/Picture/warning_red.png" OnClientClick="return false;" />
                                                            </td>
                                                            <td colspan="2" style="vertical-align: middle;">
                                                                <asp:Label ID="lblCapsLock" runat="server" ForeColor="Red"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr id="trHideCapsLock" runat="server">
                                                            <td align="center" colspan="2" style="height: 20px;">
                                                                <asp:Label ID="lblerror" runat="server" SkinID="clserror"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="height: 35px; padding-left: 5px" align="left" valign="top" colspan="2">
                                                    <p>
                                                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                                    </p>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
            </table>
        </div>
        <telerik:RadScriptBlock ID="rsbWelcomeScreen" runat="server">
            <script type="text/javascript">
                var browserWinHeight;
                var browserWinWidth;

                // To hide the caps lock ON warning in textbox
                if (document.msCapsLockWarningOff == false) {
                    document.msCapsLockWarningOff = true;
                }

                function OnKeyPress(sender, args) {
                    if (args.get_domEvent() != null) {
                        // when the keybord event is Enter key event             
                        if (args._keyCode == 13) {
                            document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                            document.getElementById('<%=imgShowHidePwd.ClientID %>').src = "Picture/ShowPwd.png";
                            $find("<%= rbLogin.ClientID %>").click();
                            args.set_cancel(true);
                        }
                    }

                    var label = "Caps lock is on";
                    var shifton = false;
                    var evtobj = window.event ? event : args;
                    if (evtobj.shiftKey) {
                        shifton = evtobj.shiftKey;
                    }
                    if ((args.get_keyCode() >= 97 && args.get_keyCode() <= 122 && shifton) || (args.get_keyCode() >= 65 && args.get_keyCode() <= 90 && !shifton)) {
                        document.getElementById("<%= trCapsLock.ClientID%>").style.display = "";
                        document.getElementById("<%= trHideCapsLock.ClientID%>").style.display = "none";
                        document.getElementById("<%= lblCapsLock.ClientID%>").innerHTML = label;
                        document.getElementById("<%= lblerror.ClientID%>").innerHTML = "";
                    }
                    else {
                        document.getElementById("<%= trCapsLock.ClientID%>").style.display = "none";
                        document.getElementById("<%= trHideCapsLock.ClientID%>").style.display = "";
                        document.getElementById("<%=lblCapsLock.ClientID%>").innerHTML = "";
                    }
                }
                function BrowserHeight() {
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                }

                function pageLoad() {
                    setTableHeight();
                }

                window.onresize = function () {
                    setTableHeight();
                };

                function setTableHeight() {
                    BrowserHeight();
                    document.getElementById("<%= tblAccountInfo.ClientID %>").style.height = browserWinHeight + "px";
                    document.getElementById("<%= tblAccountInfo.ClientID %>").style.verticalAlign = "middle";
                }

                // Poorna K added on 03-20-2020 
                function rtbPassword_OnKeyUp(sender, args) {
                    if ($find('<%= rtbPassword.ClientID%>').get_textBoxValue() == "") {
                        document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                        document.getElementById('<%= imgShowHidePwd.ClientID %>').src = "Picture/ShowPwd.png";
                        document.getElementById("<%= tdShowHidePwd.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdHide.ClientID%>").style.display = "";
                    }
                    else {
                        document.getElementById("<%= tdHide.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdShowHidePwd.ClientID%>").style.display = "";
                    }
                }

                function imgShowHidePwd_Click(sender, args) {
                    var ReplaceImg;
                    if (sender.src.match("ShowPwd")) {
                        document.getElementById("<%= rtbPassword.ClientID%>").type = 'text';
                        ReplaceImg = "Picture/HidePwd.png";
                        sender.src = ReplaceImg;
                        sender.title = "To Hide Password";
                    }
                    else {
                        document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                        ReplaceImg = "Picture/ShowPwd.png";
                        sender.src = ReplaceImg;
                        sender.title = "To Show Password";
                    }
                    return false;
                }

                function rbLogin_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("LoginUserValidationGroup")) {
                        args.set_cancel(true);
                        return false;
                    }
                    document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                    document.getElementById('<%=imgShowHidePwd.ClientID %>').src = "Picture/ShowPwd.png";
                }
            </script>
        </telerik:RadScriptBlock>
    </form>
</body>
</html>


