local _, HighLevelAlert = ...
local DEBUG = false
local COLR = "|cffff0000"
local COLY = "|cffffff00"
local LOCALE_FONTS = {
	ruRU = "Fonts\\FRIZQT___CYR.TTF",
	koKR = "Fonts\\2002.TTF",
	zhCN = "Fonts\\ARKai_T.ttf",
	zhTW = "Fonts\\bLEI00D.TTF",
}

local hla = CreateFrame("Frame", "HighLevelAlertFrame", UIParent)
hla:SetSize(200, 50)
hla:SetPoint("CENTER", 0, 240)
hla:Hide()
hla.text = hla:CreateFontString(nil, "ARTWORK", "GameFontNormal")
hla.text:SetPoint("CENTER", hla, "CENTER")
hla.text:SetWordWrap(false)
local DEFAULT_FONT = hla.text:GetFont() or STANDARD_TEXT_FONT
function HighLevelAlert:UpdateFont()
	local lang = HighLevelAlert.GetLanguage and HighLevelAlert:GetLanguage() or GetLocale()
	if lang ~= GetLocale() and LOCALE_FONTS[lang] and hla.text:SetFont(LOCALE_FONTS[lang], 42, "OUTLINE") then return end

	hla.text:SetFont(DEFAULT_FONT, 42, "OUTLINE")
end

HighLevelAlert:UpdateFont()
hla.text:SetText("")
function HighLevelAlert:SetShowText(val)
	if val then
		hla:Show()
	else
		hla:Hide()
	end
end

function HighLevelAlert:SetTextScale(val)
	if val then
		hla:SetScale(val)
	end
end

hla.texv = hla:CreateTexture(nil, "OVERLAY")
hla.texv:SetColorTexture(1, 1, 1, 1)
hla.texv:SetWidth(2)
hla.texv:SetPoint("TOP", hla, "TOP")
hla.texv:SetPoint("BOTTOM", hla, "BOTTOM")
hla.texh = hla:CreateTexture(nil, "OVERLAY")
hla.texh:SetColorTexture(1, 1, 1, 1)
hla.texh:SetHeight(2)
hla.texh:SetPoint("LEFT", hla, "LEFT")
hla.texh:SetPoint("RIGHT", hla, "RIGHT")
local texv = UIParent:CreateTexture(nil, "OVERLAY")
texv:SetColorTexture(1, 1, 1, 0.5)
texv:SetSize(2, UIParent:GetHeight())
texv:SetPoint("CENTER", UIParent, "CENTER")
texv:Hide()
local texh = UIParent:CreateTexture(nil, "OVERLAY")
texh:SetColorTexture(1, 1, 1, 0.5)
texh:SetSize(UIParent:GetWidth(), 2)
texh:SetPoint("CENTER", UIParent, "CENTER")
texh:Hide()
local hlaShown = nil
local fThink = CreateFrame("FRAME")
fThink:HookScript(
	"OnUpdate",
	function(self)
		if hla:IsShown() ~= hlaShown then
			hlaShown = hla:IsShown()
			local hlaMoving = hla.isMoving
			if hlaShown and hlaMoving then
				hla.texv:Show()
				hla.texh:Show()
				texv:Show()
				texh:Show()
			else
				hla.texv:Hide()
				hla.texh:Hide()
				texv:Hide()
				texh:Hide()
			end
		end
	end
)

function HighLevelAlert:SetPosition()
	local point, relativeTo, relativePoint, x, y = HLATAB.hlaPosition[1], HLATAB.hlaPosition[2], HLATAB.hlaPosition[3], HLATAB.hlaPosition[4], HLATAB.hlaPosition[5]
	x = HighLevelAlert:Grid(x, 10)
	y = HighLevelAlert:Grid(y, 10)
	hla:SetPoint(point, relativeTo, relativePoint, x, y)
end

hla:SetScript(
	"OnMouseDown",
	function(self, button)
		if button == "LeftButton" and not self.isMoving then
			if not HighLevelAlert:GV(HLATAB, "lockedText", true) then
				self:EnableMouse(true)
				self:SetMovable(true)
				self:StartMoving()
				self.isMoving = true
				HighLevelAlert:ShowGrid(self)
			else
				HighLevelAlert:MSG(HighLevelAlert:Trans("LID_HELPTEXTLOCKED"))
			end
		end
	end
)

hla:SetScript(
	"OnMouseUp",
	function(self, button)
		if button == "LeftButton" and self.isMoving then
			self:StopMovingOrSizing()
			self.isMoving = false
			local point, _, relPoint, x, y = self:GetPoint()
			x = HighLevelAlert:Grid(x, 10)
			y = HighLevelAlert:Grid(y, 10)
			HLATAB.hlaPosition = {point, "UIParent", relPoint, x, y}
			HighLevelAlert:SetPosition()
			HighLevelAlert:HideGrid(self)
		end
	end
)

function HighLevelAlert:ToggleFrame()
	if hla then
		HighLevelAlert:SV(HLATAB, "lockedText", not HighLevelAlert:GV(HLATAB, "lockedText", true))
		if HighLevelAlert:GV(HLATAB, "lockedText", true) then
			hla:EnableMouse(false)
			hla:SetMovable(false)
			HighLevelAlert:MSG(HighLevelAlert:Trans("LID_LOCKEDTEXT"))
		else
			hla:EnableMouse(true)
			hla:SetMovable(true)
			HighLevelAlert:MSG(HighLevelAlert:Trans("LID_UNLOCKEDTEXT"))
		end
	else
		C_Timer.After(
			1,
			function()
				HighLevelAlert:ToggleFrame()
			end
		)
	end
end

local trackedUnits = {}
local function ClassifyUnit(unit, playSound)
	if not unit or not HighLevelAlert:CanAccessValue(unit) then return end

	local level = UnitLevel(unit)
	local classification = UnitClassification(unit)
	local isEnemy = UnitIsEnemy("player", unit)
	local isPlayer = UnitIsPlayer(unit)
	if DEBUG then
		isEnemy = true
	end

	if not HighLevelAlert:CanAccessValues(level, classification, isEnemy, isPlayer) then return end

	local bucket = nil
	local soundKit = nil
	if level and isEnemy then
		local playerLevel = UnitLevel("player")
		if not HighLevelAlert:CanAccessValue(playerLevel) then return end

		local isElite = classification == "worldboss" or classification == "rareelite" or classification == "elite"
		local isSkull = level == -1 or level >= playerLevel + 10
		local isRed = level >= playerLevel + 3
		local isPvp = isPlayer and UnitIsPVP(unit)
		if isPlayer and HighLevelAlert:CanAccessValue(isPvp) and isPvp and HighLevelAlert:GV(HLATAB, "SHOWWARNINGFORPLAYERS", true) then
			bucket = "pvp"
			soundKit = SOUNDKIT.PVP_THROUGH_QUEUE or SOUNDKIT.RAID_WARNING
		elseif not isPlayer then
			if isSkull and isElite then
				bucket = "skullElite"
				soundKit = SOUNDKIT.RAID_WARNING
			elseif isSkull then
				bucket = "skull"
				soundKit = SOUNDKIT.READY_CHECK or SOUNDKIT.RAID_WARNING
			elseif isRed and isElite then
				bucket = "redElite"
				soundKit = SOUNDKIT.ALARM_CLOCK_WARNING_2 or SOUNDKIT.RAID_WARNING
			elseif isRed then
				bucket = "red"
				soundKit = SOUNDKIT.GS_LOGIN or SOUNDKIT.RAID_WARNING
			end
		end
	end

	local prevBucket = trackedUnits[unit]
	trackedUnits[unit] = bucket
	if playSound and bucket and bucket ~= prevBucket and soundKit and not UnitOnTaxi("player") then
		PlaySound(soundKit, "Ambience")
	end
end

function HighLevelAlert:UpdateText()
	local NPPvpCount = 0
	local NPSkullEliteCount = 0
	local NPSkullCount = 0
	local NPRedEliteCount = 0
	local NPRedCount = 0
	for unit, bucket in pairs(trackedUnits) do
		local exists = UnitExists(unit)
		if HighLevelAlert:CanAccessValue(exists) and not exists then
			trackedUnits[unit] = nil
		elseif bucket == "pvp" then
			NPPvpCount = NPPvpCount + 1
		elseif bucket == "skullElite" then
			NPSkullEliteCount = NPSkullEliteCount + 1
		elseif bucket == "skull" then
			NPSkullCount = NPSkullCount + 1
		elseif bucket == "redElite" then
			NPRedEliteCount = NPRedEliteCount + 1
		elseif bucket == "red" then
			NPRedCount = NPRedCount + 1
		end
	end

	local msg = nil
	if HLATAB and HLATAB["SHOWTEXT"] and not UnitOnTaxi("player") then
		if NPPvpCount > 0 then
			local key = NPPvpCount == 1 and "LID_PVPNEARBY" or "LID_PVPNEARBYS"
			msg = format("[%s%s|r] %s", COLR, HighLevelAlert:Trans("LID_WARNING"), format(HighLevelAlert:Trans(key), NPPvpCount))
		elseif NPSkullEliteCount > 0 then
			local key = NPSkullEliteCount == 1 and "LID_SKULLELITESNEARBY" or "LID_SKULLELITESNEARBYS"
			msg = format("[%s%s|r] %s", COLR, HighLevelAlert:Trans("LID_WARNING"), format(HighLevelAlert:Trans(key), NPSkullEliteCount, "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:0:0|t"))
		elseif NPSkullCount > 0 then
			local key = NPSkullCount == 1 and "LID_SKULLSNEARBY" or "LID_SKULLSNEARBYS"
			msg = format("[%s%s|r] %s", COLR, HighLevelAlert:Trans("LID_WARNING"), format(HighLevelAlert:Trans(key), NPSkullCount, "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:0:0|t"))
		elseif NPRedEliteCount > 0 then
			local key = NPRedEliteCount == 1 and "LID_REDELITESNEARBY" or "LID_REDELITESNEARBYS"
			msg = format("[%s%s|r] %s", COLY, HighLevelAlert:Trans("LID_CAUTION"), format(HighLevelAlert:Trans(key), NPRedEliteCount))
		elseif NPRedCount > 0 then
			local key = NPRedCount == 1 and "LID_REDSNEARBY" or "LID_REDSNEARBYS"
			msg = format("[%s%s|r] %s", COLY, HighLevelAlert:Trans("LID_CAUTION"), format(HighLevelAlert:Trans(key), NPRedCount))
		end
	end

	if msg then
		hla.text:SetText(msg)
		local textWidth = hla.text:GetStringWidth() or 0
		local textHeight = hla.text:GetStringHeight() or 0
		hla:SetSize(math.max(200, textWidth + 20), math.max(50, textHeight + 10))
		hla:Show()
	else
		hla.text:SetText("")
		hla:Hide()
	end
end

function HighLevelAlert:RescanNamePlates()
	wipe(trackedUnits)
	if C_NamePlate and C_NamePlate.GetNamePlates then
		for _, plate in ipairs(C_NamePlate.GetNamePlates(false)) do
			if plate and not (plate.IsForbidden and plate:IsForbidden()) then
				local unit = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
				if unit then
					ClassifyUnit(unit, false)
				end
			end
		end
	end

	HighLevelAlert:UpdateText()
end

hla:RegisterEvent("PLAYER_LOGIN")
hla:RegisterEvent("PLAYER_ENTERING_WORLD")
hla:RegisterEvent("NAME_PLATE_UNIT_ADDED")
hla:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
hla:SetScript(
	"OnEvent",
	function(self, event, ...)
		HLATAB = HLATAB or {}
		if event == "PLAYER_LOGIN" then
			hla:ClearAllPoints()
			if HLATAB.hlaPosition then
				HighLevelAlert:SetPosition()
			else
				hla:SetPoint("CENTER", UIParent, "CENTER", 0, 240)
			end

			if HighLevelAlert:GV(HLATAB, "lockedText", true) then
				hla:EnableMouse(false)
				hla:SetMovable(false)
			else
				hla:EnableMouse(true)
				hla:SetMovable(true)
			end

			for i = 1, 100 do
				if GetCVar("nameplateMaxDistance", i) ~= nil then
					local currentDist = tonumber(GetCVar("nameplateMaxDistance", i))
					if i > currentDist then
						SetCVar("nameplateMaxDistance", i)
						currentDist = tonumber(GetCVar("nameplateMaxDistance", i))
						if currentDist ~= i then break end
					end
				end
			end

			if GetCVarBool("nameplateShowAll") == false then
				HighLevelAlert:MSG(format(HighLevelAlert:Trans("LID_NPSCVAR"), UNIT_NAMEPLATES_AUTOMODE))
			end

			SetCVar("ShowClassColorInNameplate", 1)
			HLATAB["TEXTSCALE"] = HLATAB["TEXTSCALE"] or 1
			HighLevelAlert:SetTextScale(HLATAB["TEXTSCALE"])
			if HLATAB["SHOWTEXT"] == nil then
				HLATAB["SHOWTEXT"] = true
			end

			HighLevelAlert:InitSettings()
			HighLevelAlert:UpdateFont()
			HighLevelAlert:RescanNamePlates()
			self:UnregisterEvent("PLAYER_LOGIN")
		elseif event == "PLAYER_ENTERING_WORLD" then
			HighLevelAlert:RescanNamePlates()
		elseif event == "NAME_PLATE_UNIT_ADDED" then
			local unit = ...
			ClassifyUnit(unit, true)
			HighLevelAlert:UpdateText()
		elseif event == "NAME_PLATE_UNIT_REMOVED" then
			local unit = ...
			if unit and HighLevelAlert:CanAccessValue(unit) then
				trackedUnits[unit] = nil
			end

			HighLevelAlert:UpdateText()
		end
	end
)
