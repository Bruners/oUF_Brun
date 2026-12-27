--[[-------------------------------------------------------------------------
  Copyright (c) Lasse G. Brun. All rights reserved.
  Licensed under the MIT License. See LICENSE in the project root.
---------------------------------------------------------------------------]]

local addonName, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "oUF_Brun requires oUF to be loaded.")

local issecretvalue = _G.issecretvalue or function() return false end
local nop = _G.nop or function() end
local SMOOTH_EASE = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
local SMOOTH_NONE = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate
local function GetSmoothInterpolation()
	return (not ns.GetSmoothBars or ns.GetSmoothBars()) and SMOOTH_EASE or SMOOTH_NONE
end
local smoothInterpolation = GetSmoothInterpolation()
local playerClass = UnitClassBase("player")
local isMaxLevel = (UnitLevel("player") == GetMaxLevelForPlayerExpansion())

local oUF_Brun = {
	-- { point, frame, relativePoint, x, y }
	Player = { "RIGHT", UIParent, "CENTER", -98, -340 },
	Target = { "LEFT", UIParent, "CENTER", 98, -340 },
	Pet = { "RIGHT", "oUF_player", "LEFT", -25, 0 },
	Focus = { "TOP", UIParent, "TOP", 250, -30 },
	FocusTarget = { "LEFT", "oUF_Focus", "RIGHT", 8, 0 },
	ToT = { "LEFT", "oUF_player", "RIGHT", 14, 5 },
	ToToT = { "LEFT", "oUF_player", "RIGHT", 14, -28 },
	Party = { "TOPLEFT", UIParent, "TOPLEFT", 20, -50 },
	Raid = { "TOPLEFT", UIParent, "TOPLEFT", 20, -410 },
	Boss = { "RIGHT", UIParent, "RIGHT", -50, 150 },
	Arena = { "RIGHT", UIParent, "RIGHT", -50, 150 },
	Runeframe = { "TOPLEFT", "oUF_player", "BOTTOMLEFT", 0, -20 },
	Swing = { "CENTER", UIParent, "CENTER", 0, -295 },
}

local oUFRuneBar = false				-- Enable/Disable the rune bar delivered by oUF.
local removeBuffs = false				-- Enable/Disable blizzard default buff frame.
local hideSelfInfo = true				-- Enable/Disable name and level info on playerframe when at max level.
local hidePartyInRaid = false			-- Enable/Disable party frames in raid.
local enableHealthPrediction = true		-- Enable/Disable incoming heal and absorb shields on health bars.
local enableThreatHighlight = true		-- Enable/Disable backdrop aggro highlight on threat.
local desaturateOtherDebuffs = true		-- Desaturate non-player debuffs on Target/Boss and sort player debuffs first.
local firstNameOnly = false				-- Show only first name (hide WoW Forever surname) on all player unit frames.
local shortRaceNames = true				-- Shorten compound Forever race names (e.g. "Windshaper Skyborne" -> "Skyborne").
local enableFader = true				-- Fade out Player and Pet frames when out of combat with no target.
local fadeOutAlpha = 0.35				-- Alpha value for faded Player/Pet frames when idle.
local showBossFrames = true				-- Spawn Boss1..MAX_BOSS_FRAMES frames.
local showTargetTarget = true			-- Spawn Target of Target (ToT) frame.
local showTargetTargetTarget = true		-- Spawn Target of Target's Target (ToToT) frame.
local enableTotemBar = true				-- Style and anchor clickable TotemFrame icons above Player/Pet.
local enableSwingBar = true				-- Show player melee/ranged swing timer bars.
local enableClassPower = true			-- Show player ClassPower (Combo Points, Holy Power, etc.) & Monk Stagger bars.
local useComboDots = false				-- Use classic combo point dots instead of segmented bar on Target.
local hideCompactRaidManager = true		-- Auto-fade the collapsed Blizzard Raid Manager tab until mouseover.
local highlightExpiringAuras = true		-- Highlight aura timer numbers in yellow/red when expiring (<=10s / <=5s).
local highlightDispellableDebuffs = true	-- Highlight and prioritize debuffs the player's class can dispel.
local showRaidFrames = true				-- Spawn 8-group compact raid grid inside raid groups.
local enableClickCast = false			-- Enable HealKit-style click-casting (M1/M2 heal, M3 dispel) on Party & Raid frames.
local showPortraits = false				-- Show portrait frames beside Player and Target.
local use2DPortraits = false			-- Use 2D portrait textures instead of 3D models when portraits are enabled.
local healthColorMode = "class"			-- Health bar color mode: "class", "blizzard" (green), or "custom".
local healthColorPlayerOnly = false		-- Keep default class colors on other units when Player uses Blizzard/Custom.
local threatStyle = "backdrop"			-- Aggro indicator style: "backdrop", "glow", "tint", "badge", or "both".
local showTargetThreat = false			-- Show live threat % bar above the Target frame.
local targetThreatRawPct = false		-- Show raw pull threshold threat % (110% / 130%) instead of scaled 100%.

ns.firstNameOnly = firstNameOnly
ns.shortRaceNames = shortRaceNames

local FONT_SIZE = 14					-- Largest font on frames (most frames)
local SMALL_FONT_SIZE = 12				-- Smallest font on frames (target's target)

local FONT = ns.GetFontPath and ns.GetFontPath() or ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf"
local TEXTURE = ns.GetStatusBarTexture and ns.GetStatusBarTexture() or ns.DEFAULT_TEXTURE or "Interface\\AddOns\\oUF_Brun\\textures\\Statusbar.tga"
local BORDER_TEXTURE = "Interface\\AddOns\\oUF_Brun\\textures\\border.tga"
local GLOSS_TEXTURE = "Interface\\AddOns\\oUF_Brun\\textures\\gloss.tga"
local HIGHLIGHT = "Interface\\QuestFrame\\UI-QuestTitleHighlight"
local COMBO = "Interface\\AddOns\\oUF_Brun\\textures\\pb4combo.tga"

local height, width = 35, 252			-- Default frame height and width used by several frames.

local layout = {
	playerShowBuffs = true,
	playerShowDebuffs = true,
	playerBuffsSize = 23,
	playerDebuffSize = 23,
	playerBuffSpacing = 2,
	playerDebuffSpacing = 2,
	playerCastBar = true,

	targetShowBuffs = true,
	targetShowDebuffs = true,
	targetBuffSize = 23,
	targetDebuffSize = 23,
	targetBuffSpacing = 2,
	targetDebuffSpacing = 2,
	targetCastBar = true,

	targetTargetHeight = height - 10,
	targetTargetWidth = width - 85,

	petHeight = 15,
	petWidth = 152,
	petShowAura = true,
	petCastBar = true,

	focusHeight = 30,
	focusWidth = 200,
	focusShowBuffs = true,
	focusShowDebuffs = true,
	focusBuffSize = 20,
	focusDebuffSize = 20,
	focusBuffSpacing = 2,
	focusDebuffSpacing = 2,
	focusCastBar = true,

	partyHeight = height,
	partyWidth = width - 46,
	partyShowBuffs = true,
	partyShowDebuffs = true,
	partyBuffSize = 19,
	partyDebuffSize = 19,
	partyBuffSpacing = 2,
	partyDebuffSpacing = 2,

	partyPetAndTargetHeight = 15,
	partyPetAndTargetWidth = 95,

	raidWidth = 85,
	raidHeight = 24,
}
local RAID_FONT_SIZE = 10

local MODULEGAP = 0
local EXPREPBARGAP = 21
local backdrop = {
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	tile = true,
	insets = { left = -2, right = -2, top = -2, bottom = -2 },
}

local function ApplyBackdropBorderSize(size)
	size = (size == 1 or size == 2 or size == 3) and size or 2
	backdrop.insets.left = -size
	backdrop.insets.right = -size
	backdrop.insets.top = -size
	backdrop.insets.bottom = -size
	local tracked = ns.GetTrackedBackdrops and ns.GetTrackedBackdrops()
	if tracked then
		for frame in pairs(tracked) do
			if not (ns.IsObjectForbidden and ns.IsObjectForbidden(frame)) and frame.SetBackdrop then
				frame:SetBackdrop(backdrop)
				frame:SetBackdropColor(0, 0, 0, 0.9)
			end
		end
	end
end

-- Mixin BackdropTemplate dynamically because WoW decoupled SetBackdrop from native Frame/StatusBar widgets.
local function ApplyBackdrop(frame)
	local bSize = ns.GetBorderSize and ns.GetBorderSize() or 2
	backdrop.insets.left = -bSize
	backdrop.insets.right = -bSize
	backdrop.insets.top = -bSize
	backdrop.insets.bottom = -bSize
	if not frame.SetBackdrop and BackdropTemplateMixin then
		Mixin(frame, BackdropTemplateMixin)
		if frame.OnBackdropLoaded then
			frame:OnBackdropLoaded()
		end
	end
	if frame.SetBackdrop then
		frame:SetBackdrop(backdrop)
		frame:SetBackdropColor(0, 0, 0, 0.9)
		if ns.TrackBackdropFrame then
			ns.TrackBackdropFrame(frame)
		end
	end
end

oUF.colors.power.MANA:SetRGB(48 / 255, 113 / 255, 191 / 255)
oUF.colors.power.RAGE:SetRGB(226 / 255, 45 / 255, 75 / 255)
oUF.colors.power.FOCUS:SetRGB(1, 210 / 255, 0)
oUF.colors.power.ENERGY:SetRGB(1, 220 / 255, 25 / 255)
oUF.colors.power.RUNIC_POWER:SetRGB(48 / 255, 113 / 255, 191 / 255)
oUF.colors.tapped:SetRGB(0.55, 0.57, 0.61)
oUF.colors.disconnected:SetRGB(0.7, 0.7, 0.7)

local DEFAULT_CLASS_COLORS = {}
if oUF.colors and oUF.colors.class then
	for token, colorObj in pairs(oUF.colors.class) do
		if type(colorObj) == "table" then
			if colorObj.GetRGB then
				local r, g, b = colorObj:GetRGB()
				DEFAULT_CLASS_COLORS[token] = { r, g, b }
			elseif colorObj[1] then
				DEFAULT_CLASS_COLORS[token] = { colorObj[1], colorObj[2], colorObj[3] }
			elseif colorObj.r then
				DEFAULT_CLASS_COLORS[token] = { colorObj.r, colorObj.g, colorObj.b }
			end
		end
	end
end

function ns.GetDefaultClassColor(classToken)
	local def = classToken and DEFAULT_CLASS_COLORS[classToken]
	if def then
		return def[1], def[2], def[3]
	end
	local raidClr = classToken and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classToken]
	if raidClr then
		return raidClr.r, raidClr.g, raidClr.b
	end
	return 0.5, 0.5, 0.5
end

if removeBuffs then
	if BuffFrame then
		BuffFrame:UnregisterAllEvents()
		BuffFrame:Hide()
	end
	if TemporaryEnchantFrame then
		TemporaryEnchantFrame:UnregisterAllEvents()
		TemporaryEnchantFrame:Hide()
	end
end

--===================================================--
-- C++ Duration & Time Formatters
--===================================================--

local auraDurationFormatter
if C_StringUtil and C_StringUtil.CreateNumericRuleFormatter then
	local roundUp = (Enum.NumericRuleFormatRounding and Enum.NumericRuleFormatRounding.Up) or 1
	local roundDown = (Enum.NumericRuleFormatRounding and Enum.NumericRuleFormatRounding.Down) or 2
	auraDurationFormatter = C_StringUtil.CreateNumericRuleFormatter()
	auraDurationFormatter:SetBreakpoints({
		{ threshold = 0, step = 1, rounding = roundUp, max = 59, format = "%d" },
		{ threshold = 60, format = "%d:%02d", components = {
			{ div = 60, step = 1, rounding = roundDown },
			{ mod = 60, step = 1, rounding = roundDown },
		}},
		{ threshold = 300, format = "%dm", components = {{ div = 60, step = 1, rounding = roundUp }} },
		{ threshold = 3600, format = "%dh", components = {{ div = 3600, step = 1, rounding = roundUp }} },
		{ threshold = 86400, format = "%dd", components = {{ div = 86400, step = 1, rounding = roundUp }} },
	})
end

local castTimeFormatter
if C_StringUtil and C_StringUtil.CreateNumericRuleFormatter then
	castTimeFormatter = C_StringUtil.CreateNumericRuleFormatter()
	castTimeFormatter:SetBreakpoints({ { threshold = 0, format = "%.1f" } })
end

local auraDurationColors
if C_CurveUtil and C_CurveUtil.CreateColorCurve then
	local curve = C_CurveUtil.CreateColorCurve()
	if Enum.LuaCurveType and Enum.LuaCurveType.Step then
		curve:SetType(Enum.LuaCurveType.Step)
	end
	curve:AddPoint(0, CreateColor(1, 0.25, 0.25))     -- <= 5s: Red
	curve:AddPoint(5.001, CreateColor(1, 0.88, 0.15)) -- 5-10s: Yellow
	curve:AddPoint(10.001, CreateColor(1, 1, 1))      -- >10s: White

	local prop = (Enum.DurationTextBindingProperty and Enum.DurationTextBindingProperty.RemainingDuration) or 0
	auraDurationColors = {
		curve = curve,
		property = prop,
	}
end

-- Resolve the unit token from oUF 14's self.__unit before invoking GameTooltip:SetUnit.
local function UnitFrameOnEnter(self)
	local unit = self.__unit or self:GetAttribute("unit")
	if not unit or not UnitExists(unit) then return end
	if ns.OnClickCastFrameEnter then
		ns.OnClickCastFrameEnter(self)
	end
	GameTooltip_SetDefaultAnchor(GameTooltip, self)
	GameTooltip:SetUnit(unit)
	if ns.PostClickCastUnitTooltip then
		ns.PostClickCastUnitTooltip(GameTooltip, self)
	end
end

local function UnitFrameOnLeave(self)
	if ns.OnClickCastFrameLeave then
		ns.OnClickCastFrameLeave(self)
	end
	GameTooltip:FadeOut()
end

-- Sync background texture tint with the parent Health/Power statusbar color.
local function PostUpdateBarColor(element, unitOrColor, color, altR, altG, altB)
	if healthColorPlayerOnly and healthColorMode == "custom" and element.__owner and element == element.__owner.Health and element.__owner.__unit == "player" then
		local classDB = ns.GetClassColorsDB and ns.GetClassColorsDB()
		local c = classDB and playerClass and classDB[playerClass]
		if type(c) == "table" and (c.r or c[1]) then
			local r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
			element:SetStatusBarColor(r, g, b)
			if element.bg then
				element.bg:SetVertexColor(r, g, b)
			end
			return
		end
	end
	local bg = element.bg
	if not bg then return end
	if type(unitOrColor) == "table" and unitOrColor.GetRGB then
		color = unitOrColor
	end
	if color then
		bg:SetVertexColor(color:GetRGB())
	elseif altB then
		bg:SetVertexColor(altR, altG, altB)
	end
end

local function UpdateTargetComboPoints(self, event, _, powerType)
	if (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT" or event == "UNIT_MAXPOWER") and powerType ~= "COMBO_POINTS" then
		return
	end

	local unit = (UnitHasVehicleUI and UnitHasVehicleUI("player")) and "vehicle" or "player"
	local cp = 0
	if UnitExists("target") then
		if GetComboPoints then
			cp = GetComboPoints(unit, "target") or 0
		else
			cp = (Enum.PowerType and Enum.PowerType.ComboPoints and UnitPower(unit, Enum.PowerType.ComboPoints)) or 0
		end
	end
	if issecretvalue(cp) then
		cp = 0
	end

	local cpoints = self.CPoints
	if cpoints then
		for i = 1, 5 do
			cpoints[i]:SetShown(i <= cp)
		end
		return
	end

	local comboBar = self.ComboPowerBar
	if not comboBar then return end

	local maxCP = Enum.PowerType and Enum.PowerType.ComboPoints and UnitPowerMax(unit, Enum.PowerType.ComboPoints)
	if not maxCP or issecretvalue(maxCP) or maxCP <= 0 then
		maxCP = 5
	end
	maxCP = math.min(maxCP, 10)

	local powerTypeId = Enum.PowerType and Enum.PowerType.Energy
	local isCatOrRogue = (playerClass == "ROGUE") or (powerTypeId and UnitPowerType(unit) == powerTypeId) or (cp > 0)
	local shouldShow = UnitExists("target") and maxCP > 0 and (cp > 0 or UnitCanAttack("player", "target")) and isCatOrRogue

	comboBar:SetShown(shouldShow)

	if shouldShow then
		local bars = comboBar.bars
		local cpGap = 2
		if comboBar._sizedMax ~= maxCP then
			comboBar._sizedMax = maxCP
			local targetW = (comboBar:GetWidth() and comboBar:GetWidth() > 0) and comboBar:GetWidth() or (ns.GetSize and ns.GetSize("targetWidth") or width)
			local barWidth = (targetW - (maxCP - 1) * cpGap) / maxCP
			for i = 1, 10 do
				bars[i]:SetWidth(barWidth)
			end
		end

		for i = 1, 10 do
			local bar = bars[i]
			bar:SetShown(i <= maxCP)
			bar:SetValue(i <= cp and 1 or 0)
			if bar.ChargeOverlay then
				bar.ChargeOverlay:Hide()
			end
		end

		if GetUnitChargedPowerPoints then
			local charged = GetUnitChargedPowerPoints(unit)
			if not issecretvalue(charged) and type(charged) == "table" then
				for _, chargedIndex in ipairs(charged) do
					if chargedIndex and not issecretvalue(chargedIndex) and bars[chargedIndex] and bars[chargedIndex].ChargeOverlay then
						bars[chargedIndex].ChargeOverlay:Show()
					end
				end
			end
		end
	end

	if self.UpdateTargetBottomOffsets then
		self.UpdateTargetBottomOffsets()
	end
end

--===================================================--
-- Auras (CreateAuras + Player Debuff Priority)
--===================================================--

local function StyleAuraButton(element, button, options)
	local elemSize = element.size or 20
	local hideDuration = (element.showDuration == false)
	local hideCount = (element.showCount == false)
	local minTimer = elemSize <= 15 and 7 or 12
	local minCount = elemSize <= 15 and 7 or 9
	local timerSize = math.max(minTimer, math.floor(elemSize * 0.58))
	local countSize = math.max(minCount, math.floor(elemSize * 0.45))

	if button.Icon then
		button.Icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		if options and options.desaturateIcon then
			button.Icon:SetDesaturated(true)
		end
	end

	local activeFont = ns.FONT or FONT
	local fontFlags = ns.GetFontFlags and ns.GetFontFlags() or "OUTLINE"
	local fontOffset = ns.GetFontSizeOffset and ns.GetFontSizeOffset() or 0

	if button.Cooldown then
		button.Cooldown:SetReverse(true)
		if hideDuration or (auraDurationFormatter and button.Time) then
			button.Cooldown:SetHideCountdownNumbers(true)
		else
			for i = 1, button.Cooldown:GetNumRegions() do
				local region = select(i, button.Cooldown:GetRegions())
				if region and region.IsObjectType and region:IsObjectType("FontString") then
					local sz = math.max(7, timerSize + fontOffset)
					if not region:SetFont(activeFont, sz, fontFlags) then
						region:SetFont(ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf", sz, fontFlags)
					end
					if ns.TrackFontString then ns.TrackFontString(region, timerSize) end
				end
			end
		end
	end

	if button.Time then
		if hideDuration then
			button.Time:Hide()
		else
			button.Time:SetShadowOffset(1.5, -1.5)
			button.Time:SetShadowColor(0, 0, 0, 1)
			local sz = math.max(7, timerSize + fontOffset)
			if not button.Time:SetFont(activeFont, sz, fontFlags) then
				button.Time:SetFont(ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf", sz, fontFlags)
			end
			if ns.TrackFontString then ns.TrackFontString(button.Time, timerSize) end
			button.Time:ClearAllPoints()
			button.Time:SetPoint("CENTER", button, "CENTER", 0, 0)
			button.Time:SetTextColor(1, 1, 1)
			if button.Time.SetDrawLayer then
				button.Time:SetDrawLayer("OVERLAY", 7)
			end
		end
	end

	if button.Count then
		if hideCount then
			button.Count:Hide()
		else
			button.Count:SetShadowOffset(1, -1)
			button.Count:SetShadowColor(0, 0, 0, 1)
			local sz = math.max(7, countSize + fontOffset)
			if not button.Count:SetFont(activeFont, sz, fontFlags) then
				button.Count:SetFont(ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf", sz, fontFlags)
			end
			if ns.TrackFontString then ns.TrackFontString(button.Count, countSize) end
			button.Count:ClearAllPoints()
			button.Count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, -1)
			if button.Count.SetDrawLayer then
				button.Count:SetDrawLayer("OVERLAY", 7)
			end
		end
	end

	local bInset = elemSize <= 12 and 1 or 2.5
	local overlay = button:CreateTexture(nil, "OVERLAY", nil, 1)
	overlay:SetPoint("TOPLEFT", -bInset, bInset)
	overlay:SetPoint("BOTTOMRIGHT", bInset, -bInset)
	overlay:SetTexture(BORDER_TEXTURE)
	overlay:SetVertexColor(0.31, 0.45, 0.63)
	overlay:SetBlendMode("BLEND")
	button.ButtonOverlay = overlay

	local gInset = elemSize <= 12 and 1.5 or 3
	local gloss = button:CreateTexture(nil, "OVERLAY", nil, 2)
	gloss:SetPoint("TOPLEFT", -gInset, gInset)
	gloss:SetPoint("BOTTOMRIGHT", gInset, -gInset)
	gloss:SetTexture(GLOSS_TEXTURE)
	gloss:SetVertexColor(0.84, 0.75, 0.65)
	gloss:SetBlendMode("ADD")
	button.ButtonGloss = gloss

	if options and options.highlightDispellable and button.AddDispelTypeTexture then
		local styleEnum = Enum.CustomAuraButtonDispelTypeTextureStyle
		local preserveStyle = styleEnum and styleEnum.PreserveAsset
		local iconStyle = styleEnum and styleEnum.Icon
		local colorMap = element.__owner and element.__owner.colors and element.__owner.colors.dispel

		local dispelOverlay = button:CreateTexture(nil, "OVERLAY", nil, 3)
		dispelOverlay:SetPoint("TOPLEFT", -2.5, 2.5)
		dispelOverlay:SetPoint("BOTTOMRIGHT", 2.5, -2.5)
		dispelOverlay:SetTexture(BORDER_TEXTURE)
		local overlayOk = pcall(button.AddDispelTypeTexture, button, dispelOverlay, {
			style = preserveStyle,
			showWhenHarmful = true,
			customDispelColorMap = colorMap,
		})
		if not overlayOk then
			overlayOk = pcall(button.AddDispelTypeTexture, button, dispelOverlay, {
				style = preserveStyle,
				showWhenHarmful = true,
			})
		end
		if overlayOk then
			button.DispelOverlay = dispelOverlay
		else
			dispelOverlay:Hide()
		end

		local badgeSize = math.max(10, math.floor(elemSize * 0.55))
		local dispelIndicator = button:CreateTexture(nil, "OVERLAY", nil, 7)
		dispelIndicator:SetPoint("CENTER", button, "TOPRIGHT")
		dispelIndicator:SetSize(badgeSize, badgeSize)
		if pcall(button.AddDispelTypeTexture, button, dispelIndicator, {
			style = iconStyle,
			showWhenHarmful = true,
		}) then
			button.DispelIndicator = dispelIndicator
		else
			dispelIndicator:Hide()
		end

		local dispelGlow = button:CreateTexture(nil, "OVERLAY", nil, 5)
		dispelGlow:SetBlendMode("ADD")
		dispelGlow:Hide()
		local glowOk = pcall(button.AddDispelTypeTexture, button, dispelGlow, {
			style = preserveStyle,
			showWhenHarmful = true,
			customDispelColorMap = colorMap,
		})
		if not glowOk then
			glowOk = pcall(button.AddDispelTypeTexture, button, dispelGlow, {
				style = preserveStyle,
				showWhenHarmful = true,
			})
		end
		if glowOk then
			button.DispelGlowTex = dispelGlow
			button._brunDispelCxxManaged = true
			if ns.TrackDispelAuraButton then
				ns.TrackDispelAuraButton(button, elemSize)
			end
		end
	end
end

local testModeActive = false
local ApplyTestDebuffs
local ApplyPartyDebuffPosition

-- Create an oUF 14 intrinsic AuraContainer with the requested filter and layout geometry.
local function CreateAuraWidget(self, filter, frameWidth, iconSize, spacing, growthX, growthY, extraOpts)
	local initialAnchor = (growthY == "UP" and "BOTTOM" or "TOP") .. (growthX == "LEFT" and "RIGHT" or "LEFT")
	local createAuras = self.CreateAurasElement or self.CreateAuras
	local element = createAuras(self, {
		initialAnchor = initialAnchor,
		growthX = growthX,
		growthY = growthY,
		layoutLimit = frameWidth,
	})
	element:SetSize(frameWidth, iconSize)
	element.size = iconSize
	element.maxFrameCount = (extraOpts and extraOpts.maxFrameCount) or math.floor(frameWidth / iconSize + 0.5)
	element.elementSpacing = spacing
	element.lineSpacing = spacing
	element.groupSpacing = spacing
	element.groupLineSpacing = spacing
	element.forceNewLine = false
	element.showCount = not (extraOpts and extraOpts.showCount == false)
	element.showDuration = not (extraOpts and extraOpts.showDuration == false)
	if extraOpts then
		if extraOpts.disableMouse then
			element.disableMouse = true
			if element.EnableMouse then
				element:EnableMouse(false)
			end
		end
		if extraOpts.frameLevel then
			element:SetFrameLevel(extraOpts.frameLevel)
		end
	end
	if element.showDuration then
		if auraDurationFormatter then
			element.durationFormatter = auraDurationFormatter
		end
		if highlightExpiringAuras and auraDurationColors then
			element.durationColors = auraDurationColors
		end
	end
	if filter == "HELPFUL" then
		element.cancelButton = "RightButtonUp"
		element.showStealableBorder = true
	end
	element.PostCreateButton = StyleAuraButton

	if filter == "BOTH" then
		element:AddGroup("HELPFUL")
		if highlightDispellableDebuffs then
			element:AddGroup("HARMFUL|RAID", {
				highlightDispellable = true,
			})
			element:AddGroup("HARMFUL|!RAID")
		else
			element:AddGroup("HARMFUL")
		end
	elseif filter == "HARMFUL" and highlightDispellableDebuffs then
		element:AddGroup("HARMFUL|RAID", {
			highlightDispellable = true,
		})
		element:AddGroup("HARMFUL|!RAID")
	elseif filter == "HARMFUL|RAID" then
		element:AddGroup("HARMFUL|RAID", {
			highlightDispellable = true,
		})
	elseif filter == "TARGET_DEBUFFS" then
		element:AddGroup("HARMFUL|PLAYER")
		element:AddGroup("HARMFUL|!PLAYER", {
			desaturateIcon = desaturateOtherDebuffs,
		})
	else
		element:AddGroup(filter)
	end

	return element
end

local DISPEL_BORDER_COLORS = {
	Magic = { 0.2, 0.6, 1.0 },
	Curse = { 0.6, 0.0, 1.0 },
	Disease = { 0.6, 0.4, 0.0 },
	Poison = { 0.0, 0.6, 0.0 },
}

local TEST_DEBUFF_SAMPLES = {
	{ spellID = 589, fallback = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", dispelType = "Magic", timerText = "4", timerSecs = 4, stacks = nil, isOther = false },
	{ spellID = 2823, fallback = "Interface\\Icons\\Spell_Nature_CorrosiveBreath", dispelType = "Poison", timerText = "9", timerSecs = 9, stacks = 3, isOther = false },
	{ spellID = 980, fallback = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", dispelType = "Curse", timerText = "18", timerSecs = 18, stacks = nil, isOther = false },
	{ spellID = 55078, fallback = "Interface\\Icons\\Spell_Nature_NullifyDisease", dispelType = "Disease", timerText = "42", timerSecs = 42, stacks = 2, isOther = false },
	{ spellID = 772, fallback = "Interface\\Icons\\Ability_Gouge", dispelType = nil, timerText = "14", timerSecs = 14, stacks = nil, isOther = true },
}

local function ResolveTestIcon(spellID, fallbackPath)
	if C_Spell and C_Spell.GetSpellTexture then
		local tex = C_Spell.GetSpellTexture(spellID)
		if tex then return tex end
	elseif GetSpellTexture then
		local tex = GetSpellTexture(spellID)
		if tex then return tex end
	end
	return fallbackPath
end

local function RenderTestDebuffIcons(container, count, opts)
	if not container then return end
	if not testModeActive or not count or count <= 0 then
		if container._testDebuffOverlay then
			if ns.StopDispelButtonGlow and container._testDebuffOverlay.icons then
				for _, ic in ipairs(container._testDebuffOverlay.icons) do
					ns.StopDispelButtonGlow(ic)
				end
			end
			container._testDebuffOverlay:Hide()
		end
		return
	end

	local overlay = container._testDebuffOverlay
	if not overlay then
		overlay = CreateFrame("Frame", nil, container)
		overlay:SetAllPoints(container)
		overlay:SetFrameLevel(container:GetFrameLevel() + 5)
		overlay.icons = {}
		container._testDebuffOverlay = overlay
	end

	local iconSize = (opts and opts.size) or container.size or 19
	local spacing = (opts and opts.spacing) or container.elementSpacing or 2
	local growthX = (opts and opts.growthX) or "LEFT"
	local centered = opts and opts.centered
	local totalW = count * iconSize + (count - 1) * spacing
	local isTarget = opts and opts.isTarget
	local compact = (iconSize <= 15)

	local fontPath = ns.GetFontPath and ns.GetFontPath() or FONT
	local fontFlags = ns.GetFontFlags and ns.GetFontFlags() or "OUTLINE"
	local fontOffset = ns.GetFontSizeOffset and ns.GetFontSizeOffset() or 0
	local timerBase = math.max(8, math.floor(iconSize * 0.5))
	local countBase = math.max(8, math.floor(iconSize * 0.42))

	for i = 1, count do
		local sample = TEST_DEBUFF_SAMPLES[((i - 1) % #TEST_DEBUFF_SAMPLES) + 1]
		local btn = overlay.icons[i]
		if not btn then
			btn = CreateFrame("Frame", nil, overlay)

			local ic = btn:CreateTexture(nil, "ARTWORK")
			ic:SetAllPoints(btn)
			ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			btn.Icon = ic

			local ov = btn:CreateTexture(nil, "OVERLAY", nil, 1)
			ov:SetPoint("TOPLEFT", -2.5, 2.5)
			ov:SetPoint("BOTTOMRIGHT", 2.5, -2.5)
			ov:SetTexture(BORDER_TEXTURE)
			ov:SetBlendMode("BLEND")
			btn.ButtonOverlay = ov

			local gl = btn:CreateTexture(nil, "OVERLAY", nil, 2)
			gl:SetPoint("TOPLEFT", -3, 3)
			gl:SetPoint("BOTTOMRIGHT", 3, -3)
			gl:SetTexture(GLOSS_TEXTURE)
			gl:SetVertexColor(0.84, 0.75, 0.65)
			gl:SetBlendMode("ADD")
			btn.ButtonGloss = gl

			local tm = btn:CreateFontString(nil, "OVERLAY", nil, 7)
			tm:SetShadowOffset(1.5, -1.5)
			tm:SetShadowColor(0, 0, 0, 1)
			tm:SetPoint("CENTER", btn, "CENTER", 0, 0)
			if ns.TrackFontString then ns.TrackFontString(tm, timerBase) end
			btn.Time = tm

			local ct = btn:CreateFontString(nil, "OVERLAY", nil, 7)
			ct:SetShadowOffset(1, -1)
			ct:SetShadowColor(0, 0, 0, 1)
			ct:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 1, -1)
			if ns.TrackFontString then ns.TrackFontString(ct, countBase) end
			btn.Count = ct

			overlay.icons[i] = btn
		end

		btn:SetSize(iconSize, iconSize)
		btn:ClearAllPoints()
		local step = (i - 1) * (iconSize + spacing)
		if centered then
			local startX = -totalW / 2 + iconSize / 2
			btn:SetPoint("CENTER", overlay, "CENTER", startX + step, 0)
		elseif growthX == "RIGHT" then
			btn:SetPoint("TOPLEFT", overlay, "TOPLEFT", step, 0)
		else
			btn:SetPoint("TOPRIGHT", overlay, "TOPRIGHT", -step, 0)
		end

		btn.Icon:SetTexture(ResolveTestIcon(sample.spellID, sample.fallback))
		if btn.Icon.SetDesaturated then
			btn.Icon:SetDesaturated((isTarget and sample.isOther and desaturateOtherDebuffs) and true or false)
		end

		local dispelClr = (highlightDispellableDebuffs and sample.dispelType) and DISPEL_BORDER_COLORS[sample.dispelType] or nil
		if dispelClr then
			btn.ButtonOverlay:SetVertexColor(dispelClr[1], dispelClr[2], dispelClr[3], 1)
		else
			btn.ButtonOverlay:SetVertexColor(0.31, 0.45, 0.63, 1)
		end
		btn:Show()
		btn._brunAuraSize = iconSize
		if dispelClr and ns.ApplyDispelButtonGlow then
			ns.ApplyDispelButtonGlow(btn, dispelClr[1], dispelClr[2], dispelClr[3])
		elseif ns.StopDispelButtonGlow then
			ns.StopDispelButtonGlow(btn)
		end

		if compact then
			btn.Time:Hide()
			btn.Count:Hide()
		else
			local tSz = math.max(7, timerBase + fontOffset)
			if not btn.Time:SetFont(fontPath, tSz, fontFlags) then
				btn.Time:SetFont(ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf", tSz, fontFlags)
			end
			btn.Time:SetText(sample.timerText)
			if highlightExpiringAuras then
				if sample.timerSecs <= 5 then
					btn.Time:SetTextColor(1, 0.2, 0.2)
				elseif sample.timerSecs <= 10 then
					btn.Time:SetTextColor(1, 0.85, 0.1)
				else
					btn.Time:SetTextColor(1, 1, 1)
				end
			else
				btn.Time:SetTextColor(1, 1, 1)
			end
			btn.Time:Show()

			if sample.stacks then
				local cSz = math.max(7, countBase + fontOffset)
				if not btn.Count:SetFont(fontPath, cSz, fontFlags) then
					btn.Count:SetFont(ns.DEFAULT_FONT or "Interface\\AddOns\\oUF_Brun\\textures\\Font.ttf", cSz, fontFlags)
				end
				btn.Count:SetText(sample.stacks)
				btn.Count:Show()
			else
				btn.Count:Hide()
			end
		end

		btn:Show()
	end

	for i = count + 1, #overlay.icons do
		if ns.StopDispelButtonGlow then
			ns.StopDispelButtonGlow(overlay.icons[i])
		end
		overlay.icons[i]:Hide()
	end
	overlay:Show()
end

ApplyTestDebuffs = function()
	local auraOff = ns.GetAuraSizeOffset and ns.GetAuraSizeOffset() or 0
	local pPlayerAura = math.max(10, (ns.GetSize and ns.GetSize("playerAuraSize") or 23) + auraOff)
	local pTargetAura = math.max(10, (ns.GetSize and ns.GetSize("targetAuraSize") or 23) + auraOff)
	local pSize = math.max(10, (ns.GetSize and ns.GetSize("partyAuraSize") or 19) + auraOff)
	local pf = _G.oUF_player
	if pf and pf.PlayerDebuffs then
		RenderTestDebuffIcons(pf.PlayerDebuffs, layout.playerShowDebuffs and 3 or 0, {
			size = pPlayerAura,
			spacing = layout.playerDebuffSpacing,
			growthX = "LEFT",
		})
	end
	local tf = _G.oUF_target
	if tf and tf.TargetDebuffs then
		local tCount = (tf:IsShown() and layout.targetShowDebuffs) and 4 or 0
		RenderTestDebuffIcons(tf.TargetDebuffs, tCount, {
			size = pTargetAura,
			spacing = layout.targetDebuffSpacing,
			growthX = "RIGHT",
			isTarget = true,
		})
	end
	local petFrame = _G.oUF_Pet
	if petFrame and petFrame.PetDebuffs then
		local showPetDebuffs = (ns.GetOptionsDB().petShowDebuffs == true)
		RenderTestDebuffIcons(petFrame.PetDebuffs, (petFrame:IsShown() and showPetDebuffs) and 2 or 0, {
			size = math.max(12, layout.petHeight),
			spacing = 2,
			growthX = "RIGHT",
		})
	end
	if ApplyPartyDebuffPosition then
		ApplyPartyDebuffPosition(pSize)
	end
	local partyCounts = { 4, 2, 3, 1 }
	for i = 1, 4 do
		local pFrame = _G["oUF_Party" .. i]
		if pFrame and pFrame.PartyDebuffs then
			RenderTestDebuffIcons(pFrame.PartyDebuffs, layout.partyShowDebuffs and partyCounts[i] or 0, {
				size = pSize,
				spacing = layout.partyDebuffSpacing,
				growthX = "RIGHT",
			})
		end
	end
	local raidUnits = {
		{ name = "oUF_BrunRaid1UnitButton1", count = 2 },
		{ name = "oUF_BrunRaid2UnitButton1", count = 1 },
	}
	for _, info in ipairs(raidUnits) do
		local rf = _G[info.name]
		if rf and rf.RaidDebuffs then
			RenderTestDebuffIcons(rf.RaidDebuffs, highlightDispellableDebuffs and info.count or 0, {
				size = 14,
				spacing = 2,
				growthX = "RIGHT",
				centered = true,
			})
		end
	end
	if ns.RefreshRaidTestDummyDebuffs then
		ns.RefreshRaidTestDummyDebuffs()
	end
end

local function ApplyEdgeBackdrop(widget, backdropDef)
	if not widget.SetBackdrop and BackdropTemplateMixin then
		Mixin(widget, BackdropTemplateMixin)
		if widget.OnBackdropLoaded then widget:OnBackdropLoaded() end
	end
	if widget.SetBackdrop then
		widget:SetBackdrop(backdropDef)
	end
end

--===================================================--
-- Castbar (Interrupt Attribution, Hold & Boolean Color)
--===================================================--

local castNormalColor = CreateColor(1.0, 0.7, 0.0)
local castShieldColor = CreateColor(0.54, 0.57, 0.64)
local castFailedColor = CreateColor(0.85, 0.2, 0.2)

local function UpdateCastbarColor(element, _, _, notInterruptible)
	if element.isPlayerCastbar then
		element:SetStatusBarColor(castNormalColor:GetRGB())
	else
		local tex = element:GetStatusBarTexture()
		if tex and tex.SetVertexColorFromBoolean then
			tex:SetVertexColorFromBoolean(notInterruptible, castShieldColor, castNormalColor)
		end
		if element.ShieldOverlay then
			if notInterruptible == nil then
				element.ShieldOverlay:SetAlpha(0)
				element.ShieldOverlay:Hide()
			elseif element.ShieldOverlay.SetAlphaFromBoolean then
				element.ShieldOverlay:Show()
				element.ShieldOverlay:SetAlphaFromBoolean(notInterruptible, 1, 0)
			elseif not issecretvalue(notInterruptible) then
				element.ShieldOverlay:SetAlpha(1)
				element.ShieldOverlay:SetShown(notInterruptible == true)
			else
				element.ShieldOverlay:SetAlpha(0)
				element.ShieldOverlay:Hide()
			end
		end
		if not element.isFriendlyUnitCastbar and ns.UpdateCastbarInterruptGlow then
			ns.UpdateCastbarInterruptGlow(element, notInterruptible)
		elseif ns.StopCastbarInterruptGlow then
			ns.StopCastbarInterruptGlow(element)
		end
	end
end

local function PostCastStart(element, unit, spellID, notInterruptible)
	UpdateCastbarColor(element, unit, spellID, notInterruptible)
	if element.Time and element.Time.binding then
		element.Time.binding:SetEnabled(true)
	end
	if element.SafeZone then
		local showLatency = (unit == "player") and (not ns.GetOptionsDB or ns.GetOptionsDB().showCastbarLatency ~= false)
		element.SafeZone:SetShown(showLatency)
		if element.Latency then
			element.Latency:SetShown(showLatency)
			if showLatency then
				local _, _, homeLag, worldLag = GetNetStats()
				element.Latency:SetFormattedText("%dms", worldLag or homeLag or 0)
			end
		end
	end
end

local function PostCastFail(element)
	if ns.StopCastbarInterruptGlow then
		ns.StopCastbarInterruptGlow(element)
	end
	if element.ShieldOverlay then
		element.ShieldOverlay:SetAlpha(0)
		element.ShieldOverlay:Hide()
	end
	local tex = element:GetStatusBarTexture()
	if tex then
		tex:SetVertexColor(castFailedColor:GetRGB())
	else
		element:SetStatusBarColor(castFailedColor:GetRGB())
	end
	if element.Time and element.Time.binding then
		element.Time.binding:SetEnabled(false)
		element.Time:SetText("")
	end
	if element.Delay then
		element.Delay:SetText("")
	end
	if element.SafeZone then
		element.SafeZone:Hide()
	end
	if element.Latency then
		element.Latency:Hide()
	end
end

local function PostCastInterrupted(element, _, _, interruptedBy)
	PostCastFail(element)
	if not interruptedBy or not UnitNameFromGUID then return end

	local ok, name = pcall(UnitNameFromGUID, interruptedBy)
	if not ok or name == nil then return end

	if UnitClassFromGUID then
		local okClass, _, class = pcall(UnitClassFromGUID, interruptedBy)
		if okClass and class and not issecretvalue(class) and C_ClassColor then
			local color = C_ClassColor.GetClassColor(class)
			if color and C_ColorUtil and C_ColorUtil.WrapTextInColor then
				name = C_ColorUtil.WrapTextInColor(name, color)
			end
		end
	end

	if element.Text and SPELL_INTERRUPTED_BY then
		element.Text:SetFormattedText(SPELL_INTERRUPTED_BY, name)
	end
end

local function SetFontSafe(fs, fontPath, sz, flags)
	if ns.SetFontWithFallback then
		ns.SetFontWithFallback(fs, fontPath, sz, flags)
	elseif fs and fs.SetFont then
		fs:SetFont(fontPath, sz, flags)
	end
end

local function CreateCastbar(self, anchor, yOffset, isPlayer, cbOpts)
	local cbHeight = (cbOpts and cbOpts.height) or 14
	local cbFontSize = (cbOpts and cbOpts.fontSize) or SMALL_FONT_SIZE
	local isNP = (cbOpts and cbOpts.isNamePlate == true)

	local cb = CreateFrame("StatusBar", nil, self)
	cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yOffset)
	cb:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, yOffset)
	ApplyBackdrop(cb)
	if not isNP then
		cb:SetToplevel(true)
	end
	cb:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("castbar") or TEXTURE)
	if ns.TrackStatusBar then ns.TrackStatusBar(cb, "castbar") end
	cb:SetStatusBarColor(castNormalColor:GetRGB())
	cb:SetHeight(cbHeight)
	cb.smoothing = smoothInterpolation
	cb.timeToHold = 0.5
	cb.isPlayerCastbar = isPlayer
	local unit = self.__unit or ""
	cb.isFriendlyUnitCastbar = (isPlayer == true) or (unit == "pet") or (type(unit) == "string" and unit:match("^party") ~= nil)

	local cbsp = cb:CreateTexture(nil, "OVERLAY")
	cbsp:SetSize(10, 30)
	cbsp:SetBlendMode("ADD")
	cbsp:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
	cbsp:SetPoint("CENTER", cb:GetStatusBarTexture(), "RIGHT", 0, 0)
	cb.Spark = cbsp

	if isPlayer then
		local safezone = cb:CreateTexture(nil, "ARTWORK", nil, 2)
		safezone:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("castbar") or TEXTURE)
		if ns.TrackBarTexture then ns.TrackBarTexture(safezone, "castbar") end
		safezone:SetVertexColor(0.85, 0.15, 0.15, 0.65)
		cb.SafeZone = safezone

		local latency = cb:CreateFontString(nil, "OVERLAY")
		SetFontSafe(latency, ns.GetFontPath and ns.GetFontPath("castbar") or FONT, math.max(8, SMALL_FONT_SIZE - 3), "OUTLINE")
		if ns.TrackFontString then ns.TrackFontString(latency, math.max(8, SMALL_FONT_SIZE - 3), "castbar") end
		latency:SetPoint("BOTTOMRIGHT", safezone, "BOTTOMRIGHT", -1, 0)
		latency:SetTextColor(0.8, 0.8, 0.8, 0.85)
		cb.Latency = latency
	end

	local cbtime = cb:CreateFontString(nil, "OVERLAY")
	cbtime:SetPoint("RIGHT", -5, 1)
	cbtime:SetTextColor(1, 1, 1)
	cbtime:SetJustifyH("RIGHT")
	cbtime:SetShadowOffset(1, -1)
	SetFontSafe(cbtime, ns.GetFontPath and ns.GetFontPath("castbar") or FONT, cbFontSize, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(cbtime, cbFontSize, "castbar") end
	if C_DurationUtil and C_DurationUtil.CreateDurationTextBinding and castTimeFormatter and Enum.DurationTextBindingProperty then
		cbtime.binding = C_DurationUtil.CreateDurationTextBinding()
		if isNP then
			cbtime.binding:SetTextFormat("{}", {
				{ property = Enum.DurationTextBindingProperty.RemainingDuration, formatter = castTimeFormatter },
			})
		else
			cbtime.binding:SetTextFormat("{} / {}", {
				{ property = Enum.DurationTextBindingProperty.RemainingDuration, formatter = castTimeFormatter },
				{ property = Enum.DurationTextBindingProperty.TotalDuration, formatter = castTimeFormatter },
			})
		end
	end
	cb.Time = cbtime

	local cbdelay = cb:CreateFontString(nil, "OVERLAY")
	cbdelay:SetPoint("RIGHT", cbtime, "LEFT", -3, 0)
	cbdelay:SetTextColor(1, 0.35, 0.35)
	cbdelay:SetJustifyH("RIGHT")
	cbdelay:SetShadowOffset(1, -1)
	SetFontSafe(cbdelay, ns.GetFontPath and ns.GetFontPath("castbar") or FONT, cbFontSize, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(cbdelay, cbFontSize, "castbar") end
	cb.Delay = cbdelay

	local cbtext = cb:CreateFontString(nil, "OVERLAY")
	cbtext:SetPoint("LEFT", 4, 1)
	cbtext:SetPoint("RIGHT", cbdelay, "LEFT", -4, 0)
	cbtext:SetWordWrap(false)
	cbtext:SetTextColor(1, 1, 1)
	cbtext:SetShadowOffset(1, -1)
	cbtext:SetJustifyH("LEFT")
	SetFontSafe(cbtext, ns.GetFontPath and ns.GetFontPath("castbar") or FONT, cbFontSize, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(cbtext, cbFontSize, "castbar") end
	cb.Text = cbtext

	local iconHolder = CreateFrame("Frame", nil, cb)
	iconHolder:SetSize(cbHeight, cbHeight)
	iconHolder:SetPoint("TOPRIGHT", cb, "TOPLEFT", -4, 0)
	ApplyBackdrop(iconHolder)
	iconHolder:SetShown(not ns.GetOptionsDB or ns.GetOptionsDB().showCastbarIcon ~= false)
	cb.IconHolder = iconHolder

	local cbicon = iconHolder:CreateTexture(nil, "ARTWORK")
	cbicon:SetAllPoints(iconHolder)
	cbicon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	cb.Icon = cbicon

	if not isPlayer then
		local shieldOverlay = CreateFrame("Frame", nil, cb)
		shieldOverlay:SetAllPoints(cb)
		shieldOverlay:SetFrameLevel(cb:GetFrameLevel() + 3)
		shieldOverlay:EnableMouse(false)
		shieldOverlay:SetAlpha(0)
		shieldOverlay:Hide()

		local shieldBorder = CreateFrame("Frame", nil, shieldOverlay, BackdropTemplateMixin and "BackdropTemplate" or nil)
		shieldBorder:SetPoint("TOPLEFT", cb, "TOPLEFT", -1, 1)
		shieldBorder:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", 1, -1)
		shieldBorder:EnableMouse(false)
		ApplyEdgeBackdrop(shieldBorder, { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
		if shieldBorder.SetBackdropBorderColor then
			shieldBorder:SetBackdropBorderColor(0.84, 0.88, 0.96, 0.95)
		end

		local shieldIcon = shieldOverlay:CreateTexture(nil, "OVERLAY", nil, 7)
		shieldIcon:SetSize(13, 13)
		local atlasApplied = false
		if C_Texture and C_Texture.GetAtlasInfo then
			for _, atlas in ipairs({ "nameplates-InterruptShield", "UI-CastingBar-Small-Shield" }) do
				if C_Texture.GetAtlasInfo(atlas) then
					shieldIcon:SetAtlas(atlas, false)
					atlasApplied = true
					break
				end
			end
		end
		if not atlasApplied then
			shieldIcon:SetTexture(132362)
			shieldIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			shieldIcon:SetDesaturated(true)
			shieldIcon:SetVertexColor(0.92, 0.94, 1, 1)
		end
		if iconHolder:IsShown() then
			shieldIcon:SetPoint("CENTER", iconHolder, "BOTTOMRIGHT", 1, -1)
		else
			shieldIcon:SetPoint("RIGHT", cb, "LEFT", -3, 0)
		end
		cb.ShieldOverlay = shieldOverlay
		cb.UninterruptibleShield = shieldIcon
	end

	cb.PostCastStart = PostCastStart
	cb.PostCastInterruptible = UpdateCastbarColor
	cb.PostCastFail = PostCastFail
	cb.PostCastInterrupted = PostCastInterrupted
	cb.PostCastStop = function(el)
		if ns.StopCastbarInterruptGlow then
			ns.StopCastbarInterruptGlow(el)
		end
		if el.ShieldOverlay then
			el.ShieldOverlay:SetAlpha(0)
			el.ShieldOverlay:Hide()
		end
	end
	cb:HookScript("OnHide", function(el)
		if ns.StopCastbarInterruptGlow then
			ns.StopCastbarInterruptGlow(el)
		end
		if el.ShieldOverlay then
			el.ShieldOverlay:SetAlpha(0)
			el.ShieldOverlay:Hide()
		end
	end)

	self.Castbar = cb
end

local function CreatePredictionBar(hp, anchorTexture, r, g, b, a, reverse)
	local bar = CreateFrame("StatusBar", nil, hp)
	bar:SetPoint("TOP")
	bar:SetPoint("BOTTOM")
	bar:SetPoint(reverse and "RIGHT" or "LEFT", anchorTexture, "RIGHT")
	bar:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
	if ns.TrackStatusBar then ns.TrackStatusBar(bar, "health") end
	bar:SetStatusBarColor(r, g, b, a)
	if reverse then
		bar:SetReverseFill(true)
	end
	return bar
end

local function CreateHealthPrediction(self)
	local hp = self.Health
	local hpTex = hp:GetStatusBarTexture()

	local myBar = CreatePredictionBar(hp, hpTex, 0.1, 0.8, 0.2, 0.5, false)
	local otherBar = CreatePredictionBar(hp, myBar:GetStatusBarTexture(), 0.1, 0.6, 0.2, 0.5, false)
	local absorbBar = CreatePredictionBar(hp, otherBar:GetStatusBarTexture(), 0.4, 0.8, 1.0, 0.55, false)
	local healAbsorbBar = CreatePredictionBar(hp, hpTex, 0.8, 0.2, 0.2, 0.6, true)

	local overAbsorb = hp:CreateTexture(nil, "OVERLAY")
	overAbsorb:SetPoint("TOP")
	overAbsorb:SetPoint("BOTTOM")
	overAbsorb:SetPoint("LEFT", hp, "RIGHT", -4, 0)
	overAbsorb:SetWidth(10)

	local overHealAbsorb = hp:CreateTexture(nil, "OVERLAY")
	overHealAbsorb:SetPoint("TOP")
	overHealAbsorb:SetPoint("BOTTOM")
	overHealAbsorb:SetPoint("RIGHT", hp, "LEFT", 4, 0)
	overHealAbsorb:SetWidth(10)

	local overHeal = hp:CreateTexture(nil, "OVERLAY")
	overHeal:SetPoint("TOP")
	overHeal:SetPoint("BOTTOM")
	overHeal:SetPoint("LEFT", hp, "RIGHT", -4, 0)
	overHeal:SetWidth(10)

	hp.HealingPlayer = myBar
	hp.HealingOther = otherBar
	hp.DamageAbsorb = absorbBar
	hp.HealAbsorb = healAbsorbBar
	hp.OverDamageAbsorbIndicator = overAbsorb
	hp.OverHealAbsorbIndicator = overHealAbsorb
	hp.OverHealIndicator = overHeal
	hp.incomingHealOverflow = 1.0

	if GetUnitTotalModifiedMaxHealthPercent then
		local tempLoss = CreateFrame("StatusBar", nil, hp)
		tempLoss:SetAllPoints(hp)
		tempLoss:SetReverseFill(true)
		tempLoss:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
		if ns.TrackStatusBar then ns.TrackStatusBar(tempLoss, "health") end
		tempLoss:SetStatusBarColor(0.6, 0.15, 0.15, 0.75)
		hp.TempLoss = tempLoss
	end
end

local function CreateCostPrediction(bar, barWidth)
	local cost = CreateFrame("StatusBar", nil, bar)
	cost:SetReverseFill(true)
	cost:SetPoint("TOP")
	cost:SetPoint("BOTTOM")
	cost:SetPoint("RIGHT", bar:GetStatusBarTexture(), "RIGHT")
	cost:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
	if ns.TrackStatusBar then ns.TrackStatusBar(cost, "power") end
	cost:SetStatusBarColor(1, 1, 1, 0.45)
	cost:SetWidth(barWidth)
	bar.CostPrediction = cost
end

local function CreatePrivateAuras(self, size, point, relFrame, relPoint, x, y, growthX)
	if not (C_UnitAuras and C_UnitAuras.AddPrivateAuraAnchor) then return end
	local pa = CreateFrame("Frame", nil, self)
	pa:SetPoint(point, relFrame, relPoint, x, y)
	pa:SetSize(size * 2 + 2, size)
	pa.size = size
	pa.spacing = 2
	pa.num = 2
	pa.growthX = growthX or "RIGHT"
	pa.initialAnchor = (pa.growthX == "LEFT") and "RIGHT" or "LEFT"
	self.PrivateAuras = pa
end

local THREAT_EDGE_BACKDROP = {
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	edgeSize = 2,
}

local THREAT_BADGE_BACKDROP = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	edgeSize = 1,
}

local function GetThreatRGB(status, color)
	if status == 3 then
		return 1, 0.15, 0.15
	elseif status == 2 then
		return 1, 0.48, 0.08
	elseif status == 1 then
		return 1, 0.85, 0.1
	elseif color and color.GetRGB then
		return color:GetRGB()
	end
	return 1, 0.15, 0.15
end

local THREAT_GLOW_RING_BACKDROP = {
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	edgeSize = 1,
}

local function EnsureThreatBorder(frame)
	if frame.ThreatBorder then return frame.ThreatBorder end
	local border = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	border:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 2)
	border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 2, -2)
	border:SetFrameLevel(math.max(0, frame:GetFrameLevel() + 1))
	ApplyEdgeBackdrop(border, THREAT_EDGE_BACKDROP)
	border:Hide()
	frame.ThreatBorder = border
	return border
end

local function EnsureThreatGlow(frame)
	if frame.ThreatGlow then return frame.ThreatGlow end
	local glow = CreateFrame("Frame", nil, frame)
	glow:SetAllPoints(frame)
	glow:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))

	local isCompact = (frame:GetHeight() <= 26)
	local specs = isCompact
		and { { 3, 0.72 }, { 4, 0.42 }, { 5, 0.18 } }
		or { { 3, 0.72 }, { 4, 0.48 }, { 5, 0.28 }, { 6, 0.15 }, { 7, 0.07 } }

	local rings = {}
	for i, spec in ipairs(specs) do
		local outset, alpha = spec[1], spec[2]
		local ring = CreateFrame("Frame", nil, glow, BackdropTemplateMixin and "BackdropTemplate" or nil)
		ring:SetPoint("TOPLEFT", frame, "TOPLEFT", -outset, outset)
		ring:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", outset, -outset)
		ring:SetFrameLevel(glow:GetFrameLevel())
		ApplyEdgeBackdrop(ring, THREAT_GLOW_RING_BACKDROP)
		ring._alpha = alpha
		rings[i] = ring
	end

	glow.rings = rings
	function glow:SetGlowColor(r, g, b)
		for _, ring in ipairs(self.rings) do
			if ring.SetBackdropBorderColor then
				ring:SetBackdropBorderColor(r, g, b, ring._alpha)
			end
		end
	end

	glow:Hide()
	frame.ThreatGlow = glow
	return glow
end

local function EnsureThreatBadge(frame)
	if frame.ThreatBadge then return frame.ThreatBadge end
	local compact = (frame:GetHeight() <= 26)
	local unit = frame.__unit or (frame.GetAttribute and frame:GetAttribute("unit")) or ""
	local frameName = frame.GetName and frame:GetName() or ""
	local isParty = (type(unit) == "string" and unit:match("^party") ~= nil) or (frameName:match("^oUF_Party%d+$") ~= nil)

	local badge = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	badge:SetFrameLevel(frame:GetFrameLevel() + 6)
	if not badge.SetBackdrop and BackdropTemplateMixin then
		Mixin(badge, BackdropTemplateMixin)
		if badge.OnBackdropLoaded then badge:OnBackdropLoaded() end
	end
	if badge.SetBackdrop then
		badge:SetBackdrop(THREAT_BADGE_BACKDROP)
		badge:SetBackdropColor(compact and 0.08 or 0.06, compact and 0.08 or 0.06, compact and 0.1 or 0.08, compact and 0.95 or 0.92)
	end

	local txt = badge:CreateFontString(nil, "OVERLAY")
	txt:SetFont(FONT, 9, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(txt, 9) end
	txt:SetPoint("CENTER", 0, 0)
	if compact then
		badge:SetSize(10, 10)
		badge:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 1, 1)
		txt:SetText("!")
	else
		badge:SetSize(44, 13)
		if isParty then
			badge:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 4)
		else
			badge:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 4)
		end
		txt:SetText("AGGRO")
	end

	badge.compact = compact
	badge.isParty = isParty
	badge.text = txt
	badge:Hide()
	frame.ThreatBadge = badge
	return badge
end

local TEST_THREAT_STATUS_BY_FRAME = {
	oUF_player = 3,
	oUF_Party1 = 3,
	oUF_PartyPet1 = 3,
	oUF_PartyPet2 = 2,
	oUF_PartyPet3 = 1,
	oUF_BrunRaid1UnitButton1 = 3,
	oUF_Party2 = 2,
	oUF_target = 2,
	oUF_BrunRaid2UnitButton1 = 2,
	oUF_Party3 = 1,
	oUF_BrunRaid3UnitButton1 = 1,
	oUF_Party4 = 0,
}

local function GetTestThreatStatus(frame)
	if not testModeActive or not frame then return nil end
	if frame.testThreatStatus ~= nil then
		return frame.testThreatStatus
	end
	local name = frame.GetName and frame:GetName() or nil
	return name and TEST_THREAT_STATUS_BY_FRAME[name] or nil
end

local function PostUpdateThreat(element, _, status, color)
	local frame = element.__owner
	if not frame then return end

	if testModeActive then
		local testStatus = GetTestThreatStatus(frame)
		if testStatus ~= nil then
			status = testStatus
			color = nil
		end
	end

	local isPartyPet = frame._isPartyPet
	if isPartyPet == nil then
		local fn = frame.GetName and frame:GetName() or ""
		isPartyPet = (frame.__unit and frame.__unit:match("^partypet") ~= nil) or (fn:match("^oUF_PartyPet%d+$") ~= nil)
		frame._isPartyPet = isPartyPet
	end
	if isPartyPet and ns.GetOptionsDB and ns.GetOptionsDB().partyPetShowThreat ~= true then
		status = 0
	end

	local style = threatStyle or "backdrop"
	local off = not enableThreatHighlight or not status or issecretvalue(status) or status <= 0
	local effectiveStatus = off and 0 or status
	local threatBarShown = (frame.ThreatBar and frame.ThreatBar:IsShown()) and true or false
	if not color
		and frame._brunThreatEnabled == enableThreatHighlight
		and frame._brunThreatStatus == effectiveStatus
		and (off or (frame._brunThreatStyle == style and frame._brunThreatBarShown == threatBarShown)) then
		return
	end
	frame._brunThreatEnabled = enableThreatHighlight
	frame._brunThreatStatus = effectiveStatus
	frame._brunThreatStyle = style
	frame._brunThreatBarShown = threatBarShown

	if off then
		if frame.SetBackdropColor then
			frame:SetBackdropColor(0, 0, 0, 0.9)
		end
		if frame.ThreatBorder then frame.ThreatBorder:Hide() end
		if frame.ThreatGlow then frame.ThreatGlow:Hide() end
		if frame.ThreatBadge then frame.ThreatBadge:Hide() end
		if ns.StopThreatCustomGlow then ns.StopThreatCustomGlow(frame) end
		return
	end

	local r, g, b = GetThreatRGB(status, color)

	if frame.SetBackdropColor then
		if style == "tint" then
			frame:SetBackdropColor(r * 0.85, g * 0.85, b * 0.85, 0.95)
		else
			-- Keep the interior pure black for non-tint modes so bars stay clean.
			frame:SetBackdropColor(0, 0, 0, 0.9)
		end
	end

	if style == "backdrop" then
		local border = EnsureThreatBorder(frame)
		if border.SetBackdropBorderColor then
			border:SetBackdropBorderColor(r, g, b, 0.95)
		end
		border:Show()
	elseif frame.ThreatBorder then
		frame.ThreatBorder:Hide()
	end

	if style == "pixel" or style == "autocast" or style == "button" or style == "proc" or style == "pixelbadge" or style == "autocastbadge" then
		if ns.StartThreatCustomGlow then
			ns.StartThreatCustomGlow(frame, style, r, g, b)
		end
	elseif ns.StopThreatCustomGlow then
		ns.StopThreatCustomGlow(frame)
	end

	if style == "glow" or style == "both" then
		local glow = EnsureThreatGlow(frame)
		glow:SetGlowColor(r, g, b)
		glow:Show()
	elseif frame.ThreatGlow then
		frame.ThreatGlow:Hide()
	end

	if style == "badge" or style == "both" or style == "pixelbadge" or style == "autocastbadge" then
		local badge = EnsureThreatBadge(frame)
		if badge.SetBackdropBorderColor then
			badge:SetBackdropBorderColor(r, g, b, 1)
		end
		if not badge.compact then
			badge.text:SetText(status == 3 and "AGGRO" or (status == 2 and "HIGH" or "THREAT"))
			badge:ClearAllPoints()
			if frame.ThreatBar and frame.ThreatBar:IsShown() then
				badge:SetPoint("LEFT", frame.ThreatBar, "RIGHT", 5, 0)
			elseif badge.isParty then
				badge:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 4)
			else
				badge:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 4)
			end
		end
		badge.text:SetTextColor(r, g, b)
		badge:Show()
	elseif frame.ThreatBadge then
		frame.ThreatBadge:Hide()
	end
end

local targetThreatWatcher

local function UpdateTargetThreat(watcher)
	local threatBar = watcher and watcher.ThreatBar
	if not threatBar then return end

	if testModeActive then
		if not showTargetThreat or not (_G.oUF_target and _G.oUF_target:IsShown()) then
			threatBar:Hide()
			return
		end
		local pct = targetThreatRawPct and 112 or 88
		local r, g, b = 1, 0.48, 0.08
		threatBar:SetValue(math.min(100, pct))
		threatBar:SetStatusBarColor(r, g, b)
		threatBar.bg:SetVertexColor(r, g, b)
		threatBar.text:SetFormattedText("%d%%", pct)
		threatBar:Show()
		return
	end

	if not showTargetThreat or not UnitDetailedThreatSituation or not UnitExists("target") or UnitIsDeadOrGhost("target") or not UnitCanAttack("player", "target") then
		threatBar:Hide()
		return
	end

	local isTanking, status, threatPct, rawThreatPct = UnitDetailedThreatSituation("player", "target")
	if status == nil or issecretvalue(isTanking) or issecretvalue(status) or issecretvalue(threatPct) or issecretvalue(rawThreatPct) then
		threatBar:Hide()
		return
	end

	local pct = targetThreatRawPct and (rawThreatPct or threatPct) or threatPct
	if not pct or issecretvalue(pct) then
		threatBar:Hide()
		return
	end

	local rounded = math.floor(pct + 0.5)
	local r, g, b
	if status == 3 or isTanking then
		r, g, b = 0.95, 0.18, 0.18
	elseif status == 2 then
		r, g, b = 1, 0.48, 0.08
	elseif status == 1 or rounded >= 80 then
		r, g, b = 1, 0.82, 0.1
	else
		r, g, b = 0.35, 0.78, 0.38
	end

	threatBar:SetValue(math.min(100, math.max(0, pct)))
	threatBar:SetStatusBarColor(r, g, b)
	threatBar.bg:SetVertexColor(r, g, b)
	threatBar.text:SetFormattedText("%d%%", rounded)
	threatBar:Show()
end

--===================================================--
-- Target & Focus Highlights (Party / Raid)
--===================================================--

do
	local TARGET_FOCUS_EDGE_BACKDROP = { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 }
	local targetHighlightFrames = {}

	local function EnsureHighlightBorder(frame, fieldKey, levelOffset, r, g, b, a)
		local border = frame[fieldKey]
		if border then return border end
		border = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate" or nil)
		border:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
		border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
		border:EnableMouse(false)
		local hpLevel = frame.Health and frame.Health.GetFrameLevel and frame.Health:GetFrameLevel() or frame:GetFrameLevel()
		local ppLevel = frame.Power and frame.Power.GetFrameLevel and frame.Power:GetFrameLevel() or frame:GetFrameLevel()
		border:SetFrameLevel(math.max(hpLevel, ppLevel) + levelOffset)
		ApplyEdgeBackdrop(border, TARGET_FOCUS_EDGE_BACKDROP)
		if border.SetBackdropBorderColor then
			border:SetBackdropBorderColor(r, g, b, a)
		end
		border:SetAlpha(0)
		border:Hide()
		frame[fieldKey] = border
		return border
	end

	local function ApplyUnitMatch(border, existsFlag, unit, compareUnit)
		if not existsFlag then
			border:SetAlpha(0)
			border:Hide()
			return
		end
		local ok, matched = pcall(UnitIsUnit, unit, compareUnit)
		if not ok or matched == nil then
			border:SetAlpha(0)
			border:Hide()
			return
		end
		if border.SetAlphaFromBoolean then
			border:Show()
			border:SetAlphaFromBoolean(matched, 1, 0)
		elseif not issecretvalue(matched) then
			border:SetAlpha(1)
			border:SetShown(matched == true)
		else
			border:SetAlpha(0)
			border:Hide()
		end
	end

	local function UpdateFrameHighlight(frame, enabled, hasTarget, hasFocus)
		if not frame or (ns.IsObjectForbidden and ns.IsObjectForbidden(frame)) then return end
		if not enabled then
			if frame.TargetHighlightBorder then
				frame.TargetHighlightBorder:SetAlpha(0)
				frame.TargetHighlightBorder:Hide()
			end
			if frame.FocusHighlightBorder then
				frame.FocusHighlightBorder:SetAlpha(0)
				frame.FocusHighlightBorder:Hide()
			end
			return
		end

		if testModeActive and frame._brunTestActive then
			local tBorder = EnsureHighlightBorder(frame, "TargetHighlightBorder", 2, 1.0, 1.0, 1.0, 0.95)
			local fBorder = EnsureHighlightBorder(frame, "FocusHighlightBorder", 1, 1.0, 0.82, 0.15, 0.90)
			local showT = (frame == _G.oUF_Party1)
			local showF = (frame == _G.oUF_Party2)
			tBorder:SetAlpha(showT and 1 or 0)
			tBorder:SetShown(showT)
			fBorder:SetAlpha(showF and 1 or 0)
			fBorder:SetShown(showF)
			return
		end

		local unit = frame.unit or (frame.GetAttribute and frame:GetAttribute("unit")) or frame.__unit
		if not unit or not frame:IsShown() then
			if frame.TargetHighlightBorder then
				frame.TargetHighlightBorder:SetAlpha(0)
				frame.TargetHighlightBorder:Hide()
			end
			if frame.FocusHighlightBorder then
				frame.FocusHighlightBorder:SetAlpha(0)
				frame.FocusHighlightBorder:Hide()
			end
			return
		end

		local tBorder = EnsureHighlightBorder(frame, "TargetHighlightBorder", 2, 1.0, 1.0, 1.0, 0.95)
		local fBorder = EnsureHighlightBorder(frame, "FocusHighlightBorder", 1, 1.0, 0.82, 0.15, 0.90)
		ApplyUnitMatch(tBorder, hasTarget, unit, "target")
		ApplyUnitMatch(fBorder, hasFocus, unit, "focus")
	end

	function ns.UpdateTargetFocusHighlights()
		local enabled = not ns.GetOptionsDB or (ns.GetOptionsDB().showTargetHighlight ~= false)
		local tEx = UnitExists("target")
		local fEx = UnitExists("focus")
		local hasTarget = issecretvalue(tEx) or (tEx == true)
		local hasFocus = issecretvalue(fEx) or (fEx == true)
		for frame in pairs(targetHighlightFrames) do
			UpdateFrameHighlight(frame, enabled, hasTarget, hasFocus)
		end
		if ns.RefreshRaidTestDummyHighlights then
			ns.RefreshRaidTestDummyHighlights(enabled)
		end
	end

	function ns.RegisterTargetHighlightFrame(frame)
		if not frame or targetHighlightFrames[frame] then return end
		targetHighlightFrames[frame] = true
		local enabled = not ns.GetOptionsDB or (ns.GetOptionsDB().showTargetHighlight ~= false)
		local tEx = UnitExists("target")
		local fEx = UnitExists("focus")
		local hasTarget = issecretvalue(tEx) or (tEx == true)
		local hasFocus = issecretvalue(fEx) or (fEx == true)
		UpdateFrameHighlight(frame, enabled, hasTarget, hasFocus)
	end

	local hlWatcher = CreateFrame("Frame")
	hlWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
	hlWatcher:RegisterEvent("PLAYER_FOCUS_CHANGED")
	hlWatcher:RegisterEvent("GROUP_ROSTER_UPDATE")
	hlWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
	hlWatcher:RegisterEvent("UNIT_PET")
	hlWatcher:SetScript("OnEvent", function(_, event, unit)
		if event == "UNIT_PET" and unit and not issecretvalue(unit) and unit ~= "player" and not unit:match("^party") then
			return
		end
		ns.UpdateTargetFocusHighlights()
	end)
end

--===================================================--
-- Rare / Elite Classification Indicator Element
--===================================================--

do
	local atlasAvailable = {}

	local function HasAtlas(atlas)
		local cached = atlasAvailable[atlas]
		if cached ~= nil then return cached end
		cached = (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)) and true or false
		atlasAvailable[atlas] = cached
		return cached
	end

	local function UpdateClassificationIndicator(self, _, unit)
		if unit and unit ~= self.__unit then return end
		unit = unit or self.__unit
		local element = self.ClassificationIndicator
		local c = unit and UnitClassification(unit)
		if not c or issecretvalue(c) then
			element:Hide()
			return
		end

		local atlas, tex
		if c == "elite" or c == "worldboss" then
			atlas = "nameplates-icon-elite-gold"
			tex = "Interface\\TargetingFrame\\UI-TargetingFrame-Elite"
		elseif c == "rare" or c == "rareelite" then
			atlas = "nameplates-icon-elite-silver"
			tex = "Interface\\TargetingFrame\\UI-TargetingFrame-Rare"
		else
			element:Hide()
			return
		end

		if HasAtlas(atlas) then
			element:SetTexCoord(0, 1, 0, 1)
			element:SetAtlas(atlas, false)
		else
			element:SetTexture(tex)
			element:SetTexCoord(0, 0.22, 0, 0.62)
		end

		local ok, isPVP = pcall(UnitIsPVP, unit)
		local okFFA, isFFA = UnitIsPVPFreeForAll and pcall(UnitIsPVPFreeForAll, unit)
		local okFac, faction = UnitFactionGroup and pcall(UnitFactionGroup, unit)
		local hasFactionCrest = ok and not issecretvalue(isPVP) and isPVP
			and okFac and not issecretvalue(faction) and (faction == "Horde" or faction == "Alliance")
		local hasPvP = hasFactionCrest or (okFFA and not issecretvalue(isFFA) and isFFA)
		local anchor = (self.PortraitSide == "RIGHT" and self.PortraitHolder) or self
		element:ClearAllPoints()
		if hasPvP then
			element:SetPoint("CENTER", anchor, "BOTTOMRIGHT", 1, element.isSmall and 0 or 2)
		else
			element:SetPoint("CENTER", anchor, "TOPRIGHT", 1, element.isSmall and -2 or -6)
		end
		element:Show()
	end

	oUF:AddElement("ClassificationIndicator", UpdateClassificationIndicator, function(self)
		local element = self.ClassificationIndicator
		if element then
			element.__owner = self
			self:RegisterEvent("UNIT_CLASSIFICATION_CHANGED", UpdateClassificationIndicator)
			self:RegisterEvent("UNIT_FACTION", UpdateClassificationIndicator)
			return true
		end
	end, function(self)
		local element = self.ClassificationIndicator
		if element then
			element:Hide()
			self:UnregisterEvent("UNIT_CLASSIFICATION_CHANGED", UpdateClassificationIndicator)
			self:UnregisterEvent("UNIT_FACTION", UpdateClassificationIndicator)
		end
	end)
end

--===================================================--
-- Out-of-Combat Frame Fader Element
--===================================================--

local RefreshFaders

do
	local fadeManager = CreateFrame("Frame")
	local fadeFrames = {}
	local activeFrames = {}
	local FADE_IN_TIME = 0.3
	local FADE_OUT_TIME = 1.2

	local function SetFrameAlpha(frame, alpha)
		frame:SetAlpha(alpha)
		if frame.Portrait and frame.Portrait.SetModelAlpha and not issecretvalue(alpha) then
			frame.Portrait:SetModelAlpha(alpha)
		end
	end

	local function FadeOnUpdate(self, elapsed)
		local count = 0
		for frame, info in pairs(fadeFrames) do
			info.timer = info.timer + elapsed
			if info.timer >= info.duration then
				SetFrameAlpha(frame, info.endAlpha)
				fadeFrames[frame] = nil
			else
				local progress = info.timer / info.duration
				SetFrameAlpha(frame, info.startAlpha + (info.endAlpha - info.startAlpha) * progress)
				count = count + 1
			end
		end
		if count == 0 then
			self:SetScript("OnUpdate", nil)
		end
	end

	local function FadeFrameTo(frame, duration, endAlpha)
		local pending = fadeFrames[frame]
		if pending and pending.endAlpha == endAlpha then return end
		fadeFrames[frame] = nil

		local startAlpha = frame:GetAlpha()
		if issecretvalue(startAlpha) then startAlpha = 1 end
		if startAlpha == endAlpha then return end

		local info = frame._brunFade
		if not info then
			info = {}
			frame._brunFade = info
		end
		info.timer = 0
		info.duration = duration
		info.startAlpha = startAlpha
		info.endAlpha = endAlpha
		fadeFrames[frame] = info
		fadeManager:SetScript("OnUpdate", FadeOnUpdate)
	end

	local function ShouldFrameShow(self)
		if self:IsMouseOver() or (self.PortraitHolder and self.PortraitHolder:IsMouseOver()) then return true end
		if UnitAffectingCombat("player") then return true end
		if UnitExists("target") then return true end
		if C_Secrets and C_Secrets.ShouldUnitSpellCastingBeSecret and C_Secrets.ShouldUnitSpellCastingBeSecret("player") then
			return true
		end
		if UnitCastingInfo("player") ~= nil or UnitChannelInfo("player") ~= nil then return true end
		return false
	end

	local function UpdateFader(self)
		if not activeFrames[self] then return end
		local show = (not enableFader) or ShouldFrameShow(self)
		FadeFrameTo(self, show and FADE_IN_TIME or FADE_OUT_TIME, show and 1 or fadeOutAlpha)
	end

	local function UpdateAllFaders()
		for frame in pairs(activeFrames) do
			UpdateFader(frame)
		end
	end
	RefreshFaders = UpdateAllFaders

	local castEvents = {
		"UNIT_SPELLCAST_START",
		"UNIT_SPELLCAST_STOP",
		"UNIT_SPELLCAST_FAILED",
		"UNIT_SPELLCAST_FAILED_QUIET",
		"UNIT_SPELLCAST_INTERRUPTED",
		"UNIT_SPELLCAST_CHANNEL_START",
		"UNIT_SPELLCAST_CHANNEL_STOP",
	}

	oUF:AddElement("BrunFader", UpdateFader, function(self, unit)
		if not self.fade or (unit ~= "player" and unit ~= "pet") then return end
		activeFrames[self] = true
		if not self.__brunFaderHooked then
			self:HookScript("OnEnter", UpdateFader)
			self:HookScript("OnLeave", UpdateFader)
			self.__brunFaderHooked = true
		end
		if not fadeManager.registered then
			fadeManager:RegisterEvent("PLAYER_ENTERING_WORLD")
			fadeManager:RegisterEvent("PLAYER_REGEN_ENABLED")
			fadeManager:RegisterEvent("PLAYER_REGEN_DISABLED")
			fadeManager:RegisterEvent("PLAYER_TARGET_CHANGED")
			for _, ev in ipairs(castEvents) do
				fadeManager:RegisterUnitEvent(ev, "player")
			end
			fadeManager:SetScript("OnEvent", UpdateAllFaders)
			fadeManager.registered = true
		end
		UpdateFader(self)
		return true
	end, function(self)
		activeFrames[self] = nil
		fadeFrames[self] = nil
		SetFrameAlpha(self, 1)
		if not next(activeFrames) and fadeManager.registered then
			fadeManager:UnregisterAllEvents()
			fadeManager:SetScript("OnEvent", nil)
			fadeManager.registered = nil
		end
	end)
end

--===================================================--
-- Saved Options Bridge & Edit Mode Movers
--===================================================--

local movers = {}
local manualMoversUnlocked = false

local function ApplyHealthColors()
	local mode = healthColorMode
	local useSharedCustom = (mode == "custom" and not healthColorPlayerOnly)
	local customColors = ns.GetClassColorsDB and ns.GetClassColorsDB() or nil

	if oUF.colors and oUF.colors.class then
		for token, colorObj in pairs(oUF.colors.class) do
			local r, g, b
			if useSharedCustom and customColors and type(customColors[token]) == "table" then
				local c = customColors[token]
				r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
			end
			if not r or not g or not b then
				r, g, b = ns.GetDefaultClassColor(token)
			end
			if colorObj.SetRGB then
				colorObj:SetRGB(r, g, b)
			elseif type(colorObj) == "table" then
				colorObj[1], colorObj[2], colorObj[3] = r, g, b
			end
		end
	end

	if ns.InvalidateClassTagCache then
		ns.InvalidateClassTagCache()
	end

	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			if obj.Health then
				local isPlayerFrame = (obj.__unit == "player") or (obj.GetAttribute and obj:GetAttribute("unit") == "player")
				obj.Health.colorClass = (mode ~= "blizzard") or (healthColorPlayerOnly and not isPlayerFrame)
				obj.Health.colorReaction = true
				obj.Health.colorHealth = true
				if obj.Health.ForceUpdate then
					obj.Health:ForceUpdate()
				end
			end
			if ns.showPlayerClass and obj.UpdateTags then
				obj:UpdateTags()
			end
		end
	end

	if ns.RefreshRaidTestDummyColors then
		ns.RefreshRaidTestDummyColors()
	end
end

local function ApplyThreatSettings()
	if targetThreatWatcher then
		UpdateTargetThreat(targetThreatWatcher)
	end
	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			obj._brunThreatStatus = nil
			if not enableThreatHighlight then
				if obj.SetBackdropColor then obj:SetBackdropColor(0, 0, 0, 0.9) end
				if obj.ThreatBorder then obj.ThreatBorder:Hide() end
				if obj.ThreatGlow then obj.ThreatGlow:Hide() end
				if obj.ThreatBadge then obj.ThreatBadge:Hide() end
				if ns.StopThreatCustomGlow then ns.StopThreatCustomGlow(obj) end
			end
			if obj.ThreatIndicator and obj.ThreatIndicator.ForceUpdate then
				obj.ThreatIndicator:ForceUpdate()
			end
			if testModeActive and obj._brunThreatStatus == nil and obj.ThreatIndicator and GetTestThreatStatus(obj) ~= nil then
				PostUpdateThreat(obj.ThreatIndicator, "ForceUpdate", nil, nil)
			end
		end
	end
	if ns.RefreshRaidTestDummyThreat then
		ns.RefreshRaidTestDummyThreat()
	end
end

local partySpacing = 32
local partyAnchorRef
local partyGroupRef
local partySpacingCombatFrame
local pendingPartySpacingUpdate = false

local function ApplyPartySpacing()
	partySpacing = ns.GetPartySpacing and ns.GetPartySpacing() or 32
	if not partyGroupRef then return end
	if InCombatLockdown() then
		pendingPartySpacingUpdate = true
		if not partySpacingCombatFrame then
			partySpacingCombatFrame = CreateFrame("Frame")
			partySpacingCombatFrame:SetScript("OnEvent", function(f)
				f:UnregisterAllEvents()
				if pendingPartySpacingUpdate then
					pendingPartySpacingUpdate = false
					ApplyPartySpacing()
				end
			end)
		end
		partySpacingCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	pendingPartySpacingUpdate = false
	local partyGroupHeight = layout.partyHeight * 4 + partySpacing * 3
	if partyAnchorRef then
		partyAnchorRef:SetSize(layout.partyWidth, partyGroupHeight)
	end
	partyGroupRef:SetSize(layout.partyWidth, partyGroupHeight)
	local prevParty
	for i = 1, 4 do
		local pf = _G["oUF_Party" .. i]
		if pf then
			pf:ClearAllPoints()
			if prevParty then
				pf:SetPoint("TOPLEFT", prevParty, "BOTTOMLEFT", 0, -partySpacing)
			else
				pf:SetPoint("TOPLEFT", partyGroupRef, "TOPLEFT", 0, 0)
			end
			prevParty = pf
		end
	end
end

do
	local combatFrame
	local pending = false
	local savedSizeOverride

	ApplyPartyDebuffPosition = function(sizeOverride)
		savedSizeOverride = sizeOverride or savedSizeOverride
		if InCombatLockdown() then
			pending = true
			if not combatFrame then
				combatFrame = CreateFrame("Frame")
				combatFrame:SetScript("OnEvent", function(f)
					f:UnregisterAllEvents()
					if pending then
						pending = false
						ApplyPartyDebuffPosition(savedSizeOverride)
						if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
					end
				end)
			end
			combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
			return
		end
		pending = false
		local pos = ns.GetPartyDebuffPosition and ns.GetPartyDebuffPosition() or "right"
		local petPos = ns.GetPartyPetPosition and ns.GetPartyPetPosition() or "below"
		local petGap = ns.GetPartyPetSpacing and ns.GetPartyPetSpacing() or 4
		local petH = ns.GetSize and ns.GetSize("partyPetHeight") or layout.partyPetAndTargetHeight
		local size = sizeOverride or layout.partyDebuffSize
		local yOff = math.max(0, math.floor((layout.partyHeight - size) / 2))
		for i = 1, 4 do
			local pFrame = _G["oUF_Party" .. i]
			if pFrame and pFrame.PartyDebuffs then
				pFrame.PartyDebuffs:ClearAllPoints()
				if pos == "below" then
					local baseOffset = pFrame.Castbar and 16 or 0
					local y = pFrame.Castbar and -18 or -4
					if pFrame.PartyPet and petPos == "below" then
						y = -(baseOffset + math.max(0, petGap) + petH + 4)
					end
					pFrame.PartyDebuffs:SetPoint("TOPLEFT", pFrame, "BOTTOMLEFT", 0, y)
				else
					if pFrame.PartyPet and petPos == "right" then
						pFrame.PartyDebuffs:SetPoint("TOPLEFT", pFrame, "TOPRIGHT", 8, 0)
					else
						pFrame.PartyDebuffs:SetPoint("TOPLEFT", pFrame, "TOPRIGHT", 8, -yOff)
					end
				end
			end
		end
	end

	ns.ApplyPartyPetPosition = function()
		if InCombatLockdown() then
			pending = true
			if not combatFrame then
				combatFrame = CreateFrame("Frame")
				combatFrame:SetScript("OnEvent", function(f)
					f:UnregisterAllEvents()
					if pending then
						pending = false
						ApplyPartyDebuffPosition(savedSizeOverride)
						if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
					end
				end)
			end
			combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
			return
		end
		local petPos = ns.GetPartyPetPosition and ns.GetPartyPetPosition() or "below"
		local debuffPos = ns.GetPartyDebuffPosition and ns.GetPartyDebuffPosition() or "right"
		local petGap = ns.GetPartyPetSpacing and ns.GetPartyPetSpacing() or 4
		local petOff = ns.GetPartyPetOffset and ns.GetPartyPetOffset() or 0
		local petW = ns.GetSize and ns.GetSize("partyPetWidth") or layout.partyPetAndTargetWidth
		local petH = ns.GetSize and ns.GetSize("partyPetHeight") or layout.partyPetAndTargetHeight
		local opts = ns.GetOptionsDB and ns.GetOptionsDB() or {}
		local showPetName = (opts.partyPetShowName ~= false)
		local showPetHealth = (opts.partyPetShowHealth ~= false)
		local yCenter = math.max(0, math.floor((layout.partyHeight - petH) / 2))
		for i = 1, 4 do
			local pFrame = _G["oUF_Party" .. i]
			local petFrame = pFrame and (pFrame.PartyPet or _G["oUF_PartyPet" .. i])
			if petFrame then
				petFrame:SetSize(petW, petH)
				if petFrame.Health then
					petFrame.Health:SetHeight(petH)
					if petFrame.Health.value then
						petFrame.Health.value:SetShown(showPetHealth)
					end
				end
				if petFrame.Name then
					petFrame.Name:SetShown(showPetName)
					petFrame.Name:ClearAllPoints()
					petFrame.Name:SetPoint("LEFT", 2, 0)
					if showPetHealth and petFrame.Health and petFrame.Health.value then
						petFrame.Name:SetPoint("RIGHT", petFrame.Health.value, "LEFT", -4, 0)
					elseif petFrame.Health then
						petFrame.Name:SetPoint("RIGHT", petFrame.Health, "RIGHT", -2, 0)
					end
				end
				if showPetHealth and petFrame.UpdateTags then
					petFrame:UpdateTags()
				end
				petFrame:ClearAllPoints()
				if petPos == "left" then
					local anchorFrame = pFrame.PortraitHolder or pFrame
					petFrame:SetPoint("TOPRIGHT", anchorFrame, "TOPLEFT", -petGap, -yCenter + petOff)
				elseif petPos == "right" then
					if pFrame.PartyDebuffs and debuffPos == "right" then
						petFrame:SetPoint("BOTTOMLEFT", pFrame, "BOTTOMRIGHT", petGap, petOff)
					else
						petFrame:SetPoint("TOPLEFT", pFrame, "TOPRIGHT", petGap, -yCenter + petOff)
					end
				else
					local baseOffset = pFrame.Castbar and 16 or 0
					petFrame:SetPoint("TOPLEFT", pFrame, "BOTTOMLEFT", petOff, -(baseOffset + petGap))
				end
			end
			local ptFrame = pFrame and (pFrame.PartyTarget or _G["oUF_PartyTarget" .. i])
			if ptFrame then
				ptFrame:SetSize(petW, petH)
				if ptFrame.Health then
					ptFrame.Health:SetHeight(petH)
				end
				ptFrame:ClearAllPoints()
				if petFrame and petPos == "right" then
					ptFrame:SetPoint("LEFT", petFrame, "RIGHT", 6, 0)
				elseif pFrame.PartyDebuffs and debuffPos == "right" then
					ptFrame:SetPoint("BOTTOMLEFT", pFrame, "BOTTOMRIGHT", math.max(0, petGap), 0)
				else
					ptFrame:SetPoint("TOPLEFT", pFrame, "TOPRIGHT", 8, -yCenter)
				end
			end
		end
	end
end

do
	local arenaAnchorRef
	local arenaCombatFrame
	local pendingArenaUpdate = false

	function ns.SetArenaAnchor(anchor)
		arenaAnchorRef = anchor
	end

	function ns.ApplyArenaSpacing()
		local spacing = ns.GetArenaSpacing and ns.GetArenaSpacing() or 48
		if not arenaAnchorRef then return end
		if InCombatLockdown() then
			pendingArenaUpdate = true
			if not arenaCombatFrame then
				arenaCombatFrame = CreateFrame("Frame")
				arenaCombatFrame:SetScript("OnEvent", function(f)
					f:UnregisterAllEvents()
					if pendingArenaUpdate then
						pendingArenaUpdate = false
						ns.ApplyArenaSpacing()
					end
				end)
			end
			arenaCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
			return
		end
		pendingArenaUpdate = false
		local aW = ns.GetSize and ns.GetSize("arenaWidth") or layout.partyWidth
		local aH = ns.GetSize and ns.GetSize("arenaHeight") or layout.partyHeight
		arenaAnchorRef:SetSize(aW, 5 * aH + 4 * spacing)
		local prevArena
		for i = 1, 5 do
			local arena = _G["oUF_Arena" .. i]
			if arena then
				arena:ClearAllPoints()
				if prevArena then
					arena:SetPoint("TOPRIGHT", prevArena, "BOTTOMRIGHT", 0, -spacing)
				else
					arena:SetPoint("TOPRIGHT", arenaAnchorRef, "TOPRIGHT", 0, 0)
				end
				prevArena = arena
			end
		end
	end
end

local bossSpacing = 48
local bossAnchorRef
local bossSpacingCombatFrame
local pendingBossSpacingUpdate = false

local function ApplyBossSpacing()
	bossSpacing = ns.GetBossSpacing and ns.GetBossSpacing() or 48
	if not bossAnchorRef or not MAX_BOSS_FRAMES then return end
	if InCombatLockdown() then
		pendingBossSpacingUpdate = true
		if not bossSpacingCombatFrame then
			bossSpacingCombatFrame = CreateFrame("Frame")
			bossSpacingCombatFrame:SetScript("OnEvent", function(f)
				f:UnregisterAllEvents()
				if pendingBossSpacingUpdate then
					pendingBossSpacingUpdate = false
					ApplyBossSpacing()
				end
			end)
		end
		bossSpacingCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	pendingBossSpacingUpdate = false
	local bW = ns.GetSize and ns.GetSize("bossWidth") or layout.partyWidth
	local bH = ns.GetSize and ns.GetSize("bossHeight") or layout.partyHeight
	local bossGroupHeight = MAX_BOSS_FRAMES * bH + (MAX_BOSS_FRAMES - 1) * bossSpacing
	bossAnchorRef:SetSize(bW, bossGroupHeight)
	local prevBoss
	for i = 1, MAX_BOSS_FRAMES do
		local boss = _G["oUF_Boss" .. i]
		if boss then
			boss:ClearAllPoints()
			if prevBoss then
				boss:SetPoint("TOPRIGHT", prevBoss, "BOTTOMRIGHT", 0, -bossSpacing)
			else
				boss:SetPoint("TOPRIGHT", bossAnchorRef, "TOPRIGHT", 0, 0)
			end
			prevBoss = boss
		end
	end
end

local function ApplyFaderSettings()
	fadeOutAlpha = ns.GetFadeOutAlpha and ns.GetFadeOutAlpha() or 0.35
	for _, name in ipairs({ "oUF_player", "oUF_Pet" }) do
		local frame = _G[name]
		if frame then
			frame.fade = enableFader
			if enableFader then
				if frame.EnableElement then frame:EnableElement("BrunFader") end
			else
				if frame.DisableElement then frame:DisableElement("BrunFader") end
			end
		end
	end
	if RefreshFaders then
		RefreshFaders()
	end
end

local function ApplyRangeAlpha()
	local alpha = ns.GetRangeAlpha and ns.GetRangeAlpha() or 0.45
	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			if obj.Range then
				obj.Range.outsideAlpha = alpha
				if obj.Range.ForceUpdate then
					obj.Range:ForceUpdate()
				end
			end
		end
	end
	if ns.RefreshRaidTestDummyRange then
		ns.RefreshRaidTestDummyRange(alpha)
	end
end

local function ApplySmoothBars()
	smoothInterpolation = GetSmoothInterpolation()
	ns.smoothInterpolation = smoothInterpolation
	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			if obj.Health then obj.Health.smoothing = smoothInterpolation end
			if obj.Power then obj.Power.smoothing = smoothInterpolation end
			if obj.Castbar then obj.Castbar.smoothing = smoothInterpolation end
			if obj.AdditionalPower then obj.AdditionalPower.smoothing = smoothInterpolation end
		end
	end
end

function ns.ApplyCastbarIconVisibility()
	local show = not ns.GetOptionsDB or (ns.GetOptionsDB().showCastbarIcon ~= false)
	if oUF and oUF.objects then
		for _, obj in ipairs(oUF.objects) do
			if not (ns.IsObjectForbidden and ns.IsObjectForbidden(obj)) and obj.Castbar then
				local cb = obj.Castbar
				if cb.IconHolder then
					cb.IconHolder:SetShown(show)
				end
				if cb.UninterruptibleShield then
					cb.UninterruptibleShield:ClearAllPoints()
					if show and cb.IconHolder then
						cb.UninterruptibleShield:SetPoint("CENTER", cb.IconHolder, "BOTTOMRIGHT", 1, -1)
					else
						cb.UninterruptibleShield:SetPoint("RIGHT", cb, "LEFT", -3, 0)
					end
				end
			end
		end
	end
end

function ns.ApplyCastbarLatencyVisibility()
	local showLatency = not ns.GetOptionsDB or (ns.GetOptionsDB().showCastbarLatency ~= false)
	local p = _G.oUF_player
	local cb = p and p.Castbar
	if cb and not (ns.IsObjectForbidden and ns.IsObjectForbidden(cb)) then
		local active = cb:IsShown() and showLatency
		if cb.SafeZone then cb.SafeZone:SetShown(active) end
		if cb.Latency then cb.Latency:SetShown(active) end
	end
end

local ApplySavedOptions
do
	local function SyncCoreOptions(opts)
		enableFader = (opts.enableFader ~= false)
		fadeOutAlpha = ns.GetFadeOutAlpha and ns.GetFadeOutAlpha() or 0.35
		firstNameOnly = opts.firstNameOnly
		ns.firstNameOnly = firstNameOnly
		shortRaceNames = (opts.shortRaceNames ~= false)
		ns.shortRaceNames = shortRaceNames
		ns.showPlayerClass = (opts.showPlayerClass == true)
		ns.colorPlayerClass = (opts.colorPlayerClass ~= false)
		if ns.InvalidateClassTagCache then ns.InvalidateClassTagCache() end
		ns.friendlyLevelUseDifficulty = (opts.friendlyLevelUseDifficulty == true)
		local lvlHex = type(opts.friendlyLevelColor) == "string" and opts.friendlyLevelColor:gsub("^#", ""):lower() or ""
		if not lvlHex:match("^%x%x%x%x%x%x$") then lvlHex = "ffff00" end
		ns.friendlyLevelColorHex = "|cff" .. lvlHex
		desaturateOtherDebuffs = opts.desaturateOtherDebuffs
		enableHealthPrediction = opts.enableHealthPrediction
		enableThreatHighlight = (opts.enableThreatHighlight ~= false)
		local ts = opts.threatStyle
		threatStyle = (ts == "glow" or ts == "tint" or ts == "badge" or ts == "both" or ts == "pixel" or ts == "autocast" or ts == "button" or ts == "proc" or ts == "pixelbadge" or ts == "autocastbadge") and ts or "backdrop"
		showTargetThreat = (opts.showTargetThreat == true)
		targetThreatRawPct = (opts.targetThreatRawPct == true)
		hideSelfInfo = opts.hideSelfInfo
		hidePartyInRaid = opts.hidePartyInRaid
		showRaidFrames = (opts.showRaidFrames ~= false)
		enableClickCast = (opts.enableClickCast == true)
		showPortraits = (opts.showPortraits == true)
		use2DPortraits = (opts.use2DPortraits == true)
		showBossFrames = opts.showBossFrames
		showTargetTarget = (opts.showTargetTarget ~= false)
		showTargetTargetTarget = (opts.showTargetTargetTarget ~= false)
		enableTotemBar = opts.enableTotemBar
		enableSwingBar = (opts.enableSwingBar ~= false)
		enableClassPower = (opts.enableClassPower ~= false)
		useComboDots = (opts.useComboDots == true)
		healthColorMode = (opts.healthColorMode == "blizzard" or opts.healthColorMode == "custom") and opts.healthColorMode or "class"
		healthColorPlayerOnly = (opts.healthColorPlayerOnly == true)
		hideCompactRaidManager = opts.hideCompactRaidManager
		oUFRuneBar = opts.oUFRuneBar
		removeBuffs = opts.removeBuffs
	end

	local function SyncAuraCastOptions(opts)
		layout.playerCastBar = opts.playerCastBar
		layout.targetCastBar = opts.targetCastBar
		layout.focusCastBar = opts.focusCastBar
		layout.petCastBar = (opts.petCastBar ~= false)
		layout.playerShowBuffs = (opts.playerShowBuffs ~= false)
		layout.playerShowDebuffs = opts.playerShowDebuffs
		layout.targetShowBuffs = opts.targetShowBuffs
		layout.targetShowDebuffs = opts.targetShowDebuffs
		layout.focusShowBuffs = opts.focusShowBuffs
		layout.focusShowDebuffs = opts.focusShowDebuffs
		layout.partyShowBuffs = opts.partyShowBuffs
		layout.partyShowDebuffs = opts.partyShowDebuffs
		layout.petShowAura = (opts.petShowAura ~= false)
		local auraOff = ns.GetAuraSizeOffset and ns.GetAuraSizeOffset() or 0
		local pAuraBase = ns.GetSize and ns.GetSize("playerAuraSize") or 23
		local tAuraBase = ns.GetSize and ns.GetSize("targetAuraSize") or 23
		local fAuraBase = ns.GetSize and ns.GetSize("focusAuraSize") or 20
		local gAuraBase = ns.GetSize and ns.GetSize("partyAuraSize") or 19
		layout.playerBuffsSize = math.max(10, pAuraBase + auraOff)
		layout.playerDebuffSize = math.max(10, pAuraBase + auraOff)
		layout.targetBuffSize = math.max(10, tAuraBase + auraOff)
		layout.targetDebuffSize = math.max(10, tAuraBase + auraOff)
		layout.focusBuffSize = math.max(10, fAuraBase + auraOff)
		layout.focusDebuffSize = math.max(10, fAuraBase + auraOff)
		layout.partyBuffSize = math.max(10, gAuraBase + auraOff)
		layout.partyDebuffSize = math.max(10, gAuraBase + auraOff)
		highlightExpiringAuras = (opts.highlightExpiringAuras ~= false) and (opts.enlargeLowDurationBuffs ~= false)
		highlightDispellableDebuffs = (opts.highlightDispellableDebuffs ~= false)
	end

	local function SyncFrameSizes()
		if not ns.GetSize then return end
		width = ns.GetSize("playerWidth")
		height = ns.GetSize("playerHeight")
		layout.partyWidth = ns.GetSize("partyWidth")
		layout.partyHeight = ns.GetSize("partyHeight")
		layout.focusWidth = ns.GetSize("focusWidth")
		layout.focusHeight = ns.GetSize("focusHeight")
		layout.targetTargetWidth = ns.GetSize("totWidth")
		layout.targetTargetHeight = ns.GetSize("totHeight")
		layout.petWidth = ns.GetSize("petWidth")
		layout.petHeight = ns.GetSize("petHeight")
		layout.raidWidth = ns.GetSize("raidWidth")
		layout.raidHeight = ns.GetSize("raidHeight")
		ns.raidWidth = layout.raidWidth
		ns.raidHeight = layout.raidHeight
	end

	ApplySavedOptions = function()
		local opts = ns.GetOptionsDB()
		SyncCoreOptions(opts)
		SyncAuraCastOptions(opts)
		SyncFrameSizes()

		if ns.UpdateLauncherDisplay then
			ns.UpdateLauncherDisplay()
		end

		if opts.removeBuffs then
			if BuffFrame then
				BuffFrame:UnregisterAllEvents()
				BuffFrame:Hide()
			end
			if TemporaryEnchantFrame then
				TemporaryEnchantFrame:UnregisterAllEvents()
				TemporaryEnchantFrame:Hide()
			end
		end

		if ns.UpdateClickCastFrames then
			ns.UpdateClickCastFrames()
		end
		if ns.UpdateBlizzardRaidFramesVisibility then
			ns.UpdateBlizzardRaidFramesVisibility()
		end
		ApplyHealthColors()
		ApplyThreatSettings()
		ApplyPartySpacing()
		ApplyPartyDebuffPosition()
		if ns.ApplyPartyPetPosition then ns.ApplyPartyPetPosition() end
		ApplyBossSpacing()
		if ns.ApplyArenaSpacing then ns.ApplyArenaSpacing() end
		if ns.ApplyRaidLayout then ns.ApplyRaidLayout() end
		if ns.ApplyNameplateSettings then ns.ApplyNameplateSettings() end
		ApplyFaderSettings()
		ApplyRangeAlpha()
		ApplySmoothBars()
		ApplyTestDebuffs()
		if ns.RefreshAllDispelGlows then ns.RefreshAllDispelGlows() end
		if ns.RefreshAllCastbarGlows then ns.RefreshAllCastbarGlows() end
		ns.ApplyCastbarIconVisibility()
		if ns.ApplyCastbarLatencyVisibility then ns.ApplyCastbarLatencyVisibility() end
		if ns.UpdateTargetFocusHighlights then ns.UpdateTargetFocusHighlights() end
		if ns.RefreshManaRegenSpark then ns.RefreshManaRegenSpark() end
		if testModeActive and ns.ApplyTestCastbars then ns.ApplyTestCastbars() end
		TEXTURE = ns.GetStatusBarTexture and ns.GetStatusBarTexture() or TEXTURE
		FONT = ns.GetFontPath and ns.GetFontPath() or FONT
		if ns.ApplyMedia then
			ns.ApplyMedia()
		end
		if oUF and oUF.objects then
			for _, obj in ipairs(oUF.objects) do
				if obj.UpdateTags then obj:UpdateTags() end
			end
		end
	end
end

local function FinishMoverDrag(mover)
	if not mover.dragging or InCombatLockdown() then return end
	local anchor = mover.anchor
	anchor:StopMovingOrSizing()
	mover.dragging = nil
	local point, _, relativePoint, x, y = anchor:GetPoint()
	ns.GetPositionsDB()[mover.key] = { point = point, relativePoint = relativePoint, x = x, y = y }
end

local function IsMoverModeActive()
	if InCombatLockdown() then return false end
	if manualMoversUnlocked then return true end
	return EditModeManagerFrame and EditModeManagerFrame:IsShown() or false
end

local function UpdateEditModeMovers()
	if InCombatLockdown() then
		manualMoversUnlocked = false
	end
	local editing = IsMoverModeActive()
	for _, mover in pairs(movers) do
		FinishMoverDrag(mover)
		mover:SetShown(editing)
	end
	if ns.UpdateMoverBtnState then
		ns.UpdateMoverBtnState()
	end
end

do
	local editCombat = CreateFrame("Frame")
	editCombat:RegisterEvent("PLAYER_REGEN_DISABLED")
	editCombat:RegisterEvent("PLAYER_REGEN_ENABLED")
	editCombat:SetScript("OnEvent", UpdateEditModeMovers)
	if EditModeManagerFrame then
		EditModeManagerFrame:HookScript("OnShow", UpdateEditModeMovers)
		EditModeManagerFrame:HookScript("OnHide", UpdateEditModeMovers)
	end
end

local function CreatePositionAnchor(key, w, h, defaultPoint)
	local anchor = CreateFrame("Frame", "oUF_Brun" .. key .. "Anchor", UIParent)
	anchor:SetSize(w, h)
	anchor:SetMovable(true)
	anchor:SetClampedToScreen(true)
	anchor:SetDontSavePosition(true)

	local saved = ns.GetPositionsDB()[key]
	if saved then
		anchor:SetPoint(saved.point, UIParent, saved.relativePoint or saved.point, saved.x, saved.y)
	else
		anchor:SetPoint(unpack(defaultPoint))
	end

	local mover = CreateFrame("Frame", nil, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	mover:SetAllPoints(anchor)
	mover:SetFrameStrata("DIALOG")
	if mover.SetBackdrop then
		mover:SetBackdrop({
			bgFile = "Interface\\Buttons\\WHITE8X8",
			edgeFile = "Interface\\Buttons\\WHITE8X8",
			edgeSize = 1,
		})
		mover:SetBackdropColor(0.1, 0.1, 0.1, 0.65)
		mover:SetBackdropBorderColor(1, 0.5, 0, 1)
	end
	mover.anchor = anchor
	mover.key = key
	mover.defaultPoint = defaultPoint
	mover:EnableMouse(true)
	mover:RegisterForDrag("LeftButton")

	local label = mover:CreateFontString(nil, "OVERLAY")
	label:SetFont(FONT, SMALL_FONT_SIZE, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(label, SMALL_FONT_SIZE) end
	label:SetPoint("CENTER")
	label:SetText(key)

	mover:SetScript("OnDragStart", function()
		if InCombatLockdown() then return end
		anchor:StartMoving()
		mover.dragging = true
	end)
	mover:SetScript("OnDragStop", function() FinishMoverDrag(mover) end)
	mover:SetScript("OnHide", FinishMoverDrag)
	mover:SetScript("OnMouseUp", function(_, button)
		if button ~= "RightButton" or InCombatLockdown() then return end
		FinishMoverDrag(mover)
		anchor:ClearAllPoints()
		anchor:SetPoint(unpack(defaultPoint))
		ns.GetPositionsDB()[key] = nil
	end)
	mover:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine("oUF_Brun: " .. key)
		GameTooltip:AddLine("Left-drag to move | Right-click to reset", 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	mover:SetScript("OnLeave", function() GameTooltip:Hide() end)
	mover:SetShown(IsMoverModeActive())
	movers[key] = mover

	return anchor
end

ns.ApplyProfilePositions = function()
	if InCombatLockdown() then return end
	local posDB = ns.GetPositionsDB()
	for key, mover in pairs(movers) do
		local saved = posDB[key]
		mover.anchor:ClearAllPoints()
		if saved and saved.point then
			mover.anchor:SetPoint(saved.point, UIParent, saved.relativePoint or saved.point, saved.x, saved.y)
		else
			mover.anchor:SetPoint(unpack(mover.defaultPoint))
		end
	end
end

function ns.ApplyTestCastbars()
	local showLatency = not ns.GetOptionsDB or (ns.GetOptionsDB().showCastbarLatency ~= false)
	local castFrames = {
		"oUF_player", "oUF_target", "oUF_Focus", "oUF_Pet",
		"oUF_Party1", "oUF_Party2", "oUF_Party3", "oUF_Party4",
		"oUF_Boss1", "oUF_Boss2", "oUF_Boss3", "oUF_Boss4", "oUF_Boss5",
		"oUF_Arena1", "oUF_Arena2", "oUF_Arena3", "oUF_Arena4", "oUF_Arena5",
	}
	for _, fname in ipairs(castFrames) do
		local frame = _G[fname]
		local cb = frame and frame.Castbar
		if cb then
			if testModeActive and frame:IsShown() then
				if not cb:IsShown() or cb._brunTestPreview then
					local isShieldPreview = (fname == "oUF_Focus")
					cb:SetMinMaxValues(0, 2.2)
					cb:SetValue(1.45)
					local cr, cg, cbl
					if isShieldPreview then
						cr, cg, cbl = castShieldColor:GetRGB()
					else
						cr, cg, cbl = castNormalColor:GetRGB()
					end
					local tex = cb:GetStatusBarTexture()
					if tex and tex.SetVertexColor then
						tex:SetVertexColor(cr, cg, cbl, 1)
					else
						cb:SetStatusBarColor(cr, cg, cbl)
					end
					if cb.Text then cb.Text:SetText(isShieldPreview and "Uninterruptible Cast" or "Sample Cast") end
					if cb.Time then
						if cb.Time.binding then cb.Time.binding:SetEnabled(false) end
						cb.Time:SetText("0.8 / 2.2")
					end
					if cb.Icon then cb.Icon:SetTexture(isShieldPreview and 135812 or 136243) end
					if cb.SafeZone then
						if cb.isPlayerCastbar and showLatency then
							cb.SafeZone:ClearAllPoints()
							cb.SafeZone:SetPoint("TOPRIGHT", cb, "TOPRIGHT", 0, 0)
							cb.SafeZone:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", 0, 0)
							cb.SafeZone:SetWidth(math.max(12, math.floor(cb:GetWidth() * 0.14)))
							cb.SafeZone:Show()
						else
							cb.SafeZone:Hide()
						end
					end
					if cb.Latency then
						if cb.isPlayerCastbar and showLatency then
							cb.Latency:SetText("35ms")
							cb.Latency:Show()
						else
							cb.Latency:Hide()
						end
					end
					if cb.ShieldOverlay then
						cb.ShieldOverlay:SetAlpha(isShieldPreview and 1 or 0)
						cb.ShieldOverlay:SetShown(isShieldPreview)
					end
					cb._brunTestPreview = true
					cb:Show()
					if not isShieldPreview and not cb.isPlayerCastbar and not cb.isFriendlyUnitCastbar and ns.UpdateCastbarInterruptGlow then
						ns.UpdateCastbarInterruptGlow(cb, false)
					elseif ns.StopCastbarInterruptGlow then
						ns.StopCastbarInterruptGlow(cb)
					end
				end
			elseif cb._brunTestPreview then
				cb._brunTestPreview = nil
				if cb.Text then cb.Text:SetText("") end
				if cb.Time then cb.Time:SetText("") end
				if cb.SafeZone then cb.SafeZone:Hide() end
				if cb.Latency then cb.Latency:Hide() end
				if cb.ShieldOverlay then
					cb.ShieldOverlay:SetAlpha(0)
					cb.ShieldOverlay:Hide()
				end
				if ns.StopCastbarInterruptGlow then
					ns.StopCastbarInterruptGlow(cb)
				end
				cb:Hide()
			end
		end
	end
end

local function ToggleTestFrames(forceOff)
	if InCombatLockdown() then return end

	if forceOff then
		if not testModeActive then return end
		testModeActive = false
	else
		testModeActive = not testModeActive
	end

	local opts = ns.GetOptionsDB()
	local useRaidInParty = (showRaidFrames and opts.raidInParty == true)
	local partyGroup = _G.oUF_BrunPartyGroup
	if partyGroup then
		if testModeActive then
			UnregisterStateDriver(partyGroup, "visibility")
			partyGroup:Show()
		elseif useRaidInParty then
			UnregisterStateDriver(partyGroup, "visibility")
			partyGroup:Hide()
		else
			RegisterStateDriver(partyGroup, "visibility", hidePartyInRaid and "[@raid1,exists] hide; [@party1,exists] show; hide" or "[@party1,exists] show; hide")
		end
	end

	local function ToggleTestUnit(frame, realUnit)
		if not frame then return end
		if testModeActive then
			if not UnitExists(realUnit) or realUnit:match("^party") or realUnit:match("^boss") or realUnit:match("^arena") then
				frame._brunTestActive = true
				UnregisterUnitWatch(frame)
				frame:SetAttribute("unit", "player")
				frame.__unit = "player"
				frame:Show()
				if frame.UpdateAllElements then frame:UpdateAllElements("ForceUpdate") end
			end
		elseif frame._brunTestActive then
			frame._brunTestActive = nil
			frame:SetAttribute("unit", realUnit)
			frame.__unit = realUnit
			RegisterUnitWatch(frame)
			if frame.UpdateAllElements then frame:UpdateAllElements("ForceUpdate") end
		end
	end

	for _, info in ipairs({
		{ "oUF_target", "target" },
		{ "oUF_TargetTarget", "targettarget" },
		{ "oUF_ToToT", "targettargettarget" },
		{ "oUF_Focus", "focus" },
		{ "oUF_FocusTarget", "focustarget" },
		{ "oUF_Pet", "pet" },
	}) do
		ToggleTestUnit(_G[info[1]], info[2])
	end

	for i = 1, 4 do
		ToggleTestUnit(_G["oUF_Party" .. i], "party" .. i)
		ToggleTestUnit(_G["oUF_PartyPet" .. i], "partypet" .. i)
		ToggleTestUnit(_G["oUF_PartyTarget" .. i], "partytarget" .. i)
	end

	for i = 1, (MAX_BOSS_FRAMES or 5) do
		ToggleTestUnit(_G["oUF_Boss" .. i], "boss" .. i)
	end

	for i = 1, 5 do
		ToggleTestUnit(_G["oUF_Arena" .. i], "arena" .. i)
	end

	if ns.ToggleRaidTestFrames then
		ns.ToggleRaidTestFrames(testModeActive)
	end

	ApplyThreatSettings()
	ApplyTestDebuffs()
	if ns.ApplyTestCastbars then ns.ApplyTestCastbars() end
	if ns.UpdateTargetFocusHighlights then ns.UpdateTargetFocusHighlights() end
	if ns.RefreshManaRegenSpark then ns.RefreshManaRegenSpark() end

	if ns.UpdateTestBtnState then
		ns.UpdateTestBtnState()
	end
end

do
	local testCombat = CreateFrame("Frame")
	testCombat:RegisterEvent("PLAYER_REGEN_DISABLED")
	testCombat:SetScript("OnEvent", function()
		if testModeActive then
			ToggleTestFrames(true)
		end
	end)
end

--===================================================--
-- Clickable Totem Bar & Raid Manager Auto-Fade
--===================================================--

local function SortTotemButtons(a, b)
	return (a.layoutIndex or 0) < (b.layoutIndex or 0)
end

local function CreateTotemBar(self)
	if not enableTotemBar then return end
	local nativeFrame = _G.TotemFrame
	if not nativeFrame or not nativeFrame.totemPool then return end

	local size, spacing = 22, 3
	local maxTotems = _G.MAX_TOTEMS or 4
	local bar = CreateFrame("Frame", nil, self)
	bar:SetSize(size * maxTotems + spacing * (maxTotems - 1), size)
	bar:SetPoint("BOTTOMLEFT", self.Health, "TOPLEFT", 0, 4)
	bar:Hide()
	self.BrunTotems = bar

	for i = 1, maxTotems do
		local totem = CreateFrame("Frame", nil, bar)
		totem:SetSize(size, size)
		if i == 1 then
			totem:SetPoint("LEFT", bar, "LEFT", 0, 0)
		else
			totem:SetPoint("LEFT", bar[i - 1], "RIGHT", spacing, 0)
		end

		local icon = totem:CreateTexture(nil, "BORDER")
		icon:SetAllPoints(totem)
		icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		totem.Icon = icon

		local overlay = totem:CreateTexture(nil, "OVERLAY")
		overlay:SetPoint("TOPLEFT", -2.5, 2.5)
		overlay:SetPoint("BOTTOMRIGHT", 2.5, -2.5)
		overlay:SetTexture(BORDER_TEXTURE)
		overlay:SetVertexColor(0.31, 0.45, 0.63)

		local gloss = totem:CreateTexture(nil, "OVERLAY")
		gloss:SetPoint("TOPLEFT", -3, 3)
		gloss:SetPoint("BOTTOMRIGHT", 3, -3)
		gloss:SetTexture(GLOSS_TEXTURE)
		gloss:SetVertexColor(0.84, 0.75, 0.65)
		gloss:SetBlendMode("ADD")

		local text = totem:CreateFontString(nil, "OVERLAY")
		text:SetFont(FONT, 10, "OUTLINE")
		if ns.TrackFontString then ns.TrackFontString(text, 10) end
		text:SetPoint("TOP", totem, "TOP", 0, 2)
		text:SetTextColor(1, 1, 1)
		if C_DurationUtil and C_DurationUtil.CreateDurationTextBinding and auraDurationFormatter then
			text.binding = C_DurationUtil.CreateDurationTextBinding()
			text.binding:SetFontString(text)
			text.binding:SetFormatter(auraDurationFormatter)
			text.binding:SetExpiredText("")
			text.binding:SetZeroDurationText("")
			text.binding:SetEnabled(false)
		end
		totem.Time = text
		totem:Hide()
		bar[i] = totem
	end

	local active = {}
	local function UpdateTotemBar()
		table.wipe(active)
		for button in nativeFrame.totemPool:EnumerateActive() do
			if button:IsShown() then
				active[#active + 1] = button
			end
		end
		table.sort(active, SortTotemButtons)

		for i = 1, maxTotems do
			local totem, button = bar[i], active[i]
			if button then
				if button.Icon and button.Icon.Texture then
					totem.Icon:SetTexture(button.Icon.Texture:GetTexture())
				end
				if totem.Time.binding and GetTotemDuration and button.slot then
					totem.Time.binding:SetDuration(GetTotemDuration(button.slot))
					totem.Time.binding:SetEnabled(true)
				end
				totem:Show()

				if not InCombatLockdown() then
					button:ClearAllPoints()
					button:SetParent(totem)
					button:SetAllPoints(totem)
					button:SetFrameLevel(totem:GetFrameLevel() + 3)
					button:EnableMouse(true)
				end
				button:SetAlpha(0)
			else
				totem.Icon:SetTexture(nil)
				if totem.Time.binding then
					totem.Time.binding:SetEnabled(false)
				end
				totem.Time:SetText("")
				totem:Hide()
			end
		end
		bar:SetShown(#active > 0)
	end

	hooksecurefunc(nativeFrame, "Update", UpdateTotemBar)
	UpdateTotemBar()
end

do
	local rmLoader = CreateFrame("Frame")
	rmLoader:RegisterEvent("PLAYER_ENTERING_WORLD")
	rmLoader:SetScript("OnEvent", function(self)
		self:UnregisterAllEvents()
		ApplySavedOptions()
		if ns.CreateMinimapButton then
			ns.CreateMinimapButton()
		end
		if not hideCompactRaidManager then return end
		local manager = _G.CompactRaidFrameManager
		if not manager then return end
		local function RefreshAlpha()
			if manager.collapsed and not manager:IsMouseOver() then
				manager:SetAlpha(0)
			else
				manager:SetAlpha(1)
			end
		end
		manager:HookScript("OnEnter", function() manager:SetAlpha(1) end)
		manager:HookScript("OnLeave", function()
			C_Timer.After(0.8, RefreshAlpha)
		end)
		manager:HookScript("OnShow", RefreshAlpha)
		RefreshAlpha()
	end)
end

--===================================================--
-- Swing Timer Bars (oUF 14.3+ Swing Element)
--===================================================--

local function CreateSwingBars(self)
	if not enableSwingBar or not self.CreateSwingElement or not Enum or not Enum.PlayerSwingType then
		return
	end

	local swingWidth = ns.GetSize and ns.GetSize("swingWidth") or 180
	local swingHeight = ns.GetSize and ns.GetSize("swingHeight") or 10
	local swingAnchor = CreatePositionAnchor("Swing", swingWidth, swingHeight, oUF_Brun.Swing)
	local fontSize = math.max(8, SMALL_FONT_SIZE - 2)
	local direction = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.ElapsedTime

	local specs = {
		{ swingType = Enum.PlayerSwingType.Mainhand or Enum.PlayerSwingType.MainHand, label = "MH", color = { 0.9, 0.75, 0.25 }, yOffset = 0 },
		{ swingType = Enum.PlayerSwingType.Offhand or Enum.PlayerSwingType.OffHand, label = "OH", color = { 0.75, 0.52, 0.2 }, yOffset = -(swingHeight + 4) },
		{ swingType = Enum.PlayerSwingType.Ranged, label = "Ranged", color = { 0.35, 0.75, 0.95 }, yOffset = 0 },
	}

	for _, spec in ipairs(specs) do
		if spec.swingType then
			local bar = self:CreateSwingElement(spec.swingType)
			bar:SetSize(swingWidth, swingHeight)
			bar:SetPoint("TOPLEFT", swingAnchor, "TOPLEFT", 0, spec.yOffset)
			ApplyBackdrop(bar)
			bar:SetStatusBarTexture(TEXTURE)
			if ns.TrackStatusBar then ns.TrackStatusBar(bar) end
			bar:SetStatusBarColor(spec.color[1], spec.color[2], spec.color[3])
			bar.smoothing = smoothInterpolation
			if direction then
				bar.direction = direction
			end
			bar.showCombat = false
			bar.checkRange = false

			local bg = bar:CreateTexture(nil, "BORDER")
			bg:SetAllPoints()
			bg:SetTexture(TEXTURE)
			if ns.TrackBarTexture then ns.TrackBarTexture(bg) end
			bg:SetVertexColor(spec.color[1] * 0.25, spec.color[2] * 0.25, spec.color[3] * 0.25, 0.4)

			local label = bar:CreateFontString(nil, "OVERLAY")
			label:SetFont(FONT, fontSize, "OUTLINE")
			if ns.TrackFontString then ns.TrackFontString(label, fontSize) end
			label:SetPoint("LEFT", 4, 0)
			label:SetTextColor(1, 1, 1, 0.85)
			label:SetShadowOffset(1, -1)
			label:SetText(spec.label)

			local timeText = bar:CreateFontString(nil, "OVERLAY")
			timeText:SetFont(FONT, fontSize, "OUTLINE")
			if ns.TrackFontString then ns.TrackFontString(timeText, fontSize) end
			timeText:SetPoint("RIGHT", -4, 0)
			timeText:SetTextColor(1, 1, 1)
			timeText:SetShadowOffset(1, -1)
			timeText:SetJustifyH("RIGHT")
			bar.Time = timeText
		end
	end
end

--===================================================--
-- Mana Regen (5SR) & Energy Tick Spark
--===================================================--

do
	local FSR_DURATION = 5.0
	local TICK_DURATION = 2.0
	local MANA_TYPE = (Enum and Enum.PowerType and Enum.PowerType.Mana) or 0
	local ENERGY_TYPE = (Enum and Enum.PowerType and Enum.PowerType.Energy) or 3
	local SPARK_TEXTURE = "Interface\\CastingBar\\UI-CastingBar-Spark"

	local playerRef
	local powerSpark, altSpark, watcher
	local lastMana, lastEnergy
	local fsrStart, fsrEnd = 0, 0
	local tickStart, energyTickStart = 0, 0
	local activeBar, activeSpark, activeMode
	local renderedSpark, renderedBar, renderedKind, renderedBarH

	local function IsManaEnabled()
		return ns.GetOptionsDB and (ns.GetOptionsDB().enableManaRegenSpark == true) or false
	end

	local function IsEnergyEnabled()
		return ns.GetOptionsDB and (ns.GetOptionsDB().enableEnergyTickSpark == true) or false
	end

	local function HideSparks()
		if powerSpark then powerSpark:Hide() end
		if altSpark then altSpark:Hide() end
		renderedSpark, renderedBar, renderedKind, renderedBarH = nil, nil, nil, nil
	end

	local function StopUpdates()
		if watcher then
			watcher:SetScript("OnUpdate", nil)
		end
		activeBar, activeSpark, activeMode = nil, nil, nil
		HideSparks()
	end

	local function GetActiveBarAndSpark()
		if not playerRef then return nil, nil, nil end
		if testModeActive then
			local mode = IsManaEnabled() and "mana" or (IsEnergyEnabled() and "energy" or nil)
			return playerRef.Power, powerSpark, mode
		end
		local pt = UnitPowerType("player")
		if not issecretvalue(pt) then
			if pt == MANA_TYPE and IsManaEnabled() then
				return playerRef.Power, powerSpark, "mana"
			elseif pt == ENERGY_TYPE and IsEnergyEnabled() then
				return playerRef.Power, powerSpark, "energy"
			end
		end
		if playerRef.AdditionalPower and playerRef.AdditionalPower:IsShown() and IsManaEnabled() then
			return playerRef.AdditionalPower, altSpark, "mana"
		end
		return nil, nil, nil
	end

	local function SyncActiveSpark()
		activeBar, activeSpark, activeMode = GetActiveBarAndSpark()
		return activeBar, activeSpark, activeMode
	end

	local function SpellUsesMana(spellID)
		if not spellID or issecretvalue(spellID) then return false end
		if not (C_Spell and C_Spell.GetSpellPowerCost) then return false end
		local costs = C_Spell.GetSpellPowerCost(spellID)
		if not costs or issecretvalue(costs) or type(costs) ~= "table" then return false end
		for _, entry in ipairs(costs) do
			if entry and not issecretvalue(entry) and type(entry) == "table" then
				local pType = entry.type
				local cost = entry.cost
				local minCost = entry.minCost
				if pType ~= nil and not issecretvalue(pType) and pType == MANA_TYPE then
					if (cost ~= nil and not issecretvalue(cost) and cost > 0)
						or (minCost ~= nil and not issecretvalue(minCost) and minCost > 0) then
						return true
					end
				end
			end
		end
		return false
	end

	local function RenderPhase(bar, spark, kind, progress)
		local barW = bar:GetWidth() or 0
		local barH = bar:GetHeight() or 0
		if barW <= 1 or barH <= 1 then
			HideSparks()
			return
		end
		local posX = math.max(0, math.min(barW, barW * progress))
		if spark ~= renderedSpark or bar ~= renderedBar or kind ~= renderedKind or barH ~= renderedBarH then
			if spark == powerSpark and altSpark then
				altSpark:Hide()
			elseif spark == altSpark and powerSpark then
				powerSpark:Hide()
			end
			spark:SetSize(18, math.max(18, barH * 2.2))
			if kind == "fsr" then
				spark:SetVertexColor(1.0, 0.82, 0.35, 0.95)
			elseif kind == "energy" then
				spark:SetVertexColor(1.0, 0.90, 0.28, 0.92)
			else
				spark:SetVertexColor(0.60, 0.90, 1.0, 0.85)
			end
			spark:ClearAllPoints()
			spark:Show()
			renderedSpark, renderedBar, renderedKind, renderedBarH = spark, bar, kind, barH
		end
		spark:SetPoint("CENTER", bar, "LEFT", posX, 0)
	end

	local function OnUpdate()
		if (not testModeActive and UnitIsDeadOrGhost("player")) or not activeBar or not activeSpark or not activeMode then
			StopUpdates()
			return
		end
		local bar, spark, mode = activeBar, activeSpark, activeMode
		local now = GetTime()

		if testModeActive then
			local progress = (now % FSR_DURATION) / FSR_DURATION
			RenderPhase(bar, spark, mode == "energy" and "energy" or "fsr", progress)
			return
		end

		if mode == "energy" then
			local cur = UnitPower("player", ENERGY_TYPE)
			local max = UnitPowerMax("player", ENERGY_TYPE)
			if issecretvalue(cur) or issecretvalue(max) or max <= 0 or (cur >= max and not UnitAffectingCombat("player")) then
				StopUpdates()
				return
			end
			if energyTickStart <= 0 then
				energyTickStart = now
			end
			local progress = ((now - energyTickStart) % TICK_DURATION) / TICK_DURATION
			RenderPhase(bar, spark, "energy", progress)
			return
		end

		if now < fsrEnd then
			local progress = (now - fsrStart) / FSR_DURATION
			RenderPhase(bar, spark, "fsr", progress)
			return
		end

		local cur = UnitPower("player", MANA_TYPE)
		local max = UnitPowerMax("player", MANA_TYPE)
		if issecretvalue(cur) or issecretvalue(max) or max <= 0 or cur >= max then
			StopUpdates()
			return
		end

		if tickStart <= 0 or tickStart < fsrEnd then
			tickStart = fsrEnd > 0 and fsrEnd or now
		end
		local progress = ((now - tickStart) % TICK_DURATION) / TICK_DURATION
		RenderPhase(bar, spark, "mana", progress)
	end

	local function EnsureRunning()
		if watcher and not watcher:GetScript("OnUpdate") then
			watcher:SetScript("OnUpdate", OnUpdate)
		end
	end

	local function Refresh()
		if not watcher or not powerSpark then return end
		if not IsManaEnabled() and not IsEnergyEnabled() then
			StopUpdates()
			return
		end
		if testModeActive then
			local _, _, mode = SyncActiveSpark()
			if not mode then
				StopUpdates()
				return
			end
			EnsureRunning()
			OnUpdate()
			return
		end
		if UnitIsDeadOrGhost("player") then
			StopUpdates()
			return
		end
		local bar, _, mode = SyncActiveSpark()
		if not bar or not mode then
			StopUpdates()
			return
		end
		local now = GetTime()
		if mode == "energy" then
			local cur = UnitPower("player", ENERGY_TYPE)
			local max = UnitPowerMax("player", ENERGY_TYPE)
			if issecretvalue(cur) or issecretvalue(max) or max <= 0 then
				StopUpdates()
				return
			end
			lastEnergy = cur
			if cur >= max and not UnitAffectingCombat("player") then
				StopUpdates()
				return
			end
			if energyTickStart <= 0 then
				energyTickStart = now
			end
			EnsureRunning()
			OnUpdate()
			return
		end

		local cur = UnitPower("player", MANA_TYPE)
		local max = UnitPowerMax("player", MANA_TYPE)
		if not issecretvalue(cur) and not issecretvalue(max) then
			lastMana = cur
			if max <= 0 or (cur >= max and now >= fsrEnd) then
				StopUpdates()
				return
			end
		elseif now >= fsrEnd then
			StopUpdates()
			return
		end
		EnsureRunning()
		OnUpdate()
	end
	ns.RefreshManaRegenSpark = Refresh

	local function CreateSparkTex(bar)
		local tex = bar:CreateTexture(nil, "ARTWORK", nil, 7)
		tex:SetTexture(SPARK_TEXTURE)
		tex:SetBlendMode("ADD")
		tex:Hide()
		return tex
	end

	function ns.CreateManaRegenSpark(self)
		if playerRef then return end
		playerRef = self

		powerSpark = CreateSparkTex(self.Power)
		if self.AdditionalPower then
			altSpark = CreateSparkTex(self.AdditionalPower)
		end

		watcher = CreateFrame("Frame", nil, self)
		watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
		watcher:RegisterEvent("PLAYER_DEAD")
		watcher:RegisterEvent("PLAYER_ALIVE")
		watcher:RegisterEvent("PLAYER_UNGHOST")
		watcher:RegisterEvent("PLAYER_REGEN_DISABLED")
		watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
		watcher:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
		watcher:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
		watcher:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
		watcher:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

		watcher:SetScript("OnEvent", function(_, event, _, arg2, arg3)
			if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" or event == "UNIT_DISPLAYPOWER" or event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
				local curMana = UnitPower("player", MANA_TYPE)
				lastMana = (not issecretvalue(curMana)) and curMana or nil
				local curEnergy = UnitPower("player", ENERGY_TYPE)
				lastEnergy = (not issecretvalue(curEnergy)) and curEnergy or nil
				Refresh()
				return
			end

			if testModeActive then return end

			if event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT" then
				local pt = UnitPowerType("player")
				local isEnergyEvt = (arg2 == "ENERGY") or (not arg2 and not issecretvalue(pt) and pt == ENERGY_TYPE)
				local isManaEvt = (arg2 == "MANA") or (not arg2 and (issecretvalue(pt) or pt ~= ENERGY_TYPE))

				if isEnergyEvt and IsEnergyEnabled() then
					local cur = UnitPower("player", ENERGY_TYPE)
					local max = UnitPowerMax("player", ENERGY_TYPE)
					if issecretvalue(cur) or issecretvalue(max) then return end
					local now = GetTime()
					if lastEnergy ~= nil and cur > lastEnergy then
						energyTickStart = now
					end
					lastEnergy = cur
					local _, _, mode = SyncActiveSpark()
					if mode == "energy" then
						if max > 0 and (cur < max or UnitAffectingCombat("player")) then
							if energyTickStart <= 0 then energyTickStart = now end
							EnsureRunning()
							OnUpdate()
						else
							StopUpdates()
						end
					end
					if arg2 == "ENERGY" then return end
				end

				if not isManaEvt or not IsManaEnabled() then return end
				local cur = UnitPower("player", MANA_TYPE)
				local max = UnitPowerMax("player", MANA_TYPE)
				if issecretvalue(cur) or issecretvalue(max) then return end
				if max <= 0 then
					lastMana = cur
					StopUpdates()
					return
				end
				local now = GetTime()
				if lastMana ~= nil then
					if cur < lastMana then
						fsrStart = now
						fsrEnd = now + FSR_DURATION
						if SyncActiveSpark() then
							EnsureRunning()
							OnUpdate()
						end
					elseif cur > lastMana then
						tickStart = now
						if cur >= max and now >= fsrEnd then
							StopUpdates()
						elseif SyncActiveSpark() then
							EnsureRunning()
						end
					elseif cur >= max and now >= fsrEnd then
						StopUpdates()
					end
				end
				lastMana = cur
				return
			end

			if event == "UNIT_SPELLCAST_SUCCEEDED" and IsManaEnabled() then
				local cur = UnitPower("player", MANA_TYPE)
				if not issecretvalue(cur) and lastMana ~= nil then
					return
				end
				if SpellUsesMana(arg3) and SyncActiveSpark() then
					local now = GetTime()
					fsrStart = now
					fsrEnd = now + FSR_DURATION
					EnsureRunning()
					OnUpdate()
				end
			end
		end)

		if self.AdditionalPower then
			self.AdditionalPower:HookScript("OnShow", Refresh)
			self.AdditionalPower:HookScript("OnHide", Refresh)
		end

		Refresh()
	end
end

--===================================================--
-- Portrait Box (3D Model or 2D Texture, Player, Target & Party)
--===================================================--

local function CreatePortrait(self, side)
	local rawH = self:GetHeight()
	local pSize = (rawH and not issecretvalue(rawH) and rawH > 0) and rawH or height
	local portraitGap = 5
	local holder = CreateFrame("Frame", nil, self)
	holder:EnableMouse(false)
	holder:SetSize(pSize, pSize)
	ApplyBackdrop(holder)
	if side == "LEFT" then
		holder:SetPoint("TOPRIGHT", self, "TOPLEFT", -portraitGap, 0)
		holder:SetPoint("BOTTOMRIGHT", self, "BOTTOMLEFT", -portraitGap, 0)
		-- Expand the parent SecureUnitButton hit rect across the portrait so click-casting, targeting, menu, and tooltips work on it.
		if not InCombatLockdown() and self.SetHitRectInsets then
			self:SetHitRectInsets(-(pSize + portraitGap), 0, 0, 0)
		end
	else
		holder:SetPoint("TOPLEFT", self, "TOPRIGHT", portraitGap, 0)
		holder:SetPoint("BOTTOMLEFT", self, "BOTTOMRIGHT", portraitGap, 0)
		if not InCombatLockdown() and self.SetHitRectInsets then
			self:SetHitRectInsets(0, -(pSize + portraitGap), 0, 0)
		end
	end

	local bg = holder:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0.08, 0.08, 0.1, 0.85)
	holder.bg = bg

	local portrait
	if use2DPortraits then
		portrait = holder:CreateTexture(nil, "ARTWORK")
		portrait:SetAllPoints(holder)
		portrait:SetTexCoord(0.15, 0.85, 0.15, 0.85)
	else
		portrait = CreateFrame("PlayerModel", nil, holder)
		portrait:SetAllPoints(holder)
		hooksecurefunc(self, "SetAlpha", function(_, alpha)
			if portrait._brunInFallback then return end
			if portrait.SetModelAlpha and not issecretvalue(alpha) then
				portrait:SetModelAlpha(alpha)
			end
		end)
	end
	if portrait.EnableMouse then
		portrait:EnableMouse(false)
	end

	local fallbackFrame = CreateFrame("Frame", nil, holder)
	fallbackFrame:SetAllPoints(holder)
	fallbackFrame:EnableMouse(false)
	fallbackFrame:SetFrameLevel((portrait.GetFrameLevel and portrait:GetFrameLevel() or holder:GetFrameLevel()) + 1)
	fallbackFrame:Hide()

	local fallbackBg = fallbackFrame:CreateTexture(nil, "BACKGROUND")
	fallbackBg:SetAllPoints()
	fallbackBg:SetColorTexture(0.08, 0.08, 0.1, 0.95)

	local fallbackIcon = fallbackFrame:CreateTexture(nil, "ARTWORK")
	fallbackIcon:SetPoint("TOPLEFT", 1, -1)
	fallbackIcon:SetPoint("BOTTOMRIGHT", -1, 1)

	local function UpdatePortraitFallback(element, unit)
		unit = unit or self.unit or (self.GetAttribute and self:GetAttribute("unit")) or self.__unit
		local existsRaw = unit and UnitExists(unit)
		local exists = not issecretvalue(existsRaw) and (existsRaw == true)
		local connRaw = exists and UnitIsConnected(unit)
		local connected = not issecretvalue(connRaw) and (connRaw == true)
		local visRaw = connected and UnitIsVisible(unit)
		local visible = not issecretvalue(visRaw) and (visRaw == true)
		element._brunWasVisible = visible

		if not visible then
			element._brunInFallback = true
			if not use2DPortraits then
				if element.ClearModel then element:ClearModel() end
				if element.SetAlpha then element:SetAlpha(0) end
				if element.SetModelAlpha then element:SetModelAlpha(0) end
			end
			local classToken = unit and ((UnitClassBase and UnitClassBase(unit)) or select(2, UnitClass(unit)))
			local coords = (classToken and not issecretvalue(classToken) and CLASS_ICON_TCOORDS) and CLASS_ICON_TCOORDS[classToken] or nil
			if coords then
				fallbackIcon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
				fallbackIcon:SetTexCoord(coords[1] + 0.02, coords[2] - 0.02, coords[3] + 0.02, coords[4] - 0.02)
			else
				fallbackIcon:SetTexture(134400)
				fallbackIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			end
			if exists and not connected then
				fallbackIcon:SetDesaturated(true)
				fallbackIcon:SetVertexColor(0.6, 0.6, 0.6, 0.85)
			else
				fallbackIcon:SetDesaturated(false)
				fallbackIcon:SetVertexColor(1, 1, 1, 1)
			end
			fallbackFrame:Show()
		else
			local wasFallback = element._brunInFallback
			element._brunInFallback = nil
			fallbackFrame:Hide()
			if not use2DPortraits then
				if element.SetAlpha then element:SetAlpha(1) end
				if wasFallback and unit then
					if element.SetCamDistanceScale then element:SetCamDistanceScale(1) end
					if element.SetPortraitZoom then element:SetPortraitZoom(1) end
					if element.SetPosition then element:SetPosition(0, 0, 0) end
					if element.SetUnit then element:SetUnit(unit) end
				end
				if element.SetModelAlpha and self.GetAlpha then
					local alpha = self:GetAlpha()
					if not issecretvalue(alpha) then
						element:SetModelAlpha(alpha)
					end
				end
			end
		end
	end

	portrait.PostUpdate = UpdatePortraitFallback

	if self.Range then
		local prevRangePost = self.Range.PostUpdate
		self.Range.PostUpdate = function(rangeElem, object, inRange, isEligible)
			if prevRangePost then
				prevRangePost(rangeElem, object, inRange, isEligible)
			end
			local u = object and (object.unit or (object.GetAttribute and object:GetAttribute("unit")) or object.__unit)
			if u and object.Portrait then
				local visRaw = UnitIsConnected(u) and UnitIsVisible(u)
				local visNow = not issecretvalue(visRaw) and (visRaw == true)
				if visNow ~= object.Portrait._brunWasVisible and object.Portrait.ForceUpdate then
					object.Portrait:ForceUpdate()
				end
			end
		end
	end

	self.PortraitSide = side
	self.PortraitHolder = holder
	self.Portrait = portrait

	local topLevel = fallbackFrame:GetFrameLevel() + 2
	if self.BadgeOverlay then
		self.BadgeOverlay:SetFrameLevel(math.max(self.BadgeOverlay:GetFrameLevel(), topLevel))
	end
	if side == "RIGHT" then
		if self.PvPIndicator then
			self.PvPIndicator:ClearAllPoints()
			self.PvPIndicator:SetPoint("TOPLEFT", holder, "TOPRIGHT", -8, 3)
		end
	elseif side == "LEFT" then
		if self.CombatIndicator then
			self.CombatIndicator:ClearAllPoints()
			self.CombatIndicator:SetPoint("CENTER", holder, "BOTTOMLEFT", -1, 1)
		end
		if self.RestingIndicator then
			self.RestingIndicator:ClearAllPoints()
			self.RestingIndicator:SetPoint("CENTER", holder, "BOTTOMLEFT", -2, 2)
		end
	end
end

--===================================================--
-- Unit-Specific Configurations
--===================================================--

local UnitSpecific = {
	player = function(self)
		if ns.RegisterClickCastFrame then ns.RegisterClickCastFrame(self, "player") end
		local hp, pp = self.Health, self.Power
		self.fade = enableFader
		CreateCostPrediction(pp, width)

		local altPower = CreateFrame("StatusBar", nil, self)
		altPower:SetPoint("BOTTOMLEFT", hp, "TOPLEFT", 0, 28)
		altPower:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
		if ns.TrackStatusBar then ns.TrackStatusBar(altPower, "power") end
		altPower:SetSize(width, 9)
		ApplyBackdrop(altPower)
		altPower:EnableMouse(true)
		altPower.colorPower = true
		altPower.smoothing = smoothInterpolation

		local altBg = altPower:CreateTexture(nil, "BORDER")
		altBg:SetAllPoints()
		altBg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
		if ns.TrackBarTexture then ns.TrackBarTexture(altBg, "power") end
		altBg:SetAlpha(0.3)
		altPower.bg = altBg
		altPower.PostUpdateColor = PostUpdateBarColor

		local altText = altPower:CreateFontString(nil, "OVERLAY")
		SetFontSafe(altText, ns.GetFontPath and ns.GetFontPath("power") or FONT, SMALL_FONT_SIZE, "OUTLINE")
		if ns.TrackFontString then ns.TrackFontString(altText, SMALL_FONT_SIZE, "power") end
		altText:SetPoint("CENTER")
		altText:SetTextColor(1, 1, 1)
		altPower.Text = altText
		altPower.PostUpdate = function(element, _, cur, _, max)
			if not cur or not max then
				element.Text:SetText("")
				return
			end
			element.Text:SetFormattedText("%s/%s", ns.siValue(cur), ns.siValue(max))
		end
		self.AlternativePower = altPower

		local combat = (self.BadgeOverlay or pp):CreateTexture(nil, "OVERLAY", nil, 7)
		combat:SetSize(16, 16)
		combat:SetPoint("CENTER", pp, "BOTTOMLEFT", -5, -2)
		self.CombatIndicator = combat

		local function UpdatePlayerBottomOffsets()
			local gap = 0
			local secondaryBars = { self.AdditionalPower, self.Runes, self.ClassPowerBar, self.Stagger }
			for i = 1, 4 do
				local bar = secondaryBars[i]
				if bar and bar:IsShown() then
					bar:ClearAllPoints()
					bar:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3 - gap)
					gap = gap + 11
				end
			end
			if self.Castbar then
				self.Castbar:ClearAllPoints()
				self.Castbar:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -2 - gap)
				self.Castbar:SetPoint("TOPRIGHT", pp, "BOTTOMRIGHT", 0, -2 - gap)
			end
			if self.PlayerDebuffs then
				self.PlayerDebuffs:ClearAllPoints()
				self.PlayerDebuffs:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -EXPREPBARGAP - gap + 2)
				self.PlayerDebuffs:SetPoint("TOPRIGHT", pp, "BOTTOMRIGHT", 0, -EXPREPBARGAP - gap + 2)
			end
		end

		if playerClass == "DEATHKNIGHT" and oUFRuneBar then
			local runes = CreateFrame("Frame", nil, self)
			runes:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3)
			runes:SetSize(width, 7)
			ApplyBackdrop(runes)
			runes.colorSpec = true
			runes.sortOrder = "asc"

			local runeWidth = width / 6 - 0.2
			for i = 1, 6 do
				local bar = CreateFrame("StatusBar", nil, runes)
				bar:SetStatusBarTexture(TEXTURE)
				if ns.TrackStatusBar then ns.TrackStatusBar(bar) end
				bar:SetSize(runeWidth, 7)
				if i == 1 then
					bar:SetPoint("TOPLEFT")
				else
					bar:SetPoint("LEFT", runes[i - 1], "RIGHT", 0.2, 0)
				end
				runes[i] = bar
			end

			self.Runes = runes
			MODULEGAP = 11
		end

		if (ALT_POWER_BAR_PAIR_DISPLAY_INFO and ALT_POWER_BAR_PAIR_DISPLAY_INFO[playerClass])
			or playerClass == "DRUID" or playerClass == "PRIEST" or playerClass == "SHAMAN" or playerClass == "MONK" or playerClass == "EVOKER" then
			local addPower = CreateFrame("StatusBar", nil, self)
			addPower:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3)
			addPower:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
			if ns.TrackStatusBar then ns.TrackStatusBar(addPower, "power") end
			addPower:SetSize(width, 7)
			ApplyBackdrop(addPower)
			addPower:SetAlpha(0.85)
			addPower.frequentUpdates = true
			addPower.colorPower = true
			addPower.smoothing = smoothInterpolation
			CreateCostPrediction(addPower, width)

			local addBg = addPower:CreateTexture(nil, "BORDER")
			addBg:SetAllPoints()
			addBg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
			if ns.TrackBarTexture then ns.TrackBarTexture(addBg, "power") end
			addBg:SetAlpha(0.3)
			addPower.bg = addBg
			addPower.PostUpdateColor = PostUpdateBarColor

			if ALT_POWER_BAR_PAIR_DISPLAY_INFO then
				addPower.displayPairs = CopyTable(ALT_POWER_BAR_PAIR_DISPLAY_INFO)
				if playerClass == "DRUID" then
					addPower.displayPairs.DRUID = addPower.displayPairs.DRUID or {}
					addPower.displayPairs.DRUID[Enum.PowerType.Energy] = true
					addPower.displayPairs.DRUID[Enum.PowerType.Rage] = true
				end
			end

			local addText = addPower:CreateFontString(nil, "OVERLAY")
			SetFontSafe(addText, ns.GetFontPath and ns.GetFontPath("power") or FONT, SMALL_FONT_SIZE, "OUTLINE")
			if ns.TrackFontString then ns.TrackFontString(addText, SMALL_FONT_SIZE, "power") end
			addText:SetPoint("CENTER")
			addText:SetTextColor(1, 1, 1)
			addPower.Text = addText

			addPower.PostUpdate = function(element, cur, max)
				if not element:IsShown() then
					element.Text:SetText("")
					return
				end
				if issecretvalue(cur) or issecretvalue(max) then
					element.Text:SetFormattedText("%s", ns.FormatZero(cur, string.format("%s/%s", ns.siValue(cur), ns.siValue(max))))
				elseif max and max > 0 and cur ~= max then
					element.Text:SetFormattedText("%s - %d%%", ns.siValue(cur), math.floor(cur / max * 100))
				else
					element.Text:SetText("")
				end
			end

			addPower.PostVisibility = function()
				UpdatePlayerBottomOffsets()
			end

			self.AdditionalPower = addPower
		end

		if enableClassPower and playerClass == "MONK" then
			local stagger = CreateFrame("StatusBar", nil, self)
			stagger:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3)
			stagger:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
			if ns.TrackStatusBar then ns.TrackStatusBar(stagger, "power") end
			stagger:SetSize(width, 7)
			ApplyBackdrop(stagger)
			stagger.smoothing = smoothInterpolation

			local staggerBg = stagger:CreateTexture(nil, "BORDER")
			staggerBg:SetAllPoints()
			staggerBg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
			if ns.TrackBarTexture then ns.TrackBarTexture(staggerBg, "power") end
			staggerBg:SetAlpha(0.3)
			stagger.bg = staggerBg
			stagger.PostUpdateColor = PostUpdateBarColor

			local staggerText = stagger:CreateFontString(nil, "OVERLAY")
			SetFontSafe(staggerText, ns.GetFontPath and ns.GetFontPath("power") or FONT, SMALL_FONT_SIZE, "OUTLINE")
			if ns.TrackFontString then ns.TrackFontString(staggerText, SMALL_FONT_SIZE, "power") end
			staggerText:SetPoint("CENTER")
			staggerText:SetTextColor(1, 1, 1)
			stagger.Text = staggerText

			stagger.PostUpdate = function(element, cur, max)
				if not element:IsShown() or not cur then
					element.Text:SetText("")
					return
				end
				if issecretvalue(cur) or issecretvalue(max) then
					element.Text:SetFormattedText("%s", ns.FormatZero(cur, ns.siValue(cur)))
				elseif max and max > 0 and cur > 0 then
					element.Text:SetFormattedText("%s - %d%%", ns.siValue(cur), math.floor(cur / max * 100))
				else
					element.Text:SetText("")
				end
			end

			stagger.PostVisibility = function(_, isVisible)
				if not isVisible and stagger.Text then
					stagger.Text:SetText("")
				end
				UpdatePlayerBottomOffsets()
			end

			stagger:Hide()
			self.Stagger = stagger
		end

		if enableClassPower and playerClass ~= "DEATHKNIGHT" and playerClass ~= "ROGUE" and playerClass ~= "DRUID" then
			local classPowerBar = CreateFrame("Frame", nil, self)
			classPowerBar:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3)
			classPowerBar:SetSize(width, 7)
			ApplyBackdrop(classPowerBar)
			classPowerBar:Hide()
			self.ClassPowerBar = classPowerBar

			local cpGap = 2
			local classPower = {}
			for i = 1, 10 do
				local bar = CreateFrame("StatusBar", nil, classPowerBar)
				bar:SetStatusBarTexture(TEXTURE)
				if ns.TrackStatusBar then ns.TrackStatusBar(bar) end
				bar:SetHeight(7)
				if i == 1 then
					bar:SetPoint("TOPLEFT", classPowerBar, "TOPLEFT", 0, 0)
				else
					bar:SetPoint("LEFT", classPower[i - 1], "RIGHT", cpGap, 0)
				end

				local bg = bar:CreateTexture(nil, "BORDER")
				bg:SetAllPoints()
				bg:SetTexture(TEXTURE)
				if ns.TrackBarTexture then ns.TrackBarTexture(bg) end
				bg:SetAlpha(0.28)
				bar.bg = bg

				local charge = bar:CreateTexture(nil, "OVERLAY")
				charge:SetAllPoints()
				charge:SetTexture(TEXTURE)
				if ns.TrackBarTexture then ns.TrackBarTexture(charge) end
				charge:SetBlendMode("ADD")
				charge:SetVertexColor(0.35, 0.85, 1, 0.45)
				charge:Hide()
				bar.ChargeOverlay = charge

				bar:Hide()
				classPower[i] = bar
			end

			classPower.PostUpdateColor = function(element, color)
				if not color then return end
				local r, g, b = color:GetRGB()
				for i = 1, 10 do
					if element[i] and element[i].bg then
						element[i].bg:SetVertexColor(r, g, b)
					end
				end
			end

			classPower.PostUpdate = function(element, _, max, _, hasMaxChanged, _, ...)
				local validMax = max and not issecretvalue(max) and max > 0
				classPowerBar:SetShown(not not validMax)
				if validMax and (hasMaxChanged or not element._sizedMax or element._sizedMax ~= max) then
					element._sizedMax = max
					local barWidth = (width - (max - 1) * cpGap) / max
					for i = 1, 10 do
						element[i]:SetWidth(barWidth)
					end
				end
				for i = 1, 10 do
					if element[i].ChargeOverlay then
						element[i].ChargeOverlay:Hide()
					end
				end
				for i = 1, select("#", ...) do
					local chargedIndex = select(i, ...)
					if chargedIndex and not issecretvalue(chargedIndex) and element[chargedIndex] and element[chargedIndex].ChargeOverlay then
						element[chargedIndex].ChargeOverlay:Show()
					end
				end
				UpdatePlayerBottomOffsets()
			end

			classPower.PostVisibility = function(_, isVisible)
				classPowerBar:SetShown(not not isVisible)
				UpdatePlayerBottomOffsets()
			end

			self.ClassPower = classPower
		end

		if not isMaxLevel then
			local resting = (self.BadgeOverlay or pp):CreateTexture(nil, "OVERLAY", nil, 7)
			resting:SetSize(25, 20)
			resting:SetPoint("BOTTOMLEFT", pp, "BOTTOMLEFT", -15, -10)
			self.RestingIndicator = resting
		end

		if layout.playerShowBuffs then
			local buffs = CreateAuraWidget(self, "HELPFUL", width, layout.playerBuffsSize, layout.playerBuffSpacing, "LEFT", "UP")
			buffs:SetPoint("BOTTOMRIGHT", hp, "TOPRIGHT", 0, 4)
		end
		if layout.playerShowDebuffs then
			local debuffs = CreateAuraWidget(self, "HARMFUL", width, layout.playerDebuffSize, layout.playerDebuffSpacing, "LEFT", "DOWN")
			debuffs:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -EXPREPBARGAP - MODULEGAP + 2)
			debuffs:SetPoint("TOPRIGHT", pp, "BOTTOMRIGHT", 0, -EXPREPBARGAP - MODULEGAP + 2)
			self.PlayerDebuffs = debuffs
		end
		if layout.playerCastBar then
			CreateCastbar(self, pp, -2 - MODULEGAP, true)
		end
		CreatePrivateAuras(self, 20, "BOTTOMRIGHT", hp, "TOPRIGHT", 0, layout.playerShowBuffs and 30 or 4, "LEFT")
		CreateTotemBar(self)
		CreateSwingBars(self)
		if ns.CreateManaRegenSpark then
			ns.CreateManaRegenSpark(self)
		end
		if showPortraits then
			CreatePortrait(self, "LEFT")
		end
		UpdatePlayerBottomOffsets()
	end,

	pet = function(self)
		self.fade = enableFader
		self.Health.colorHappiness = true

		if layout.petShowAura then
			local auras = CreateAuraWidget(self, "HELPFUL", layout.petWidth, layout.petHeight, 2, "LEFT", "DOWN")
			auras:SetPoint("TOPRIGHT", self, "TOPLEFT", -3, 0)
		end

		if layout.petCastBar then
			CreateCastbar(self, self.Power or self.Health, -2, false)
		end

		if ns.GetOptionsDB().petShowDebuffs == true then
			local petDebuffSize = math.max(12, layout.petHeight)
			local debuffs = CreateAuraWidget(self, "HARMFUL", layout.petWidth, petDebuffSize, 2, "RIGHT", "DOWN")
			debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, layout.petCastBar and -18 or -4)
			self.PetDebuffs = debuffs
		end
	end,

	target = function(self)
		if ns.RegisterClickCastFrame then ns.RegisterClickCastFrame(self, "target") end
		local hp, pp = self.Health, self.Power

		local function UpdateTargetBottomOffsets()
			local gap = (self.ComboPowerBar and self.ComboPowerBar:IsShown()) and 11 or 0
			if self.Castbar then
				self.Castbar:ClearAllPoints()
				self.Castbar:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -2 - gap)
				self.Castbar:SetPoint("TOPRIGHT", pp, "BOTTOMRIGHT", 0, -2 - gap)
			end
			if self.TargetDebuffs then
				self.TargetDebuffs:ClearAllPoints()
				self.TargetDebuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -EXPREPBARGAP - gap)
			end
		end

		local cpWatcher
		if enableClassPower and (playerClass == "ROGUE" or playerClass == "DRUID") then
			cpWatcher = CreateFrame("Frame", nil, self)
			if useComboDots then
				self.CPoints = {}
				for i = 1, 5 do
					local dot = pp:CreateTexture(nil, "OVERLAY")
					dot:SetTexture(COMBO)
					dot:Hide()
					if i == 1 then
						dot:SetSize(10, 10)
						dot:SetPoint("CENTER", pp, "CENTER", 30, -1)
						dot:SetVertexColor(1, 84 / 255, 0)
					else
						local sz = 10 + (i * 0.5)
						dot:SetSize(sz, sz)
						dot:SetPoint("RIGHT", self.CPoints[i - 1], "LEFT", -2, 0)
					end
					self.CPoints[i] = dot
				end
				self.CPoints[2]:SetVertexColor(1, 162 / 255, 0)
				self.CPoints[3]:SetVertexColor(1, 246 / 255, 0)
				self.CPoints[4]:SetVertexColor(204 / 255, 1, 0)
				self.CPoints[5]:SetVertexColor(76 / 255, 236 / 255, 0)

				cpWatcher.CPoints = self.CPoints
				cpWatcher:RegisterUnitEvent("UNIT_POWER_UPDATE", "player", "vehicle")
				cpWatcher:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player", "vehicle")
				cpWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
				cpWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
			else
				local comboBar = CreateFrame("Frame", nil, self)
				comboBar:SetPoint("TOPLEFT", pp, "BOTTOMLEFT", 0, -3)
				comboBar:SetSize(ns.GetSize and ns.GetSize("targetWidth") or width, 7)
				ApplyBackdrop(comboBar)
				comboBar:Hide()
				self.ComboPowerBar = comboBar

				local cpColor = oUF.colors.power and oUF.colors.power.COMBO_POINTS
				local r, g, b = 1, 0.96, 0.41
				if cpColor then
					if cpColor.GetRGB then
						r, g, b = cpColor:GetRGB()
					elseif cpColor[1] then
						r, g, b = cpColor[1], cpColor[2], cpColor[3]
					end
				end

				local cpGap = 2
				local bars = {}
				for i = 1, 10 do
					local bar = CreateFrame("StatusBar", nil, comboBar)
					bar:SetStatusBarTexture(TEXTURE)
					if ns.TrackStatusBar then ns.TrackStatusBar(bar) end
					bar:SetHeight(7)
					bar:SetMinMaxValues(0, 1)
					bar:SetValue(0)
					bar:SetStatusBarColor(r, g, b)
					if i == 1 then
						bar:SetPoint("TOPLEFT", comboBar, "TOPLEFT", 0, 0)
					else
						bar:SetPoint("LEFT", bars[i - 1], "RIGHT", cpGap, 0)
					end

					local bg = bar:CreateTexture(nil, "BORDER")
					bg:SetAllPoints()
					bg:SetTexture(TEXTURE)
					if ns.TrackBarTexture then ns.TrackBarTexture(bg) end
					bg:SetAlpha(0.28)
					bg:SetVertexColor(r, g, b)
					bar.bg = bg

					local charge = bar:CreateTexture(nil, "OVERLAY")
					charge:SetAllPoints()
					charge:SetTexture(TEXTURE)
					if ns.TrackBarTexture then ns.TrackBarTexture(charge) end
					charge:SetBlendMode("ADD")
					charge:SetVertexColor(0.35, 0.85, 1, 0.45)
					charge:Hide()
					bar.ChargeOverlay = charge

					bar:Hide()
					bars[i] = bar
				end
				comboBar.bars = bars

				cpWatcher.ComboPowerBar = comboBar
				cpWatcher.UpdateTargetBottomOffsets = UpdateTargetBottomOffsets
				cpWatcher:RegisterUnitEvent("UNIT_POWER_UPDATE", "player", "vehicle")
				cpWatcher:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player", "vehicle")
				cpWatcher:RegisterUnitEvent("UNIT_MAXPOWER", "player", "vehicle")
				cpWatcher:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player", "vehicle")
				pcall(cpWatcher.RegisterUnitEvent, cpWatcher, "UNIT_POWER_POINT_CHARGE", "player", "vehicle")
				cpWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
				cpWatcher:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
				cpWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
			end
			cpWatcher:SetScript("OnEvent", UpdateTargetComboPoints)
		end

		if layout.targetCastBar then
			CreateCastbar(self, pp, -2, false)
		end
		local tW = ns.GetSize and ns.GetSize("targetWidth") or width
		if layout.targetShowBuffs then
			local buffs = CreateAuraWidget(self, "HELPFUL", tW, layout.targetBuffSize, layout.targetBuffSpacing, "LEFT", "UP")
			buffs:SetPoint("BOTTOMRIGHT", hp, "TOPRIGHT", 0, 4)
		end
		if layout.targetShowDebuffs then
			local debuffs = CreateAuraWidget(self, "TARGET_DEBUFFS", tW, layout.targetDebuffSize, layout.targetDebuffSpacing, "RIGHT", "DOWN")
			debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -EXPREPBARGAP)
			self.TargetDebuffs = debuffs
		end
		if showPortraits then
			CreatePortrait(self, "RIGHT")
		end

		local threatBar = CreateFrame("StatusBar", nil, self)
		threatBar:SetSize(52, 13)
		threatBar:SetPoint("BOTTOMLEFT", hp, "TOPLEFT", 0, 4)
		ApplyBackdrop(threatBar)
		threatBar:SetStatusBarTexture(TEXTURE)
		if ns.TrackStatusBar then ns.TrackStatusBar(threatBar) end
		threatBar:SetMinMaxValues(0, 100)
		threatBar:SetValue(0)
		threatBar:SetFrameLevel(hp:GetFrameLevel() + 4)
		threatBar:Hide()

		local threatBg = threatBar:CreateTexture(nil, "BORDER")
		threatBg:SetAllPoints()
		threatBg:SetTexture(TEXTURE)
		if ns.TrackBarTexture then ns.TrackBarTexture(threatBg) end
		threatBg:SetAlpha(0.28)
		threatBar.bg = threatBg

		local threatText = threatBar:CreateFontString(nil, "OVERLAY")
		threatText:SetFont(FONT, math.max(9, SMALL_FONT_SIZE - 2), "OUTLINE")
		if ns.TrackFontString then ns.TrackFontString(threatText, math.max(9, SMALL_FONT_SIZE - 2)) end
		threatText:SetPoint("CENTER", 0, 0)
		threatText:SetTextColor(1, 1, 1)
		threatBar.text = threatText

		local tw = CreateFrame("Frame", nil, self)
		tw.ThreatBar = threatBar
		self.ThreatBar = threatBar
		targetThreatWatcher = tw
		tw:RegisterEvent("UNIT_THREAT_LIST_UPDATE")
		tw:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
		tw:RegisterEvent("PLAYER_TARGET_CHANGED")
		tw:RegisterEvent("PLAYER_REGEN_ENABLED")
		tw:RegisterEvent("PLAYER_ENTERING_WORLD")
		tw:SetScript("OnEvent", UpdateTargetThreat)
		UpdateTargetThreat(tw)

		if cpWatcher then
			UpdateTargetComboPoints(cpWatcher, "PLAYER_ENTERING_WORLD")
		else
			UpdateTargetBottomOffsets()
		end
	end,

	party = function(self)
		if ns.RegisterClickCastFrame then ns.RegisterClickCastFrame(self) end
		if ns.RegisterTargetHighlightFrame then ns.RegisterTargetHighlightFrame(self) end
		local hp = self.Health
		local debuffPos = ns.GetPartyDebuffPosition and ns.GetPartyDebuffPosition() or "right"
		local showPartyCast = (ns.GetOptionsDB().partyCastBar == true)
		if showPartyCast then
			CreateCastbar(self, self.Power, -2, false)
		end
		if layout.partyShowBuffs then
			local buffs = CreateAuraWidget(self, "HELPFUL", layout.partyWidth, layout.partyBuffSize, layout.partyBuffSpacing, "RIGHT", "UP")
			buffs:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 4)
		end
		if layout.partyShowDebuffs then
			local debuffs = CreateAuraWidget(self, "HARMFUL", layout.partyWidth, layout.partyDebuffSize, layout.partyDebuffSpacing, "RIGHT", "DOWN")
			if debuffPos == "below" then
				debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, showPartyCast and -18 or -4)
			else
				local yOff = math.max(0, math.floor((layout.partyHeight - layout.partyDebuffSize) / 2))
				debuffs:SetPoint("TOPLEFT", self, "TOPRIGHT", 8, -yOff)
			end
			self.PartyDebuffs = debuffs
		end

		local badgeParent = self.BadgeOverlay or hp
		local combat = badgeParent:CreateTexture(nil, "OVERLAY", nil, 7)
		combat:SetSize(16, 16)
		combat:SetPoint("CENTER", self.Power or self, "BOTTOMLEFT", -5, -2)
		self.CombatIndicator = combat

		local lfdrole = badgeParent:CreateTexture(nil, "OVERLAY", nil, 6)
		lfdrole:SetSize(14, 14)
		lfdrole:SetPoint("CENTER", self, "BOTTOMRIGHT", 1, 2)
		self.GroupRoleIndicator = lfdrole

		local readycheck = badgeParent:CreateTexture(nil, "OVERLAY", nil, 6)
		readycheck:SetSize(18, 18)
		readycheck:SetPoint("CENTER")
		self.ReadyCheckIndicator = readycheck

		local resurrect = badgeParent:CreateTexture(nil, "OVERLAY", nil, 6)
		resurrect:SetSize(20, 20)
		resurrect:SetPoint("CENTER")
		self.ResurrectIndicator = resurrect

		local summon = badgeParent:CreateTexture(nil, "OVERLAY", nil, 6)
		summon:SetSize(22, 22)
		summon:SetPoint("CENTER")
		self.SummonIndicator = summon

		if layout.partyShowDebuffs and debuffPos == "right" then
			CreatePrivateAuras(self, 18, "TOPLEFT", self, "BOTTOMLEFT", 0, showPartyCast and -18 or -4, "RIGHT")
		else
			CreatePrivateAuras(self, 18, "LEFT", self, "RIGHT", 6, 0, "RIGHT")
		end
		if ns.GetOptionsDB().showPartyPortraits == true then
			CreatePortrait(self, "LEFT")
		end
	end,

	partypet = function(self)
		if ns.RegisterClickCastFrame then ns.RegisterClickCastFrame(self) end
		if ns.RegisterTargetHighlightFrame then ns.RegisterTargetHighlightFrame(self) end
	end,

	focus = function(self)
		if ns.RegisterClickCastFrame then ns.RegisterClickCastFrame(self, "focus") end
		if layout.focusCastBar then
			CreateCastbar(self, self.Power, -2, false)
		end
		if layout.focusShowBuffs then
			local buffs = CreateAuraWidget(self, "HELPFUL", layout.focusWidth, layout.focusBuffSize, layout.focusBuffSpacing, "LEFT", "UP")
			buffs:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 4)
		end
		if layout.focusShowDebuffs then
			local debuffs = CreateAuraWidget(self, "TARGET_DEBUFFS", layout.focusWidth, layout.focusDebuffSize, layout.focusDebuffSpacing, "RIGHT", "DOWN")
			debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -EXPREPBARGAP)
		end
	end,

	boss = function(self)
		local opts = ns.GetOptionsDB()
		local bW = ns.GetSize and ns.GetSize("bossWidth") or layout.partyWidth
		local showBossCast = (opts.bossCastBar ~= false)
		if showBossCast then
			CreateCastbar(self, self.Power, -2, false)
		end
		if opts.bossShowBuffs ~= false then
			local buffs = CreateAuraWidget(self, "HELPFUL", bW, layout.partyBuffSize, layout.partyBuffSpacing, "LEFT", "UP")
			buffs:SetPoint("BOTTOMRIGHT", self.Health, "TOPRIGHT", 0, 4)
		end
		if opts.bossShowDebuffs ~= false then
			local debuffs = CreateAuraWidget(self, "TARGET_DEBUFFS", bW, layout.partyDebuffSize, layout.partyDebuffSpacing, "RIGHT", "DOWN")
			debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, showBossCast and -18 or -4)
		end
	end,

	arena = function(self)
		self:SetAttribute("oUF-enableArenaPrep", false)
		local aW = ns.GetSize and ns.GetSize("arenaWidth") or layout.partyWidth
		CreateCastbar(self, self.Power, -2, false)
		local buffs = CreateAuraWidget(self, "HELPFUL", aW, layout.partyBuffSize, layout.partyBuffSpacing, "LEFT", "UP")
		buffs:SetPoint("BOTTOMRIGHT", self.Health, "TOPRIGHT", 0, 4)
		local debuffs = CreateAuraWidget(self, "TARGET_DEBUFFS", aW, layout.partyDebuffSize, layout.partyDebuffSpacing, "RIGHT", "DOWN")
		debuffs:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -18)
	end,
}

local function Shared(self, unit, isSingle)
	unit = unit and unit:gsub("%d+$", "") or unit
	local isPartySubUnit = (unit == "partypet" or unit == "partytarget")
	local isTargetTarget = (unit == "targettarget" or unit == "targettargettarget" or unit == "focustarget")
	local hasPowerBar = not isPartySubUnit
	local fontSize = (isTargetTarget or isPartySubUnit) and SMALL_FONT_SIZE or FONT_SIZE

	local frameWidth, frameHeight = width, height
	local hpHeight = height * 0.6
	if unit == "focustarget" then
		frameWidth, frameHeight = layout.partyPetAndTargetWidth + 30, layout.focusHeight
		hpHeight = layout.focusHeight * 0.6
	elseif unit == "target" then
		frameWidth = ns.GetSize and ns.GetSize("targetWidth") or width
		frameHeight = ns.GetSize and ns.GetSize("targetHeight") or height
		hpHeight = frameHeight * 0.6
	elseif isTargetTarget then
		frameWidth, frameHeight = layout.targetTargetWidth, layout.targetTargetHeight
		hpHeight = layout.targetTargetHeight * 0.6
	elseif unit == "pet" then
		frameWidth, frameHeight = layout.petWidth, layout.petHeight
		hpHeight = layout.petHeight * 0.8
	elseif unit == "focus" then
		frameWidth, frameHeight = layout.focusWidth, layout.focusHeight
		hpHeight = layout.focusHeight * 0.6
	elseif isPartySubUnit then
		frameWidth = ns.GetSize and ns.GetSize("partyPetWidth") or layout.partyPetAndTargetWidth
		frameHeight = ns.GetSize and ns.GetSize("partyPetHeight") or layout.partyPetAndTargetHeight
		hpHeight = frameHeight
	elseif unit == "party" then
		frameWidth, frameHeight = layout.partyWidth, layout.partyHeight
		hpHeight = layout.partyHeight * 0.6
	elseif unit == "boss" then
		frameWidth = ns.GetSize and ns.GetSize("bossWidth") or layout.partyWidth
		frameHeight = ns.GetSize and ns.GetSize("bossHeight") or layout.partyHeight
		hpHeight = frameHeight * 0.6
	elseif unit == "arena" then
		frameWidth = ns.GetSize and ns.GetSize("arenaWidth") or layout.partyWidth
		frameHeight = ns.GetSize and ns.GetSize("arenaHeight") or layout.partyHeight
		hpHeight = frameHeight * 0.6
	end

	self:SetScript("OnEnter", UnitFrameOnEnter)
	self:SetScript("OnLeave", UnitFrameOnLeave)
	self:RegisterForClicks("AnyUp")

	ApplyBackdrop(self)
	self:SetSize(frameWidth, frameHeight)
	if (unit == "party" or unit == "partypet" or unit == "raid" or not isSingle) and unit ~= "partytarget" then
		self.Range = {
			insideAlpha = 1,
			outsideAlpha = ns.GetRangeAlpha and ns.GetRangeAlpha() or 0.45,
		}
	end

	local hp = CreateFrame("StatusBar", nil, self)
	hp:SetPoint("TOPRIGHT")
	hp:SetPoint("TOPLEFT")
	hp:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
	if ns.TrackStatusBar then ns.TrackStatusBar(hp, "health") end
	hp:SetHeight(hpHeight)
	hp:SetAlpha(ns.GetBarAlpha and ns.GetBarAlpha() or 0.8)
	if ns.TrackHealthBar then ns.TrackHealthBar(hp) end
	hp.colorDisconnected = true
	hp.colorTapping = true
	hp.colorClass = (healthColorMode ~= "blizzard") or (healthColorPlayerOnly and unit ~= "player")
	hp.colorReaction = true
	hp.colorHealth = true
	hp.smoothing = smoothInterpolation
	hp.PostUpdateColor = PostUpdateBarColor
	self.Health = hp

	if enableHealthPrediction and not isPartySubUnit and not isTargetTarget then
		CreateHealthPrediction(self)
	end

	if (not isPartySubUnit or unit == "partypet") and not isTargetTarget then
		self._isPartyPet = (unit == "partypet")
		self.ThreatIndicator = {
			IsObjectType = nop,
			Show = nop,
			Hide = nop,
			PostUpdate = PostUpdateThreat,
		}
	end

	local hpbg = hp:CreateTexture(nil, "BORDER")
	hpbg:SetAllPoints(self)
	hpbg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
	if ns.TrackBarTexture then ns.TrackBarTexture(hpbg, "health") end
	hpbg:SetAlpha(0.3)
	hp.bg = hpbg

	local hpp = hp:CreateFontString(nil, "OVERLAY")
	SetFontSafe(hpp, ns.GetFontPath and ns.GetFontPath("health") or FONT, fontSize, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(hpp, fontSize, "health") end
	hpp:SetPoint("RIGHT", -1, 0)
	hpp:SetTextColor(1, 1, 1)
	hp.value = hpp
	self:Tag(hpp, unit == "pet" and "[brunhppp]" or (isPartySubUnit and "[brunraid_status]" or "[brunhp]"))

	if hasPowerBar then
		local pp = CreateFrame("StatusBar", nil, self)
		pp:SetPoint("TOPRIGHT", hp, "BOTTOMRIGHT", 0, -1)
		pp:SetPoint("TOPLEFT", hp, "BOTTOMLEFT", 0, -1)
		-- Anchor bottom to self so hp + 1px divider + pp stays flush within frameHeight.
		pp:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 0, 0)
		pp:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, 0)
		pp:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
		if ns.TrackStatusBar then ns.TrackStatusBar(pp, "power") end
		pp.frequentUpdates = true
		pp.colorDisconnected = true
		pp.colorTapping = true
		pp.colorPower = true
		pp.smoothing = smoothInterpolation
		pp.PostUpdateColor = PostUpdateBarColor
		self.Power = pp

		local ppbg = pp:CreateTexture(nil, "BORDER")
		ppbg:SetAllPoints()
		ppbg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("power") or TEXTURE)
		if ns.TrackBarTexture then ns.TrackBarTexture(ppbg, "power") end
		ppbg:SetAlpha(0.3)
		pp.bg = ppbg

		if unit ~= "pet" then
			local ppp = pp:CreateFontString(nil, "OVERLAY")
			SetFontSafe(ppp, ns.GetFontPath and ns.GetFontPath("power") or FONT, fontSize, "OUTLINE")
			if ns.TrackFontString then ns.TrackFontString(ppp, fontSize, "power") end
			ppp:SetPoint("RIGHT", -1, 0)
			ppp:SetTextColor(1, 1, 1)
			pp.value = ppp
			self:Tag(ppp, "[brunpp]")

			if not (unit == "player" and hideSelfInfo and isMaxLevel) then
				local info = pp:CreateFontString(nil, "OVERLAY")
				info:SetPoint("LEFT", 2, 0)
				info:SetPoint("RIGHT", ppp, "LEFT", -4, 0)
				info:SetWordWrap(false)
				info:SetJustifyH("LEFT")
				SetFontSafe(info, ns.GetFontPath and ns.GetFontPath("power") or FONT, fontSize, "OUTLINE")
				if ns.TrackFontString then ns.TrackFontString(info, fontSize, "power") end
				info:SetTextColor(1, 1, 1)
				self.Info = info
				self:Tag(info, "L[difficulty][level]|cffffffff[shortclassification] [smarterrace]|r[brunclass]")
			end
		end
	end

	local isSmall = isPartySubUnit or isTargetTarget
	local badgeOverlay = CreateFrame("Frame", nil, self)
	badgeOverlay:SetAllPoints(self)
	badgeOverlay:SetFrameLevel(hp:GetFrameLevel() + 6)
	self.BadgeOverlay = badgeOverlay

	if unit == "player" or unit == "target" or unit == "party" then
		local leader = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		leader:SetSize(14, 14)
		leader:SetPoint("CENTER", hp, "TOP", 0, 1)
		self.LeaderIndicator = leader

		local masterlooter = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		masterlooter:SetSize(14, 14)
		masterlooter:SetPoint("CENTER", hp, "TOP", 14, 1)
		self.MasterLooterIndicator = masterlooter

		local assistant = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		assistant:SetSize(14, 14)
		assistant:SetPoint("CENTER", hp, "TOP", 0, 1)
		self.AssistantIndicator = assistant

		local raidrole = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		raidrole:SetSize(14, 14)
		raidrole:SetPoint("CENTER", hp, "TOP", -28, 1)
		self.RaidRoleIndicator = raidrole
	end

	local ricon = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
	ricon:SetSize(14, 14)
	ricon:SetPoint("CENTER", hp, "TOP", -14, 1)
	self.RaidTargetIndicator = ricon

	local pvp = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 7)
	if isSmall then
		pvp:SetSize(18, 18)
		pvp:SetPoint("TOPLEFT", self, "TOPRIGHT", -5, 2)
	else
		pvp:SetSize(30, 30)
		pvp:SetPoint("TOPLEFT", self, "TOPRIGHT", -8, 3)
	end
	self.PvPIndicator = pvp

	if unit ~= "player" and unit ~= "pet" and unit ~= "party" then
		local classification = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		classification:SetSize(isSmall and 14 or 20, isSmall and 14 or 20)
		classification.isSmall = isSmall
		self.ClassificationIndicator = classification

		local quest = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
		quest:SetSize(isSmall and 14 or 18, isSmall and 14 or 18)
		quest:SetPoint("CENTER", self, "TOPLEFT", 0, 0)
		self.QuestIndicator = quest
	end

	if unit == "party" or unit == "target" or unit == "focus" then
		local phase = CreateFrame("Frame", nil, badgeOverlay)
		phase:SetSize(16, 16)
		phase:SetPoint("CENTER", hp, "TOP", 28, 1)
		phase:EnableMouse(true)
		local phaseIcon = phase:CreateTexture(nil, "OVERLAY")
		phaseIcon:SetAllPoints()
		phase.Icon = phaseIcon
		self.PhaseIndicator = phase
	end

	local name = hp:CreateFontString(nil, "OVERLAY")
	name:SetPoint("LEFT", 2, 0)
	name:SetPoint("RIGHT", hpp, "LEFT", -4, 0)
	name:SetWordWrap(false)
	name:SetJustifyH("LEFT")
	SetFontSafe(name, ns.GetFontPath and ns.GetFontPath("health") or FONT, fontSize, "OUTLINE")
	if ns.TrackFontString then ns.TrackFontString(name, fontSize, "health") end
	self.Name = name
	local nameTag = "[NormalName] [afkdnd]"
	if isPartySubUnit then
		nameTag = "[ShortName]"
	elseif unit == "player" and hideSelfInfo and isMaxLevel then
		nameTag = "[afkdnd]"
	elseif unit == "pet" and playerClass == "HUNTER" and C_PetInfo and C_PetInfo.GetPetHappiness then
		nameTag = "[happiness]"
	end
	self:Tag(name, nameTag)

	local hl = self:CreateTexture(nil, "HIGHLIGHT")
	hl:SetPoint("TOPLEFT", 0, -1)
	hl:SetPoint("BOTTOMRIGHT", 0, -1)
	hl:SetBlendMode("ADD")
	hl:SetTexture(HIGHLIGHT)
	self.Highlight = hl

	if UnitSpecific[unit] then
		return UnitSpecific[unit](self)
	end
end

ns.FONT = FONT
ns.TEXTURE = TEXTURE
ns.HIGHLIGHT = HIGHLIGHT
ns.FONT_SIZE = FONT_SIZE
ns.SMALL_FONT_SIZE = SMALL_FONT_SIZE
ns.RAID_FONT_SIZE = RAID_FONT_SIZE
ns.raidWidth = layout.raidWidth
ns.raidHeight = layout.raidHeight
ns.defaultRaidPoint = oUF_Brun.Raid
ns.smoothInterpolation = smoothInterpolation
ns.ApplyBackdrop = ApplyBackdrop
ns.ApplyEdgeBackdrop = ApplyEdgeBackdrop
ns.ApplyBackdropBorderSize = ApplyBackdropBorderSize
ns.PostUpdateBarColor = PostUpdateBarColor
ns.PostUpdateThreat = PostUpdateThreat
ns.ApplyThreatSettings = ApplyThreatSettings
ns.UnitFrameOnEnter = UnitFrameOnEnter
ns.UnitFrameOnLeave = UnitFrameOnLeave
ns.CreateCastbar = CreateCastbar
ns.CreateHealthPrediction = CreateHealthPrediction
ns.CreateAuraWidget = CreateAuraWidget
ns.RenderTestDebuffIcons = RenderTestDebuffIcons
ns.ApplyTestDebuffs = ApplyTestDebuffs
ns.CreatePrivateAuras = CreatePrivateAuras
ns.CreatePositionAnchor = CreatePositionAnchor
ns.ApplySavedOptions = ApplySavedOptions
ns.ApplyPartySpacing = ApplyPartySpacing
ns.ApplyPartyDebuffPosition = ApplyPartyDebuffPosition
ns.ApplyBossSpacing = ApplyBossSpacing
ns.ApplyFaderSettings = ApplyFaderSettings
ns.ApplyRangeAlpha = ApplyRangeAlpha
ns.ApplySmoothBars = ApplySmoothBars
ns.ApplyHealthColors = ApplyHealthColors
ns.GetHealthColorMode = function() return healthColorMode end
ns.UseClassHealthColor = function() return (healthColorMode ~= "blizzard") or healthColorPlayerOnly end
ns.GetHealthBarColorForClass = function(classToken)
	if healthColorPlayerOnly then
		return ns.GetDefaultClassColor(classToken)
	end
	if healthColorMode == "blizzard" then
		return 0.2, 0.76, 0.2
	end
	local colorObj = classToken and oUF.colors and oUF.colors.class and oUF.colors.class[classToken]
	if colorObj then
		if colorObj.GetRGB then
			return colorObj:GetRGB()
		elseif colorObj[1] then
			return colorObj[1], colorObj[2], colorObj[3]
		end
	end
	return ns.GetDefaultClassColor(classToken)
end
ns.ToggleTestFrames = ToggleTestFrames
ns.IsTestModeActive = function() return testModeActive end
ns.IsMoversUnlocked = function() return manualMoversUnlocked end
ns.ToggleMovers = function()
	if InCombatLockdown() then return end
	manualMoversUnlocked = not manualMoversUnlocked
	UpdateEditModeMovers()
end
ns.ResetDefaults = function()
	table.wipe(ns.GetOptionsDB())
	if ns.InvalidateProfileCache then ns.InvalidateProfileCache() end
	table.wipe(ns.GetPositionsDB())
	if ns.GetClassColorsDB then table.wipe(ns.GetClassColorsDB()) end
	if ns.GetClickCastDB then table.wipe(ns.GetClickCastDB()) end
	local freshOpts = ns.GetOptionsDB()
	for _, mover in pairs(movers) do
		mover.anchor:ClearAllPoints()
		mover.anchor:SetPoint(unpack(mover.defaultPoint))
	end
	ApplySavedOptions()
	return freshOpts
end
ns.IsRaidFramesEnabled = function() return showRaidFrames end
ns.IsHealthPredictionEnabled = function() return enableHealthPrediction end
ns.IsThreatHighlightEnabled = function() return enableThreatHighlight end
ns.IsDispelHighlightEnabled = function() return highlightDispellableDebuffs end

oUF:RegisterStyle("Brun", Shared)

local function SpawnFrames(self)
	if InCombatLockdown() then
		local defer = CreateFrame("Frame")
		defer:RegisterEvent("PLAYER_REGEN_ENABLED")
		defer:SetScript("OnEvent", function(f)
			f:UnregisterAllEvents()
			SpawnFrames(self)
		end)
		return
	end

	ApplySavedOptions()
	self:SetActiveStyle("Brun")

	local playerAnchor = CreatePositionAnchor("Player", width, height, oUF_Brun.Player)
	self:Spawn("player", "oUF_player"):SetPoint("CENTER", playerAnchor, "CENTER", 0, 0)

	local targetW = ns.GetSize and ns.GetSize("targetWidth") or width
	local targetH = ns.GetSize and ns.GetSize("targetHeight") or height
	local targetAnchor = CreatePositionAnchor("Target", targetW, targetH, oUF_Brun.Target)
	self:Spawn("target", "oUF_target"):SetPoint("CENTER", targetAnchor, "CENTER", 0, 0)

	if showTargetTarget then
		local totAnchor = CreatePositionAnchor("ToT", layout.targetTargetWidth, layout.targetTargetHeight, oUF_Brun.ToT)
		self:Spawn("targettarget", "oUF_TargetTarget"):SetPoint("CENTER", totAnchor, "CENTER", 0, 0)
	end

	if showTargetTargetTarget then
		local tototAnchor = CreatePositionAnchor("ToToT", layout.targetTargetWidth, layout.targetTargetHeight, oUF_Brun.ToToT)
		self:Spawn("targettargettarget", "oUF_ToToT"):SetPoint("CENTER", tototAnchor, "CENTER", 0, 0)
	end

	local focusAnchor = CreatePositionAnchor("Focus", layout.focusWidth, layout.focusHeight, oUF_Brun.Focus)
	self:Spawn("focus", "oUF_Focus"):SetPoint("CENTER", focusAnchor, "CENTER", 0, 0)

	local focusTargetAnchor = CreatePositionAnchor("FocusTarget", layout.partyPetAndTargetWidth + 30, layout.focusHeight, oUF_Brun.FocusTarget)
	self:Spawn("focustarget", "oUF_FocusTarget"):SetPoint("CENTER", focusTargetAnchor, "CENTER", 0, 0)

	local petDefault = showPortraits and { "RIGHT", "oUF_player", "LEFT", -(height + 20), 0 } or oUF_Brun.Pet
	local petAnchor = CreatePositionAnchor("Pet", layout.petWidth, layout.petHeight, petDefault)
	self:Spawn("pet", "oUF_Pet"):SetPoint("CENTER", petAnchor, "CENTER", 0, 0)

	if showBossFrames and MAX_BOSS_FRAMES then
		bossSpacing = ns.GetBossSpacing and ns.GetBossSpacing() or 48
		local bossW = ns.GetSize and ns.GetSize("bossWidth") or layout.partyWidth
		local bossH = ns.GetSize and ns.GetSize("bossHeight") or layout.partyHeight
		local bossGroupHeight = MAX_BOSS_FRAMES * bossH + (MAX_BOSS_FRAMES - 1) * bossSpacing
		local bossAnchor = CreatePositionAnchor("Boss", bossW, bossGroupHeight, oUF_Brun.Boss)
		bossAnchorRef = bossAnchor
		local prevBoss
		for i = 1, MAX_BOSS_FRAMES do
			local boss = self:Spawn("boss" .. i, "oUF_Boss" .. i)
			if prevBoss then
				boss:SetPoint("TOPRIGHT", prevBoss, "BOTTOMRIGHT", 0, -bossSpacing)
			else
				boss:SetPoint("TOPRIGHT", bossAnchor, "TOPRIGHT", 0, 0)
			end
			prevBoss = boss
		end
	end

	if ns.GetOptionsDB().showArenaFrames == true then
		local arenaSpacing = ns.GetArenaSpacing and ns.GetArenaSpacing() or 48
		local arenaW = ns.GetSize and ns.GetSize("arenaWidth") or layout.partyWidth
		local arenaH = ns.GetSize and ns.GetSize("arenaHeight") or layout.partyHeight
		local arenaGroupHeight = 5 * arenaH + 4 * arenaSpacing
		local arenaAnchor = CreatePositionAnchor("Arena", arenaW, arenaGroupHeight, oUF_Brun.Arena)
		ns.SetArenaAnchor(arenaAnchor)
		local prevArena
		for i = 1, 5 do
			local arena = self:Spawn("arena" .. i, "oUF_Arena" .. i)
			arena:SetAttribute("oUF-enableArenaPrep", false)
			arena:SetID(i)
			arena.id = tostring(i)
			if prevArena then
				arena:SetPoint("TOPRIGHT", prevArena, "BOTTOMRIGHT", 0, -arenaSpacing)
			else
				arena:SetPoint("TOPRIGHT", arenaAnchor, "TOPRIGHT", 0, 0)
			end
			prevArena = arena
		end
	end

	if not oUFRuneBar and playerClass == "DEATHKNIGHT" and RuneFrame then
		if RuneFrame:GetParent() == PlayerFrame then
			RuneFrame:SetParent(UIParent)
		end
		RuneFrame:ClearAllPoints()
		RuneFrame:SetPoint(unpack(oUF_Brun.Runeframe))
		RuneFrame:Show()
	end

	partySpacing = ns.GetPartySpacing and ns.GetPartySpacing() or 32
	local partyGroupHeight = layout.partyHeight * 4 + partySpacing * 3
	local partyGroup = CreateFrame("Frame", "oUF_BrunPartyGroup", UIParent, "SecureHandlerStateTemplate")
	local partyDefault = (ns.GetOptionsDB().showPartyPortraits == true)
		and { "TOPLEFT", UIParent, "TOPLEFT", 20 + layout.partyHeight + 5, -50 }
		or oUF_Brun.Party
	local partyAnchor = CreatePositionAnchor("Party", layout.partyWidth, partyGroupHeight, partyDefault)
	partyAnchorRef = partyAnchor
	partyGroupRef = partyGroup
	partyGroup:SetPoint("TOPLEFT", partyAnchor, "TOPLEFT", 0, 0)
	partyGroup:SetSize(layout.partyWidth, partyGroupHeight)

	local showPartyPets = (ns.GetOptionsDB().showPartyPets ~= false)
	local showPartyTargets = (ns.GetOptionsDB().showPartyTargets == true)
	local prevParty
	for i = 1, 4 do
		local partyFrame = self:Spawn("party" .. i, "oUF_Party" .. i)
		partyFrame:SetParent(partyGroup)
		partyFrame:ClearAllPoints()
		if prevParty then
			partyFrame:SetPoint("TOPLEFT", prevParty, "BOTTOMLEFT", 0, -partySpacing)
		else
			partyFrame:SetPoint("TOPLEFT", partyGroup, "TOPLEFT", 0, 0)
		end
		prevParty = partyFrame

		partyFrame:RegisterEvent("GROUP_ROSTER_UPDATE", function(frame)
			if frame.__unit and UnitExists(frame.__unit) then
				frame:UpdateAllElements("GROUP_ROSTER_UPDATE")
			end
		end, true)
		partyFrame:RegisterEvent("UNIT_CONNECTION", function(frame)
			if frame.__unit and UnitExists(frame.__unit) then
				frame:UpdateAllElements("UNIT_CONNECTION")
			end
		end, true)

		if showPartyPets then
			local petFrame = self:Spawn("partypet" .. i, "oUF_PartyPet" .. i)
			petFrame:SetParent(partyGroup)
			partyFrame.PartyPet = petFrame
			petFrame:RegisterEvent("UNIT_PET", function(frame)
				if frame.__unit and UnitExists(frame.__unit) then
					frame:UpdateAllElements("UNIT_PET")
				end
			end)
			petFrame:RegisterEvent("GROUP_ROSTER_UPDATE", function(frame)
				if frame.__unit and UnitExists(frame.__unit) then
					frame:UpdateAllElements("GROUP_ROSTER_UPDATE")
				end
			end, true)
		end

		if showPartyTargets then
			local ptFrame = self:Spawn("partytarget" .. i, "oUF_PartyTarget" .. i)
			ptFrame:SetParent(partyGroup)
			partyFrame.PartyTarget = ptFrame
			ptFrame:RegisterEvent("UNIT_TARGET", function(frame)
				if frame.__unit and UnitExists(frame.__unit) then
					frame:UpdateAllElements("UNIT_TARGET")
				end
			end)
			ptFrame:RegisterEvent("GROUP_ROSTER_UPDATE", function(frame)
				if frame.__unit and UnitExists(frame.__unit) then
					frame:UpdateAllElements("GROUP_ROSTER_UPDATE")
				end
			end, true)
		end
	end

	if (showPartyPets or showPartyTargets) and ns.ApplyPartyPetPosition then
		ns.ApplyPartyPetPosition()
	end
	ApplyPartyDebuffPosition()

	if showRaidFrames and ns.GetOptionsDB().raidInParty == true then
		UnregisterStateDriver(partyGroup, "visibility")
		partyGroup:Hide()
	else
		RegisterStateDriver(partyGroup, "visibility", hidePartyInRaid and "[@raid1,exists] hide; [@party1,exists] show; hide" or "[@party1,exists] show; hide")
	end

	if ns.SpawnRaidFrames then
		ns.SpawnRaidFrames(self)
	end
	if ns.SpawnNameplates then
		ns.SpawnNameplates(self)
	end
end

oUF:Factory(SpawnFrames)
