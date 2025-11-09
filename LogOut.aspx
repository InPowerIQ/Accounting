<%@ Page Language="VB" AutoEventWireup="false" CodeFile="LogOut.aspx.vb" Inherits="LogOut" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <div style="z-index: 101; left: 224px; width: 440px; position: absolute; top: 200px;
        height: 56px">
        <table runat="server" style="border-style: ridge; border-width: 1px; border-color: Aqua;">
            <tr>
                <td class="clsColHead" colspan="2" style="width: 100%">
                    <asp:Label ID="lblAlert" runat="server"></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
