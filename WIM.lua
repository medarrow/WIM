WIM_VERSION = "1.3.10";

WIM_Windows = {};
WIM_EditBoxInFocus = nil;
WIM_NewMessageFlag = false;
WIM_NewMessageCount = 0;
WIM_Icon_TheMenu = nil;
WIM_Icon_UpdateInterval = .5;
WIM_CascadeStep = 0;
WIM_MaxMenuCount = 20;
WIM_ClassIcons = {};
WIM_ClassColors = {};
WIM_PlayerCache = {}
WIM_PlayerCacheQueue = {}
WIM_WhisperedTo = {}
WIM_LastWhoSent = nil
WIM_IsGM = false
WIM_Debug = false

-- GM Check on load: Check for "Teleport to GM Island" spell in spellbook
local WIM_GMCheckFrame = CreateFrame("Frame")
WIM_GMCheckFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
WIM_GMCheckFrame:SetScript("OnEvent", function()
	local i = 1
	while true do
		local spellName = GetSpellName(i, BOOKTYPE_SPELL)
		if not spellName then break end
		if spellName == "Teleport to GM Island" then
			WIM_IsGM = true
			break
		end
		i = i + 1
	end
end)

-- Debug helper with timestamp
function WIM_DebugMsg(msg)
	if WIM_Debug then
		local timestamp = date("%H:%M:%S")
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r " .. msg)
	end
end

-- Debug slash command
SLASH_WIMDEBUG1 = "/wimdebug"
SlashCmdList["WIMDEBUG"] = function()
	WIM_Debug = not WIM_Debug
	local timestamp = date("%H:%M:%S")
	if WIM_Debug then
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r Debug mode ON")
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r Queue: " .. WIM_TableCount(WIM_PlayerCacheQueue) .. " players")
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r Cache: " .. WIM_TableCount(WIM_PlayerCache) .. " players")
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r LastWhoSent: " .. (WIM_LastWhoSent and string.format("%.1fs ago", GetTime() - WIM_LastWhoSent) or "never"))
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r IsGM: " .. tostring(WIM_IsGM))
		-- Show queue contents
		for name, info in WIM_PlayerCacheQueue do
			DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cff00ff00[WIM]|r   Queue: " .. name .. " (attempts=" .. info.attempts .. ")")
		end
	else
		DEFAULT_CHAT_FRAME:AddMessage("|cff888888[" .. timestamp .. "]|r |cffff0000[WIM]|r Debug mode OFF")
	end
end

--[ Profiling (/wim profile): prints where the time goes whenever a conversation window is shown
WIM_Profile = false
WIM_ProfileMarks = {}

function WIM_ProfileNow()
	return debugprofilestop and debugprofilestop() or 0
end

local WIM_ProfileFrame = CreateFrame("Frame")
WIM_ProfileFrame:Hide()
local WIM_ProfileFrameTimes = {}
local WIM_ProfileFrameCount = 0
local WIM_ProfileLabel = ""

local function WIM_ProfileMs(value)
	return string.format("%.1f", value or 0)
end

-- wait three frames so the cost of drawing the window for the first time is captured too
WIM_ProfileFrame:SetScript("OnUpdate", function()
	WIM_ProfileFrameCount = WIM_ProfileFrameCount + 1
	WIM_ProfileFrameTimes[WIM_ProfileFrameCount] = arg1 * 1000
	if WIM_ProfileFrameCount < 3 then
		return
	end
	this:Hide()
	local m = WIM_ProfileMarks
	local show, script = m.show or 0, m.script or 0
	local tabs = (m.tabs or 0) - (m.hideold or 0)
	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[WIM profile]|r "..WIM_ProfileLabel..": Show() "..WIM_ProfileMs(show).." ms = scripts "..WIM_ProfileMs(script)
		.." (hooks/skin "..WIM_ProfileMs(m.hooks)..", hide old "..WIM_ProfileMs(m.hideold)..", tab strip "..WIM_ProfileMs(tabs)
		..") + engine "..WIM_ProfileMs(show - script))
	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[WIM profile]|r    create "..WIM_ProfileMs(m.create)..", props "..WIM_ProfileMs(m.props)
		..", history "..WIM_ProfileMs(m.history)..", menu "..WIM_ProfileMs(m.menu)..", focus "..WIM_ProfileMs(m.focus)
		.." ms | next frames: "..WIM_ProfileMs(WIM_ProfileFrameTimes[1]).." / "..WIM_ProfileMs(WIM_ProfileFrameTimes[2])
		.." / "..WIM_ProfileMs(WIM_ProfileFrameTimes[3]).." ms (now "..WIM_ProfileMs(GetFramerate()).." fps)")
	for k in pairs(m) do
		m[k] = nil
	end
end)

function WIM_ProfileReport(label)
	WIM_ProfileLabel = label or "?"
	WIM_ProfileFrameCount = 0
	WIM_ProfileFrame:Show()
end

function WIM_ProfileToggle()
	WIM_Profile = not WIM_Profile
	if WIM_Profile then
		if not debugprofilestop then
			WIM_Profile = false
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[WIM profile]|r This client has no debugprofilestop(); profiling is not available.")
			return
		end
		if debugprofilestart then debugprofilestart() end
		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[WIM profile]|r ON - switch tabs / open conversations and read the timings here. /wim profile again to turn it off.")
	else
		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[WIM profile]|r OFF")
	end
end

--[ Every place that opens a conversation frame goes through here, so it can be timed
function WIM_ShowWindow(f)
	if not WIM_Profile then
		f:Show()
		return
	end
	local t0 = WIM_ProfileNow()
	f:Show()
	WIM_ProfileMarks.show = (WIM_ProfileMarks.show or 0) + (WIM_ProfileNow() - t0)
	WIM_ProfileReport(f.theUser)
end

function WIM_TableCount(t)
	local count = 0
	for _ in t do count = count + 1 end
	return count
end

WIM_AlreadyCheckedGuildRoster = false;

WIM_GuildList = {}; --[Not saved between sessions: Autopopulates from GUILD_ROSTER_UPDATE event
WIM_FriendList = {}; --[Not saved between sessions: Autopopulates from FRIENDLIST_SHOW & FRIENDLIST_UPDATE event

WIM_Alias = {};
WIM_Filters = nil;
	
WIM_ToggleWindow_Timer = 0;
WIM_ToggleWindow_Index = 1;

WIM_RecentList = {}; --[Not saved between sessions: Store's list of recent conversations.
	
WIM_History = {};

WIM_Data_DEFAULTS = {
	versionLastLoaded = "",
	showChangeLogOnNewVersion = true,
	enableWIM = true,
	iconPosition=337,
	showMiniMap=true,
	displayColors = {
		wispIn = {r=0.5607843137254902, g=0.03137254901960784, b=0.7607843137254902},
		wispOut = {r=1, g=0.07843137254901961, b=0.9882352941176471},
		sysMsg = {r=1, g=0.6627450980392157, b=0},
		errorMsg = {r=1, g=0, b=0},
		webAddress = {r=0, g=0, b=1},
	},
	fontSize = 12,
	windowSize = 1,
	windowAlpha = .8,
	supressWisps = true,
	keepFocus = false,
	keepFocusRested = false,
	popNew = true,
	popUpdate = true,
	popOnSend = true,
	popCombat = false,
	autoFocus = false,
	playSoundWisp = true,
	showToolTips = true,
	sortAlpha = false,
	winSize = {
		width = 384,
		height = 256
	},
	winLoc = {
		left =242 ,
		top =775
	},
	winCascade = {
		enabled = true,
		direction = "downright"
	},
	miniFreeMoving = {
		enabled = false;
		left = 0,
		top = 0
	},
	characterInfo = {
		show = true,
		classIcon = true,
		details = true,
		classColor = true
	},
	showTimeStamps = true,
	timeFormat = "%H:%M",		--[ date() format of the timestamp
	showDate = true,		--[ put the date in front of messages...
	dateOnlyOld = true,		--[ ...but only on ones from an earlier day
	dateFormat = "%m/%d/%y",	--[ date() format of the date
	showShortcutBar = true,
	enableAlias = true,
	enableFilter = true,
	aliasAsComment = true,
	enableHistory = true,
	historySettings = {
		recordEveryone = false,
		recordFriends = true,
		recordGuild = true,
		colorIn = {
				r=0.4705882352941176,
				g=0.4705882352941176,
				b=0.4705882352941176
		},
		colorOut = {
				r=0.7058823529411764,
				g=0.7058823529411764,
				b=0.7058823529411764
		},
		popWin = {
			enabled = true,
			count = 25
		},
		maxMsg = {
			enabled = true,
			count = 200
		},
		autoDelete = {
			enabled = true,
			days = 7
		}
	},
	showAFK = true,
	useEscape = true,
	hookWispParse = true,
	blockLowLevel = false,
	closeOnSurpriseMe = false,	--[ close a conversation once SurpriseMe has sent its invite auto-reply
	closeKeepTyped = true,		--[ ...but not if you have typed to that person yourself (also applies to "Close" filters)
};
function WIM_CopyTable(src)
	if(type(src) ~= "table") then
		return src;
	end
	local dst = {};
	for k, v in pairs(src) do
		dst[k] = WIM_CopyTable(v);
	end
	return dst;
end

--[initialize defualt values (a copy, so changing options never alters the defaults themselves)
WIM_Data = WIM_CopyTable(WIM_Data_DEFAULTS);

WIM_CascadeDirection = {
	up = {
		left = 0,
		top = 25
	},
	down = {
		left = 0,
		top = -25
	},
	left = {
		left = -50,
		top = 0
	},
	right = {
		left = 50,
		top = 0
	},
	upleft = {
		left = -50,
		top = 25
	},
	upright = {
		left = 50,
		top = 25
	},
	downleft = {
		left = -50,
		top = -25
	},
	downright = {
		left = 50,
		top = -25
	}
};

WIM_IconItems = { };

function WIM_OnLoad()
	SlashCmdList["WIM"] = WIM_SlashCommand;
	SLASH_WIM1 = "/wim";
end


function WIM_Incoming(event)
	--[Events
	if(event == "VARIABLES_LOADED") then
		if(WIM_Data.enableWIM == nil) then WIM_Data.enableWIM = WIM_Data_DEFAULTS.enableWIM; end;
		if(WIM_Data.versionLastLoaded == nil) then WIM_Data.versionLastLoaded = ""; end;
		if(WIM_Data.showChangeLogOnNewVersion == nil) then WIM_Data.showChangeLogOnNewVersion = WIM_Data_DEFAULTS.showChangeLogOnNewVersion; end;
		if(WIM_Data.displayColors == nil) then WIM_Data.displayColors = WIM_Data_DEFAULTS.displayColors; end;
		if(WIM_Data.displayColors.sysMsg == nil) then WIM_Data.displayColors.sysMsg = WIM_Data_DEFAULTS.displayColors.sysMsg; end;
		if(WIM_Data.displayColors.errorMsg == nil) then WIM_Data.displayColors.errorMsg = WIM_Data_DEFAULTS.displayColors.errorMsg; end;
		if(WIM_Data.fontSize == nil) then WIM_Data.fontSize = WIM_Data_DEFAULTS.fontSize; end;
		if(WIM_Data.windowSize == nil) then WIM_Data.windowSize = WIM_Data_DEFAULTS.windowSize; end;
		if(WIM_Data.windowAlpha == nil) then WIM_Data.windowAlpha = WIM_Data_DEFAULTS.windowAlpha; end;
		if(WIM_Data.supressWisps == nil) then WIM_Data.supressWisps = WIM_Data_DEFAULTS.supressWisps; end;
		if(WIM_Data.keepFocus == nil) then WIM_Data.keepFocus = WIM_Data_DEFAULTS.keepFocus; end;
		if(WIM_Data.keepFocusRested == nil) then WIM_Data.keepFocusRested = WIM_Data_DEFAULTS.keepFocusRested; end;
		if(WIM_Data.popNew == nil) then WIM_Data.popNew = WIM_Data_DEFAULTS.popNew; end;
		if(WIM_Data.popUpdate == nil) then WIM_Data.popUpdate = WIM_Data_DEFAULTS.popUpdate; end;
		if(WIM_Data.autoFocus == nil) then WIM_Data.autoFocus = WIM_Data_DEFAULTS.autoFocus; end;
		if(WIM_Data.playSoundWisp == nil) then WIM_Data.playSoundWisp = WIM_Data_DEFAULTS.playSoundWisp; end;
		if(WIM_Data.showToolTips == nil) then WIM_Data.showToolTips = WIM_Data_DEFAULTS.showToolTips; end;
		if(WIM_Data.sortAlpha == nil) then WIM_Data.sortAlpha = WIM_Data_DEFAULTS.sortAlpha; end;
		if(WIM_Data.winSize == nil) then WIM_Data.winSize = WIM_Data_DEFAULTS.winSize; end;
		if(WIM_Data.miniFreeMoving == nil) then WIM_Data.miniFreeMoving = WIM_Data_DEFAULTS.miniFreeMoving; end;
		if(WIM_Data.popCombat == nil) then WIM_Data.popCombat = WIM_Data_DEFAULTS.popCombat; end;
		if(WIM_Data.characterInfo == nil) then WIM_Data.characterInfo = WIM_Data_DEFAULTS.characterInfo; end;
		if(WIM_Data.showTimeStamps == nil) then WIM_Data.showTimeStamps = WIM_Data_DEFAULTS.showTimeStamps; end;
		if(WIM_Data.showShortcutBar == nil) then WIM_Data.showShortcutBar = WIM_Data_DEFAULTS.showShortcutBar; end;
		if(WIM_Data.enableAlias == nil) then WIM_Data.enableAlias = WIM_Data_DEFAULTS.enableAlias; end;
		if(WIM_Data.enableFilter == nil) then WIM_Data.enableFilter = WIM_Data_DEFAULTS.enableFilter; end;
		if(WIM_Data.aliasAsComment == nil) then WIM_Data.aliasAsComment = WIM_Data_DEFAULTS.aliasAsComment; end;
		if(WIM_Data.enableHistory == nil) then WIM_Data.enableHistory = WIM_Data_DEFAULTS.enableHistory; end;
		if(WIM_Data.historySettings == nil) then WIM_Data.historySettings = WIM_Data_DEFAULTS.historySettings; end;
		if(WIM_Data.winLoc == nil) then WIM_Data.winLoc = WIM_Data_DEFAULTS.winLoc; end;
		if(WIM_Data.winCascade == nil) then WIM_Data.winCascade = WIM_Data_DEFAULTS.winCascade; end;
		if(WIM_Data.popOnSend == nil) then WIM_Data.popOnSend = WIM_Data_DEFAULTS.popOnSend; end;
		if(WIM_Data.versionLastLoaded == nil) then WIM_Data.versionLastLoaded = WIM_Data_DEFAULTS.versionLastLoaded; end;
		if(WIM_Data.showAFK == nil) then WIM_Data.showAFK = WIM_Data_DEFAULTS.showAFK; end;
		if(WIM_Data.useEscape == nil) then WIM_Data.useEscape = WIM_Data_DEFAULTS.useEscape; end;
		if(WIM_Data.hookWispParse == nil) then WIM_Data.hookWispParse = WIM_Data_DEFAULTS.hookWispParse; end;
		if(WIM_Data.closeOnSurpriseMe == nil) then WIM_Data.closeOnSurpriseMe = WIM_Data_DEFAULTS.closeOnSurpriseMe; end;
		if(WIM_Data.closeKeepTyped == nil) then WIM_Data.closeKeepTyped = WIM_Data_DEFAULTS.closeKeepTyped; end;
		if(WIM_Data.showDate == nil) then WIM_Data.showDate = WIM_Data_DEFAULTS.showDate; end;
		if(WIM_Data.dateOnlyOld == nil) then WIM_Data.dateOnlyOld = WIM_Data_DEFAULTS.dateOnlyOld; end;
		--[ a bad format could crash the client inside date(), so anything unexpected is reset
		if(not WIM_ValidDateFormat(WIM_Data.timeFormat)) then WIM_Data.timeFormat = WIM_Data_DEFAULTS.timeFormat; end;
		if(not WIM_ValidDateFormat(WIM_Data.dateFormat)) then WIM_Data.dateFormat = WIM_Data_DEFAULTS.dateFormat; end;
		WIM_Data.showOldDates = nil; --[ replaced by showDate / dateOnlyOld before it was released

		if(WIM_Filters == nil) then
			WIM_LoadDefaultFilters();
		end
		
		ShowFriends(); --[update friend list
		if(IsInGuild()) then GuildRoster(); end; --[update guild roster
		
		ItemRefTooltip:SetFrameStrata("TOOLTIP");
		
		WIM_HistoryPurge();
		
		WIM_InitClassProps();
		
		WIM_TabsInitSettings();
		WIM_TabHost_Place();
		
		WIM_SetWIM_Enabled(WIM_Data.enableWIM);
		
		if(WIM_VERSION ~= WIM_Data.versionLastLoaded) then
			WIM_Help:Show();
		end
		WIM_Data.versionLastLoaded = WIM_VERSION;
		
		if(WIM_Data.miniFreeMoving.enabled) then
			if(WIM_Data.showMiniMap == false) then
				WIM_IconFrame:Hide();
			else
				WIM_IconFrame:Show();
				WIM_IconFrame:SetFrameStrata("LOW");
				WIM_IconFrame:SetPoint("TOPLEFT", "UIParent", "BOTTOMLEFT",WIM_Data.miniFreeMoving.left,WIM_Data.miniFreeMoving.top);
			end
		else
			WIM_Icon_UpdatePosition();
		end
		
	elseif(event == "TRADE_SKILL_SHOW" or event == "CRAFT_SHOW") then
		--[hook tradeskill window functions
		WIM_HookTradeSkill();
	elseif(event == "GUILD_ROSTER_UPDATE") then
		WIM_LoadGuildList();
		WIM_AlreadyCheckedGuildRoster = true;
	elseif(event == "FRIENDLIST_SHOW" or event == "FRIENDLIST_UPDATE") then
		WIM_LoadFriendList();
	elseif(event == "ADDON_LOADED") then
		WIM_AddonDetectToHook(arg1);
	else
		if(WIM_AlreadyCheckedGuildRoster == false) then
			if(IsInGuild()) then GuildRoster(); end; --[update guild roster
		end
		WIM_ChatFrame_OnEvent(event);
	end
end

function WIM_PlayerCacheQueueEmpty()
	for _, info in WIM_PlayerCacheQueue do
		if info.attempts <= 5 then
			return false
		end
	end
	return true
end

function WIM_Update()
	-- Runs every frame: bail out before doing (or allocating) anything when there is nothing to look up
	-- (a scan that is still flagged as in progress must be allowed to time out below)
	if not WIM_WhoScanInProgress and next(WIM_PlayerCacheQueue) == nil then
		return
	end

	-- Turtle WoW: 30 second WHO cooldown (global) - GMs skip cooldown but wait for response
	if not WIM_IsGM then
		local WHO_COOLDOWN = 30
		if WIM_LastWhoSent and GetTime() - WIM_LastWhoSent < WHO_COOLDOWN then
			return
		end
		
		-- Don't send multiple WHOs if we're still waiting for results (non-GM only)
		if WIM_WhoScanInProgress then
			local timeout = 10
			if WIM_LastWhoSent and GetTime() - WIM_LastWhoSent < timeout then
				return
			end
			-- Timeout reached, allow retry
			WIM_DebugMsg("|cffffff00[WIM WHO]|r Timeout reached, allowing retry")
			WIM_WhoScanInProgress = false
		end
	else
		-- GM: Still need to wait for WHO response before sending next one
		if WIM_WhoScanInProgress then
			local timeout = 2 -- Short timeout for GMs
			if WIM_LastWhoSent and GetTime() - WIM_LastWhoSent < timeout then
				return
			end
			-- Timeout reached, allow retry
			WIM_DebugMsg("|cffffff00[WIM WHO]|r GM timeout reached, allowing retry")
			WIM_WhoScanInProgress = false
		end
	end
	
	-- Find next player to query (round-robin by lowest attempts)
	local nextPlayer = nil
	local lowestAttempts = 999
	local toRemove = nil

	for name, info in WIM_PlayerCacheQueue do
		-- Mark for removal after 5 failed attempts
		if info.attempts >= 5 then
			toRemove = toRemove or {}
			tinsert(toRemove, name)
		elseif info.attempts < lowestAttempts then
			lowestAttempts = info.attempts
			nextPlayer = name
		end
	end

	-- Remove failed players outside of loop
	if toRemove then
		for _, name in toRemove do
			WIM_DebugMsg("|cffff0000[WIM WHO]|r Removing " .. name .. " from queue (5 failed attempts)")
			WIM_PlayerCacheQueue[name] = nil
		end
	end
	
	if nextPlayer then
		local info = WIM_PlayerCacheQueue[nextPlayer]
		WIM_DebugMsg("|cff00ffff[WIM WHO]|r Sending WHO for: " .. nextPlayer .. " (attempt " .. (info.attempts + 1) .. ")" .. (WIM_IsGM and " [GM]" or ""))
		WIM_WhoScanInProgress = true
		-- Only call SetWhoToUI for non-GMs
		if not WIM_IsGM then
			SetWhoToUI(1)
		end
		SendWho('n-"'..nextPlayer..'"')
		info.attempts = info.attempts + 1
		WIM_LastWhoSent = GetTime()
	elseif next(WIM_PlayerCacheQueue) == nil then
		-- nothing left to look up (everyone answered, was dropped or timed out):
		-- hand /who results back to the chat frame
		SetWhoToUI(0)
	end
end

function WIM_WhoInfo(name, callback)
	if WIM_PlayerCache[name] then
		WIM_DebugMsg("|cff00ff00[WIM WHO]|r " .. name .. " already in cache, skipping WHO")
		callback(WIM_PlayerCache[name])
	else
		WIM_DebugMsg("|cffffff00[WIM WHO]|r Adding " .. name .. " to queue")
		WIM_WhoScanInProgress = true
		SetWhoToUI(1)
		WIM_PlayerCacheQueue[name] = WIM_PlayerCacheQueue[name] or { callbacks = {} }
		WIM_PlayerCacheQueue[name].attempts = 0
		tinsert(WIM_PlayerCacheQueue[name].callbacks, callback)
	end
end

local function playerCheck(player, k)
	-- Always show messages immediately - WHO info will load async
	-- Queue WHO request for player info (class/race/level) if not cached
	WIM_DebugMsg("|cff00ffff[WIM]|r playerCheck: " .. player)
	
	-- Skip WHO check if player is a GM (we already have GM info)
	if WIM_PlayerCache[player] and WIM_PlayerCache[player].isGM then
		WIM_DebugMsg("|cff00ffff[WIM]|r Skipping WHO for GM: " .. player)
		return k()
	end
	
	if not WIM_PlayerCache[player] and not WIM_PlayerCacheQueue[player] then
		WIM_WhoInfo(player, function(info)
			-- Info loaded - update window if exists (but not for GMs)
			if WIM_Windows[player] and not (WIM_PlayerCache[player] and WIM_PlayerCache[player].isGM) then
				WIM_SetWhoInfo(player)
			end
		end)
	end
	return k()
end

function WIM_ChatFrame_OnEvent(event)
	if( WIM_Data.enableWIM == false) then
		return;
	end
	local msg = "";
	if((event == "CHAT_MSG_AFK" or event == "CHAT_MSG_DND") and WIM_Data.showAFK) then
		local afkType;
		if( event == "CHAT_MSG_AFK" ) then
			afkType = "AFK";
		else
			afkType = "DND";
		end
		msg = "<"..afkType.."> |Hplayer:"..arg2.."|h"..arg2.."|h: "..arg1;
		WIM_PostMessage(arg2, msg, 3);
		ChatEdit_SetLastTellTarget(ChatFrameEditBox,arg2);
	elseif event == 'CHAT_MSG_WHISPER' then
		local content, sender = arg1, arg2
		local isGMSender = arg6 == "GM" -- arg6 contains chat flags like "GM", "DEV", etc.
		
		-- Store GM status BEFORE playerCheck (so it's set when WIM_SetWhoInfo is called)
		if isGMSender then
			WIM_PlayerCache[sender] = WIM_PlayerCache[sender] or {}
			WIM_PlayerCache[sender].isGM = true
			-- Remove from WHO queue if present
			if WIM_PlayerCacheQueue[sender] then
				WIM_DebugMsg("|cffff00ff[WIM GM]|r Removing GM from WHO queue: " .. sender)
				WIM_PlayerCacheQueue[sender] = nil
			end
		end
		
		playerCheck(sender, function()
			-- Update window if GM and window exists
			if isGMSender and WIM_Windows[sender] then
				WIM_SetWhoInfo(sender)
			end
			local filter = WIM_FilterResult(content)
			if filter ~= 1 and filter ~= 2 then
				-- Include <GM> tag in displayed name if sender is GM
				local displayName = isGMSender and ("<GM>"..WIM_GetAlias(sender, true)) or WIM_GetAlias(sender, true)
				msg = "[|Hplayer:"..sender.."|h"..displayName.."|h]: "..content
				WIM_PostMessage(sender, msg, 1, sender, content, nil, filter == 4)
			end
			ChatEdit_SetLastTellTarget(ChatFrameEditBox, sender)
		end)
	elseif event == 'CHAT_MSG_WHISPER_INFORM' then
		local content, receiver = arg1, arg2
		local isGMReceiver = arg6 == "GM" -- Check if receiver is GM
		
		WIM_DebugMsg("|cffff00ff[WIM GM]|r WHISPER_INFORM to: " .. receiver .. " | arg6: " .. tostring(arg6) .. " | isGM: " .. tostring(isGMReceiver))
		
		-- Store GM status BEFORE WIM_PostMessage
		if isGMReceiver then
			WIM_PlayerCache[receiver] = WIM_PlayerCache[receiver] or {}
			WIM_PlayerCache[receiver].isGM = true
			WIM_DebugMsg("|cffff00ff[WIM GM]|r Set isGM=true for: " .. receiver)
			-- Remove from WHO queue if present
			if WIM_PlayerCacheQueue[receiver] then
				WIM_DebugMsg("|cffff00ff[WIM GM]|r Removing GM from WHO queue: " .. receiver)
				WIM_PlayerCacheQueue[receiver] = nil
			end
			-- Update window if it already exists
			if WIM_Windows[receiver] then
				WIM_DebugMsg("|cffff00ff[WIM GM]|r Updating existing window for GM: " .. receiver)
				WIM_SetWhoInfo(receiver)
			end
		end
		
		WIM_WhisperedTo[receiver] = true
		local filter = WIM_FilterResult(content)
		if (filter == 3 or WIM_IsSurpriseMeReply(content)) and WIM_AutoClose(receiver, content) then
			return
		end
		if filter ~= 1 and filter ~= 2 then
			msg = "[|Hplayer:"..UnitName("player").."|h"..WIM_GetAlias(UnitName("player"), true).."|h]: "..content
			WIM_PostMessage(receiver, msg, 2, UnitName("player"), content, nil, filter == 4)
			--[ you have chatted with this person (see "closeKeepTyped")
			if WIM_Windows[receiver] then
				WIM_Windows[receiver].typed = true
			end
		end
	elseif(event == "CHAT_MSG_SYSTEM") then
		local tstart,tfinish = string.find(arg1, "\'(%a+)\'");
		if(tstart ~= nil and tfinish ~= nil) then
			user = string.sub(arg1, tstart+1, tfinish-1);
			user = string.gsub(user, "^%l", string.upper)
			tstart, tfinish = string.find(arg1, "playing");
			if(tstart ~= nil and WIM_Windows[user] ~= nil) then
				-- player not playing, can't whisper
				msg = "|Hplayer:"..user.."|h"..user.."|h is not currently playing!";
				WIM_PostMessage(user, msg, 4);
			end
		end
	end
end

function WIM_ChatFrameSupressor_OnEvent(event)
	if(WIM_Data.enableWIM == false) then
		return true;
	end
	local msg = "";
	if((event == "CHAT_MSG_AFK" or event == "CHAT_MSG_DND") and WIM_Data.showAFK) then
		if(WIM_Data.supressWisps) then
			return false; --[ false to supress from chatframe
		else
			return true;
		end	
	elseif(event == "CHAT_MSG_WHISPER") then
		if(WIM_Data.supressWisps) then
			if(WIM_FilterResult(arg1) == 1) then
				return true;
			else
				return false; --[ false to supress from chatframe
			end
		else
			if(WIM_FilterResult(arg1) == 2) then
				return false;
			else
				return true;
			end
		end
	elseif(event == "CHAT_MSG_WHISPER_INFORM") then
		if(WIM_Data.supressWisps) then
			if(WIM_FilterResult(arg1) == 1) then
				return true;
			else
				return false; --[ false to supress from chatframe
			end
		else
			if(WIM_FilterResult(arg1) == 2) then
				return false;
			else
				return true;
			end
		end
	elseif(event == "CHAT_MSG_SYSTEM") then
		local tstart,tfinish = string.find(arg1, "\'(%a+)\'");
		if(tstart ~= nil and tfinish ~= nil) then
			user = string.sub(arg1, tstart+1, tfinish-1);
			user = string.gsub(user, "^%l", string.upper)
			tstart, tfinish = string.find(arg1, "playing");
			if(tstart ~= nil and WIM_Windows[user] ~= nil) then
				-- player not playing, can't whisper
				if(WIM_Data.supressWisps) then
					return false; --[ false to supress from chatframe
				else
					return true;
				end
			end
		end
		return true;
	end
	return true;
end


function WIM_PostMessage(user, msg, ttype, from, raw_msg, hotkeyFix, noPopup)
	--[[
		ttype:
			1 - Wisper from someone
			2 - Wisper sent
			3 - System Message
			4 - Error Message
			5 - Show window... Do nothing else...
		noPopup: the message matched a "No Popup" filter - add it to the conversation
			but don't open or switch the window for it
	]]--
	
	local f,chatBox
	local isNew = false
	local prof, profT = WIM_Profile, nil
	if not WIM_Windows[user] then
		if prof then profT = WIM_ProfileNow() end
		if getglobal('WIM_msgFrame'..user) then
			f = getglobal('WIM_msgFrame'..user)
		else
			f = CreateFrame('Frame', 'WIM_msgFrame'..user,UIParent, 'WIM_msgFrameTemplate')
		end
		if prof then WIM_ProfileMarks.create = WIM_ProfileNow() - profT; profT = WIM_ProfileNow() end
		WIM_SetWindowProps(f)
		if prof then WIM_ProfileMarks.props = WIM_ProfileNow() - profT end
		WIM_Windows[user] = {
			frame = 'WIM_msgFrame'..user,
			newMSG = true, 
			is_visible = false, 
			last_msg = time(),
		}
		f.theUser = user
		WIM_TabAdd(user)
		getglobal('WIM_msgFrame'..user..'From'):SetText(WIM_GetAlias(user))
		WIM_Icon_AddUser(user)
		isNew = true
		WIM_SetWindowLocation(f)
		if WIM_Data.characterInfo.show then
			if table.getn(WIM_Split(user, '-')) == 2 then
				-- WIM_GetBattleWhoInfo(user)
			elseif WIM_PlayerCache[user] and WIM_PlayerCache[user].isGM then
				-- Skip WHO for GMs, just set GM info
				WIM_DebugMsg("|cffff00ff[WIM GM]|r PostMessage: Skipping WHO for GM: " .. user)
				WIM_SetWhoInfo(user)
			else
				WIM_DebugMsg("|cffff00ff[WIM GM]|r PostMessage: Sending WHO for: " .. user .. " | isGM: " .. tostring(WIM_PlayerCache[user] and WIM_PlayerCache[user].isGM))
				WIM_WhoInfo(user, function()
					-- Don't update if player became GM in the meantime
					if not (WIM_PlayerCache[user] and WIM_PlayerCache[user].isGM) then
						WIM_SetWhoInfo(user)
					end
				end) 
			end
		end
		WIM_UpdateCascadeStep()
		if prof then profT = WIM_ProfileNow() end
		WIM_DisplayHistory(user)
		if prof then WIM_ProfileMarks.history = WIM_ProfileNow() - profT end
		if(WIM_History[user]) then
			getglobal(f:GetName()..'HistoryButton'):Show()
		end
	end
	f = getglobal('WIM_msgFrame'..user)
	chatBox = getglobal('WIM_msgFrame'..user..'ScrollingMessageFrame')
	msg = WIM_ConvertURLtoLinks(msg)
	WIM_Windows[user].newMSG = true
	WIM_Windows[user].last_msg = time()
	if ttype == 1 then
		WIM_PlaySoundWisp()
		WIM_AddToHistory(user, from, raw_msg, false)
		WIM_RecentListAdd(user)
		WIM_ChatAdd(user, { kind = "live", stamp = time(), msg = msg, color = "wispIn" })
	elseif ttype == 2 then
		WIM_AddToHistory(user, from, raw_msg, true)
		WIM_RecentListAdd(user)
		WIM_ChatAdd(user, { kind = "live", stamp = time(), msg = msg, color = "wispOut" })
	elseif ttype == 3 then
		WIM_ChatAdd(user, { msg = msg, color = "sysMsg" })
	elseif ttype == 4 then
		WIM_ChatAdd(user, { msg = msg, color = "errorMsg" })
	end
	if noPopup then
		--[ "No Popup" filter: an incoming message stays unread on its tab; one you sent
		--[ yourself has been seen already
		if ttype == 2 then
			WIM_Windows[user].newMSG = false
		end
	elseif WIM_PopOrNot(isNew) or ttype == 2 or ttype == 5 then
		if ttype == 2 and WIM_Data.popOnSend == false then
			--[ do nothing, user prefers not to pop on send
			WIM_Windows[user].newMSG = false
		else
			local activeOpen = WIM_TabWindowShown()
			if ttype == 2 or ttype == 5 or (not activeOpen) or WIM_TabActive == user then
				--[ explicit action (reply / send / whisper command), or the tabbed window is closed,
				--[ or this conversation is already the visible tab: bring it up
				WIM_Windows[user].newMSG = false
				WIM_ShowWindow(f)
				if ttype ~= 2 and ttype ~= 5 and not activeOpen then
					--[ a whisper popped the window open by itself (remembered so an auto-close
					--[ can put it away again instead of leaving it open on another tab)
					WIM_TabPoppedBy = user
				end
				if ttype == 5 then
					WIM_TabWindowRaise(f)
					getglobal(f:GetName()..'MsgBox'):SetFocus()
				end
			else
				--[ the tabbed window is open on a different conversation: don't steal it
				--[ (the user may be typing), just flag this tab as unread
				WIM_Windows[user].newMSG = true
			end
		end
	end
	if f:IsShown() then
		--[ the conversation is on screen right now, so the message has been seen
		--[ (otherwise its tab would start flashing as "unread" once you switch away)
		WIM_Windows[user].newMSG = false
	end
	WIM_UpdateScrollBars(chatBox)
	if prof then profT = WIM_ProfileNow() end
	WIM_Icon_DropDown_Update()
	if prof then WIM_ProfileMarks.menu = WIM_ProfileNow() - profT end
	if WIM_HistoryFrame:IsVisible() then
		WIM_HistoryViewNameScrollBar_Update()
		WIM_HistoryViewFiltersScrollBar_Update()
	end

	if hotkeyFix then
		local orig = getglobal(f:GetName()..'MsgBox'):GetScript('OnChar')
		getglobal(f:GetName()..'MsgBox'):SetScript('OnChar', function()
			getglobal(f:GetName()..'MsgBox'):SetText('')
			getglobal(f:GetName()..'MsgBox'):SetScript('OnChar', orig)
		end)
	end
end

function WIM_SetWindowLocation(theWin)
	--[ All conversations share one window position (the tabbed window), so no cascading.
	WIM_TabHost_Place();
	theWin:ClearAllPoints();
	theWin:SetPoint("TOPLEFT", "WIM_TabHost", "TOPLEFT", 0, 0);
end

function WIM_PopOrNot(isNew)
	if(isNew == true and WIM_Data.popNew == true) then
		if(WIM_Data.popCombat and UnitAffectingCombat("player")) then
			return false;
		else
			return true;
		end
	elseif(WIM_Data.popNew == true and WIM_Data.popUpdate == true) then
		if(WIM_Data.popCombat and UnitAffectingCombat("player")) then
			return false;
		else
			return true;
		end
	else
		return false;
	end
end


function WIM_UpdateScrollBars(smf)
	local parentName = smf:GetParent():GetName();
	if(smf:AtTop()) then
		getglobal(parentName.."ScrollUp"):Disable();
	else
		getglobal(parentName.."ScrollUp"):Enable();
	end
	if(smf:AtBottom()) then
		getglobal(parentName.."ScrollDown"):Disable();
	else
		getglobal(parentName.."ScrollDown"):Enable();
	end
end

function WIM_isLinkURL(link)
	if (strsub(link, 1, 3) == "url") then
		return true;
	else
		return false;
	end
end

function WIM_DisplayURL(link)
	local theLink = "";
	if (string.len(link) > 4) and (string.sub(link,1,4) == "url:") then
		theLink = string.sub(link,5, string.len(link));
	end
	--show UI to show url so it can be copied
	if(theLink) then
		WIM_urlCopyUrlBox:SetText(theLink);
		WIM_urlCopy:Show();
		WIM_urlCopyUrlBox:HighlightText(0);
	end
end

function WIM_ConvertURLtoLinks(text)
	local preLink, midLink, postLink;
	preLink = "|Hurl:";
	midLink = "|h|cff"..WIM_RGBtoHex(WIM_Data.displayColors.webAddress.r, WIM_Data.displayColors.webAddress.g, WIM_Data.displayColors.webAddress.b);
	postLink = "|h|r";
	text = string.gsub(text, "(%a+://[%w_/%.%?%%=~&-]+)", preLink.."%1"..midLink.."%1"..postLink);
	return text;
end

function WIM_SlashCommand(msg)
	if(msg == "" or msg == nil) then
		WIM_Options:Show();
	elseif(msg == "reset") then
		--[ copy the defaults: assigning the table itself would make later option changes
		--[ overwrite the defaults (and, with them, the next reset)
		WIM_Data = WIM_CopyTable(WIM_Data_DEFAULTS);
		WIM_TabsInitSettings();
		WIM_SetAllWindowProps();
		WIM_TabFrame_SetProps();
		WIM_ChatRestampAll();
	elseif(msg == "profile") then
		WIM_ProfileToggle();
	elseif(msg == "clear history") then
		WIM_History = {};
	elseif(msg == "reset filters") then
		WIM_LoadDefaultFilters();
	elseif(msg == "history") then
		WIM_HistoryFrame:Show();
	elseif(msg == "help") then
		WIM_Help:Show();
	end
end


function WIM_Icon_Move(toDegree)
	WIM_Data.iconPosition = toDegree;
	WIM_Icon_UpdatePosition();
end

function WIM_Icon_UpdatePosition()
	if(WIM_Data.showMiniMap == false) then
		WIM_IconFrame:Hide();
	else
		if(WIM_Data.miniFreeMoving.enabled == false) then
			WIM_IconFrame:SetPoint(
				"TOPLEFT",
				"Minimap",
				"TOPLEFT",
				54 - (78 * cos(WIM_Data.iconPosition)),
				(78 * sin(WIM_Data.iconPosition)) - 55
			);
		end
		WIM_IconFrame:Show();
	end
end


function WIM_SetWindowProps(theWin)
	if(WIM_Data.showShortcutBar) then
		getglobal(theWin:GetName().."ShortcutFrame"):Show();
		local tHeight = WIM_Data.winSize.height;
		if(tHeight < 240) then
			tHeight = 240;
		end
		theWin:SetHeight(tHeight);
	else
		getglobal(theWin:GetName().."ShortcutFrame"):Hide();
		theWin:SetHeight(WIM_Data.winSize.height);
	end
	theWin:SetWidth(WIM_Data.winSize.width);
	theWin:SetScale(WIM_Data.windowSize);
	theWin:SetAlpha(WIM_Data.windowAlpha);
	getglobal(theWin:GetName().."ScrollingMessageFrame"):SetFont("Fonts\\ARIALN.TTF",WIM_Data.fontSize);
	getglobal(theWin:GetName().."ScrollingMessageFrame"):SetAlpha(1);
	getglobal(theWin:GetName().."MsgBox"):SetAlpha(1);
	getglobal(theWin:GetName().."ShortcutFrame"):SetAlpha(1);
	if(WIM_Data.useEscape) then
		WIM_AddEscapeWindow(theWin);
	else
		WIM_RemoveEscapeWindow(theWin);
	end
	WIM_TabHost_Place();
	WIM_TabFrame_SetProps();
end


function WIM_AddEscapeWindow(theWin)
	for i=1, table.getn(UISpecialFrames) do 
		if(UISpecialFrames[i] == theWin:GetName()) then
			return;
		end
	end
	tinsert(UISpecialFrames,theWin:GetName());
end

function WIM_RemoveEscapeWindow(theWin)
	for i=1, table.getn(UISpecialFrames) do 
		if(UISpecialFrames[i] == theWin:GetName()) then
			table.remove(UISpecialFrames, i);
			return;
		end
	end
end

function WIM_SetAllWindowProps()
	for key in WIM_Windows do
		WIM_SetWindowProps(getglobal(WIM_Windows[key].frame));
	end
end


function WIM_Icon_ToggleDropDown()
	if(WIM_ConversationMenu:IsVisible()) then
		WIM_ConversationMenu:Hide();
	else
		WIM_ConversationMenu:ClearAllPoints();
		WIM_ConversationMenu:Show();
		WIM_ConversationMenu:SetPoint("TOPRIGHT", WIM_IconFrame, "BOTTOMLEFT", 5, 5);
	end
end

function WIM_Icon_DropDown_Update()
	
	local tList = {}
	local tListActivity = {}
	local tCount = 0
	for key in WIM_IconItems do
		table.insert(tListActivity, key)
		tCount = tCount + 1
	end
	
	--[first get a sorted list of users by most recent activity
	table.sort(tListActivity, WIM_Icon_SortByActivity)
	--[account for only the allowable amount of active users
	for i=1,table.getn(tListActivity) do
		if i <= WIM_MaxMenuCount then
			table.insert(tList, tListActivity[i])
		end
	end
	
	--Look the menu buttons up once instead of on every update
	if not WIM_MenuButtons then
		WIM_MenuButtons = {}
		WIM_MenuCloseButtons = {}
		for i=1,20 do
			WIM_MenuButtons[i] = getglobal("WIM_ConversationMenuTellButton"..i)
			WIM_MenuCloseButtons[i] = getglobal("WIM_ConversationMenuTellButton"..i.."Close")
		end
	end

	--Initialize Menu
	for i=1,20 do
		WIM_MenuCloseButtons[i]:Show()
		WIM_MenuButtons[i]:Enable()
		WIM_MenuButtons[i]:Hide()
	end


	WIM_NewMessageCount = 0;
	--[ reset here too, otherwise the minimap icon keeps flashing after the last conversation was closed
	WIM_NewMessageFlag = false

	if tCount == 0 then
		WIM_MenuCloseButtons[1]:Hide()
		WIM_MenuButtons[1]:Disable()
		WIM_MenuButtons[1]:SetText(WIM_L_NONEC)
		WIM_MenuButtons[1]:Show()
	else
		if WIM_Data.sortAlpha then
			table.sort(tList)
		end
		for i=1,table.getn(tList) do
			local item = WIM_IconItems[tList[i]]
			local win = WIM_Windows[tList[i]]
			local button = WIM_MenuButtons[i]
			if win.newMSG and win.is_visible == false then
				item.color = "|cff"..WIM_RGBtoHex(77/255, 135/233, 224/255)
				WIM_NewMessageFlag = true
				WIM_NewMessageCount = WIM_NewMessageCount + 1
			else
				item.color = "|cffffffff"
			end
			button:SetText(item.color..WIM_GetAlias(item.text, true))
			button.theUser = item.text
			button.value = item.value
			button:Show()
		end
	end
	
	--Set Height of Conversation Menu depending on message count
	local ConvoMenuHeight = 60
	local CMH_Delta = 16 * (table.getn(tList)-1)
	if CMH_Delta < 0 then CMH_Delta = 0 end
	ConvoMenuHeight = ConvoMenuHeight + CMH_Delta
	WIM_ConversationMenu:SetHeight(ConvoMenuHeight)
	
	--Minimap icon (only touch the texture when it actually changes)
	local iconTexture
	if WIM_Data.enableWIM == true then
		if WIM_NewMessageFlag == true then
			iconTexture = "Interface\\AddOns\\WIM\\Images\\miniEnabled"
		else
			iconTexture = "Interface\\AddOns\\WIM\\Images\\miniDisabled"
		end
	else
		--show wim disabled icon
		iconTexture = "Interface\\AddOns\\WIM\\Images\\miniOff"
	end
	if iconTexture ~= WIM_IconTexture then
		WIM_IconTexture = iconTexture
		WIM_IconFrameButton:SetNormalTexture(iconTexture)
	end

	WIM_TabsRefresh();
end


function WIM_ConversationMenu_OnUpdate(elapsed)
	if this.isCounting then
		this.timeElapsed = this.timeElapsed + elapsed
		if this.timeElapsed > 1 then
			this:Hide()
			this.timeElapsed = 0
			this.isCounting = false
		end
	end
end

function WIM_Icon_AddUser(theUser)
	UIDROPDOWNMENU_INIT_MENU = "WIM_Options_DropDown"
	UIDROPDOWNMENU_OPEN_MENU = UIDROPDOWNMENU_INIT_MENU
	local info = {}
	info.text = theUser;
	info.justifyH = "LEFT"
	info.isTitle = nil
	info.notCheckable = 1
	info.value = WIM_Windows[theUser].frame
	info.func = WIM_Icon_PlayerClick
	WIM_IconItems[theUser] = info
	table.sort(WIM_IconItems)
	WIM_Icon_DropDown_Update()
end

function WIM_Icon_PlayerClick()
	if(this.value ~= nil) then
		WIM_TabSwitchTo(getglobal(this.value).theUser)
		--[local user = getglobal(this.value.."From"):GetText();
		local user = getglobal(this.value).theUser
		WIM_Windows[user].newMSG = false
		WIM_Windows[user].is_visible = true
		WIM_Icon_DropDown_Update()
	end
end

function WIM_Icon_OnUpdate(elapsedTime)
	if WIM_NewMessageFlag == false then
		this.TimeSinceLastUpdate = 0
		if WIM_Icon_NewMessageFlash:IsVisible() then
			WIM_Icon_NewMessageFlash:Hide()
		end
		return
	end

	this.TimeSinceLastUpdate = this.TimeSinceLastUpdate + elapsedTime 	

	while this.TimeSinceLastUpdate > WIM_Icon_UpdateInterval do
		if WIM_Icon_NewMessageFlash:IsVisible() then
			WIM_Icon_NewMessageFlash:Hide()
		else
			WIM_Icon_NewMessageFlash:Show()
		end
		this.TimeSinceLastUpdate = this.TimeSinceLastUpdate - WIM_Icon_UpdateInterval
	end
end

function WIM_UpdateCascadeStep()
		WIM_CascadeStep = WIM_CascadeStep + 1
		if WIM_CascadeStep > 10 then
			WIM_CascadeStep = 0
		end
end

function WIM_PlaySoundWisp()
	if WIM_Data.playSoundWisp == true then
		PlaySoundFile("Interface\\AddOns\\WIM\\Sounds\\wisp.wav")
	end
end

function WIM_Icon_SortByActivity(user1, user2)
	return WIM_Windows[user1].last_msg > WIM_Windows[user2].last_msg
end

function WIM_RGBtoHex(r,g,b)
	return string.format ("%.2x%.2x%.2x",r*255,g*255,b*255)
end

function WIM_Icon_OnEnter()
	GameTooltip:SetOwner(this, "ANCHOR_LEFT");
	GameTooltip:SetText("WIM v"..WIM_VERSION.."              ");
	GameTooltip:AddDoubleLine("Conversation Menu", "Left-Click", 1,1,1,1,1,1);
	GameTooltip:AddDoubleLine("Show New Messages", "Right-Click", 1,1,1,1,1,1);
	GameTooltip:AddDoubleLine("WIM Options", "/wim", 1,1,1,1,1,1);
end

function WIM_ShowNewMessages()
	--[ Open the tabbed window on the conversation that has been waiting longest.
	--[ Other unread conversations keep flashing on their tabs.
	local target = nil;
	local oldest = nil;
	for key in WIM_Windows do
		if(WIM_Windows[key].newMSG == true) then
			if(oldest == nil or WIM_Windows[key].last_msg < oldest) then
				oldest = WIM_Windows[key].last_msg;
				target = key;
			end
		end
	end
	if(target) then
		WIM_TabSwitchTo(target);
	end
	WIM_Icon_DropDown_Update();
end

function WIM_ShowAll()
	--[ All conversations live in one tabbed window: just open it on the current tab.
	local user = WIM_TabActive;
	if(not (user and WIM_Windows[user])) then
		user = WIM_Tabs[1];
	end
	if(user) then
		WIM_TabSelect(user);
	end
end

function WIM_HideAll()
	for key in WIM_Windows do
		getglobal(WIM_Windows[key].frame):Hide();
	end
end

function WIM_CloseAllConvos()
	--[ hide first, so closing the visible tab doesn't open (and then close) every other one in turn
	WIM_HideAll();
	--[ WIM_CloseConvo removes entries from WIM_Windows, so walk a copy of the names
	local users = {};
	for key in WIM_Windows do
		tinsert(users, key);
	end
	for i=1, table.getn(users) do
		WIM_CloseConvo(users[i]);
	end
end

function WIM_CloseConvo(theUser)
	if(WIM_Windows[theUser] == nil) then return; end; --[ fail silently
	
	local theFrame = getglobal(WIM_Windows[theUser].frame);
	local wasActive = (WIM_TabActive == theUser);
	local wasShown = theFrame:IsShown();
	local index = WIM_TabIndex(theUser);

	--[ when a neighbouring tab is about to take over, treat this as a tab swap so the
	--[ tab strip isn't hidden and immediately shown again
	if(wasActive and wasShown and table.getn(WIM_Tabs) > 1) then
		WIM_TabSwitching = true;
	end
	theFrame:Hide();
	WIM_TabSwitching = false;
	getglobal(WIM_Windows[theUser].frame.."ScrollingMessageFrame"):Clear();
	getglobal(WIM_Windows[theUser].frame.."ClassIcon"):SetTexture("Interface\\AddOns\\WIM\\Images\\classBLANK");
	getglobal(WIM_Windows[theUser].frame.."CharacterDetails"):SetText("");
	WIM_Windows[theUser] = nil;
	WIM_IconItems[theUser] = nil;
	WIM_TabRemove(theUser);
	
	if(wasActive) then
		WIM_TabActive = nil;
		--[ keep the tabbed window open on a neighbouring conversation
		local count = table.getn(WIM_Tabs);
		if(wasShown and count > 0) then
			local nextIndex = index or 1;
			if(nextIndex > count) then nextIndex = count; end
			WIM_TabSelect(WIM_Tabs[nextIndex]);
		end
		if(not WIM_TabWindowShown()) then
			WIM_TabFrame:Hide();
		end
	end
	
	WIM_Icon_DropDown_Update();
end

--[ Auto-close
--[ A whisper you send can close its conversation: either it matches a filter whose action is
--[ "Close", or it is SurpriseMe's invite auto-reply (read from SurpriseMe's saved settings, so
--[ changing the reply there needs no setup here). Both only run when you send a whisper.

--[ true when the whisper text is SurpriseMe's auto-reply and that option is on
function WIM_IsSurpriseMeReply(content)
	if(not WIM_Data.closeOnSurpriseMe) then
		return false;
	end
	local db = SurpriseMeDB;
	if(type(db) ~= "table" or type(db.responseMessage) ~= "string") then
		return false; --[ SurpriseMe is not installed
	end
	local reply = string.gsub(db.responseMessage, "^%s*(.-)%s*$", "%1");
	if(reply == "") then
		return false;
	end
	return string.gsub(content, "^%s*(.-)%s*$", "%1") == reply;
end

--[ Handle a sent whisper that should close its conversation. Returns false (the whisper is then
--[ shown as usual) when the conversation is kept because you have typed to that person.
function WIM_AutoClose(user, content)
	local info = WIM_Windows[user];
	if(info and info.typed and WIM_Data.closeKeepTyped) then
		return false;
	end

	--[ the whisper is not shown, but it is still recorded
	WIM_AddToHistory(user, UnitName("player"), content, true);

	if(info) then
		local f = getglobal(info.frame);
		if(WIM_TabPoppedBy == user and WIM_TabActive == user and f:IsShown()) then
			--[ this conversation's whisper opened the window by itself: put the window away
			--[ again rather than leaving it open on some other conversation
			f:Hide();
		end
		WIM_CloseConvo(user);
	end
	--[ the conversation is gone, so don't spend a /who (30s cooldown) on its class/level info
	WIM_PlayerCacheQueue[user] = nil;
	if(WIM_HistoryFrame:IsVisible()) then
		WIM_HistoryViewNameScrollBar_Update();
		WIM_HistoryViewFiltersScrollBar_Update();
	end
	return true;
end

function WIM_InitClassProps()
	WIM_ClassIcons[WIM_LOCALIZED_DRUID] 	= "Interface\\AddOns\\WIM\\Images\\classDRUID";
	WIM_ClassIcons[WIM_LOCALIZED_HUNTER] 	= "Interface\\AddOns\\WIM\\Images\\classHUNTER";
	WIM_ClassIcons[WIM_LOCALIZED_MAGE]	 	= "Interface\\AddOns\\WIM\\Images\\classMAGE";
	WIM_ClassIcons[WIM_LOCALIZED_PALADIN] 	= "Interface\\AddOns\\WIM\\Images\\classPALADIN";
	WIM_ClassIcons[WIM_LOCALIZED_PRIEST] 	= "Interface\\AddOns\\WIM\\Images\\classPRIEST";
	WIM_ClassIcons[WIM_LOCALIZED_ROGUE] 	= "Interface\\AddOns\\WIM\\Images\\classROGUE";
	WIM_ClassIcons[WIM_LOCALIZED_SHAMAN] 	= "Interface\\AddOns\\WIM\\Images\\classSHAMAN";
	WIM_ClassIcons[WIM_LOCALIZED_WARLOCK] 	= "Interface\\AddOns\\WIM\\Images\\classWARLOCK";
	WIM_ClassIcons[WIM_LOCALIZED_WARRIOR] 	= "Interface\\AddOns\\WIM\\Images\\classWARRIOR";
	
	WIM_ClassColors[WIM_LOCALIZED_DRUID]	= "ff7d0a";
	WIM_ClassColors[WIM_LOCALIZED_HUNTER]	= "abd473";
	WIM_ClassColors[WIM_LOCALIZED_MAGE]		= "69ccf0";
	WIM_ClassColors[WIM_LOCALIZED_PALADIN]	= "f58cba";
	WIM_ClassColors[WIM_LOCALIZED_PRIEST]	= "ffffff";
	WIM_ClassColors[WIM_LOCALIZED_ROGUE]	= "fff569";
	WIM_ClassColors[WIM_LOCALIZED_SHAMAN]	= "f58cba";
	WIM_ClassColors[WIM_LOCALIZED_WARLOCK]	= "9482ca";
	WIM_ClassColors[WIM_LOCALIZED_WARRIOR]	= "c79c6e";
end

function WIM_UserWithClassColor(theUser)
	if(WIM_PlayerCache[theUser].class == "") then
		return theUser;
	else
		if(WIM_ClassColors[WIM_PlayerCache[theUser].class]) then
			return "|cff"..WIM_ClassColors[WIM_PlayerCache[theUser].class]..WIM_GetAlias(theUser);
		else
			return WIM_GetAlias(theUser);
		end
	end
end

function WIM_SetWhoInfo(theUser)
	local classIcon = getglobal(WIM_Windows[theUser].frame.."ClassIcon");
	
	-- Check if user is a GM - show GM icon instead of class icon
	if WIM_PlayerCache[theUser] and WIM_PlayerCache[theUser].isGM then
		classIcon:SetTexture("Interface\\AddOns\\WIM\\Images\\Blizzard");
		-- Update name with GM tag if not already present
		local currentName = getglobal(WIM_Windows[theUser].frame.."From"):GetText()
		if currentName and not string.find(currentName, "<GM>") then
			getglobal(WIM_Windows[theUser].frame.."From"):SetText("|cff00ccff<GM>|r "..WIM_GetAlias(theUser));
		end
		-- Show GM in details instead of class info
		getglobal(WIM_Windows[theUser].frame.."CharacterDetails"):SetText("|cff00ccffGame Master|r");
		return; -- Don't show class info for GMs
	elseif(WIM_Data.characterInfo.classIcon and WIM_PlayerCache[theUser] and WIM_ClassIcons[WIM_PlayerCache[theUser].class]) then
		classIcon:SetTexture(WIM_ClassIcons[WIM_PlayerCache[theUser].class]);
		if(WIM_Data.characterInfo.classColor) then	
			getglobal(WIM_Windows[theUser].frame.."From"):SetText(WIM_UserWithClassColor(theUser));
		end
		if(WIM_Data.characterInfo.details) then	
			local tGuild = "";
			if(WIM_PlayerCache[theUser].guild ~= "") then
				tGuild = "<"..WIM_PlayerCache[theUser].guild.."> ";
			end
			getglobal(WIM_Windows[theUser].frame.."CharacterDetails"):SetText("|cffffffff"..tGuild..WIM_PlayerCache[theUser].level.." "..WIM_PlayerCache[theUser].race.." "..WIM_PlayerCache[theUser].class.."|r");
		end
	else
		classIcon:SetTexture("Interface\\AddOns\\WIM\\Images\\classBLANK");
		if(WIM_Data.characterInfo.classColor and WIM_PlayerCache[theUser]) then	
			getglobal(WIM_Windows[theUser].frame.."From"):SetText(WIM_UserWithClassColor(theUser));
		end
		if(WIM_Data.characterInfo.details and WIM_PlayerCache[theUser]) then	
			local tGuild = "";
			if(WIM_PlayerCache[theUser].guild ~= "") then
				tGuild = "<"..WIM_PlayerCache[theUser].guild.."> ";
			end
			getglobal(WIM_Windows[theUser].frame.."CharacterDetails"):SetText("|cffffffff"..tGuild..WIM_PlayerCache[theUser].level.." "..WIM_PlayerCache[theUser].race.." "..WIM_PlayerCache[theUser].class.."|r");
		end
	end
end

--[ Timestamp / date formats are passed to date(), which hands them to the C library: an
--[ unknown "%" code there can crash the game client, so only these codes are accepted
--[ ("%#x" - no leading zeros - is allowed for each of them except "%%").
--[ WIM's own "%h" (hour 01-12, the partner of "%H") is turned into the C library's "%I".
WIM_DateCodes = {
	a = "a", A = "A", b = "b", B = "B", c = "c", d = "d", H = "H", h = "I", I = "I", j = "j",
	m = "m", M = "M", p = "p", S = "S", U = "U", w = "w", W = "W", x = "x", X = "X",
	y = "y", Y = "Y", Z = "Z",
};
WIM_DateFormatCache = {}; --[ [format] = what date() gets, or false when the format is invalid

--[ the format date() should be called with, or nil when it can't be used
function WIM_DateFormatC(fmt)
	if(type(fmt) ~= "string") then
		return nil;
	end
	local cached = WIM_DateFormatCache[fmt];
	if(cached ~= nil) then
		return cached or nil;
	end

	local out = nil;
	if(fmt ~= "" and string.len(fmt) <= 40 and not string.find(fmt, "|", 1, true)) then --[ "|" would be read as a chat colour / link code
		local parts = {};
		local i, n = 1, string.len(fmt);
		while(i <= n) do
			local ch = string.sub(fmt, i, i);
			if(ch == "%") then
				local c = string.sub(fmt, i + 1, i + 1);
				local flag = "";
				if(c == "%") then
					tinsert(parts, "%%");
					i = i + 2;
				else
					if(c == "#") then
						flag = "#";
						i = i + 1;
						c = string.sub(fmt, i + 1, i + 1);
					end
					if(not WIM_DateCodes[c]) then
						parts = nil;
						break;
					end
					tinsert(parts, "%"..flag..WIM_DateCodes[c]);
					i = i + 2;
				end
			else
				tinsert(parts, ch);
				i = i + 1;
			end
		end
		if(parts) then
			out = table.concat(parts);
		else
			out = nil;
		end
	end
	WIM_DateFormatCache[fmt] = out or false;
	return out;
end

function WIM_ValidDateFormat(fmt)
	return WIM_DateFormatC(fmt) ~= nil;
end

--[ date() with a WIM format (stamp: a time() value, or nil for now)
function WIM_Date(fmt, stamp)
	local c = WIM_DateFormatC(fmt) or "%H:%M";
	if(stamp) then
		return date(c, stamp);
	end
	return date(c);
end

--[ "date time" text for a message sent/received at "stamp" (a time() value), following the
--[ Display options; nil when neither is shown
function WIM_FormatStamp(stamp)
	local text = nil;
	if(WIM_Data.showDate and not (WIM_Data.dateOnlyOld and date("%Y%m%d", stamp) == date("%Y%m%d"))) then
		text = WIM_Date(WIM_Data.dateFormat, stamp);
	end
	if(WIM_Data.showTimeStamps) then
		if(text) then
			text = text.." "..WIM_Date(WIM_Data.timeFormat, stamp);
		else
			text = WIM_Date(WIM_Data.timeFormat, stamp);
		end
	end
	return text;
end

--[ Conversation lines
--[ A ScrollingMessageFrame can't change a line once added, so each conversation keeps its last
--[ lines (as many as the frame holds) with the time they were sent/received. When the
--[ timestamp / date options change, the visible conversation is rewritten straight away and
--[ the others the next time they are shown, so only one window is redrawn at a time. The same
--[ happens after midnight while "Only previous days" is on, so yesterday's messages gain a date.
--[ line = { msg = text, color = colour key, kind = "live" | "hist" | nil, stamp = time() value,
--[          time / date = stored text of an old history entry that has no stamp }
WIM_CHAT_LINES = 128; --[ = maxLines of the conversation's ScrollingMessageFrame

function WIM_ChatLineColor(key)
	if(key == "histIn") then
		return WIM_Data.historySettings.colorIn;
	elseif(key == "histOut") then
		return WIM_Data.historySettings.colorOut;
	end
	return WIM_Data.displayColors[key] or WIM_Data.displayColors.sysMsg;
end

function WIM_ChatLineText(line)
	local stamp = nil;
	if(line.kind == "live") then
		stamp = WIM_FormatStamp(line.stamp);
		if(stamp) then
			return "|cff"..WIM_RGBtoHex(WIM_Data.displayColors.sysMsg.r, WIM_Data.displayColors.sysMsg.g, WIM_Data.displayColors.sysMsg.b)..stamp.."|r "..line.msg;
		end
	elseif(line.kind == "hist") then
		if(line.stamp) then
			stamp = WIM_FormatStamp(line.stamp);
		else
			--[ (no time() value saved: fall back to the stored text)
			if(WIM_Data.showTimeStamps) then
				stamp = line.time;
			end
			if(WIM_Data.showDate and line.date and not (WIM_Data.dateOnlyOld and line.date == date("%m/%d/%y"))) then
				if(stamp) then stamp = line.date.." "..stamp; else stamp = line.date; end
			end
		end
		if(stamp) then
			return stamp.." "..line.msg;
		end
	end
	return line.msg;
end

--[ notice a new day: with "Only previous days" on, existing stamps then need a date
local function WIM_ChatCheckDay(info)
	local today = date("%Y%m%d");
	if(info.stampDay ~= today) then
		if(info.stampDay and WIM_Data.showDate and WIM_Data.dateOnlyOld) then
			info.stampDirty = true;
		end
		info.stampDay = today;
	end
end

function WIM_ChatAdd(user, line)
	local info = WIM_Windows[user];
	local box = getglobal(info.frame.."ScrollingMessageFrame");
	local lines = info.lines;
	if(not lines) then
		lines = {};
		info.lines = lines;
	end
	WIM_ChatCheckDay(info);
	if(info.stampDirty and box:IsVisible()) then
		WIM_ChatRestamp(user);
	end
	tinsert(lines, line);
	if(table.getn(lines) > WIM_CHAT_LINES) then
		table.remove(lines, 1);
	end
	local c = WIM_ChatLineColor(line.color);
	box:AddMessage(WIM_ChatLineText(line), c.r, c.g, c.b);
end

--[ rewrite a conversation with the current timestamp / date settings
function WIM_ChatRestamp(user)
	local info = WIM_Windows[user];
	if(not info) then
		return;
	end
	info.stampDirty = nil;
	info.stampDay = date("%Y%m%d");
	local lines = info.lines;
	if(not lines) then
		return;
	end
	local box = getglobal(info.frame.."ScrollingMessageFrame");
	box:Clear();
	for i = 1, table.getn(lines) do
		local c = WIM_ChatLineColor(lines[i].color);
		box:AddMessage(WIM_ChatLineText(lines[i]), c.r, c.g, c.b);
	end
	WIM_UpdateScrollBars(box);
end

--[ the timestamp / date settings changed
function WIM_ChatRestampAll()
	for user, info in pairs(WIM_Windows) do
		if(getglobal(info.frame):IsVisible()) then
			WIM_ChatRestamp(user);
		else
			info.stampDirty = true;
		end
	end
end

--[ a conversation is being shown: catch up if the settings or the day changed meanwhile
function WIM_ChatOnShow(user)
	local info = WIM_Windows[user];
	if(not info) then
		return;
	end
	WIM_ChatCheckDay(info);
	if(info.stampDirty) then
		WIM_ChatRestamp(user);
	end
end

function WIM_getTimeStamp()
	local text = WIM_FormatStamp(time());
	if(text) then
		return "|cff"..WIM_RGBtoHex(WIM_Data.displayColors.sysMsg.r, WIM_Data.displayColors.sysMsg.g, WIM_Data.displayColors.sysMsg.b)..text.."|r ";
	else
		return "";
	end
end

function WIM_Bindings_EnableWIM()
	WIM_SetWIM_Enabled(not WIM_Data.enableWIM);
end

function WIM_SetWIM_Enabled(YesOrNo)
	WIM_Data.enableWIM = YesOrNo
	WIM_Icon_DropDown_Update();
end

function WIM_LoadShortcutFrame(theFrame)
	local tFrame = theFrame or this;
	if(tFrame.shortcutsLoaded) then
		return; --[ called on every OnShow (= every tab switch), but only needs doing once per window
	end
	tFrame.shortcutsLoaded = true;
	local tButtons = {
		{
			icon = "Interface\\Icons\\Ability_Hunter_AimedShot",
			cmd		= "target",
			tooltip = WIM_L_TARGET
		},
		{
			icon = "Interface\\Icons\\Spell_Holy_BlessingOfStrength",
			cmd		= "invite",
			tooltip = WIM_L_INVITE
		},
		{
			icon = "Interface\\Icons\\INV_Misc_Bag_10_Blue",
			cmd		= "trade",
			tooltip = WIM_L_TRADE
		},
		{
			icon = "Interface\\Icons\\INV_Helmet_44",
			cmd		= "inspect",
			tooltip = WIM_L_INSPECT
		},
		{
			icon = "Interface\\Icons\\Ability_Physical_Taunt",
			cmd		= "ignore",
			tooltip = WIM_L_IGNORE
		},
	};
	for i=1,5 do
		getglobal(tFrame:GetName().."ShortcutFrameButton"..i.."Icon"):SetTexture(tButtons[i].icon);
		getglobal(tFrame:GetName().."ShortcutFrameButton"..i).cmd = tButtons[i].cmd;
		getglobal(tFrame:GetName().."ShortcutFrameButton"..i).tooltip = tButtons[i].tooltip;
	end
	getglobal(tFrame:GetName().."ShortcutFrame"):SetScale(.75);
end

function WIM_ShorcutButton_Clicked()
	local cmd = this.cmd;
	local theUser = this:GetParent():GetParent().theUser;
	if(cmd == "target") then
		TargetByName(theUser, true)
	elseif(cmd == "invite") then
		InviteByName(theUser)
	elseif(cmd == "trade") then
		TargetByName(theUser, true)
		InitiateTrade("target")
	elseif(cmd == "inspect") then
		TargetByName(theUser, true)
		InspectUnit("target")
	elseif(cmd == "ignore") then
		getglobal(this:GetParent():GetParent():GetName().."IgnoreConfirm"):Show();
	end
end

function WIM_GetAlias(theUser, nameOnly)
	if(WIM_Data.enableAlias and WIM_Alias[theUser] ~= nil) then
		if(WIM_Data.aliasAsComment) then
			if(nameOnly) then
				return theUser;
			else
				return theUser.." |cffffffff- "..WIM_Alias[theUser].."|r";
			end
		else
			return WIM_Alias[theUser];
		end
	else
		return theUser;
	end
end


function WIM_FilterResult(theMSG)
	if(WIM_Data.enableFilter) then
		local key, a, b;
		for key in WIM_Filters do
			if(strfind(strlower(theMSG), strlower(key)) ~= nil) then
				if(WIM_Filters[key] == "Ignore") then
					return 1;
				elseif(WIM_Filters[key] == "Block") then
					return 2;
				elseif(WIM_Filters[key] == "Close") then
					return 3; --[ only acted on for whispers you send (WIM_AutoClose)
				elseif(WIM_Filters[key] == "No Popup") then
					return 4; --[ shown in the conversation, but never opens the window
				end
			end
		end
		return 0;
	else
		return 0;
	end
end

function WIM_CanRecordUser(theUser)
	if(WIM_Data.historySettings.recordEveryone) then
		return true;
	else
		if(WIM_Data.historySettings.recordFriends and WIM_FriendList[theUser]) then
			return true;
		elseif(WIM_Data.historySettings.recordGuild and WIM_GuildList[theUser]) then
			return true;
		end
	end
	return false;
end

function WIM_AddToHistory(theUser, userFrom, theMessage, isMsgIn)
	local tmpEntry = {};
	if(WIM_Data.enableHistory) then --[if history is enabled
		if(WIM_CanRecordUser(theUser)) then --[if record user
			if(WIM_Windows[theUser]) then --[ (there is no window when an auto-closed whisper is recorded)
				getglobal(WIM_Windows[theUser].frame.."HistoryButton"):Show();
			end
			tmpEntry["stamp"] = time();
			tmpEntry["date"] = date("%m/%d/%y");
			tmpEntry["time"] = date("%H:%M");
			tmpEntry["msg"] = WIM_ConvertURLtoLinks(theMessage);
			tmpEntry["from"] = userFrom;
			-- Save GM status in history
			if WIM_PlayerCache[userFrom] and WIM_PlayerCache[userFrom].isGM then
				tmpEntry["isGM"] = true;
			end
			if(isMsgIn) then
				tmpEntry["type"] = 2;
			else
				tmpEntry["type"] = 1;
			end
			if(WIM_History[theUser] == nil) then
				WIM_History[theUser] = {};
			end
			table.insert(WIM_History[theUser], tmpEntry);
			
			if(WIM_Data.historySettings.maxMsg.enabled) then
				local tOver = table.getn(WIM_History[theUser]) - WIM_Data.historySettings.maxMsg.count;
				if(tOver > 0) then
					for i = 1, tOver do 
						table.remove(WIM_History[theUser], 1);
					end
				end
			end
			if(WIM_Options:IsVisible()) then
				WIM_HistoryScrollBar_Update();
			end
		end
	end
end

function WIM_SortHistory(a, b)
	if(a.stamp < b.stamp) then
		return true;
	else
		return false;
	end
end

function WIM_DisplayHistory(theUser)
	if(WIM_History[theUser] and WIM_Data.enableHistory and WIM_Data.historySettings.popWin.enabled) then
		table.sort(WIM_History[theUser], WIM_SortHistory);
		for i=table.getn(WIM_History[theUser])-WIM_Data.historySettings.popWin.count-1, table.getn(WIM_History[theUser]) do
			local entry = WIM_History[theUser][i];
			if(entry and (entry.type == 1 or entry.type == 2)) then
				-- Include <GM> tag if sender was GM
				local displayName = WIM_GetAlias(entry.from, true);
				if entry.isGM then
					displayName = "<GM>"..displayName;
				end
				msg = "|Hplayer:"..entry.from.."|h["..displayName.."]|h: "..entry.msg;
				local color = "histIn";
				if(entry.type == 2) then color = "histOut"; end
				--[ the date / time in front is added (and redone) by WIM_ChatLineText
				WIM_ChatAdd(theUser, { kind = "hist", stamp = entry.stamp, time = entry.time, date = entry.date, msg = msg, color = color });
			end
		end
	end
end

function WIM_LoadDefaultFilters()
	WIM_Filters = {};
	WIM_Filters["^LVBM"] 					= "Ignore";
	WIM_Filters["^YOU ARE BEING WATCHED!"] 	= "Ignore";
	WIM_Filters["^YOU ARE MARKED!"] 		= "Ignore";
	WIM_Filters["^YOU ARE CURSED!"] 		= "Ignore";
	WIM_Filters["^YOU HAVE THE PLAGUE!"] 	= "Ignore";
	WIM_Filters["^YOU ARE BURNING!"] 		= "Ignore";
	WIM_Filters["^YOU ARE THE BOMB!"] 		= "Ignore";
	WIM_Filters["VOLATILE INFECTION"] 		= "Ignore";
	WIM_Filters["^<GA"]						= "Block";
	WIM_Filters["USD"]						= "Block";
	WIM_Filters["W@W"]						= "Block";
	WIM_Filters["C@M"]						= "Block";
	WIM_Filters["G4"]						= "Block";
	WIM_Filters["G="]						= "Block";
	WIM_Filters[">>"]						= "Ignore";
	WIM_Filters[">>>"]						= "Ignore";
	WIM_Filters["OKO"]						= "Block";
	WIM_Filters["GAMES"]					= "Block";
	WIM_Filters["NOST"]						= "Ignore";
	WIM_Filters["DOLLARS"]					= "Block";
	WIM_Filters["CQM"]						= "Block";
	WIM_Filters["SERVICE"]					= "Ignore";
	WIM_Filters["CHEAP"]					= "Block";
	WIM_Filters["WWW"]						= "Block";
	WIM_Filters["1-60"]						= "Block";
--	WIM_Filters[""]						= "Ignore";
	
	WIM_FilteringScrollBar_Update();
end

function WIM_LoadGuildList()
	WIM_GuildList = {};
	if(IsInGuild()) then
		for i=1, GetNumGuildMembers(true) do 
			local name, junk = GetGuildRosterInfo(i);
			if(name) then
				WIM_GuildList[name] = "1"; --[set place holder for quick lookup
			end
		end
	end
end

function WIM_LoadFriendList()
	WIM_FriendList = {};
	for i=1, GetNumFriends() do 
		local name, junk = GetFriendInfo(i);
		if(name) then
			WIM_FriendList[name] = "1"; --[set place holder for quick lookup
		end
	end
end

function WIM_HistoryPurge()
	if(WIM_Data.historySettings.autoDelete.enabled) then
		local delCount = 0;
		local eldestTime = time() - (60 * 60 * 24 * WIM_Data.historySettings.autoDelete.days);
		for key in WIM_History do
			if(WIM_History[key][1]) then
				while(WIM_History[key][1].stamp < eldestTime) do
					table.remove(WIM_History[key], 1);
					delCount = delCount + 1;
					if(table.getn(WIM_History[key]) == 0) then
						WIM_History[key] = nil;
						break;
					end
				end
			end
		end
		if(delCount > 0) then
			DEFAULT_CHAT_FRAME:AddMessage("[WIM]: Purged "..delCount.." out-dated messages from history.");
		end
	end
end

function WIM_ToggleWindow_OnUpdate(elapsedTime)

	WIM_ToggleWindow_Timer = WIM_ToggleWindow_Timer + elapsedTime; 	

	while (WIM_ToggleWindow_Timer > 1) do
		WIM_ToggleWindow:Hide();
		WIM_ToggleWindow_Timer = 0;
	end
end

function WIM_RecentListAdd(theUser)
	for i=1, table.getn(WIM_RecentList) do 
		if(string.upper(WIM_RecentList[i]) == string.upper(theUser)) then
			table.remove(WIM_RecentList, i);
			break;
		end
	end
	table.insert(WIM_RecentList, 1, theUser);
end

function WIM_ToggleWindow_Toggle()
	if(table.getn(WIM_RecentList) == 0) then
		return;
	end
	
	if(WIM_RecentList[WIM_ToggleWindow_Index] == nil) then
		WIM_ToggleWindow_Index = 1;
	end
	
	WIM_ToggleWindowUser:SetText(WIM_GetAlias(WIM_RecentList[WIM_ToggleWindow_Index], true));
	WIM_ToggleWindow.theUser = WIM_RecentList[WIM_ToggleWindow_Index];
	WIM_ToggleWindowCount:SetText("Recent Conversation "..WIM_ToggleWindow_Index.." of "..table.getn(WIM_RecentList));
	if(WIM_Windows[WIM_RecentList[WIM_ToggleWindow_Index]]) then
		if(WIM_Windows[WIM_RecentList[WIM_ToggleWindow_Index]].newMSG) then
			WIM_ToggleWindowStatus:SetText("New message!");
			WIM_ToggleWindowIconNew:Show();
			WIM_ToggleWindowIconRead:Hide();
		else
			WIM_ToggleWindowStatus:SetText("No new messages.");
			WIM_ToggleWindowIconRead:Show();
			WIM_ToggleWindowIconNew:Hide();
		end
	else
		WIM_ToggleWindowStatus:SetText("Conversation closed.");
		WIM_ToggleWindowIconRead:Show();
		WIM_ToggleWindowIconNew:Hide();
	end
	WIM_ToggleWindow_Timer = 0;
	WIM_ToggleWindow:Show();
	WIM_ToggleWindow_Index = WIM_ToggleWindow_Index + 1;
end

function WIM_Split(theString, thePattern)
	local t = {n = 0}
	local fpat = "(.-)"..thePattern
	local last_end = 1
	local s,e,cap = string.find(theString, fpat, 1)
	while s ~= nil do
		if s~=1 or cap~="" then
		table.insert(t,cap)
		end
		last_end = e+1
		s,e,cap = string.find(theString, fpat, last_end)
	end
	if last_end<=string.len(theString) then
		cap = string.sub(theString,last_end)
		table.insert(t,cap)
	end
	return t
end

function WIM_WindowOnShow()
end
