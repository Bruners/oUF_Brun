--[[-------------------------------------------------------------------------
  Copyright (c) Lasse G. Brun. All rights reserved.
  Licensed under the MIT License. See LICENSE in the project root.
---------------------------------------------------------------------------]]

local addonName, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "oUF_Brun requires oUF to be loaded.")

local issecretvalue = _G.issecretvalue or function() return false end

local FONT = ns.GetFontPath and ns.GetFontPath() or ns.FONT
local TEXTURE = ns.GetStatusBarTexture and ns.GetStatusBarTexture() or ns.TEXTURE

local nameplateDriver
local pendingSizeUpdate = false
local reapplyingSize = false
local hookedBlizzardDriver = false
local spawnedNameplates = {}
local activeNameplates = {}
local cachedNonTargetAlpha = 0.75
local cachedTargetHighlight = true

local function IsFrameForbidden(frame)
	if not frame then return true end
	if ns.IsObjectForbidden then
		return ns.IsObjectForbidden(frame)
	end
	return frame.IsForbidden and frame:IsForbidden() or false
end

local function GetNameplateDims()
	local npW = (ns.GetSize and ns.GetSize("nameplateWidth")) or 136
	local npH = (ns.GetSize and ns.GetSize("nameplateHeight")) or 14
	return npW, npH
end

local function ReapplyNameplateSize()
	if not nameplateDriver or reapplyingSize then return end
	if InCombatLockdown() then
		pendingSizeUpdate = true
		return
	end
	reapplyingSize = true
	pendingSizeUpdate = false
	nameplateDriver:SetSize(GetNameplateDims())
	reapplyingSize = false
end

local function GetNameplateAuraSize()
	return (ns.GetSize and ns.GetSize("nameplateAuraSize")) or 18
end

local function GetNameplateFontSize()
	return (ns.GetSize and ns.GetSize("nameplateFontSize")) or 10
end

local function ApplyFontStringSize(fs, baseSize, category, fontPath, fontFlags, fontOff)
	if not fs then return end
	if ns.TrackFontString then
		ns.TrackFontString(fs, baseSize, category)
	end
	local sz = math.max(7, baseSize + fontOff)
	if ns.SetFontWithFallback then
		ns.SetFontWithFallback(fs, fontPath, sz, fontFlags)
	elseif fs.SetFont then
		local ok, applied = pcall(fs.SetFont, fs, fontPath, sz, fontFlags)
		if ok and not applied and FONT then
			pcall(fs.SetFont, fs, FONT, sz, fontFlags)
		end
	end
end

local function GetNameplateNonTargetAlpha()
	return ns.GetNameplateNonTargetAlpha and ns.GetNameplateNonTargetAlpha() or 0.75
end

local function SyncNameplateCache(opts)
	cachedNonTargetAlpha = GetNameplateNonTargetAlpha()
	if opts == nil then
		opts = ns.GetOptionsDB and ns.GetOptionsDB() or nil
	end
	cachedTargetHighlight = (not opts or opts.nameplateTargetHighlight ~= false)
end

local function GetNameTag(showLevel)
	return showLevel and "[difficulty][level]|r [NormalName]" or "[NormalName]"
end

local function UpdateNameplateAlpha(frame, nonTargetAlpha, hasTarget)
	if IsFrameForbidden(frame) then return end

	if nonTargetAlpha == nil then
		nonTargetAlpha = cachedNonTargetAlpha
	end
	if nonTargetAlpha >= 0.99 or not frame.__unit then
		frame:SetAlpha(1)
		return
	end

	if hasTarget == nil then
		hasTarget = UnitExists("target")
	end
	if not issecretvalue(hasTarget) and not hasTarget then
		frame:SetAlpha(1)
		return
	end

	local isTarget = UnitIsUnit(frame.__unit, "target")
	if frame.SetAlphaFromBoolean then
		frame:SetAlphaFromBoolean(isTarget, 1, nonTargetAlpha)
	elseif not issecretvalue(isTarget) then
		frame:SetAlpha(isTarget and 1 or nonTargetAlpha)
	else
		frame:SetAlpha(1)
	end
end

local function CreateBorderIndicator(parent, hp, thickness, r, g, b, a, levelOffset)
	local border = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	border:SetPoint("TOPLEFT", hp, "TOPLEFT", -thickness, thickness)
	border:SetPoint("BOTTOMRIGHT", hp, "BOTTOMRIGHT", thickness, -thickness)
	border:SetFrameLevel(hp:GetFrameLevel() + levelOffset)
	border:EnableMouse(false)
	if ns.ApplyEdgeBackdrop then
		ns.ApplyEdgeBackdrop(border, { edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = thickness })
	end
	if border.SetBackdropBorderColor then
		border:SetBackdropBorderColor(r, g, b, a)
	end
	border:Hide()
	return border
end

--===================================================--
-- Nameplate Unit Style (Matches oUF_Brun HUD Frames)
--===================================================--

local function CreateNameplateStyle(self)
	spawnedNameplates[self] = true

	local opts = ns.GetOptionsDB and ns.GetOptionsDB() or {}
	local npW = GetNameplateDims()

	ns.ApplyBackdrop(self)

	local hp = CreateFrame("StatusBar", nil, self)
	hp:SetAllPoints(self)
	hp:SetStatusBarTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
	if ns.TrackStatusBar then ns.TrackStatusBar(hp, "health") end
	hp:SetAlpha(ns.GetBarAlpha and ns.GetBarAlpha() or 0.8)
	if ns.TrackHealthBar then ns.TrackHealthBar(hp) end
	hp.colorDisconnected = true
	hp.colorTapping = true
	hp.colorClass = (ns.UseClassHealthColor == nil) or ns.UseClassHealthColor()
	hp.colorReaction = true
	hp.colorHealth = true
	hp.colorThreat = (opts.nameplateColorThreat ~= false)
	hp.smoothing = ns.smoothInterpolation
	hp.PostUpdateColor = ns.PostUpdateBarColor
	self.Health = hp

	local hpbg = hp:CreateTexture(nil, "BORDER")
	hpbg:SetAllPoints(hp)
	hpbg:SetTexture(ns.GetStatusBarTexture and ns.GetStatusBarTexture("health") or TEXTURE)
	if ns.TrackBarTexture then ns.TrackBarTexture(hpbg, "health") end
	hpbg:SetAlpha(0.3)
	hp.bg = hpbg

	if ns.IsHealthPredictionEnabled and ns.IsHealthPredictionEnabled() and ns.CreateHealthPrediction then
		ns.CreateHealthPrediction(self)
	end

	local fontPath = ns.GetFontPath and ns.GetFontPath("health") or FONT
	local fontFlags = ns.GetFontFlags and ns.GetFontFlags() or "OUTLINE"
	local fontOff = ns.GetFontSizeOffset and ns.GetFontSizeOffset() or 0
	local npFontSize = GetNameplateFontSize()
	local subFontSize = math.max(7, npFontSize - 1)

	local hpp = hp:CreateFontString(nil, "OVERLAY")
	ApplyFontStringSize(hpp, subFontSize, "health", fontPath, fontFlags, fontOff)
	hpp:SetPoint("RIGHT", hp, "RIGHT", -2, 0)
	hpp:SetTextColor(1, 1, 1)
	hpp:SetJustifyH("RIGHT")
	hp.value = hpp
	self:Tag(hpp, "[brunraid_status]")
	hpp:SetShown(opts.nameplateShowHealth ~= false)

	local name = hp:CreateFontString(nil, "OVERLAY")
	ApplyFontStringSize(name, npFontSize, "health", fontPath, fontFlags, fontOff)
	name:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 1, 3)
	name:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", -1, 3)
	name:SetWordWrap(false)
	name:SetJustifyH("LEFT")
	name:SetTextColor(1, 1, 1)
	self.Name = name
	self:Tag(name, GetNameTag(opts.nameplateShowLevel ~= false))

	self.TargetIndicator = CreateBorderIndicator(self, hp, 2, 1.0, 1.0, 1.0, 0.95, 5)
	self.FocusIndicator = CreateBorderIndicator(self, hp, 1, 1.0, 0.82, 0.15, 0.90, 4)

	local badgeOverlay = CreateFrame("Frame", nil, self)
	badgeOverlay:SetAllPoints(self)
	badgeOverlay:SetFrameLevel(hp:GetFrameLevel() + 6)
	badgeOverlay:EnableMouse(false)
	self.BadgeOverlay = badgeOverlay

	local ricon = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
	ricon:SetSize(16, 16)
	ricon:SetPoint("RIGHT", self, "LEFT", -4, 0)
	self.RaidTargetIndicator = ricon

	local classification = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
	classification:SetSize(14, 14)
	classification.isSmall = true
	self.ClassificationIndicator = classification

	local quest = badgeOverlay:CreateTexture(nil, "OVERLAY", nil, 6)
	quest:SetSize(14, 14)
	quest:SetPoint("CENTER", self, "TOPLEFT", -1, 1)
	self.QuestIndicator = quest

	if opts.nameplateCastBar ~= false and ns.CreateCastbar then
		ns.CreateCastbar(self, hp, -3, false, { height = 11, fontSize = subFontSize, isNamePlate = true })
	end

	if opts.nameplateShowDebuffs ~= false and ns.CreateAuraWidget then
		local auraSize = GetNameplateAuraSize()
		local debuffs = ns.CreateAuraWidget(self, "HARMFUL|PLAYER", npW, auraSize, 3, "RIGHT", "UP", {
			disableMouse = true,
			maxFrameCount = math.max(1, math.floor(npW / (auraSize + 3))),
		})
		debuffs:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, math.max(15, npFontSize + fontOff + 7))
		self.NameplateDebuffs = debuffs
	end
end

oUF:RegisterStyle("BrunNameplate", CreateNameplateStyle)

--===================================================--
-- Live Settings & Nameplate Driver
--===================================================--

function ns.ApplyNameplateSettings()
	local npW = GetNameplateDims()
	ReapplyNameplateSize()

	local opts = ns.GetOptionsDB and ns.GetOptionsDB() or {}
	SyncNameplateCache(opts)
	local showLevel = (opts.nameplateShowLevel ~= false)
	local showHealth = (opts.nameplateShowHealth ~= false)
	local colorThreat = (opts.nameplateColorThreat ~= false)
	local hlOn = cachedTargetHighlight
	local nameTag = GetNameTag(showLevel)
	local auraSize = GetNameplateAuraSize()
	local npFontSize = GetNameplateFontSize()
	local subFontSize = math.max(7, npFontSize - 1)
	local healthFontPath = ns.GetFontPath and ns.GetFontPath("health") or FONT
	local castFontPath = ns.GetFontPath and ns.GetFontPath("castbar") or FONT
	local fontFlags = ns.GetFontFlags and ns.GetFontFlags() or "OUTLINE"
	local fontOff = ns.GetFontSizeOffset and ns.GetFontSizeOffset() or 0
	local debuffOffsetY = math.max(15, npFontSize + fontOff + 7)
	local hasTarget = UnitExists("target")

	for frame in pairs(spawnedNameplates) do
		if not IsFrameForbidden(frame) then
			local isActive = activeNameplates[frame] and true or false
			if frame.Name then
				ApplyFontStringSize(frame.Name, npFontSize, "health", healthFontPath, fontFlags, fontOff)
				frame:Tag(frame.Name, nameTag)
				if isActive and frame.UpdateTags then
					frame:UpdateTags()
				end
			end
			if frame.Health then
				if frame.Health.value then
					ApplyFontStringSize(frame.Health.value, subFontSize, "health", healthFontPath, fontFlags, fontOff)
					frame.Health.value:SetShown(showHealth)
				end
				if frame.Health.SetColorThreat then
					frame.Health:SetColorThreat(colorThreat)
				else
					frame.Health.colorThreat = colorThreat
				end
				if isActive and frame.Health.ForceUpdate then
					frame.Health:ForceUpdate()
				end
			end
			if frame.Castbar then
				ApplyFontStringSize(frame.Castbar.Text, subFontSize, "castbar", castFontPath, fontFlags, fontOff)
				ApplyFontStringSize(frame.Castbar.Time, subFontSize, "castbar", castFontPath, fontFlags, fontOff)
				ApplyFontStringSize(frame.Castbar.Delay, subFontSize, "castbar", castFontPath, fontFlags, fontOff)
			end
			if frame.NameplateDebuffs then
				frame.NameplateDebuffs:SetWidth(npW)
				frame.NameplateDebuffs.maxFrameCount = math.max(1, math.floor(npW / (auraSize + 3)))
				frame.NameplateDebuffs:ClearAllPoints()
				frame.NameplateDebuffs:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, debuffOffsetY)
			end
			if frame.TargetIndicator then
				if hlOn then
					if frame.EnableElement then frame:EnableElement("TargetIndicator") end
					if isActive and frame.TargetIndicator.ForceUpdate then frame.TargetIndicator:ForceUpdate() end
				else
					if frame.DisableElement then frame:DisableElement("TargetIndicator") end
					frame.TargetIndicator:Hide()
				end
			end
			if frame.FocusIndicator then
				if hlOn then
					if frame.EnableElement then frame:EnableElement("FocusIndicator") end
					if isActive and frame.FocusIndicator.ForceUpdate then frame.FocusIndicator:ForceUpdate() end
				else
					if frame.DisableElement then frame:DisableElement("FocusIndicator") end
					frame.FocusIndicator:Hide()
				end
			end
			if isActive then
				UpdateNameplateAlpha(frame, cachedNonTargetAlpha, hasTarget)
			end
		end
	end
end

function ns.SpawnNameplates(self)
	if nameplateDriver then return end
	local opts = ns.GetOptionsDB and ns.GetOptionsDB()
	if not opts or opts.enableNameplates ~= true then return end
	if not self or not self.SpawnNamePlates then return end

	self:SetActiveStyle("BrunNameplate")
	SyncNameplateCache(opts)
	nameplateDriver = self:SpawnNamePlates("oUF_BrunNameplate")

	if nameplateDriver then
		ReapplyNameplateSize()

		if not hookedBlizzardDriver and _G.NamePlateDriverFrame then
			if _G.NamePlateDriverFrame.UpdateNamePlateSize then
				hooksecurefunc(_G.NamePlateDriverFrame, "UpdateNamePlateSize", ReapplyNameplateSize)
				hookedBlizzardDriver = true
			elseif _G.NamePlateDriverFrame.UpdateNamePlateOptions then
				hooksecurefunc(_G.NamePlateDriverFrame, "UpdateNamePlateOptions", ReapplyNameplateSize)
				hookedBlizzardDriver = true
			end
		end

		nameplateDriver:SetAddedCallback(function(frame)
			activeNameplates[frame] = true
			if cachedTargetHighlight == false then
				if frame.DisableElement then
					if frame.TargetIndicator then frame:DisableElement("TargetIndicator") end
					if frame.FocusIndicator then frame:DisableElement("FocusIndicator") end
				end
				if frame.TargetIndicator then frame.TargetIndicator:Hide() end
				if frame.FocusIndicator then frame.FocusIndicator:Hide() end
			end
			UpdateNameplateAlpha(frame, cachedNonTargetAlpha)
		end)

		nameplateDriver:SetRemovedCallback(function(frame)
			activeNameplates[frame] = nil
			if frame.Castbar and ns.StopCastbarInterruptGlow then
				ns.StopCastbarInterruptGlow(frame.Castbar)
			end
			frame:SetAlpha(1)
		end)
	end

	self:SetActiveStyle("Brun")
end

local npWatcher = CreateFrame("Frame")
npWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
npWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
npWatcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
npWatcher:RegisterEvent("UI_SCALE_CHANGED")
npWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
npWatcher:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_TARGET_CHANGED" then
		local alpha = cachedNonTargetAlpha
		local hasTarget = UnitExists("target")
		for frame in pairs(activeNameplates) do
			UpdateNameplateAlpha(frame, alpha, hasTarget)
		end
	elseif event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" or event == "PLAYER_ENTERING_WORLD" then
		ReapplyNameplateSize()
	elseif event == "PLAYER_REGEN_ENABLED" then
		if pendingSizeUpdate then
			ReapplyNameplateSize()
		end
	end
end)

-- Handle late execution if oUF:Factory already ran at the end of oUF_Brun.lua.
if IsLoggedIn() and not nameplateDriver then
	oUF:Factory(function(self)
		if ns.SpawnNameplates then
			ns.SpawnNameplates(self)
		end
	end)
end
