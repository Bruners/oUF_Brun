--[[-------------------------------------------------------------------------
  Copyright (c) Lasse G. Brun. All rights reserved.
  Licensed under the MIT License. See LICENSE in the project root.
---------------------------------------------------------------------------]]

local _, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "oUF_Brun requires oUF to be loaded.")

local issecretvalue = _G.issecretvalue or function() return false end
local isForever = (WOW_PROJECT_ID ~= nil and WOW_PROJECT_ID == _G.WOW_PROJECT_CAMELOT) or (GameVersion and GameVersion.Forever)
local UnitHealth, UnitHealthMax = _G.UnitHealth, _G.UnitHealthMax
local UnitPower, UnitPowerMax = _G.UnitPower, _G.UnitPowerMax
local UnitExists, UnitIsFriend, UnitCanAttack = _G.UnitExists, _G.UnitIsFriend, _G.UnitCanAttack
local UnitIsPlayer, UnitIsConnected, UnitIsDead, UnitIsGhost = _G.UnitIsPlayer, _G.UnitIsConnected, _G.UnitIsDead, _G.UnitIsGhost
local UnitName, UnitNameUnmodified, UnitClass, UnitRace = _G.UnitName, _G.UnitNameUnmodified, _G.UnitClass, _G.UnitRace
local format, floor = string.format, math.floor
local CreateAbbreviateConfig, AbbreviateNumbers = _G.CreateAbbreviateConfig, _G.AbbreviateNumbers
local WrapString = C_StringUtil and C_StringUtil.WrapString
local TruncateWhenZero = C_StringUtil and C_StringUtil.TruncateWhenZero
local StripHyperlinks = C_StringUtil and C_StringUtil.StripHyperlinks
local GetContentDifficultyCreatureForPlayer = C_PlayerInfo and C_PlayerInfo.GetContentDifficultyCreatureForPlayer
local GetDifficultyColor = _G.GetDifficultyColor

local NumberAbbrConfig = CreateAbbreviateConfig and {
	config = CreateAbbreviateConfig({
		{ breakpoint = 1e9, abbreviation = "b", significandDivisor = 1e5, fractionDivisor = 1e4, abbreviationIsGlobal = false },
		{ breakpoint = 1e6, abbreviation = "m", significandDivisor = 1e4, fractionDivisor = 1e2, abbreviationIsGlobal = false },
		{ breakpoint = 1e5, abbreviation = "k", significandDivisor = 1e3, fractionDivisor = 1, abbreviationIsGlobal = false },
		{ breakpoint = 1e4, abbreviation = "k", significandDivisor = 1e2, fractionDivisor = 1e1, abbreviationIsGlobal = false },
	})
}

-- Truncate UTF-8 strings safely by character count rather than byte length to prevent broken multi-byte glyphs.
local function utf8sub(str, maxChars, dots)
	if not str or issecretvalue(str) then
		return str or ""
	end
	local bytes = #str
	if bytes <= maxChars then
		return str
	end

	local len, pos = 0, 1
	while pos <= bytes do
		len = len + 1
		local c = str:byte(pos)
		pos = pos + (c < 192 and 1 or (c < 224 and 2 or (c < 240 and 3 or 4)))
		if len == maxChars then break end
	end

	if len == maxChars and pos <= bytes then
		return str:sub(1, pos - 1) .. (dots and "..." or "")
	end
	return str
end

local function siValue(val)
	if val == nil then return 0 end
	if AbbreviateNumbers and NumberAbbrConfig then
		return AbbreviateNumbers(val, NumberAbbrConfig)
	end
	if issecretvalue(val) then
		return val
	end
	if val >= 1e6 then
		return ("%.1f"):format(val / 1e6):gsub("%.", "m")
	elseif val >= 1e4 then
		return ("%.1f"):format(val / 1e3):gsub("%.", "k")
	end
	return val
end
ns.siValue = siValue

-- Secret-safe zero-suppression: returns "" when amount is 0, or `text` when amount > 0.
local function FormatZero(amount, text)
	if WrapString and TruncateWhenZero and StripHyperlinks then
		local link = WrapString(TruncateWhenZero(amount), "|Hitem:", string.format("|h%s|h", text))
		return StripHyperlinks(link, true, false, false, false, true)
	end
	return TruncateWhenZero and TruncateWhenZero(amount) or text
end
ns.FormatZero = FormatZero

local function RegisterTag(name, events, fn)
	oUF.Tags.Methods[name] = fn
	oUF.Tags.Events[name] = events
end

RegisterTag("brunhp", "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION", function(u)
	local m, n = UnitHealthMax(u), UnitHealth(u)
	if not m then return end
	if issecretvalue(m) or issecretvalue(n) then
		if UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
			return format("%s | %d%%", siValue(n), UnitHealthPercent(u, true, CurveConstants.ScaleTo100))
		end
		return siValue(n)
	end
	return m == 0 and 0
		or (not UnitIsFriend("player", u) and format("%s | %d%%", siValue(n), n / m * 100))
		or m ~= n and format("|cffff8585-%s|r  %s/%s", siValue(m - n), siValue(n), siValue(m))
		or siValue(m)
end)

RegisterTag("brunhppp", "UNIT_HEALTH UNIT_MAXHEALTH UNIT_POWER_UPDATE", function(u)
	return format("%s | %s", siValue(UnitPower(u)), siValue(UnitHealth(u)))
end)

RegisterTag("brunminushp", "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION", function(u)
	local m, n = UnitHealthMax(u), UnitHealth(u)
	if not m then return end
	if issecretvalue(m) or issecretvalue(n) then
		local missing = UnitHealthMissing and UnitHealthMissing(u)
		if missing then
			return FormatZero(missing, format("|cffff8585-%s|r", siValue(missing)))
		end
		return siValue(n)
	end
	return m == 0 and 0
		or n ~= m and format("|cffff8585-%s|r", siValue(m - n))
		or siValue(m)
end)

RegisterTag("brunpp", "UNIT_POWER_FREQUENT UNIT_MAXPOWER UNIT_DISPLAYPOWER UNIT_CONNECTION", function(u)
	local m, n = UnitPowerMax(u), UnitPower(u)
	if not m then return end
	if issecretvalue(m) or issecretvalue(n) then
		return FormatZero(n, format("%s/%s", siValue(n), siValue(m)))
	end
	return n == 0 and ""
		or m == 0 and 0
		or n ~= m and format("%s/%s", siValue(n), siValue(m))
		or siValue(m)
end)

local function GetFormattedUnitName(u, r, maxChars, dots, firstWordOnly)
	local unit = r or u
	if not unit or not UnitExists(unit) then return "" end

	local baseName = (UnitNameUnmodified and UnitNameUnmodified(unit)) or UnitName(unit)
	if not baseName then return "" end
	if issecretvalue(baseName) then return baseName end
	if baseName == "" then return "" end

	local name = baseName
	if not (isForever and ns.firstNameOnly and (UnitIsPlayer(unit) or (UnitInPartyIsAI and UnitInPartyIsAI(unit)))) then
		local fullName
		if NameUtil then
			if NameUtil.FormatUnitNameForDisplay then
				fullName = NameUtil.FormatUnitNameForDisplay(unit)
			elseif NameUtil.GetUnmodifiedUnitFullName then
				fullName = NameUtil.GetUnmodifiedUnitFullName(unit)
			end
		end

		if type(fullName) == "string" and not issecretvalue(fullName) and fullName ~= "" then
			-- Deduplicate if Forever engine returned "First First" for characters without surnames
			local first, last = fullName:match("^(%S+)%s+(%S+)$")
			if first and last and first == last then
				fullName = first
			end
			-- Verify fullName actually belongs to this unit (contains or starts with baseName)
			if fullName:find(baseName, 1, true) then
				name = fullName
			end
		end
	end

	if firstWordOnly and type(name) == "string" then
		local first = name:match("^(%S+)")
		if first then
			name = first
		end
	end

	return utf8sub(name, maxChars, dots)
end

RegisterTag("ShortName", "UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE UNIT_CONNECTION PARTY_MEMBER_ENABLE PARTY_MEMBER_DISABLE", function(u, r)
	return GetFormattedUnitName(u, r, 8, false, true)
end)

RegisterTag("NormalName", "UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE UNIT_CONNECTION PARTY_MEMBER_ENABLE PARTY_MEMBER_DISABLE", function(u, r)
	return GetFormattedUnitName(u, r, 27, true)
end)

RegisterTag("brunraid_name", "UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE UNIT_CONNECTION PARTY_MEMBER_ENABLE PARTY_MEMBER_DISABLE", function(u, r)
	return GetFormattedUnitName(u, r, 4, false, true)
end)

RegisterTag("brunraid_status", "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION PLAYER_FLAGS_CHANGED", function(u)
	local connected = UnitIsConnected(u)
	if not issecretvalue(connected) and not connected then
		return "Offl"
	end
	local dead = UnitIsDead(u)
	if not issecretvalue(dead) and dead then
		return "Dead"
	end
	local ghost = UnitIsGhost(u)
	if not issecretvalue(ghost) and ghost then
		return "Ghst"
	end
	local m, n = UnitHealthMax(u), UnitHealth(u)
	if not m then return end
	if issecretvalue(m) or issecretvalue(n) then
		if UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
			return string.format("%d%%", UnitHealthPercent(u, true, CurveConstants.ScaleTo100))
		end
		return siValue(n)
	end
	return m == 0 and "0%" or string.format("%d%%", math.floor(n / m * 100))
end)

RegisterTag("afkdnd", "PLAYER_FLAGS_CHANGED", function(u)
	local isAFK = UnitIsAFK(u)
	local isDND = UnitIsDND(u)
	if issecretvalue(isAFK) or issecretvalue(isDND) then return end
	return isAFK and "|cffffff00<A>|r" or isDND and "|cffffff00<D>|r"
end)

local SHORT_RACE_NAMES = {
	["Windshaper Skyborne"] = "Skyborne",
	["High Order Skyborne"] = "Skyborne",
	["Lightforged Draenei"] = "LF Draenei",
	["Highmountain Tauren"] = "HM Tauren",
	["Dark Iron Dwarf"] = "DI Dwarf",
	["Zandalari Troll"] = "Za Troll",
	["Not specified"] = "Unknown",
	["Non-combat Pet"] = "Critter",
}

RegisterTag("smarterrace", "UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE", function(u)
	local race = (UnitIsPlayer(u) and UnitRace(u)) or UnitCreatureFamily(u) or UnitCreatureType(u)
	if ns.shortRaceNames and type(race) == "string" and not issecretvalue(race) then
		if SHORT_RACE_NAMES[race] then
			return SHORT_RACE_NAMES[race]
		elseif race:find("Skyborne", 1, true) then
			return "Skyborne"
		end
	end
	return race
end)

local classTagCache = {}

function ns.InvalidateClassTagCache()
	table.wipe(classTagCache)
end

RegisterTag("brunclass", "UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE UNIT_CONNECTION", function(u)
	if not ns.showPlayerClass or not u or not UnitExists(u) then return "" end
	if not (UnitIsPlayer(u) or (UnitInPartyIsAI and UnitInPartyIsAI(u))) then return "" end

	local className, classToken = UnitClass(u)
	if not className or issecretvalue(className) or className == "" then return "" end

	if ns.colorPlayerClass == false then
		local cacheKey = "W:" .. className
		local cached = classTagCache[cacheKey]
		if not cached then
			cached = " |cffffffff" .. className .. "|r"
			classTagCache[cacheKey] = cached
		end
		return cached
	end

	local validToken = (type(classToken) == "string" and not issecretvalue(classToken) and classToken ~= "") and classToken or nil
	local cacheKey = validToken and (validToken .. ":" .. className) or nil
	if cacheKey and classTagCache[cacheKey] then
		return classTagCache[cacheKey]
	end

	local r, g, b = 1, 1, 1
	if validToken then
		local colorObj = oUF.colors and oUF.colors.class and oUF.colors.class[validToken]
		if colorObj then
			if colorObj.GetRGB then
				r, g, b = colorObj:GetRGB()
			elseif colorObj[1] then
				r, g, b = colorObj[1], colorObj[2], colorObj[3]
			end
		elseif ns.GetDefaultClassColor then
			r, g, b = ns.GetDefaultClassColor(validToken)
		end
	end
	local formatted = format(" |cff%02x%02x%02x%s|r", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5), className)
	if cacheKey then
		classTagCache[cacheKey] = formatted
	end
	return formatted
end)

local function GetGreenRange()
	if C_QuestLog and C_QuestLog.GetTrivialRange then
		return C_QuestLog.GetTrivialRange()
	elseif GetQuestGreenRange then
		return GetQuestGreenRange()
	elseif UnitQuestTrivialLevelRange then
		return UnitQuestTrivialLevelRange("player")
	end
	return 6
end

oUF.Tags.SharedEvents.PLAYER_LEVEL_CHANGED = true
oUF.Tags.SharedEvents.GROUP_ROSTER_UPDATE = true
oUF.Tags.SharedEvents.PARTY_MEMBER_ENABLE = true
oUF.Tags.SharedEvents.PARTY_MEMBER_DISABLE = true

RegisterTag("difficulty", "UNIT_FACTION UNIT_LEVEL PLAYER_LEVEL_UP PLAYER_LEVEL_CHANGED", function(u)
	if not ns.friendlyLevelUseDifficulty and u then
		local isFriend = UnitIsFriend("player", u)
		local canAttack = UnitCanAttack("player", u)
		if not issecretvalue(isFriend) and isFriend and not issecretvalue(canAttack) and not canAttack then
			return ns.friendlyLevelColorHex or "|cffffff00"
		end
	end

	if GetContentDifficultyCreatureForPlayer and GetDifficultyColor then
		local diff = GetContentDifficultyCreatureForPlayer(u)
		if diff and not issecretvalue(diff) then
			local color = GetDifficultyColor(diff)
			if color then
				return Hex(color.r, color.g, color.b)
			end
		end
	end

	local l = UnitEffectiveLevel(u)
	if not l or issecretvalue(l) then
		return Hex(GetCreatureDifficultyColor(999))
	end
	if isForever then
		if l <= 0 then
			return Hex(QuestDifficultyColors["impossible"])
		end
		local levelDiff = l - UnitEffectiveLevel("player")
		if levelDiff >= 5 then
			return Hex(QuestDifficultyColors["impossible"])
		elseif levelDiff >= 3 then
			return Hex(QuestDifficultyColors["verydifficult"])
		elseif levelDiff >= -2 then
			return Hex(QuestDifficultyColors["difficult"])
		elseif -levelDiff <= GetGreenRange() then
			return Hex(QuestDifficultyColors["standard"])
		else
			return Hex(QuestDifficultyColors["trivial"])
		end
	end
	return Hex(GetCreatureDifficultyColor(l > 0 and l or 999))
end)
