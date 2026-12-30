local _, HighLevelAlert = ...
HighLevelAlert:SetAddonOutput()
local hlaset = nil
local DEFAULT_WIDTH = 640
local DEFAULT_HEIGHT = 440
local MIN_WIDTH = 560
local MIN_HEIGHT = 300

function HighLevelAlert:ToggleSettings()
	if hlaset == nil then return end
	hlaset:Toggle()
end

local function GetSettingsTitle()
	return format("|T%s:16:16:0:0|t HighLevelAlert v%s", HighLevelAlert:GetAddonIcon(), HighLevelAlert:GetVersion())
end

local function GetCollapsed(key)
	if key == nil then return nil end
	if type(HLATAB) ~= "table" then return nil end
	if type(HLATAB["COLLAPSED"]) ~= "table" then return nil end
	return HLATAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
	if key == nil then return end
	if type(HLATAB) ~= "table" then return end
	if type(HLATAB["COLLAPSED"]) ~= "table" then HLATAB["COLLAPSED"] = {} end
	if collapsed then
		HLATAB["COLLAPSED"][key] = true
	else
		HLATAB["COLLAPSED"][key] = nil
	end
end

local function AddCategory(key, level, navIcon, navSection)
	hlaset:AddCategory({
		["label"] = "LID_" .. key,
		["key"] = key,
		["search"] = key,
		["level"] = level or 1,
		["navIcon"] = navIcon,
		["navSection"] = navSection
	})
end

local function AddCheckbox(key, default, func)
	return hlaset:AddCheckbox({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = HighLevelAlert:GV(HLATAB, key, default),
		["func"] = function(value)
			HighLevelAlert:SV(HLATAB, key, value)
			if func then func(value) end
			hlaset:UpdateDependencies()
		end
	})
end

local function AddSlider(key, default, min, max, step, decimals, func)
	return hlaset:AddSlider({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = HighLevelAlert:GV(HLATAB, key, default),
		["min"] = min,
		["max"] = max,
		["step"] = step,
		["decimals"] = decimals,
		["func"] = function(value)
			HighLevelAlert:SV(HLATAB, key, value)
			if func then func(value) end
		end
	})
end

function HighLevelAlert:InitSettings()
	HLATAB = HLATAB or {}
	HLATAB["WHATSNEW"] = HLATAB["WHATSNEW"] or {}
	HighLevelAlert:SetVersion()
	HighLevelAlert:InitLanguage({
		["getDB"] = function() return HLATAB end,
		["key"] = "LANGUAGE",
		["onChange"] = function()
			HighLevelAlert:UpdateFont()
			HighLevelAlert:UpdateText()
		end
	})

	HighLevelAlert:InitAddonDesign({
		["getDB"] = function() return HLATAB end,
		["key"] = "DESIGN",
		["default"] = "modern"
	})

	if HighLevelAlert.CreateUIWhatsNew then
		HighLevelAlert.WhatsNew = HighLevelAlert:CreateUIWhatsNew({
			["name"] = "HighLevelAlertWhatsNew",
			["title"] = GetSettingsTitle(),
			["db"] = HLATAB["WHATSNEW"],
			["since"] = "2026-12-28",
			["getSettings"] = function() return hlaset end
		})
	end

	HighLevelAlert:AddSlash("hla", HighLevelAlert.ToggleSettings)
	HighLevelAlert:AddSlash("highlevelalert", HighLevelAlert.ToggleSettings)
	hlaset = HighLevelAlert:CreateUIWindow({
		["name"] = "HighLevelAlertSettings",
		["pTab"] = {"CENTER"},
		["width"] = math.max(MIN_WIDTH, HighLevelAlert:GV(HLATAB, "WINDOWWIDTH", DEFAULT_WIDTH)),
		["height"] = math.max(MIN_HEIGHT, HighLevelAlert:GV(HLATAB, "WINDOWHEIGHT", DEFAULT_HEIGHT)),
		["minWidth"] = MIN_WIDTH,
		["minHeight"] = MIN_HEIGHT,
		["navigation"] = "pages",
		["navWidth"] = 192,
		["design"] = HighLevelAlert:GetDesign(),
		["onResize"] = function(width, height)
			HighLevelAlert:SV(HLATAB, "WINDOWWIDTH", width)
			HighLevelAlert:SV(HLATAB, "WINDOWHEIGHT", height)
		end,
		["getCollapsed"] = function(key) return GetCollapsed(key) end,
		["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
		["title"] = GetSettingsTitle()
	})

	hlaset:SuspendLayout()
	hlaset:AddSearch()
	hlaset:AddDiscordFooter("https://discord.gg/xncuPV4P")

	AddCategory("WARNINGS", 1, "Interface\\Icons\\Ability_Warrior_BattleShout", "LID_NAV_ALERTS")
	AddCheckbox("SHOWWARNINGFORPLAYERS", true, function() HighLevelAlert:RescanNamePlates() end)

	AddCategory("TEXT", 1, "Interface\\Icons\\INV_Misc_Note_01", "LID_NAV_DISPLAY")
	local showTextCb = AddCheckbox("SHOWTEXT", true, function() HighLevelAlert:UpdateText() end)
	local scaleSlider = AddSlider("TEXTSCALE", 1, 0.4, 2, 0.1, 1, function(value) HighLevelAlert:SetTextScale(value) end)
	hlaset:AddRequirement(scaleSlider, showTextCb)
	hlaset:AddDependency(scaleSlider, function() return HighLevelAlert:GV(HLATAB, "SHOWTEXT", true) == true end, 1)

	AddCategory("GENERAL", 1, "Interface\\Icons\\Trade_Engineering", "LID_NAV_ADDON")
	hlaset:AddAddonGeneralSettings({
		["getDB"] = function() return HLATAB end,
		["mmBtnName"] = "HighLevelAlert",
		["mmBtnKey"] = "MMBTN",
		["mmBtnDefault"] = HighLevelAlert:GetWoWBuild() ~= "RETAIL",
		["designAdded"] = "2026-12-28",
		["compAdded"] = "2026-12-28",
		["whatsNew"] = HighLevelAlert.WhatsNew,
		["whatsNewAdded"] = "2026-12-28"
	})

	hlaset:UpdateDependencies()
	hlaset:ResumeLayout()
	HighLevelAlert:CreateMinimapButton({
		["name"] = "HighLevelAlert",
		["icon"] = HighLevelAlert:GetAddonIcon(),
		["dbtab"] = HLATAB,
		["addoncompEnabled"] = HighLevelAlert:GV(HLATAB, "ADDONCOMPARTMENT", true),
		["vTT"] = {{format("|T%s:16:16:0:0|t HighLevelAlert", HighLevelAlert:GetAddonIcon()), "v" .. HighLevelAlert:GetVersion()}, {HighLevelAlert:Trans("LID_LEFTCLICK"), HighLevelAlert:Trans("LID_UNLOCKLOCKTEXT")}, {HighLevelAlert:Trans("LID_RIGHTCLICK"), HighLevelAlert:Trans("LID_OPENSETTINGS")}, {HighLevelAlert:Trans("LID_SHIFTRIGHTCLICK"), HighLevelAlert:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcL"] = function() HighLevelAlert:ToggleFrame() end,
		["funcR"] = function() HighLevelAlert:ToggleSettings() end,
		["funcSR"] = function()
			HighLevelAlert:SV(HLATAB, "MMBTN", false)
			HighLevelAlert:MSG(HighLevelAlert:Trans("LID_MMBTNHIDDEN"))
			HighLevelAlert:HideMMBtn("HighLevelAlert")
			if hlaset and hlaset.SyncMMBtn then hlaset:SyncMMBtn("HighLevelAlert", false) end
		end,
		["dbkey"] = "MMBTN"
	})

	if HighLevelAlert.WhatsNew then
		C_Timer.After(2, function()
			if HighLevelAlert.WhatsNew and not InCombatLockdown() then HighLevelAlert.WhatsNew:ShowIfNew() end
		end)
	end
end
