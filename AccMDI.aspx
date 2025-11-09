<%@ Page Language="VB" MasterPageFile="~/AccMaster.master" AutoEventWireup="false"
    CodeFile="AccMDI.aspx.vb" Inherits="AccMDI" Title="Accounting - Menus" %>

<%@ Register TagPrefix="telerik" Namespace="Telerik.Web.UI" Assembly="Telerik.Web.UI" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="Server">
    <telerik:RadAjaxLoadingPanel ID="ralpAccMenu" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramAccMenu" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rwmAccMenu">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rtsAccMDI" />
                    <telerik:AjaxUpdatedControl ControlID="rwmAccMenu" LoadingPanelID="ralpAccMenu" />
                    <telerik:AjaxUpdatedControl ControlID="rwmAccMenu" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <style>
        .rbDecorated {
            padding-left: 0px !important;
        }

        .RadWindow .rwControlButtons {
            width: auto !important;
        }

        input[type="radio"] {
            margin: 5px 2px 0px 5px;
        }

        .RadWindow .rwTitleRow em {
            padding: 3px 8px 0 2px;
            width: auto !important;
        }
    </style>
    <div id="MenuZone" runat="server">
        <telerik:RadMenu ID="rmAccounting" runat="server" Skin="Default" Width="100%" ClickToOpen="true"
            EnableRootItemScroll="True" OnClientItemClicking="CheckNewWindow" EnableRoundedCorners="true"
            OnClientMouseOver="OnClientMouseOver" OnClientItemOpening="OnClientItemOpening"
            EnableShadows="false" EnableTextHTMLEncoding="true" Style="z-index: 2147483640">
        </telerik:RadMenu>
        <div id="MainRestrictionZone" runat="server">
            <div id="RestrictionZone" class="restrictionZone">
                <!-- / -->
            </div>
        </div>
        <telerik:RadTabStrip OnClientTabSelected="OnClientTabSelected" ID="rtsAccMDI" ScrollChildren="true"
            ScrollButtonsPosition="Right" Width="98%" CssClass="taskbar" Orientation="HorizontalTop"
            runat="server">
            <Tabs>
                <telerik:RadTab IsBreak="true" Style="display: none;">
                </telerik:RadTab>
            </Tabs>
        </telerik:RadTabStrip>
    </div>
    <telerik:RadWindowManager ID="rwmAccMenu" runat="server" DestroyOnClose="True" ShowOnTopWhenMaximized="false"
        OnClientAutoSizeEnd="OnClientAutoSizeEnd" ShowContentDuringLoad="false" Left="1px"
        OnClientCommand="OnClientCommand" ReloadOnShow="false" EnableShadow="true" OnClientActivate="OnClientActivate"
        Behaviors="Resize, Minimize, Close, Maximize, Move, Reload" RestrictionZoneID="RestrictionZone"
        OnClientClose="OnClientClose" InitialBehaviors="Maximize">
    </telerik:RadWindowManager>
    <telerik:RadScriptBlock ID="rsbAccMDI" runat="server">
        <script type="text/javascript">
            var winList = new Array();
            var menuList = new Array();
            var count = 100;
            var gvar = 0;
            var manager = null;
            var tabStrip = null;
            var menu = null;
            var menuTabsItem = null, itemText;
            var closeFlag = "Y";
            var DefaultTrdxFlag = "";
            var ShowReportButton = "";

            function SessionExpireAlert(timeout) {
                var seconds = timeout;
                setInterval(function () {
                    seconds--;
                    if (seconds % 60 == 0) {
                        PageMethods.getSessionStatus(getSessionSuccess, getSessionFailure);
                        function getSessionSuccess(result) {
                            if (result == "True") {
                            }
                            else {
                                alert("Session Expired.");
                                redirectAutoLogout();
                                return;
                            }
                        }

                        function getSessionFailure(result) {
                            //                            alert("Problem in getting Session Expiration. Please contact Administrator");
                        }
                    }
                }, 1000);
            };

            function redirectAutoLogout() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.onbeforeunload = function () { };    // Reset onbeforeunload event before redirect
                window.location = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.ASPX";
            }

            function pageLoad() {
                //get a reference to the needed controls - 
                manager = $find("<%= rwmAccMenu.ClientID %>");
                ResizeWindow();
                tabStrip = $find("<%= rtsAccMDI.ClientID %>");
                menu = $find("<%= rmAccounting.ClientID %>");
            }

            function OnClientMouseOver(sender, eventArgs) {
                sender.set_clicked(false);
            }

            function ResizeWindow() {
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

            function OnClientItemOpening(sender, args) {
                if (closeFlag == "N") {
                    args.set_cancel(true);
                }
            }

            function CheckNewWindow(sender, args) {
                if (args.get_item().get_parent() == sender) { //When click the root Item of the menu
                    if (sender.get_openedItem() == null) {
                        //If the menu is not openend, open the menu
                        closeFlag = "Y";
                        sender.close(false);
                    }
                    else {
                        //If the menu is already opened, close the menu
                        closeFlag = "N";
                        sender.close(true);
                    }
                }

                $get("contentDiv").style.height = browserWinHeight - 52 + "px";

                var item = args.get_item();
                var itemUrl = item.get_value();
                itemText = item.get_text();
                item.close();

                args.set_cancel(true);
                if ((item.get_items().get_count() == 0)) {
                    if ((item.get_parent()._text != undefined) && (itemUrl != null)) {
                        if (itemText == "Cascade") {
                            manager.cascade();
                        }
                        else if (itemText == "Exit") {
                            manager.CloseAll();
                            window.location = itemUrl;
                        }
                        else {
                            // Disabled the menu item being selected and then closed the menu
                            var menuItem = new Telerik.Web.UI.RadMenuItem();
                            menuItem.set_selected(false);
                            setTimeout(function () { sender.close(true); }, 5);
                            if (manager.get_windows().length > 0) {
                                var dupFlag = "N";
                                for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                                    if (itemUrl == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                        dupFlag = "Y";
                                        if ("Payables/PrintChecks.aspx" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                            var oWnd = manager.get_windows()[winItem];
                                            oWnd.show();
                                            oWnd.Maximize();
                                            oWnd.setActive(true);
                                            break;
                                        }
                                        manager.get_windows()[winItem].show();
                                        manager.get_windows()[winItem].Maximize();
                                        manager.get_windows()[winItem].setActive(true);
                                        break;
                                    }
                                }
                                if (dupFlag == "N")
                                    openNewWindow(itemUrl, itemText, item);

                            }
                            else {
                                openNewWindow(itemUrl, itemText, item);
                            }
                        }
                    }
                }
                else {
                    item.open();
                }
            }


            //If MDI window already exists for the call, restore and show the MDI
            // Else create a new MDI window
            function openNewWindow(newUrl, newText, newItem) {
                var cond_flag = 0;


                // If MDI window not existing
                if (!cond_flag) {

                    var windowURL = newUrl;
                    if (newItem != null) {
                        if (newItem.get_attributes().getAttribute("default_to_trdx") == "Y") {   // for checking default_to_trdx is true or false 
                            newUrl = newUrl + "?DefaultToTrdx=Y"
                            DefaultTrdxFlag = "Y"
                        }
                        else {
                            newUrl = newUrl + "?DefaultToTrdx=N"
                            DefaultTrdxFlag = "N"
                        }
                    }

                    //Added by Karthika R on 07-Oct-2019 for PrintChecks page
                    // If we navigate to another page manually ,we need to set flag columns values and url
                    if (newItem == null) {
                        if (newUrl.split("?")[0] == "Payables/PrintChecks.aspx") {
                            ShowReportButton = "Y";
                            DefaultTrdxFlag = "Y";
                        }
                    }

                    var oWnd = radopen(newUrl, null);
                    var Duplicatetab = '';

                    winList[winList.length] = oWnd;
                    gvar = gvar + 1;
                    oWnd.set_title(newText);
                    if (newItem != null) {
                        if (newItem.get_attributes().getAttribute("rpt_sel_opt_flag") == "Y") {   // Added by Vijaya Vaishnavi for Show/hide Radio buttons 
                            ShowReportButton = "Y";
                            oWnd.add_show(OnClientShow)
                        }
                        else {
                            ShowReportButton = "N";
                        }
                    }
                    else {
                        oWnd.add_show(OnClientShow);
                    }

                    oWnd.set_visibleStatusbar(false);

                    document.getElementById("RestrictionZone").style.height = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) - 30 + "px";
                    oWnd.set_height(document.getElementById("RestrictionZone").style.height);
                    document.getElementById("<%=rtsAccMDI.ClientID %>").style.top = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) + 28 + "px";

                    oWnd.center();

                    // Add menu item in the menu list which would be removed when closing the MDI window
                    AddNewMenuItem(newText, newUrl);
                    tabStrip.trackChanges();

                    //create a new tab
                    var tab = new Telerik.Web.UI.RadTab();

                    //set the text of the tab
                    tab.set_text(newText);
                    // Added by Vijaya Vaishnavi J M on 01-16-2019
                    // set  the attributes for the tab (if we navigate from rpt_sel_opt_flag="N" to rpt_sel_opt_flag="Y")   
                    var attributes = tab.get_attributes();
                    attributes.setAttribute("default_to_trdx", DefaultTrdxFlag);
                    attributes.setAttribute("rpt_sel_opt_flag", ShowReportButton);
                    oWnd.correspondingTab = tab;

                    if (tabStrip.get_tabs().get_count() > 0) {

                        for (var tabitem = 0; tabitem < tabStrip.get_tabs().get_count(); tabitem++) {
                            if (newText == tabStrip.get_tabs().getItem(tabitem).get_text()) {
                                Duplicatetab = 'Y';
                                return false;
                            }
                            else {
                                Duplicatetab = 'N';
                            }
                        }

                        if (Duplicatetab = 'N') {
                            tabStrip.get_tabs().add(tab);
                        }
                    }
                    else {
                        tabStrip.get_tabs().add(tab);
                    }

                    //add the tab to the tabstrip

                    tabStrip.repaint();
                    tab.correspondingWnd = oWnd;
                    //tab.set_imageUrl(newItem.get_imageUrl());
                    tabStrip.commitChanges();

                    //Select this tab
                    tab.select();
                }
            }

            function OnClientCommand(sender, args) {
                //because we don't want to show the minimized RadWindow, we hide it after minimizing
                //and raise the _Maximized flag (used in OnClientTabSelected)
                if (args.get_commandName() == "Minimize") {
                    if (sender.isMaximized()) {
                        sender._Maximized = true;
                    }
                    sender.hide();
                    sender._toMinimize = true;
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(false);
                    }
                }

                else if (args.get_commandName() == "Maximize") {
                    ResizeWindow()

                    document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                    sender.set_width(document.getElementById("RestrictionZone").style.width);

                    sender.set_left(0 + "px");
                    sender.get_popupElement().style.zIndex = "0";
                    sender.repaint();
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(true);
                        tab.correspondingWnd.setActive(true);
                    }
                }
                else if (args.get_commandName() == "Reload") {
                    sender.set_title(itemText);
                }
                else if (args.get_commandName() == "Restore") {
                    ResizeWindow();
                    document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(true);
                        tab.correspondingWnd.setActive(true);
                    }
                }
            }

            function OnClientTabSelected(sender, args) {

                //get a reference to the corresponding window
                var win = args.get_tab().correspondingWnd;
                if (!win) return;
                win.show();
                win.Maximize();
                win.setActive(true);
                //if the window was maximized before client minimizes it, we need to restore
                //its maximized state              

            }

            function OnClientActivate(sender, args) {
                var tab = sender.correspondingTab;
                // Added by Vijaya Vaishnavi J M  on 01-16-2019
                if (tab != undefined) {    // get the attributes of the tab
                    DefaultTrdxFlag = tab.get_attributes().getAttribute("default_to_trdx");
                    ShowReportButton = tab.get_attributes().getAttribute("rpt_sel_opt_flag");
                }
                if (tab && !sender._toMinimize) {
                    tab.set_selected(true);
                }

                sender._toMinimize = false;
                //maximized RadWindows do not update their z-index OOB
                if (sender.isMaximized()) {
                    increaseZindex(sender);
                }

                if (menu.get_openedItem() != null) {
                    //If the menu is not openend, open the menu
                    closeFlag = "Y";
                    menu.get_openedItem().close(false);
                }
            }

            function increaseZindex(wnd) {
                var currZIndex = wnd.get_zindex();
                var zIndexToSet = Telerik.Web.UI.RadWindowUtils.get_newZindex(currZIndex);
                wnd.get_popupElement().style.zIndex = zIndexToSet;
            }


            //Removes menu item from the menu list, when closing the MDI window
            function OnClientClose(oWnd) {
                var mnuItem;
                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        if (winList[i].get_title() == oWnd.get_title()) {
                            mnuItem = i;
                        }
                    }
                }

                // Reorder the menu List and MDI window list after
                // removing the menu and MDI window from the lists
                reorder_menu(mnuItem);

                //remove the corresponding tab from the tabstrip
                var tab = oWnd.correspondingTab;

                if (tab) {
                    gvar = gvar - 1;
                    tabStrip.trackChanges();
                    tabStrip.get_tabs().remove(tab);
                    tabStrip.commitChanges();
                    if (tabStrip.get_tabs().get_count() == 1)
                        $get("contentDiv").style.height = browserWinHeight - 40 + "px";
                }
            }

            function AddNewMenuItem(itemText, itemValue) {
                var menuItem = new Telerik.Web.UI.RadMenuItem();
                var DuplicateFlag = '';
                menuItem.set_text(itemText);
                menuItem.set_value(itemValue);
                menu.trackChanges();

                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        if (winList[i].get_title() == itemText) {
                            menuList[i] = menuItem;
                        }
                    }
                }

                menu.commitChanges();
            }

            function OnClientAutoSizeEnd(oWnd) {

                var bounds = oWnd.getWindowBounds();

                var ht = bounds.height;
                var bt = bounds.width;
                var hx = bounds.x;
                var hy = bounds.y;

                if (ht > 600) {
                    oWnd.set_height(browserWinHeight + "px");
                    oWnd.set_width(browserWinWidth + "px");
                    oWnd.set_left(15 + "px");
                }

            }

            function reorder_menu(ord_num) {
                var istep;
                for (var i = ord_num; i < winList.length - 1; i++) {
                    istep = i + 1;
                    winList[i] = winList[istep];
                    menuList[i] = menuList[istep];
                }
                var n = winList.length - 1;
                winList[n] = null;
                menuList[n] = null;
            }

            window.onresize = function () {
                ResizeWindow()

                var menu = $find("<%= rmAccounting.ClientID %>");
                menu.repaint();

                document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                $get("contentDiv").style.height = browserWinHeight - 52 + "px";
                document.getElementById("RestrictionZone").style.height = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) - 30 + "px";
                document.getElementById("<%=rtsAccMDI.ClientID %>").style.top = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) + 28 + "px";

                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        winList[i].set_width(document.getElementById("RestrictionZone").style.width);
                        winList[i].set_height(document.getElementById("RestrictionZone").style.height);
                        winList[i].set_left(browserWinWidth / 4 + "px");
                    }
                }

            }

            //Vijaya Vaishnavi added for report conversion
            function OnClientShow(radWindow) {
                if (ShowReportButton == "Y") {
                    var RptTitleBar = radWindow.GetTitlebar();
                    var Rptparent = RptTitleBar.parentNode;
                    var RptoUL = Rptparent.getElementsByTagName('UL');
                    if ($telerik.findElement(RptoUL[0], "rbTelerik") != undefined) {
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                    }

                    var RptoLI = RptoUL[0].getElementsByTagName('LI');
                    var LIspace = document.createElement("LI");
                    var emspace = document.createElement("em");
                    emspace.setAttribute("style", "padding-right:30px");
                    LIspace.appendChild(emspace);
                    RptoUL[0].insertBefore(LIspace, RptoLI[0]);

                    var LIlegacy = document.createElement("LI");
                    var emLegacy = document.createElement("em");
                    emLegacy.innerText = "Legacy";
                    LIlegacy.appendChild(emLegacy);
                    RptoUL[0].insertBefore(LIlegacy, RptoLI[0]);

                    var LIradio = document.createElement("LI");
                    var LegacyRadiobtn = document.createElement("input");
                    LegacyRadiobtn.type = "radio";
                    LegacyRadiobtn.id = "rbLegacy";
                    LegacyRadiobtn.name = "Legacy";
                    LIradio.appendChild(LegacyRadiobtn);
                    LegacyRadiobtn.onclick = function () { TelerikRadiobtn.checked = false; };
                    RptoUL[0].insertBefore(LIradio, RptoLI[0]);


                    var LITelerik = document.createElement("LI");
                    var emTelerik = document.createElement("em");
                    emTelerik.innerText = "New Technology";
                    LITelerik.appendChild(emTelerik);
                    RptoUL[0].insertBefore(LITelerik, RptoLI[0]);

                    var LIradioTelerik = document.createElement("LI");
                    var TelerikRadiobtn = document.createElement("input");
                    TelerikRadiobtn.type = "radio";
                    TelerikRadiobtn.name = "New Technology";
                    TelerikRadiobtn.id = "rbTelerik";
                    if (DefaultTrdxFlag == "Y")
                        TelerikRadiobtn.checked = true;
                    else
                        LegacyRadiobtn.checked = true;

                    LIradioTelerik.appendChild(TelerikRadiobtn);
                    TelerikRadiobtn.onclick = function () { LegacyRadiobtn.checked = false; };
                    RptoUL[0].insertBefore(LIradioTelerik, RptoLI[0]);

                    var LIrunby = document.createElement("LI");
                    var emrunby = document.createElement("em");
                    emrunby.innerText = "Reports : ";
                    LIrunby.appendChild(emrunby);
                    RptoUL[0].insertBefore(LIrunby, RptoLI[0]);
                }
            }

            //Added by Karthika R on 07-Oct-2019 for PrintChecks page

            function CheckWindowOpen(itemUrl, parameter) {
                if (manager.get_windows().length > 0) {
                    for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                        if (itemUrl.split("?")[0].toUpperCase() == manager.get_windows()[winItem].get_navigateUrl().split("?")[0].toUpperCase()) {
                            if (itemUrl.split("?")[0] == "Payables/PrintChecks.aspx") {
                                var oWnd = manager.get_windows()[winItem];
                                oWnd.set_navigateUrl(itemUrl);
                                oWnd.show();
                                oWnd.get_contentFrame().contentWindow.RefreshPrintChk(parameter);
                                oWnd.Maximize();
                                oWnd.setActive(true);
                                return "already_exist";

                            }
                            else {
                                manager.get_windows()[winItem].close();
                                return "already_exist";
                            }
                        }
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
</asp:Content>
