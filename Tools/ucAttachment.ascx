<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAttachment.ascx.vb"
    Inherits="ucAttachment" %>
<link href="../Styles/Accounting_CommonStyles.css" rel="Stylesheet" type="text/css" />
<telerik:RadScriptBlock ID="rsbAttachment" runat="server">
    <script type="text/javascript">

        function rwAttachment_OnClientShow(sender, args) {
            rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
        }

        function rcbAttType_OnClientSelectedIndexChanged(sender, eventArgs) {
            var lblAttTypeDescItem = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            $find(sender.get_id().replace("rcbAttType", "rtbAttTypeDesc")).set_value(lblAttTypeDescItem);
        }

        function Delete_OnClientClick(att_desc) {
            if (confirm("Are you sure you want to delete the  Attachment - " + att_desc + " ?")) {
                $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
                return true;
            }
            else {
                return false;
            }
        }

        function rwAttachment_OnClientClose(sender, eventArgs) {
            var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
            document.getElementById("<%=hfBilID.ClientID %>").value = "";

            if (rgAttachment != null) {
                rgAttachment.set_dataSource(new Array());
                rgAttachment.dataBind();
                $find("<%=rwAttachment.ClientID%>").Close();
            }

        }

        function rgAttachment_GridCreated(sender, args) {
            $find("<%= ralpAttach.ClientID %>").hide("<%= rgAttachment.ClientID %>")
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
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 250;
            var rwAttachment = $find("<%=rwAttachment.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }

            if (rwAttachment != null) {
                rwAttachment.set_height(document.getElementById("<%= tblAttachments.ClientID %>").clientHeight + 100 + "px");
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rgAttachment_OnCommand(sender, args) {
            $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        function PerformInsert_OnClientClick(sender) {
            if (Page_ClientValidate("ValidateAttchmt") == false) {
                Page_BlockSubmit = false;
                return false;
            }
            else {
                $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
                return true;
            }
        }

        function insCancel_OnClientClick(sender) {
            $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        //To validate the radupload
        function validateRadUpload(source, e) {
            e.IsValid = false;
            var ruAttachment = source.id.split("cvAttachment")[0] + "ruAttachment";
            var upload = $find(ruAttachment);
            e.IsValid = upload.getUploadedFiles().length != 0;
        }

        function ruAttachment_OnClientFileUploadFailed(sender, args) {
            alert("Problem while uploading. Please contact Administrator");
        }

        function ibViewAttachment_OnClientClick(attID) {
            document.getElementById("<%=hfAttID.ClientID %>").value = attID;
            document.getElementById("<%= btnViewAttach.ClientID %>").click();
            return false;
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function imgRefresh_OnClientClick(sender) {
            $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        function imgAddAttachment_OnClientClick(sender) {
            $find("<%= ralpAttach.ClientID %>").show("<%= rgAttachment.ClientID %>");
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
    </script>
</telerik:RadScriptBlock>
<div id="divAttachmt" runat="server" class="AttchmtrestrictionZone">
    <table runat="server" cellpadding="0" cellspacing="0" width="100%">
        <tr>
            <td>
                <table id="tblAttach" runat="server" cellpadding="0" cellspacing="0" width="100%">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfBilID" runat="server" />
                            <asp:HiddenField ID="hfInvNum" runat="server" />
                            <telerik:RadWindow ID="rwAttachment" Behaviors="Move, Close" OnClientClose="rwAttachment_OnClientClose"
                                Title="Attachments" Modal="true" VisibleStatusbar="false" Width="900px" runat="server"
                                OnClientShow="rwAttachment_OnClientShow" RestrictionZoneID="divAttachmt" EnableViewState="false"
                                KeepInScreenBounds="true">
                                <ContentTemplate>
                                    <asp:UpdatePanel ID="upAttach" runat="server" UpdateMode="Conditional">
                                        <ContentTemplate>
                                            <table id="tblAttachments" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                                <tr>
                                                    <td>
                                                        <table id="tblAttachmtHdr" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                                            <tr id="trBills" runat="server">
                                                                <td style="padding-top: 5px; padding-left: 20px">
                                                                    <asp:Label ID="lblBills" runat="server" Text="Bills:"></asp:Label>
                                                                    <asp:Label ID="lblBillsValue" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                        <table id="tblAttachmtDtl" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                            style="padding-top: 3px">
                                                            <tr>
                                                                <td style="padding-top: 5px; padding-left: 15px; padding-right: 15px">
                                                                    <table id="tblAttachmt" runat="server" cellpadding="0" cellspacing="0">
                                                                        <tr>
                                                                            <td>
                                                                                <telerik:RadGrid ID="rgAttachment" runat="server" Width="100%" AutoGenerateColumns="false"
                                                                                    AllowPaging="false" GridLines="None" AllowSorting="true" PageSize="1">
                                                                                    <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="ValidateAttchmt"
                                                                                        EnableModelValidation="true" />
                                                                                    <ClientSettings>
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                        <ClientEvents OnGridCreated="rgAttachment_GridCreated" OnCommand="rgAttachment_OnCommand" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                                        EditMode="EditForms" Width="100%" DataKeyNames="att_id,att_typ_id" ClientDataKeyNames="att_id,att_typ_id">
                                                                                        <CommandItemSettings AddNewRecordText="Add Attachment" />
                                                                                        <CommandItemTemplate>
                                                                                            <table width="100%">
                                                                                                <tr>
                                                                                                    <td style="width: 20px;">
                                                                                                        <asp:ImageButton ID="imgAddAttachment" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                            ToolTip="Add Attachment" CommandName="InitInsert" OnClientClick="return imgAddAttachment_OnClientClick(this)" />
                                                                                                    </td>
                                                                                                    <td style="white-space: nowrap;">
                                                                                                        <asp:LinkButton ID="lnkAddAttachment" runat="server" Text="Add Attachment" CommandName="InitInsert"
                                                                                                            OnClientClick="return imgAddAttachment_OnClientClick(this)">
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
                                                                                            <telerik:GridBoundColumn DataField="att_typ_code" HeaderText="Type" SortExpression="att_typ_code">
                                                                                                <HeaderStyle Width="15%" Wrap="false" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Font-Bold="true" />
                                                                                                <ItemStyle Width="15%" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="creation_date" HeaderText="Date" SortExpression="creation_date">
                                                                                                <HeaderStyle Wrap="false" Width="15%" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Font-Bold="true" />
                                                                                                <ItemStyle Wrap="true" Width="15%" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" SortExpression="created_by">
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="15%" />
                                                                                                <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="15%" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="description" HeaderText="Description" SortExpression="description">
                                                                                                <HeaderStyle Wrap="false" Width="30%" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Font-Bold="true" />
                                                                                                <ItemStyle Wrap="false" Width="30%" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="context" HeaderText="Context" SortExpression="context">
                                                                                                <HeaderStyle Wrap="false" VerticalAlign="Top" Width="10%" HorizontalAlign="Center"
                                                                                                    Font-Bold="true" />
                                                                                                <ItemStyle Wrap="false" Width="10%" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridTemplateColumn UniqueName="ViewAttach">
                                                                                                <ItemTemplate>
                                                                                                    <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                                                        Width="18px" Height="18px" />
                                                                                                </ItemTemplate>
                                                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                                                                                <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="6%" />
                                                                                            </telerik:GridTemplateColumn>
                                                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AttachmtDeleteColumn"
                                                                                                Text="Delete" ConfirmTextFormatString="Are you sure you want to delete - {0}?"
                                                                                                ConfirmTextFields="description">
                                                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                            </telerik:GridButtonColumn>
                                                                                        </Columns>
                                                                                        <EditFormSettings EditFormType="Template">
                                                                                            <FormTableItemStyle Wrap="False"></FormTableItemStyle>
                                                                                            <FormMainTableStyle GridLines="None" CellSpacing="0" Width="100%" />
                                                                                            <FormTableStyle CellSpacing="0" Width="100%" />
                                                                                            <FormTableAlternatingItemStyle Wrap="False"></FormTableAlternatingItemStyle>
                                                                                            <FormStyle Width="100%"></FormStyle>
                                                                                            <EditColumn UpdateText="Update record" UniqueName="SaveCancel" CancelText="Cancel edit"
                                                                                                ButtonType="ImageButton">
                                                                                            </EditColumn>
                                                                                            <FormTableButtonRowStyle HorizontalAlign="Center"></FormTableButtonRowStyle>
                                                                                            <FormTemplate>
                                                                                                <table id="tblAttachmtDetails" runat="server" style="padding-top: 2px; width: 680px; vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                                                                                    <tr>
                                                                                                        <td valign="top" style="padding-left: 0px;">
                                                                                                            <table width="680px" style="vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-top: 2px; padding-left: 3px;">
                                                                                                                        <asp:Label ID="lblAttType" runat="server" Text="Type"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td valign="top" style="padding-top: 2px;">
                                                                                                                        <telerik:RadComboBox ID="rcbAttType" runat="server" AppendDataBoundItems="true" Width="200px"
                                                                                                                            AutoPostBack="false" HighlightTemplatedItems="true" DataSourceID="sdsAttachmtType"
                                                                                                                            MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbAttType_OnClientSelectedIndexChanged"
                                                                                                                            DropDownWidth="550px" DataTextField="att_typ_code" DataValueField="att_typ_id"
                                                                                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                                                                            EmptyMessage="Select" SelectedValue='<%# Eval("att_typ_id")%>'>
                                                                                                                            <HeaderTemplate>
                                                                                                                                <table width="450px">
                                                                                                                                    <tr>
                                                                                                                                        <td align="left" style="width: 100px;">
                                                                                                                                            <asp:Label ID="lblAttTypeCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                                                                                        </td>
                                                                                                                                        <td align="left" style="width: 350px;">
                                                                                                                                            <asp:Label ID="lblAttTypeDescHdr" runat="server" Text="Description">
                                                                                                                                            </asp:Label>
                                                                                                                                        </td>
                                                                                                                                    </tr>
                                                                                                                                </table>
                                                                                                                            </HeaderTemplate>
                                                                                                                            <ItemTemplate>
                                                                                                                                <table width="425px">
                                                                                                                                    <tr>
                                                                                                                                        <td align="left" style="width: 100px;">
                                                                                                                                            <asp:Label ID="lblAttTypeCodeItem" runat="server" Text='<%#Eval("att_typ_code")%>'
                                                                                                                                                SkinID="NoBold"></asp:Label>
                                                                                                                                        </td>
                                                                                                                                        <td align="left" style="width: 325px;">
                                                                                                                                            <asp:Label ID="lblAttTypeDescItem" runat="server" Text='<%#Eval("description")%>'
                                                                                                                                                SkinID="NoBold">
                                                                                                                                            </asp:Label>
                                                                                                                                        </td>
                                                                                                                                    </tr>
                                                                                                                                </table>
                                                                                                                            </ItemTemplate>
                                                                                                                        </telerik:RadComboBox>
                                                                                                                        <asp:Label ID="lblAttImpCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                                                        <telerik:RadTextBox ID="rtbAttTypeDesc" runat="server" Width="350px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                                                                        </telerik:RadTextBox>
                                                                                                                        <br />
                                                                                                                        <asp:RequiredFieldValidator ID="rfvAttType" runat="server" ControlToValidate="rcbAttType"
                                                                                                                            ForeColor="Red" ValidationGroup="ValidateAttchmt" ErrorMessage="Please select Attachment Type"
                                                                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-left: 2px">
                                                                                                                        <asp:Label ID="lblDesc" runat="server" Text="Desc"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <telerik:RadTextBox ID="rtbAttDesc" runat="server" MaxLength="60" Width="562px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                                                            Text='<%#Eval("description")%>'>
                                                                                                                        </telerik:RadTextBox>
                                                                                                                        <asp:Label ID="lblAttImpDes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                                                        <br />
                                                                                                                        <asp:RequiredFieldValidator ID="rfvAttDesc" runat="server" ControlToValidate="rtbAttDesc"
                                                                                                                            ForeColor="Red" ValidationGroup="ValidateAttchmt" ErrorMessage="Please enter Description"
                                                                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-left: 3px">
                                                                                                                        <asp:Label ID="lblFileName" runat="server" Text="Filename" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed"
                                                                                                                            MaxFileInputsCount="1" Style="background: none;" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                                                        </telerik:RadAsyncUpload>
                                                                                                                        <asp:CustomValidator ID="cvAttachment" runat="server" ClientValidationFunction="validateRadUpload"
                                                                                                                            Display="Dynamic" ErrorMessage="Please Upload the Attachment" ForeColor="Red"
                                                                                                                            ValidationGroup="ValidateAttchmt" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                                                        </asp:CustomValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td align="center" style="padding-top: 5px; padding-left: 0px" colspan="2">
                                                                                                                        <asp:ImageButton ID="PerformInsert" runat="server" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                                                                            ImageUrl="~/Picture/update.GIF" ValidationGroup="ValidateAttchmt" OnClientClick="return PerformInsert_OnClientClick(this)"
                                                                                                                            ToolTip="Save" CausesValidation="true" />
                                                                                                                        <asp:ImageButton ID="insCancel" ImageUrl="~/Picture/cancel.GIF" CommandName='Cancel'
                                                                                                                            OnClientClick="return insCancel_OnClientClick(this)" ToolTip="Cancel" runat="server" />
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                            </table>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </FormTemplate>
                                                                                        </EditFormSettings>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:SqlDataSource ID="sdsAttachment" runat="server" ProviderName="Oracle.DataAccess.Client"
                                                SelectCommand="SELECT 
    att.att_id
    , att.att_typ_id
    , at.att_typ_code
    , att.description   
    , TO_CHAR(att.creation_date,'MM/DD/YYYY') creation_date  
    , att.created_by 
    , 'BILL' context    
FROM 
    attachments att  
    JOIN attachment_types at ON (at.att_typ_id = att.att_typ_id)  
WHERE 
    att.bil_id=:P_BIL_ID
ORDER BY
    att.creation_date DESC, at.att_typ_code">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfBilID" PropertyName="value" DbType="Int32" Name="P_BIL_ID" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsAttachmtType" runat="server" ProviderName="Oracle.DataAccess.Client"
                                                SelectCommand="SELECT 
           att_typ_id
           , att_typ_code
           , description
        from
              attachment_types
         ORDER BY
               att_typ_code"></asp:SqlDataSource>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
                                    <asp:Button ID="btnViewAttach" runat="server" Text="View Attach" OnClick="btnViewAttach_Click"
                                        Style="display: none;" />
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfAttID" runat="server" />
            </td>
        </tr>
    </table>
</div>
<telerik:RadAjaxLoadingPanel ID="ralpAttach" runat="server">
</telerik:RadAjaxLoadingPanel>
