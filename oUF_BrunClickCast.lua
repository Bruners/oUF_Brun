--[[-------------------------------------------------------------------------
  Copyright (c) Lasse G. Brun. All rights reserved.
  Licensed under the MIT License. See LICENSE in the project root.
---------------------------------------------------------------------------]]

local addonName, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "oUF_Brun requires oUF to be loaded.")

local playerClass = UnitClassBase("player")

--===================================================--
-- HealKit-Style Click-Casting (Party & Raid Frames)
--===================================================--

do
	local CLICKCAST_SPELL_IDS = {
		-- Priest
		["Flash Heal"] = 2061,
		["Heal"] = { 2054, 2060 },
		["Lesser Heal"] = 2050,
		["Renew"] = 139,
		["Power Word: Shield"] = 17,
		["Greater Heal"] = 2060,
		["Penance"] = { 402261, 47540 },
		["Prayer of Mending"] = { 401859, 33076 },
		["Power Word: Radiance"] = 194509,
		["Purify"] = 527,
		["Dispel Magic"] = 527,
		["Purify Disease"] = 213634,
		["Abolish Disease"] = 552,
		["Cure Disease"] = 528,
		["Resurrection"] = 2006,
		-- Druid
		["Regrowth"] = 8936,
		["Healing Touch"] = 5185,
		["Rejuvenation"] = 774,
		["Lifebloom"] = 33763,
		["Swiftmend"] = 18562,
		["Wild Growth"] = { 408120, 48438 },
		["Nature's Cure"] = 88423,
		["Remove Corruption"] = 2782,
		["Remove Curse"] = 2782,
		["Abolish Poison"] = 2893,
		["Cure Poison"] = 8946,
		["Revive"] = { 1237949, 50769 },
		-- Paladin
		["Flash of Light"] = 19750,
		["Holy Light"] = { 635, 82326 },
		["Word of Glory"] = 85673,
		["Holy Shock"] = 20473,
		["Cleanse"] = 4987,
		["Cleanse Toxins"] = 213644,
		["Purify (Paladin)"] = 1152,
		["Blessing of Protection"] = 1022,
		["Blessing of Freedom"] = 1044,
		["Light's Vigil"] = 1310911,
		["Lay on Hands"] = 633,
		["Redemption"] = 7328,
		-- Shaman
		["Healing Surge"] = 8004,
		["Lesser Healing Wave"] = 8004,
		["Healing Wave"] = { 331, 77472 },
		["Riptide"] = { 408521, 61295 },
		["Chain Heal"] = 1064,
		["Purify Spirit"] = 77130,
		["Cleanse Spirit"] = 51886,
		["Cure Poison (Shaman)"] = { 526, 8946 },
		["Cure Disease (Shaman)"] = { 2870, 528 },
		["Ancestral Spirit"] = 2008,
		-- Monk
		["Vivify"] = 116670,
		["Renewing Mist"] = 115151,
		["Enveloping Mist"] = 124682,
		["Soothing Mist"] = 115175,
		["Detox"] = { 115450, 218164 },
		["Life Cocoon"] = 116849,
		["Revival"] = 115310,
		["Resuscitate"] = 115178,
		-- Evoker
		["Living Flame"] = 361469,
		["Echo"] = 364343,
		["Verdant Embrace"] = 360995,
		["Spiritbloom"] = 367226,
		["Emerald Blossom"] = 355916,
		["Dream Breath"] = 355936,
		["Naturalize"] = 360823,
		["Expunge"] = 365585,
		["Cauterizing Flame"] = 374251,
		["Return"] = 361227,
		-- Mage
		["Remove Curse (Mage)"] = 475,
	}

	-- Default presets keep plain Right-Click ("", "2") as the Blizzard Unit Menu so Whisper/Uninvite/Trade work out of the box.
	local CLASS_CLICKCAST_PRESETS = {
		PRIEST = {
			{ mod = "", button = "1", action = "spell", spells = { "Flash Heal", "Heal", "Lesser Heal" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Purify", "Dispel Magic", "Purify Disease" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Renew", "Heal" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Power Word: Shield", "Abolish Disease", "Cure Disease", "Purify Disease" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Resurrection" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Penance", "Prayer of Mending", "Greater Heal", "Power Word: Radiance" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		DRUID = {
			{ mod = "", button = "1", action = "spell", spells = { "Regrowth", "Healing Touch" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Nature's Cure", "Remove Corruption", "Remove Curse" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Rejuvenation" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Swiftmend", "Lifebloom", "Abolish Poison", "Cure Poison" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Revive" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Wild Growth" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		PALADIN = {
			{ mod = "", button = "1", action = "spell", spells = { "Flash of Light", "Holy Light" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Cleanse", "Cleanse Toxins", "Purify (Paladin)" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Holy Light", "Word of Glory" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Holy Shock", "Blessing of Protection", "Word of Glory" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Redemption" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Lay on Hands", "Light's Vigil", "Blessing of Freedom" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		SHAMAN = {
			{ mod = "", button = "1", action = "spell", spells = { "Healing Surge", "Lesser Healing Wave", "Healing Wave" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Purify Spirit", "Cleanse Spirit", "Cure Poison (Shaman)", "Cure Disease (Shaman)" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Riptide", "Healing Wave" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Chain Heal", "Cure Disease (Shaman)", "Cure Poison (Shaman)" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Ancestral Spirit" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Chain Heal", "Riptide" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		MONK = {
			{ mod = "", button = "1", action = "spell", spells = { "Vivify" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Detox" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Renewing Mist" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Enveloping Mist", "Soothing Mist" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Resuscitate" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Life Cocoon", "Revival" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		EVOKER = {
			{ mod = "", button = "1", action = "spell", spells = { "Living Flame" } },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Naturalize", "Expunge" } },
			{ mod = "shift-", button = "1", action = "spell", spells = { "Echo", "Verdant Embrace" } },
			{ mod = "shift-", button = "2", action = "spell", spells = { "Verdant Embrace", "Cauterizing Flame" } },
			{ mod = "shift-", button = "3", action = "spell", spells = { "Return" } },
			{ mod = "ctrl-", button = "1", action = "spell", spells = { "Emerald Blossom", "Dream Breath" } },
			{ mod = "alt-", button = "1", action = "target" },
		},
		MAGE = {
			{ mod = "", button = "1", action = "target" },
			{ mod = "", button = "2", action = "menu" },
			{ mod = "", button = "3", action = "spell", spells = { "Remove Curse (Mage)" } },
		},
	}

	local issecretvalue = _G.issecretvalue or function() return false end

	local VALID_MODS = {
		[""] = true,
		["shift-"] = true,
		["ctrl-"] = true,
		["alt-"] = true,
		["ctrl-shift-"] = true,
		["alt-shift-"] = true,
		["alt-ctrl-"] = true,
	}
	local VALID_BUTTONS = { ["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true, ["5"] = true }
	local FALLBACK_MODS = { "alt-", "ctrl-", "shift-", "alt-ctrl-" }
	local MOD_ORDER = {
		[""] = 1,
		["shift-"] = 2,
		["ctrl-"] = 3,
		["alt-"] = 4,
		["ctrl-shift-"] = 5,
		["alt-shift-"] = 6,
		["alt-ctrl-"] = 7,
	}
	local MOD_BADGE_LABELS = {
		[""] = "No Modifier",
		["shift-"] = "Shift",
		["ctrl-"] = "Ctrl",
		["alt-"] = "Alt",
		["ctrl-shift-"] = "Ctrl+Shift",
		["alt-shift-"] = "Alt+Shift",
		["alt-ctrl-"] = "Alt+Ctrl",
		["alt-ctrl-shift-"] = "Alt+Ctrl+Shift",
	}
	local ACTION_TOOLTIP_LABELS = {
		menu = "Unit Menu",
		target = "Target Unit",
		focus = "Focus Unit",
		assist = "Assist Unit",
	}
	local MOD_LABELS = {
		[""] = "",
		["shift-"] = "Shift+",
		["ctrl-"] = "Ctrl+",
		["alt-"] = "Alt+",
		["ctrl-shift-"] = "Ctrl+Shift+",
		["alt-shift-"] = "Alt+Shift+",
		["alt-ctrl-"] = "Alt+Ctrl+",
	}
	local BTN_LABELS = { ["1"] = "Left", ["2"] = "Right", ["3"] = "Middle", ["4"] = "Btn 4", ["5"] = "Btn 5" }

	local function FormatComboLabel(mod, button)
		return (MOD_LABELS[mod or ""] or (mod or "")) .. (BTN_LABELS[button or "1"] or ("Btn " .. tostring(button)))
	end

	local function GetClickCastTooltipMode()
		local mode = ns.GetOptionsDB and ns.GetOptionsDB().clickCastTooltip
		if mode == "off" or mode == "verbose" then
			return mode
		end
		return "modifier"
	end

	local function GetCurrentModifierPrefix()
		local mod = ""
		if IsAltKeyDown and IsAltKeyDown() then
			mod = mod .. "alt-"
		end
		if IsControlKeyDown and IsControlKeyDown() then
			mod = mod .. "ctrl-"
		end
		if IsShiftKeyDown and IsShiftKeyDown() then
			mod = mod .. "shift-"
		end
		return mod
	end

	local function FormatSpellIconPrefix(iconID)
		if iconID and not issecretvalue(iconID) then
			return string.format("|T%s:13:13:0:0:64:64:4:60:4:60|t ", tostring(iconID))
		end
		return ""
	end

	local function GetSpellDisplayInfo(idOrName)
		if C_Spell and C_Spell.GetSpellInfo then
			return C_Spell.GetSpellInfo(idOrName)
		elseif GetSpellInfo then
			local name, _, icon, _, _, _, spellID = GetSpellInfo(idOrName)
			if name then
				return { name = name, iconID = icon, spellID = spellID }
			end
		end
	end

	local function IsSpellKnownInSpellbook(spellID, localizedName)
		local byName = localizedName and GetSpellDisplayInfo(localizedName)
		if byName and byName.name then
			return byName.name
		end
		local playerBank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
		if C_SpellBook and C_SpellBook.IsSpellKnownOrInSpellBook and C_SpellBook.IsSpellKnownOrInSpellBook(spellID, playerBank, false) then
			return localizedName
		end
		if C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(spellID) then
			return localizedName
		end
		if IsSpellKnown and IsSpellKnown(spellID) then
			return localizedName
		end
		return nil
	end

	local function ResolveSpellKey(spellKey)
		local entry = CLICKCAST_SPELL_IDS[spellKey]
		if not entry then return nil end
		if type(entry) == "table" then
			for _, spellID in ipairs(entry) do
				local info = GetSpellDisplayInfo(spellID)
				if info and info.name then
					local known = IsSpellKnownInSpellbook(spellID, info.name)
					if known then return known end
				end
			end
		else
			local info = GetSpellDisplayInfo(entry)
			if info and info.name then
				return IsSpellKnownInSpellbook(entry, info.name)
			end
		end
		return nil
	end

	local function BuildDefaultClassBindings()
		local preset = CLASS_CLICKCAST_PRESETS[playerClass]
		local out = {}
		local seenCombo = {}
		local hasMenu, hasTarget, hasLeftSpell = false, false, false

		if preset then
			for _, slot in ipairs(preset) do
				local mod = slot.mod or ""
				local button = slot.button or "1"
				local combo = mod .. button
				if not seenCombo[combo] then
					if slot.action == "menu" or slot.action == "target" or slot.action == "focus" or slot.action == "assist" then
						table.insert(out, {
							enabled = true,
							mod = mod,
							button = button,
							action = slot.action,
							spell = "",
						})
						seenCombo[combo] = true
						if slot.action == "menu" then hasMenu = true end
						if slot.action == "target" then hasTarget = true end
					elseif slot.spells then
						local spellName
						for _, key in ipairs(slot.spells) do
							spellName = ResolveSpellKey(key)
							if spellName then break end
						end
						if spellName then
							table.insert(out, {
								enabled = true,
								mod = mod,
								button = button,
								action = "spell",
								spell = spellName,
							})
							seenCombo[combo] = true
							if mod == "" and button == "1" then hasLeftSpell = true end
						end
					end
				end
			end
		end

		if #out == 0 then
			table.insert(out, { enabled = true, mod = "", button = "1", action = "target", spell = "" })
			table.insert(out, { enabled = true, mod = "", button = "2", action = "menu", spell = "" })
			return out
		end

		if not hasMenu and not seenCombo["2"] then
			table.insert(out, 2, { enabled = true, mod = "", button = "2", action = "menu", spell = "" })
			seenCombo["2"] = true
		end
		if hasLeftSpell and not hasTarget and not seenCombo["alt-1"] then
			table.insert(out, { enabled = true, mod = "alt-", button = "1", action = "target", spell = "" })
		end
		return out
	end

	ns.GetClickCastBindings = function()
		if not ns.GetClickCastDB then return {} end
		local db = ns.GetClickCastDB()
		if type(db[playerClass]) ~= "table" then
			db[playerClass] = BuildDefaultClassBindings()
		end
		return db[playerClass]
	end

	ns.GetPlayerSpellbookSpells = function()
		local seen = {}
		if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookSkillLineInfo and C_SpellBook.GetSpellBookItemInfo then
			local numLines = C_SpellBook.GetNumSpellBookSkillLines() or 0
			local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
			local spellType = (Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell) or "SPELL"
			for line = 1, numLines do
				local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
				if info and not info.isGuild and (not info.offSpecID or info.offSpecID == 0) then
					local startIdx = (info.itemIndexOffset or 0) + 1
					local endIdx = (info.itemIndexOffset or 0) + (info.numSpellBookItems or 0)
					for slot = startIdx, endIdx do
						local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
						if item and item.itemType == spellType and not item.isPassive and not item.isOffSpec and item.name and item.name ~= "" then
							seen[item.name] = true
						end
					end
				end
			end
		elseif GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemInfo then
			local numTabs = GetNumSpellTabs() or 0
			local bookType = BOOKTYPE_SPELL or "spell"
			for tab = 1, numTabs do
				local _, _, offset, numSlots, isGuild, offspecID = GetSpellTabInfo(tab)
				if not isGuild and (not offspecID or offspecID == 0) then
					for slot = (offset or 0) + 1, (offset or 0) + (numSlots or 0) do
						local itemType, spellID = GetSpellBookItemInfo(slot, bookType)
						local name = GetSpellBookItemName and GetSpellBookItemName(slot, bookType)
						local passive = IsPassiveSpell and (IsPassiveSpell(slot, bookType) or (spellID and IsPassiveSpell(spellID)))
						if itemType == "SPELL" and name and name ~= "" and not passive then
							seen[name] = true
						end
					end
				end
			end
		end

		for spellKey in pairs(CLICKCAST_SPELL_IDS) do
			local known = ResolveSpellKey(spellKey)
			if known and known ~= "" then
				seen[known] = true
			end
		end

		local out = {}
		for name in pairs(seen) do
			table.insert(out, name)
		end
		table.sort(out)
		return out
	end

	local clickCastFrames = {}
	local pendingHeaderRegister = {}
	local pendingClickCastUpdate = false
	local resolvedTooltipEntries = {}
	local hoveredClickCastFrame = nil
	local postCallFired = false
	local lastSummary = {
		enabledCount = 0,
		menuCombo = "Right (Default)",
		targetCombo = "Left (Default)",
		menuAutoFallback = false,
		duplicateCount = 0,
		duplicateIndices = {},
	}

	local function IsClickCastEnabled()
		return ns.GetOptionsDB and (ns.GetOptionsDB().enableClickCast == true) or false
	end

	local function IsScopeEnabled(scope)
		if scope == "group" or scope == nil then return true end
		local opts = ns.GetOptionsDB and ns.GetOptionsDB()
		if not opts then return false end
		if scope == "player" then return opts.clickCastPlayer == true end
		if scope == "target" then return opts.clickCastTarget == true end
		if scope == "focus" then return opts.clickCastFocus == true end
		return false
	end

	local function SetManagedAttr(frame, attrs, key, val)
		if attrs[key] ~= val then
			frame:SetAttribute(key, val)
			attrs[key] = val
		end
	end

	local function ClearManagedAttrs(frame)
		local attrs = frame._brunClickCastAttrs
		if not attrs then return end
		for key in pairs(attrs) do
			frame:SetAttribute(key, nil)
		end
		frame._brunClickCastAttrs = nil
	end

	local function FormatMacroTooltip(macroText)
		if type(macroText) ~= "string" or macroText == "" then
			return "Macro"
		end
		local showTarget = macroText:match("#showtooltip%s+([^\r\n]+)")
		if showTarget and not showTarget:find(";", 1, true) then
			showTarget = showTarget:gsub("^%s*(%b[]%s*)+", ""):gsub("^!", ""):match("^%s*(.-)%s*$")
			if showTarget and showTarget ~= "" then
				local info = GetSpellDisplayInfo(showTarget)
				if info and info.name and not issecretvalue(info.name) then
					return FormatSpellIconPrefix(info.iconID) .. info.name .. " |cff78d890(Macro)|r"
				end
			end
		end
		for line in macroText:gmatch("[^\r\n]+") do
			local castTarget = line:match("^%s*/[cC][aA][sS][tT]%s+(.+)") or line:match("^%s*/[uU][sS][eE]%s+(.+)")
			if castTarget then
				if not castTarget:find(";", 1, true) then
					castTarget = castTarget:gsub("^%s*(%b[]%s*)+", ""):gsub("^!", ""):match("^%s*(.-)%s*$")
					if castTarget and castTarget ~= "" then
						local info = GetSpellDisplayInfo(castTarget)
						if info and info.name and not issecretvalue(info.name) then
							return FormatSpellIconPrefix(info.iconID) .. info.name .. " |cff78d890(Macro)|r"
						end
					end
				end
				break
			end
		end
		for line in macroText:gmatch("[^\r\n]+") do
			local trimmed = line:match("^%s*(.-)%s*$")
			if trimmed ~= "" then
				if #trimmed > 28 then
					trimmed = trimmed:sub(1, 25) .. "..."
				end
				return "Macro: " .. trimmed
			end
		end
		return "Macro"
	end

	local function FormatTooltipEntryAction(entry)
		local act = entry.action
		if act == "spell" then
			local spellName = entry.spell or ""
			local info = spellName ~= "" and GetSpellDisplayInfo(spellName)
			if info and info.name and not issecretvalue(info.name) then
				return FormatSpellIconPrefix(info.iconID) .. info.name, 1, 1, 1
			end
			return spellName, 1, 1, 1
		elseif act == "macro" then
			return FormatMacroTooltip(entry.macro), 0.48, 0.94, 0.68
		end
		local label = (ACTION_TOOLTIP_LABELS[act] or act) .. (entry.isAuto and " (Auto)" or "")
		return label, 0.78, 0.82, 0.88
	end

	local function ResolveClickCastPlan()
		if not IsClickCastEnabled() then
			resolvedTooltipEntries = {}
			lastSummary = {
				enabledCount = 0,
				menuCombo = "Right (Default)",
				targetCombo = "Left (Default)",
				menuAutoFallback = false,
				duplicateCount = 0,
				duplicateIndices = {},
			}
			return nil
		end

		local bindings = ns.GetClickCastBindings()
		local plan = {}
		local entries = {}
		local seenCombo = {}
		local duplicateIndices = {}
		local duplicateCount = 0
		local enabledCount = 0
		local menuCombo = nil
		local targetCombo = nil
		local menuAutoFallback = false

		for idx, entry in ipairs(bindings) do
			if type(entry) == "table" and entry.enabled ~= false then
				local mod = VALID_MODS[entry.mod] and entry.mod or ""
				local button = VALID_BUTTONS[entry.button] and entry.button or "1"
				local combo = mod .. button
				if seenCombo[combo] then
					duplicateIndices[idx] = true
					duplicateCount = duplicateCount + 1
				else
					local act = entry.action or "spell"
					if act == "spell" then
						local spellName = type(entry.spell) == "string" and entry.spell:match("^%s*(.-)%s*$") or ""
						if spellName ~= "" then
							plan[mod .. "type" .. button] = "spell"
							plan[mod .. "spell" .. button] = spellName
							table.insert(entries, { mod = mod, button = button, action = "spell", spell = spellName })
							seenCombo[combo] = true
							enabledCount = enabledCount + 1
						end
					elseif act == "menu" then
						-- Route through a child SecureActionButton proxy so Retail/Forever C_ClickBindings does not drop modified menu clicks.
						plan[mod .. "type" .. button] = "click"
						plan[mod .. "clickbutton" .. button] = "__MENU_PROXY__"
						table.insert(entries, { mod = mod, button = button, action = "menu" })
						seenCombo[combo] = true
						enabledCount = enabledCount + 1
						if not menuCombo then menuCombo = FormatComboLabel(mod, button) end
					elseif act == "target" then
						plan[mod .. "type" .. button] = "click"
						plan[mod .. "clickbutton" .. button] = "__TARGET_PROXY__"
						table.insert(entries, { mod = mod, button = button, action = "target" })
						seenCombo[combo] = true
						enabledCount = enabledCount + 1
						if not targetCombo then
							targetCombo = FormatComboLabel(mod, button)
						end
					elseif act == "macro" then
						local macroText = type(entry.macro) == "string" and entry.macro:match("^%s*(.-)%s*$") or ""
						if macroText == "" and type(entry.spell) == "string" then
							macroText = entry.spell:match("^%s*(.-)%s*$") or ""
						end
						if macroText ~= "" then
							plan[mod .. "type" .. button] = "macro"
							plan[mod .. "macrotext" .. button] = macroText
							table.insert(entries, { mod = mod, button = button, action = "macro", macro = macroText })
							seenCombo[combo] = true
							enabledCount = enabledCount + 1
						end
					elseif act == "focus" or act == "assist" then
						plan[mod .. "type" .. button] = act
						table.insert(entries, { mod = mod, button = button, action = act })
						seenCombo[combo] = true
						enabledCount = enabledCount + 1
					end
				end
			end
		end

		-- Guarantee Blizzard unit context menu & targeting remain reachable even when plain Right/Left are overridden.
		if not menuCombo then
			if not seenCombo["2"] then
				table.insert(entries, { mod = "", button = "2", action = "menu", isDefault = true })
				menuCombo = "Right (Default)"
			else
				for _, fbMod in ipairs(FALLBACK_MODS) do
					if not seenCombo[fbMod .. "2"] then
						plan[fbMod .. "type2"] = "click"
						plan[fbMod .. "clickbutton2"] = "__MENU_PROXY__"
						table.insert(entries, { mod = fbMod, button = "2", action = "menu", isAuto = true })
						seenCombo[fbMod .. "2"] = true
						menuCombo = FormatComboLabel(fbMod, "2") .. " (Auto)"
						menuAutoFallback = true
						break
					end
				end
			end
		end

		if not targetCombo then
			if not seenCombo["1"] then
				table.insert(entries, { mod = "", button = "1", action = "target", isDefault = true })
				targetCombo = "Left (Default)"
			else
				for _, fbMod in ipairs(FALLBACK_MODS) do
					if not seenCombo[fbMod .. "1"] then
						plan[fbMod .. "type1"] = "click"
						plan[fbMod .. "clickbutton1"] = "__TARGET_PROXY__"
						table.insert(entries, { mod = fbMod, button = "1", action = "target", isAuto = true })
						seenCombo[fbMod .. "1"] = true
						targetCombo = FormatComboLabel(fbMod, "1") .. " (Auto)"
						break
					end
				end
			end
		end

		table.sort(entries, function(a, b)
			local ma, mb = MOD_ORDER[a.mod] or 99, MOD_ORDER[b.mod] or 99
			if ma ~= mb then return ma < mb end
			return (tonumber(a.button) or 99) < (tonumber(b.button) or 99)
		end)

		lastSummary = {
			enabledCount = enabledCount,
			menuCombo = menuCombo or "Unbound",
			targetCombo = targetCombo or "Unbound",
			menuAutoFallback = menuAutoFallback,
			duplicateCount = duplicateCount,
			duplicateIndices = duplicateIndices,
		}

		if not next(plan) then
			resolvedTooltipEntries = {}
			return nil
		end
		resolvedTooltipEntries = entries
		return plan
	end

	ns.GetClickCastSummary = function()
		return lastSummary
	end

	ns.ResolveClickCastConflict = function(activeIdx)
		if not activeIdx or not ns.GetClickCastBindings then return end
		local bindings = ns.GetClickCastBindings()
		local active = bindings[activeIdx]
		if type(active) ~= "table" or active.enabled == false then return end
		local mod = VALID_MODS[active.mod] and active.mod or ""
		local button = VALID_BUTTONS[active.button] and active.button or "1"
		local targetCombo = mod .. button
		for j, other in ipairs(bindings) do
			if j ~= activeIdx and type(other) == "table" and other.enabled ~= false then
				local oMod = VALID_MODS[other.mod] and other.mod or ""
				local oBtn = VALID_BUTTONS[other.button] and other.button or "1"
				if (oMod .. oBtn) == targetCombo then
					other.enabled = false
				end
			end
		end
	end

	local function EnsureActionProxy(frame, fieldKey, actionType)
		local proxy = frame[fieldKey]
		if not proxy then
			proxy = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")
			proxy:SetAllPoints(frame)
			proxy:EnableMouse(false)
			proxy:RegisterForClicks("AnyUp")
			proxy:SetAttribute("useOnKeyDown", false)
			proxy:SetAttribute("useparent-unit", true)
			proxy:SetAttribute("useparent-unitsuffix", true)
			proxy:SetAttribute("useparent-toggleForVehicle", true)
			proxy:SetAttribute("useparent-menu-function", true)
			frame[fieldKey] = proxy
		end
		if proxy:GetAttribute("*type*") ~= actionType then
			proxy:SetAttribute("*type*", actionType)
		end
		return proxy
	end

	local function ApplyClickCastToFrame(frame, plan)
		if not frame then return end
		if InCombatLockdown() then
			pendingClickCastUpdate = true
			return
		end
		if pendingHeaderRegister[frame] then
			if _G.ClickCastHeader and _G.ClickCastHeader.RegisterFrame then
				pcall(_G.ClickCastHeader.RegisterFrame, _G.ClickCastHeader, frame)
			end
			pendingHeaderRegister[frame] = nil
		end
		if not IsClickCastEnabled() or not plan or not IsScopeEnabled(clickCastFrames[frame]) then
			ClearManagedAttrs(frame)
			return
		end
		local attrs = frame._brunClickCastAttrs
		if not attrs then
			attrs = {}
			frame._brunClickCastAttrs = attrs
		end
		local defaultMenu = frame._brunDefaultMenuType or frame:GetAttribute("*type2") or "togglemenu"
		for key in pairs(attrs) do
			if plan[key] == nil then
				frame:SetAttribute(key, nil)
				attrs[key] = nil
			end
		end
		for key, val in pairs(plan) do
			local resolved = val
			if val == "__TARGET_PROXY__" then
				resolved = EnsureActionProxy(frame, "_brunTargetProxy", "target")
			elseif val == "__MENU_PROXY__" then
				resolved = EnsureActionProxy(frame, "_brunMenuProxy", defaultMenu)
			end
			SetManagedAttr(frame, attrs, key, resolved)
		end
	end

	ns.RegisterClickCastFrame = function(frame, scope)
		if not frame or clickCastFrames[frame] then return end
		scope = scope or "group"
		clickCastFrames[frame] = scope
		frame._brunDefaultMenuType = frame:GetAttribute("*type2") or "togglemenu"
		if scope == "group" then
			_G.ClickCastFrames = _G.ClickCastFrames or {}
			if not _G.ClickCastFrames[frame] then
				_G.ClickCastFrames[frame] = true
			end
		end
		if InCombatLockdown() then
			if scope == "group" then
				pendingHeaderRegister[frame] = true
			end
			pendingClickCastUpdate = true
			return
		end
		if scope == "group" and _G.ClickCastHeader and _G.ClickCastHeader.RegisterFrame then
			pcall(_G.ClickCastHeader.RegisterFrame, _G.ClickCastHeader, frame)
		end
		ApplyClickCastToFrame(frame, ResolveClickCastPlan())
	end

	ns.UpdateClickCastFrames = function()
		if InCombatLockdown() then
			pendingClickCastUpdate = true
			return
		end
		pendingClickCastUpdate = false
		local plan = ResolveClickCastPlan()
		for frame in pairs(clickCastFrames) do
			ApplyClickCastToFrame(frame, plan)
		end
	end

	ns.ResetClassClickCastBindings = function()
		if ns.GetClickCastDB then
			ns.GetClickCastDB()[playerClass] = BuildDefaultClassBindings()
		end
		ns.UpdateClickCastFrames()
		return ns.GetClickCastBindings()
	end

	local function IsFrameClickCastTooltipActive(frame)
		return frame ~= nil
			and clickCastFrames[frame] ~= nil
			and IsClickCastEnabled()
			and IsScopeEnabled(clickCastFrames[frame])
			and GetClickCastTooltipMode() ~= "off"
			and #resolvedTooltipEntries > 0
	end

	local function AppendClickCastTooltip(tooltip, owner)
		if not tooltip or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
		if not IsFrameClickCastTooltipActive(owner) then return end

		local mode = GetClickCastTooltipMode()
		local activeMod = GetCurrentModifierPrefix()
		local badge = MOD_BADGE_LABELS[activeMod] or activeMod

		local lr, lg, lb = 0.95, 0.82, 0.40
		if activeMod ~= "" then
			lr, lg, lb = 1, 0.84, 0.30
		end

		tooltip:AddLine(" ")
		if mode == "modifier" then
			local matchedEntries = {}
			local seenOther = {}
			local otherMods = {}
			for _, entry in ipairs(resolvedTooltipEntries) do
				if entry.mod == activeMod then
					table.insert(matchedEntries, entry)
				elseif entry.mod ~= "" and not seenOther[entry.mod] then
					seenOther[entry.mod] = true
					table.insert(otherMods, entry.mod)
				end
			end

			if activeMod == "" then
				local rightHeader = "No Modifier"
				if #otherMods > 0 then
					local labels = {}
					for _, m in ipairs(otherMods) do
						table.insert(labels, MOD_BADGE_LABELS[m] or m)
					end
					rightHeader = "Hold: " .. table.concat(labels, ", ")
				end
				tooltip:AddDoubleLine("Click-Cast", rightHeader, 1, 0.56, 0.12, 0.58, 0.58, 0.65)
			else
				tooltip:AddDoubleLine("Click-Cast", badge, 1, 0.56, 0.12, 1, 0.85, 0.25)
			end

			if #matchedEntries == 0 then
				tooltip:AddLine("No bindings for " .. badge, 0.55, 0.55, 0.62)
			else
				for _, entry in ipairs(matchedEntries) do
					local actionText, rr, rg, rb = FormatTooltipEntryAction(entry)
					tooltip:AddDoubleLine(FormatComboLabel(entry.mod, entry.button), actionText, lr, lg, lb, rr, rg, rb)
				end
			end
		else
			if activeMod == "" then
				tooltip:AddDoubleLine("Click-Cast", badge, 1, 0.56, 0.12, 0.58, 0.58, 0.65)
			else
				tooltip:AddDoubleLine("Click-Cast", badge, 1, 0.56, 0.12, 1, 0.85, 0.25)
			end
			for _, entry in ipairs(resolvedTooltipEntries) do
				local actionText, rr, rg, rb = FormatTooltipEntryAction(entry)
				local keyLabel = FormatComboLabel(entry.mod, entry.button)
				if entry.mod == activeMod then
					tooltip:AddDoubleLine(keyLabel, actionText, lr, lg, lb, rr, rg, rb)
				else
					tooltip:AddDoubleLine(keyLabel, actionText, 0.46, 0.46, 0.52, 0.56, 0.56, 0.62)
				end
			end
		end
	end

	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
			if not tooltip or tooltip ~= GameTooltip then return end
			if tooltip.IsForbidden and tooltip:IsForbidden() then return end
			local owner = tooltip:GetOwner()
			if owner and IsFrameClickCastTooltipActive(owner) then
				postCallFired = true
				AppendClickCastTooltip(tooltip, owner)
			end
		end)
	end

	if GameTooltip and GameTooltip.HookScript then
		GameTooltip:HookScript("OnHide", function()
			hoveredClickCastFrame = nil
		end)
	end

	ns.OnClickCastFrameEnter = function(frame)
		hoveredClickCastFrame = (frame and clickCastFrames[frame]) and frame or nil
		postCallFired = false
	end

	ns.PostClickCastUnitTooltip = function(tooltip, frame)
		if not postCallFired and tooltip and frame and IsFrameClickCastTooltipActive(frame) then
			AppendClickCastTooltip(tooltip, frame)
			tooltip:Show()
		end
	end

	ns.OnClickCastFrameLeave = function(frame)
		if hoveredClickCastFrame == frame then
			hoveredClickCastFrame = nil
		end
	end

	local function RefreshHoveredClickCastTooltip()
		if not hoveredClickCastFrame or not GameTooltip or (GameTooltip.IsForbidden and GameTooltip:IsForbidden()) then
			return
		end
		if not GameTooltip:IsShown() or GameTooltip:GetOwner() ~= hoveredClickCastFrame then
			hoveredClickCastFrame = nil
			return
		end
		if not IsFrameClickCastTooltipActive(hoveredClickCastFrame) then
			return
		end
		local unit = hoveredClickCastFrame.__unit or hoveredClickCastFrame:GetAttribute("unit")
		if not unit or not UnitExists(unit) then
			return
		end
		postCallFired = false
		GameTooltip:SetUnit(unit)
		if not postCallFired then
			AppendClickCastTooltip(GameTooltip, hoveredClickCastFrame)
			GameTooltip:Show()
		end
	end

	local ccWatcher = CreateFrame("Frame")
	ccWatcher:RegisterEvent("PLAYER_LOGIN")
	ccWatcher:RegisterEvent("SPELLS_CHANGED")
	ccWatcher:RegisterEvent("PLAYER_TALENT_UPDATE")
	ccWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
	ccWatcher:RegisterEvent("MODIFIER_STATE_CHANGED")
	ccWatcher:SetScript("OnEvent", function(_, event)
		if event == "MODIFIER_STATE_CHANGED" then
			RefreshHoveredClickCastTooltip()
			return
		end
		if event == "PLAYER_REGEN_ENABLED" and not pendingClickCastUpdate then return end
		ns.UpdateClickCastFrames()
	end)
end
