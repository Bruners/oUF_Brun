--[[-------------------------------------------------------------------------
  Copyright (c) Lasse G. Brun. All rights reserved.
  Licensed under the MIT License. See LICENSE in the project root.
---------------------------------------------------------------------------]]

local addonName, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "oUF_Brun requires oUF to be loaded.")

local LSM = assert(LibStub and LibStub("LibSharedMedia-3.0"), "oUF_Brun requires LibSharedMedia-3.0.")
local LDB = assert(LibStub("LibDataBroker-1.1"), "oUF_Brun requires LibDataBroker-1.1.")
local LDBIcon = assert(LibStub("LibDBIcon-1.0"), "oUF_Brun requires LibDBIcon-1.0.")
local LCG = assert(LibStub("LibCustomGlow-1.0"), "oUF_Brun requires LibCustomGlow-1.0.")
local LibSerialize = assert(LibStub("LibSerialize"), "oUF_Brun requires LibSerialize.")
local LibDeflate = assert(LibStub("LibDeflate"), "oUF_Brun requires LibDeflate.")

--===================================================--
-- Default Options & SavedVariables Accessors
--===================================================--

local DEFAULT_OPTIONS = {
	enableFader = true,
	fadeOutAlpha = 0.35,
	firstNameOnly = false,
	shortRaceNames = true,
	showPlayerClass = false,
	colorPlayerClass = true,
	desaturateOtherDebuffs = true,
	enableHealthPrediction = true,
	enableThreatHighlight = true,
	threatStyle = "backdrop",
	threatGlowSpeed = 0.25,
	threatGlowLines = 8,
	threatGlowThickness = 2,
	threatGlowScale = 1.0,
	threatGlowBorder = false,
	showTargetThreat = false,
	targetThreatRawPct = false,
	hideSelfInfo = true,
	hidePartyInRaid = false,
	partySpacing = 32,
	partyDebuffPosition = "right",
	showPartyPets = true,
	partyPetPosition = "below",
	partyPetSpacing = 4,
	partyPetOffset = 0,
	partyPetShowName = true,
	partyPetShowHealth = true,
	partyPetShowThreat = false,
	showPartyTargets = false,
	showTargetHighlight = true,
	rangeAlpha = 0.45,
	showRaidFrames = true,
	raidInParty = false,
	raidShowPrivateAuras = true,
	raidShowHoTs = false,
	raidSortByRole = false,
	raidGroupsPerRow = 5,
	raidMaxGroups = 8,
	raidSpacingX = 5,
	raidSpacingY = 3,
	enableNameplates = false,
	nameplateCastBar = true,
	nameplateShowDebuffs = true,
	nameplateShowLevel = true,
	nameplateShowHealth = true,
	nameplateColorThreat = true,
	nameplateTargetHighlight = true,
	nameplateWidth = 136,
	nameplateHeight = 14,
	nameplateAuraSize = 18,
	nameplateFontSize = 10,
	nameplateNonTargetAlpha = 0.75,
	enableClickCast = false,
	clickCastPlayer = false,
	clickCastTarget = false,
	clickCastFocus = false,
	clickCastTooltip = "modifier",
	showPortraits = false,
	showPartyPortraits = false,
	use2DPortraits = false,
	showBossFrames = true,
	bossSpacing = 48,
	showArenaFrames = false,
	arenaSpacing = 48,
	showTargetTarget = true,
	showTargetTargetTarget = true,
	enableTotemBar = true,
	hideCompactRaidManager = true,
	oUFRuneBar = false,
	removeBuffs = false,
	playerCastBar = true,
	targetCastBar = true,
	focusCastBar = true,
	partyCastBar = false,
	petCastBar = true,
	playerShowBuffs = true,
	playerShowDebuffs = true,
	targetShowBuffs = true,
	targetShowDebuffs = true,
	focusShowBuffs = true,
	focusShowDebuffs = true,
	partyShowBuffs = true,
	partyShowDebuffs = true,
	petShowAura = true,
	petShowDebuffs = false,
	bossShowBuffs = true,
	bossShowDebuffs = true,
	bossCastBar = true,
	showCastbarIcon = true,
	showCastbarLatency = true,
	auraSizeOffset = 0,
	highlightExpiringAuras = true,
	highlightDispellableDebuffs = true,
	dispelGlowStyle = "none",
	interruptCastGlow = false,
	interruptCastGlowStyle = "pixel",
	interruptCastGlowColor = "40d9ff",
	interruptCastGlowThickness = 2,
	enableSwingBar = true,
	enableManaRegenSpark = ((WOW_PROJECT_ID ~= nil and WOW_PROJECT_ID == _G.WOW_PROJECT_CAMELOT) or (GameVersion and GameVersion.Forever)) and true or false,
	enableEnergyTickSpark = ((WOW_PROJECT_ID ~= nil and WOW_PROJECT_ID == _G.WOW_PROJECT_CAMELOT) or (GameVersion and GameVersion.Forever)) and true or false,
	enableClassPower = true,
	useComboDots = false,
	playerWidth = 252,
	playerHeight = 35,
	targetWidth = 252,
	targetHeight = 35,
	partyWidth = 206,
	partyHeight = 35,
	partyPetWidth = 95,
	partyPetHeight = 15,
	raidWidth = 85,
	raidHeight = 24,
	focusWidth = 200,
	focusHeight = 30,
	totWidth = 167,
	totHeight = 25,
	petWidth = 152,
	petHeight = 15,
	bossWidth = 206,
	bossHeight = 35,
	arenaWidth = 206,
	arenaHeight = 35,
	swingWidth = 180,
	swingHeight = 10,
	playerAuraSize = 23,
	targetAuraSize = 23,
	focusAuraSize = 20,
	partyAuraSize = 19,
	healthColorMode = "class",
	healthColorPlayerOnly = false,
	friendlyLevelColor = "ffff00",
	friendlyLevelUseDifficulty = false,
	statusBarTexture = "oUF_Brun",
	healthBarTexture = "",
	powerBarTexture = "",
	castBarTexture = "",
	fontName = "oUF_Brun",
	healthBarFont = "",
	powerBarFont = "",
	castBarFont = "",
	fontOutline = "OUTLINE",
	fontSizeOffset = 0,
	fallbackFontSizeOffset = -2,
	barAlpha = 0.8,
	borderSize = 2,
	smoothBars = true,
	showMinimapIcon = true,
	showCompartmentIcon = false,
	enableLDBFeed = true,
}

ns.DEFAULT_OPTIONS = DEFAULT_OPTIONS

local function DeepCopyTable(src, seen)
	if type(src) ~= "table" then return src end
	seen = seen or {}
	if seen[src] then return seen[src] end
	local dst = {}
	seen[src] = dst
	for k, v in pairs(src) do
		dst[DeepCopyTable(k, seen)] = DeepCopyTable(v, seen)
	end
	return dst
end

local cachedDB, cachedProfile, cachedProfileName, cachedCharKey
local hydratedOptions = setmetatable({}, { __mode = "k" })

function ns.InvalidateProfileCache()
	cachedDB = nil
	cachedProfile = nil
	cachedProfileName = nil
	table.wipe(hydratedOptions)
end

function ns.GetCharacterKey()
	if cachedCharKey then
		return cachedCharKey
	end
	local name = UnitName and UnitName("player")
	local realm = (GetRealmName and GetRealmName()) or (GetNormalizedRealmName and GetNormalizedRealmName())
	local hasValidName = type(name) == "string" and name ~= "" and name ~= UNKNOWNOBJECT
	local hasRealm = type(realm) == "string" and realm ~= ""
	local key = hasValidName and (hasRealm and (name .. "-" .. realm) or name)
		or (hasRealm and ("Player-" .. realm) or "Player")
	if hasValidName and (hasRealm or (IsLoggedIn and IsLoggedIn())) then
		cachedCharKey = key
	end
	return key
end

local function EnsureProfileDB()
	if cachedProfile
		and cachedDB == oUF_BrunDB
		and type(oUF_BrunDB) == "table"
		and type(oUF_BrunDB.Profiles) == "table"
		and oUF_BrunDB.Profiles[cachedProfileName] == cachedProfile then
		return cachedProfile, cachedProfileName
	end

	if type(oUF_BrunDB) ~= "table" then oUF_BrunDB = {} end
	if type(oUF_BrunDB.Profiles) ~= "table" then
		oUF_BrunDB.Profiles = {
			Default = {
				Options = (type(oUF_BrunDB.Options) == "table") and oUF_BrunDB.Options or {},
				Positions = (type(oUF_BrunDB.Positions) == "table") and oUF_BrunDB.Positions or {},
				ClassColors = (type(oUF_BrunDB.ClassColors) == "table") and oUF_BrunDB.ClassColors or {},
				ClickCast = (type(oUF_BrunDB.ClickCast) == "table") and oUF_BrunDB.ClickCast or {},
			},
		}
		oUF_BrunDB.Options = nil
		oUF_BrunDB.Positions = nil
		oUF_BrunDB.ClassColors = nil
		oUF_BrunDB.ClickCast = nil
	end
	if type(oUF_BrunDB.Profiles.Default) ~= "table" then
		oUF_BrunDB.Profiles.Default = {}
	end
	if type(oUF_BrunDB.ProfileKeys) ~= "table" then
		oUF_BrunDB.ProfileKeys = {}
	end
	local charKey = ns.GetCharacterKey()
	local activeName = oUF_BrunDB.ProfileKeys[charKey]
	if (type(activeName) ~= "string" or activeName == "") and not charKey:find("-", 1, true) then
		local legacyName = oUF_BrunDB.ProfileKeys[charKey .. "-"]
		if type(legacyName) == "string" and legacyName ~= "" and type(oUF_BrunDB.Profiles[legacyName]) == "table" then
			activeName = legacyName
			oUF_BrunDB.ProfileKeys[charKey] = legacyName
			oUF_BrunDB.ProfileKeys[charKey .. "-"] = nil
		end
	end
	if type(activeName) ~= "string" or activeName == "" or type(oUF_BrunDB.Profiles[activeName]) ~= "table" then
		activeName = "Default"
		oUF_BrunDB.ProfileKeys[charKey] = activeName
	end
	local profile = oUF_BrunDB.Profiles[activeName]
	if type(profile.Options) ~= "table" then profile.Options = {} end
	if type(profile.Positions) ~= "table" then profile.Positions = {} end
	if type(profile.ClassColors) ~= "table" then profile.ClassColors = {} end
	if type(profile.ClickCast) ~= "table" then profile.ClickCast = {} end
	cachedDB = oUF_BrunDB
	cachedProfile = profile
	cachedProfileName = activeName
	return profile, activeName
end

function ns.GetActiveProfileName()
	local _, activeName = EnsureProfileDB()
	return activeName
end

function ns.GetProfileList()
	EnsureProfileDB()
	local names = {}
	for k in pairs(oUF_BrunDB.Profiles) do
		table.insert(names, k)
	end
	table.sort(names, function(a, b)
		if a == "Default" then return true end
		if b == "Default" then return false end
		return a < b
	end)
	return names
end

function ns.SwitchProfile(name)
	EnsureProfileDB()
	if type(name) ~= "string" or type(oUF_BrunDB.Profiles[name]) ~= "table" then
		return false
	end
	oUF_BrunDB.ProfileKeys[ns.GetCharacterKey()] = name
	ns.InvalidateProfileCache()
	if ns.ApplyProfilePositions then ns.ApplyProfilePositions() end
	if ns.ApplySavedOptions then ns.ApplySavedOptions() end
	return true
end

function ns.CreateProfile(name, copyCurrent)
	local curProfile = EnsureProfileDB()
	local trimmed = type(name) == "string" and name:match("^%s*(.-)%s*$") or ""
	if trimmed == "" or type(oUF_BrunDB.Profiles[trimmed]) == "table" then
		return false
	end
	if copyCurrent then
		oUF_BrunDB.Profiles[trimmed] = DeepCopyTable(curProfile)
	else
		oUF_BrunDB.Profiles[trimmed] = { Options = {}, Positions = {}, ClassColors = {}, ClickCast = {} }
	end
	ns.InvalidateProfileCache()
	return ns.SwitchProfile(trimmed)
end

function ns.CopyProfile(sourceName)
	local curProfile, activeName = EnsureProfileDB()
	if type(sourceName) ~= "string" or sourceName == activeName or type(oUF_BrunDB.Profiles[sourceName]) ~= "table" then
		return false
	end
	local src = oUF_BrunDB.Profiles[sourceName]
	curProfile.Options = DeepCopyTable(src.Options or {})
	curProfile.Positions = DeepCopyTable(src.Positions or {})
	curProfile.ClassColors = DeepCopyTable(src.ClassColors or {})
	curProfile.ClickCast = DeepCopyTable(src.ClickCast or {})
	ns.InvalidateProfileCache()
	if ns.ApplyProfilePositions then ns.ApplyProfilePositions() end
	if ns.ApplySavedOptions then ns.ApplySavedOptions() end
	return true
end

function ns.DeleteProfile(name)
	local _, activeName = EnsureProfileDB()
	if type(name) ~= "string" or name == "Default" or name == activeName or type(oUF_BrunDB.Profiles[name]) ~= "table" then
		return false
	end
	oUF_BrunDB.Profiles[name] = nil
	for charKey, mapped in pairs(oUF_BrunDB.ProfileKeys) do
		if mapped == name then
			oUF_BrunDB.ProfileKeys[charKey] = "Default"
		end
	end
	ns.InvalidateProfileCache()
	return true
end

function ns.ExportProfileString()
	local profile = EnsureProfileDB()
	local diffOpts = {}
	for k, v in pairs(profile.Options or {}) do
		if DEFAULT_OPTIONS[k] ~= nil and v ~= DEFAULT_OPTIONS[k] then
			diffOpts[k] = v
		end
	end
	local cleanPos = {}
	for k, p in pairs(profile.Positions or {}) do
		if type(p) == "table" and p.point then
			cleanPos[k] = {
				point = p.point,
				relativePoint = p.relativePoint or p.point,
				x = tonumber(p.x) or 0,
				y = tonumber(p.y) or 0,
			}
		end
	end
	local cleanColors = {}
	for k, c in pairs(profile.ClassColors or {}) do
		if type(c) == "table" then
			cleanColors[k] = { r = c.r or c[1] or 0.5, g = c.g or c[2] or 0.5, b = c.b or c[3] or 0.5 }
		end
	end
	local payload = {
		v = 2,
		o = diffOpts,
		p = cleanPos,
		c = cleanColors,
		k = DeepCopyTable(profile.ClickCast or {}),
	}
	local ok, ser = pcall(LibSerialize.Serialize, LibSerialize, payload)
	if not ok or type(ser) ~= "string" then
		return ""
	end
	local comp = LibDeflate:CompressDeflate(ser)
	local encoded = comp and LibDeflate:EncodeForPrint(comp)
	return encoded and ("OUFBRUN2:" .. encoded) or ""
end

function ns.ImportProfileString(str)
	if type(str) ~= "string" then
		return false, "Invalid profile string."
	end
	local trimmed = str:gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed:sub(1, 9) ~= "OUFBRUN2:" then
		return false, "Unrecognized format (must start with OUFBRUN2:)."
	end
	local decoded = LibDeflate:DecodeForPrint(trimmed:sub(10))
	if not decoded then
		return false, "Invalid OUFBRUN2 encoding."
	end
	local decompressed = LibDeflate:DecompressDeflate(decoded)
	if not decompressed then
		return false, "Failed to decompress OUFBRUN2 string."
	end
	local ok, deserOk, data = pcall(LibSerialize.Deserialize, LibSerialize, decompressed)
	if not ok or not deserOk or type(data) ~= "table" or data.v ~= 2 then
		return false, "Corrupted or unsupported OUFBRUN2 payload."
	end
	local newOpts, newPos, newColors, newClick = {}, {}, {}, {}
	local optCount, posCount = 0, 0
	if type(data.o) == "table" then
		for k, v in pairs(data.o) do
			if type(k) == "string" and DEFAULT_OPTIONS[k] ~= nil and type(v) == type(DEFAULT_OPTIONS[k]) then
				newOpts[k] = v
				optCount = optCount + 1
			end
		end
	end
	if type(data.p) == "table" then
		for k, p in pairs(data.p) do
			if type(k) == "string" and type(p) == "table" and type(p.point) == "string" and type(p.x) == "number" and type(p.y) == "number" then
				newPos[k] = {
					point = p.point,
					relativePoint = (type(p.relativePoint) == "string" and p.relativePoint) or p.point,
					x = p.x,
					y = p.y,
				}
				posCount = posCount + 1
			end
		end
	end
	if type(data.c) == "table" then
		for k, c in pairs(data.c) do
			if type(k) == "string" and type(c) == "table" then
				local r = tonumber(c.r or c[1])
				local g = tonumber(c.g or c[2])
				local b = tonumber(c.b or c[3])
				if r and g and b then
					newColors[k] = { r = math.max(0, math.min(1, r)), g = math.max(0, math.min(1, g)), b = math.max(0, math.min(1, b)) }
				end
			end
		end
	end
	if type(data.k) == "table" then
		for cls, list in pairs(data.k) do
			if type(cls) == "string" and type(list) == "table" then
				newClick[cls] = {}
				for _, entry in ipairs(list) do
					if type(entry) == "table" then
						table.insert(newClick[cls], {
							enabled = (entry.enabled ~= false),
							mod = type(entry.mod) == "string" and entry.mod or "",
							button = type(entry.button) == "string" and entry.button or "1",
							action = type(entry.action) == "string" and entry.action or "spell",
							spell = type(entry.spell) == "string" and entry.spell or "",
						})
					end
				end
			end
		end
	end
	local profile = EnsureProfileDB()
	profile.Options = newOpts
	profile.Positions = newPos
	profile.ClassColors = newColors
	profile.ClickCast = newClick
	ns.InvalidateProfileCache()
	if ns.ApplyProfilePositions then ns.ApplyProfilePositions() end
	if ns.ApplySavedOptions then ns.ApplySavedOptions() end
	return true, string.format("Imported OUFBRUN2 (%d custom options, %d positions). Reload UI if structural frames changed.", optCount, posCount)
end

function ns.GetPositionsDB()
	local profile = EnsureProfileDB()
	return profile.Positions
end

function ns.GetClassColorsDB()
	local profile = EnsureProfileDB()
	return profile.ClassColors
end

function ns.GetClickCastDB()
	local profile = EnsureProfileDB()
	return profile.ClickCast
end

function ns.GetOptionsDB()
	local profile = EnsureProfileDB()
	local opts = profile.Options
	if not hydratedOptions[opts] then
		for k, v in pairs(DEFAULT_OPTIONS) do
			if opts[k] == nil then
				opts[k] = v
			end
		end
		if opts.clickCastTooltip == "all" then
			opts.clickCastTooltip = "modifier"
		end
		hydratedOptions[opts] = true
	end
	return opts
end

--===================================================--
-- LibSharedMedia-3.0 Integration & Live Media Engine
--===================================================--

local DEFAULT_TEXTURE = "Interface\\AddOns\\oUF_Brun\\textures\\Statusbar.tga"
local DEFAULT_FONT = "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf"
ns.DEFAULT_TEXTURE = DEFAULT_TEXTURE
ns.DEFAULT_FONT = DEFAULT_FONT

LSM:Register("statusbar", "oUF_Brun", DEFAULT_TEXTURE)
LSM:Register("font", "oUF_Brun", DEFAULT_FONT)
LSM:Register("border", "oUF_Brun", "Interface\\AddOns\\oUF_Brun\\textures\\border.tga")
LSM.RegisterCallback(ns, "LibSharedMedia_Registered", function(_, mediatype, key)
	if mediatype == "statusbar" or mediatype == "font" then
		local opts = ns.GetOptionsDB()
		if (mediatype == "statusbar" and (key == opts.statusBarTexture or key == opts.healthBarTexture or key == opts.powerBarTexture or key == opts.castBarTexture))
			or (mediatype == "font" and (key == opts.fontName or key == opts.healthBarFont or key == opts.powerBarFont or key == opts.castBarFont)) then
			if ns.ApplyMedia then ns.ApplyMedia() end
		end
	end
end)

local trackedStatusBars = setmetatable({}, { __mode = "k" })
local trackedBarTextures = setmetatable({}, { __mode = "k" })
local trackedFontStrings = setmetatable({}, { __mode = "k" })
local trackedHealthBars = setmetatable({}, { __mode = "k" })
local trackedBackdrops = setmetatable({}, { __mode = "k" })
local trackedDispelButtons = setmetatable({}, { __mode = "k" })
local trackedInterruptCastbars = setmetatable({}, { __mode = "k" })
local issecretvalue = _G.issecretvalue or function() return false end

local function IsObjectForbidden(obj)
	if not obj or not obj.IsForbidden then return false end
	local ok, forbidden = pcall(obj.IsForbidden, obj)
	if not ok or issecretvalue(forbidden) then return true end
	return forbidden == true
end
ns.IsObjectForbidden = IsObjectForbidden

function ns.GetThreatGlowSpeed()
	local s = tonumber(ns.GetOptionsDB().threatGlowSpeed)
	if not s then return 0.25 end
	s = math.max(-0.50, math.min(0.50, math.floor(s * 20 + 0.5) / 20))
	if math.abs(s) < 0.04 then
		return 0.05
	end
	return s
end

function ns.GetThreatGlowLines()
	local n = tonumber(ns.GetOptionsDB().threatGlowLines)
	if not n then return 8 end
	return math.max(4, math.min(16, math.floor(n + 0.5)))
end

function ns.GetThreatGlowThickness()
	local t = tonumber(ns.GetOptionsDB().threatGlowThickness)
	if not t then return 2 end
	return math.max(1, math.min(3, math.floor(t + 0.5)))
end

function ns.GetThreatGlowScale()
	local sc = tonumber(ns.GetOptionsDB().threatGlowScale)
	if not sc then return 1.0 end
	return math.max(0.5, math.min(1.5, math.floor(sc * 10 + 0.5) / 10))
end

function ns.GetThreatGlowBorder()
	return ns.GetOptionsDB().threatGlowBorder == true
end

function ns.GetDispelGlowStyle()
	local s = ns.GetOptionsDB().dispelGlowStyle
	if s == "pixel" or s == "button" or s == "autocast" then
		return s
	end
	return "none"
end

function ns.IsInterruptCastGlowEnabled()
	return ns.GetOptionsDB().interruptCastGlow == true
end

function ns.GetInterruptCastGlowStyle()
	local s = ns.GetOptionsDB().interruptCastGlowStyle
	if s == "autocast" or s == "button" or s == "proc" then
		return s
	end
	return "pixel"
end

function ns.GetInterruptCastGlowThickness()
	local t = tonumber(ns.GetOptionsDB().interruptCastGlowThickness)
	if not t then return 2 end
	return math.max(1, math.min(3, math.floor(t + 0.5)))
end

function ns.GetNameplateNonTargetAlpha()
	local a = tonumber(ns.GetOptionsDB().nameplateNonTargetAlpha)
	if not a then return 0.75 end
	return math.max(0.30, math.min(1.00, math.floor(a * 20 + 0.5) / 20))
end

function ns.GetInterruptCastGlowColorRGB()
	local raw = ns.GetOptionsDB().interruptCastGlowColor
	local hex = type(raw) == "string" and raw:gsub("^#", ""):lower() or ""
	if not hex:match("^%x%x%x%x%x%x$") then
		hex = "40d9ff"
	end
	return tonumber(hex:sub(1, 2), 16) / 255,
		tonumber(hex:sub(3, 4), 16) / 255,
		tonumber(hex:sub(5, 6), 16) / 255,
		hex
end

local RECT_EDGE_BACKDROPS = {
	[1] = { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 },
	[2] = { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 },
	[3] = { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 3 },
}

local function ApplyRectEdge(frame, edgeSize)
	if not frame.SetBackdrop and BackdropTemplateMixin then
		Mixin(frame, BackdropTemplateMixin)
		if frame.OnBackdropLoaded then frame:OnBackdropLoaded() end
	end
	if frame.SetBackdrop then
		frame:SetBackdrop(RECT_EDGE_BACKDROPS[edgeSize] or RECT_EDGE_BACKDROPS[1])
	end
end

local function SetHorizontalFade(tex, r, g, b, leftA, rightA)
	tex:SetColorTexture(1, 1, 1, 1)
	if CreateColor and tex.SetGradient then
		local ok = pcall(tex.SetGradient, tex, "HORIZONTAL", CreateColor(r, g, b, leftA), CreateColor(r, g, b, rightA))
		if ok then return end
	end
	tex:SetColorTexture(r, g, b, (leftA + rightA) * 0.5)
end

local function CreateCometTrack(parent, frameLevel)
	local track = CreateFrame("Frame", nil, parent)
	track:SetFrameLevel(frameLevel)
	if track.SetClipsChildren then
		track:SetClipsChildren(true)
	end

	local comet = CreateFrame("Frame", nil, track)
	comet:SetHeight(3)

	local leftHalf = comet:CreateTexture(nil, "OVERLAY")
	leftHalf:SetBlendMode("ADD")
	leftHalf:SetPoint("TOPLEFT")
	leftHalf:SetPoint("BOTTOMRIGHT", comet, "BOTTOM", 0, 0)

	local rightHalf = comet:CreateTexture(nil, "OVERLAY")
	rightHalf:SetBlendMode("ADD")
	rightHalf:SetPoint("TOPLEFT", comet, "TOP", 0, 0)
	rightHalf:SetPoint("BOTTOMRIGHT")

	local animGroup = comet:CreateAnimationGroup()
	animGroup:SetLooping("REPEAT")
	local trans = animGroup:CreateAnimation("Translation")
	trans:SetOrder(1)
	trans:SetDuration(1.2)
	trans:SetSmoothing("NONE")

	track.comet = comet
	track.leftHalf = leftHalf
	track.rightHalf = rightHalf
	track.anim = animGroup
	track.trans = trans
	track:Hide()
	return track
end

local function EnsureRectGlow(target)
	if target._brunRectGlow then
		return target._brunRectGlow
	end
	local baseLvl = math.max(0, target:GetFrameLevel())
	local container = CreateFrame("Frame", nil, target)
	container:SetAllPoints(target)
	container:SetFrameLevel(baseLvl)

	local pulseGroup = CreateFrame("Frame", nil, container)
	pulseGroup:SetAllPoints(target)
	pulseGroup:SetFrameLevel(baseLvl + 1)

	local rings = {}
	for i = 1, 4 do
		local ring = CreateFrame("Frame", nil, pulseGroup, BackdropTemplateMixin and "BackdropTemplate" or nil)
		ApplyRectEdge(ring, 1)
		ring:SetFrameLevel(baseLvl + 1)
		rings[i] = ring
	end

	local pulseAnim = pulseGroup:CreateAnimationGroup()
	pulseAnim:SetLooping("REPEAT")
	local p1 = pulseAnim:CreateAnimation("Alpha")
	p1:SetOrder(1)
	p1:SetFromAlpha(0.35)
	p1:SetToAlpha(1.0)
	p1:SetDuration(0.45)
	p1:SetSmoothing("IN_OUT")
	local p2 = pulseAnim:CreateAnimation("Alpha")
	p2:SetOrder(2)
	p2:SetFromAlpha(1.0)
	p2:SetToAlpha(0.35)
	p2:SetDuration(0.45)
	p2:SetSmoothing("IN_OUT")

	local coreBorder = CreateFrame("Frame", nil, container, BackdropTemplateMixin and "BackdropTemplate" or nil)
	coreBorder:SetFrameLevel(baseLvl + 2)
	coreBorder:Hide()

	local hotRim = CreateFrame("Frame", nil, container, BackdropTemplateMixin and "BackdropTemplate" or nil)
	ApplyRectEdge(hotRim, 1)
	hotRim:SetFrameLevel(baseLvl + 3)
	hotRim:Hide()

	local hotAnim = hotRim:CreateAnimationGroup()
	hotAnim:SetLooping("REPEAT")
	local h1 = hotAnim:CreateAnimation("Alpha")
	h1:SetOrder(1)
	h1:SetFromAlpha(0.50)
	h1:SetToAlpha(1.0)
	h1:SetDuration(0.45)
	h1:SetSmoothing("IN_OUT")
	local h2 = hotAnim:CreateAnimation("Alpha")
	h2:SetOrder(2)
	h2:SetFromAlpha(1.0)
	h2:SetToAlpha(0.50)
	h2:SetDuration(0.45)
	h2:SetSmoothing("IN_OUT")

	local topTrack = CreateCometTrack(container, baseLvl + 4)
	local botTrack = CreateCometTrack(container, baseLvl + 4)

	container.pulseGroup = pulseGroup
	container.rings = rings
	container.pulseAnim = pulseAnim
	container.p1 = p1
	container.p2 = p2
	container.coreBorder = coreBorder
	container.hotRim = hotRim
	container.hotAnim = hotAnim
	container.h1 = h1
	container.h2 = h2
	container.topTrack = topTrack
	container.botTrack = botTrack
	container:Hide()

	target._brunRectGlow = container
	return container
end

local function StopRectGlow(target)
	local g = target and target._brunRectGlow
	if not g then return end
	if g.pulseAnim:IsPlaying() then g.pulseAnim:Stop() end
	if g.hotAnim:IsPlaying() then g.hotAnim:Stop() end
	if g.topTrack.anim:IsPlaying() then g.topTrack.anim:Stop() end
	if g.botTrack.anim:IsPlaying() then g.botTrack.anim:Stop() end
	g:Hide()
end

local function ConfigureCometSweep(track, w, cometW, trackH, r, g, b, goRight, sweepDur)
	track:SetHeight(trackH)
	track.comet:SetSize(cometW, trackH)
	SetHorizontalFade(track.leftHalf, r, g, b, 0, 1)
	SetHorizontalFade(track.rightHalf, r, g, b, 1, 0)
	track.comet:ClearAllPoints()
	if goRight then
		track.comet:SetPoint("LEFT", track, "LEFT", -cometW, 0)
		track.trans:SetOffset(w + cometW, 0)
	else
		track.comet:SetPoint("RIGHT", track, "RIGHT", cometW, 0)
		track.trans:SetOffset(-(w + cometW), 0)
	end
	track.trans:SetDuration(sweepDur)
	track:Show()
	track.anim:Play()
end

local function StartRectGlow(target, kind, r, g, b, speed, thick, isCompact)
	local gl = EnsureRectGlow(target)
	StopRectGlow(target)

	local w, h = target:GetSize()
	if not w or w <= 0 then w = 180 end
	if not h or h <= 0 then h = 24 end

	local baseLvl = math.max(0, target:GetFrameLevel())
	gl:SetFrameLevel(baseLvl)
	gl.pulseGroup:SetFrameLevel(baseLvl + 1)
	gl.coreBorder:SetFrameLevel(baseLvl + 2)
	gl.hotRim:SetFrameLevel(baseLvl + 3)
	gl.topTrack:SetFrameLevel(baseLvl + 4)
	gl.botTrack:SetFrameLevel(baseLvl + 4)

	local absSpeed = math.max(0.05, math.abs(speed or 0.25))
	local reverse = (speed or 0.25) < 0
	local th = math.max(1, math.min(3, math.floor((thick or 2) + 0.5)))

	if kind == "button" then
		local borderTh = isCompact and math.min(2, th) or th
		ApplyRectEdge(gl.coreBorder, borderTh)
		gl.coreBorder:ClearAllPoints()
		gl.coreBorder:SetPoint("TOPLEFT", target, "TOPLEFT", -borderTh, borderTh)
		gl.coreBorder:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", borderTh, -borderTh)
		if gl.coreBorder.SetBackdropBorderColor then
			gl.coreBorder:SetBackdropBorderColor(r, g, b, 0.95)
		end
		gl.coreBorder:Show()
		gl.hotRim:Hide()

		local r1Out = isCompact and 2 or (borderTh + 1)
		local r2Out = isCompact and 3 or (borderTh + 2)
		for i = 1, 4 do
			local ring = gl.rings[i]
			ring:SetFrameLevel(baseLvl + 1)
			if i <= 2 then
				local outset = (i == 1) and r1Out or r2Out
				local alpha = (i == 1) and 0.45 or 0.20
				ring:ClearAllPoints()
				ring:SetPoint("TOPLEFT", target, "TOPLEFT", -outset, outset)
				ring:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", outset, -outset)
				if ring.SetBackdropBorderColor then
					ring:SetBackdropBorderColor(r, g, b, alpha)
				end
				ring:Show()
			else
				ring:Hide()
			end
		end

		local halfDur = math.max(0.35, math.min(1.2, 0.22 / absSpeed))
		gl.p1:SetFromAlpha(0.45)
		gl.p1:SetToAlpha(1.0)
		gl.p1:SetDuration(halfDur)
		gl.p2:SetFromAlpha(1.0)
		gl.p2:SetToAlpha(0.45)
		gl.p2:SetDuration(halfDur)
		gl.pulseGroup:SetAlpha(0.45)
		gl.pulseAnim:Play()

		local trackH = math.max(2, borderTh)
		local cometW = math.max(28, math.min(72, math.floor(w * 0.28 + 0.5)))
		local sweepDur = math.max(0.55, math.min(2.2, 0.35 / absSpeed))

		gl.topTrack:ClearAllPoints()
		gl.topTrack:SetPoint("BOTTOMLEFT", target, "TOPLEFT", -borderTh, 0)
		gl.topTrack:SetPoint("BOTTOMRIGHT", target, "TOPRIGHT", borderTh, 0)
		ConfigureCometSweep(gl.topTrack, w + borderTh * 2, cometW, trackH, math.min(1, r * 0.65 + 0.35), math.min(1, g * 0.65 + 0.35), math.min(1, b * 0.65 + 0.35), not reverse, sweepDur)

		gl.botTrack:ClearAllPoints()
		gl.botTrack:SetPoint("TOPLEFT", target, "BOTTOMLEFT", -borderTh, 0)
		gl.botTrack:SetPoint("TOPRIGHT", target, "BOTTOMRIGHT", borderTh, 0)
		ConfigureCometSweep(gl.botTrack, w + borderTh * 2, cometW, trackH, math.min(1, r * 0.65 + 0.35), math.min(1, g * 0.65 + 0.35), math.min(1, b * 0.65 + 0.35), reverse, sweepDur)
	else
		gl.topTrack:Hide()
		gl.botTrack:Hide()
		gl.coreBorder:Hide()

		gl.hotRim:ClearAllPoints()
		gl.hotRim:SetPoint("TOPLEFT", target, "TOPLEFT", -1, 1)
		gl.hotRim:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 1, -1)
		if gl.hotRim.SetBackdropBorderColor then
			gl.hotRim:SetBackdropBorderColor(math.min(1, r * 0.55 + 0.45), math.min(1, g * 0.55 + 0.45), math.min(1, b * 0.55 + 0.45), 0.95)
		end
		gl.hotRim:Show()

		local maxRings = isCompact and 3 or 4
		for i = 1, 4 do
			local ring = gl.rings[i]
			ring:SetFrameLevel(baseLvl + 1)
			if i <= maxRings then
				local alpha
				if isCompact then
					alpha = (i == 1 and 0.92) or (i == 2 and 0.58) or 0.28
				else
					alpha = (i == 1 and 0.95) or (i == 2 and 0.68) or (i == 3 and 0.40) or 0.18
				end
				ring:ClearAllPoints()
				ring:SetPoint("TOPLEFT", target, "TOPLEFT", -i, i)
				ring:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", i, -i)
				if ring.SetBackdropBorderColor then
					ring:SetBackdropBorderColor(r, g, b, alpha)
				end
				ring:Show()
			else
				ring:Hide()
			end
		end

		local halfDur = math.max(0.28, math.min(1.0, 0.14 / absSpeed))
		gl.p1:SetFromAlpha(0.35)
		gl.p1:SetToAlpha(1.0)
		gl.p1:SetDuration(halfDur)
		gl.p2:SetFromAlpha(1.0)
		gl.p2:SetToAlpha(0.35)
		gl.p2:SetDuration(halfDur)
		gl.pulseGroup:SetAlpha(0.35)
		gl.pulseAnim:Play()

		gl.h1:SetFromAlpha(0.50)
		gl.h1:SetToAlpha(1.0)
		gl.h1:SetDuration(halfDur)
		gl.h2:SetFromAlpha(1.0)
		gl.h2:SetToAlpha(0.50)
		gl.h2:SetDuration(halfDur)
		gl.hotRim:SetAlpha(0.50)
		gl.hotAnim:Play()
	end

	gl:Show()
end

function ns.StopThreatCustomGlow(frame)
	if not frame or not frame._brunCustomGlow then return end
	local kind = frame._brunCustomGlow
	if kind == "pixel" then
		LCG.PixelGlow_Stop(frame, "oUF_BrunThreat")
	elseif kind == "autocast" then
		LCG.AutoCastGlow_Stop(frame, "oUF_BrunThreat")
	elseif kind == "button" or kind == "proc" then
		StopRectGlow(frame)
	end
	frame._brunCustomGlow = nil
	frame._brunGlowEngine = nil
	frame._brunGlowW = nil
	frame._brunGlowH = nil
end

function ns.StartThreatCustomGlow(frame, style, r, g, b)
	local engine = style
	if style == "pixelbadge" then
		engine = "pixel"
	elseif style == "autocastbadge" then
		engine = "autocast"
	end

	local speed = ns.GetThreatGlowSpeed()
	local lines = ns.GetThreatGlowLines()
	local thick = ns.GetThreatGlowThickness()
	local scale = ns.GetThreatGlowScale()
	local border = ns.GetThreatGlowBorder()
	local fw = math.floor((frame.GetWidth and frame:GetWidth() or 0) + 0.5)
	local fh = math.floor((frame.GetHeight and frame:GetHeight() or 0) + 0.5)

	if frame._brunGlowEngine == engine
		and frame._brunGlowR == r and frame._brunGlowG == g and frame._brunGlowB == b
		and frame._brunGlowSpeed == speed and frame._brunGlowLines == lines
		and frame._brunGlowThick == thick and frame._brunGlowScale == scale
		and frame._brunGlowBorder == border
		and frame._brunGlowW == fw and frame._brunGlowH == fh then
		return
	end
	if frame._brunCustomGlow then
		ns.StopThreatCustomGlow(frame)
	end

	local isCompact = frame.GetHeight and frame:GetHeight() <= 26
	if engine == "pixel" then
		local color = { r, g, b, 1 }
		local n = isCompact and math.max(4, math.floor(lines * 0.75 + 0.5)) or lines
		local th = isCompact and math.min(2, thick) or thick
		LCG.PixelGlow_Start(frame, color, n, speed, nil, th, 0, 0, border, "oUF_BrunThreat")
	elseif engine == "autocast" then
		local color = { r, g, b, 1 }
		local n = isCompact and math.max(3, math.floor(lines * 0.5 + 0.5)) or math.max(4, math.floor(lines * 0.75 + 0.5))
		local sc = isCompact and math.max(0.5, scale * 0.75) or scale
		LCG.AutoCastGlow_Start(frame, color, n, speed * 0.5, sc, 0, 0, "oUF_BrunThreat")
	elseif engine == "button" or engine == "proc" then
		StartRectGlow(frame, engine, r, g, b, speed, thick, isCompact)
	else
		return
	end
	frame._brunCustomGlow = engine
	frame._brunGlowEngine = engine
	frame._brunGlowR = r
	frame._brunGlowG = g
	frame._brunGlowB = b
	frame._brunGlowSpeed = speed
	frame._brunGlowLines = lines
	frame._brunGlowThick = thick
	frame._brunGlowScale = scale
	frame._brunGlowBorder = border
	frame._brunGlowW = fw
	frame._brunGlowH = fh
end

function ns.StopDispelButtonGlow(btn)
	if not btn then return end
	if btn.DispelGlowAnim then
		pcall(btn.DispelGlowAnim.Stop, btn.DispelGlowAnim)
	end
	if btn.DispelGlowTex then
		btn.DispelGlowTex:SetTexture(nil)
		if not btn._brunDispelCxxManaged then
			btn.DispelGlowTex:Hide()
		end
	end
	btn._brunDispelGlow = nil
	btn._brunDispelSig = nil
end

function ns.ApplyDispelButtonGlow(btn, r, g, b)
	if not btn then return end
	local opts = ns.GetOptionsDB()
	local style = ns.GetDispelGlowStyle()
	if opts.highlightDispellableDebuffs == false or style == "none" then
		ns.StopDispelButtonGlow(btn)
		return
	end

	local tex = btn.DispelGlowTex
	if not tex then
		tex = btn:CreateTexture(nil, "OVERLAY", nil, 5)
		tex:SetBlendMode("ADD")
		tex:Hide()
		btn.DispelGlowTex = tex
	end

	local sig = string.format("%s:%.2f:%.2f:%.2f", style, r or -1, g or -1, b or -1)
	if btn._brunDispelSig == sig then
		return
	end

	if btn.DispelGlowAnim then
		pcall(btn.DispelGlowAnim.Stop, btn.DispelGlowAnim)
	end

	tex:ClearAllPoints()
	if style == "pixel" then
		tex:SetTexture("Interface\\SpellActivationOverlay\\IconAlert")
		tex:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)
		tex:SetPoint("TOPLEFT", btn, "TOPLEFT", -6, 6)
		tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 6, -6)
	elseif style == "button" then
		tex:SetTexture("Interface\\SpellActivationOverlay\\IconAlert")
		tex:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)
		tex:SetPoint("TOPLEFT", btn, "TOPLEFT", -8, 8)
		tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 8, -8)
	elseif style == "autocast" then
		tex:SetTexture("Interface\\Cooldown\\star4")
		tex:SetTexCoord(0, 1, 0, 1)
		tex:SetPoint("TOPLEFT", btn, "TOPLEFT", -9, 9)
		tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 9, -9)
	else
		ns.StopDispelButtonGlow(btn)
		return
	end

	btn._brunDispelAnims = btn._brunDispelAnims or {}
	local ag = btn._brunDispelAnims[style]
	if not ag then
		local ok, created = pcall(tex.CreateAnimationGroup, tex)
		if ok and created then
			ag = created
			if style == "pixel" then
				ag:SetLooping("BOUNCE")
				local a = ag:CreateAnimation("Alpha")
				a:SetFromAlpha(0.35)
				a:SetToAlpha(1.0)
				a:SetDuration(0.45)
				a:SetSmoothing("IN_OUT")
			elseif style == "button" then
				ag:SetLooping("BOUNCE")
				local a = ag:CreateAnimation("Alpha")
				a:SetFromAlpha(0.45)
				a:SetToAlpha(1.0)
				a:SetDuration(0.35)
				a:SetSmoothing("IN_OUT")
				local sc = ag:CreateAnimation("Scale")
				sc:SetScaleFrom(0.94, 0.94)
				sc:SetScaleTo(1.08, 1.08)
				sc:SetDuration(0.35)
				sc:SetSmoothing("IN_OUT")
			elseif style == "autocast" then
				ag:SetLooping("REPEAT")
				local rot = ag:CreateAnimation("Rotation")
				rot:SetDegrees(-360)
				rot:SetDuration(2.4)
			end
			btn._brunDispelAnims[style] = ag
		end
	end

	if r and g and b and not btn._brunDispelCxxManaged then
		tex:SetVertexColor(r, g, b, 1)
		tex:Show()
	elseif not btn._brunDispelCxxManaged then
		tex:SetVertexColor(0.25, 0.72, 1.0, 1)
		tex:Show()
	end

	if ag then
		btn.DispelGlowAnim = ag
		pcall(ag.Play, ag)
	end
	btn._brunDispelGlow = style
	btn._brunDispelSig = sig
end

function ns.TrackDispelAuraButton(btn, _)
	if not btn or IsObjectForbidden(btn) then return end
	trackedDispelButtons[btn] = true
	pcall(ns.ApplyDispelButtonGlow, btn)
end

function ns.RefreshAllDispelGlows()
	for btn in pairs(trackedDispelButtons) do
		if not IsObjectForbidden(btn) then
			pcall(ns.ApplyDispelButtonGlow, btn)
		end
	end
end

function ns.StopCastbarInterruptGlow(cb)
	if not cb then return end
	local kind = cb._brunCastGlowKind
	if cb.InterruptGlowFrame and kind then
		if kind == "pixel" then
			LCG.PixelGlow_Stop(cb.InterruptGlowFrame, "oUF_BrunCast")
		elseif kind == "autocast" then
			LCG.AutoCastGlow_Stop(cb.InterruptGlowFrame, "oUF_BrunCast")
		elseif kind == "button" or kind == "proc" then
			StopRectGlow(cb.InterruptGlowFrame)
		end
		cb.InterruptGlowFrame:Hide()
	end
	cb._brunCastGlowKind = nil
	cb._brunCastGlowEngine = nil
	cb._brunCastGlowW = nil
	cb._brunCastGlowH = nil
end

local function StartCastbarGlow(cb, glowFrame, engine, cr, cg, cbCol, th)
	local gw = math.floor((glowFrame.GetWidth and glowFrame:GetWidth() or cb:GetWidth() or 0) + 0.5)
	local gh = math.floor((glowFrame.GetHeight and glowFrame:GetHeight() or cb:GetHeight() or 0) + 0.5)
	if cb._brunCastGlowEngine == engine
		and cb._brunCastGlowR == cr and cb._brunCastGlowG == cg
		and cb._brunCastGlowB == cbCol and cb._brunCastGlowTh == th
		and cb._brunCastGlowW == gw and cb._brunCastGlowH == gh then
		return
	end
	if cb._brunCastGlowKind then
		ns.StopCastbarInterruptGlow(cb)
	end
	if engine == "pixel" then
		local color = { cr, cg, cbCol, 1 }
		LCG.PixelGlow_Start(glowFrame, color, 8, 0.30, nil, th, 1, 1, false, "oUF_BrunCast")
	elseif engine == "autocast" then
		local color = { cr, cg, cbCol, 1 }
		LCG.AutoCastGlow_Start(glowFrame, color, 6, 0.15, 0.85, 0, 0, "oUF_BrunCast")
	elseif engine == "button" or engine == "proc" then
		StartRectGlow(glowFrame, engine, cr, cg, cbCol, 0.30, th, true)
	end
	cb._brunCastGlowKind = engine
	cb._brunCastGlowEngine = engine
	cb._brunCastGlowR = cr
	cb._brunCastGlowG = cg
	cb._brunCastGlowB = cbCol
	cb._brunCastGlowTh = th
	cb._brunCastGlowW = gw
	cb._brunCastGlowH = gh
end

function ns.UpdateCastbarInterruptGlow(cb, notInterruptible)
	if not cb then return end
	trackedInterruptCastbars[cb] = true
	cb._brunLastNotInterruptible = notInterruptible

	local shown = cb.IsShown and cb:IsShown()
	if cb.isPlayerCastbar or cb.isFriendlyUnitCastbar or not ns.IsInterruptCastGlowEnabled() or issecretvalue(shown) or not shown then
		ns.StopCastbarInterruptGlow(cb)
		return
	end

	local isSecretNI = issecretvalue(notInterruptible)
	if not isSecretNI and notInterruptible then
		ns.StopCastbarInterruptGlow(cb)
		return
	end

	if not cb._brunTestPreview then
		local unit = cb.__owner and cb.__owner.__unit
		if unit then
			local isFriend = UnitIsFriend("player", unit)
			local canAttack = UnitCanAttack("player", unit)
			if not issecretvalue(isFriend) and isFriend and not issecretvalue(canAttack) and not canAttack then
				ns.StopCastbarInterruptGlow(cb)
				return
			end
		end
	end

	local glowFrame = cb.InterruptGlowFrame
	if not glowFrame then
		glowFrame = CreateFrame("Frame", nil, cb)
		glowFrame:SetAllPoints(cb)
		glowFrame:SetFrameLevel(cb:GetFrameLevel() + 2)
		cb.InterruptGlowFrame = glowFrame
	end

	local engine = ns.GetInterruptCastGlowStyle()
	local cr, cg, cbCol = ns.GetInterruptCastGlowColorRGB()
	local th = ns.GetInterruptCastGlowThickness()

	if isSecretNI then
		if glowFrame.SetAlphaFromBoolean then
			StartCastbarGlow(cb, glowFrame, engine, cr, cg, cbCol, th)
			glowFrame:Show()
			glowFrame:SetAlphaFromBoolean(notInterruptible, 0, 1)
		else
			ns.StopCastbarInterruptGlow(cb)
		end
	else
		StartCastbarGlow(cb, glowFrame, engine, cr, cg, cbCol, th)
		glowFrame:SetAlpha(1)
		glowFrame:Show()
	end
end

function ns.RefreshAllCastbarGlows()
	for cb in pairs(trackedInterruptCastbars) do
		if cb and not IsObjectForbidden(cb) then
			local shown = cb.IsShown and cb:IsShown()
			if not issecretvalue(shown) and shown and ns.IsInterruptCastGlowEnabled() then
				ns.UpdateCastbarInterruptGlow(cb, cb._brunLastNotInterruptible)
			else
				ns.StopCastbarInterruptGlow(cb)
			end
		end
	end
end

function ns.GetMediaList(mediaType)
	return LSM:List(mediaType) or {}
end

function ns.FetchMedia(mediaType, key)
	local path = key and LSM:Fetch(mediaType, key, true)
	if path and path ~= "" then
		return path
	end
	return (mediaType == "font") and DEFAULT_FONT or DEFAULT_TEXTURE
end

function ns.GetStatusBarTexture(category)
	local opts = ns.GetOptionsDB()
	local key
	if category == "health" then
		key = opts.healthBarTexture
	elseif category == "power" then
		key = opts.powerBarTexture
	elseif category == "castbar" then
		key = opts.castBarTexture
	end
	if type(key) ~= "string" or key == "" then
		key = opts.statusBarTexture
	end
	return ns.FetchMedia("statusbar", key)
end

function ns.GetFontPath(category)
	local opts = ns.GetOptionsDB()
	local key
	if category == "health" then
		key = opts.healthBarFont
	elseif category == "power" then
		key = opts.powerBarFont
	elseif category == "castbar" then
		key = opts.castBarFont
	end
	if type(key) ~= "string" or key == "" then
		key = opts.fontName
	end
	return ns.FetchMedia("font", key)
end

function ns.GetFontFlags()
	local flag = ns.GetOptionsDB().fontOutline
	if flag == "" or flag == "OUTLINE" or flag == "THICKOUTLINE" or flag == "MONOCHROME, OUTLINE" then
		return flag
	end
	return "OUTLINE"
end

function ns.GetFontSizeOffset()
	local off = tonumber(ns.GetOptionsDB().fontSizeOffset) or 0
	return math.max(-3, math.min(4, math.floor(off + 0.5)))
end

function ns.GetFallbackFontSizeOffset()
	local n = tonumber(ns.GetOptionsDB().fallbackFontSizeOffset)
	if not n then return -2 end
	return math.max(-6, math.min(4, math.floor(n + 0.5)))
end

function ns.GetBarAlpha()
	local a = tonumber(ns.GetOptionsDB().barAlpha)
	if not a then return 0.8 end
	return math.max(0.5, math.min(1.0, a))
end

function ns.GetBorderSize()
	local b = tonumber(ns.GetOptionsDB().borderSize)
	if b == 1 or b == 2 or b == 3 then
		return b
	end
	return 2
end

function ns.GetPartySpacing()
	local spacing = tonumber(ns.GetOptionsDB().partySpacing)
	if not spacing then return 32 end
	return math.max(0, math.min(120, math.floor(spacing + 0.5)))
end

function ns.GetPartyDebuffPosition()
	return (ns.GetOptionsDB().partyDebuffPosition == "below") and "below" or "right"
end

function ns.GetPartyPetPosition()
	local pos = ns.GetOptionsDB().partyPetPosition
	if pos == "right" or pos == "left" then return pos end
	return "below"
end

function ns.GetPartyPetSpacing()
	local spacing = tonumber(ns.GetOptionsDB().partyPetSpacing)
	if not spacing then return 4 end
	return math.max(-40, math.min(60, math.floor(spacing + 0.5)))
end

function ns.GetPartyPetOffset()
	local offset = tonumber(ns.GetOptionsDB().partyPetOffset)
	if not offset then return 0 end
	return math.max(-40, math.min(40, math.floor(offset + 0.5)))
end

function ns.GetFadeOutAlpha()
	local a = tonumber(ns.GetOptionsDB().fadeOutAlpha)
	if not a then return 0.35 end
	return math.max(0.0, math.min(0.90, math.floor(a * 20 + 0.5) / 20))
end

function ns.GetBossSpacing()
	local spacing = tonumber(ns.GetOptionsDB().bossSpacing)
	if not spacing then return 48 end
	return math.max(0, math.min(120, math.floor(spacing + 0.5)))
end

function ns.GetArenaSpacing()
	local spacing = tonumber(ns.GetOptionsDB().arenaSpacing)
	if not spacing then return 48 end
	return math.max(0, math.min(120, math.floor(spacing + 0.5)))
end

function ns.GetRaidGroupsPerRow()
	local n = tonumber(ns.GetOptionsDB().raidGroupsPerRow)
	if not n then return 5 end
	return math.max(1, math.min(8, math.floor(n + 0.5)))
end

function ns.GetRaidMaxGroups()
	local n = tonumber(ns.GetOptionsDB().raidMaxGroups)
	if not n then return 8 end
	return math.max(1, math.min(8, math.floor(n + 0.5)))
end

function ns.GetRaidSpacingX()
	local n = tonumber(ns.GetOptionsDB().raidSpacingX)
	if not n then return 5 end
	return math.max(0, math.min(20, math.floor(n + 0.5)))
end

function ns.GetRaidSpacingY()
	local n = tonumber(ns.GetOptionsDB().raidSpacingY)
	if not n then return 3 end
	return math.max(0, math.min(20, math.floor(n + 0.5)))
end

function ns.GetRangeAlpha()
	local a = tonumber(ns.GetOptionsDB().rangeAlpha)
	if not a then return 0.45 end
	return math.max(0.20, math.min(0.90, math.floor(a * 20 + 0.5) / 20))
end

function ns.GetAuraSizeOffset()
	local off = tonumber(ns.GetOptionsDB().auraSizeOffset)
	if not off then return 0 end
	return math.max(-6, math.min(8, math.floor(off + 0.5)))
end

function ns.GetSmoothBars()
	return ns.GetOptionsDB().smoothBars ~= false
end

function ns.GetFriendlyLevelColorRGB()
	local raw = ns.GetOptionsDB().friendlyLevelColor
	local hex = type(raw) == "string" and raw:gsub("^#", ""):lower() or ""
	if not hex:match("^%x%x%x%x%x%x$") then
		hex = "ffff00"
	end
	return tonumber(hex:sub(1, 2), 16) / 255,
		tonumber(hex:sub(3, 4), 16) / 255,
		tonumber(hex:sub(5, 6), 16) / 255,
		hex
end

local SIZE_LIMITS = {
	playerWidth = { min = 140, max = 420, def = 252 },
	playerHeight = { min = 20, max = 70, def = 35 },
	targetWidth = { min = 140, max = 420, def = 252 },
	targetHeight = { min = 20, max = 70, def = 35 },
	partyWidth = { min = 120, max = 360, def = 206 },
	partyHeight = { min = 20, max = 70, def = 35 },
	partyPetWidth = { min = 60, max = 240, def = 95 },
	partyPetHeight = { min = 10, max = 40, def = 15 },
	raidWidth = { min = 50, max = 160, def = 85 },
	raidHeight = { min = 16, max = 50, def = 24 },
	focusWidth = { min = 110, max = 360, def = 200 },
	focusHeight = { min = 18, max = 60, def = 30 },
	totWidth = { min = 90, max = 300, def = 167 },
	totHeight = { min = 16, max = 50, def = 25 },
	petWidth = { min = 90, max = 300, def = 152 },
	petHeight = { min = 12, max = 40, def = 15 },
	bossWidth = { min = 120, max = 360, def = 206 },
	bossHeight = { min = 20, max = 70, def = 35 },
	arenaWidth = { min = 120, max = 360, def = 206 },
	arenaHeight = { min = 20, max = 70, def = 35 },
	swingWidth = { min = 80, max = 360, def = 180 },
	swingHeight = { min = 4, max = 24, def = 10 },
	playerAuraSize = { min = 12, max = 40, def = 23 },
	targetAuraSize = { min = 12, max = 40, def = 23 },
	focusAuraSize = { min = 12, max = 40, def = 20 },
	partyAuraSize = { min = 12, max = 40, def = 19 },
	nameplateWidth = { min = 80, max = 260, def = 136 },
	nameplateHeight = { min = 8, max = 32, def = 14 },
	nameplateAuraSize = { min = 12, max = 30, def = 18 },
	nameplateFontSize = { min = 7, max = 24, def = 10 },
}

function ns.GetSize(key)
	local info = SIZE_LIMITS[key]
	if not info then return 0 end
	local val = tonumber(ns.GetOptionsDB()[key])
	if not val then return info.def end
	return math.max(info.min, math.min(info.max, math.floor(val + 0.5)))
end

function ns.GetSizeLimits(key)
	return SIZE_LIMITS[key]
end

function ns.TrackStatusBar(bar, category)
	if bar then
		trackedStatusBars[bar] = category or "default"
	end
	return bar
end

function ns.TrackBarTexture(tex, category)
	if tex then
		trackedBarTextures[tex] = category or "default"
	end
	return tex
end

do
	local FALLBACK_ALPHABETS = {
		{ alphabet = "korean", defaultFile = "Fonts\\2002.ttf" },
		{ alphabet = "simplifiedchinese", defaultFile = "Fonts\\ARKai_T.ttf" },
		{ alphabet = "traditionalchinese", defaultFile = "Fonts\\blei00d.TTF" },
		{ alphabet = "russian", defaultFile = "Fonts\\FRIZQT___CYR.TTF" },
	}
	local resolvedAlphabetFiles
	local fontFamilyCache = {}
	local fontFamilySeq = 0

	local function ResolveAlphabetFiles()
		if resolvedAlphabetFiles then return resolvedAlphabetFiles end
		resolvedAlphabetFiles = {}
		local baseFont = _G.GameFontNormal
		for _, entry in ipairs(FALLBACK_ALPHABETS) do
			local file = entry.defaultFile
			if baseFont and baseFont.GetFontObjectForAlphabet then
				local ok, sub = pcall(baseFont.GetFontObjectForAlphabet, baseFont, entry.alphabet)
				if ok and sub and sub.GetFont then
					local ok2, subFile = pcall(sub.GetFont, sub)
					if ok2 and type(subFile) == "string" and subFile ~= "" then
						file = subFile
					end
				end
			end
			resolvedAlphabetFiles[entry.alphabet] = file
		end
		return resolvedAlphabetFiles
	end

	local function BuildFontFamily(romanFile, sz, fl, altSz)
		if not _G.CreateFontFamily then return nil end
		local key = romanFile .. "|" .. sz .. "|" .. altSz .. "|" .. fl
		if fontFamilyCache[key] ~= nil then
			return fontFamilyCache[key] or nil
		end
		local alts = ResolveAlphabetFiles()
		local members = {
			{ alphabet = "roman", file = romanFile, height = sz, flags = fl },
			{ alphabet = "korean", file = alts.korean, height = altSz, flags = fl },
			{ alphabet = "simplifiedchinese", file = alts.simplifiedchinese, height = altSz, flags = fl },
			{ alphabet = "traditionalchinese", file = alts.traditionalchinese, height = altSz, flags = fl },
			{ alphabet = "russian", file = alts.russian, height = altSz, flags = fl },
		}
		fontFamilySeq = fontFamilySeq + 1
		local ok, ff = pcall(_G.CreateFontFamily, "oUF_BrunFontFamily" .. fontFamilySeq, members)
		if not ok or not ff then
			fontFamilyCache[key] = false
			return nil
		end
		if ff.GetFontObjectForAlphabet then
			local okSub, romanObj = pcall(ff.GetFontObjectForAlphabet, ff, "roman")
			if okSub and romanObj and romanObj.GetFont then
				local okFont, loadedFile = pcall(romanObj.GetFont, romanObj)
				if not okFont or not loadedFile or loadedFile == "" then
					fontFamilyCache[key] = false
					return nil
				end
			end
		end
		if ff.SetTextColor then
			pcall(ff.SetTextColor, ff, 1, 1, 1, 1)
		end
		fontFamilyCache[key] = ff
		return ff
	end

	function ns.SetFontWithFallback(fs, fontPath, size, flags)
		if not fs or IsObjectForbidden(fs) then return false end
		local sz = math.max(7, math.floor((tonumber(size) or 12) + 0.5))
		local fl = type(flags) == "string" and flags or ""
		local fp = (type(fontPath) == "string" and fontPath ~= "") and fontPath or DEFAULT_FONT

		local r, g, b, a
		if fs.GetTextColor then
			local ok, cr, cg, cb, ca = pcall(fs.GetTextColor, fs)
			if ok and not issecretvalue(cr) and not issecretvalue(cg) and not issecretvalue(cb) and not issecretvalue(ca) then
				r, g, b, a = cr, cg, cb, ca
			end
		end
		local sx, sy, sr, sg, sb, sa
		if fs.GetShadowOffset then
			local ok, ox, oy = pcall(fs.GetShadowOffset, fs)
			if ok and type(ox) == "number" and type(oy) == "number" and not issecretvalue(ox) and not issecretvalue(oy) then
				sx, sy = ox, oy
			end
		end
		if sx and sy and (sx ~= 0 or sy ~= 0) and fs.GetShadowColor then
			local ok, cr, cg, cb, ca = pcall(fs.GetShadowColor, fs)
			if ok and not issecretvalue(cr) and not issecretvalue(cg) and not issecretvalue(cb) and not issecretvalue(ca) then
				sr, sg, sb, sa = cr, cg, cb, ca
			end
		end

		if _G.CreateFontFamily and fs.SetFontObject then
			local altSz = math.max(6, sz + (ns.GetFallbackFontSizeOffset and ns.GetFallbackFontSizeOffset() or -2))
			local ff = BuildFontFamily(fp, sz, fl, altSz)
			if not ff and fp ~= DEFAULT_FONT then
				ff = BuildFontFamily(DEFAULT_FONT, sz, fl, altSz)
			end
			if ff then
				local ok = pcall(fs.SetFontObject, fs, ff)
				if ok then
					if r and g and b and a and a > 0 and fs.SetTextColor then
						pcall(fs.SetTextColor, fs, r, g, b, a)
					end
					if sx and sy and (sx ~= 0 or sy ~= 0) and fs.SetShadowOffset then
						pcall(fs.SetShadowOffset, fs, sx, sy)
						if sr and sg and sb and sa and fs.SetShadowColor then
							pcall(fs.SetShadowColor, fs, sr, sg, sb, sa)
						end
					end
					return true
				end
			end
		end

		if fs.SetFont then
			local ok, applied = pcall(fs.SetFont, fs, fp, sz, fl)
			if ok and not applied and fp ~= DEFAULT_FONT then
				ok, applied = pcall(fs.SetFont, fs, DEFAULT_FONT, sz, fl)
			end
			return ok and applied
		end
		return false
	end
end

function ns.TrackFontString(fs, baseSize, category)
	if fs then
		trackedFontStrings[fs] = {
			size = baseSize or 12,
			category = category or "default",
		}
	end
	return fs
end

function ns.TrackHealthBar(hp)
	if hp then
		trackedHealthBars[hp] = true
	end
	return hp
end

function ns.TrackBackdropFrame(frame)
	if frame then
		trackedBackdrops[frame] = true
	end
	return frame
end

function ns.GetTrackedBackdrops()
	return trackedBackdrops
end

function ns.ApplyMedia()
	local texByCat = {
		default = ns.GetStatusBarTexture(),
		health = ns.GetStatusBarTexture("health"),
		power = ns.GetStatusBarTexture("power"),
		castbar = ns.GetStatusBarTexture("castbar"),
	}
	local fontByCat = {
		default = ns.GetFontPath(),
		health = ns.GetFontPath("health"),
		power = ns.GetFontPath("power"),
		castbar = ns.GetFontPath("castbar"),
	}
	local flags = ns.GetFontFlags()
	local offset = ns.GetFontSizeOffset()
	local alpha = ns.GetBarAlpha()
	local borderSize = ns.GetBorderSize()

	ns.TEXTURE = texByCat.default
	ns.FONT = fontByCat.default

	for bar, cat in pairs(trackedStatusBars) do
		if not IsObjectForbidden(bar) and bar.SetStatusBarTexture then
			pcall(bar.SetStatusBarTexture, bar, texByCat[cat] or texByCat.default)
		end
	end
	for tex, cat in pairs(trackedBarTextures) do
		if not IsObjectForbidden(tex) and tex.SetTexture then
			pcall(tex.SetTexture, tex, texByCat[cat] or texByCat.default)
		end
	end
	for hp in pairs(trackedHealthBars) do
		if not IsObjectForbidden(hp) and hp.SetAlpha then
			pcall(hp.SetAlpha, hp, alpha)
		end
	end
	for fs, info in pairs(trackedFontStrings) do
		if not IsObjectForbidden(fs) then
			local baseSize = type(info) == "table" and info.size or info
			local cat = type(info) == "table" and info.category or "default"
			local fPath = fontByCat[cat] or fontByCat.default
			local sz = math.max(7, (baseSize or 12) + offset)
			ns.SetFontWithFallback(fs, fPath, sz, flags)
		end
	end

	if ns.ApplyBackdropBorderSize then
		ns.ApplyBackdropBorderSize(borderSize)
	end
	if ns.ApplyHealthColors then
		ns.ApplyHealthColors()
	end
	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			if obj.Power and obj.Power.ForceUpdate then
				obj.Power:ForceUpdate()
			end
		end
	end
	if ns.ApplyThreatSettings then
		ns.ApplyThreatSettings()
	end
end

local LIVE_OPTIONS = {
	enableFader = true,
	fadeOutAlpha = true,
	firstNameOnly = true,
	shortRaceNames = true,
	showPlayerClass = true,
	colorPlayerClass = true,
	showMinimapIcon = true,
	showCompartmentIcon = true,
	enableLDBFeed = true,
	enableClickCast = true,
	clickCastPlayer = true,
	clickCastTarget = true,
	clickCastFocus = true,
	clickCastTooltip = true,
	showTargetHighlight = true,
	enableThreatHighlight = true,
	threatStyle = true,
	threatGlowSpeed = true,
	threatGlowLines = true,
	threatGlowThickness = true,
	threatGlowScale = true,
	threatGlowBorder = true,
	showTargetThreat = true,
	targetThreatRawPct = true,
	desaturateOtherDebuffs = true,
	highlightExpiringAuras = true,
	highlightDispellableDebuffs = true,
	dispelGlowStyle = true,
	interruptCastGlow = true,
	interruptCastGlowStyle = true,
	interruptCastGlowColor = true,
	interruptCastGlowThickness = true,
	healthColorMode = true,
	healthColorPlayerOnly = true,
	friendlyLevelColor = true,
	friendlyLevelUseDifficulty = true,
	statusBarTexture = true,
	healthBarTexture = true,
	powerBarTexture = true,
	castBarTexture = true,
	fontName = true,
	healthBarFont = true,
	powerBarFont = true,
	castBarFont = true,
	fontOutline = true,
	fontSizeOffset = true,
	fallbackFontSizeOffset = true,
	barAlpha = true,
	borderSize = true,
	smoothBars = true,
	partySpacing = true,
	partyDebuffPosition = true,
	partyPetPosition = true,
	partyPetSpacing = true,
	partyPetOffset = true,
	partyPetWidth = true,
	partyPetHeight = true,
	partyPetShowName = true,
	partyPetShowHealth = true,
	partyPetShowThreat = true,
	bossSpacing = true,
	arenaSpacing = true,
	raidGroupsPerRow = true,
	raidSpacingX = true,
	raidSpacingY = true,
	nameplateShowLevel = true,
	nameplateShowHealth = true,
	nameplateColorThreat = true,
	nameplateTargetHighlight = true,
	nameplateWidth = true,
	nameplateHeight = true,
	nameplateFontSize = true,
	nameplateNonTargetAlpha = true,
	rangeAlpha = true,
	enableManaRegenSpark = true,
	enableEnergyTickSpark = true,
	showCastbarIcon = true,
	showCastbarLatency = true,
}

local TAB_OPTION_KEYS = {
	general = {
		"firstNameOnly", "shortRaceNames", "showPlayerClass", "colorPlayerClass", "hideSelfInfo", "enableHealthPrediction",
		"enableFader", "fadeOutAlpha", "removeBuffs", "showMinimapIcon", "showCompartmentIcon", "enableLDBFeed",
	},
	frames = {
		"showPortraits", "showPartyPortraits", "use2DPortraits", "showTargetTarget", "showTargetTargetTarget",
		"showBossFrames", "bossSpacing", "showArenaFrames", "arenaSpacing",
		"enableClassPower", "useComboDots", "enableSwingBar", "enableManaRegenSpark", "enableEnergyTickSpark", "enableTotemBar", "oUFRuneBar",
	},
	sizing = {
		"playerWidth", "playerHeight", "targetWidth", "targetHeight",
		"partyWidth", "partyHeight", "partyPetWidth", "partyPetHeight",
		"raidWidth", "raidHeight",
		"focusWidth", "focusHeight", "totWidth", "totHeight",
		"petWidth", "petHeight", "bossWidth", "bossHeight", "arenaWidth", "arenaHeight",
		"swingWidth", "swingHeight",
		"playerAuraSize", "targetAuraSize", "focusAuraSize", "partyAuraSize",
	},
	auras = {
		"playerShowBuffs", "playerShowDebuffs", "playerCastBar",
		"targetShowBuffs", "targetShowDebuffs", "targetCastBar",
		"focusShowBuffs", "focusShowDebuffs", "focusCastBar",
		"partyShowBuffs", "partyShowDebuffs", "partyCastBar",
		"petShowAura", "petShowDebuffs", "petCastBar",
		"bossShowBuffs", "bossShowDebuffs", "bossCastBar", "showCastbarIcon", "showCastbarLatency", "auraSizeOffset",
		"desaturateOtherDebuffs", "highlightDispellableDebuffs", "dispelGlowStyle", "highlightExpiringAuras",
		"interruptCastGlow", "interruptCastGlowStyle", "interruptCastGlowColor", "interruptCastGlowThickness",
	},
	party = {
		"hidePartyInRaid", "showPartyPets", "partyPetPosition", "partyPetSpacing", "partyPetOffset",
		"partyPetShowName", "partyPetShowHealth", "partyPetShowThreat",
		"showPartyTargets", "showTargetHighlight", "partyDebuffPosition", "partySpacing", "rangeAlpha",
	},
	raid = {
		"showRaidFrames", "raidInParty", "hideCompactRaidManager", "raidShowPrivateAuras",
		"raidShowHoTs", "raidSortByRole", "raidGroupsPerRow", "raidMaxGroups",
		"raidSpacingX", "raidSpacingY",
	},
	nameplates = {
		"enableNameplates", "nameplateCastBar", "nameplateShowDebuffs",
		"nameplateShowLevel", "nameplateShowHealth", "nameplateColorThreat", "nameplateTargetHighlight",
		"nameplateWidth", "nameplateHeight", "nameplateAuraSize", "nameplateFontSize", "nameplateNonTargetAlpha",
	},
	clickcast = {
		"enableClickCast", "clickCastPlayer", "clickCastTarget", "clickCastFocus", "clickCastTooltip",
	},
	colors = {
		"healthColorMode", "healthColorPlayerOnly", "friendlyLevelColor", "friendlyLevelUseDifficulty",
	},
	threat = {
		"enableThreatHighlight", "threatStyle",
		"threatGlowSpeed", "threatGlowLines", "threatGlowThickness", "threatGlowScale", "threatGlowBorder",
		"showTargetThreat", "targetThreatRawPct",
	},
	appearance = {
		"statusBarTexture", "healthBarTexture", "powerBarTexture", "castBarTexture",
		"fontName", "healthBarFont", "powerBarFont", "castBarFont",
		"fontOutline", "fontSizeOffset", "fallbackFontSizeOffset", "barAlpha", "borderSize", "smoothBars",
	},
	profiles = {},
}

local configFrame
local pendingCustomSpellCallback
local pendingCustomSpellInitial

local function GetStaticPopupEditBox(dialog)
	return dialog.editBox or (dialog.GetEditBox and dialog:GetEditBox()) or _G[dialog:GetName() .. "EditBox"]
end

if StaticPopupDialogs then
	StaticPopupDialogs["OUF_BRUN_RESET_ALL"] = {
		text = "|cffff8000oUF_Brun|r\n\nReset ALL settings across every tab, custom class colors, click-cast bindings, and frame positions back to defaults?",
		button1 = YES or "Yes",
		button2 = CANCEL or "Cancel",
		OnAccept = function()
			if InCombatLockdown() or not ns.ResetDefaults then return end
			local freshOpts = ns.ResetDefaults()
			if configFrame and configFrame.SyncAllControls then
				configFrame.SyncAllControls(freshOpts, true)
			end
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}

	StaticPopupDialogs["OUF_BRUN_CLICKCAST_SPELL"] = {
		text = "|cffff8000oUF_Brun|r\n\nEnter exact spell or macro spell name for this click binding:",
		button1 = ACCEPT or "Accept",
		button2 = CANCEL or "Cancel",
		hasEditBox = true,
		maxLetters = 80,
		OnShow = function(self)
			local eb = GetStaticPopupEditBox(self)
			if eb then
				eb:SetText(pendingCustomSpellInitial or "")
				eb:SetFocus()
				eb:HighlightText()
			end
		end,
		OnAccept = function(self)
			local eb = GetStaticPopupEditBox(self)
			local text = eb and eb:GetText() or ""
			local trimmed = text:match("^%s*(.-)%s*$") or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				pendingCustomSpellInitial = nil
				cb(trimmed)
			end
		end,
		OnCancel = function()
			pendingCustomSpellCallback = nil
			pendingCustomSpellInitial = nil
		end,
		EditBoxOnEnterPressed = function(self)
			local parent = self:GetParent()
			local eb = GetStaticPopupEditBox(parent)
			local text = eb and eb:GetText() or ""
			local trimmed = text:match("^%s*(.-)%s*$") or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				pendingCustomSpellInitial = nil
				cb(trimmed)
			end
			parent:Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}

	StaticPopupDialogs["OUF_BRUN_NEW_PROFILE"] = {
		text = "|cffff8000oUF_Brun|r\n\nEnter a name for the new profile (copies current settings):",
		button1 = ACCEPT or "Accept",
		button2 = CANCEL or "Cancel",
		hasEditBox = true,
		maxLetters = 40,
		OnShow = function(self)
			local eb = GetStaticPopupEditBox(self)
			if eb then
				eb:SetText("")
				eb:SetFocus()
			end
		end,
		OnAccept = function(self)
			local eb = GetStaticPopupEditBox(self)
			local text = eb and eb:GetText() or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				cb(text)
			end
		end,
		OnCancel = function()
			pendingCustomSpellCallback = nil
		end,
		EditBoxOnEnterPressed = function(self)
			local parent = self:GetParent()
			local eb = GetStaticPopupEditBox(parent)
			local text = eb and eb:GetText() or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				cb(text)
			end
			parent:Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end

local function OpenCustomSpellPopup(initialText, onAccept)
	if not StaticPopup_Show then return end
	pendingCustomSpellInitial = initialText or ""
	pendingCustomSpellCallback = onAccept
	local popup = StaticPopup_Show("OUF_BRUN_CLICKCAST_SPELL")
	if popup then popup:Raise() end
end

if StaticPopupDialogs then
	StaticPopupDialogs["OUF_BRUN_CLICKCAST_MACRO"] = {
		text = "|cffff8000oUF_Brun|r\n\nEnter macro text for this click binding (e.g. /cast [@mouseover,help] Flash Heal):",
		button1 = ACCEPT or "Accept",
		button2 = CANCEL or "Cancel",
		hasEditBox = true,
		maxLetters = 255,
		OnShow = function(self)
			local eb = GetStaticPopupEditBox(self)
			if eb then
				eb:SetText(pendingCustomSpellInitial or "")
				eb:SetFocus()
				eb:HighlightText()
			end
		end,
		OnAccept = function(self)
			local eb = GetStaticPopupEditBox(self)
			local text = eb and eb:GetText() or ""
			local trimmed = text:match("^%s*(.-)%s*$") or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				pendingCustomSpellInitial = nil
				cb(trimmed)
			end
		end,
		OnCancel = function()
			pendingCustomSpellCallback = nil
			pendingCustomSpellInitial = nil
		end,
		EditBoxOnEnterPressed = function(self)
			local parent = self:GetParent()
			local eb = GetStaticPopupEditBox(parent)
			local text = eb and eb:GetText() or ""
			local trimmed = text:match("^%s*(.-)%s*$") or ""
			if pendingCustomSpellCallback then
				local cb = pendingCustomSpellCallback
				pendingCustomSpellCallback = nil
				pendingCustomSpellInitial = nil
				cb(trimmed)
			end
			parent:Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end

local function OpenCustomMacroPopup(initialText, onAccept)
	if not StaticPopup_Show then return end
	pendingCustomSpellInitial = initialText or ""
	pendingCustomSpellCallback = onAccept
	local popup = StaticPopup_Show("OUF_BRUN_CLICKCAST_MACRO")
	if popup then popup:Raise() end
end

local FLAT_BACKDROP = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	edgeSize = 1,
}

local moverBtnRef
local testBtnRef

local function StyleFlatBox(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA)
	if not frame.SetBackdrop and BackdropTemplateMixin then
		Mixin(frame, BackdropTemplateMixin)
		if frame.OnBackdropLoaded then frame:OnBackdropLoaded() end
	end
	if frame.SetBackdrop then
		frame:SetBackdrop(FLAT_BACKDROP)
		frame:SetBackdropColor(bgR, bgG, bgB, bgA)
		frame:SetBackdropBorderColor(brR, brG, brB, brA)
	end
end

function ns.UpdateMoverBtnState()
	if not moverBtnRef then return end
	local unlocked = ns.IsMoversUnlocked and ns.IsMoversUnlocked() or false
	moverBtnRef:SetLabel(unlocked and "Lock Movers" or "Unlock Movers")
	if moverBtnRef.SetActive then
		moverBtnRef:SetActive(unlocked)
	end
end

function ns.UpdateTestBtnState()
	if not testBtnRef then return end
	local active = ns.IsTestModeActive and ns.IsTestModeActive() or false
	testBtnRef:SetLabel(active and "Stop Test" or "Test Frames")
	if testBtnRef.SetActive then
		testBtnRef:SetActive(active)
	end
end

function ns.ToggleConfigGUI()
	if configFrame then
		configFrame:SetShown(not configFrame:IsShown())
		return
	end

	local FONT = ns.FONT
	local TEXTURE = ns.TEXTURE
	local FONT_SIZE = ns.FONT_SIZE or 14
	local SMALL_FONT_SIZE = ns.SMALL_FONT_SIZE or 12

	local f = CreateFrame("Frame", "oUF_BrunConfigFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	f:SetSize(580, 468)
	f:SetPoint("CENTER")
	f:SetFrameStrata("DIALOG")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	StyleFlatBox(f, 0.06, 0.06, 0.08, 0.96, 0.22, 0.22, 0.26, 1)
	tinsert(UISpecialFrames, "oUF_BrunConfigFrame")

	-- Header bar
	local headerBar = CreateFrame("Frame", nil, f)
	headerBar:SetPoint("TOPLEFT", 1, -1)
	headerBar:SetPoint("TOPRIGHT", -1, -1)
	headerBar:SetHeight(40)

	local headerBg = headerBar:CreateTexture(nil, "BACKGROUND")
	headerBg:SetAllPoints()
	headerBg:SetColorTexture(0.09, 0.09, 0.12, 1)

	local headerAccent = headerBar:CreateTexture(nil, "ARTWORK")
	headerAccent:SetPoint("TOPLEFT", 0, 0)
	headerAccent:SetPoint("TOPRIGHT", 0, 0)
	headerAccent:SetHeight(2)
	headerAccent:SetColorTexture(1, 0.5, 0, 0.9)

	local headerLine = f:CreateTexture(nil, "BORDER")
	headerLine:SetPoint("TOPLEFT", headerBar, "BOTTOMLEFT", 0, 0)
	headerLine:SetPoint("TOPRIGHT", headerBar, "BOTTOMRIGHT", 0, 0)
	headerLine:SetHeight(1)
	headerLine:SetColorTexture(1, 1, 1, 0.08)

	local title = headerBar:CreateFontString(nil, "OVERLAY")
	title:SetFont(FONT, FONT_SIZE + 2, "OUTLINE")
	title:SetPoint("LEFT", 16, 0)
	title:SetText("|cffff8000oUF_Brun|r  |cffe6e6e6Settings|r")

	local version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version"))
		or (GetAddOnMetadata and GetAddOnMetadata(addonName, "Version"))
	if version and version ~= "" then
		local verLabel = version:find("@", 1, true) and "dev"
			or (version:match("^[vV]") and version or ("v" .. version))
		local verText = headerBar:CreateFontString(nil, "OVERLAY")
		verText:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		verText:SetPoint("LEFT", title, "RIGHT", 8, -1)
		verText:SetTextColor(0.55, 0.55, 0.6)
		verText:SetText(verLabel)
	end

	local closeBtn = CreateFrame("Button", nil, headerBar, BackdropTemplateMixin and "BackdropTemplate" or nil)
	closeBtn:SetSize(24, 24)
	closeBtn:SetPoint("RIGHT", -10, 0)
	StyleFlatBox(closeBtn, 0.14, 0.14, 0.17, 1, 0.25, 0.25, 0.3, 1)
	local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY")
	closeTxt:SetFont(FONT, FONT_SIZE, "OUTLINE")
	closeTxt:SetPoint("CENTER", 0, 0)
	closeTxt:SetText("X")
	closeTxt:SetTextColor(0.8, 0.8, 0.85)
	closeBtn:SetScript("OnEnter", function(self)
		self:SetBackdropColor(0.65, 0.16, 0.16, 1)
		self:SetBackdropBorderColor(0.9, 0.3, 0.3, 1)
		closeTxt:SetTextColor(1, 1, 1)
	end)
	closeBtn:SetScript("OnLeave", function(self)
		self:SetBackdropColor(0.14, 0.14, 0.17, 1)
		self:SetBackdropBorderColor(0.25, 0.25, 0.3, 1)
		closeTxt:SetTextColor(0.8, 0.8, 0.85)
	end)
	closeBtn:SetScript("OnClick", function() f:Hide() end)

	-- Footer bar
	local footerBar = CreateFrame("Frame", nil, f)
	footerBar:SetPoint("BOTTOMLEFT", 1, 1)
	footerBar:SetPoint("BOTTOMRIGHT", -1, 1)
	footerBar:SetHeight(48)

	local footerBg = footerBar:CreateTexture(nil, "BACKGROUND")
	footerBg:SetAllPoints()
	footerBg:SetColorTexture(0.08, 0.08, 0.10, 1)

	local footerLine = f:CreateTexture(nil, "BORDER")
	footerLine:SetPoint("BOTTOMLEFT", footerBar, "TOPLEFT", 0, 0)
	footerLine:SetPoint("BOTTOMRIGHT", footerBar, "TOPRIGHT", 0, 0)
	footerLine:SetHeight(1)
	footerLine:SetColorTexture(1, 1, 1, 0.08)

	-- Left navigation sidebar
	local sidebar = CreateFrame("Frame", nil, f)
	sidebar:SetPoint("TOPLEFT", headerBar, "BOTTOMLEFT", 0, -1)
	sidebar:SetPoint("BOTTOMLEFT", footerBar, "TOPLEFT", 0, 1)
	sidebar:SetWidth(138)

	local sidebarBg = sidebar:CreateTexture(nil, "BACKGROUND")
	sidebarBg:SetAllPoints()
	sidebarBg:SetColorTexture(0.045, 0.045, 0.06, 0.95)

	local sidebarLine = f:CreateTexture(nil, "BORDER")
	sidebarLine:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 0, 0)
	sidebarLine:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMRIGHT", 0, 0)
	sidebarLine:SetWidth(1)
	sidebarLine:SetColorTexture(1, 1, 1, 0.08)

	local statusHint = sidebar:CreateFontString(nil, "OVERLAY")
	statusHint:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
	statusHint:SetPoint("BOTTOMLEFT", 12, 12)
	statusHint:SetPoint("BOTTOMRIGHT", -10, 12)
	statusHint:SetJustifyH("LEFT")
	statusHint:SetTextColor(0.5, 0.5, 0.56)
	statusHint:SetText("Live options apply\ninstantly.")

	-- Right content host
	local contentArea = CreateFrame("Frame", nil, f)
	contentArea:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 1, 0)
	contentArea:SetPoint("BOTTOMRIGHT", footerBar, "TOPRIGHT", 0, 1)

	-- Shared state & helpers
	local checkboxes = {}
	local dependentControls = {}
	local reloadNeeded = false
	local reloadBtn

	local function UpdateReloadHint()
		if reloadNeeded then
			statusHint:SetTextColor(1, 0.62, 0.2)
			statusHint:SetText("Reload UI to apply\nstructural changes.")
		else
			statusHint:SetTextColor(0.5, 0.5, 0.56)
			statusHint:SetText("Live options apply\ninstantly.")
		end
		if reloadBtn and reloadBtn.SetAccent then
			reloadBtn:SetAccent(reloadNeeded)
		end
	end

	local function RefreshDependencies()
		local curOpts = ns.GetOptionsDB()
		for _, item in ipairs(dependentControls) do
			local enabled = false
			if type(item.dependsOn) == "table" then
				for _, k in ipairs(item.dependsOn) do
					if curOpts[k] then
						enabled = true
						break
					end
				end
			else
				enabled = curOpts[item.dependsOn] and true or false
			end
			item.setEnabled(enabled)
		end
	end

	local function OnOptionChanged(key, checked)
		ns.GetOptionsDB()[key] = checked
		ns.ApplySavedOptions()
		if key == "firstNameOnly" or key == "shortRaceNames" or key == "showPlayerClass" or key == "colorPlayerClass" then
			for _, obj in ipairs(oUF.objects) do
				if obj.UpdateTags then obj:UpdateTags() end
			end
		end
		if not LIVE_OPTIONS[key] then
			reloadNeeded = true
			UpdateReloadHint()
		elseif key == "enableLDBFeed" and not checked and ns.IsLDBFeedActive and ns.IsLDBFeedActive() then
			reloadNeeded = true
			UpdateReloadHint()
		end
		RefreshDependencies()
	end

	local function CreateActionButton(parent, label, btnW, btnH, onClick)
		local btn = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
		btn:SetSize(btnW, btnH)
		StyleFlatBox(btn, 0.13, 0.13, 0.16, 1, 0.28, 0.28, 0.34, 1)

		local txt = btn:CreateFontString(nil, "OVERLAY")
		txt:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		txt:SetPoint("CENTER", 0, 0)
		txt:SetText(label)
		txt:SetTextColor(0.92, 0.92, 0.95)
		btn.label = txt
		btn._active = false
		btn._accent = false
		btn._hovered = false

		local function RefreshStyle()
			if btn._active or btn._accent then
				if btn._hovered then
					btn:SetBackdropColor(0.75, 0.38, 0.05, 1)
				else
					btn:SetBackdropColor(0.58, 0.28, 0.04, 0.95)
				end
				btn:SetBackdropBorderColor(1, 0.56, 0.12, 1)
				txt:SetTextColor(1, 1, 1)
			elseif btn._hovered then
				btn:SetBackdropColor(0.20, 0.20, 0.25, 1)
				btn:SetBackdropBorderColor(0.48, 0.48, 0.56, 1)
				txt:SetTextColor(1, 1, 1)
			else
				btn:SetBackdropColor(0.13, 0.13, 0.16, 1)
				btn:SetBackdropBorderColor(0.28, 0.28, 0.34, 1)
				txt:SetTextColor(0.92, 0.92, 0.95)
			end
		end

		function btn:SetLabel(text)
			txt:SetText(text)
		end
		function btn:SetActive(state)
			btn._active = state and true or false
			RefreshStyle()
		end
		function btn:SetAccent(state)
			btn._accent = state and true or false
			RefreshStyle()
		end

		btn:SetScript("OnEnter", function()
			btn._hovered = true
			RefreshStyle()
		end)
		btn:SetScript("OnLeave", function()
			btn._hovered = false
			RefreshStyle()
		end)
		btn:SetScript("OnClick", onClick)
		return btn
	end

	local function CreateCard(parent, cardTitle, cardHeight, yOffset)
		local card = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
		card:SetPoint("TOPLEFT", 14, -yOffset)
		card:SetPoint("TOPRIGHT", -14, -yOffset)
		card:SetHeight(cardHeight)
		StyleFlatBox(card, 0.09, 0.09, 0.12, 0.9, 1, 1, 1, 0.07)

		local hdr = card:CreateFontString(nil, "OVERLAY")
		hdr:SetFont(FONT, SMALL_FONT_SIZE + 1, "OUTLINE")
		hdr:SetPoint("TOPLEFT", 12, -10)
		hdr:SetTextColor(1, 0.72, 0.18)
		hdr:SetText(cardTitle)

		local line = card:CreateTexture(nil, "BORDER")
		line:SetPoint("TOPLEFT", 12, -26)
		line:SetPoint("TOPRIGHT", -12, -26)
		line:SetHeight(1)
		line:SetColorTexture(1, 1, 1, 0.06)

		return card
	end

	local function CreateCheckVisual(parent)
		local box = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
		box:SetSize(15, 15)
		StyleFlatBox(box, 0.05, 0.05, 0.07, 1, 0.34, 0.34, 0.40, 1)

		local fill = box:CreateTexture(nil, "ARTWORK")
		fill:SetPoint("TOPLEFT", 3, -3)
		fill:SetPoint("BOTTOMRIGHT", -3, 3)
		fill:SetTexture(TEXTURE)
		fill:SetVertexColor(1, 0.55, 0.08, 1)
		box.fill = fill

		function box:SetCheckedVisual(checked, enabled)
			fill:SetShown(checked)
			if not enabled then
				box:SetBackdropBorderColor(0.24, 0.24, 0.28, 0.6)
				fill:SetVertexColor(0.55, 0.42, 0.25, 0.55)
			elseif checked then
				box:SetBackdropBorderColor(1, 0.56, 0.12, 1)
				fill:SetVertexColor(1, 0.55, 0.08, 1)
			else
				box:SetBackdropBorderColor(0.36, 0.36, 0.42, 1)
			end
		end

		return box
	end

	local function CreateToggleRow(card, def, rowIndex)
		local opts = ns.GetOptionsDB()
		local y = 32 + (rowIndex - 1) * 24
		local indent = def.indent and 18 or 0

		local row = CreateFrame("Button", nil, card)
		row:SetPoint("TOPLEFT", 8 + indent, -y)
		row:SetPoint("TOPRIGHT", -8, -y)
		row:SetHeight(22)

		local hoverBg = row:CreateTexture(nil, "BACKGROUND")
		hoverBg:SetAllPoints()
		hoverBg:SetColorTexture(1, 1, 1, 0.045)
		hoverBg:Hide()

		local box = CreateCheckVisual(row)
		box:SetPoint("LEFT", 6, 0)

		local label = row:CreateFontString(nil, "OVERLAY")
		label:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		label:SetPoint("LEFT", box, "RIGHT", 8, 0)
		label:SetJustifyH("LEFT")
		label:SetText(def.label)
		label:SetTextColor(0.92, 0.92, 0.95)

		if LIVE_OPTIONS[def.key] then
			local liveTag = row:CreateFontString(nil, "OVERLAY")
			liveTag:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			liveTag:SetPoint("RIGHT", -6, 0)
			liveTag:SetTextColor(0.35, 0.78, 0.45)
			liveTag:SetText("LIVE")
			row.liveTag = liveTag
			label:SetPoint("RIGHT", liveTag, "LEFT", -8, 0)
		else
			label:SetPoint("RIGHT", -8, 0)
		end

		local isChecked = opts[def.key] and true or false
		local isEnabled = true

		local function Refresh()
			box:SetCheckedVisual(isChecked, isEnabled)
			if isEnabled then
				label:SetTextColor(0.92, 0.92, 0.95)
			else
				label:SetTextColor(0.45, 0.45, 0.50)
			end
			if row.liveTag then
				row.liveTag:SetAlpha(isEnabled and 1 or 0.35)
			end
		end

		local control = {
			SetChecked = function(_, val)
				isChecked = val and true or false
				Refresh()
			end,
		}
		checkboxes[def.key] = control

		if def.dependsOn then
			table.insert(dependentControls, {
				dependsOn = def.dependsOn,
				setEnabled = function(enabled)
					isEnabled = enabled
					Refresh()
				end,
			})
		end

		row:SetScript("OnEnter", function(self)
			if isEnabled then hoverBg:Show() end
			if def.tip or (not isEnabled and def.dependsLabel) then
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(def.label, 1, 0.82, 0)
				if def.tip then
					GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				end
				if not isEnabled and def.dependsLabel then
					GameTooltip:AddLine("Requires '" .. def.dependsLabel .. "' to be enabled.", 1, 0.45, 0.35, true)
				elseif LIVE_OPTIONS[def.key] then
					GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				else
					GameTooltip:AddLine("Requires Reload UI to apply.", 0.65, 0.65, 0.7)
				end
				GameTooltip:Show()
			end
		end)
		row:SetScript("OnLeave", function()
			hoverBg:Hide()
			GameTooltip:Hide()
		end)
		row:SetScript("OnClick", function()
			if not isEnabled then return end
			isChecked = not isChecked
			Refresh()
			OnOptionChanged(def.key, isChecked)
		end)

		Refresh()
		return row
	end

	local function CreateMatrixCell(parent, key, tipLabel, xCenter, yTop)
		local opts = ns.GetOptionsDB()
		local btn = CreateFrame("Button", nil, parent)
		btn:SetSize(28, 22)
		btn:SetPoint("TOP", parent, "TOPLEFT", xCenter, -yTop)

		local hoverBg = btn:CreateTexture(nil, "BACKGROUND")
		hoverBg:SetAllPoints()
		hoverBg:SetColorTexture(1, 1, 1, 0.06)
		hoverBg:Hide()

		local box = CreateCheckVisual(btn)
		box:SetPoint("CENTER")

		local isChecked = opts[key] and true or false
		local function Refresh()
			box:SetCheckedVisual(isChecked, true)
		end

		checkboxes[key] = {
			SetChecked = function(_, val)
				isChecked = val and true or false
				Refresh()
			end,
		}

		btn:SetScript("OnEnter", function(self)
			hoverBg:Show()
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(tipLabel, 1, 0.82, 0)
			GameTooltip:AddLine("Requires Reload UI to apply.", 0.65, 0.65, 0.7)
			GameTooltip:Show()
		end)
		btn:SetScript("OnLeave", function()
			hoverBg:Hide()
			GameTooltip:Hide()
		end)
		btn:SetScript("OnClick", function()
			isChecked = not isChecked
			Refresh()
			OnOptionChanged(key, isChecked)
		end)

		Refresh()
		return btn
	end

	local function CreateFlatSlider(parent, cfg)
		local yOff = cfg.yOffset or 0
		local minVal = cfg.minVal or 0
		local maxVal = cfg.maxVal or 100
		local step = cfg.step or 1
		local showLive = (cfg.live ~= false)
		local xLeft = cfg.xLeft or 14
		local xRight = cfg.xRight or -14

		if cfg.divider ~= false then
			local div = parent:CreateTexture(nil, "BORDER")
			div:SetPoint("TOPLEFT", 12, -yOff)
			div:SetPoint("TOPRIGHT", -12, -yOff)
			div:SetHeight(1)
			div:SetColorTexture(1, 1, 1, 0.06)
		end

		local lbl = parent:CreateFontString(nil, "OVERLAY")
		lbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		lbl:SetPoint("TOPLEFT", xLeft, -(yOff + 8))
		lbl:SetTextColor(0.92, 0.92, 0.95)
		lbl:SetText(cfg.label or "")

		local liveBadge
		if showLive then
			liveBadge = parent:CreateFontString(nil, "OVERLAY")
			liveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			liveBadge:SetPoint("TOPRIGHT", xRight, -(yOff + 9))
			liveBadge:SetTextColor(0.35, 0.78, 0.45)
			liveBadge:SetText("LIVE")
		end

		local valText = parent:CreateFontString(nil, "OVERLAY")
		valText:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		if liveBadge then
			valText:SetPoint("RIGHT", liveBadge, "LEFT", -6, 0)
		else
			valText:SetPoint("TOPRIGHT", xRight, -(yOff + 8))
		end
		valText:SetJustifyH("RIGHT")
		valText:SetTextColor(1, 0.84, 0.45)

		local slider = CreateFrame("Slider", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
		slider:SetPoint("TOPLEFT", xLeft, -(yOff + 28))
		slider:SetPoint("TOPRIGHT", xRight, -(yOff + 28))
		slider:SetHeight(14)
		slider:SetOrientation("HORIZONTAL")
		slider:SetMinMaxValues(minVal, maxVal)
		slider:SetValueStep(step)
		if slider.SetObeyStepOnDrag then
			slider:SetObeyStepOnDrag(true)
		end
		slider:EnableMouseWheel(true)

		local track = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
		track:SetPoint("LEFT", slider, "LEFT", 0, 0)
		track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
		track:SetHeight(6)
		StyleFlatBox(track, 0.05, 0.05, 0.07, 1, 0.28, 0.28, 0.34, 1)
		slider:SetFrameLevel(track:GetFrameLevel() + 2)

		local thumb = slider:CreateTexture(nil, "OVERLAY")
		thumb:SetSize(10, 14)
		thumb:SetColorTexture(1, 0.56, 0.12, 1)
		slider:SetThumbTexture(thumb)

		local fill = track:CreateTexture(nil, "ARTWORK")
		fill:SetPoint("TOPLEFT", track, "TOPLEFT", 1, -1)
		fill:SetPoint("BOTTOM", track, "BOTTOM", 0, 1)
		fill:SetPoint("RIGHT", thumb, "CENTER", 0, 0)
		fill:SetColorTexture(0.85, 0.45, 0.08, 0.95)

		local minLbl = parent:CreateFontString(nil, "OVERLAY")
		minLbl:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		minLbl:SetPoint("TOPLEFT", xLeft, -(yOff + 45))
		minLbl:SetTextColor(0.55, 0.55, 0.62)
		minLbl:SetText(cfg.minText or tostring(minVal))

		local maxLbl = parent:CreateFontString(nil, "OVERLAY")
		maxLbl:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		maxLbl:SetPoint("TOPRIGHT", xRight, -(yOff + 45))
		maxLbl:SetTextColor(0.55, 0.55, 0.62)
		maxLbl:SetText(cfg.maxText or tostring(maxVal))

		local function SnapValue(v)
			local snapped = math.floor(((v - minVal) / step) + 0.5) * step + minVal
			return math.max(minVal, math.min(maxVal, snapped))
		end

		local function FormatText(v)
			return cfg.formatVal and cfg.formatVal(v) or tostring(v)
		end

		function slider:SetValueSilent(v)
			local snapped = SnapValue(tonumber(v) or minVal)
			self._updating = true
			self:SetValue(snapped)
			self._updating = nil
			valText:SetText(FormatText(snapped))
			fill:SetShown(snapped > minVal)
		end

		function slider:SetEnabledState(enabled)
			local en = (enabled ~= false)
			self._disabled = not en
			self:EnableMouse(en)
			self:EnableMouseWheel(en)
			local a = en and 1 or 0.42
			lbl:SetAlpha(a)
			valText:SetAlpha(a)
			minLbl:SetAlpha(a)
			maxLbl:SetAlpha(a)
			track:SetAlpha(a)
			thumb:SetAlpha(a)
			if liveBadge then
				liveBadge:SetAlpha(a)
			end
		end

		slider:SetScript("OnEnter", function(self)
			if not self._disabled then
				track:SetBackdropBorderColor(1, 0.56, 0.12, 1)
			end
			if cfg.tip then
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(cfg.label or "", 1, 0.82, 0)
				GameTooltip:AddLine(cfg.tip, 0.85, 0.85, 0.9, true)
				if self._disabled and cfg.disabledTip then
					GameTooltip:AddLine(cfg.disabledTip, 1, 0.45, 0.35, true)
				end
				GameTooltip:Show()
			end
		end)
		slider:SetScript("OnLeave", function()
			track:SetBackdropBorderColor(0.28, 0.28, 0.34, 1)
			GameTooltip:Hide()
		end)
		slider:SetScript("OnMouseWheel", function(self, delta)
			if self._disabled then return end
			local cur = SnapValue(self:GetValue())
			self:SetValue(SnapValue(cur + (delta > 0 and step or -step)))
		end)
		slider:SetScript("OnValueChanged", function(self, value)
			if self._updating or self._disabled then return end
			local snapped = SnapValue(value)
			if math.abs(value - snapped) > 0.0001 then
				self._updating = true
				self:SetValue(snapped)
				self._updating = nil
			end
			valText:SetText(FormatText(snapped))
			fill:SetShown(snapped > minVal)
			if cfg.onChanged then
				cfg.onChanged(snapped)
			end
		end)

		function slider:SetLabel(text)
			cfg.label = text
			lbl:SetText(text or "")
		end

		return slider
	end

	local function OpenColorPicker(r, g, b, onChanged, onCancel)
		if ColorPickerFrame.SetupColorPickerAndShow then
			ColorPickerFrame:SetupColorPickerAndShow({
				swatchFunc = function()
					local nr, ng, nb = ColorPickerFrame:GetColorRGB()
					onChanged(nr, ng, nb)
				end,
				cancelFunc = function()
					onCancel()
				end,
				r = r,
				g = g,
				b = b,
				hasOpacity = false,
			})
		else
			ColorPickerFrame:Hide()
			ColorPickerFrame.hasOpacity = false
			ColorPickerFrame.previousValues = { r, g, b }
			ColorPickerFrame.func = function()
				local nr, ng, nb = ColorPickerFrame:GetColorRGB()
				onChanged(nr, ng, nb)
			end
			ColorPickerFrame.cancelFunc = function()
				onCancel()
			end
			ColorPickerFrame:SetColorRGB(r, g, b)
			ColorPickerFrame:Show()
		end
	end

	-- Virtualized dropdown picker for LibSharedMedia statusbars & fonts
	local dropdownCloseOverlay = CreateFrame("Button", nil, UIParent)
	dropdownCloseOverlay:SetAllPoints(UIParent)
	dropdownCloseOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
	dropdownCloseOverlay:EnableMouse(true)
	dropdownCloseOverlay:Hide()

	local mediaDropdown = CreateFrame("Frame", nil, dropdownCloseOverlay, BackdropTemplateMixin and "BackdropTemplate" or nil)
	mediaDropdown:SetSize(244, 208)
	mediaDropdown:SetFrameLevel(dropdownCloseOverlay:GetFrameLevel() + 2)
	mediaDropdown:EnableMouse(true)
	mediaDropdown:EnableMouseWheel(true)
	mediaDropdown:SetClampedToScreen(true)
	StyleFlatBox(mediaDropdown, 0.05, 0.05, 0.07, 0.98, 0.34, 0.34, 0.42, 1)

	local VISIBLE_ROWS = 9
	local dropdownItems = {}
	local dropdownOffset = 0
	local dropdownMediaType = "statusbar"
	local dropdownSelectedKey = nil
	local dropdownOnSelect = nil
	local dropdownAnchor = nil
	local dropdownRows = {}
	local choiceDropdown

	local scrollTrack = mediaDropdown:CreateTexture(nil, "BORDER")
	scrollTrack:SetPoint("TOPRIGHT", -4, -6)
	scrollTrack:SetPoint("BOTTOMRIGHT", -4, 6)
	scrollTrack:SetWidth(3)
	scrollTrack:SetColorTexture(1, 1, 1, 0.08)

	local scrollThumb = mediaDropdown:CreateTexture(nil, "ARTWORK")
	scrollThumb:SetWidth(3)
	scrollThumb:SetColorTexture(1, 0.55, 0.1, 0.85)

	local function CloseMediaDropdown()
		mediaDropdown:Hide()
		if choiceDropdown then
			choiceDropdown:Hide()
		end
		dropdownCloseOverlay:Hide()
		dropdownAnchor = nil
	end

	dropdownCloseOverlay:SetScript("OnClick", CloseMediaDropdown)

	local function RefreshMediaDropdownRows()
		local total = #dropdownItems
		local maxOff = math.max(0, total - VISIBLE_ROWS)
		dropdownOffset = math.max(0, math.min(dropdownOffset, maxOff))

		local showScroll = (total > VISIBLE_ROWS)
		scrollTrack:SetShown(showScroll)
		scrollThumb:SetShown(showScroll)
		if showScroll then
			local trackH = 196
			local thumbH = math.max(18, math.floor(trackH * (VISIBLE_ROWS / total)))
			local travel = trackH - thumbH
			local ratio = (maxOff > 0) and (dropdownOffset / maxOff) or 0
			scrollThumb:ClearAllPoints()
			scrollThumb:SetHeight(thumbH)
			scrollThumb:SetPoint("TOPRIGHT", mediaDropdown, "TOPRIGHT", -4, -(6 + ratio * travel))
		end

		for i = 1, VISIBLE_ROWS do
			local row = dropdownRows[i]
			local key = dropdownItems[dropdownOffset + i]
			if key ~= nil then
				row._key = key
				local isSelected = (key == (dropdownSelectedKey or ""))
				row.activeBg:SetShown(isSelected)
				local opts = ns.GetOptionsDB()
				local defKey = (dropdownMediaType == "statusbar") and (opts.statusBarTexture or "oUF_Brun") or (opts.fontName or "oUF_Brun")
				local fetchKey = (key == "") and defKey or key
				local dispLabel = (key == "") and ("Use Default (" .. defKey .. ")") or key
				if dropdownMediaType == "statusbar" then
					row.previewBar:SetTexture(ns.FetchMedia("statusbar", fetchKey))
					row.previewBar:SetVertexColor(isSelected and 1 or 0.35, isSelected and 0.56 or 0.52, isSelected and 0.12 or 0.68, 0.55)
					row.previewBar:Show()
					row.label:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
				else
					row.previewBar:Hide()
					if not row.label:SetFont(ns.FetchMedia("font", fetchKey), SMALL_FONT_SIZE, "OUTLINE") then
						row.label:SetFont(DEFAULT_FONT, SMALL_FONT_SIZE, "OUTLINE")
					end
				end
				row.label:SetText(dispLabel)
				if isSelected then
					row.label:SetTextColor(1, 0.84, 0.45)
				elseif key == "" then
					row.label:SetTextColor(0.74, 0.84, 0.96)
				else
					row.label:SetTextColor(0.92, 0.92, 0.95)
				end
				row:Show()
			else
				row._key = nil
				row:Hide()
			end
		end
	end

	for i = 1, VISIBLE_ROWS do
		local row = CreateFrame("Button", nil, mediaDropdown)
		row:SetPoint("TOPLEFT", 5, -(5 + (i - 1) * 22))
		row:SetPoint("TOPRIGHT", -11, -(5 + (i - 1) * 22))
		row:SetHeight(21)

		local previewBar = row:CreateTexture(nil, "BACKGROUND")
		previewBar:SetPoint("TOPLEFT", 1, -1)
		previewBar:SetPoint("BOTTOMRIGHT", -1, 1)
		previewBar:Hide()
		row.previewBar = previewBar

		local activeBg = row:CreateTexture(nil, "BORDER")
		activeBg:SetAllPoints()
		activeBg:SetColorTexture(1, 0.5, 0, 0.22)
		activeBg:Hide()
		row.activeBg = activeBg

		local hoverBg = row:CreateTexture(nil, "BORDER")
		hoverBg:SetAllPoints()
		hoverBg:SetColorTexture(1, 1, 1, 0.08)
		hoverBg:Hide()

		local label = row:CreateFontString(nil, "OVERLAY")
		label:SetPoint("LEFT", 6, 0)
		label:SetPoint("RIGHT", -6, 0)
		label:SetJustifyH("LEFT")
		label:SetWordWrap(false)
		label:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		row.label = label

		row:SetScript("OnEnter", function() hoverBg:Show() end)
		row:SetScript("OnLeave", function() hoverBg:Hide() end)
		row:SetScript("OnClick", function(self)
			if self._key ~= nil and dropdownOnSelect then
				local chosen = self._key
				local cb = dropdownOnSelect
				CloseMediaDropdown()
				cb(chosen)
			end
		end)
		dropdownRows[i] = row
	end

	mediaDropdown:SetScript("OnMouseWheel", function(_, delta)
		dropdownOffset = dropdownOffset - (delta > 0 and 2 or -2)
		RefreshMediaDropdownRows()
	end)

	local function OpenMediaDropdown(anchorBtn, mediaType, currentKey, onSelect, allowDefault, alignRight)
		if dropdownCloseOverlay:IsShown() and dropdownAnchor == anchorBtn then
			CloseMediaDropdown()
			return
		end
		dropdownAnchor = anchorBtn
		dropdownMediaType = mediaType
		dropdownSelectedKey = currentKey or ""
		dropdownOnSelect = onSelect
		local rawList = ns.GetMediaList(mediaType)
		if allowDefault then
			dropdownItems = { "" }
			for _, k in ipairs(rawList) do
				table.insert(dropdownItems, k)
			end
		else
			dropdownItems = rawList
		end
		dropdownOffset = 0
		for idx, itemKey in ipairs(dropdownItems) do
			if itemKey == dropdownSelectedKey then
				dropdownOffset = math.max(0, idx - 4)
				break
			end
		end
		local listH = math.min(VISIBLE_ROWS, math.max(1, #dropdownItems)) * 22 + 10
		mediaDropdown:SetSize(244, listH)
		mediaDropdown:ClearAllPoints()
		if alignRight then
			mediaDropdown:SetPoint("TOPRIGHT", anchorBtn, "BOTTOMRIGHT", 0, -2)
		else
			mediaDropdown:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -2)
		end
		RefreshMediaDropdownRows()
		if choiceDropdown then choiceDropdown:Hide() end
		mediaDropdown:Show()
		dropdownCloseOverlay:Show()
	end

	-- Generic scrollable dropdown for Click-Cast modifiers, mouse buttons & spells
	choiceDropdown = CreateFrame("Frame", nil, dropdownCloseOverlay, BackdropTemplateMixin and "BackdropTemplate" or nil)
	choiceDropdown:SetSize(200, 208)
	choiceDropdown:SetFrameLevel(dropdownCloseOverlay:GetFrameLevel() + 2)
	choiceDropdown:EnableMouse(true)
	choiceDropdown:EnableMouseWheel(true)
	choiceDropdown:SetClampedToScreen(true)
	choiceDropdown:Hide()
	StyleFlatBox(choiceDropdown, 0.05, 0.05, 0.07, 0.98, 0.34, 0.34, 0.42, 1)

	local choiceItems = {}
	local choiceOffset = 0
	local choiceSelectedVal = nil
	local choiceOnSelect = nil
	local choiceRows = {}

	local choiceScrollTrack = choiceDropdown:CreateTexture(nil, "BORDER")
	choiceScrollTrack:SetPoint("TOPRIGHT", -4, -6)
	choiceScrollTrack:SetPoint("BOTTOMRIGHT", -4, 6)
	choiceScrollTrack:SetWidth(3)
	choiceScrollTrack:SetColorTexture(1, 1, 1, 0.08)

	local choiceScrollThumb = choiceDropdown:CreateTexture(nil, "ARTWORK")
	choiceScrollThumb:SetWidth(3)
	choiceScrollThumb:SetColorTexture(1, 0.55, 0.1, 0.85)

	local function RefreshChoiceDropdownRows()
		local total = #choiceItems
		local maxOff = math.max(0, total - VISIBLE_ROWS)
		choiceOffset = math.max(0, math.min(choiceOffset, maxOff))

		local showScroll = (total > VISIBLE_ROWS)
		choiceScrollTrack:SetShown(showScroll)
		choiceScrollThumb:SetShown(showScroll)
		if showScroll then
			local trackH = 196
			local thumbH = math.max(18, math.floor(trackH * (VISIBLE_ROWS / total)))
			local travel = trackH - thumbH
			local ratio = (maxOff > 0) and (choiceOffset / maxOff) or 0
			choiceScrollThumb:ClearAllPoints()
			choiceScrollThumb:SetHeight(thumbH)
			choiceScrollThumb:SetPoint("TOPRIGHT", choiceDropdown, "TOPRIGHT", -4, -(6 + ratio * travel))
		end

		for i = 1, VISIBLE_ROWS do
			local row = choiceRows[i]
			local item = choiceItems[choiceOffset + i]
			if item then
				row._value = item.value
				local isSelected = (choiceSelectedVal ~= nil and item.value == choiceSelectedVal)
				row.activeBg:SetShown(isSelected)
				row.label:SetText(item.label or "")
				if isSelected then
					row.label:SetTextColor(1, 0.84, 0.45)
				elseif item.r and item.g and item.b then
					row.label:SetTextColor(item.r, item.g, item.b)
				else
					row.label:SetTextColor(0.92, 0.92, 0.95)
				end
				row:Show()
			else
				row._value = nil
				row:Hide()
			end
		end
	end

	for i = 1, VISIBLE_ROWS do
		local row = CreateFrame("Button", nil, choiceDropdown)
		row:SetPoint("TOPLEFT", 5, -(5 + (i - 1) * 22))
		row:SetPoint("TOPRIGHT", -11, -(5 + (i - 1) * 22))
		row:SetHeight(21)

		local activeBg = row:CreateTexture(nil, "BORDER")
		activeBg:SetAllPoints()
		activeBg:SetColorTexture(1, 0.5, 0, 0.22)
		activeBg:Hide()
		row.activeBg = activeBg

		local hoverBg = row:CreateTexture(nil, "BORDER")
		hoverBg:SetAllPoints()
		hoverBg:SetColorTexture(1, 1, 1, 0.08)
		hoverBg:Hide()

		local label = row:CreateFontString(nil, "OVERLAY")
		label:SetPoint("LEFT", 6, 0)
		label:SetPoint("RIGHT", -6, 0)
		label:SetJustifyH("LEFT")
		label:SetWordWrap(false)
		label:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		row.label = label

		row:SetScript("OnEnter", function() hoverBg:Show() end)
		row:SetScript("OnLeave", function() hoverBg:Hide() end)
		row:SetScript("OnClick", function(self)
			if self._value ~= nil and choiceOnSelect then
				local val = self._value
				local cb = choiceOnSelect
				CloseMediaDropdown()
				cb(val)
			end
		end)
		choiceRows[i] = row
	end

	choiceDropdown:SetScript("OnMouseWheel", function(_, delta)
		choiceOffset = choiceOffset - (delta > 0 and 2 or -2)
		RefreshChoiceDropdownRows()
	end)

	local function OpenChoiceDropdown(anchorBtn, items, currentValue, dropWidth, onSelect)
		if dropdownCloseOverlay:IsShown() and dropdownAnchor == anchorBtn then
			CloseMediaDropdown()
			return
		end
		dropdownAnchor = anchorBtn
		choiceItems = items or {}
		choiceSelectedVal = currentValue
		choiceOnSelect = onSelect
		choiceOffset = 0
		if currentValue ~= nil then
			for idx, item in ipairs(choiceItems) do
				if item.value == currentValue then
					choiceOffset = math.max(0, idx - 4)
					break
				end
			end
		end
		local listH = math.min(VISIBLE_ROWS, math.max(1, #choiceItems)) * 22 + 10
		choiceDropdown:SetSize(dropWidth or 180, listH)
		choiceDropdown:ClearAllPoints()
		choiceDropdown:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -2)
		RefreshChoiceDropdownRows()
		mediaDropdown:Hide()
		choiceDropdown:Show()
		dropdownCloseOverlay:Show()
	end

	-- Build 12 category pages
	local tabs = {
		{ id = "general", label = "General" },
		{ id = "frames", label = "Unit Frames" },
		{ id = "sizing", label = "Sizing" },
		{ id = "auras", label = "Auras & Casts" },
		{ id = "party", label = "Party" },
		{ id = "raid", label = "Raid" },
		{ id = "nameplates", label = "Nameplates" },
		{ id = "clickcast", label = "Click-Cast" },
		{ id = "colors", label = "Colors" },
		{ id = "threat", label = "Aggro & Threat" },
		{ id = "appearance", label = "Appearance" },
		{ id = "profiles", label = "Profiles" },
	}
	local pages = {}
	local tabButtons = {}
	local tabLabels = {}
	local pageRefreshers = {}
	local activeTabId = "general"

	local function SelectTab(tabId)
		CloseMediaDropdown()
		activeTabId = tabId
		for id, page in pairs(pages) do
			page:SetShown(id == tabId)
		end
		for id, btn in pairs(tabButtons) do
			local active = (id == tabId)
			btn._active = active
			btn.accent:SetShown(active)
			if active then
				btn.bg:SetColorTexture(1, 0.5, 0, 0.14)
				btn.label:SetTextColor(1, 0.84, 0.45)
			else
				btn.bg:SetColorTexture(0, 0, 0, 0)
				btn.label:SetTextColor(0.76, 0.76, 0.82)
			end
		end
	end

	for i, tab in ipairs(tabs) do
		tabLabels[tab.id] = tab.label
		local page = CreateFrame("Frame", nil, contentArea)
		page:SetAllPoints()
		page:Hide()
		pages[tab.id] = page

		local tbtn = CreateFrame("Button", nil, sidebar)
		tbtn:SetPoint("TOPLEFT", 6, -(10 + (i - 1) * 24))
		tbtn:SetPoint("TOPRIGHT", -6, -(10 + (i - 1) * 24))
		tbtn:SetHeight(22)

		local bg = tbtn:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0, 0, 0, 0)
		tbtn.bg = bg

		local accent = tbtn:CreateTexture(nil, "ARTWORK")
		accent:SetPoint("TOPLEFT", 0, -2)
		accent:SetPoint("BOTTOMLEFT", 0, 2)
		accent:SetWidth(3)
		accent:SetColorTexture(1, 0.5, 0, 1)
		accent:Hide()
		tbtn.accent = accent

		local lbl = tbtn:CreateFontString(nil, "OVERLAY")
		lbl:SetFont(FONT, SMALL_FONT_SIZE + 1, "OUTLINE")
		lbl:SetPoint("LEFT", 12, 0)
		lbl:SetText(tab.label)
		lbl:SetTextColor(0.76, 0.76, 0.82)
		tbtn.label = lbl

		tbtn:SetScript("OnEnter", function(self)
			if not self._active then
				self.bg:SetColorTexture(1, 1, 1, 0.05)
				self.label:SetTextColor(1, 1, 1)
			end
		end)
		tbtn:SetScript("OnLeave", function(self)
			if not self._active then
				self.bg:SetColorTexture(0, 0, 0, 0)
				self.label:SetTextColor(0.76, 0.76, 0.82)
			end
		end)
		tbtn:SetScript("OnClick", function()
			SelectTab(tab.id)
		end)
		tabButtons[tab.id] = tbtn
	end

	-- Page 1: General
	do
		local p = pages.general
		local card1 = CreateCard(p, "Names & Visuals", 182, 6)
		local generalVisuals = {
			{ key = "firstNameOnly", label = "First Name Only (hide Forever surnames)", tip = "Show only the first name on player unit frames." },
			{ key = "shortRaceNames", label = "Shorten Long Race & Creature Names", tip = "Shorten compound race names (e.g. Windshaper Skyborne -> Skyborne)." },
			{ key = "showPlayerClass", label = "Show Player Class on Info Bar", tip = "Display class text beside Race on player unit frames (useful with Blizzard Green health bars)." },
			{ key = "colorPlayerClass", label = "Class Color for Player Class Text", tip = "Color the class text by class; uncheck to display plain white like Race.", indent = true, dependsOn = "showPlayerClass" },
			{ key = "hideSelfInfo", label = "Hide Player Name & Level at Max Level", tip = "Keep your player power bar uncluttered at max level." },
			{ key = "enableHealthPrediction", label = "Incoming Heals & Absorb Shields", tip = "Show incoming heal predictions and absorb overlays on health bars." },
		}
		for i, def in ipairs(generalVisuals) do
			CreateToggleRow(card1, def, i)
		end

		local card2 = CreateCard(p, "Behavior & Interface", 174, 194)
		local generalBehavior = {
			{ key = "enableFader", label = "Fade Player & Pet Out of Combat", tip = "Smoothly fade Player and Pet frames when idle with no target." },
			{ key = "removeBuffs", label = "Hide Default Blizzard Buff Frame", tip = "Disable Blizzard's top-right buff and weapon enchant frames." },
		}
		for i, def in ipairs(generalBehavior) do
			local row = CreateToggleRow(card2, def, i)
			if def.key == "enableFader" then
				row:HookScript("OnClick", function()
					if pageRefreshers.general then pageRefreshers.general() end
				end)
			end
		end

		local quickLbl = card2:CreateFontString(nil, "OVERLAY")
		quickLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		quickLbl:SetPoint("TOPLEFT", 14, -85)
		quickLbl:SetTextColor(0.92, 0.92, 0.95)
		quickLbl:SetText("Quick Access:")

		local quickLiveBadge = card2:CreateFontString(nil, "OVERLAY")
		quickLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		quickLiveBadge:SetPoint("TOPRIGHT", -14, -86)
		quickLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		quickLiveBadge:SetText("LIVE")

		local quickDefs = {
			{
				key = "showMinimapIcon",
				label = "Minimap",
				w = 66,
				tip = "Display the draggable 'B' quick-toggle button around the minimap.",
				note = "Applies immediately without reloading.",
			},
			{
				key = "showCompartmentIcon",
				label = "Compartment",
				w = 90,
				tip = "Add oUF_Brun to Blizzard's Minimap Addon Compartment menu.",
				note = "Applies immediately without reloading.",
				requiresCompartment = true,
			},
			{
				key = "enableLDBFeed",
				label = "LDB Feed",
				w = 68,
				tip = "Publish a LibDataBroker-1.1 launcher for broker displays (e.g. Titan Panel, Bazooka, ChocolateBar).",
				note = "Enabling applies live; disabling takes effect after Reload UI.",
			},
		}
		local quickBtns = {}
		for idx, def in ipairs(quickDefs) do
			local b = CreateActionButton(card2, def.label, def.w, 19, function()
				if def.requiresCompartment and not (ns.IsCompartmentAvailable and ns.IsCompartmentAvailable()) then
					return
				end
				local opts = ns.GetOptionsDB()
				local newVal = not (opts[def.key] and true or false)
				OnOptionChanged(def.key, newVal)
				if pageRefreshers.general then pageRefreshers.general() end
			end)
			if idx == 1 then
				b:SetPoint("TOPLEFT", 110, -82)
			else
				b:SetPoint("LEFT", quickBtns[idx - 1], "RIGHT", 6, 0)
			end
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Quick Access: " .. def.label, 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				if def.requiresCompartment and not (ns.IsCompartmentAvailable and ns.IsCompartmentAvailable()) then
					GameTooltip:AddLine("Blizzard's Addon Compartment is unavailable on this client.", 1, 0.45, 0.35, true)
				else
					GameTooltip:AddLine("Disable all three to hide everywhere (/brun is always available).", 0.7, 0.7, 0.78, true)
					GameTooltip:AddLine(def.note, 0.35, 0.85, 0.45, true)
				end
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.quickDef = def
			quickBtns[idx] = b
		end

		local fadeSlider = CreateFlatSlider(card2, {
			label = "Idle Fade Opacity",
			yOffset = 110,
			minVal = 0,
			maxVal = 90,
			step = 5,
			minText = "0%",
			maxText = "90%",
			formatVal = function(v) return string.format("%d%%", v) end,
			tip = "Opacity of Player & Pet frames when faded out of combat with no target.",
			disabledTip = "Requires 'Fade Player & Pet Out of Combat' to be enabled.",
			onChanged = function(v)
				ns.GetOptionsDB().fadeOutAlpha = v / 100
				if ns.ApplyFaderSettings then
					ns.ApplyFaderSettings()
				end
			end,
		})

		pageRefreshers.general = function()
			local opts = ns.GetOptionsDB()
			local compartmentAvail = ns.IsCompartmentAvailable and ns.IsCompartmentAvailable()
			for _, b in ipairs(quickBtns) do
				local def = b.quickDef
				local available = (not def.requiresCompartment) or compartmentAvail
				local active = available and (opts[def.key] and true or false)
				b:SetActive(active)
				b:SetAlpha(available and 1 or 0.42)
			end
			fadeSlider:SetValueSilent(math.floor(ns.GetFadeOutAlpha() * 100 + 0.5))
			fadeSlider:SetEnabledState(opts.enableFader ~= false)
		end
	end

	-- Page 2: Unit Frames
	do
		local p = pages.frames
		local card1 = CreateCard(p, "Frames & Portraits", 160, 6)
		local frameToggles = {
			{ key = "showPortraits", label = "Portraits (Player & Target)", tip = "Display framed portrait boxes beside Player and Target frames." },
			{
				key = "use2DPortraits",
				label = "Use 2D Portraits (instead of 3D Models)",
				tip = "Render cropped square 2D portraits instead of animated 3D models.",
				indent = true,
				dependsOn = { "showPortraits", "showPartyPortraits" },
				dependsLabel = "Show Portraits",
			},
			{ key = "showTargetTarget", label = "Show ToT (Target's Target)", tip = "Display your target's current target." },
			{ key = "showBossFrames", label = "Boss Frames (Boss 1-5)", tip = "Spawn dedicated encounter boss frames on the right." },
			{ key = "showArenaFrames", label = "Arena Frames (Arena 1-5)", tip = "Spawn arena enemy frames (arena1-5) on the right." },
		}
		for i, def in ipairs(frameToggles) do
			local row = CreateToggleRow(card1, def, i)
			if def.key == "showPortraits" then
				row:ClearAllPoints()
				row:SetPoint("TOPLEFT", 8, -32)
				row:SetPoint("TOPRIGHT", -186, -32)
			elseif def.key == "showTargetTarget" then
				row:ClearAllPoints()
				row:SetPoint("TOPLEFT", 8, -80)
				row:SetPoint("TOPRIGHT", -212, -80)
			elseif def.key == "showBossFrames" or def.key == "showArenaFrames" then
				local rowTop = -(32 + (i - 1) * 24)
				row:ClearAllPoints()
				row:SetPoint("TOPLEFT", 8, rowTop)
				row:SetPoint("TOPRIGHT", -196, rowTop)
				row:HookScript("OnClick", function()
					if pageRefreshers.frames then pageRefreshers.frames() end
				end)
			end
		end

		local partyPortraitRow = CreateToggleRow(card1, {
			key = "showPartyPortraits",
			label = "Party Portraits",
			tip = "Display framed portrait boxes on the left side of Party frames.",
		}, 1)
		partyPortraitRow:ClearAllPoints()
		partyPortraitRow:SetPoint("TOPLEFT", 230, -32)
		partyPortraitRow:SetPoint("TOPRIGHT", -8, -32)

		local tototRow = CreateToggleRow(card1, {
			key = "showTargetTargetTarget",
			label = "Show ToToT",
			tip = "Display your target's target's target below ToT.",
		}, 3)
		tototRow:ClearAllPoints()
		tototRow:SetPoint("TOPLEFT", 214, -80)
		tototRow:SetPoint("TOPRIGHT", -8, -80)

		local function CreateInlineSpacingStepper(yTop, optKey, toggleKey, getFn, applyFn)
			local live = card1:CreateFontString(nil, "OVERLAY")
			live:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			live:SetPoint("TOPRIGHT", -14, -(yTop + 4))
			live:SetTextColor(0.35, 0.78, 0.45)
			live:SetText("LIVE")

			local plus = CreateActionButton(card1, "+", 22, 18, function()
				if not ns.GetOptionsDB()[toggleKey] then return end
				ns.GetOptionsDB()[optKey] = math.min(120, getFn() + 4)
				if applyFn then applyFn() end
				if pageRefreshers.frames then pageRefreshers.frames() end
			end)
			plus:SetPoint("RIGHT", live, "LEFT", -6, 0)

			local val = card1:CreateFontString(nil, "OVERLAY")
			val:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			val:SetWidth(46)
			val:SetPoint("RIGHT", plus, "LEFT", -3, 0)
			val:SetJustifyH("CENTER")
			val:SetTextColor(1, 0.84, 0.45)

			local minus = CreateActionButton(card1, "-", 22, 18, function()
				if not ns.GetOptionsDB()[toggleKey] then return end
				ns.GetOptionsDB()[optKey] = math.max(0, getFn() - 4)
				if applyFn then applyFn() end
				if pageRefreshers.frames then pageRefreshers.frames() end
			end)
			minus:SetPoint("RIGHT", val, "LEFT", -3, 0)

			local lbl = card1:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			lbl:SetPoint("RIGHT", minus, "LEFT", -6, 0)
			lbl:SetTextColor(0.74, 0.74, 0.80)
			lbl:SetText("Gap")

			return function()
				local enabled = (ns.GetOptionsDB()[toggleKey] == true)
				val:SetText(getFn() .. " px")
				local a = enabled and 1 or 0.42
				lbl:SetAlpha(a)
				live:SetAlpha(a)
				val:SetAlpha(a)
				plus:SetAlpha(a)
				minus:SetAlpha(a)
			end
		end

		local refreshBossGap = CreateInlineSpacingStepper(106, "bossSpacing", "showBossFrames", ns.GetBossSpacing, function()
			if ns.ApplyBossSpacing then ns.ApplyBossSpacing() end
		end)
		local refreshArenaGap = CreateInlineSpacingStepper(130, "arenaSpacing", "showArenaFrames", ns.GetArenaSpacing, function()
			if ns.ApplyArenaSpacing then ns.ApplyArenaSpacing() end
		end)

		pageRefreshers.frames = function()
			refreshBossGap()
			refreshArenaGap()
		end

		local card2 = CreateCard(p, "Class & Combat Bars", 204, 174)
		local classBars = {
			{ key = "enableClassPower", label = "Class Power, Combo Points & Stagger", tip = "Show Combo Points, Holy Power, Chi, Soul Shards, Arcane Charges, Essence, or Stagger." },
			{
				key = "useComboDots",
				label = "Use Combo Point Dots (instead of Bar)",
				tip = "Show classic combo point dots on Target's power bar instead of the segmented bar.",
				indent = true,
				dependsOn = "enableClassPower",
				dependsLabel = "Class Power, Combo Points & Stagger",
			},
			{ key = "enableSwingBar", label = "Player Swing Timer Bar", tip = "Display melee and ranged auto-attack swing timer bars." },
			{ key = "enableManaRegenSpark", label = "Mana Regen / 5-Second Rule Spark", tip = "Show a 5-second rule spark (gold) and 2-second mana regen tick spark (cyan) on your Player mana bar." },
			{ key = "enableEnergyTickSpark", label = "Energy Tick Spark (2s Rogue / Cat)", tip = "Show a 2-second feathered gold energy tick spark on your Player energy bar." },
			{ key = "enableTotemBar", label = "Clickable Totem Bar above Player", tip = "Style and anchor Shaman/class totems above your Player frame." },
			{ key = "oUFRuneBar", label = "Use oUF Death Knight Rune Bar", tip = "Replace Blizzard's default Death Knight Rune Frame with oUF runes." },
		}
		for i, def in ipairs(classBars) do
			CreateToggleRow(card2, def, i)
		end
	end

	-- Page 3: Sizing
	do
		local p = pages.sizing
		local card1 = CreateCard(p, "Unit Frame Dimensions (Width x Height)", 270, 6)

		local reloadNote = card1:CreateFontString(nil, "OVERLAY")
		reloadNote:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		reloadNote:SetPoint("TOPRIGHT", -12, -11)
		reloadNote:SetTextColor(0.9, 0.65, 0.3)
		reloadNote:SetText("Reload UI")

		local sizeSteppers = {}
		local function CreateSizeStepper(parent, key, normalStep, shiftStep, onAfterChange)
			local lim = ns.GetSizeLimits and ns.GetSizeLimits(key) or { min = 10, max = 400, def = 100 }
			local wrap = CreateFrame("Frame", nil, parent)
			wrap:SetSize(90, 18)
			wrap:EnableMouseWheel(true)

			local function StepBy(delta)
				local nextVal = math.max(lim.min, math.min(lim.max, ns.GetSize(key) + delta))
				ns.GetOptionsDB()[key] = nextVal
				if LIVE_OPTIONS[key] then
					if key == "partyPetWidth" or key == "partyPetHeight" then
						if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
						if ns.ApplyPartyDebuffPosition then ns.ApplyPartyDebuffPosition() end
						if pageRefreshers.party then pageRefreshers.party() end
					end
				else
					reloadNeeded = true
					UpdateReloadHint()
				end
				if onAfterChange then onAfterChange(nextVal) end
				if pageRefreshers.sizing then pageRefreshers.sizing() end
			end

			local minus = CreateActionButton(wrap, "-", 20, 18, function()
				local d = IsShiftKeyDown() and shiftStep or normalStep
				StepBy(-d)
			end)
			minus:SetPoint("LEFT", 0, 0)

			local valFs = wrap:CreateFontString(nil, "OVERLAY")
			valFs:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			valFs:SetWidth(42)
			valFs:SetPoint("CENTER", 0, 0)
			valFs:SetJustifyH("CENTER")
			valFs:SetTextColor(1, 0.84, 0.45)

			local plus = CreateActionButton(wrap, "+", 20, 18, function()
				local d = IsShiftKeyDown() and shiftStep or normalStep
				StepBy(d)
			end)
			plus:SetPoint("RIGHT", 0, 0)

			local function ShowTip(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(string.format("%d - %d px  (Default: %d px)", lim.min, lim.max, lim.def), 1, 0.82, 0)
				GameTooltip:AddLine(string.format("Click: +/-%d px  |  Shift-Click: +/-%d px  |  Scroll: +/-1 px", normalStep, shiftStep), 0.85, 0.85, 0.9, true)
				if LIVE_OPTIONS[key] then
					GameTooltip:AddLine("Applies immediately out of combat.", 0.35, 0.85, 0.45)
				else
					GameTooltip:AddLine("Requires Reload UI to apply frame layout.", 0.9, 0.65, 0.3)
				end
				GameTooltip:Show()
			end
			local function HideTip() GameTooltip:Hide() end

			wrap:SetScript("OnMouseWheel", function(_, delta)
				local step = IsShiftKeyDown() and shiftStep or 1
				StepBy(delta > 0 and step or -step)
			end)
			minus:HookScript("OnEnter", ShowTip)
			minus:HookScript("OnLeave", HideTip)
			plus:HookScript("OnEnter", ShowTip)
			plus:HookScript("OnLeave", HideTip)

			sizeSteppers[key] = valFs
			return wrap
		end

		local hdrUnit = card1:CreateFontString(nil, "OVERLAY")
		hdrUnit:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		hdrUnit:SetPoint("TOPLEFT", 14, -30)
		hdrUnit:SetTextColor(0.58, 0.58, 0.65)
		hdrUnit:SetText("Unit / Bar")

		local hdrW = card1:CreateFontString(nil, "OVERLAY")
		hdrW:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		hdrW:SetPoint("TOP", card1, "TOPLEFT", 197, -30)
		hdrW:SetTextColor(0.58, 0.58, 0.65)
		hdrW:SetText("Width (px)")

		local hdrH = card1:CreateFontString(nil, "OVERLAY")
		hdrH:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		hdrH:SetPoint("TOP", card1, "TOPLEFT", 339, -30)
		hdrH:SetTextColor(0.58, 0.58, 0.65)
		hdrH:SetText("Height (px)")

		local sizeRows = {
			{ label = "Player", wKey = "playerWidth", hKey = "playerHeight" },
			{ label = "Target", wKey = "targetWidth", hKey = "targetHeight" },
			{ label = "Party", wKey = "partyWidth", hKey = "partyHeight" },
			{ label = "Party Pet", wKey = "partyPetWidth", hKey = "partyPetHeight" },
			{ label = "Raid", wKey = "raidWidth", hKey = "raidHeight" },
			{ label = "Focus", wKey = "focusWidth", hKey = "focusHeight" },
			{ label = "ToT / ToToT", wKey = "totWidth", hKey = "totHeight" },
			{ label = "Pet", wKey = "petWidth", hKey = "petHeight" },
			{ label = "Boss", wKey = "bossWidth", hKey = "bossHeight" },
			{ label = "Arena", wKey = "arenaWidth", hKey = "arenaHeight" },
			{ label = "Swing Bar", wKey = "swingWidth", hKey = "swingHeight" },
		}
		for idx, def in ipairs(sizeRows) do
			local rowY = 43 + (idx - 1) * 20
			if idx % 2 == 1 then
				local stripe = card1:CreateTexture(nil, "BACKGROUND")
				stripe:SetPoint("TOPLEFT", 10, -rowY + 1)
				stripe:SetPoint("TOPRIGHT", -10, -rowY + 1)
				stripe:SetHeight(19)
				stripe:SetColorTexture(1, 1, 1, 0.025)
			end

			local lbl = card1:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			lbl:SetPoint("TOPLEFT", 14, -(rowY + 2))
			lbl:SetTextColor(0.92, 0.92, 0.95)
			lbl:SetText(def.label)

			local wWrap = CreateSizeStepper(card1, def.wKey, 2, 10)
			wWrap:SetPoint("TOPLEFT", card1, "TOPLEFT", 152, -rowY)

			local xSep = card1:CreateFontString(nil, "OVERLAY")
			xSep:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			xSep:SetPoint("TOP", card1, "TOPLEFT", 268, -(rowY + 3))
			xSep:SetTextColor(0.5, 0.5, 0.56)
			xSep:SetText("x")

			local hWrap = CreateSizeStepper(card1, def.hKey, 1, 5)
			hWrap:SetPoint("TOPLEFT", card1, "TOPLEFT", 294, -rowY)
		end

		local card2 = CreateCard(p, "Aura Icon Sizes (px)", 82, 282)
		local auraGrid = {
			{ label = "Player", key = "playerAuraSize", col = 0, row = 0 },
			{ label = "Target", key = "targetAuraSize", col = 1, row = 0 },
			{ label = "Focus", key = "focusAuraSize", col = 0, row = 1 },
			{ label = "Party / Boss", key = "partyAuraSize", col = 1, row = 1 },
		}
		local function OnAuraBaseSizeChanged()
			if ns.ApplyTestDebuffs then
				ns.ApplyTestDebuffs()
			end
		end
		for _, def in ipairs(auraGrid) do
			local yPos = 33 + def.row * 23
			local xLbl = (def.col == 0) and 14 or 214
			local xRight = (def.col == 0) and -214 or -14

			local lbl = card2:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			lbl:SetPoint("TOPLEFT", xLbl, -(yPos + 2))
			lbl:SetTextColor(0.92, 0.92, 0.95)
			lbl:SetText(def.label)

			local aWrap = CreateSizeStepper(card2, def.key, 1, 5, OnAuraBaseSizeChanged)
			aWrap:SetPoint("TOPRIGHT", card2, "TOPRIGHT", xRight, -yPos)
		end

		pageRefreshers.sizing = function()
			for key, fs in pairs(sizeSteppers) do
				fs:SetText(tostring(ns.GetSize(key)))
			end
		end
	end

	-- Page 4: Auras & Casts
	do
		local p = pages.auras
		local card1 = CreateCard(p, "Unit Auras & Castbars", 180, 4)

		local castHdrLive = card1:CreateFontString(nil, "OVERLAY")
		castHdrLive:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		castHdrLive:SetPoint("TOPRIGHT", -12, -8)
		castHdrLive:SetTextColor(0.35, 0.78, 0.45)
		castHdrLive:SetText("LIVE")

		local iconToggleBtn = CreateFrame("Button", nil, card1)
		iconToggleBtn:SetSize(92, 18)
		iconToggleBtn:SetPoint("RIGHT", castHdrLive, "LEFT", -8, 0)
		local iconBox = CreateCheckVisual(iconToggleBtn)
		iconBox:SetPoint("RIGHT", 0, 0)
		local iconLbl = iconToggleBtn:CreateFontString(nil, "OVERLAY")
		iconLbl:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		iconLbl:SetPoint("RIGHT", iconBox, "LEFT", -5, 0)
		iconLbl:SetTextColor(0.85, 0.85, 0.90)
		iconLbl:SetText("Spell Icons")
		local showIconsChecked = (ns.GetOptionsDB().showCastbarIcon ~= false)
		local function RefreshCastIconsBox()
			iconBox:SetCheckedVisual(showIconsChecked, true)
		end
		checkboxes["showCastbarIcon"] = {
			SetChecked = function(_, val)
				showIconsChecked = (val ~= false)
				RefreshCastIconsBox()
			end,
		}
		iconToggleBtn:SetScript("OnClick", function()
			showIconsChecked = not showIconsChecked
			RefreshCastIconsBox()
			OnOptionChanged("showCastbarIcon", showIconsChecked)
		end)
		iconToggleBtn:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Castbar Spell Icons", 1, 0.82, 0)
			GameTooltip:AddLine("Show a framed spell icon next to Player, Target, Focus, Party, Pet, and Boss castbars.", 0.85, 0.85, 0.9, true)
			GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
			GameTooltip:Show()
		end)
		iconToggleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
		RefreshCastIconsBox()

		local latToggleBtn = CreateFrame("Button", nil, card1)
		latToggleBtn:SetSize(74, 18)
		latToggleBtn:SetPoint("RIGHT", iconToggleBtn, "LEFT", -10, 0)
		local latBox = CreateCheckVisual(latToggleBtn)
		latBox:SetPoint("RIGHT", 0, 0)
		local latLbl = latToggleBtn:CreateFontString(nil, "OVERLAY")
		latLbl:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		latLbl:SetPoint("RIGHT", latBox, "LEFT", -5, 0)
		latLbl:SetTextColor(0.85, 0.85, 0.90)
		latLbl:SetText("Latency")
		local showLatChecked = (ns.GetOptionsDB().showCastbarLatency ~= false)
		local function RefreshCastLatBox()
			latBox:SetCheckedVisual(showLatChecked, true)
		end
		checkboxes["showCastbarLatency"] = {
			SetChecked = function(_, val)
				showLatChecked = (val ~= false)
				RefreshCastLatBox()
			end,
		}
		latToggleBtn:SetScript("OnClick", function()
			showLatChecked = not showLatChecked
			RefreshCastLatBox()
			OnOptionChanged("showCastbarLatency", showLatChecked)
		end)
		latToggleBtn:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Player Castbar Latency (SafeZone)", 1, 0.82, 0)
			GameTooltip:AddLine("Show the red latency safe zone and ms readout on the Player castbar.", 0.85, 0.85, 0.9, true)
			GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
			GameTooltip:Show()
		end)
		latToggleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
		RefreshCastLatBox()

		local colBuffsX, colDebuffsX, colCastX = 205, 285, 365
		local colHeaders = {
			{ text = "Unit", x = 14, align = "LEFT" },
			{ text = "Buffs", x = colBuffsX, align = "CENTER" },
			{ text = "Debuffs", x = colDebuffsX, align = "CENTER" },
			{ text = "Castbar", x = colCastX, align = "CENTER" },
		}
		for _, ch in ipairs(colHeaders) do
			local fs = card1:CreateFontString(nil, "OVERLAY")
			fs:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			fs:SetTextColor(0.65, 0.65, 0.72)
			if ch.align == "LEFT" then
				fs:SetPoint("TOPLEFT", ch.x, -29)
			else
				fs:SetPoint("TOP", card1, "TOPLEFT", ch.x, -29)
			end
			fs:SetText(ch.text)
		end

		local matrixRows = {
			{ unit = "Player", buffs = "playerShowBuffs", debuffs = "playerShowDebuffs", cast = "playerCastBar" },
			{ unit = "Target", buffs = "targetShowBuffs", debuffs = "targetShowDebuffs", cast = "targetCastBar" },
			{ unit = "Focus", buffs = "focusShowBuffs", debuffs = "focusShowDebuffs", cast = "focusCastBar" },
			{ unit = "Party", buffs = "partyShowBuffs", debuffs = "partyShowDebuffs", cast = "partyCastBar" },
			{ unit = "Pet", buffs = "petShowAura", debuffs = "petShowDebuffs", cast = "petCastBar", buffsTip = "Show Pet Buffs" },
			{ unit = "Boss", buffs = "bossShowBuffs", debuffs = "bossShowDebuffs", cast = "bossCastBar" },
		}
		for idx, r in ipairs(matrixRows) do
			local rowY = 44 + (idx - 1) * 22
			if idx % 2 == 1 then
				local stripe = card1:CreateTexture(nil, "BACKGROUND")
				stripe:SetPoint("TOPLEFT", 10, -rowY + 2)
				stripe:SetPoint("TOPRIGHT", -10, -rowY + 2)
				stripe:SetHeight(21)
				stripe:SetColorTexture(1, 1, 1, 0.025)
			end

			local unitLabel = card1:CreateFontString(nil, "OVERLAY")
			unitLabel:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
			unitLabel:SetPoint("TOPLEFT", 14, -(rowY + 4))
			unitLabel:SetTextColor(0.92, 0.92, 0.95)
			unitLabel:SetText(r.unit)

			CreateMatrixCell(card1, r.buffs, r.buffsTip or ("Show " .. r.unit .. " Buffs"), colBuffsX, rowY)
			CreateMatrixCell(card1, r.debuffs, "Show " .. r.unit .. " Debuffs", colDebuffsX, rowY)
			CreateMatrixCell(card1, r.cast, "Show " .. r.unit .. " Castbar", colCastX, rowY)
		end

		local card2 = CreateCard(p, "Aura Filtering, Glows & Casts", 184, 188)
		local r1 = CreateToggleRow(card2, {
			key = "desaturateOtherDebuffs",
			label = "Prioritize Player Debuffs & Desaturate Others",
			tip = "Sort your debuffs first on Target/Boss and grey out others' debuffs.",
		}, 1)
		r1:ClearAllPoints()
		r1:SetPoint("TOPLEFT", 8, -29)
		r1:SetPoint("TOPRIGHT", -8, -29)

		local dispelRow = CreateToggleRow(card2, {
			key = "highlightDispellableDebuffs",
			label = "Highlight Dispellable Debuffs (Player Class)",
			tip = "Border-highlight and prioritize debuffs your class can dispel.",
		}, 2)
		dispelRow:ClearAllPoints()
		dispelRow:SetPoint("TOPLEFT", 8, -50)
		dispelRow:SetPoint("TOPRIGHT", -8, -50)
		dispelRow:HookScript("OnClick", function()
			if pageRefreshers.auras then pageRefreshers.auras() end
		end)

		local dispelGlowLbl = card2:CreateFontString(nil, "OVERLAY")
		dispelGlowLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		dispelGlowLbl:SetPoint("TOPLEFT", 30, -75)
		dispelGlowLbl:SetText("Dispellable Debuff Glow")

		local dispelLiveBadge = card2:CreateFontString(nil, "OVERLAY")
		dispelLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		dispelLiveBadge:SetPoint("TOPRIGHT", -14, -76)
		dispelLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		dispelLiveBadge:SetText("LIVE")

		local dispelBtns = {}
		local dispelDefs = {
			{ id = "none", label = "Off", w = 36 },
			{ id = "pixel", label = "Pixel", w = 44 },
			{ id = "button", label = "Button", w = 50 },
			{ id = "autocast", label = "Autocast", w = 62 },
		}
		for i = #dispelDefs, 1, -1 do
			local def = dispelDefs[i]
			local b = CreateActionButton(card2, def.label, def.w, 19, function()
				if ns.GetOptionsDB().highlightDispellableDebuffs == false then return end
				ns.GetOptionsDB().dispelGlowStyle = def.id
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
			end)
			if i == #dispelDefs then
				b:SetPoint("RIGHT", dispelLiveBadge, "LEFT", -8, 0)
			else
				b:SetPoint("RIGHT", dispelBtns[i + 1], "LEFT", -4, 0)
			end
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Dispellable Debuff Glow: " .. def.label, 1, 0.82, 0)
				GameTooltip:AddLine("Adds an animated glow around dispellable debuffs colored by Magic/Curse/Poison/Disease.", 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.glowId = def.id
			dispelBtns[i] = b
		end

		local r4 = CreateToggleRow(card2, {
			key = "highlightExpiringAuras",
			label = "Highlight Expiring Timers (<=10s / <=5s)",
			tip = "Turn aura countdown timers yellow at <=10s and red at <=5s.",
		}, 4)
		r4:ClearAllPoints()
		r4:SetPoint("TOPLEFT", 8, -94)
		r4:SetPoint("TOPRIGHT", -8, -94)

		local r5 = CreateToggleRow(card2, {
			key = "interruptCastGlow",
			label = "Glow Interruptible Castbars (Enemy Target / Focus / Boss)",
			tip = "Outline interruptible enemy castbars with a configurable LibCustomGlow-1.0 effect (never shown on Pet, Party, or Player castbars).",
		}, 5)
		r5:ClearAllPoints()
		r5:SetPoint("TOPLEFT", 8, -115)
		r5:SetPoint("TOPRIGHT", -8, -115)
		r5:HookScript("OnClick", function()
			if pageRefreshers.auras then pageRefreshers.auras() end
		end)

		local castColorSwatch = CreateFrame("Button", nil, card2, BackdropTemplateMixin and "BackdropTemplate" or nil)
		castColorSwatch:SetSize(16, 16)
		castColorSwatch:SetPoint("TOPLEFT", 28, -139)
		StyleFlatBox(castColorSwatch, 0.05, 0.05, 0.07, 1, 0.34, 0.34, 0.40, 1)
		castColorSwatch:RegisterForClicks("LeftButtonUp", "RightButtonUp")

		local castColorTex = castColorSwatch:CreateTexture(nil, "ARTWORK")
		castColorTex:SetPoint("TOPLEFT", 2, -2)
		castColorTex:SetPoint("BOTTOMRIGHT", -2, 2)
		castColorTex:SetTexture(TEXTURE)

		castColorSwatch:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine("Interruptible Cast Glow Color", 1, 0.82, 0)
			GameTooltip:AddLine("Left-Click: Pick glow color (applies live).", 0.85, 0.85, 0.9)
			GameTooltip:AddLine("Right-Click: Reset to default cyan (#40D9FF).", 0.7, 0.7, 0.78)
			GameTooltip:Show()
		end)
		castColorSwatch:SetScript("OnLeave", function() GameTooltip:Hide() end)
		castColorSwatch:SetScript("OnClick", function(_, button)
			if not ns.IsInterruptCastGlowEnabled() then return end
			local opts = ns.GetOptionsDB()
			if button == "RightButton" then
				opts.interruptCastGlowColor = "40d9ff"
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
				return
			end
			local prevHex = opts.interruptCastGlowColor
			local sr, sg, sb = ns.GetInterruptCastGlowColorRGB()
			OpenColorPicker(sr, sg, sb, function(nr, ng, nb)
				opts.interruptCastGlowColor = string.format(
					"%02x%02x%02x",
					math.floor(nr * 255 + 0.5),
					math.floor(ng * 255 + 0.5),
					math.floor(nb * 255 + 0.5)
				)
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
			end, function()
				opts.interruptCastGlowColor = prevHex
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
			end)
		end)

		local castStyleBtns = {}
		local castStyleDefs = {
			{ id = "pixel", label = "Pixel", w = 42 },
			{ id = "autocast", label = "Auto", w = 42 },
			{ id = "button", label = "Button", w = 48 },
			{ id = "proc", label = "Proc", w = 40 },
		}
		for i, def in ipairs(castStyleDefs) do
			local b = CreateActionButton(card2, def.label, def.w, 19, function()
				if not ns.IsInterruptCastGlowEnabled() then return end
				ns.GetOptionsDB().interruptCastGlowStyle = def.id
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
			end)
			if i == 1 then
				b:SetPoint("LEFT", castColorSwatch, "RIGHT", 6, 0)
			else
				b:SetPoint("LEFT", castStyleBtns[i - 1], "RIGHT", 3, 0)
			end
			b.castStyleId = def.id
			castStyleBtns[i] = b
		end

		local castThickBtns = {}
		for i = 1, 3 do
			local b = CreateActionButton(card2, i .. "px", 28, 19, function()
				if not ns.IsInterruptCastGlowEnabled() then return end
				ns.GetOptionsDB().interruptCastGlowThickness = i
				ns.ApplySavedOptions()
				if pageRefreshers.auras then pageRefreshers.auras() end
			end)
			if i == 1 then
				b:SetPoint("LEFT", castStyleBtns[#castStyleBtns], "RIGHT", 6, 0)
			else
				b:SetPoint("LEFT", castThickBtns[i - 1], "RIGHT", 2, 0)
			end
			b.castThickVal = i
			castThickBtns[i] = b
		end

		local castLiveBadge = card2:CreateFontString(nil, "OVERLAY")
		castLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		castLiveBadge:SetPoint("TOPRIGHT", -14, -141)
		castLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		castLiveBadge:SetText("LIVE")

		local auraDiv = card2:CreateTexture(nil, "BORDER")
		auraDiv:SetPoint("TOPLEFT", 12, -159)
		auraDiv:SetPoint("TOPRIGHT", -12, -159)
		auraDiv:SetHeight(1)
		auraDiv:SetColorTexture(1, 1, 1, 0.06)

		local auraSizeLbl = card2:CreateFontString(nil, "OVERLAY")
		auraSizeLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		auraSizeLbl:SetPoint("TOPLEFT", 14, -165)
		auraSizeLbl:SetTextColor(0.92, 0.92, 0.95)
		auraSizeLbl:SetText("Aura Icon Size Adjust (Reload)")

		local auraSizePlus = CreateActionButton(card2, "+", 26, 18, function()
			ns.GetOptionsDB().auraSizeOffset = math.min(8, ns.GetAuraSizeOffset() + 1)
			reloadNeeded = true
			UpdateReloadHint()
			if ns.ApplyTestDebuffs then ns.ApplyTestDebuffs() end
			if pageRefreshers.auras then pageRefreshers.auras() end
		end)
		auraSizePlus:SetPoint("TOPRIGHT", -14, -163)

		local auraSizeVal = card2:CreateFontString(nil, "OVERLAY")
		auraSizeVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		auraSizeVal:SetWidth(86)
		auraSizeVal:SetPoint("RIGHT", auraSizePlus, "LEFT", -6, 0)
		auraSizeVal:SetJustifyH("CENTER")
		auraSizeVal:SetTextColor(1, 0.84, 0.45)

		local auraSizeMinus = CreateActionButton(card2, "-", 26, 18, function()
			ns.GetOptionsDB().auraSizeOffset = math.max(-6, ns.GetAuraSizeOffset() - 1)
			reloadNeeded = true
			UpdateReloadHint()
			if ns.ApplyTestDebuffs then ns.ApplyTestDebuffs() end
			if pageRefreshers.auras then pageRefreshers.auras() end
		end)
		auraSizeMinus:SetPoint("RIGHT", auraSizeVal, "LEFT", -6, 0)

		pageRefreshers.auras = function()
			local off = ns.GetAuraSizeOffset()
			if off == 0 then
				auraSizeVal:SetText("Default (0)")
			elseif off > 0 then
				auraSizeVal:SetText("+" .. off .. " px")
			else
				auraSizeVal:SetText(off .. " px")
			end
			local dispelOn = (ns.GetOptionsDB().highlightDispellableDebuffs ~= false)
			local gStyle = ns.GetDispelGlowStyle()
			dispelGlowLbl:SetTextColor(dispelOn and 0.92 or 0.45, dispelOn and 0.92 or 0.45, dispelOn and 0.95 or 0.50)
			dispelLiveBadge:SetAlpha(dispelOn and 1 or 0.4)
			for _, b in ipairs(dispelBtns) do
				b:SetActive(dispelOn and b.glowId == gStyle)
				b:SetAlpha(dispelOn and 1 or 0.45)
			end

			local castOn = ns.IsInterruptCastGlowEnabled()
			local cStyle = ns.GetInterruptCastGlowStyle()
			local cThick = ns.GetInterruptCastGlowThickness()
			local cr, cg, cbCol = ns.GetInterruptCastGlowColorRGB()
			castColorTex:SetVertexColor(cr, cg, cbCol, 1)
			castColorSwatch:SetAlpha(castOn and 1 or 0.45)
			castLiveBadge:SetAlpha(castOn and 1 or 0.4)
			for _, b in ipairs(castStyleBtns) do
				b:SetActive(castOn and b.castStyleId == cStyle)
				b:SetAlpha(castOn and 1 or 0.45)
			end
			local thActive = castOn and (cStyle == "pixel")
			for _, b in ipairs(castThickBtns) do
				b:SetActive(thActive and b.castThickVal == cThick)
				b:SetAlpha(thActive and 1 or 0.45)
			end
		end
	end

	-- Page 5: Party
	do
		local p = pages.party
		local card1 = CreateCard(p, "Party Layout & Debuffs", 154, 4)

		local hlToggleBtn = CreateFrame("Button", nil, card1)
		hlToggleBtn:SetSize(166, 18)
		hlToggleBtn:SetPoint("TOPRIGHT", -12, -5)
		local hlBox = CreateCheckVisual(hlToggleBtn)
		hlBox:SetPoint("RIGHT", 0, 0)
		local hlLbl = hlToggleBtn:CreateFontString(nil, "OVERLAY")
		hlLbl:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		hlLbl:SetPoint("RIGHT", hlBox, "LEFT", -6, 0)
		hlLbl:SetTextColor(0.85, 0.85, 0.90)
		hlLbl:SetText("Target/Focus Border (LIVE)")
		local showHlChecked = (ns.GetOptionsDB().showTargetHighlight ~= false)
		local function RefreshHlBox()
			hlBox:SetCheckedVisual(showHlChecked, true)
		end
		checkboxes["showTargetHighlight"] = {
			SetChecked = function(_, val)
				showHlChecked = (val ~= false)
				RefreshHlBox()
			end,
		}
		hlToggleBtn:SetScript("OnClick", function()
			showHlChecked = not showHlChecked
			RefreshHlBox()
			OnOptionChanged("showTargetHighlight", showHlChecked)
		end)
		hlToggleBtn:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Highlight Target & Focus", 1, 0.82, 0)
			GameTooltip:AddLine("Show a crisp white inner border on your current Target and gold border on your Focus across Party, Party Pets, and Raid frames.", 0.85, 0.85, 0.9, true)
			GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
			GameTooltip:Show()
		end)
		hlToggleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
		RefreshHlBox()

		local pHideRow = CreateToggleRow(card1, {
			key = "hidePartyInRaid",
			label = "Hide Party Frames when in a Raid",
			tip = "Hide the 4-member party stack automatically while in a raid group.",
		}, 1)
		pHideRow:ClearAllPoints()
		pHideRow:SetPoint("TOPLEFT", 8, -29)
		pHideRow:SetPoint("TOPRIGHT", -8, -29)

		local pTargetRow = CreateToggleRow(card1, {
			key = "showPartyTargets",
			label = "Show Party Targets (party1target-4target)",
			tip = "Display each party member's current target beside their frame.",
		}, 2)
		pTargetRow:ClearAllPoints()
		pTargetRow:SetPoint("TOPLEFT", 8, -50)
		pTargetRow:SetPoint("TOPRIGHT", -8, -50)

		local posLbl = card1:CreateFontString(nil, "OVERLAY")
		posLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		posLbl:SetPoint("TOPLEFT", 14, -75)
		posLbl:SetTextColor(0.92, 0.92, 0.95)
		posLbl:SetText("Party Debuffs Position")

		local posLive = card1:CreateFontString(nil, "OVERLAY")
		posLive:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		posLive:SetPoint("TOPRIGHT", -14, -76)
		posLive:SetTextColor(0.35, 0.78, 0.45)
		posLive:SetText("LIVE")

		local function MakePosBtn(id, label, tip)
			local b = CreateActionButton(card1, label, 64, 19, function()
				ns.GetOptionsDB().partyDebuffPosition = id
				if ns.ApplyPartyDebuffPosition then ns.ApplyPartyDebuffPosition() end
				if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
				if pageRefreshers.party then pageRefreshers.party() end
			end)
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Party Debuffs: " .. label, 1, 0.82, 0)
				GameTooltip:AddLine(tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately out of combat.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			return b
		end

		local posBelowBtn = MakePosBtn("below", "Below", "Anchor party debuffs underneath each party frame.")
		posBelowBtn:SetPoint("RIGHT", posLive, "LEFT", -10, 0)

		local posRightBtn = MakePosBtn("right", "Right", "Anchor party debuffs vertically centered on the right of each party frame for tighter vertical spacing.")
		posRightBtn:SetPoint("RIGHT", posBelowBtn, "LEFT", -6, 0)

		local spacingSlider = CreateFlatSlider(card1, {
			label = "Party Spacing",
			yOffset = 96,
			xLeft = 14,
			xRight = -214,
			minVal = 0,
			maxVal = 120,
			step = 1,
			minText = "0 px",
			maxText = "120 px",
			formatVal = function(v) return v .. " px" end,
			tip = "Vertical gap in pixels between party frames (0-120 px). Applies live out of combat (works with Test Frames).",
			onChanged = function(v)
				ns.GetOptionsDB().partySpacing = v
				if ns.ApplyPartySpacing then
					ns.ApplyPartySpacing()
				end
			end,
		})

		local rangeSlider = CreateFlatSlider(card1, {
			label = "Out-of-Range Opacity",
			yOffset = 96,
			divider = false,
			xLeft = 214,
			xRight = -14,
			minVal = 20,
			maxVal = 90,
			step = 5,
			minText = "20%",
			maxText = "90%",
			formatVal = function(v) return string.format("%d%%", v) end,
			tip = "Opacity of Party and Raid frames when a unit is out of range.",
			onChanged = function(v)
				ns.GetOptionsDB().rangeAlpha = v / 100
				if ns.ApplyRangeAlpha then
					ns.ApplyRangeAlpha()
				end
			end,
		})

		local card2 = CreateCard(p, "Party Pets", 156, 162)

		local petRow = CreateToggleRow(card2, {
			key = "showPartyPets",
			label = "Show Party Pets",
			tip = "Display pet health bars for party members who have an active pet.",
		}, 1)
		petRow:ClearAllPoints()
		petRow:SetPoint("TOPLEFT", 8, -29)
		petRow:SetPoint("TOPRIGHT", -200, -29)
		petRow:HookScript("OnClick", function()
			if pageRefreshers.party then pageRefreshers.party() end
		end)

		local petPosLive = card2:CreateFontString(nil, "OVERLAY")
		petPosLive:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		petPosLive:SetPoint("TOPRIGHT", -14, -34)
		petPosLive:SetTextColor(0.35, 0.78, 0.45)
		petPosLive:SetText("LIVE")

		local function MakePetPosBtn(id, label, w, tip)
			local b = CreateActionButton(card2, label, w, 19, function()
				ns.GetOptionsDB().partyPetPosition = id
				if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
				if ns.ApplyPartyDebuffPosition then ns.ApplyPartyDebuffPosition() end
				if pageRefreshers.party then pageRefreshers.party() end
			end)
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Party Pets: " .. label, 1, 0.82, 0)
				GameTooltip:AddLine(tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately out of combat.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			return b
		end

		local petLeftBtn = MakePetPosBtn("left", "Left", 44, "Anchor party pet frames centered on the left side of each party frame.")
		petLeftBtn:SetPoint("RIGHT", petPosLive, "LEFT", -8, 0)

		local petRightBtn = MakePetPosBtn("right", "Right", 48, "Anchor party pet frames on the right side of each party frame.")
		petRightBtn:SetPoint("RIGHT", petLeftBtn, "LEFT", -4, 0)

		local petBelowBtn = MakePetPosBtn("below", "Below", 50, "Anchor party pet frames underneath each party frame.")
		petBelowBtn:SetPoint("RIGHT", petRightBtn, "LEFT", -4, 0)

		local function MakeLivePetSizeStepper(xLeft, labelText, key, normalStep, shiftStep)
			local lim = ns.GetSizeLimits and ns.GetSizeLimits(key) or { min = 10, max = 240, def = 60 }
			local lbl = card2:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			lbl:SetPoint("TOPLEFT", xLeft, -57)
			lbl:SetTextColor(0.92, 0.92, 0.95)
			lbl:SetText(labelText)

			local function Step(delta)
				if ns.GetOptionsDB().showPartyPets == false then return end
				ns.GetOptionsDB()[key] = math.max(lim.min, math.min(lim.max, ns.GetSize(key) + delta))
				if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
				if ns.ApplyPartyDebuffPosition then ns.ApplyPartyDebuffPosition() end
				if pageRefreshers.party then pageRefreshers.party() end
				if pageRefreshers.sizing then pageRefreshers.sizing() end
			end

			local minus = CreateActionButton(card2, "-", 20, 18, function()
				Step(-(IsShiftKeyDown() and shiftStep or normalStep))
			end)
			minus:SetPoint("TOPLEFT", xLeft + 52, -55)

			local valFs = card2:CreateFontString(nil, "OVERLAY")
			valFs:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			valFs:SetWidth(40)
			valFs:SetPoint("LEFT", minus, "RIGHT", 4, 0)
			valFs:SetJustifyH("CENTER")
			valFs:SetTextColor(1, 0.84, 0.45)

			local plus = CreateActionButton(card2, "+", 20, 18, function()
				Step(IsShiftKeyDown() and shiftStep or normalStep)
			end)
			plus:SetPoint("LEFT", valFs, "RIGHT", 4, 0)

			local function ShowTip(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(string.format("Party Pet %s (%d - %d px, Default: %d px)", labelText, lim.min, lim.max, lim.def), 1, 0.82, 0)
				GameTooltip:AddLine(string.format("Click: +/-%d px  |  Shift-Click: +/-%d px", normalStep, shiftStep), 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately out of combat.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end
			local function HideTip() GameTooltip:Hide() end
			minus:HookScript("OnEnter", ShowTip)
			minus:HookScript("OnLeave", HideTip)
			plus:HookScript("OnEnter", ShowTip)
			plus:HookScript("OnLeave", HideTip)

			return { lbl = lbl, minus = minus, plus = plus, valFs = valFs }
		end

		local petWCtrl = MakeLivePetSizeStepper(14, "Width", "partyPetWidth", 2, 10)
		local petHCtrl = MakeLivePetSizeStepper(214, "Height", "partyPetHeight", 1, 5)

		local petDispLbl = card2:CreateFontString(nil, "OVERLAY")
		petDispLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		petDispLbl:SetPoint("TOPLEFT", 14, -81)
		petDispLbl:SetTextColor(0.92, 0.92, 0.95)
		petDispLbl:SetText("Display")

		local petDispLive = card2:CreateFontString(nil, "OVERLAY")
		petDispLive:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		petDispLive:SetPoint("TOPRIGHT", -14, -82)
		petDispLive:SetTextColor(0.35, 0.78, 0.45)
		petDispLive:SetText("LIVE")

		local petDispDefs = {
			{ key = "partyPetShowName", label = "Name", w = 58, tip = "Show pet names on party pet frames." },
			{ key = "partyPetShowHealth", label = "Health", w = 64, tip = "Show health percentage / status on party pet frames." },
			{ key = "partyPetShowThreat", label = "Threat", w = 64, tip = "Show aggro/threat indicators on party pet frames (requires Threat Highlight enabled in Aggro & Threat)." },
		}
		local petDispBtns = {}
		for i, def in ipairs(petDispDefs) do
			local b = CreateActionButton(card2, def.label, def.w, 19, function()
				local opts = ns.GetOptionsDB()
				if opts.showPartyPets == false then return end
				opts[def.key] = not (opts[def.key] == true)
				ns.ApplySavedOptions()
				if pageRefreshers.party then pageRefreshers.party() end
			end)
			if i == 1 then
				b:SetPoint("TOPLEFT", 66, -78)
			else
				b:SetPoint("LEFT", petDispBtns[i - 1], "RIGHT", 6, 0)
			end
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Party Pet " .. def.label, 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.optKey = def.key
			petDispBtns[i] = b
		end

		local petSpacingSlider = CreateFlatSlider(card2, {
			label = "Pet X Gap",
			yOffset = 100,
			xLeft = 14,
			xRight = -214,
			minVal = -40,
			maxVal = 60,
			step = 1,
			minText = "-40 px",
			maxText = "60 px",
			formatVal = function(v) return v .. " px" end,
			tip = "Primary distance between each party frame and its party pet (-40 to 60 px). Adjusts horizontal gap on Right/Left or vertical gap on Below.",
			disabledTip = "Requires 'Show Party Pets' to be enabled.",
			onChanged = function(v)
				ns.GetOptionsDB().partyPetSpacing = v
				if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
				if ns.ApplyPartyDebuffPosition then ns.ApplyPartyDebuffPosition() end
			end,
		})

		local petOffsetSlider = CreateFlatSlider(card2, {
			label = "Pet Y Offset",
			yOffset = 100,
			divider = false,
			xLeft = 214,
			xRight = -14,
			minVal = -40,
			maxVal = 40,
			step = 1,
			minText = "-40 px",
			maxText = "40 px",
			formatVal = function(v) return v .. " px" end,
			tip = "Cross-axis alignment offset for party pets (-40 to 40 px). Adjusts vertical position on Right/Left or horizontal offset on Below.",
			disabledTip = "Requires 'Show Party Pets' to be enabled.",
			onChanged = function(v)
				ns.GetOptionsDB().partyPetOffset = v
				if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
			end,
		})

		local card3 = CreateCard(p, "Healing & Click-Casting", 50, 322)
		local clickCastStatusText = card3:CreateFontString(nil, "OVERLAY")
		clickCastStatusText:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		clickCastStatusText:SetPoint("TOPLEFT", 14, -29)
		clickCastStatusText:SetPoint("RIGHT", -174, 0)
		clickCastStatusText:SetJustifyH("LEFT")

		local openClickCastBtn = CreateActionButton(card3, "Configure Click-Cast...", 152, 20, function()
			SelectTab("clickcast")
		end)
		openClickCastBtn:SetPoint("TOPRIGHT", -12, -25)

		pageRefreshers.party = function()
			local opts = ns.GetOptionsDB()
			local petEnabled = opts.showPartyPets ~= false
			local petPos = ns.GetPartyPetPosition()
			petBelowBtn:SetActive(petPos == "below")
			petRightBtn:SetActive(petPos == "right")
			petLeftBtn:SetActive(petPos == "left")
			petBelowBtn:SetEnabled(petEnabled)
			petRightBtn:SetEnabled(petEnabled)
			petLeftBtn:SetEnabled(petEnabled)
			petBelowBtn:SetAlpha(petEnabled and 1 or 0.45)
			petRightBtn:SetAlpha(petEnabled and 1 or 0.45)
			petLeftBtn:SetAlpha(petEnabled and 1 or 0.45)
			petPosLive:SetAlpha(petEnabled and 1 or 0.4)

			petWCtrl.valFs:SetText(ns.GetSize("partyPetWidth") .. " px")
			petHCtrl.valFs:SetText(ns.GetSize("partyPetHeight") .. " px")
			for _, ctrl in ipairs({ petWCtrl, petHCtrl }) do
				ctrl.lbl:SetAlpha(petEnabled and 1 or 0.45)
				ctrl.valFs:SetAlpha(petEnabled and 1 or 0.45)
				ctrl.minus:SetAlpha(petEnabled and 1 or 0.45)
				ctrl.plus:SetAlpha(petEnabled and 1 or 0.45)
			end

			petDispLbl:SetAlpha(petEnabled and 1 or 0.45)
			petDispLive:SetAlpha(petEnabled and 1 or 0.4)
			for _, b in ipairs(petDispBtns) do
				b:SetActive(petEnabled and (opts[b.optKey] == true))
				b:SetAlpha(petEnabled and 1 or 0.45)
			end

			local pos = ns.GetPartyDebuffPosition()
			posRightBtn:SetActive(pos == "right")
			posBelowBtn:SetActive(pos == "below")
			spacingSlider:SetValueSilent(ns.GetPartySpacing())
			if petPos == "below" then
				petSpacingSlider:SetLabel("Pet Y Gap")
				petOffsetSlider:SetLabel("Pet X Offset")
			else
				petSpacingSlider:SetLabel("Pet X Gap")
				petOffsetSlider:SetLabel("Pet Y Offset")
			end
			petSpacingSlider:SetValueSilent(ns.GetPartyPetSpacing())
			petSpacingSlider:SetEnabledState(petEnabled)
			petOffsetSlider:SetValueSilent(ns.GetPartyPetOffset())
			petOffsetSlider:SetEnabledState(petEnabled)
			rangeSlider:SetValueSilent(math.floor(ns.GetRangeAlpha() * 100 + 0.5))

			local ccEnabled = opts.enableClickCast == true
			local summary = ns.GetClickCastSummary and ns.GetClickCastSummary() or nil
			if ccEnabled then
				local cnt = summary and summary.enabledCount or 0
				local menuStr = summary and summary.menuCombo or "Right (Default)"
				clickCastStatusText:SetTextColor(0.35, 0.85, 0.45)
				clickCastStatusText:SetText(string.format("Enabled (%d active)  |  Menu: %s", cnt, menuStr))
			else
				clickCastStatusText:SetTextColor(0.68, 0.68, 0.74)
				clickCastStatusText:SetText("Click-Casting: Disabled (Blizzard defaults)")
			end
		end
	end

	-- Page 6: Raid
	do
		local p = pages.raid
		local card1 = CreateCard(p, "Raid Frames & Indicators", 158, 6)

		local raidRow = CreateToggleRow(card1, {
			key = "showRaidFrames",
			label = "Enable Raid Frames Grid",
			tip = "Replace Blizzard raid frames with the compact oUF_Brun raid grid.",
		}, 1)
		raidRow:ClearAllPoints()
		raidRow:SetPoint("TOPLEFT", 8, -32)
		raidRow:SetPoint("TOPRIGHT", -170, -32)

		local raidInPartyRow = CreateToggleRow(card1, {
			key = "raidInParty",
			label = "Use Raid in Party",
			tip = "Show Group 1 of the Raid grid for 5-player parties instead of dedicated Party frames.",
			dependsOn = "showRaidFrames",
			dependsLabel = "Enable Raid Frames Grid",
		}, 1)
		raidInPartyRow:ClearAllPoints()
		raidInPartyRow:SetPoint("TOPLEFT", 248, -32)
		raidInPartyRow:SetPoint("TOPRIGHT", -8, -32)

		CreateToggleRow(card1, {
			key = "hideCompactRaidManager",
			label = "Auto-fade Blizzard Raid Manager Tab",
			tip = "Fade Blizzard's collapsed raid manager side tab until mouseover.",
		}, 2)
		CreateToggleRow(card1, {
			key = "raidShowPrivateAuras",
			label = "Show Raid Private Auras (Boss Mechanics)",
			tip = "Anchor Blizzard Private Aura slots inside raid tiles (recommended for raids).",
		}, 3)
		CreateToggleRow(card1, {
			key = "raidShowHoTs",
			label = "Show Healer HoT / Buff Indicators (Player)",
			tip = "Show compact player-cast HoTs & shields in the top-right corner of raid frames.",
		}, 4)
		CreateToggleRow(card1, {
			key = "raidSortByRole",
			label = "Sort Raid Groups by Role (Tank / Healer / DPS)",
			tip = "Order members within raid groups by assigned role instead of group slot index.",
		}, 5)

		local card2 = CreateCard(p, "Raid Grid Layout", 190, 172)

		local grpLbl = card2:CreateFontString(nil, "OVERLAY")
		grpLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		grpLbl:SetPoint("TOPLEFT", 14, -39)
		grpLbl:SetTextColor(0.92, 0.92, 0.95)
		grpLbl:SetText("Groups / Row")

		local grpLive = card2:CreateFontString(nil, "OVERLAY")
		grpLive:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		grpLive:SetPoint("TOPLEFT", 184, -40)
		grpLive:SetTextColor(0.35, 0.78, 0.45)
		grpLive:SetText("LIVE")

		local grpMinus = CreateActionButton(card2, "-", 22, 20, function()
			ns.GetOptionsDB().raidGroupsPerRow = math.max(1, ns.GetRaidGroupsPerRow() - 1)
			if ns.ApplyRaidLayout then ns.ApplyRaidLayout() end
			if pageRefreshers.raid then pageRefreshers.raid() end
		end)
		grpMinus:SetPoint("TOPLEFT", 104, -34)

		local grpVal = card2:CreateFontString(nil, "OVERLAY")
		grpVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		grpVal:SetWidth(24)
		grpVal:SetPoint("LEFT", grpMinus, "RIGHT", 4, 0)
		grpVal:SetJustifyH("CENTER")
		grpVal:SetTextColor(1, 0.84, 0.45)

		local grpPlus = CreateActionButton(card2, "+", 22, 20, function()
			ns.GetOptionsDB().raidGroupsPerRow = math.min(8, ns.GetRaidGroupsPerRow() + 1)
			if ns.ApplyRaidLayout then ns.ApplyRaidLayout() end
			if pageRefreshers.raid then pageRefreshers.raid() end
		end)
		grpPlus:SetPoint("LEFT", grpVal, "RIGHT", 4, 0)

		local maxLbl = card2:CreateFontString(nil, "OVERLAY")
		maxLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		maxLbl:SetPoint("TOPLEFT", 226, -39)
		maxLbl:SetTextColor(0.92, 0.92, 0.95)
		maxLbl:SetText("Max Groups")

		local maxGroupBtns = {}
		for idx, count in ipairs({ 4, 5, 6, 8 }) do
			local b = CreateActionButton(card2, tostring(count), 22, 20, function()
				if ns.GetOptionsDB().raidMaxGroups ~= count then
					ns.GetOptionsDB().raidMaxGroups = count
					reloadNeeded = true
					UpdateReloadHint()
					if pageRefreshers.raid then pageRefreshers.raid() end
				end
			end)
			b:SetPoint("TOPRIGHT", -(14 + (4 - idx) * 25), -34)
			b.groupCount = count
			maxGroupBtns[idx] = b
		end

		local raidGapXSlider = CreateFlatSlider(card2, {
			label = "Horizontal Gap",
			yOffset = 74,
			xLeft = 14,
			xRight = -214,
			minVal = 0,
			maxVal = 20,
			step = 1,
			minText = "0 px",
			maxText = "20 px",
			formatVal = function(v) return v .. " px" end,
			tip = "Horizontal spacing in pixels between raid columns (0-20 px). Applies live out of combat.",
			onChanged = function(v)
				ns.GetOptionsDB().raidSpacingX = v
				if ns.ApplyRaidLayout then ns.ApplyRaidLayout() end
			end,
		})

		local raidGapYSlider = CreateFlatSlider(card2, {
			label = "Vertical Gap",
			yOffset = 74,
			divider = false,
			xLeft = 214,
			xRight = -14,
			minVal = 0,
			maxVal = 20,
			step = 1,
			minText = "0 px",
			maxText = "20 px",
			formatVal = function(v) return v .. " px" end,
			tip = "Vertical spacing in pixels between raid rows & members (0-20 px). Applies live out of combat.",
			onChanged = function(v)
				ns.GetOptionsDB().raidSpacingY = v
				if ns.ApplyRaidLayout then ns.ApplyRaidLayout() end
			end,
		})

		local raidNote = card2:CreateFontString(nil, "OVERLAY")
		raidNote:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		raidNote:SetPoint("TOPLEFT", 14, -152)
		raidNote:SetPoint("TOPRIGHT", -14, -152)
		raidNote:SetJustifyH("LEFT")
		raidNote:SetTextColor(0.62, 0.62, 0.68)
		raidNote:SetText("Groups / Row and Gaps update live out of combat (works in /brun test).")

		pageRefreshers.raid = function()
			grpVal:SetText(tostring(ns.GetRaidGroupsPerRow()))
			local curMax = ns.GetRaidMaxGroups()
			for _, b in ipairs(maxGroupBtns) do
				b:SetActive(b.groupCount == curMax)
			end
			raidGapXSlider:SetValueSilent(ns.GetRaidSpacingX())
			raidGapYSlider:SetValueSilent(ns.GetRaidSpacingY())
		end
	end

	-- Page 7: Nameplates
	do
		local p = pages.nameplates
		local card1 = CreateCard(p, "Nameplates", 208, 6)
		CreateToggleRow(card1, {
			key = "enableNameplates",
			label = "Enable oUF_Brun Nameplates",
			tip = "Replace Blizzard world nameplates with oUF_Brun styled health & cast bars. Requires Reload UI.",
		}, 1)
		CreateToggleRow(card1, {
			key = "nameplateCastBar",
			label = "Show Castbar (with Interrupt Glow & Shield)",
			tip = "Display castbars beneath nameplates with spell icons, uninterruptible shield cues, and enemy interruptible glows.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 2)
		CreateToggleRow(card1, {
			key = "nameplateShowDebuffs",
			label = "Show Player Debuffs Above Nameplates",
			tip = "Show debuffs you cast above enemy nameplates.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 3)
		CreateToggleRow(card1, {
			key = "nameplateShowLevel",
			label = "Show Unit Level",
			tip = "Include difficulty-colored unit level before the unit name on nameplates.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 4)
		CreateToggleRow(card1, {
			key = "nameplateShowHealth",
			label = "Show Health Percentage",
			tip = "Display health percentage text on the right side of nameplate health bars.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 5)
		CreateToggleRow(card1, {
			key = "nameplateColorThreat",
			label = "Color Health Bar by Threat",
			tip = "Color enemy nameplate health bars according to your current threat status.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 6)
		CreateToggleRow(card1, {
			key = "nameplateTargetHighlight",
			label = "Target & Focus Highlight Borders",
			tip = "Show crisp white (Target) and gold (Focus) highlight borders around matching nameplates.",
			dependsOn = "enableNameplates",
			dependsLabel = "Enable oUF_Brun Nameplates",
		}, 7)

		local card2 = CreateCard(p, "Sizing & Opacity", 150, 220)
		local npStepperRefreshers = {}

		local function CreateNpStepper(labelTxt, key, xLbl, xCtrl, yOff, normalStep, shiftStep)
			local lim = ns.GetSizeLimits(key)
			local lbl = card2:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			lbl:SetPoint("TOPLEFT", xLbl, -(yOff + 3))
			lbl:SetTextColor(0.92, 0.92, 0.95)
			lbl:SetText(labelTxt)

			local wrap = CreateFrame("Frame", nil, card2)
			wrap:SetSize(84, 20)
			wrap:SetPoint("TOPLEFT", xCtrl, -yOff)
			wrap:EnableMouseWheel(true)

			local minus = CreateActionButton(wrap, "-", 20, 20, nil)
			minus:SetPoint("LEFT", 0, 0)

			local valFs = wrap:CreateFontString(nil, "OVERLAY")
			valFs:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			valFs:SetWidth(40)
			valFs:SetPoint("CENTER", 0, 0)
			valFs:SetJustifyH("CENTER")
			valFs:SetTextColor(1, 0.84, 0.45)

			local plus = CreateActionButton(wrap, "+", 20, 20, nil)
			plus:SetPoint("RIGHT", 0, 0)

			local ctrlEnabled = true
			local function RefreshStepper()
				valFs:SetText(tostring(ns.GetSize(key)))
			end

			local function StepBy(delta)
				if not ctrlEnabled then return end
				local cur = ns.GetSize(key)
				local nxt = math.max(lim.min, math.min(lim.max, cur + delta))
				if nxt ~= cur then
					OnOptionChanged(key, nxt)
					RefreshStepper()
				end
			end

			minus:SetScript("OnClick", function()
				StepBy(-(IsShiftKeyDown() and shiftStep or normalStep))
			end)
			plus:SetScript("OnClick", function()
				StepBy(IsShiftKeyDown() and shiftStep or normalStep)
			end)
			wrap:SetScript("OnMouseWheel", function(_, delta)
				local s = IsShiftKeyDown() and shiftStep or 1
				StepBy(delta > 0 and s or -s)
			end)

			local function ShowTip(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(string.format("%s (%d - %d px, Default: %d px)", labelTxt, lim.min, lim.max, lim.def), 1, 0.82, 0)
				GameTooltip:AddLine(string.format("Click: +/-%d px  |  Shift-Click: +/-%d px  |  Scroll: +/-1 px", normalStep, shiftStep), 0.85, 0.85, 0.9, true)
				if key == "nameplateFontSize" then
					GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				elseif LIVE_OPTIONS[key] then
					GameTooltip:AddLine("Applies immediately out of combat.", 0.35, 0.85, 0.45)
				else
					GameTooltip:AddLine("Requires Reload UI to apply.", 0.65, 0.65, 0.7)
				end
				GameTooltip:Show()
			end
			local function HideTip() GameTooltip:Hide() end
			minus:HookScript("OnEnter", ShowTip)
			minus:HookScript("OnLeave", HideTip)
			plus:HookScript("OnEnter", ShowTip)
			plus:HookScript("OnLeave", HideTip)

			table.insert(dependentControls, {
				dependsOn = "enableNameplates",
				setEnabled = function(en)
					ctrlEnabled = en
					local a = en and 1 or 0.42
					lbl:SetAlpha(a)
					wrap:SetAlpha(a)
					wrap:EnableMouseWheel(en)
				end,
			})
			table.insert(npStepperRefreshers, RefreshStepper)
			RefreshStepper()
		end

		CreateNpStepper("Width", "nameplateWidth", 14, 100, 34, 4, 10)
		CreateNpStepper("Height", "nameplateHeight", 214, 294, 34, 1, 4)
		CreateNpStepper("Debuff Size", "nameplateAuraSize", 14, 100, 62, 1, 4)
		CreateNpStepper("Font Size", "nameplateFontSize", 214, 294, 62, 1, 2)

		local nonTargetSlider = CreateFlatSlider(card2, {
			label = "Non-Target Opacity",
			yOffset = 90,
			minVal = 0.30,
			maxVal = 1.00,
			step = 0.05,
			minText = "30%",
			maxText = "100%",
			formatVal = function(v) return math.floor(v * 100 + 0.5) .. "%" end,
			tip = "Opacity of world nameplates that are not your current target (100% disables dimming).",
			disabledTip = "Requires 'Enable oUF_Brun Nameplates' to be enabled.",
			onChanged = function(v)
				OnOptionChanged("nameplateNonTargetAlpha", v)
			end,
		})
		table.insert(dependentControls, {
			dependsOn = "enableNameplates",
			setEnabled = function(en)
				nonTargetSlider:SetEnabledState(en)
			end,
		})

		pageRefreshers.nameplates = function()
			for _, fn in ipairs(npStepperRefreshers) do
				fn()
			end
			nonTargetSlider:SetValueSilent(ns.GetNameplateNonTargetAlpha())
		end
	end

	-- Page 7: Click-Cast
	do
		local p = pages.clickcast
		local card1 = CreateCard(p, "Click-Casting", 120, 6)
		local ccEnableRow = CreateToggleRow(card1, {
			key = "enableClickCast",
			label = "Enable Click-Casting on Party & Raid Frames",
			tip = "Bind spells, Blizzard Unit Menu, Target, Focus, or Assist to mouse clicks on Party & Raid frames. Applies live out of combat.",
		}, 1)
		ccEnableRow:HookScript("OnClick", function()
			if pageRefreshers.clickcast then pageRefreshers.clickcast() end
			if pageRefreshers.party then pageRefreshers.party() end
		end)

		local scopeLbl = card1:CreateFontString(nil, "OVERLAY")
		scopeLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		scopeLbl:SetPoint("TOPLEFT", 14, -66)
		scopeLbl:SetTextColor(0.92, 0.92, 0.95)
		scopeLbl:SetText("Also Apply To:")

		local scopeLiveBadge = card1:CreateFontString(nil, "OVERLAY")
		scopeLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		scopeLiveBadge:SetPoint("TOPRIGHT", -14, -67)
		scopeLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		scopeLiveBadge:SetText("LIVE")

		local scopeDefs = {
			{ key = "clickCastPlayer", label = "Player", w = 60, tip = "Also apply your click-cast bindings to the Player frame." },
			{ key = "clickCastTarget", label = "Target", w = 60, tip = "Also apply your click-cast bindings to the Target frame." },
			{ key = "clickCastFocus", label = "Focus", w = 60, tip = "Also apply your click-cast bindings to the Focus frame." },
		}
		local scopeBtns = {}
		for idx, def in ipairs(scopeDefs) do
			local b = CreateActionButton(card1, def.label, def.w, 19, function()
				local opts = ns.GetOptionsDB()
				if opts.enableClickCast ~= true then return end
				local newVal = not (opts[def.key] == true)
				OnOptionChanged(def.key, newVal)
				if pageRefreshers.clickcast then pageRefreshers.clickcast() end
			end)
			if idx == 1 then
				b:SetPoint("TOPLEFT", 112, -62)
			else
				b:SetPoint("LEFT", scopeBtns[idx - 1], "RIGHT", 6, 0)
			end
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Click-Cast on " .. def.label .. " Frame", 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Party, Party Pets & Raid are always included when Click-Casting is enabled.", 0.7, 0.7, 0.78, true)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.scopeKey = def.key
			scopeBtns[idx] = b
		end

		local tooltipLbl = card1:CreateFontString(nil, "OVERLAY")
		tooltipLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		tooltipLbl:SetPoint("TOPLEFT", 14, -93)
		tooltipLbl:SetTextColor(0.92, 0.92, 0.95)
		tooltipLbl:SetText("Unit Tooltip:")

		local tooltipLiveBadge = card1:CreateFontString(nil, "OVERLAY")
		tooltipLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		tooltipLiveBadge:SetPoint("TOPRIGHT", -14, -94)
		tooltipLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		tooltipLiveBadge:SetText("LIVE")

		local tooltipDefs = {
			{ value = "off", label = "Off", w = 44, tip = "Do not append click-cast bindings to unit tooltips." },
			{ value = "modifier", label = "Held Mod", w = 74, tip = "Show only the bindings for the currently held modifier key (Shift / Ctrl / Alt), updating live." },
			{ value = "verbose", label = "Verbose", w = 64, tip = "Show all active click-cast bindings on the unit tooltip and highlight the currently held modifier live." },
		}
		local tooltipBtns = {}
		for idx, def in ipairs(tooltipDefs) do
			local b = CreateActionButton(card1, def.label, def.w, 19, function()
				local opts = ns.GetOptionsDB()
				if opts.enableClickCast ~= true then return end
				OnOptionChanged("clickCastTooltip", def.value)
				if pageRefreshers.clickcast then pageRefreshers.clickcast() end
			end)
			if idx == 1 then
				b:SetPoint("TOPLEFT", 112, -89)
			else
				b:SetPoint("LEFT", tooltipBtns[idx - 1], "RIGHT", 6, 0)
			end
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Click-Cast Unit Tooltip: " .. def.label, 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.modeValue = def.value
			tooltipBtns[idx] = b
		end

		local card2 = CreateCard(p, "Class Click Bindings", 232, 132)
		local ccOffset = 0
		local CC_VISIBLE_ROWS = 6

		local MOD_CHOICES = {
			{ value = "", label = "None" },
			{ value = "shift-", label = "Shift" },
			{ value = "ctrl-", label = "Ctrl" },
			{ value = "alt-", label = "Alt" },
			{ value = "ctrl-shift-", label = "Ctrl+Shift" },
			{ value = "alt-shift-", label = "Alt+Shift" },
			{ value = "alt-ctrl-", label = "Alt+Ctrl" },
		}
		local MOD_TEXT = {
			[""] = "None",
			["shift-"] = "Shift",
			["ctrl-"] = "Ctrl",
			["alt-"] = "Alt",
			["ctrl-shift-"] = "Ctrl+Shift",
			["alt-shift-"] = "Alt+Shift",
			["alt-ctrl-"] = "Alt+Ctrl",
		}
		local BTN_CHOICES = {
			{ value = "1", label = "Left" },
			{ value = "2", label = "Right" },
			{ value = "3", label = "Middle" },
			{ value = "4", label = "Btn 4" },
			{ value = "5", label = "Btn 5" },
		}
		local BTN_TEXT = {
			["1"] = "Left",
			["2"] = "Right",
			["3"] = "Middle",
			["4"] = "Btn 4",
			["5"] = "Btn 5",
		}
		local ACTION_LABELS = {
			menu = "Unit Menu (Blizzard)",
			target = "Target Unit",
			focus = "Focus Unit",
			assist = "Assist Unit",
		}

		local function ApplyBindingChanges()
			if ns.UpdateClickCastFrames then
				ns.UpdateClickCastFrames()
			end
			if pageRefreshers.clickcast then pageRefreshers.clickcast() end
			if pageRefreshers.party then pageRefreshers.party() end
		end

		local addBtn = CreateActionButton(card2, "+ Add", 56, 18, function()
			if not ns.GetClickCastBindings then return end
			local bindings = ns.GetClickCastBindings()
			local used = {}
			for _, b in ipairs(bindings) do
				used[(b.mod or "") .. (b.button or "1")] = true
			end
			local nextMod, nextBtn = "shift-", "1"
			local found = false
			for _, m in ipairs({ "", "shift-", "ctrl-", "alt-" }) do
				for _, bt in ipairs({ "1", "2", "3", "4", "5" }) do
					if not used[m .. bt] then
						nextMod, nextBtn = m, bt
						found = true
						break
					end
				end
				if found then break end
			end
			table.insert(bindings, {
				enabled = true,
				mod = nextMod,
				button = nextBtn,
				action = "spell",
				spell = "",
			})
			ccOffset = math.max(0, #bindings - CC_VISIBLE_ROWS)
			ApplyBindingChanges()
		end)
		addBtn:SetPoint("TOPRIGHT", -100, -5)
		addBtn.label:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		addBtn:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Add Click Binding", 1, 0.82, 0)
			GameTooltip:AddLine("Append a new modifier + mouse button slot for your current class.", 0.85, 0.85, 0.9, true)
			GameTooltip:Show()
		end)
		addBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

		local resetClassBtn = CreateActionButton(card2, "Reset Class", 84, 18, function()
			if ns.ResetClassClickCastBindings then
				ns.ResetClassClickCastBindings()
			end
			ccOffset = 0
			if pageRefreshers.clickcast then pageRefreshers.clickcast() end
			if pageRefreshers.party then pageRefreshers.party() end
		end)
		resetClassBtn:SetPoint("TOPRIGHT", -10, -5)
		resetClassBtn.label:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		resetClassBtn:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Reset Class Bindings", 1, 0.82, 0)
			GameTooltip:AddLine("Restore recommended click-cast defaults (keeps Right-Click as Blizzard Unit Menu).", 0.85, 0.85, 0.9, true)
			GameTooltip:Show()
		end)
		resetClassBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

		local function AddColHeader(text, xOff)
			local h = card2:CreateFontString(nil, "OVERLAY")
			h:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			h:SetPoint("TOPLEFT", xOff, -31)
			h:SetTextColor(0.58, 0.58, 0.65)
			h:SetText(text)
		end
		AddColHeader("On", 12)
		AddColHeader("Modifier", 34)
		AddColHeader("Button", 110)
		AddColHeader("Action / Spell", 174)

		local ccScrollTrack = card2:CreateTexture(nil, "BORDER")
		ccScrollTrack:SetPoint("TOPRIGHT", -6, -46)
		ccScrollTrack:SetHeight(CC_VISIBLE_ROWS * 26 - 3)
		ccScrollTrack:SetWidth(3)
		ccScrollTrack:SetColorTexture(1, 1, 1, 0.08)

		local ccScrollThumb = card2:CreateTexture(nil, "ARTWORK")
		ccScrollThumb:SetWidth(3)
		ccScrollThumb:SetColorTexture(1, 0.55, 0.1, 0.85)

		local function CreatePickerButton(parent, btnW, onClick)
			local b = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
			b:SetSize(btnW, 20)
			StyleFlatBox(b, 0.11, 0.11, 0.14, 1, 0.28, 0.28, 0.34, 1)

			local t = b:CreateFontString(nil, "OVERLAY")
			t:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			t:SetPoint("LEFT", 6, 0)
			t:SetPoint("RIGHT", -16, 0)
			t:SetJustifyH("LEFT")
			t:SetWordWrap(false)
			t:SetTextColor(0.92, 0.92, 0.95)
			b.text = t

			local ar = b:CreateFontString(nil, "OVERLAY")
			ar:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			ar:SetPoint("RIGHT", -5, 0)
			ar:SetTextColor(0.7, 0.7, 0.76)
			ar:SetText("v")

			b:SetScript("OnEnter", function(self)
				self:SetBackdropBorderColor(1, 0.56, 0.12, 1)
			end)
			b:SetScript("OnLeave", function(self)
				self:SetBackdropBorderColor(0.28, 0.28, 0.34, 1)
			end)
			b:SetScript("OnClick", onClick)
			return b
		end

		local ccRows = {}
		card2:EnableMouseWheel(true)
		card2:SetScript("OnMouseWheel", function(_, delta)
			ccOffset = ccOffset - (delta > 0 and 1 or -1)
			if pageRefreshers.clickcast then pageRefreshers.clickcast() end
		end)

		local function BuildSpellMenuItems()
			local items = {
				{ value = "__ACT__:menu", label = "Unit Menu (Blizzard)", r = 1, g = 0.84, b = 0.45 },
				{ value = "__ACT__:target", label = "Target Unit", r = 1, g = 0.84, b = 0.45 },
				{ value = "__ACT__:focus", label = "Focus Unit", r = 1, g = 0.84, b = 0.45 },
				{ value = "__ACT__:assist", label = "Assist Unit", r = 1, g = 0.84, b = 0.45 },
				{ value = "__CUSTOM__", label = "Type Custom Spell...", r = 0.45, g = 0.82, b = 1 },
				{ value = "__MACRO__", label = "Custom Macro...", r = 0.45, g = 0.92, b = 0.65 },
			}
			local spells = ns.GetPlayerSpellbookSpells and ns.GetPlayerSpellbookSpells() or {}
			for _, spellName in ipairs(spells) do
				table.insert(items, { value = spellName, label = spellName })
			end
			return items
		end

		for i = 1, CC_VISIBLE_ROWS do
			local row = CreateFrame("Frame", nil, card2, BackdropTemplateMixin and "BackdropTemplate" or nil)
			row:SetPoint("TOPLEFT", 8, -(46 + (i - 1) * 26))
			row:SetPoint("TOPRIGHT", -14, -(46 + (i - 1) * 26))
			row:SetHeight(23)
			StyleFlatBox(row, 0.07, 0.07, 0.095, 0.9, 1, 1, 1, 0.05)

			local cb = CreateFrame("Button", nil, row)
			cb:SetSize(20, 20)
			cb:SetPoint("LEFT", 3, 0)
			local cbBox = CreateCheckVisual(cb)
			cbBox:SetPoint("CENTER", 0, 0)
			row.cbBox = cbBox
			cb:SetScript("OnClick", function()
				local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings()
				local entry = bindings and bindings[row._idx]
				if not entry then return end
				entry.enabled = (entry.enabled == false) and true or false
				if entry.enabled and ns.ResolveClickCastConflict then
					ns.ResolveClickCastConflict(row._idx)
				end
				ApplyBindingChanges()
			end)
			cb:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine("Enable / Disable Binding", 1, 0.82, 0)
				GameTooltip:AddLine("Uncheck to temporarily turn off this button/spell without deleting it.", 0.85, 0.85, 0.9, true)
				GameTooltip:Show()
			end)
			cb:SetScript("OnLeave", function() GameTooltip:Hide() end)

			local modBtn = CreatePickerButton(row, 74, function(self)
				local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings()
				local entry = bindings and bindings[row._idx]
				if not entry then return end
				OpenChoiceDropdown(self, MOD_CHOICES, entry.mod or "", 108, function(chosen)
					entry.mod = chosen
					if ns.ResolveClickCastConflict then
						ns.ResolveClickCastConflict(row._idx)
					end
					ApplyBindingChanges()
				end)
			end)
			modBtn:SetPoint("LEFT", 26, 0)
			row.modBtn = modBtn

			local btnBtn = CreatePickerButton(row, 58, function(self)
				local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings()
				local entry = bindings and bindings[row._idx]
				if not entry then return end
				OpenChoiceDropdown(self, BTN_CHOICES, entry.button or "1", 100, function(chosen)
					entry.button = chosen
					if ns.ResolveClickCastConflict then
						ns.ResolveClickCastConflict(row._idx)
					end
					ApplyBindingChanges()
				end)
			end)
			btnBtn:SetPoint("LEFT", 104, 0)
			row.btnBtn = btnBtn

			local actBtn = CreatePickerButton(row, 190, function(self)
				local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings()
				local entry = bindings and bindings[row._idx]
				if not entry then return end
				local curVal
				local curAct = entry.action or "spell"
				if curAct == "spell" then
					curVal = entry.spell or ""
				elseif curAct == "macro" then
					curVal = "__MACRO__"
				else
					curVal = "__ACT__:" .. curAct
				end
				OpenChoiceDropdown(self, BuildSpellMenuItems(), curVal, 218, function(chosen)
					if chosen == "__CUSTOM__" then
						OpenCustomSpellPopup(entry.action == "spell" and entry.spell or "", function(typedSpell)
							if typedSpell and typedSpell ~= "" then
								entry.action = "spell"
								entry.spell = typedSpell
								ApplyBindingChanges()
							end
						end)
					elseif chosen == "__MACRO__" then
						local initMacro = entry.action == "macro" and (entry.macro or entry.spell) or ""
						OpenCustomMacroPopup(initMacro, function(typedMacro)
							if typedMacro and typedMacro ~= "" then
								entry.action = "macro"
								entry.macro = typedMacro
								entry.spell = ""
								ApplyBindingChanges()
							end
						end)
					elseif chosen:sub(1, 8) == "__ACT__:" then
						entry.action = chosen:sub(9)
						entry.spell = ""
						ApplyBindingChanges()
					else
						entry.action = "spell"
						entry.spell = chosen
						ApplyBindingChanges()
					end
				end)
			end)
			actBtn:SetPoint("LEFT", 166, 0)
			row.actBtn = actBtn

			local delBtn = CreateActionButton(row, "x", 20, 20, function()
				local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings()
				if not bindings or not row._idx then return end
				table.remove(bindings, row._idx)
				ApplyBindingChanges()
			end)
			delBtn:SetPoint("RIGHT", -3, 0)
			delBtn.label:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			delBtn:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine("Remove Binding", 1, 0.82, 0)
				GameTooltip:AddLine("Delete this click-cast slot.", 0.85, 0.85, 0.9, true)
				GameTooltip:Show()
			end)
			delBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

			ccRows[i] = row
		end

		local summaryLine = card2:CreateTexture(nil, "BORDER")
		summaryLine:SetPoint("BOTTOMLEFT", 12, 26)
		summaryLine:SetPoint("BOTTOMRIGHT", -12, 26)
		summaryLine:SetHeight(1)
		summaryLine:SetColorTexture(1, 1, 1, 0.06)

		local summaryText = card2:CreateFontString(nil, "OVERLAY")
		summaryText:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		summaryText:SetPoint("BOTTOMLEFT", 12, 9)
		summaryText:SetPoint("BOTTOMRIGHT", -12, 9)
		summaryText:SetJustifyH("LEFT")
		summaryText:SetWordWrap(false)

		pageRefreshers.clickcast = function()
			local opts = ns.GetOptionsDB()
			local ccEnabled = (opts.enableClickCast == true)
			scopeLbl:SetAlpha(ccEnabled and 1 or 0.45)
			scopeLiveBadge:SetAlpha(ccEnabled and 1 or 0.4)
			for _, b in ipairs(scopeBtns) do
				b:SetActive(ccEnabled and (opts[b.scopeKey] == true))
				b:SetAlpha(ccEnabled and 1 or 0.45)
			end
			tooltipLbl:SetAlpha(ccEnabled and 1 or 0.45)
			tooltipLiveBadge:SetAlpha(ccEnabled and 1 or 0.4)
			local curTipMode = opts.clickCastTooltip
			if curTipMode ~= "off" and curTipMode ~= "modifier" and curTipMode ~= "verbose" then
				curTipMode = "modifier"
			end
			for _, b in ipairs(tooltipBtns) do
				b:SetActive(ccEnabled and curTipMode == b.modeValue)
				b:SetAlpha(ccEnabled and 1 or 0.45)
			end
			local bindings = ns.GetClickCastBindings and ns.GetClickCastBindings() or {}
			local total = #bindings
			local maxOff = math.max(0, total - CC_VISIBLE_ROWS)
			ccOffset = math.max(0, math.min(ccOffset, maxOff))

			local showScroll = (total > CC_VISIBLE_ROWS)
			ccScrollTrack:SetShown(showScroll)
			ccScrollThumb:SetShown(showScroll)
			if showScroll then
				local trackH = CC_VISIBLE_ROWS * 26 - 3
				local thumbH = math.max(22, math.floor(trackH * (CC_VISIBLE_ROWS / total)))
				local travel = trackH - thumbH
				local ratio = (maxOff > 0) and (ccOffset / maxOff) or 0
				ccScrollThumb:ClearAllPoints()
				ccScrollThumb:SetHeight(thumbH)
				ccScrollThumb:SetPoint("TOPRIGHT", card2, "TOPRIGHT", -6, -(46 + ratio * travel))
			end

			local summary = ns.GetClickCastSummary and ns.GetClickCastSummary() or nil
			local dupIndices = summary and summary.duplicateIndices

			for i = 1, CC_VISIBLE_ROWS do
				local row = ccRows[i]
				local idx = ccOffset + i
				local entry = bindings[idx]
				if entry then
					row._idx = idx
					local slotOn = (entry.enabled ~= false)
					row.cbBox:SetCheckedVisual(slotOn, ccEnabled)

					local isDup = ccEnabled and slotOn and dupIndices and dupIndices[idx]
					row.modBtn.text:SetText(MOD_TEXT[entry.mod or ""] or "None")
					row.btnBtn.text:SetText(BTN_TEXT[entry.button or "1"] or "Left")
					if isDup then
						row.modBtn.text:SetTextColor(1, 0.45, 0.35)
						row.btnBtn.text:SetTextColor(1, 0.45, 0.35)
					else
						row.modBtn.text:SetTextColor(0.92, 0.92, 0.95)
						row.btnBtn.text:SetTextColor(0.92, 0.92, 0.95)
					end

					local act = entry.action or "spell"
					if act == "spell" then
						local sp = type(entry.spell) == "string" and entry.spell ~= "" and entry.spell or nil
						if sp then
							row.actBtn.text:SetText(sp)
							row.actBtn.text:SetTextColor(0.92, 0.92, 0.95)
						else
							row.actBtn.text:SetText("Select spell...")
							row.actBtn.text:SetTextColor(0.55, 0.55, 0.62)
						end
					elseif act == "macro" then
						local m = type(entry.macro) == "string" and entry.macro ~= "" and entry.macro
							or (type(entry.spell) == "string" and entry.spell ~= "" and entry.spell or nil)
						if m then
							local firstLine = m:match("^%s*([^\r\n]+)") or m
							row.actBtn.text:SetText("Macro: " .. firstLine)
							row.actBtn.text:SetTextColor(0.45, 0.92, 0.65)
						else
							row.actBtn.text:SetText("Edit macro...")
							row.actBtn.text:SetTextColor(0.55, 0.55, 0.62)
						end
					else
						row.actBtn.text:SetText(ACTION_LABELS[act] or act)
						row.actBtn.text:SetTextColor(1, 0.84, 0.45)
					end

					local rowAlpha = (not ccEnabled) and 0.42 or (slotOn and 1 or 0.45)
					row:SetAlpha(1)
					row.cbBox:SetAlpha(ccEnabled and 1 or 0.45)
					row.modBtn:SetAlpha(rowAlpha)
					row.btnBtn:SetAlpha(rowAlpha)
					row.actBtn:SetAlpha(rowAlpha)
					row:Show()
				else
					row._idx = nil
					row:Hide()
				end
			end

			if ccEnabled then
				local menuStr = summary and summary.menuCombo or "Right (Default)"
				local tgtStr = summary and summary.targetCombo or "Left (Default)"
				local dupCount = summary and summary.duplicateCount or 0
				local summaryLineText = string.format("Blizzard Menu: %s  |  Target: %s", menuStr, tgtStr)
				if dupCount > 0 then
					summaryLineText = summaryLineText .. string.format("  |  %d duplicate ignored", dupCount)
					summaryText:SetTextColor(1, 0.55, 0.35)
				elseif summary and summary.menuAutoFallback then
					summaryText:SetTextColor(1, 0.80, 0.35)
				else
					summaryText:SetTextColor(0.58, 0.80, 0.62)
				end
				summaryText:SetText(summaryLineText)
			else
				summaryText:SetTextColor(0.62, 0.62, 0.68)
				summaryText:SetText("Click-Casting disabled — default Blizzard Left/Right clicks are active.")
			end
		end
	end

	-- Page 8: Colors
	do
		local p = pages.colors
		local card1 = CreateCard(p, "Health Bar Color Mode", 98, 4)

		local liveBadge = card1:CreateFontString(nil, "OVERLAY")
		liveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		liveBadge:SetPoint("TOPRIGHT", -12, -11)
		liveBadge:SetTextColor(0.35, 0.78, 0.45)
		liveBadge:SetText("LIVE")

		local modeButtons = {}
		local modeDefs = {
			{ id = "class", label = "Class Colors", tip = "Color player & friendly unit health bars using standard WoW class colors." },
			{ id = "blizzard", label = "Blizzard Green", tip = "Use classic Blizzard green on friendly/player health bars (no orange Druid vs aggro red clash)." },
			{ id = "custom", label = "Custom Class", tip = "Use your customized class colors from the grid below." },
		}

		local modeDesc = card1:CreateFontString(nil, "OVERLAY")
		modeDesc:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		modeDesc:SetPoint("TOPLEFT", 14, -58)
		modeDesc:SetPoint("TOPRIGHT", -12, -58)
		modeDesc:SetJustifyH("LEFT")
		modeDesc:SetTextColor(0.66, 0.66, 0.72)

		local MODE_DESC_TEXT = {
			class = "Standard WoW class colors on players; reaction colors on NPCs.",
			blizzard = "Classic Blizzard green on health bars instead of class colors.",
			custom = "Custom per-class colors from the palette below.",
		}

		for idx, def in ipairs(modeDefs) do
			local btn = CreateActionButton(card1, def.label, 122, 24, function()
				ns.GetOptionsDB().healthColorMode = def.id
				ns.ApplySavedOptions()
				if pageRefreshers.colors then pageRefreshers.colors() end
			end)
			if idx == 1 then
				btn:SetPoint("TOPLEFT", 12, -31)
			else
				btn:SetPoint("LEFT", modeButtons[idx - 1], "RIGHT", 10, 0)
			end
			btn:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(def.label, 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			btn:HookScript("OnLeave", function()
				GameTooltip:Hide()
			end)
			btn.modeId = def.id
			modeButtons[idx] = btn
		end

		local playerOnlyRow = CreateToggleRow(card1, {
			key = "healthColorPlayerOnly",
			label = "Keep Class Colors on Other Units (Player Only)",
			tip = "When enabled, Blizzard Green or Custom Class color applies only to your Player frame; Target, Party & Raid keep default class colors.",
		}, 3)
		playerOnlyRow:ClearAllPoints()
		playerOnlyRow:SetPoint("TOPLEFT", 8, -73)
		playerOnlyRow:SetPoint("TOPRIGHT", -8, -73)
		playerOnlyRow:HookScript("OnClick", function()
			if pageRefreshers.colors then pageRefreshers.colors() end
		end)

		local card2 = CreateCard(p, "Custom Class Colors", 180, 106)
		local resetColorsBtn = CreateActionButton(card2, "Reset Colors", 86, 18, function()
			table.wipe(ns.GetClassColorsDB())
			ns.ApplySavedOptions()
			if pageRefreshers.colors then pageRefreshers.colors() end
		end)
		resetColorsBtn:SetPoint("TOPRIGHT", -10, -5)
		resetColorsBtn.label:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		resetColorsBtn:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Reset Custom Class Colors", 1, 0.82, 0)
			GameTooltip:AddLine("Restore all classes back to default WoW class colors.", 0.85, 0.85, 0.9, true)
			GameTooltip:Show()
		end)
		resetColorsBtn:HookScript("OnLeave", function()
			GameTooltip:Hide()
		end)

		local baseOrder = CLASS_SORT_ORDER or {
			"WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT",
			"SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER",
		}
		local classTokens = {}
		local seenTokens = {}
		local colorTable = oUF.colors and oUF.colors.class or {}
		for _, token in ipairs(baseOrder) do
			if colorTable[token] then
				table.insert(classTokens, token)
				seenTokens[token] = true
			end
		end
		for token in pairs(colorTable) do
			if type(token) == "string" and not seenTokens[token] then
				table.insert(classTokens, token)
			end
		end

		local classRows = {}
		for idx, token in ipairs(classTokens) do
			local col = (idx - 1) % 2
			local row = math.floor((idx - 1) / 2)
			local x = (col == 0) and 12 or 210
			local y = 30 + row * 21

			local item = CreateFrame("Button", nil, card2)
			item:SetSize(188, 20)
			item:SetPoint("TOPLEFT", x, -y)

			local hoverBg = item:CreateTexture(nil, "BACKGROUND")
			hoverBg:SetAllPoints()
			hoverBg:SetColorTexture(1, 1, 1, 0.05)
			hoverBg:Hide()

			local swatchFrame = CreateFrame("Frame", nil, item, BackdropTemplateMixin and "BackdropTemplate" or nil)
			swatchFrame:SetSize(16, 16)
			swatchFrame:SetPoint("LEFT", 4, 0)
			StyleFlatBox(swatchFrame, 0.05, 0.05, 0.07, 1, 0.34, 0.34, 0.40, 1)

			local swatchTex = swatchFrame:CreateTexture(nil, "ARTWORK")
			swatchTex:SetPoint("TOPLEFT", 2, -2)
			swatchTex:SetPoint("BOTTOMRIGHT", -2, 2)
			swatchTex:SetTexture(TEXTURE)

			local classLabel = item:CreateFontString(nil, "OVERLAY")
			classLabel:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
			classLabel:SetPoint("LEFT", swatchFrame, "RIGHT", 8, 0)
			classLabel:SetText(LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token)
			classLabel:SetTextColor(0.92, 0.92, 0.95)

			item:SetScript("OnEnter", function(self)
				hoverBg:Show()
				local mode = ns.GetOptionsDB().healthColorMode or "class"
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(classLabel:GetText(), 1, 0.82, 0)
				if mode ~= "custom" then
					GameTooltip:AddLine("Click to pick a custom color (switches mode to Custom Class).", 0.85, 0.85, 0.9, true)
				else
					GameTooltip:AddLine("Click to change this class color.", 0.85, 0.85, 0.9, true)
				end
				GameTooltip:Show()
			end)
			item:SetScript("OnLeave", function()
				hoverBg:Hide()
				GameTooltip:Hide()
			end)
			item:SetScript("OnClick", function()
				local opts = ns.GetOptionsDB()
				local classDB = ns.GetClassColorsDB()
				local prevMode = opts.healthColorMode or "class"
				local prevEntry = classDB[token]
				local prevColor = prevEntry and { prevEntry.r or prevEntry[1], prevEntry.g or prevEntry[2], prevEntry.b or prevEntry[3] } or nil
				local startR, startG, startB
				if prevColor and prevColor[1] and prevColor[2] and prevColor[3] then
					startR, startG, startB = prevColor[1], prevColor[2], prevColor[3]
				elseif ns.GetDefaultClassColor then
					startR, startG, startB = ns.GetDefaultClassColor(token)
				else
					startR, startG, startB = 0.5, 0.5, 0.5
				end

				OpenColorPicker(startR, startG, startB, function(nr, ng, nb)
					opts.healthColorMode = "custom"
					classDB[token] = { r = nr, g = ng, b = nb }
					ns.ApplySavedOptions()
					if pageRefreshers.colors then pageRefreshers.colors() end
				end, function()
					opts.healthColorMode = prevMode
					if prevColor then
						classDB[token] = { r = prevColor[1], g = prevColor[2], b = prevColor[3] }
					else
						classDB[token] = nil
					end
					ns.ApplySavedOptions()
					if pageRefreshers.colors then pageRefreshers.colors() end
				end)
			end)

			classRows[idx] = {
				token = token,
				swatchFrame = swatchFrame,
				swatchTex = swatchTex,
				label = classLabel,
			}
		end

		pageRefreshers.colors = function()
			local opts = ns.GetOptionsDB()
			local mode = (opts.healthColorMode == "blizzard" or opts.healthColorMode == "custom") and opts.healthColorMode or "class"
			for _, btn in ipairs(modeButtons) do
				btn:SetActive(btn.modeId == mode)
			end
			local desc = MODE_DESC_TEXT[mode] or MODE_DESC_TEXT.class
			if opts.healthColorPlayerOnly and mode ~= "class" then
				desc = desc .. " (Player Only)"
			end
			modeDesc:SetText(desc)

			local classDB = ns.GetClassColorsDB()
			local isCustom = (mode == "custom")
			for _, row in ipairs(classRows) do
				local c = classDB[row.token]
				local r, g, b
				if isCustom and type(c) == "table" and (c.r or c[1]) then
					r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
				elseif ns.GetDefaultClassColor then
					r, g, b = ns.GetDefaultClassColor(row.token)
				else
					r, g, b = 0.5, 0.5, 0.5
				end
				row.swatchTex:SetVertexColor(r, g, b, 1)
				row.swatchFrame:SetAlpha(isCustom and 1 or 0.65)
				row.label:SetAlpha(isCustom and 1 or 0.65)
			end
		end

		local card3 = CreateCard(p, "Friendly Unit Level Color", 80, 290)

		local resetLvlBtn = CreateActionButton(card3, "Reset", 56, 18, function()
			local opts = ns.GetOptionsDB()
			opts.friendlyLevelColor = "ffff00"
			opts.friendlyLevelUseDifficulty = false
			ns.ApplySavedOptions()
			if checkboxes.friendlyLevelUseDifficulty then
				checkboxes.friendlyLevelUseDifficulty:SetChecked(false)
			end
			if pageRefreshers.colors then pageRefreshers.colors() end
		end)
		resetLvlBtn:SetPoint("TOPRIGHT", -10, -5)
		resetLvlBtn.label:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		resetLvlBtn:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Reset Friendly Level Color", 1, 0.82, 0)
			GameTooltip:AddLine("Restore friendly unit level color to default yellow (#FFFF00) and disable difficulty coloring.", 0.85, 0.85, 0.9, true)
			GameTooltip:Show()
		end)
		resetLvlBtn:HookScript("OnLeave", function()
			GameTooltip:Hide()
		end)

		local liveLvlBadge = card3:CreateFontString(nil, "OVERLAY")
		liveLvlBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		liveLvlBadge:SetPoint("TOPRIGHT", -74, -11)
		liveLvlBadge:SetTextColor(0.35, 0.78, 0.45)
		liveLvlBadge:SetText("LIVE")

		local lvlSwatchBtn = CreateFrame("Button", nil, card3)
		lvlSwatchBtn:SetPoint("TOPLEFT", 8, -31)
		lvlSwatchBtn:SetPoint("TOPRIGHT", -8, -31)
		lvlSwatchBtn:SetHeight(22)

		local lvlHoverBg = lvlSwatchBtn:CreateTexture(nil, "BACKGROUND")
		lvlHoverBg:SetAllPoints()
		lvlHoverBg:SetColorTexture(1, 1, 1, 0.045)
		lvlHoverBg:Hide()

		local lvlSwatchFrame = CreateFrame("Frame", nil, lvlSwatchBtn, BackdropTemplateMixin and "BackdropTemplate" or nil)
		lvlSwatchFrame:SetSize(16, 16)
		lvlSwatchFrame:SetPoint("LEFT", 6, 0)
		StyleFlatBox(lvlSwatchFrame, 0.05, 0.05, 0.07, 1, 0.34, 0.34, 0.40, 1)

		local lvlSwatchTex = lvlSwatchFrame:CreateTexture(nil, "ARTWORK")
		lvlSwatchTex:SetPoint("TOPLEFT", 2, -2)
		lvlSwatchTex:SetPoint("BOTTOMRIGHT", -2, 2)
		lvlSwatchTex:SetTexture(TEXTURE)

		local lvlLabel = lvlSwatchBtn:CreateFontString(nil, "OVERLAY")
		lvlLabel:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		lvlLabel:SetPoint("LEFT", lvlSwatchFrame, "RIGHT", 8, 0)
		lvlLabel:SetText("Friendly Level Number Color")
		lvlLabel:SetTextColor(0.92, 0.92, 0.95)

		local lvlPreviewFs = lvlSwatchBtn:CreateFontString(nil, "OVERLAY")
		lvlPreviewFs:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		lvlPreviewFs:SetPoint("RIGHT", -8, 0)
		lvlPreviewFs:SetJustifyH("RIGHT")

		lvlSwatchBtn:SetScript("OnEnter", function(self)
			lvlHoverBg:Show()
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine("Friendly Level Number Color", 1, 0.82, 0)
			GameTooltip:AddLine("Pick the color used for the level number on friendly players and NPCs (default yellow #FFFF00). Applies live and disables difficulty coloring if enabled.", 0.85, 0.85, 0.9, true)
			GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
			GameTooltip:Show()
		end)
		lvlSwatchBtn:SetScript("OnLeave", function()
			lvlHoverBg:Hide()
			GameTooltip:Hide()
		end)
		lvlSwatchBtn:SetScript("OnClick", function()
			local opts = ns.GetOptionsDB()
			local prevHex = opts.friendlyLevelColor
			local prevUseDiff = opts.friendlyLevelUseDifficulty
			local startR, startG, startB = ns.GetFriendlyLevelColorRGB()

			OpenColorPicker(startR, startG, startB, function(nr, ng, nb)
				opts.friendlyLevelUseDifficulty = false
				opts.friendlyLevelColor = string.format(
					"%02x%02x%02x",
					math.floor(nr * 255 + 0.5),
					math.floor(ng * 255 + 0.5),
					math.floor(nb * 255 + 0.5)
				)
				ns.ApplySavedOptions()
				if checkboxes.friendlyLevelUseDifficulty then
					checkboxes.friendlyLevelUseDifficulty:SetChecked(false)
				end
				if pageRefreshers.colors then pageRefreshers.colors() end
			end, function()
				opts.friendlyLevelColor = prevHex
				opts.friendlyLevelUseDifficulty = prevUseDiff
				ns.ApplySavedOptions()
				if checkboxes.friendlyLevelUseDifficulty then
					checkboxes.friendlyLevelUseDifficulty:SetChecked(prevUseDiff == true)
				end
				if pageRefreshers.colors then pageRefreshers.colors() end
			end)
		end)

		local lvlDiffRow = CreateToggleRow(card3, {
			key = "friendlyLevelUseDifficulty",
			label = "Use Difficulty Color on Friendly Units",
			tip = "Use level-difference coloring (red/orange/green/gray) on friendly players and NPCs instead of the fixed color above.",
		}, 2)
		lvlDiffRow:HookScript("OnClick", function()
			if pageRefreshers.colors then pageRefreshers.colors() end
		end)

		local baseRefreshColors = pageRefreshers.colors
		pageRefreshers.colors = function()
			baseRefreshColors()
			local opts = ns.GetOptionsDB()
			local lr, lg, lb, lhex = ns.GetFriendlyLevelColorRGB()
			local useDiff = (opts.friendlyLevelUseDifficulty == true)
			lvlSwatchTex:SetVertexColor(lr, lg, lb, 1)
			lvlPreviewFs:SetText(string.format("|cffffffffL|r|cff%s20|r  |cff888899#%s|r", lhex, lhex:upper()))
			lvlSwatchBtn:SetAlpha(useDiff and 0.55 or 1)
			if checkboxes.friendlyLevelUseDifficulty then
				checkboxes.friendlyLevelUseDifficulty:SetChecked(useDiff)
			end
		end
	end

	-- Page 9: Aggro & Threat
	do
		local p = pages.threat
		local card1 = CreateCard(p, "Unit Frame Aggro Indicator", 150, 4)
		local threatToggleRow = CreateToggleRow(card1, {
			key = "enableThreatHighlight",
			label = "Enable Aggro / Threat Indicator",
			tip = "Highlight unit frames (Player, Target, Party, Raid) when a unit holds aggro or high threat.",
		}, 1)
		threatToggleRow:ClearAllPoints()
		threatToggleRow:SetPoint("TOPLEFT", 8, -30)
		threatToggleRow:SetPoint("TOPRIGHT", -8, -30)

		local styleButtons = {}
		local styleDefs = {
			{ id = "backdrop", label = "Border", width = 66, row = 1, tip = "Color the frame's 2px outer border by threat level (no bar bleed)." },
			{ id = "glow", label = "Outer Glow", width = 86, row = 1, tip = "Soft feathered outer glow radiating around the frame (no bar bleed)." },
			{ id = "tint", label = "Tint", width = 54, row = 1, tip = "Classic red/orange/yellow backdrop tint glowing behind Health & Power bars." },
			{ id = "badge", label = "Badge", width = 62, row = 1, tip = "Display an AGGRO / HIGH / THREAT pill above standard frames (or [!] on compact frames)." },
			{ id = "both", label = "Glow + Badge", width = 95, row = 1, tip = "Soft feathered outer glow radiating around the frame + AGGRO / [!] badge." },
			{ id = "pixel", label = "Pixel Glow", width = 88, row = 2, tip = "Animated pixel-border glow powered by LibCustomGlow-1.0." },
			{ id = "autocast", label = "Autocast", width = 82, row = 2, tip = "Animated autocast sparkle glow powered by LibCustomGlow-1.0." },
			{ id = "button", label = "Button Glow", width = 98, row = 2, tip = "Classic spinning Blizzard spell-alert glow tinted by threat level." },
			{ id = "proc", label = "Proc Glow", width = 98, row = 2, tip = "Modern animated flipbook proc glow (uses Button Glow on older clients)." },
			{ id = "pixelbadge", label = "Pixel + Badge", width = 108, row = 3, tip = "Animated pixel-border glow + above-frame AGGRO pill / [!] badge." },
			{ id = "autocastbadge", label = "Autocast + Badge", width = 126, row = 3, tip = "Animated autocast sparkle glow + above-frame AGGRO pill / [!] badge." },
		}

		local CUSTOM_GLOW_STYLES = {
			pixel = true,
			autocast = true,
			button = true,
			proc = true,
			pixelbadge = true,
			autocastbadge = true,
		}

		local styleDesc = card1:CreateFontString(nil, "OVERLAY")
		styleDesc:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		styleDesc:SetPoint("TOPLEFT", 14, -132)
		styleDesc:SetPoint("TOPRIGHT", -12, -132)
		styleDesc:SetJustifyH("LEFT")
		styleDesc:SetTextColor(0.66, 0.66, 0.72)

		local STYLE_DESC_TEXT = {
			backdrop = "Style: Hollow 2px outer frame border (yellow / orange / red).",
			glow = "Style: Soft feathered outer glow radiating around the frame.",
			tint = "Style: Classic backdrop tint glowing through Health & Power bars.",
			badge = "Style: Non-overlapping AGGRO pill above the frame (no border glow).",
			both = "Style: Soft feathered outer glow + above-frame AGGRO pill.",
			pixel = "Style: Animated pixel-border glow (LibCustomGlow-1.0).",
			autocast = "Style: Animated autocast sparkle glow (LibCustomGlow-1.0).",
			button = "Style: Spinning Blizzard spell-alert glow tinted by threat color.",
			proc = "Style: Animated flipbook proc glow (falls back to Button Glow on Classic).",
			pixelbadge = "Style: Animated pixel-border glow + above-frame AGGRO pill.",
			autocastbadge = "Style: Animated autocast sparkle glow + above-frame AGGRO pill.",
		}

		local rowHeads = {}
		for idx, def in ipairs(styleDefs) do
			local btn = CreateActionButton(card1, def.label, def.width, 21, function()
				if not ns.GetOptionsDB().enableThreatHighlight then return end
				ns.GetOptionsDB().threatStyle = def.id
				ns.ApplySavedOptions()
				if pageRefreshers.threat then pageRefreshers.threat() end
			end)
			if not rowHeads[def.row] then
				local yPos = (def.row == 1) and -55 or ((def.row == 2) and -80 or -105)
				btn:SetPoint("TOPLEFT", 12, yPos)
			else
				btn:SetPoint("LEFT", rowHeads[def.row], "RIGHT", 6, 0)
			end
			rowHeads[def.row] = btn
			btn:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(def.label, 1, 0.82, 0)
				GameTooltip:AddLine(def.tip, 0.85, 0.85, 0.9, true)
				if not ns.GetOptionsDB().enableThreatHighlight then
					GameTooltip:AddLine("Requires 'Enable Aggro / Threat Indicator' to be enabled.", 1, 0.45, 0.35, true)
				else
					GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				end
				GameTooltip:Show()
			end)
			btn:HookScript("OnLeave", function()
				GameTooltip:Hide()
			end)
			btn.styleId = def.id
			styleButtons[idx] = btn
		end

		threatToggleRow:HookScript("OnClick", function()
			if pageRefreshers.threat then pageRefreshers.threat() end
		end)

		local card2 = CreateCard(p, "Animated Glow Tuning", 128, 158)
		local glowLiveBadge = card2:CreateFontString(nil, "OVERLAY")
		glowLiveBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		glowLiveBadge:SetPoint("TOPRIGHT", -12, -11)
		glowLiveBadge:SetTextColor(0.35, 0.78, 0.45)
		glowLiveBadge:SetText("LIVE")

		local glowSpeedSlider = CreateFlatSlider(card2, {
			label = "Speed",
			yOffset = 24,
			xLeft = 14,
			xRight = -216,
			divider = false,
			live = false,
			minVal = -0.50,
			maxVal = 0.50,
			step = 0.05,
			minText = "-0.5x",
			maxText = "0.5x",
			tip = "Animation speed (negative values reverse direction; 0 snaps to 0.05).",
			formatVal = function(v)
				return string.format("%.2f", v)
			end,
			onChanged = function(v)
				ns.GetOptionsDB().threatGlowSpeed = v
				ns.ApplySavedOptions()
			end,
		})

		local glowLinesSlider = CreateFlatSlider(card2, {
			label = "Lines / Particles",
			yOffset = 24,
			xLeft = 216,
			xRight = -14,
			divider = false,
			live = false,
			minVal = 4,
			maxVal = 16,
			step = 1,
			minText = "4",
			maxText = "16",
			tip = "Number of orbiting pixels or autocast sparkles around each frame.",
			formatVal = function(v)
				return tostring(math.floor(v + 0.5))
			end,
			onChanged = function(v)
				ns.GetOptionsDB().threatGlowLines = v
				ns.ApplySavedOptions()
			end,
		})

		local thickLbl = card2:CreateFontString(nil, "OVERLAY")
		thickLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		thickLbl:SetPoint("TOPLEFT", 14, -85)
		thickLbl:SetTextColor(0.92, 0.92, 0.95)
		thickLbl:SetText("Width")

		local thickBtns = {}
		for i = 1, 3 do
			local b = CreateActionButton(card2, i .. "px", 34, 18, function()
				if not (ns.GetOptionsDB().enableThreatHighlight and CUSTOM_GLOW_STYLES[ns.GetOptionsDB().threatStyle]) then return end
				ns.GetOptionsDB().threatGlowThickness = i
				ns.ApplySavedOptions()
				if pageRefreshers.threat then pageRefreshers.threat() end
			end)
			if i == 1 then
				b:SetPoint("TOPLEFT", 58, -82)
			else
				b:SetPoint("LEFT", thickBtns[i - 1], "RIGHT", 4, 0)
			end
			b.thickVal = i
			thickBtns[i] = b
		end

		local scaleLbl = card2:CreateFontString(nil, "OVERLAY")
		scaleLbl:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		scaleLbl:SetPoint("TOPLEFT", 216, -85)
		scaleLbl:SetTextColor(0.92, 0.92, 0.95)
		scaleLbl:SetText("Autocast Scale")

		local scalePlus = CreateActionButton(card2, "+", 20, 18, function()
			if not (ns.GetOptionsDB().enableThreatHighlight and CUSTOM_GLOW_STYLES[ns.GetOptionsDB().threatStyle]) then return end
			ns.GetOptionsDB().threatGlowScale = math.min(1.5, math.floor((ns.GetThreatGlowScale() + 0.1) * 10 + 0.5) / 10)
			ns.ApplySavedOptions()
			if pageRefreshers.threat then pageRefreshers.threat() end
		end)
		scalePlus:SetPoint("TOPRIGHT", -14, -82)

		local scaleVal = card2:CreateFontString(nil, "OVERLAY")
		scaleVal:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		scaleVal:SetWidth(36)
		scaleVal:SetPoint("RIGHT", scalePlus, "LEFT", -4, 0)
		scaleVal:SetJustifyH("CENTER")
		scaleVal:SetTextColor(1, 0.84, 0.45)

		local scaleMinus = CreateActionButton(card2, "-", 20, 18, function()
			if not (ns.GetOptionsDB().enableThreatHighlight and CUSTOM_GLOW_STYLES[ns.GetOptionsDB().threatStyle]) then return end
			ns.GetOptionsDB().threatGlowScale = math.max(0.5, math.floor((ns.GetThreatGlowScale() - 0.1) * 10 + 0.5) / 10)
			ns.ApplySavedOptions()
			if pageRefreshers.threat then pageRefreshers.threat() end
		end)
		scaleMinus:SetPoint("RIGHT", scaleVal, "LEFT", -4, 0)

		local borderGlowRow = CreateToggleRow(card2, {
			key = "threatGlowBorder",
			label = "Pixel Border Backing (Dark Contrast Outline)",
			tip = "Draw a crisp dark frame behind Pixel Glow segments so bright colors pop on any background.",
		}, 3)
		borderGlowRow:ClearAllPoints()
		borderGlowRow:SetPoint("TOPLEFT", 8, -103)
		borderGlowRow:SetPoint("TOPRIGHT", -8, -103)

		local card3 = CreateCard(p, "Target Threat Percentage", 82, 290)
		local t1 = CreateToggleRow(card3, {
			key = "showTargetThreat",
			label = "Show Threat % Bar on Target Frame",
			tip = "Display a compact threat % pill above Target's top-left corner in combat.",
		}, 1)
		t1:ClearAllPoints()
		t1:SetPoint("TOPLEFT", 8, -30)
		t1:SetPoint("TOPRIGHT", -8, -30)

		local t2 = CreateToggleRow(card3, {
			key = "targetThreatRawPct",
			label = "Show Raw Pull Threshold % (110% / 130%)",
			tip = "Use Blizzard's raw aggro threshold percentage (110% melee / 130% ranged) instead of scaled 100% tank cap.",
			indent = true,
			dependsOn = "showTargetThreat",
			dependsLabel = "Show Threat % Bar on Target Frame",
		}, 2)
		t2:ClearAllPoints()
		t2:SetPoint("TOPLEFT", 26, -54)
		t2:SetPoint("TOPRIGHT", -8, -54)

		pageRefreshers.threat = function()
			local opts = ns.GetOptionsDB()
			local enabled = (opts.enableThreatHighlight ~= false)
			local s = opts.threatStyle
			local style = STYLE_DESC_TEXT[s] and s or "backdrop"
			for _, btn in ipairs(styleButtons) do
				btn:SetActive(enabled and btn.styleId == style)
				btn:SetAlpha(enabled and 1 or 0.45)
			end
			styleDesc:SetText(STYLE_DESC_TEXT[style] or STYLE_DESC_TEXT.backdrop)
			styleDesc:SetAlpha(enabled and 1 or 0.45)

			local customActive = enabled and (CUSTOM_GLOW_STYLES[style] == true)
			glowLiveBadge:SetAlpha(customActive and 1 or 0.4)
			glowSpeedSlider:SetValueSilent(ns.GetThreatGlowSpeed())
			glowSpeedSlider:SetEnabledState(customActive)
			glowLinesSlider:SetValueSilent(ns.GetThreatGlowLines())
			glowLinesSlider:SetEnabledState(customActive)

			local th = ns.GetThreatGlowThickness()
			thickLbl:SetAlpha(customActive and 1 or 0.45)
			for _, b in ipairs(thickBtns) do
				b:SetActive(customActive and b.thickVal == th)
				b:SetAlpha(customActive and 1 or 0.45)
			end

			scaleLbl:SetAlpha(customActive and 1 or 0.45)
			scaleVal:SetText(string.format("%.1fx", ns.GetThreatGlowScale()))
			scaleVal:SetAlpha(customActive and 1 or 0.45)
			scaleMinus:SetAlpha(customActive and 1 or 0.45)
			scalePlus:SetAlpha(customActive and 1 or 0.45)
			borderGlowRow:SetAlpha(customActive and 1 or 0.45)
			borderGlowRow:EnableMouse(customActive)
		end
	end

	-- Page 10: Appearance (LibSharedMedia-3.0 + Font/Bar/Border Style)
	do
		local p = pages.appearance
		local card1 = CreateCard(p, "Textures & Fonts", 154, 6)

		local lsmBadge = card1:CreateFontString(nil, "OVERLAY")
		lsmBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		lsmBadge:SetPoint("TOPRIGHT", -12, -11)
		lsmBadge:SetTextColor(0.35, 0.78, 0.45)
		lsmBadge:SetText("LSM-3.0")

		local mediaRows = {
			{ label = "Default", texKey = "statusBarTexture", fontKey = "fontName", allowDefault = false, y = 42 },
			{ label = "Health", texKey = "healthBarTexture", fontKey = "healthBarFont", allowDefault = true, y = 69 },
			{ label = "Mana", texKey = "powerBarTexture", fontKey = "powerBarFont", allowDefault = true, y = 96 },
			{ label = "Castbar", texKey = "castBarTexture", fontKey = "castBarFont", allowDefault = true, y = 123 },
		}

		local function CreateMediaCell(rowDef, optKey, mediaType, alignRight)
			local btn = CreateFrame("Button", nil, card1, BackdropTemplateMixin and "BackdropTemplate" or nil)
			btn:SetSize(154, 22)
			StyleFlatBox(btn, 0.11, 0.11, 0.14, 1, 0.30, 0.30, 0.36, 1)

			if mediaType == "statusbar" then
				local preview = btn:CreateTexture(nil, "BACKGROUND")
				preview:SetPoint("TOPLEFT", 2, -2)
				preview:SetPoint("BOTTOMRIGHT", -2, 2)
				preview:SetVertexColor(0.28, 0.48, 0.72, 0.55)
				btn.preview = preview
			end

			local valText = btn:CreateFontString(nil, "OVERLAY")
			valText:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
			valText:SetPoint("LEFT", 6, 0)
			valText:SetPoint("RIGHT", -18, 0)
			valText:SetJustifyH("LEFT")
			valText:SetWordWrap(false)
			valText:SetTextColor(1, 1, 1)
			btn.valText = valText

			local arrow = btn:CreateFontString(nil, "OVERLAY")
			arrow:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
			arrow:SetPoint("RIGHT", -6, 0)
			arrow:SetTextColor(0.75, 0.75, 0.82)
			arrow:SetText("v")

			btn:SetScript("OnEnter", function(self)
				self:SetBackdropBorderColor(1, 0.56, 0.12, 1)
				local opts = ns.GetOptionsDB()
				local raw = opts[optKey] or ""
				local defKey = (mediaType == "statusbar") and (opts.statusBarTexture or "oUF_Brun") or (opts.fontName or "oUF_Brun")
				local typeLabel = (mediaType == "statusbar") and "Texture" or "Font"
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(rowDef.label .. " " .. typeLabel, 1, 0.82, 0)
				if rowDef.allowDefault and raw == "" then
					GameTooltip:AddLine("Using Default: " .. defKey, 0.78, 0.86, 0.96)
				else
					GameTooltip:AddLine("Active: " .. (raw ~= "" and raw or defKey), 0.92, 0.92, 0.95)
				end
				GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
				GameTooltip:Show()
			end)
			btn:SetScript("OnLeave", function(self)
				self:SetBackdropBorderColor(0.30, 0.30, 0.36, 1)
				GameTooltip:Hide()
			end)
			btn:SetScript("OnClick", function(self)
				local opts = ns.GetOptionsDB()
				local cur = opts[optKey] or (rowDef.allowDefault and "" or ((mediaType == "statusbar") and "oUF_Brun" or "oUF_Brun"))
				OpenMediaDropdown(self, mediaType, cur, function(chosen)
					ns.GetOptionsDB()[optKey] = chosen
					ns.ApplyMedia()
					if pageRefreshers.appearance then pageRefreshers.appearance() end
				end, rowDef.allowDefault, alignRight)
			end)

			return btn
		end

		local texHdr = card1:CreateFontString(nil, "OVERLAY")
		texHdr:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		texHdr:SetTextColor(0.68, 0.68, 0.74)
		texHdr:SetText("Texture")

		local fontHdr = card1:CreateFontString(nil, "OVERLAY")
		fontHdr:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		fontHdr:SetTextColor(0.68, 0.68, 0.74)
		fontHdr:SetText("Font")

		local rowWidgets = {}
		for idx, def in ipairs(mediaRows) do
			local lbl = card1:CreateFontString(nil, "OVERLAY")
			lbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
			lbl:SetPoint("TOPLEFT", 12, -(def.y + 4))
			lbl:SetTextColor(idx == 1 and 1 or 0.92, idx == 1 and 0.84 or 0.92, idx == 1 and 0.45 or 0.95)
			lbl:SetText(def.label)

			local fontBtn = CreateMediaCell(def, def.fontKey, "font", true)
			fontBtn:SetPoint("TOPRIGHT", -12, -def.y)

			local texBtn = CreateMediaCell(def, def.texKey, "statusbar", false)
			texBtn:SetPoint("RIGHT", fontBtn, "LEFT", -8, 0)

			if idx == 1 then
				texHdr:SetPoint("BOTTOMLEFT", texBtn, "TOPLEFT", 2, 3)
				fontHdr:SetPoint("BOTTOMLEFT", fontBtn, "TOPLEFT", 2, 3)
			end

			rowWidgets[idx] = { def = def, texBtn = texBtn, fontBtn = fontBtn }
		end

		local card2 = CreateCard(p, "Typography & Frame Style", 200, 166)

		local liveBadge2 = card2:CreateFontString(nil, "OVERLAY")
		liveBadge2:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		liveBadge2:SetPoint("TOPRIGHT", -12, -11)
		liveBadge2:SetTextColor(0.35, 0.78, 0.45)
		liveBadge2:SetText("LIVE")

		-- Row 1: Font Outline
		local outlineLbl = card2:CreateFontString(nil, "OVERLAY")
		outlineLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		outlineLbl:SetPoint("TOPLEFT", 14, -36)
		outlineLbl:SetTextColor(0.92, 0.92, 0.95)
		outlineLbl:SetText("Font Outline")

		local outlineBtns = {}
		local outlineDefs = {
			{ id = "", label = "None", w = 54 },
			{ id = "OUTLINE", label = "Outline", w = 62 },
			{ id = "THICKOUTLINE", label = "Thick", w = 56 },
			{ id = "MONOCHROME, OUTLINE", label = "Mono", w = 54 },
		}
		for i = #outlineDefs, 1, -1 do
			local def = outlineDefs[i]
			local b = CreateActionButton(card2, def.label, def.w, 21, function()
				ns.GetOptionsDB().fontOutline = def.id
				ns.ApplyMedia()
				if pageRefreshers.appearance then pageRefreshers.appearance() end
			end)
			if i == #outlineDefs then
				b:SetPoint("TOPRIGHT", -14, -32)
			else
				b:SetPoint("RIGHT", outlineBtns[i + 1], "LEFT", -6, 0)
			end
			b.outlineId = def.id
			outlineBtns[i] = b
		end

		-- Row 2: Font Size Adjust
		local sizeLbl = card2:CreateFontString(nil, "OVERLAY")
		sizeLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		sizeLbl:SetPoint("TOPLEFT", 14, -63)
		sizeLbl:SetTextColor(0.92, 0.92, 0.95)
		sizeLbl:SetText("Font Size Adjust")

		local sizePlus = CreateActionButton(card2, "+", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.fontSizeOffset = math.min(4, ns.GetFontSizeOffset() + 1)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		sizePlus:SetPoint("TOPRIGHT", -14, -59)

		local sizeVal = card2:CreateFontString(nil, "OVERLAY")
		sizeVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		sizeVal:SetWidth(96)
		sizeVal:SetPoint("RIGHT", sizePlus, "LEFT", -6, 0)
		sizeVal:SetJustifyH("CENTER")
		sizeVal:SetTextColor(1, 0.84, 0.45)

		local sizeMinus = CreateActionButton(card2, "-", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.fontSizeOffset = math.max(-3, ns.GetFontSizeOffset() - 1)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		sizeMinus:SetPoint("RIGHT", sizeVal, "LEFT", -6, 0)

		-- Row 3: Fallback Font Size (Cyrillic / Korean / Chinese)
		local fbSizeLbl = card2:CreateFontString(nil, "OVERLAY")
		fbSizeLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		fbSizeLbl:SetPoint("TOPLEFT", 14, -90)
		fbSizeLbl:SetTextColor(0.92, 0.92, 0.95)
		fbSizeLbl:SetText("Fallback Font Size")

		local fbSizePlus = CreateActionButton(card2, "+", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.fallbackFontSizeOffset = math.min(4, ns.GetFallbackFontSizeOffset() + 1)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		fbSizePlus:SetPoint("TOPRIGHT", -14, -86)

		local fbSizeVal = card2:CreateFontString(nil, "OVERLAY")
		fbSizeVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		fbSizeVal:SetWidth(96)
		fbSizeVal:SetPoint("RIGHT", fbSizePlus, "LEFT", -6, 0)
		fbSizeVal:SetJustifyH("CENTER")
		fbSizeVal:SetTextColor(1, 0.84, 0.45)

		local fbSizeMinus = CreateActionButton(card2, "-", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.fallbackFontSizeOffset = math.max(-6, ns.GetFallbackFontSizeOffset() - 1)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		fbSizeMinus:SetPoint("RIGHT", fbSizeVal, "LEFT", -6, 0)

		local function ShowFbTip(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Fallback Font Size (-6 to +4 pt)", 1, 0.82, 0)
			GameTooltip:AddLine("Relative size offset for non-Latin fallback fonts (Cyrillic, Korean, Chinese) so they match your main font height.", 0.85, 0.85, 0.9, true)
			GameTooltip:AddLine("Applies immediately without reloading.", 0.35, 0.85, 0.45)
			GameTooltip:Show()
		end
		local function HideFbTip() GameTooltip:Hide() end
		fbSizeMinus:HookScript("OnEnter", ShowFbTip)
		fbSizeMinus:HookScript("OnLeave", HideFbTip)
		fbSizePlus:HookScript("OnEnter", ShowFbTip)
		fbSizePlus:HookScript("OnLeave", HideFbTip)

		-- Row 4: Health Bar Opacity
		local alphaLbl = card2:CreateFontString(nil, "OVERLAY")
		alphaLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		alphaLbl:SetPoint("TOPLEFT", 14, -117)
		alphaLbl:SetTextColor(0.92, 0.92, 0.95)
		alphaLbl:SetText("Health Bar Opacity")

		local alphaPlus = CreateActionButton(card2, "+", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.barAlpha = math.min(1.0, math.floor((ns.GetBarAlpha() + 0.05) * 20 + 0.5) / 20)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		alphaPlus:SetPoint("TOPRIGHT", -14, -113)

		local alphaVal = card2:CreateFontString(nil, "OVERLAY")
		alphaVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		alphaVal:SetWidth(96)
		alphaVal:SetPoint("RIGHT", alphaPlus, "LEFT", -6, 0)
		alphaVal:SetJustifyH("CENTER")
		alphaVal:SetTextColor(1, 0.84, 0.45)

		local alphaMinus = CreateActionButton(card2, "-", 28, 21, function()
			local opts = ns.GetOptionsDB()
			opts.barAlpha = math.max(0.5, math.floor((ns.GetBarAlpha() - 0.05) * 20 + 0.5) / 20)
			ns.ApplyMedia()
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		alphaMinus:SetPoint("RIGHT", alphaVal, "LEFT", -6, 0)

		-- Row 5: Frame Border Size
		local borderLbl = card2:CreateFontString(nil, "OVERLAY")
		borderLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		borderLbl:SetPoint("TOPLEFT", 14, -144)
		borderLbl:SetTextColor(0.92, 0.92, 0.95)
		borderLbl:SetText("Frame Border Size")

		local borderBtns = {}
		local borderDefs = {
			{ size = 1, label = "1px" },
			{ size = 2, label = "2px" },
			{ size = 3, label = "3px" },
		}
		for i = #borderDefs, 1, -1 do
			local def = borderDefs[i]
			local b = CreateActionButton(card2, def.label, 74, 21, function()
				ns.GetOptionsDB().borderSize = def.size
				ns.ApplyMedia()
				if pageRefreshers.appearance then pageRefreshers.appearance() end
			end)
			if i == #borderDefs then
				b:SetPoint("TOPRIGHT", -14, -140)
			else
				b:SetPoint("RIGHT", borderBtns[i + 1], "LEFT", -8, 0)
			end
			b.borderSize = def.size
			borderBtns[i] = b
		end

		-- Row 6: Smooth Bar Transitions
		local smoothLbl = card2:CreateFontString(nil, "OVERLAY")
		smoothLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		smoothLbl:SetPoint("TOPLEFT", 14, -171)
		smoothLbl:SetTextColor(0.92, 0.92, 0.95)
		smoothLbl:SetText("Smooth Bar Transitions")

		local smoothOffBtn = CreateActionButton(card2, "Off", 74, 21, function()
			ns.GetOptionsDB().smoothBars = false
			if ns.ApplySmoothBars then ns.ApplySmoothBars() end
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		smoothOffBtn:SetPoint("TOPRIGHT", -14, -167)

		local smoothOnBtn = CreateActionButton(card2, "On", 74, 21, function()
			ns.GetOptionsDB().smoothBars = true
			if ns.ApplySmoothBars then ns.ApplySmoothBars() end
			if pageRefreshers.appearance then pageRefreshers.appearance() end
		end)
		smoothOnBtn:SetPoint("RIGHT", smoothOffBtn, "LEFT", -8, 0)

		pageRefreshers.appearance = function()
			local opts = ns.GetOptionsDB()
			local defTexKey = opts.statusBarTexture or "oUF_Brun"
			local defFontKey = opts.fontName or "oUF_Brun"

			for _, item in ipairs(rowWidgets) do
				local def = item.def
				local rawTex = opts[def.texKey] or ""
				local useDefTex = def.allowDefault and (rawTex == "")
				local resolvedTex = useDefTex and defTexKey or (rawTex ~= "" and rawTex or defTexKey)
				item.texBtn.preview:SetTexture(ns.FetchMedia("statusbar", resolvedTex))
				if useDefTex then
					item.texBtn.valText:SetText("(Default)")
					item.texBtn.valText:SetTextColor(0.70, 0.72, 0.78)
				else
					item.texBtn.valText:SetText(resolvedTex)
					item.texBtn.valText:SetTextColor(1, 1, 1)
				end

				local rawFont = opts[def.fontKey] or ""
				local useDefFont = def.allowDefault and (rawFont == "")
				local resolvedFont = useDefFont and defFontKey or (rawFont ~= "" and rawFont or defFontKey)
				if not item.fontBtn.valText:SetFont(ns.FetchMedia("font", resolvedFont), SMALL_FONT_SIZE - 1, "OUTLINE") then
					item.fontBtn.valText:SetFont(DEFAULT_FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
				end
				if useDefFont then
					item.fontBtn.valText:SetText("(Default)")
					item.fontBtn.valText:SetTextColor(0.70, 0.72, 0.78)
				else
					item.fontBtn.valText:SetText(resolvedFont)
					item.fontBtn.valText:SetTextColor(1, 1, 1)
				end
			end

			local flags = ns.GetFontFlags()
			for _, b in ipairs(outlineBtns) do
				b:SetActive(b.outlineId == flags)
			end

			local offset = ns.GetFontSizeOffset()
			if offset == 0 then
				sizeVal:SetText("Default (0)")
			elseif offset > 0 then
				sizeVal:SetText("+" .. offset .. " pt")
			else
				sizeVal:SetText(offset .. " pt")
			end

			local fbOffset = ns.GetFallbackFontSizeOffset()
			if fbOffset == -2 then
				fbSizeVal:SetText("-2 pt (Default)")
			elseif fbOffset > 0 then
				fbSizeVal:SetText("+" .. fbOffset .. " pt")
			else
				fbSizeVal:SetText(fbOffset .. " pt")
			end

			alphaVal:SetText(string.format("%d%%", math.floor(ns.GetBarAlpha() * 100 + 0.5)))

			local bSize = ns.GetBorderSize()
			for _, b in ipairs(borderBtns) do
				b:SetActive(b.borderSize == bSize)
			end

			local isSmooth = ns.GetSmoothBars()
			smoothOnBtn:SetActive(isSmooth)
			smoothOffBtn:SetActive(not isSmooth)
		end
	end

	local SyncAllControls

	-- Page 11: Profiles
	do
		local p = pages.profiles
		local card1 = CreateCard(p, "Profile Management", 132, 6)

		local charLbl = card1:CreateFontString(nil, "OVERLAY")
		ns.SetFontWithFallback(charLbl, FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		charLbl:SetPoint("TOPLEFT", 14, -33)
		charLbl:SetTextColor(0.65, 0.65, 0.72)

		local profLbl = card1:CreateFontString(nil, "OVERLAY")
		profLbl:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		profLbl:SetPoint("TOPLEFT", 14, -61)
		profLbl:SetTextColor(0.92, 0.92, 0.95)
		profLbl:SetText("Active Profile")

		local profBtn = CreateFrame("Button", nil, card1, BackdropTemplateMixin and "BackdropTemplate" or nil)
		profBtn:SetSize(220, 22)
		profBtn:SetPoint("TOPLEFT", 132, -57)
		StyleFlatBox(profBtn, 0.11, 0.11, 0.14, 1, 0.30, 0.30, 0.36, 1)

		local profVal = profBtn:CreateFontString(nil, "OVERLAY")
		profVal:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
		profVal:SetPoint("LEFT", 8, 0)
		profVal:SetPoint("RIGHT", -18, 0)
		profVal:SetJustifyH("LEFT")
		profVal:SetWordWrap(false)
		profVal:SetTextColor(1, 0.84, 0.45)

		local profArr = profBtn:CreateFontString(nil, "OVERLAY")
		profArr:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		profArr:SetPoint("RIGHT", -6, 0)
		profArr:SetTextColor(0.75, 0.75, 0.82)
		profArr:SetText("v")

		profBtn:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(1, 0.56, 0.12, 1) end)
		profBtn:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(0.30, 0.30, 0.36, 1) end)
		profBtn:SetScript("OnClick", function(self)
			if InCombatLockdown() then return end
			local cur = ns.GetActiveProfileName()
			local items = {}
			for _, name in ipairs(ns.GetProfileList()) do
				table.insert(items, { value = name, label = name })
			end
			OpenChoiceDropdown(self, items, cur, 220, function(chosen)
				if chosen ~= cur and ns.SwitchProfile(chosen) then
					SyncAllControls(ns.GetOptionsDB(), true)
				end
			end)
		end)

		local profStatus = card1:CreateFontString(nil, "OVERLAY")
		profStatus:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		profStatus:SetPoint("TOPLEFT", 14, -116)
		profStatus:SetPoint("TOPRIGHT", -14, -116)
		profStatus:SetJustifyH("LEFT")
		profStatus:SetTextColor(0.62, 0.62, 0.68)

		local newBtn = CreateActionButton(card1, "+ New", 74, 22, function()
			if InCombatLockdown() or not StaticPopup_Show then return end
			pendingCustomSpellCallback = function(rawName)
				local trimmed = type(rawName) == "string" and rawName:match("^%s*(.-)%s*$") or ""
				if trimmed ~= "" and ns.CreateProfile(trimmed, true) then
					SyncAllControls(ns.GetOptionsDB(), true)
					profStatus:SetTextColor(0.35, 0.85, 0.45)
					profStatus:SetText("Created & switched to profile: " .. trimmed)
				else
					profStatus:SetTextColor(1, 0.35, 0.35)
					profStatus:SetText("Profile name empty or already exists.")
				end
			end
			local popup = StaticPopup_Show("OUF_BRUN_NEW_PROFILE")
			if popup then popup:Raise() end
		end)
		newBtn:SetPoint("TOPLEFT", 14, -88)

		local copyBtn = CreateActionButton(card1, "Copy From...", 108, 22, function(self)
			if InCombatLockdown() then return end
			local cur = ns.GetActiveProfileName()
			local items = {}
			for _, name in ipairs(ns.GetProfileList()) do
				if name ~= cur then
					table.insert(items, { value = name, label = name })
				end
			end
			if #items == 0 then
				profStatus:SetTextColor(1, 0.65, 0.25)
				profStatus:SetText("Create another profile first to copy from it.")
				return
			end
			OpenChoiceDropdown(self, items, nil, 180, function(srcName)
				if ns.CopyProfile(srcName) then
					SyncAllControls(ns.GetOptionsDB(), true)
					profStatus:SetTextColor(0.35, 0.85, 0.45)
					profStatus:SetText("Copied settings from '" .. srcName .. "' into '" .. cur .. "'.")
				end
			end)
		end)
		copyBtn:SetPoint("LEFT", newBtn, "RIGHT", 8, 0)

		local delBtn = CreateActionButton(card1, "Delete Profile...", 120, 22, function(self)
			if InCombatLockdown() then return end
			local cur = ns.GetActiveProfileName()
			local items = {}
			for _, name in ipairs(ns.GetProfileList()) do
				if name ~= "Default" and name ~= cur then
					table.insert(items, { value = name, label = name, r = 1, g = 0.55, b = 0.55 })
				end
			end
			if #items == 0 then
				profStatus:SetTextColor(1, 0.65, 0.25)
				profStatus:SetText("No inactive non-Default profiles to delete.")
				return
			end
			OpenChoiceDropdown(self, items, nil, 180, function(targetName)
				if ns.DeleteProfile(targetName) then
					profStatus:SetTextColor(1, 0.75, 0.35)
					profStatus:SetText("Deleted profile: " .. targetName)
				end
			end)
		end)
		delBtn:SetPoint("LEFT", copyBtn, "RIGHT", 8, 0)

		local card2 = CreateCard(p, "Export / Import Profile", 218, 146)

		local ioModeBadge = card2:CreateFontString(nil, "OVERLAY")
		ioModeBadge:SetFont(FONT, SMALL_FONT_SIZE - 2, "OUTLINE")
		ioModeBadge:SetPoint("TOPRIGHT", -12, -11)
		ioModeBadge:SetTextColor(0.35, 0.78, 0.45)
		ioModeBadge:SetText("OUFBRUN2 (LibDeflate)")

		local ioStatus = card2:CreateFontString(nil, "OVERLAY")
		ioStatus:SetFont(FONT, SMALL_FONT_SIZE - 1, "OUTLINE")
		ioStatus:SetPoint("BOTTOMLEFT", 14, 10)
		ioStatus:SetPoint("BOTTOMRIGHT", -14, 10)
		ioStatus:SetJustifyH("LEFT")
		ioStatus:SetWordWrap(false)
		ioStatus:SetTextColor(0.62, 0.62, 0.68)
		ioStatus:SetText("Click Export Current to copy your active profile, or paste & click Import.")

		local ioBoxBg = CreateFrame("Frame", nil, card2, BackdropTemplateMixin and "BackdropTemplate" or nil)
		ioBoxBg:SetPoint("TOPLEFT", 12, -62)
		ioBoxBg:SetPoint("BOTTOMRIGHT", -12, 26)
		StyleFlatBox(ioBoxBg, 0.04, 0.04, 0.06, 1, 0.24, 0.24, 0.30, 1)

		local ioScroll = CreateFrame("ScrollFrame", nil, ioBoxBg)
		ioScroll:SetPoint("TOPLEFT", 6, -6)
		ioScroll:SetPoint("BOTTOMRIGHT", -6, 6)
		ioScroll:EnableMouseWheel(true)

		local ioEdit = CreateFrame("EditBox", nil, ioScroll)
		ioEdit:SetMultiLine(true)
		ioEdit:SetAutoFocus(false)
		ioEdit:SetFontObject(GameFontHighlightSmall or ChatFontNormal)
		ioEdit:SetFont(FONT, SMALL_FONT_SIZE - 1, "")
		ioEdit:SetWidth(374)
		ioEdit:SetTextColor(0.92, 0.92, 0.95)
		ioEdit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		ioScroll:SetScrollChild(ioEdit)
		ioScroll:SetScript("OnMouseWheel", function(self, delta)
			local cur = self:GetVerticalScroll()
			local maxS = self:GetVerticalScrollRange()
			self:SetVerticalScroll(math.max(0, math.min(maxS, cur - delta * 24)))
		end)
		ioBoxBg:EnableMouse(true)
		ioBoxBg:SetScript("OnMouseDown", function() ioEdit:SetFocus() end)

		local exportBtn = CreateActionButton(card2, "Export Current", 112, 22, function()
			local str = ns.ExportProfileString()
			ioEdit:SetText(str)
			ioEdit:SetFocus()
			ioEdit:HighlightText()
			ioStatus:SetTextColor(0.35, 0.85, 0.45)
			ioStatus:SetText("Exported active profile (" .. #str .. " chars). Press Ctrl+C to copy.")
		end)
		exportBtn:SetPoint("TOPLEFT", 12, -33)

		local importBtn = CreateActionButton(card2, "Import String", 112, 22, function()
			if InCombatLockdown() then
				ioStatus:SetTextColor(1, 0.35, 0.35)
				ioStatus:SetText("Cannot import profile during combat.")
				return
			end
			local ok, msg = ns.ImportProfileString(ioEdit:GetText() or "")
			if ok then
				SyncAllControls(ns.GetOptionsDB(), true)
				ioStatus:SetTextColor(0.35, 0.85, 0.45)
			else
				ioStatus:SetTextColor(1, 0.35, 0.35)
			end
			ioStatus:SetText(msg)
		end)
		importBtn:SetPoint("LEFT", exportBtn, "RIGHT", 8, 0)

		local clearIoBtn = CreateActionButton(card2, "Clear", 64, 22, function()
			ioEdit:SetText("")
			ioEdit:ClearFocus()
			ioStatus:SetTextColor(0.62, 0.62, 0.68)
			ioStatus:SetText("Ready.")
		end)
		clearIoBtn:SetPoint("TOPRIGHT", -12, -33)

		pageRefreshers.profiles = function()
			charLbl:SetText("Character: " .. ns.GetCharacterKey())
			profVal:SetText(ns.GetActiveProfileName())
		end
	end

	SyncAllControls = function(curOpts, markReload)
		for k, cb in pairs(checkboxes) do
			cb:SetChecked(curOpts[k])
		end
		RefreshDependencies()
		for _, fn in pairs(pageRefreshers) do
			fn()
		end
		if markReload or (curOpts.enableLDBFeed == false and ns.IsLDBFeedActive and ns.IsLDBFeedActive()) then
			reloadNeeded = true
		end
		UpdateReloadHint()
	end
	f.SyncAllControls = SyncAllControls

	local function ResetActiveTab()
		local keys = TAB_OPTION_KEYS[activeTabId]
		if not keys then return end
		local curOpts = ns.GetOptionsDB()
		local needsReload = false
		for _, k in ipairs(keys) do
			if curOpts[k] ~= DEFAULT_OPTIONS[k] and not LIVE_OPTIONS[k] then
				needsReload = true
			end
			curOpts[k] = DEFAULT_OPTIONS[k]
		end
		if activeTabId == "colors" and ns.GetClassColorsDB then
			table.wipe(ns.GetClassColorsDB())
		elseif activeTabId == "clickcast" and ns.ResetClassClickCastBindings then
			ns.ResetClassClickCastBindings()
		end
		if ns.ApplySavedOptions then
			ns.ApplySavedOptions()
		end
		if activeTabId == "general" and oUF and oUF.objects then
			for _, obj in ipairs(oUF.objects) do
				if obj.UpdateTags then obj:UpdateTags() end
			end
		end
		SyncAllControls(curOpts, needsReload)
	end

	local resetTabBtn = CreateActionButton(headerBar, "Reset Tab", 86, 24, ResetActiveTab)
	resetTabBtn:SetPoint("RIGHT", closeBtn, "LEFT", -10, 0)
	resetTabBtn:HookScript("OnEnter", function(self)
		local tabName = tabLabels[activeTabId] or activeTabId
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine("Reset '" .. tabName .. "' Tab", 1, 0.82, 0)
		GameTooltip:AddLine("Restores only the settings on the active tab back to defaults.", 0.85, 0.85, 0.9, true)
		GameTooltip:Show()
	end)
	resetTabBtn:HookScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	-- Footer action buttons (4 equal-width 128px buttons, zero text overflow)
	local moverBtn = CreateActionButton(footerBar, "Unlock Movers", 128, 26, function()
		if ns.ToggleMovers then
			ns.ToggleMovers()
		end
	end)
	moverBtn:SetPoint("LEFT", 15, 0)
	moverBtnRef = moverBtn
	ns.UpdateMoverBtnState()

	local testBtn = CreateActionButton(footerBar, "Test Frames", 128, 26, function()
		if ns.ToggleTestFrames then
			ns.ToggleTestFrames()
		end
	end)
	testBtn:SetPoint("LEFT", moverBtn, "RIGHT", 12, 0)
	testBtnRef = testBtn
	ns.UpdateTestBtnState()

	local resetBtn = CreateActionButton(footerBar, "Reset Defaults", 128, 26, function()
		if InCombatLockdown() or not ns.ResetDefaults then return end
		if StaticPopup_Show then
			local popup = StaticPopup_Show("OUF_BRUN_RESET_ALL")
			if popup then popup:Raise() end
		else
			local freshOpts = ns.ResetDefaults()
			SyncAllControls(freshOpts, true)
		end
	end)
	resetBtn:SetPoint("LEFT", testBtn, "RIGHT", 12, 0)
	resetBtn:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine("Reset All Defaults", 1, 0.82, 0)
		GameTooltip:AddLine("Asks for confirmation before resetting every tab, custom class colors, and frame positions.", 0.85, 0.85, 0.9, true)
		GameTooltip:Show()
	end)
	resetBtn:HookScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	reloadBtn = CreateActionButton(footerBar, "Reload UI", 128, 26, ReloadUI)
	reloadBtn:SetPoint("RIGHT", -15, 0)

	SelectTab("general")
	SyncAllControls(ns.GetOptionsDB(), false)

	f:SetScript("OnShow", function()
		SyncAllControls(ns.GetOptionsDB(), false)
		ns.UpdateMoverBtnState()
		ns.UpdateTestBtnState()
	end)
	f:SetScript("OnHide", CloseMediaDropdown)

	configFrame = f
end

--===================================================--
-- Minimap Button & /brun Slash Commands
--===================================================--

local minimapButton
local ldbMinimapDB
local launcherInitialized = false

local function BuildLauncherSpec()
	return {
		type = "launcher",
		text = "oUF_Brun",
		label = "oUF_Brun",
		icon = "Interface\\Icons\\INV_Misc_Gear_01",
		OnClick = function(_, button)
			if button == "RightButton" then
				if ns.ToggleMovers then
					ns.ToggleMovers()
				end
			elseif button == "MiddleButton" then
				if ns.ToggleTestFrames then
					ns.ToggleTestFrames()
				end
			else
				ns.ToggleConfigGUI()
			end
		end,
		OnTooltipShow = function(tt)
			tt:AddLine("|cffff8000oUF_Brun|r")
			tt:AddLine("Left-Click: |cffffffffToggle Settings Frame|r", 0.9, 0.9, 0.9)
			tt:AddLine("Right-Click: |cffffffffUnlock / Lock Movers|r", 0.9, 0.9, 0.9)
			tt:AddLine("Middle-Click: |cffffffffToggle Test Frames|r", 0.9, 0.9, 0.9)
			if minimapButton and tt and tt.GetOwner and tt:GetOwner() == minimapButton then
				tt:AddLine("Drag: |cffffffffMove Minimap Icon|r", 0.7, 0.7, 0.7)
			end
		end,
	}
end

local function EnsureMinimapDB()
	if type(oUF_BrunDB) ~= "table" then oUF_BrunDB = {} end
	if type(oUF_BrunDB.MinimapIcon) ~= "table" then
		oUF_BrunDB.MinimapIcon = {
			minimapPos = tonumber(oUF_BrunDB.minimapPos) or 210,
		}
	elseif oUF_BrunDB.MinimapIcon.minimapPos == nil then
		oUF_BrunDB.MinimapIcon.minimapPos = tonumber(oUF_BrunDB.minimapPos) or 210
	end
	ldbMinimapDB = oUF_BrunDB.MinimapIcon
	return ldbMinimapDB
end

local function StyleMinimapButton(iconBtn)
	if not iconBtn then return end
	if iconBtn.icon then
		iconBtn.icon:Hide()
	end
	if not iconBtn._brunOverlay then
		local bg = iconBtn:CreateTexture(nil, "BACKGROUND")
		bg:SetSize(20, 20)
		bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
		bg:SetVertexColor(0.12, 0.12, 0.14, 1.0)
		bg:SetPoint("CENTER", 0, 0)

		local txt = iconBtn:CreateFontString(nil, "ARTWORK")
		txt:SetFont(ns.FONT, 15, "OUTLINE")
		txt:SetPoint("CENTER", bg, "CENTER", 0.5, 0.5)
		txt:SetText("|cffff8000B|r")
		txt:SetShadowOffset(1, -1)
		txt:SetShadowColor(0, 0, 0, 1)
		iconBtn._brunOverlay = txt
	end
	iconBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
	minimapButton = iconBtn
end

function ns.IsCompartmentAvailable()
	return (LDBIcon.IsButtonCompartmentAvailable and LDBIcon:IsButtonCompartmentAvailable()) and true or false
end

function ns.IsLDBFeedActive()
	return LDB:GetDataObjectByName("oUF_Brun") ~= nil
end

function ns.UpdateLauncherDisplay()
	if not launcherInitialized then return false end

	local opts = ns.GetOptionsDB()
	local wantMinimap = (opts.showMinimapIcon ~= false)
	local compartmentAvail = ns.IsCompartmentAvailable()
	local wantCompartment = (opts.showCompartmentIcon == true) and compartmentAvail
	local wantLDB = (opts.enableLDBFeed ~= false)

	local existingLDB = LDB:GetDataObjectByName("oUF_Brun")
	local needsReload = false
	if wantLDB then
		if not existingLDB then
			existingLDB = LDB:NewDataObject("oUF_Brun", BuildLauncherSpec())
		end
	elseif existingLDB then
		needsReload = true
	end

	local isIconRegistered = (LDBIcon.IsRegistered and LDBIcon:IsRegistered("oUF_Brun"))
		or (LDBIcon.GetMinimapButton and LDBIcon:GetMinimapButton("oUF_Brun") ~= nil)

	if wantMinimap or wantCompartment then
		if Minimap then
			local db = EnsureMinimapDB()
			db.hide = not wantMinimap
			db.showInCompartment = wantCompartment and true or nil
			if not isIconRegistered then
				local regObj = (wantLDB and existingLDB) or BuildLauncherSpec()
				LDBIcon:Register("oUF_Brun", regObj, db)
			end
			StyleMinimapButton(LDBIcon.GetMinimapButton and LDBIcon:GetMinimapButton("oUF_Brun"))
			if wantMinimap then
				LDBIcon:Show("oUF_Brun")
			else
				LDBIcon:Hide("oUF_Brun")
			end
			if compartmentAvail then
				if wantCompartment then
					LDBIcon:AddButtonToCompartment("oUF_Brun")
				else
					LDBIcon:RemoveButtonFromCompartment("oUF_Brun")
				end
			end
		end
	elseif isIconRegistered then
		local db = EnsureMinimapDB()
		db.hide = true
		db.showInCompartment = nil
		LDBIcon:Hide("oUF_Brun")
		if compartmentAvail and LDBIcon.RemoveButtonFromCompartment then
			LDBIcon:RemoveButtonFromCompartment("oUF_Brun")
		end
	end

	return needsReload
end

function ns.SetMinimapButtonShown(shown)
	ns.GetOptionsDB().showMinimapIcon = shown and true or false
	return ns.UpdateLauncherDisplay()
end

function ns.CreateMinimapButton()
	launcherInitialized = true
	return ns.UpdateLauncherDisplay()
end

SLASH_OUFBRUN1 = "/brun"
SLASH_OUFBRUN2 = "/oufbrun"
SlashCmdList["OUFBRUN"] = function(msg)
	msg = (msg or ""):lower():match("^%s*(.-)%s*$")
	if msg == "move" or msg == "unlock" or msg == "lock" then
		if ns.ToggleMovers then
			ns.ToggleMovers()
		end
	elseif msg == "test" then
		if ns.ToggleTestFrames then
			ns.ToggleTestFrames()
		end
	else
		ns.ToggleConfigGUI()
	end
end
