WIM_Options_CurrentSwatch = nil;
WIM_Options_AlreadyShown = false;

-- Colour swatches on the Tabs page -> { tab state, colour key } inside WIM_Data.tabs.colors
WIM_Options_TabSwatches = {
	WIM_OptionsTabbedFrameTabsActiveBg     = { "active", "bg" },
	WIM_OptionsTabbedFrameTabsActiveBorder = { "active", "border" },
	WIM_OptionsTabbedFrameTabsActiveText   = { "active", "text" },
	WIM_OptionsTabbedFrameTabsUnreadBg     = { "unread", "bg" },
	WIM_OptionsTabbedFrameTabsUnreadBorder = { "unread", "border" },
	WIM_OptionsTabbedFrameTabsUnreadText   = { "unread", "text" },
	WIM_OptionsTabbedFrameTabsUnreadFlash  = { "unread", "flash" },
	WIM_OptionsTabbedFrameTabsNormalBg     = { "normal", "bg" },
	WIM_OptionsTabbedFrameTabsNormalBorder = { "normal", "border" },
	WIM_OptionsTabbedFrameTabsNormalText   = { "normal", "text" },
};

WIM_Alias_Selected = "";
WIM_Filter_Selected = "";
WIM_History_Selected = "";

function WIM_Options_OnShow()
	local tRGB;
	
	WIM_OptionsEnableWIM:SetChecked(WIM_Data.enableWIM);
	
	--[ Initialize Minimap Icon Frame 
		WIM_OptionsMiniMapIconPosition:SetValue(WIM_Data.iconPosition);
		WIM_OptionsMiniMapIconPositionTitle:SetText(WIM_L_ICONPOSIT);
		WIM_OptionsMiniMapEnabled:SetChecked(WIM_Data.showMiniMap);
		WIM_OptionsMiniMapFreeMoving:SetChecked(WIM_Data.miniFreeMoving.enabled);
	
	--[ Initialize Display Settings Frame 
		--[Swatches
		WIM_Options_CurrentSwatch = "WIM_OptionsDisplayIncomingWisp";
		tRGB = WIM_Data.displayColors.wispIn;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_Options_CurrentSwatch = "WIM_OptionsDisplayOutgoingWisp";
		tRGB = WIM_Data.displayColors.wispOut;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_Options_CurrentSwatch = "WIM_OptionsDisplaySystemMessage";
		tRGB = WIM_Data.displayColors.sysMsg;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_Options_CurrentSwatch = "WIM_OptionsDisplayErrorMessage";
		tRGB = WIM_Data.displayColors.errorMsg;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_Options_CurrentSwatch = "WIM_OptionsDisplayWebAddress";
		tRGB = WIM_Data.displayColors.webAddress;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_OptionsDisplayShowTimeStamps:SetChecked(WIM_Data.showTimeStamps);
		WIM_OptionsDisplayShowDate:SetChecked(WIM_Data.showDate);
		WIM_OptionsDisplayShowDateOnlyOld:SetChecked(WIM_Data.dateOnlyOld);
		WIM_Options_ShowDateUpdateEnabled();
		WIM_OptionsDisplayShowShortcutBar:SetChecked(WIM_Data.showShortcutBar);
		--[Character Info
		WIM_OptionsDisplayShowCharacterInfo:SetChecked(WIM_Data.characterInfo.show);
		WIM_OptionsDisplayShowCharacterInfoClassIcon:SetChecked(WIM_Data.characterInfo.classIcon);
		WIM_OptionsDisplayShowCharacterInfoClassColor:SetChecked(WIM_Data.characterInfo.classColor);
		WIM_OptionsDisplayShowCharacterInfoDetails:SetChecked(WIM_Data.characterInfo.details);
		
		--[Sliders
		WIM_OptionsDisplayFontSize:SetValue(WIM_Data.fontSize);
		WIM_OptionsDisplayFontSizeTitle:SetText(WIM_L_FONTSIZE);
		WIM_OptionsDisplayWindowSize:SetValue(WIM_Data.windowSize * 100);
		WIM_OptionsDisplayWindowSizeTitle:SetText(WIM_L_WINDOWSIZEPERC);
		WIM_OptionsDisplayWindowAlpha:SetValue(WIM_Data.windowAlpha * 100);
		WIM_OptionsDisplayWindowAlphaTitle:SetText(WIM_L_TRANSPARENCYPERC);
	--[ Initialize General Settings
		WIM_OptionsTabbedFrameGeneralKeepFocus:SetChecked(WIM_Data.keepFocus);
		WIM_OptionsTabbedFrameGeneralKeepFocusRested:SetChecked(WIM_Data.keepFocusRested);
		WIM_Options_KeepFocusClicked();
		WIM_OptionsTabbedFrameGeneralAutoFocus:SetChecked(WIM_Data.autoFocus);
		WIM_OptionsTabbedFrameGeneralShowToolTips:SetChecked(WIM_Data.showToolTips);
		WIM_OptionsTabbedFrameGeneralSupress:SetChecked(WIM_Data.supressWisps);
		WIM_OptionsTabbedFrameGeneralPopNew:SetChecked(WIM_Data.popNew);
		WIM_OptionsTabbedFrameGeneralPopUpdate:SetChecked(WIM_Data.popUpdate);
		WIM_Options_PopNewClicked();
		WIM_OptionsTabbedFrameGeneralPlaySoundWisp:SetChecked(WIM_Data.playSoundWisp);
		WIM_OptionsTabbedFrameGeneralSortOrderAlpha:SetChecked(WIM_Data.sortAlpha);
		WIM_OptionsTabbedFrameGeneralPopCombat:SetChecked(WIM_Data.popCombat);
		WIM_OptionsTabbedFrameGeneralPopOnSend:SetChecked(WIM_Data.popOnSend);
		WIM_OptionsTabbedFrameGeneralShowAFK:SetChecked(WIM_Data.showAFK);
		WIM_OptionsTabbedFrameGeneralUseEscape:SetChecked(WIM_Data.useEscape);
		WIM_OptionsTabbedFrameGeneralInterceptSlashWisp:SetChecked(WIM_Data.hookWispParse);
		WIM_OptionsTabbedFrameGeneralBlockLowLevel:SetChecked(WIM_Data.blockLowLevel);
		WIM_OptionsTabbedFrameGeneralCloseSurpriseMe:SetChecked(WIM_Data.closeOnSurpriseMe);
		WIM_OptionsTabbedFrameGeneralCloseKeepTyped:SetChecked(WIM_Data.closeKeepTyped);
		
	--[ Window Settings
		WIM_OptionsTabbedFrameWindowWindowWidthTitle:SetText(WIM_L_WINDOWWIDTH);
		WIM_OptionsTabbedFrameWindowWindowWidth:SetValue(WIM_Data.winSize.width);
		WIM_OptionsTabbedFrameWindowWindowHeightTitle:SetText(WIM_L_WINDOWHEIGHT);
		WIM_OptionsTabbedFrameWindowWindowHeight:SetValue(WIM_Data.winSize.height);
		WIM_OptionsTabbedFrameWindowWindowCascade:SetChecked(WIM_Data.winCascade.enabled);
		
	--[ Filter Settings
		WIM_OptionsTabbedFrameFilterAliasEnabled:SetChecked(WIM_Data.enableAlias);
		WIM_OptionsTabbedFrameFilterFilteringEnabled:SetChecked(WIM_Data.enableFilter);
		WIM_OptionsTabbedFrameFilterAliasShowAsComment:SetChecked(WIM_Data.aliasAsComment);
		
	--[ History
		WIM_OptionsTabbedFrameHistoryEnabled:SetChecked(WIM_Data.enableHistory);
		WIM_OptionsTabbedFrameHistoryRecordEveryone:SetChecked(WIM_Data.historySettings.recordEveryone);
		WIM_OptionsTabbedFrameHistoryRecordFriends:SetChecked(WIM_Data.historySettings.recordFriends);
		WIM_OptionsTabbedFrameHistoryRecordGuild:SetChecked(WIM_Data.historySettings.recordGuild);
		WIM_Options_HistoryRecordEveryoneClicked();
		WIM_Options_CurrentSwatch = "WIM_OptionsTabbedFrameHistoryColorIn";
		tRGB = WIM_Data.historySettings.colorIn;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_Options_CurrentSwatch = "WIM_OptionsTabbedFrameHistoryColorOut";
		tRGB = WIM_Data.historySettings.colorOut;
		WIM_Options_UpdateSwatchColor(tRGB.r, tRGB.g, tRGB.b);
		WIM_OptionsTabbedFrameHistoryShowInMessage:SetChecked(WIM_Data.historySettings.popWin.enabled);
		WIM_OptionsTabbedFrameHistorySetMaxToStore:SetChecked(WIM_Data.historySettings.maxMsg.enabled);
		WIM_OptionsTabbedFrameHistorySetAutoDelete:SetChecked(WIM_Data.historySettings.autoDelete.enabled);
	--[ Tabs
		WIM_Options_TabsInit();
		WIM_Options_TabsSkinForPfUI();

	--[ Other
		
		WIM_Options_ShowShortcutBarClicked();
		WIM_HistoryScrollBar_Update();
		
	if(not WIM_Options_AlreadyShown) then
		WIM_Options_General_Click();
		WIM_Options_AlreadyShown = true;
	end
end


function WIM_Options_ShowMiniMapClick()
	if(WIM_OptionsMiniMapEnabled:GetChecked()) then
		WIM_Data.showMiniMap = true;
		if(WIM_Data.miniFreeMoving.enabled) then
			WIM_IconFrame:SetPoint("TOPLEFT", "UIParent", "BOTTOMLEFT",WIM_Data.miniFreeMoving.left,WIM_Data.miniFreeMoving.top);
			WIM_IconFrame:Show();
			return;
		end
	else
		WIM_Data.showMiniMap = false;
	end
	WIM_Icon_UpdatePosition();
end

function WIM_Options_OpenColorPicker(button)
	CloseMenus();
	WIM_Options_CurrentSwatch = button:GetName();
	ColorPickerFrame.hasOpacity = false;
	ColorPickerFrame.func = WIM_Options_ColorPickerChanged;
	ColorPickerFrame:SetColorRGB(button.r, button.g, button.b);
	ColorPickerFrame.previousValues = {button.r, button.g, button.b};
	ColorPickerFrame.cancelFunc = WIM_Options_ColorPickerCanceled;
	ColorPickerFrame:SetFrameStrata("DIALOG");
	ColorPickerFrame:Show();
end

function WIM_Options_ColorPickerChanged()
	local r,g,b = ColorPickerFrame:GetColorRGB();
	WIM_Options_UpdateSwatchColor(r,g,b);
end

function WIM_Options_ColorPickerCanceled(prevvals)
	local r,g,b = unpack(prevvals)
	WIM_Options_UpdateSwatchColor(r,g,b);
end


function WIM_Options_UpdateSwatchColor(r,g,b)
	if(WIM_Options_CurrentSwatch == "WIM_OptionsDisplayIncomingWisp") then
		WIM_Data.displayColors.wispIn.r = r;
		WIM_Data.displayColors.wispIn.g = g;
		WIM_Data.displayColors.wispIn.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsDisplayOutgoingWisp") then
		WIM_Data.displayColors.wispOut.r = r;
		WIM_Data.displayColors.wispOut.g = g;
		WIM_Data.displayColors.wispOut.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsDisplaySystemMessage") then
		WIM_Data.displayColors.sysMsg.r = r;
		WIM_Data.displayColors.sysMsg.g = g;
		WIM_Data.displayColors.sysMsg.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsDisplayErrorMessage") then
		WIM_Data.displayColors.errorMsg.r = r;
		WIM_Data.displayColors.errorMsg.g = g;
		WIM_Data.displayColors.errorMsg.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsDisplayWebAddress") then
		WIM_Data.displayColors.webAddress.r = r;
		WIM_Data.displayColors.webAddress.g = g;
		WIM_Data.displayColors.webAddress.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsTabbedFrameHistoryColorIn") then
		WIM_Data.historySettings.colorIn.r = r;
		WIM_Data.historySettings.colorIn.g = g;
		WIM_Data.historySettings.colorIn.b = b;
	elseif(WIM_Options_CurrentSwatch == "WIM_OptionsTabbedFrameHistoryColorOut") then
		WIM_Data.historySettings.colorOut.r = r;
		WIM_Data.historySettings.colorOut.g = g;
		WIM_Data.historySettings.colorOut.b = b;
	elseif(WIM_Options_TabSwatches[WIM_Options_CurrentSwatch]) then
		local map = WIM_Options_TabSwatches[WIM_Options_CurrentSwatch];
		local c = WIM_TabSettings().colors[map[1]][map[2]];
		c.r = r;
		c.g = g;
		c.b = b;
	end

	getglobal(WIM_Options_CurrentSwatch).r = r;
	getglobal(WIM_Options_CurrentSwatch).g = g;
	getglobal(WIM_Options_CurrentSwatch).b = b;
	getglobal(WIM_Options_CurrentSwatch.."_ColorSwatchNormalTexture"):SetVertexColor(r,g,b);

	-- live preview on the tab strip
	if(WIM_Options_TabSwatches[WIM_Options_CurrentSwatch]) then
		WIM_TabsUpdate();
	end
end

function WIM_Options_General_Click()
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab5);
	WIM_OptionsTabbedFrameTabs:Hide();
	PanelTemplates_SelectTab(WIM_OptionsOptionTab1);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab2);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab3);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab4);
	WIM_OptionsTabbedFrameGeneral:Show();
	WIM_OptionsTabbedFrameWindow:Hide();
	WIM_OptionsTabbedFrameFilter:Hide();
	WIM_OptionsTabbedFrameHistory:Hide();
	WIM_Options_GeneralScroll:Show();
end

function WIM_Options_Windows_Click()
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab5);
	WIM_OptionsTabbedFrameTabs:Hide();
	PanelTemplates_SelectTab(WIM_OptionsOptionTab2);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab1);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab3);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab4);
	WIM_OptionsTabbedFrameGeneral:Hide();
	WIM_OptionsTabbedFrameFilter:Hide();
	WIM_OptionsTabbedFrameHistory:Hide();
	WIM_OptionsTabbedFrameWindow:Show();
	WIM_Options_GeneralScroll:Hide();
end

function WIM_Options_Filter_Click()
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab5);
	WIM_OptionsTabbedFrameTabs:Hide();
	PanelTemplates_SelectTab(WIM_OptionsOptionTab3);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab1);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab2);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab4);
	WIM_OptionsTabbedFrameGeneral:Hide();
	WIM_OptionsTabbedFrameWindow:Hide();
	WIM_OptionsTabbedFrameHistory:Hide();
	WIM_OptionsTabbedFrameFilter:Show();
	WIM_Options_GeneralScroll:Hide();
end

function WIM_Options_History_Click()
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab5);
	WIM_OptionsTabbedFrameTabs:Hide();
	PanelTemplates_SelectTab(WIM_OptionsOptionTab4);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab1);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab2);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab3);
	WIM_OptionsTabbedFrameGeneral:Hide();
	WIM_OptionsTabbedFrameWindow:Hide();
	WIM_OptionsTabbedFrameFilter:Hide();
	WIM_OptionsTabbedFrameHistory:Show();
	WIM_Options_GeneralScroll:Hide();
end

function WIM_Options_Tabs_Click()
	PanelTemplates_SelectTab(WIM_OptionsOptionTab5);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab1);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab2);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab3);
	PanelTemplates_DeselectTab(WIM_OptionsOptionTab4);
	WIM_OptionsTabbedFrameGeneral:Hide();
	WIM_OptionsTabbedFrameWindow:Hide();
	WIM_OptionsTabbedFrameFilter:Hide();
	WIM_OptionsTabbedFrameHistory:Hide();
	WIM_Options_GeneralScroll:Hide();
	WIM_OptionsTabbedFrameTabs:Show();
end

--[ Tabs page

-- pfUI skins WIM's options window, but only knows the pages of the original WIM, so the
-- "Tabs" page would be left in the Blizzard look. When pfUI has skinned the window, skin the
-- Tabs page the same way using pfUI's own helpers.
-- Runs when the options window opens (pfUI applies its skin some time after WIM has loaded)
-- and does its work once; after that every call returns on the first line.
local WIM_Options_TabsSkinChecked = false;
function WIM_Options_TabsSkinForPfUI()
	if(WIM_Options_TabsSkinChecked) then
		return;
	end
	WIM_Options_TabsSkinChecked = true;

	local api = pfUI and pfUI.api;
	if(type(api) ~= "table") then
		return; -- pfUI is not installed
	end
	if(not WIM_Options.backdrop) then
		return; -- pfUI did not skin the options window (its WIM skin is turned off)
	end

	-- pfUI moves the (hidden, unused) "block low level" checkbox into its skin frame, which then
	-- shows on its own as an empty box under the last General option
	local lowLevel = WIM_OptionsTabbedFrameGeneralBlockLowLevel;
	if(lowLevel.backdrop and not lowLevel:IsShown()) then
		lowLevel.backdrop:Hide();
	end

	-- controls added after pfUI's WIM skin was written (skipped if pfUI already did them)
	if(api.SkinCheckbox) then
		local actions = { WIM_Options_FilterWindow_ActionClose, WIM_Options_FilterWindow_ActionNoPopup };
		for i = 1, 2 do
			if(not actions[i].backdrop) then
				api.SkinCheckbox(actions[i]);
			end
		end
		-- checkboxes inside a scroll frame: same as pfUI does for the General ones (its skin
		-- frame becomes the checkbox's parent, otherwise the scroll frame breaks the layering).
		-- The Display options now scroll too, so their older checkboxes get the same fix.
		local scrolled = {
			WIM_OptionsTabbedFrameGeneralCloseSurpriseMe, WIM_OptionsTabbedFrameGeneralCloseKeepTyped,
			WIM_OptionsDisplayShowShortcutBar, WIM_OptionsDisplayShowTimeStamps,
			WIM_OptionsDisplayShowDate, WIM_OptionsDisplayShowDateOnlyOld,
			WIM_OptionsDisplayShowCharacterInfo, WIM_OptionsDisplayShowCharacterInfoClassIcon,
			WIM_OptionsDisplayShowCharacterInfoClassColor, WIM_OptionsDisplayShowCharacterInfoDetails,
		};
		for i = 1, table.getn(scrolled) do
			local f = scrolled[i];
			if(not f.backdrop) then
				api.SkinCheckbox(f);
			end
			if(f.backdrop and f:GetParent() ~= f.backdrop) then
				f.backdrop:SetParent(f:GetParent());
				f:SetParent(f.backdrop);
			end
		end
	end
	if(api.SkinScrollbar) then
		api.SkinScrollbar(WIM_OptionsDisplayScrollScrollBar);
	end

	if(WIM_OptionsOptionTab5.backdrop) then
		return; -- this pfUI version already skins the Tabs page itself
	end

	if(api.SkinTab) then
		local tab = WIM_OptionsOptionTab5;
		api.SkinTab(tab);
		-- pfUI sizes a tab when it is shown; this one is already on screen, so do it now
		tab:SetWidth(tab:GetTextWidth() + 20);
		if(tab:GetFontString()) then
			tab:GetFontString():SetPoint("CENTER", 0, 0);
		end
	end
	if(api.SkinCheckbox) then
		api.SkinCheckbox(WIM_OptionsTabbedFrameTabsFlashEnabled);
		api.SkinCheckbox(WIM_OptionsTabbedFrameTabsFlashText);
		api.SkinCheckbox(WIM_OptionsTabbedFrameTabsFlashBorder);
		api.SkinCheckbox(WIM_OptionsTabbedFrameTabsHideSingle);
		api.SkinCheckbox(WIM_OptionsTabbedFrameTabsFocusOnSwitch);
	end
	if(api.SkinSlider) then
		api.SkinSlider(WIM_OptionsTabbedFrameTabsFlashSpeed);
		api.SkinSlider(WIM_OptionsTabbedFrameTabsNormalAlpha);
		api.SkinSlider(WIM_OptionsTabbedFrameTabsWidth);
		api.SkinSlider(WIM_OptionsTabbedFrameTabsHeight);
	end
	if(api.SkinButton) then
		api.SkinButton(WIM_OptionsTabbedFrameTabsReset);
	end
end

-- Load every control on the Tabs page from WIM_Data.tabs
function WIM_Options_TabsInit()
	local cfg = WIM_TabSettings();

	for swatch, map in pairs(WIM_Options_TabSwatches) do
		local c = cfg.colors[map[1]][map[2]];
		WIM_Options_CurrentSwatch = swatch;
		WIM_Options_UpdateSwatchColor(c.r, c.g, c.b);
	end

	WIM_OptionsTabbedFrameTabsFlashEnabled:SetChecked(cfg.flashEnabled);
	WIM_OptionsTabbedFrameTabsFlashText:SetChecked(cfg.flashText);
	WIM_OptionsTabbedFrameTabsFlashBorder:SetChecked(cfg.flashBorder);
	WIM_OptionsTabbedFrameTabsHideSingle:SetChecked(cfg.hideSingle);
	WIM_OptionsTabbedFrameTabsFocusOnSwitch:SetChecked(cfg.focusOnSwitch);

	WIM_OptionsTabbedFrameTabsFlashSpeedTitle:SetText(WIM_L_TABFLASHSPEED);
	WIM_OptionsTabbedFrameTabsFlashSpeed:SetValue(math.floor(cfg.flashSpeed * 1000 + 0.5));
	WIM_OptionsTabbedFrameTabsNormalAlphaTitle:SetText(WIM_L_TABALPHA);
	WIM_OptionsTabbedFrameTabsNormalAlpha:SetValue(math.floor(cfg.normalAlpha * 100 + 0.5));
	WIM_OptionsTabbedFrameTabsWidthTitle:SetText(WIM_L_TABWIDTHOPT);
	WIM_OptionsTabbedFrameTabsWidth:SetValue(cfg.width);
	WIM_OptionsTabbedFrameTabsHeightTitle:SetText(WIM_L_TABHEIGHTOPT);
	WIM_OptionsTabbedFrameTabsHeight:SetValue(cfg.height);

	-- the value labels are otherwise only filled in when a slider is dragged
	-- (until then they showed the template's placeholder text)
	WIM_Options_TabsSliderLabel(WIM_OptionsTabbedFrameTabsFlashSpeed, "flashSpeed");
	WIM_Options_TabsSliderLabel(WIM_OptionsTabbedFrameTabsNormalAlpha, "normalAlpha");
	WIM_Options_TabsSliderLabel(WIM_OptionsTabbedFrameTabsWidth, "width");
	WIM_Options_TabsSliderLabel(WIM_OptionsTabbedFrameTabsHeight, "height");

	WIM_Options_TabsUpdateEnabled();
end

-- The two flash style boxes only make sense while flashing is on
function WIM_Options_TabsUpdateEnabled()
	if(WIM_OptionsTabbedFrameTabsFlashEnabled:GetChecked()) then
		WIM_OptionsTabbedFrameTabsFlashText:Enable();
		WIM_OptionsTabbedFrameTabsFlashBorder:Enable();
	else
		WIM_OptionsTabbedFrameTabsFlashText:Disable();
		WIM_OptionsTabbedFrameTabsFlashBorder:Disable();
	end
end

function WIM_Options_TabsCheckClicked(button, key)
	local cfg = WIM_TabSettings();
	if(button:GetChecked()) then
		cfg[key] = true;
	else
		cfg[key] = false;
	end
	WIM_Options_TabsUpdateEnabled();
	WIM_TabsUpdate();
end

function WIM_Options_TabsSliderChanged(slider, key)
	-- sliders can fire while the UI is still loading; only react once the page is really on screen
	if(not WIM_OptionsTabbedFrameTabs or not WIM_OptionsTabbedFrameTabs:IsVisible()) then
		return;
	end
	local cfg = WIM_TabSettings();
	local value = slider:GetValue();
	if(key == "flashSpeed") then
		cfg.flashSpeed = value / 1000;
	elseif(key == "normalAlpha") then
		cfg.normalAlpha = value / 100;
	else
		cfg[key] = value;
	end
	WIM_Options_TabsSliderLabel(slider, key);
	WIM_TabsUpdate();
end

-- Show a slider's current value next to it
function WIM_Options_TabsSliderLabel(slider, key)
	local value = slider:GetValue();
	local label = getglobal(slider:GetName().."EditBox");
	if(key == "flashSpeed") then
		label:SetText(value.." ms");
	elseif(key == "normalAlpha") then
		label:SetText(value.."%");
	else
		label:SetText(value);
	end
end

function WIM_Options_TabsReset()
	WIM_TabsResetSettings();
	WIM_Options_TabsInit();
	WIM_TabFrame_SetProps();
end

function WIM_Options_SupressWispsClicked()
	if(WIM_OptionsTabbedFrameGeneralSupress:GetChecked()) then
		WIM_Data.supressWisps = true;
	else
		WIM_Data.supressWisps = false;
	end
end

function WIM_Options_KeepFocusClicked()
	if(WIM_OptionsTabbedFrameGeneralKeepFocus:GetChecked()) then
		WIM_Data.keepFocus = true;
		WIM_OptionsTabbedFrameGeneralKeepFocusRested:Enable();
	else
		WIM_Data.keepFocus = false;
		WIM_OptionsTabbedFrameGeneralKeepFocusRested:Disable();
	end
end

function WIM_Options_KeepFocusRestedClicked()
	if(WIM_OptionsTabbedFrameGeneralKeepFocusRested:GetChecked()) then
		WIM_Data.keepFocusRested = true;
	else
		WIM_Data.keepFocusRested = false;
	end
end

function WIM_Options_AutoFocusClicked()
	if(WIM_OptionsTabbedFrameGeneralAutoFocus:GetChecked()) then
		WIM_Data.autoFocus = true;
	else
		WIM_Data.autoFocus = false;
	end
end

function WIM_Options_PopNewClicked()
	if(WIM_OptionsTabbedFrameGeneralPopNew:GetChecked()) then
		WIM_Data.popNew = true;
		WIM_OptionsTabbedFrameGeneralPopUpdate:Enable();
		WIM_OptionsTabbedFrameGeneralPopCombat:Enable();
	else
		WIM_Data.popNew = false;
		WIM_OptionsTabbedFrameGeneralPopUpdate:Disable();
		WIM_OptionsTabbedFrameGeneralPopCombat:Disable();
	end
end

function WIM_Options_PopUpdateClicked()
	if(WIM_OptionsTabbedFrameGeneralPopUpdate:GetChecked()) then
		WIM_Data.popUpdate = true;
	else
		WIM_Data.popUpdate = false;
	end
end

function WIM_Options_PopOnSendClicked()
	if(WIM_OptionsTabbedFrameGeneralPopOnSend:GetChecked()) then
		WIM_Data.popOnSend = true;
	else
		WIM_Data.popOnSend = false;
	end
end

function WIM_Options_PlaySoundWispClicked()
	if(WIM_OptionsTabbedFrameGeneralPlaySoundWisp:GetChecked()) then
		WIM_Data.playSoundWisp = true;
	else
		WIM_Data.playSoundWisp = false;
	end
end

function WIM_Options_ShowToolTipsClicked()
	if(WIM_OptionsTabbedFrameGeneralShowToolTips:GetChecked()) then
		WIM_Data.showToolTips = true;
	else
		WIM_Data.showToolTips = false;
	end
end

function WIM_Options_SortOrderAlphaClicked()
	if(WIM_OptionsTabbedFrameGeneralSortOrderAlpha:GetChecked()) then
		WIM_Data.sortAlpha = true;
	else
		WIM_Data.sortAlpha = false;
	end
	WIM_Icon_DropDown_Update();
end

function WIM_Options_ShowAFKClicked()
	if(WIM_OptionsTabbedFrameGeneralShowAFK:GetChecked()) then
		WIM_Data.showAFK = true;
	else
		WIM_Data.showAFK = false;
	end
end

function WIM_Options_UseEscapeClicked()
	if(WIM_OptionsTabbedFrameGeneralUseEscape:GetChecked()) then
		WIM_Data.useEscape = true;
	else
		WIM_Data.useEscape = false;
	end
	WIM_SetAllWindowProps();
end

function WIM_Options_InterceptSlashWispClicked()
	if(WIM_OptionsTabbedFrameGeneralInterceptSlashWisp:GetChecked()) then
		WIM_Data.hookWispParse = true;
	else
		WIM_Data.hookWispParse = false;
	end
end

function WIM_Options_CloseSurpriseMeClicked()
	WIM_Data.closeOnSurpriseMe = WIM_OptionsTabbedFrameGeneralCloseSurpriseMe:GetChecked() and true or false;
end

function WIM_Options_CloseKeepTypedClicked()
	WIM_Data.closeKeepTyped = WIM_OptionsTabbedFrameGeneralCloseKeepTyped:GetChecked() and true or false;
end

function WIM_Options_BlockLowLevelClicked()
	if(WIM_OptionsTabbedFrameGeneralBlockLowLevel:GetChecked()) then
		WIM_Data.blockLowLevel = true;
	else
		WIM_Data.blockLowLevel = false;
	end
end

function WIM_Options_FreeMoving_Clicked()
	if(WIM_OptionsMiniMapFreeMoving:GetChecked()) then
		WIM_Data.miniFreeMoving.enabled = true;
		WIM_Data.miniFreeMoving.left = WIM_IconFrame:GetLeft();
		WIM_Data.miniFreeMoving.top = WIM_IconFrame:GetTop();
		WIM_IconFrame:ClearAllPoints();
		WIM_IconFrame:SetFrameStrata("HIGH");
		WIM_IconFrame:SetPoint("TOPLEFT", "UIParent", "BOTTOMLEFT", WIM_Data.miniFreeMoving.left, WIM_Data.miniFreeMoving.top);
	else
		WIM_IconFrame:SetFrameStrata("LOW");
		WIM_Data.miniFreeMoving.enabled = false;
		WIM_Icon_UpdatePosition();
	end
end

function WIM_Options_PopCombatClicked()
	if(WIM_OptionsTabbedFrameGeneralPopCombat:GetChecked()) then
		WIM_Data.popCombat = true;
	else
		WIM_Data.popCombat = false;
	end
end

function WIM_Options_CharacerInfoClicked()
	if(WIM_OptionsDisplayShowCharacterInfo:GetChecked()) then
		WIM_Data.characterInfo.show = true;
		WIM_OptionsDisplayShowCharacterInfoClassIcon:Enable();
		WIM_OptionsDisplayShowCharacterInfoClassColor:Enable();
	else
		WIM_Data.characterInfo.show = false;
		WIM_OptionsDisplayShowCharacterInfoClassIcon:Disable();
		WIM_OptionsDisplayShowCharacterInfoClassColor:Disable();
	end
end

function WIM_Options_CharacerInfoClassIconClicked()
	if(WIM_OptionsDisplayShowCharacterInfoClassIcon:GetChecked()) then
		WIM_Data.characterInfo.classIcon = true;
	else
		WIM_Data.characterInfo.classIcon = false;
	end
end

function WIM_Options_CharacerInfoClassColorClicked()
	if(WIM_OptionsDisplayShowCharacterInfoClassColor:GetChecked()) then
		WIM_Data.characterInfo.classColor = true;
	else
		WIM_Data.characterInfo.classColor = false;
	end
end

function WIM_Options_CharacerInfoDetailsClicked()
	if(WIM_OptionsDisplayShowCharacterInfoDetails:GetChecked()) then
		WIM_Data.characterInfo.details = true;
	else
		WIM_Data.characterInfo.details = false;
	end
end

function WIM_Options_ShowTimeStampsClicked()
	if(WIM_OptionsDisplayShowTimeStamps:GetChecked()) then
		WIM_Data.showTimeStamps = true;
	else
		WIM_Data.showTimeStamps = false;
	end
	WIM_ChatRestampAll();
end

function WIM_Options_ShowDateClicked()
	WIM_Data.showDate = WIM_OptionsDisplayShowDate:GetChecked() and true or false;
	WIM_Options_ShowDateUpdateEnabled();
	WIM_ChatRestampAll();
end

function WIM_Options_DateOnlyOldClicked()
	WIM_Data.dateOnlyOld = WIM_OptionsDisplayShowDateOnlyOld:GetChecked() and true or false;
	WIM_ChatRestampAll();
end

-- "Only previous days" only means something while dates are shown
function WIM_Options_ShowDateUpdateEnabled()
	if(WIM_OptionsDisplayShowDate:GetChecked()) then
		WIM_OptionsDisplayShowDateOnlyOld:Enable();
	else
		WIM_OptionsDisplayShowDateOnlyOld:Disable();
	end
end

-- Date / timestamp format dialog (the gear buttons next to "Show timestamps" / "Show date").
-- Built the first time it is opened.
WIM_Options_FormatKeys = { time = "timeFormat", date = "dateFormat" };

function WIM_Options_FormatDialog_Create()
	local f = CreateFrame("Frame", "WIM_Options_FormatWindow", UIParent);
	f:SetWidth(340);
	f:SetHeight(225);
	f:SetPoint("CENTER", WIM_Options, "CENTER", 0, 0);
	f:SetFrameStrata("TOOLTIP"); -- same as the filter / alias dialogs, whose edit boxes show their cursor
	f:EnableMouse(true);
	f:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	});
	f:Hide();
	tinsert(UISpecialFrames, "WIM_Options_FormatWindow"); -- Escape closes it

	local title = f:CreateFontString("WIM_Options_FormatWindowTitle", "ARTWORK", "GameFontNormal");
	title:SetPoint("TOP", f, "TOP", 0, -18);

	local input = CreateFrame("EditBox", "WIM_Options_FormatWindowInput", f, "InputBoxTemplate");
	input:SetWidth(190);
	input:SetHeight(20);
	input:SetPoint("TOPLEFT", f, "TOPLEFT", 30, -45);
	input:SetAutoFocus(false);
	input:SetMaxLetters(40);
	input:SetScript("OnTextChanged", WIM_Options_FormatDialog_Preview);
	input:SetScript("OnEnterPressed", WIM_Options_FormatDialog_Accept);
	input:SetScript("OnEscapePressed", function() WIM_Options_FormatWindow:Hide(); end);
	-- the template selects everything on focus, so the first key typed would replace the format
	input:SetScript("OnEditFocusGained", nil);

	local default = CreateFrame("Button", "WIM_Options_FormatWindowDefault", f, "UIPanelButtonTemplate");
	default:SetWidth(80);
	default:SetHeight(22);
	default:SetPoint("LEFT", input, "RIGHT", 10, 0);
	default:SetText(WIM_L_FORMATDEFAULT);
	default:SetScript("OnClick", function()
		local key = WIM_Options_FormatKeys[WIM_Options_FormatWindow.kind];
		WIM_Options_FormatWindowInput:SetText(WIM_Data_DEFAULTS[key]);
	end);

	local preview = f:CreateFontString("WIM_Options_FormatWindowPreview", "ARTWORK", "GameFontHighlight");
	preview:SetPoint("TOPLEFT", f, "TOPLEFT", 25, -75);
	preview:SetJustifyH("LEFT");

	local help = f:CreateFontString("WIM_Options_FormatWindowHelp", "ARTWORK", "GameFontHighlightSmall");
	help:SetPoint("TOPLEFT", f, "TOPLEFT", 25, -98);
	help:SetWidth(290);
	help:SetJustifyH("LEFT");
	help:SetText(WIM_L_FORMATHELP);

	local cancel = CreateFrame("Button", "WIM_Options_FormatWindowCancel", f, "UIPanelButtonTemplate");
	cancel:SetWidth(85);
	cancel:SetHeight(24);
	cancel:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -22, 16);
	cancel:SetText(WIM_L_CANCEL);
	cancel:SetScript("OnClick", function() WIM_Options_FormatWindow:Hide(); end);

	local ok = CreateFrame("Button", "WIM_Options_FormatWindowOK", f, "UIPanelButtonTemplate");
	ok:SetWidth(85);
	ok:SetHeight(24);
	ok:SetPoint("RIGHT", cancel, "LEFT", -5, 0);
	ok:SetText(WIM_L_OK);
	ok:SetScript("OnClick", WIM_Options_FormatDialog_Accept);

	-- dim the options behind it, like the filter / alias dialogs do
	f:SetScript("OnShow", function()
		WIM_Options:SetAlpha(.35);
		WIM_Options:EnableMouse(false);
		PlaySound("igMainMenuOpen");
	end);
	f:SetScript("OnHide", function()
		WIM_Options:SetAlpha(1);
		WIM_Options:EnableMouse(true);
		PlaySound("igMainMenuClose");
	end);

	-- match pfUI when it has skinned the options window
	local api = pfUI and pfUI.api;
	if(type(api) == "table" and WIM_Options.backdrop and api.CreateBackdrop) then
		f:SetBackdrop(nil);
		api.CreateBackdrop(f, nil, nil, .8);
		if(api.CreateBackdropShadow) then api.CreateBackdropShadow(f); end
		-- Only hide the input box template's border art. pfUI's StripTextures would also blank
		-- the edit box's own textures - its text cursor and selection highlight - so neither
		-- showed. The "legacy" backdrop sits on the edit box itself, as pfUI does for its own.
		local parts = { "Left", "Middle", "Right" };
		for i = 1, 3 do
			local t = getglobal("WIM_Options_FormatWindowInput"..parts[i]);
			if(t) then t:Hide(); end
		end
		api.CreateBackdrop(input, nil, true);
		input:SetTextInsets(5, 5, 0, 0);
		if(api.SkinButton) then
			api.SkinButton(default);
			api.SkinButton(ok);
			api.SkinButton(cancel);
		end
	end
	return f;
end

-- kind: "time" or "date"
function WIM_Options_FormatDialog_Open(kind)
	local f = WIM_Options_FormatWindow or WIM_Options_FormatDialog_Create();
	f.kind = kind;
	if(kind == "date") then
		WIM_Options_FormatWindowTitle:SetText(WIM_L_DATEFORMATTITLE);
	else
		WIM_Options_FormatWindowTitle:SetText(WIM_L_TIMEFORMATTITLE);
	end
	f:Show();
	local text = WIM_Data[WIM_Options_FormatKeys[kind]];
	WIM_Options_FormatWindowInput:SetText(text);
	WIM_Options_FormatWindowInput:SetFocus();
	-- cursor at the end, nothing selected
	WIM_Options_FormatWindowInput:HighlightText(0, 0);
	WIM_Options_FormatWindowInput:SetCursorPosition(string.len(text));
	WIM_Options_FormatDialog_Preview();
end

-- show what the format looks like right now, or why it can't be used
function WIM_Options_FormatDialog_Preview()
	local text = WIM_Options_FormatWindowInput:GetText();
	if(WIM_ValidDateFormat(text)) then
		WIM_Options_FormatWindowPreview:SetText(WIM_L_FORMATPREVIEW.." |cffffffff"..WIM_Date(text).."|r");
		WIM_Options_FormatWindowOK:Enable();
	else
		WIM_Options_FormatWindowPreview:SetText("|cffff4040"..WIM_L_FORMATINVALID.."|r");
		WIM_Options_FormatWindowOK:Disable();
	end
end

function WIM_Options_FormatDialog_Accept()
	local text = WIM_Options_FormatWindowInput:GetText();
	if(not WIM_ValidDateFormat(text)) then
		return; -- (OK is disabled meanwhile; this catches Enter)
	end
	WIM_Data[WIM_Options_FormatKeys[WIM_Options_FormatWindow.kind]] = text;
	WIM_ChatRestampAll();
	WIM_Options_FormatWindow:Hide();
end

function WIM_Options_EnableWIMClicked()
	if(WIM_OptionsEnableWIM:GetChecked()) then
		WIM_Data.enableWIM = true;
	else
		WIM_Data.enableWIM = false;
	end
	WIM_SetWIM_Enabled(WIM_Data.enableWIM);
end

function WIM_Options_ShowShortcutBarClicked()
	if(WIM_OptionsDisplayShowShortcutBar:GetChecked()) then
		WIM_Data.showShortcutBar = true;
		WIM_OptionsTabbedFrameWindowWindowHeightTitle:SetText(WIM_L_WINDOWHEIGHTLIM);
	else
		WIM_Data.showShortcutBar = false;
		WIM_OptionsTabbedFrameWindowWindowHeightTitle:SetText(WIM_L_WINDOWHEIGHT);
	end
	WIM_SetAllWindowProps();
end

function WIM_AliasScrollBar_Update()
	local line;
	local lineplusoffset;
	local AliasNames = {};
	
	for key in WIM_Alias do
		table.insert(AliasNames, key);
	end
	
	FauxScrollFrame_Update(WIM_OptionsTabbedFrameFilterAliasPanelScrollBar,table.getn(AliasNames),5,16);
	for line=1,5 do
		lineplusoffset = line + FauxScrollFrame_GetOffset(WIM_OptionsTabbedFrameFilterAliasPanelScrollBar);
		if (lineplusoffset <= table.getn(AliasNames)) then
			getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line.."Name"):SetText(AliasNames[lineplusoffset]);
			getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line.."Alias"):SetText(WIM_Alias[AliasNames[lineplusoffset]]);
			getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line).theAliasName = AliasNames[lineplusoffset];
			if ( WIM_Alias_Selected == AliasNames[lineplusoffset] ) then
				getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line):LockHighlight();
			else
				getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line):UnlockHighlight();
			end
			getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line):Show();
		else
			getglobal("WIM_OptionsTabbedFrameFilterAliasPanelButton"..line):Hide();
		end
	end

end

function WIM_Options_AliasWindow_Click()
	local name = WIM_Options_AliasWindow_Name:GetText();
	local alias = WIM_Options_AliasWindow_Alias:GetText();
	
	name = string.gsub(name, " ", "");
	name = string.gsub(name, "^%l", string.upper)
	alias = string.gsub(alias, " ", "");
	
	if(name == "") then
		WIM_Options_AliasWindow_Error:SetText(WIM_L_ERRINVNAME);
		return;
	end
	if(alias == "") then
		WIM_Options_AliasWindow_Error:SetText(WIM_L_ERRINVALIAS);
		return;
	end
	if(WIM_Options_AliasWindow.theMode == "add" and WIM_Alias[name] ~= nil) then
		WIM_Options_AliasWindow_Error:SetText(WIM_L_ERRNAMEALREADYUSED);
		return;
	end
	
	WIM_Alias[name] = alias;
	
	if(WIM_Options_AliasWindow.theMode == "edit" and name ~= WIM_Options_AliasWindow.prevName)then
		WIM_Alias[WIM_Options_AliasWindow.prevName] = nil;
	end

	
	WIM_AliasScrollBar_Update();
	PlaySound("igMainMenuClose");
	WIM_Options_AliasWindow:Hide();
end


function WIM_Options_AliasEnabledClicked()
	if(WIM_OptionsTabbedFrameFilterAliasEnabled:GetChecked()) then
		WIM_Data.enableAlias = true;
	else
		WIM_Data.enableAlias = false;
	end
end

function WIM_Options_FilteringEnabledClicked()
	if(WIM_OptionsTabbedFrameFilterFilteringEnabled:GetChecked()) then
		WIM_Data.enableFilter = true;
	else
		WIM_Data.enableFilter = false;
	end
end

function WIM_FilteringScrollBar_Update()
	local line;
	local lineplusoffset;
	local FilteringNames = {};
	
	for key in WIM_Filters do
		table.insert(FilteringNames, key);
	end
	
	FauxScrollFrame_Update(WIM_OptionsTabbedFrameFilterFilteringPanelScrollBar,table.getn(FilteringNames),5,16);
	for line=1,5 do
		lineplusoffset = line + FauxScrollFrame_GetOffset(WIM_OptionsTabbedFrameFilterFilteringPanelScrollBar);
		if lineplusoffset <= table.getn(FilteringNames) then
			getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line.."Name"):SetText(FilteringNames[lineplusoffset]);
			getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line.."Action"):SetText(WIM_Filters[FilteringNames[lineplusoffset]]);
			getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line).theFilterName = FilteringNames[lineplusoffset];
			if ( WIM_Filter_Selected == FilteringNames[lineplusoffset] ) then
				getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line):LockHighlight();
			else
				getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line):UnlockHighlight();
			end
			getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line):Show();
		else
			getglobal("WIM_OptionsTabbedFrameFilterFilteringPanelButton"..line):Hide();
		end
	end

end


-- The filter dialog's action boxes work like radio buttons: exactly one is ticked
function WIM_Options_FilteringSetAction(action)
	if(action ~= "Block" and action ~= "Close" and action ~= "No Popup") then
		action = "Ignore";
	end
	WIM_Options_FilterWindow.theAction = action;
	WIM_Options_FilterWindow_ActionIgnore:SetChecked(action == "Ignore");
	WIM_Options_FilterWindow_ActionBlock:SetChecked(action == "Block");
	WIM_Options_FilterWindow_ActionClose:SetChecked(action == "Close");
	WIM_Options_FilterWindow_ActionNoPopup:SetChecked(action == "No Popup");
end

function WIM_Options_FilterWindow_Click()
	local name = WIM_Options_FilterWindow_Name:GetText();
	local action = WIM_Options_FilterWindow.theAction;
	
	local tname = string.gsub(name, " ", "");
	
	if(tname == "") then
		WIM_Options_FilterWindow_Error:SetText(WIM_L_ERRINVALIDKEYWORD);
		return;
	end
	if(WIM_Options_FilterWindow.theMode == "add" and WIM_Filters[name] ~= nil) then
		WIM_Options_FilterWindow_Error:SetText(WIM_L_ERRKEYWORDALREADYUSED);
		return;
	end
	
	WIM_Filters[name] = action;
	
	if(WIM_Options_FilterWindow.theMode == "edit" and name ~= WIM_Options_FilterWindow.prevName)then
		WIM_Filters[WIM_Options_FilterWindow.prevName] = nil;
	end
	
	WIM_FilteringScrollBar_Update();
	PlaySound("igMainMenuClose");
	WIM_Options_FilterWindow:Hide();
end

function WIM_Options_AliasShowAsCommentClicked()
	if(WIM_OptionsTabbedFrameFilterAliasShowAsComment:GetChecked()) then
		WIM_Data.aliasAsComment = true;
	else
		WIM_Data.aliasAsComment = false;
	end
end

function WIM_Options_HistoryEnabledClicked()
	if(WIM_OptionsTabbedFrameHistoryEnabled:GetChecked()) then
		WIM_Data.enableHistory = true;
	else
		WIM_Data.enableHistory = false;
	end
end

function WIM_Options_HistoryRecordEveryoneClicked()
	if(WIM_OptionsTabbedFrameHistoryRecordEveryone:GetChecked()) then
		WIM_Data.historySettings.recordEveryone = true;
		WIM_OptionsTabbedFrameHistoryRecordFriends:Disable();
		WIM_OptionsTabbedFrameHistoryRecordGuild:Disable();
	else
		WIM_Data.historySettings.recordEveryone = false;
		WIM_OptionsTabbedFrameHistoryRecordFriends:Enable();
		WIM_OptionsTabbedFrameHistoryRecordGuild:Enable();
	end
end

function WIM_Options_HistoryRecordFriendsClicked()
	if(WIM_OptionsTabbedFrameHistoryRecordFriends:GetChecked()) then
		WIM_Data.historySettings.recordFriends = true;
	else
		WIM_Data.historySettings.recordFriends = false;
	end
end

function WIM_Options_HistoryRecordGuildClicked()
	if(WIM_OptionsTabbedFrameHistoryRecordGuild:GetChecked()) then
		WIM_Data.historySettings.recordGuild = true;
	else
		WIM_Data.historySettings.recordGuild = false;
	end
end

function WIM_Options_HistoryShowInMessageClicked()
	if(WIM_OptionsTabbedFrameHistoryShowInMessage:GetChecked()) then
		WIM_Data.historySettings.popWin.enabled = true;
	else
		WIM_Data.historySettings.popWin.enabled = false;
	end
end

function WIM_Options_HistorySetMaxToStoreClicked()
	if(WIM_OptionsTabbedFrameHistorySetMaxToStore:GetChecked()) then
		WIM_Data.historySettings.maxMsg.enabled = true;
	else
		WIM_Data.historySettings.maxMsg.enabled = false;
	end
end

function WIM_Options_HistorySetAutoDeleteClicked()
	if(WIM_OptionsTabbedFrameHistorySetAutoDelete:GetChecked()) then
		WIM_Data.historySettings.autoDelete.enabled = true;
	else
		WIM_Data.historySettings.autoDelete.enabled = false;
	end
end

function WIM_Options_HistoryMessageCount_OnShow()
	UIDropDownMenu_Initialize(this, WIM_Options_HistoryMessageCount_Initialize);
	UIDropDownMenu_SetSelectedValue(this, WIM_Data.historySettings.popWin.count);
	UIDropDownMenu_SetWidth(60, WIM_OptionsTabbedFrameHistoryMessageCount);
end

function WIM_Options_HistoryMessageCount_Initialize()
	local info = {};
	info = { };
	info.text = "1";
	info.value = 1;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMessageClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "5";
	info.value = 5;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMessageClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "10";
	info.value = 10;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMessageClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "25";
	info.value = 25;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMessageClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "50";
	info.value = 50;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMessageClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
end

function WIM_Options_HistoryMessageClick()
	WIM_Data.historySettings.popWin.count = this.value;
	UIDropDownMenu_SetSelectedValue(WIM_OptionsTabbedFrameHistoryMessageCount, WIM_Data.historySettings.popWin.count);
end

function WIM_Options_HistoryMaxCount_OnShow()
	UIDropDownMenu_Initialize(this, WIM_Options_HistoryMaxCount_Initialize);
	UIDropDownMenu_SetSelectedValue(this, WIM_Data.historySettings.maxMsg.count);
	UIDropDownMenu_SetWidth(60, WIM_OptionsTabbedFrameHistoryMaxCount);
end

function WIM_Options_HistoryMaxCount_Initialize()
	local info = {};
	info = { };
	info.text = "50";
	info.value = 50;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "100";
	info.value = 100;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "200";
	info.value = 200;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "300";
	info.value = 300;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "400";
	info.value = 400;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = "500";
	info.value = 500;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryMaxClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
end

function WIM_Options_HistoryMaxClick()
	WIM_Data.historySettings.maxMsg.count = this.value;
	UIDropDownMenu_SetSelectedValue(WIM_OptionsTabbedFrameHistoryMaxCount, WIM_Data.historySettings.maxMsg.count);
end

function WIM_Options_HistoryAutoDeleteTime_OnShow()
	UIDropDownMenu_Initialize(this, WIM_Options_HistoryAutoDeleteTime_Initialize);
	UIDropDownMenu_SetSelectedValue(this, WIM_Data.historySettings.autoDelete.days);
	UIDropDownMenu_SetWidth(75, WIM_OptionsTabbedFrameHistoryAutoDeleteTime);
end

function WIM_Options_HistoryAutoDeleteTime_Initialize()
	local info = {};
	info = { };
	info.text = WIM_L_DAY;
	info.value = 1;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryAutoDeleteTimeClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_WEEK;
	info.value = 7;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryAutoDeleteTimeClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_MONTH;
	info.value = 30;
	info.justifyH = "LEFT";
	info.func = WIM_Options_HistoryAutoDeleteTimeClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
end

function WIM_Options_HistoryAutoDeleteTimeClick()
	WIM_Data.historySettings.autoDelete.days = this.value;
	UIDropDownMenu_SetSelectedValue(WIM_OptionsTabbedFrameHistoryAutoDeleteTime, WIM_Data.historySettings.autoDelete.days);
end

function WIM_HistoryScrollBar_Update()
	local line;
	local lineplusoffset;
	local HistoryNames = {};
	
	for key in WIM_History do
		table.insert(HistoryNames, key);
	end
	table.sort(HistoryNames);
	
	FauxScrollFrame_Update(WIM_OptionsTabbedFrameHistoryPanelScrollBar,table.getn(HistoryNames),5,16);
	for line=1,5 do
		lineplusoffset = line + FauxScrollFrame_GetOffset(WIM_OptionsTabbedFrameHistoryPanelScrollBar);
		if lineplusoffset <= table.getn(HistoryNames) then
			getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line.."Name"):SetText(HistoryNames[lineplusoffset]);
			getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line.."MessageCount"):SetText(table.getn(WIM_History[HistoryNames[lineplusoffset]]));
			getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line).theName = HistoryNames[lineplusoffset];
			if ( WIM_History_Selected == HistoryNames[lineplusoffset] ) then
				getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line):LockHighlight();
			else
				getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line):UnlockHighlight();
			end
			getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line):Show();
		else
			getglobal("WIM_OptionsTabbedFrameHistoryPanelButton"..line):Hide();
		end
	end
end

function WIM_Options_WindowAnchorToggle_Click()
	if(WIM_WindowAnchor:IsVisible()) then
		WIM_WindowAnchor:Hide();
		GameTooltip:Hide();
	else
		WIM_WindowAnchor:SetPoint(
			"TOPLEFT",
			"UIParent",
			"BOTTOMLEFT",
			WIM_Data.winLoc.left, 
			WIM_Data.winLoc.top
		);
		WIM_WindowAnchor:Show();
		GameTooltip:SetOwner(WIM_WindowAnchor, "ANCHOR_RIGHT");
		GameTooltip:SetText(WIM_L_DRAGTOSETDEFSPAWN);
	end
end

function WIM_Options_WindowCascadeClicked()
	if(WIM_OptionsTabbedFrameWindowWindowCascade:GetChecked()) then
		WIM_Data.winCascade.enabled = true;
	else
		WIM_Data.winCascade.enabled = false;
	end
end

function WIM_Options_CascadeDirection_OnShow()
	UIDropDownMenu_Initialize(this, WIM_Options_CascadeDirection_Initialize);
	UIDropDownMenu_SetSelectedValue(this, WIM_Data.winCascade.direction);
	UIDropDownMenu_SetWidth(100, WIM_OptionsTabbedFrameWindowCascadeDirection);
end

function WIM_Options_CascadeDirection_Initialize()
	local info = {};
	info = { };
	info.text = WIM_L_UP;
	info.value = "up";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_DOWN;
	info.value = "down";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_LEFT;
	info.value = "left";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_RIGHT;
	info.value = "right";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_UPANDLEFT;
	info.value = "upleft";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_UPANDRIGHT;
	info.value = "upright";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_DOWNANDLEFT;
	info.value = "downleft";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	info = { };
	info.text = WIM_L_DOWNANDRIGHT;
	info.value = "downright";
	info.justifyH = "LEFT";
	info.func = WIM_Options_CascadeDirectionClick;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
end

function WIM_Options_CascadeDirectionClick()
	WIM_Data.winCascade.direction = this.value;
	WIM_CascadeStep = 0;
	UIDropDownMenu_SetSelectedValue(WIM_OptionsTabbedFrameWindowCascadeDirection, WIM_Data.winCascade.direction);
end

function WIM_Help_Description_Click()
	PanelTemplates_SelectTab(WIM_HelpTab1);
	PanelTemplates_DeselectTab(WIM_HelpTab2);
	PanelTemplates_DeselectTab(WIM_HelpTab3);
	PanelTemplates_DeselectTab(WIM_HelpTabCredits);
	
	WIM_HelpScrollFrameScrollChildText:SetText(WIM_DESCRIPTION);
	WIM_HelpScrollFrameScrollBar:SetValue(0);
	WIM_HelpScrollFrame:UpdateScrollChildRect();
end

function WIM_Help_ChangeLog_Click()
	PanelTemplates_SelectTab(WIM_HelpTab2);
	PanelTemplates_DeselectTab(WIM_HelpTab1);
	PanelTemplates_DeselectTab(WIM_HelpTab3);
	PanelTemplates_DeselectTab(WIM_HelpTabCredits);
	
	WIM_HelpScrollFrameScrollChildText:SetText(WIM_CHANGE_LOG);
	WIM_HelpScrollFrameScrollBar:SetValue(0);
	WIM_HelpScrollFrame:UpdateScrollChildRect();
end

function WIM_Help_DidYouKnow_Click()
	PanelTemplates_SelectTab(WIM_HelpTab3);
	PanelTemplates_DeselectTab(WIM_HelpTab1);
	PanelTemplates_DeselectTab(WIM_HelpTab2);
	PanelTemplates_DeselectTab(WIM_HelpTabCredits);
	
	WIM_HelpScrollFrameScrollChildText:SetText(WIM_DIDYOUKNOW);
	WIM_HelpScrollFrameScrollBar:SetValue(0);
	WIM_HelpScrollFrame:UpdateScrollChildRect();
end

function WIM_Help_Credits_Click()
	PanelTemplates_SelectTab(WIM_HelpTabCredits);
	PanelTemplates_DeselectTab(WIM_HelpTab1);
	PanelTemplates_DeselectTab(WIM_HelpTab2);
	PanelTemplates_DeselectTab(WIM_HelpTab3);
	
	WIM_HelpScrollFrameScrollChildText:SetText(WIM_CREDITS);
	WIM_HelpScrollFrameScrollBar:SetValue(0);
	WIM_HelpScrollFrame:UpdateScrollChildRect();
end