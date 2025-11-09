<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucHotKeys.ascx.vb" Inherits="Tools_ucHotKeys" %>
<telerik:RadScriptBlock ID="rsbHotKeys" runat="server">
    <script type="text/javascript">

        function ShowHideHotKeys(F2Key, F3Key, F4Key, F6Key, PrevTab, NextField, Save) {
            if (F2Key == 'Y')
                document.getElementById("<%=F2Key.ClientID%>").style.display = "";
            else
                document.getElementById("<%=F2Key.ClientID%>").style.display = "none";

            if (F3Key == 'Y')
                document.getElementById("<%=F3Key.ClientID%>").style.display = "";
            else
                document.getElementById("<%=F3Key.ClientID%>").style.display = "none";

            if (F4Key == 'Y')
                document.getElementById("<%=F4Key.ClientID%>").style.display = "";
            else
                document.getElementById("<%=F4Key.ClientID%>").style.display = "none";

            if (F6Key == 'Y')
                document.getElementById("<%=F6Key.ClientID%>").style.display = "";
            else
                document.getElementById("<%=F6Key.ClientID%>").style.display = "none";

            if (PrevTab == 'Y')
                document.getElementById("<%=PrevTab.ClientID%>").style.display = "";
            else
                document.getElementById("<%=PrevTab.ClientID%>").style.display = "none";

            if (NextField == 'Y')
                document.getElementById("<%=NextField.ClientID%>").style.display = "";
            else
                document.getElementById("<%=NextField.ClientID%>").style.display = "none";

            if (Save == 'Y')
                document.getElementById("<%=Save.ClientID%>").style.display = "";
            else
                document.getElementById("<%=Save.ClientID%>").style.display = "none";
        }      
     
    </script>
</telerik:RadScriptBlock>
<table>
    <tr>
        <td>
            <telerik:RadToolTip ID="rtHotKey" runat="server" Font-Bold="false" RelativeTo="Element"
                IsClientID="true" HideEvent="LeaveToolTip" Position="BottomLeft" Animation="None"
                AutoTooltipify="true">
                <table>
                    <tr id="F2Key" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgF2Key" runat="server" ImageUrl="~/Picture/F2Key.jpg" />
                        </td>
                        <td valign="middle">
                            <asp:Label ID="lblF2Key" runat="server" Text=" - Next Tab"></asp:Label>
                        </td>
                    </tr>
                    <tr id="F3Key" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgF3Key" runat="server" ImageUrl="~/Picture/F3key.jpg" />
                        </td>
                        <td valign="middle">
                            <asp:Label ID="lblF3Key" runat="server" Text=" - Copy Field"></asp:Label>
                        </td>
                    </tr>
                    <tr id="F4Key" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgF4Key" runat="server" ImageUrl="~/Picture/F4Key.jpg" />
                        </td>
                        <td>
                            <asp:Label ID="lblF4Key" runat="server" Text=" - Copy Row"></asp:Label>
                        </td>
                    </tr>
                    <tr id="F6Key" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgF6Key" runat="server" ImageUrl="~/Picture/F6Key.jpg" />
                        </td>
                        <td>
                            <asp:Label ID="lblF6Key" runat="server" Text=" - Add New Record"></asp:Label>
                        </td>
                    </tr>
                    <tr id="NextField" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgNextField" runat="server" ImageUrl="~/Picture/TabKey.jpg" />
                        </td>
                        <td>
                            <asp:Label ID="lblNextField" runat="server" Text=" - Next Field"></asp:Label>
                        </td>
                    </tr>
                    <tr id="PrevTab" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgPrevTab" runat="server" ImageUrl="~/Picture/Shift_F2_Key.png" />
                        </td>
                        <td>
                            <asp:Label ID="lblPrevTab" runat="server" Text=" - Previous Tab "></asp:Label>
                        </td>
                    </tr>
                    <tr id="Save" runat="server" style="display: none">
                        <td>
                            <asp:Image ID="imgSave" runat="server" ImageUrl="~/Picture/Contrl_S_Key.jpg" />
                        </td>
                        <td>
                            <asp:Label ID="lblSave" runat="server" Text=" - Save"></asp:Label>
                        </td>
                    </tr>
                </table>
            </telerik:RadToolTip>
        </td>
    </tr>
</table>
