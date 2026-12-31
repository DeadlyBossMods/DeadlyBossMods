---@class DBMCoreNamespace
local private = select(2, ...)

local L = DBM_CORE_L
local CL = DBM_COMMON_L

---@class DBM
local DBM = private:GetPrototype("DBM")
---@class DBMMod
local bossModPrototype = private:GetPrototype("DBMMod")
local tableUtils = private:GetPrototype("TableUtils")
local removeEntry = tableUtils.removeEntry

-- Local tracking table for duplicate option detection
local checkDuplicateObjects = {}

---------------
--  Options  --
---------------
---@param name any Option name must be string, but language server gets confused if it's not set to any
---@param default SpecFlags|boolean?
---@param cat string? category type: ie "timer", "announce", "misc", "sound", etc
---@param func any? Custom function to call when option is changed
---@param extraOption string|number? Timer color; pass 0 for announce objects to enable per-object color options
---@param extraOptionTwo string|number? Used for attached options such as countdown voice or special warning note
---@param spellId any? spellId to group with other options for same spell
---@param optionSubType string? ie "gtfo", "adds", "achievement", "stage", etc
---@param waCustomName string? used to inject custom weak aura spellId key text
function bossModPrototype:AddBoolOption(name, default, cat, func, extraOption, extraOptionTwo, spellId, optionSubType, waCustomName)
	if checkDuplicateObjects[name] and name ~= "timer_berserk" then
		DBM:Debug("|cffff0000Option already exists for: |r" .. name)
	else
		checkDuplicateObjects[name] = true
	end
	cat = cat or "misc"
	self.DefaultOptions[name] = (default == nil) or default
	if cat == "timer" then
		self.DefaultOptions[name .. "TColor"] = extraOption or 0
		self.DefaultOptions[name .. "CVoice"] = extraOptionTwo or 0
	elseif cat == "announce" and extraOption ~= nil then
		self.DefaultOptions[name .. "Color"] = 0
	end
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[name] = (default == nil) or default
	if cat == "timer" then
		self.Options[name .. "TColor"] = extraOption or 0
		self.Options[name .. "CVoice"] = extraOptionTwo or 0
	elseif cat == "announce" and extraOption ~= nil then
		self.Options[name .. "Color"] = 0
	end
	if self.noHardcodedOptions and (cat == "announce" or cat == "timer" or cat == "icon" or cat == "nameplate" or cat == "yell") and optionSubType ~= "roleplay" then return end
	if spellId then
		if waCustomName then--Do custom shit for options using invalid spellIds as weak auras keys
			self:GroupWASpells(waCustomName, spellId, name)
		else
			if optionSubType and optionSubType == "achievement" then
				spellId = "at" .. spellId--"at" for achievement timer
			end
			local optionTypeMatch = optionSubType or ""
			if not optionTypeMatch:find("stage") then
				self:GroupSpells(spellId, name)
			end
		end
	end
	self:SetOptionCategory(name, cat, optionSubType, waCustomName)
	if func then
		self.optionFuncs = self.optionFuncs or {}
		self.optionFuncs[name] = func
	end
end

---@param name any
---@param default SpecFlags|boolean?
---@param defaultSound number|string? 0 for unified warning Auto, 1-4 for built-in special sounds, or a custom sound path
---@param cat string? category type: ie "timer", "announce", "misc", "sound", etc
---@param spellId any? spellId to group with other options for same spell
---@param optionType string?
---@param waCustomName string? used to inject custom weak aura spellId key text
function bossModPrototype:AddSpecialWarningOption(name, default, defaultSound, cat, spellId, optionType, waCustomName)
	if checkDuplicateObjects[name] then
		DBM:Debug("|cffff0000Option already exists for: |r" .. name)
	else
		checkDuplicateObjects[name] = true
	end
	cat = cat or "announce"
	self.DefaultOptions[name] = (default == nil) or default
	self.DefaultOptions[name .. "SWSound"] = defaultSound or 1
	self.DefaultOptions[name .. "SWNote"] = true
	self.DefaultOptions[name .. "Color"] = 0
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[name] = (default == nil) or default
	self.Options[name .. "SWSound"] = defaultSound or 1
	self.Options[name .. "SWNote"] = true
	self.Options[name .. "Color"] = 0
	if self.noHardcodedOptions then return end
	if spellId then
		if waCustomName then--Do custom shit for options using invalid spellIds as weak auras keys
			self:GroupWASpells(waCustomName, spellId, name)
		else
			self:GroupSpells(spellId, name)
		end
	end
	self:SetOptionCategory(name, cat, optionType, waCustomName)
end

---@meta
---@alias paSubTypes
---|0: Generic subtype for generalized use
---|1: Custom subtype for when targetted by the aura spell
---|2: Custom subtype for when standing in the aura spell (GTFO)
---|3: Custom subtype for lingering debuffs (such as dots, or increased damage taken)
---@param auraspellId number|number[] must match debuff ID(s); if a table, the first ID forms the option key and all IDs share the same sound
---@param default SpecFlags|boolean?
---@param groupSpellId number? is used if a diff option key is used in all other options with spell (will be quite common)
---@param defaultSound acceptedSASounds? is used to set default Special announce sound (1-4) just like regular special announce objects
---@param subType paSubTypes? 0/nil: default, 1: targetted, 2: gtfo (eligible for the global voice override unless individually customized), 3: post debuff. Also accepts a voice string as shorthand for migrated 6-arg calls.
---@param voice VPSound|VPSound[]|number? voice pack media path(s) for zone-based aura sound registration. Tables are paired by index with voiceVersion and soundType; scalar values broadcast to every table entry. Also accepts the shorthand voiceVersion number when subType is passed as a voice string.
---@param voiceVersion number|number[]? required voice pack version(s); if voice pack version is below this value, falls back to default sound
---@param soundType number|number[]? UnitAuraSoundTrigger(s): 0 = added, 1 = applications increased, 2 = removed; defaults to 0
---@param difficultyVoices table<number, VPSound>? voice pack media path overrides keyed by Blizzard difficulty index; voice remains the fallback
---@param throttleSeconds number? minimum seconds between sound plays for this aura; defaults to 3
---@param unit string? Defaults to player. "boss" covers boss1-10, "cotank" uses configured co-tank slots, and "nameplate" covers visible nameplate1-40, including friendly nameplates. Nameplates must be enabled. Other values are individual unit tokens.
---@param optionSuffix string? Stable unique suffix for a separate option using the same aura ID; starts with a letter, contains only letters, digits, or underscores, and must not end in "SWSound".
function bossModPrototype:AddAuraSoundOption(auraspellId, default, groupSpellId, defaultSound, subType, voice, voiceVersion, soundType, difficultyVoices, throttleSeconds, unit, optionSuffix)
	if type(subType) == "string" then
		local shorthandVoiceVersion = type(voice) == "number" and voice or nil
		voice = subType
		voiceVersion = shorthandVoiceVersion
		subType = nil
	end
	local optionId
	if type(auraspellId) == "table" then
		optionId = auraspellId[1]
	else
		optionId = auraspellId
	end
	if type(optionId) ~= "number" then
		DBM:Debug("Attempting to add aura sound failed due to invalid optionId type for mod " .. self.id, 2, nil, nil, true)
		return
	end
	if optionSuffix ~= nil and (type(optionSuffix) ~= "string" or not optionSuffix:match("^[%a][%w_]*$")) then
		DBM:Debug("Attempting to add aura sound failed due to invalid option suffix for mod " .. self.id, 2, nil, nil, true)
		return
	end
	if optionSuffix and optionSuffix:match("SWSound$") then
		DBM:Debug("Attempting to add aura sound failed because option suffix ends in reserved SWSound for mod " .. self.id, 2, nil, nil, true)
		return
	end
	local optionKey = optionSuffix and (optionId .. "_" .. optionSuffix) or optionId
	local optionName = "PrivateAuraSound" .. optionKey
	self.DefaultOptions[optionName] = (default == nil) or default
	self.DefaultOptions[optionName .. "SWSound"] = defaultSound or 1
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[optionName] = (default == nil) or default
	--12.1 and later check, we accept any aura, if it exists
	if not DBM:DoesSpellExist(optionId) then
		DBM:Debug("Attempting to add aura sound failed because spell ID " .. optionId .. " does not exist. Check spell ID and try again for mod " .. self.id, 1, nil, nil, true)
		return
	end
	self.Options[optionName .. "SWSound"] = defaultSound or 1
	subType = subType or 0
	if unit == "boss" then
		self.localization.options[optionName] = L.AUTO_AURASOUND_BOSS:format(optionId)
	elseif unit == "cotank" then
		self.localization.options[optionName] = L.AUTO_AURASOUND_COTANK:format(optionId)
	elseif unit == "nameplate" then
		self.localization.options[optionName] = L.AUTO_AURASOUND_NAMEPLATE:format(optionId)
	elseif unit and unit ~= "player" then
		self.localization.options[optionName] = L.AUTO_AURASOUND_UNIT:format(optionId, unit)
	elseif subType == 1 then
		self.localization.options[optionName] = L.AUTO_PRIVATEAURA_OPTION_TARGET_TEXT:format(optionId)
	elseif subType == 2 then
		self.localization.options[optionName] = L.AUTO_PRIVATEAURA_OPTION_GTFO_TEXT:format(optionId)
	elseif subType == 3 then
		self.localization.options[optionName] = L.AUTO_PRIVATEAURA_OPTION_POST_TEXT:format(optionId)
	else
		self.localization.options[optionName] = L.AUTO_PRIVATEAURA_OPTION_TEXT:format(optionId)
	end
--	if not DBM.Options.GroupOptionsExcludePA then
		self:GroupSpellsPA(groupSpellId or optionId, optionName)
--	end
	self:SetOptionCategory(optionName, "paura", nil, nil, true)
	-- Store for zone-based registration in Loading's SecondaryLoadCheck, keyed by exact zone IDs captured from SetZone at option registration time.
	if voice then
		if self.zones then
			-- C_UnitAuras accepts one voice/trigger combination per registration. To support sounds on
			-- several aura transitions, tables are zipped by index while scalar values broadcast to every
			-- table entry. Each complete combination remains an independent pending tuple, preserving the
			-- existing RegisterZoneAuraSounds/RefreshAuraSound consumer contract. A missing table entry is
			-- never defaulted: it is skipped below so a malformed registration cannot play the wrong sound.
			local voiceIsTable = type(voice) == "table"
			local voiceVersionIsTable = type(voiceVersion) == "table"
			local soundTypeIsTable = type(soundType) == "table"
			local registrationCount = math.max(voiceIsTable and #voice or 1, voiceVersionIsTable and #voiceVersion or 1, soundTypeIsTable and #soundType or 1)
			local invalidRegistration
			for i = 1, registrationCount do
				local pairedVoice = voiceIsTable and voice[i] or voice
				local pairedVoiceVersion = voiceVersion or 0
				if voiceVersionIsTable then
					---@cast voiceVersion number[]
					pairedVoiceVersion = voiceVersion[i]
				end
				local pairedSoundType = soundType or 0
				if soundTypeIsTable then
					---@cast soundType number[]
					pairedSoundType = soundType[i]
				end
				if pairedVoice and pairedVoiceVersion ~= nil and pairedSoundType ~= nil then
					if not self.pendingPASoundsByZone then self.pendingPASoundsByZone = {} end
					for zoneID in pairs(self.zones) do
						self.pendingPASoundsByZone[zoneID] = self.pendingPASoundsByZone[zoneID] or {}
						self.pendingPASoundsByZone[zoneID][#self.pendingPASoundsByZone[zoneID] + 1] = {auraspellId, pairedVoice, pairedVoiceVersion, pairedSoundType, difficultyVoices, throttleSeconds, subType, unit, optionKey}
					end
				else
					invalidRegistration = true
				end
			end
			if invalidRegistration then
				DBM:Debug("Attempting to add aura sound failed due to mismatched voice, voiceVersion, or soundType tables for mod " .. self.id, 2, nil, nil, true)
			end
		end
	end
end

---Temporary backwards-compatibility wrapper for pre-12.1 naming.
function bossModPrototype:AddPrivateAuraSoundOption(...)
	return self:AddAuraSoundOption(...)
end

---Object for customizing blizzard timeline object with colors and sounds
---@param spellId number SpellID used for option text and saved variables
---@param default SpecFlags|boolean?
---@param defaultColor timerColorType ColorId 1-6 for color bar by type
---@param defaultVoice number? VoiceId for countdown voice
---@param groupSpellId number? is used if a diff option key is used in all other options with spell (will be quite common)
function bossModPrototype:AddCustomTimerOptions(spellId, default, defaultColor, defaultVoice, groupSpellId)
	self.DefaultOptions["CustomTimerOption" .. spellId] = (default == nil) or default
	--Note:, TColor and CVoice are generated in AddBoolOption
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["CustomTimerOption" .. spellId] = (default == nil) or default
	self.localization.options["CustomTimerOption" .. spellId] = L.AUTO_CUSTOMTIMER_OPTION_TEXT:format(spellId)
	self:GroupSpellsPA(groupSpellId or spellId, "CustomTimerOption" .. spellId)
	self:AddBoolOption("CustomTimerOption" .. spellId, default, "timer", nil, defaultColor, defaultVoice, spellId)
end

---Object for customizing blizzard alerts to be shown or what sound plays for them
---@param auraspellId number SpellID used for option text and saved variables
---@param default SpecFlags|boolean?
---@param defaultSound acceptedSASounds is used to set default Special announce sound (1-4) just like regular special announce objects
---@param groupSpellId number? is used if a diff option key is used in all other options with spell (will be quite common)
function bossModPrototype:AddCustomAlertSoundOption(auraspellId, default, defaultSound, groupSpellId)
	self.DefaultOptions["CustomAlertOption" .. auraspellId] = (default == nil) or default
	self.DefaultOptions["CustomAlertOption" .. auraspellId .. "SWSound"] = defaultSound
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["CustomAlertOption" .. auraspellId] = (default == nil) or default
	self.Options["CustomAlertOption" .. auraspellId .. "SWSound"] = defaultSound or 1
	self.localization.options["CustomAlertOption" .. auraspellId] = L.AUTO_CUSTOMALERT_OPTION_TEXT:format(auraspellId)
	self:GroupSpellsPA(groupSpellId or auraspellId, "CustomAlertOption" .. auraspellId)
	self:SetOptionCategory("CustomAlertOption" .. auraspellId, "announce")
end

---@meta
---@alias iconTypes
---|0: Player icon using no sorting. Most common in boss mods
---|1: Player icon using melee > ranged with alphabetical sorting on multiple melee
---|2: Player icon using melee > ranged with raid roster index sorting on multiple melee
---|3: Player icon using ranged > melee with alphabetical sorting on multiple ranged
---|4: Player icon using ranged > melee with raid roster index sorting on multiple ranged
---|5: NPC icon using feature that chooses ideal setter. Always use 5 for NPCS
---|6: Player icon using only alphabetical sorting
---|7: Player icon using only raid roster index sorting
---|8: Player icon using tank > non tank with alphabetical sorting on multiple melee
---|9: Player icon using tank > non tank with raid roster index sorting on multiple melee
---|10: Player icon using melee > ranged > healer
---|11: Player icon using tank > dps > healer
---@param default SpecFlags|boolean?
---@param iconType iconTypes?
---@param iconsUsed table? table defining used icons such as {1, 2, 3}
---@param conflictWarning boolean? set to true if this mod has 2 or more icon options that use the same icons
function bossModPrototype:AddSetIconOption(name, spellId, default, iconType, iconsUsed, conflictWarning, groupSpellId)
	self.DefaultOptions[name] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[name] = (default == nil) or default
	if self.noHardcodedOptions then return end
	if (groupSpellId or spellId) and not DBM.Options.GroupOptionsExcludeIcon then
		self:GroupSpells(groupSpellId or spellId, name)
	end
	self:SetOptionCategory(name, "icon")
	--Legacy notice about outdated bool and nil support
	--Will be removed before TWW
	iconType = iconType or 0
	if type(iconType) ~= "number" then
		error("DBM iconType must be a number. If you are seeing this error your content mods are probabably out of date")
	end
	if iconType == 1 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_MELEE_A:format(spellId) or self.localization.options[name]
	elseif iconType == 2 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_MELEE_R:format(spellId) or self.localization.options[name]
	elseif iconType == 3 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_RANGED_A:format(spellId) or self.localization.options[name]
	elseif iconType == 4 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_RANGED_R:format(spellId) or self.localization.options[name]
	elseif iconType == 5 then
		--NPC/Mob setting uses icon elect feature and needs to establish latency check table
		if not self.findFastestComputer then
			self.findFastestComputer = {}
		end
		self.findFastestComputer[#self.findFastestComputer + 1] = name
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_NPCS:format(spellId) or self.localization.options[name]
	elseif iconType == 6 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_ALPHA:format(spellId) or self.localization.options[name]
	elseif iconType == 7 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_ROSTER:format(spellId) or self.localization.options[name]
	elseif iconType == 8 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_TANK_A:format(spellId) or self.localization.options[name]
	elseif iconType == 9 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_TANK_R:format(spellId) or self.localization.options[name]
	elseif iconType == 10 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_MRH:format(spellId) or self.localization.options[name]
	elseif iconType == 11 then
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS_TOH:format(spellId) or self.localization.options[name]
	else--Type 0 (Generic for targets)
		self.localization.options[name] = spellId and L.AUTO_ICONS_OPTION_TARGETS:format(spellId) or self.localization.options[name]
	end
	--A table defining used icons by number, insert icon textures to end of option
	if iconsUsed then
		self.localization.options[name] = self.localization.options[name] .. " ("
		for i = 1, #iconsUsed do
			--Texture ID 137009 if direct calling RaidTargetingIcons stops working one day
			---
			if 		iconsUsed[i] == 1 then		self.localization.options[name] = self.localization.options[name] .. CL.STAR_ICON_SMALL
			elseif	iconsUsed[i] == 2 then		self.localization.options[name] = self.localization.options[name] .. CL.CIRCLE_ICON_SMALL
			elseif	iconsUsed[i] == 3 then		self.localization.options[name] = self.localization.options[name] .. CL.DIAMOND_ICON_SMALL
			elseif	iconsUsed[i] == 4 then		self.localization.options[name] = self.localization.options[name] .. CL.TRIANGLE_ICON_SMALL
			elseif	iconsUsed[i] == 5 then		self.localization.options[name] = self.localization.options[name] .. CL.MOON_ICON_SMALL
			elseif	iconsUsed[i] == 6 then		self.localization.options[name] = self.localization.options[name] .. CL.SQUARE_ICON_SMALL
			elseif	iconsUsed[i] == 7 then		self.localization.options[name] = self.localization.options[name] .. CL.CROSS_ICON_SMALL
			elseif	iconsUsed[i] == 8 then		self.localization.options[name] = self.localization.options[name] .. CL.SKULL_ICON_SMALL
			end
		end
		self.localization.options[name] = self.localization.options[name] .. ")"
		if conflictWarning then
			self.localization.options[name] = self.localization.options[name] .. L.AUTO_ICONS_OPTION_CONFLICT
		end
	end
end

---Still used for situations we may use static arrows to point for a specific way to move. Legacy arrows also supported toward/away from specific player units
---@meta
---@alias arrowTypes
---|1: Shows an arrow pointing toward player target
---|2: Shows an arrow pointing away from player target
---|3: Shows an arrow pointing toward specific location
---@param name string Option name
---@param spellId number if used, auto localizes using spell or journal id. if left blank uses generic description
---@param default SpecFlags|boolean?
---@param isRunTo arrowTypes|number
function bossModPrototype:AddArrowOption(name, spellId, default, isRunTo)
	if isRunTo == true then isRunTo = 2 end--Support legacy
	self.DefaultOptions[name] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[name] = (default == nil) or default
	self:GroupSpells(spellId, name)
	self:SetOptionCategory(name, "misc")
	if isRunTo == 2 then
		self.localization.options[name] = L.AUTO_ARROW_OPTION_TEXT:format(spellId)
	elseif isRunTo == 3 then
		self.localization.options[name] = L.AUTO_ARROW_OPTION_TEXT3:format(spellId)
	else
		self.localization.options[name] = L.AUTO_ARROW_OPTION_TEXT2:format(spellId)
	end
end

---@param name string Option name
---@param spellId number if used, auto localizes using spell or journal id. if left blank uses generic description
---@param default SpecFlags|boolean?
---@param forceDBM boolean? Used in very rare cases we need to use nameplate feature without a clean place to use enable/disable callbacks for 3rd party NP addons
function bossModPrototype:AddNamePlateOption(name, spellId, default, forceDBM)
	if not spellId then
		error("AddNamePlateOption must provide valid spellId", 2)
	end
	self.DefaultOptions[name] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options[name] = (default == nil) or default
	if self.noHardcodedOptions then return end
	self:GroupSpells(spellId, name)
	self:SetOptionCategory(name, "nameplate")
	self.localization.options[name] = forceDBM and L.AUTO_NAMEPLATE_OPTION_TEXT_FORCED:format(spellId) or L.AUTO_NAMEPLATE_OPTION_TEXT:format(spellId)
end

---@param spellId number? if used, auto localizes using spell or journal id. if left blank uses generic description
---@param default SpecFlags|boolean?
function bossModPrototype:AddInfoFrameOption(spellId, default, optionVersion, optionalThreshold)
	local oVersion = ""
	if optionVersion then
		oVersion = tostring(optionVersion)
	end
	self.DefaultOptions["InfoFrame" .. oVersion] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["InfoFrame" .. oVersion] = (default == nil) or default
	if self.noHardcodedOptions then return end
	if spellId then
		self:GroupSpells(spellId, "InfoFrame" .. oVersion)
		if optionalThreshold then
			self.localization.options["InfoFrame" .. oVersion] = L.AUTO_INFO_FRAME_OPTION_TEXT3:format(spellId, optionalThreshold)
		else
			self.localization.options["InfoFrame" .. oVersion] = L.AUTO_INFO_FRAME_OPTION_TEXT:format(spellId)
		end
	else
		self.localization.options["InfoFrame" .. oVersion] = L.AUTO_INFO_FRAME_OPTION_TEXT2
	end
	self:SetOptionCategory("InfoFrame" .. oVersion, "misc")
end


---@meta
---@alias gossipTypes
---|"Action": Auto select gossip choice(s) to perform actions (such as using transports)
---|"Encounter": Auto select gossip choice to start encounter
---|"Buff": Auto select gossip choice(s) for npc or profession buffs
---|"Quest": Auto turn in quests for collected quest items (used by NewQuestTurnIn)
---@param default SpecFlags|boolean?
---@param gossipType gossipTypes|string
---@param optionVersion number?
---@param func function? Called when the option is changed in the GUI
function bossModPrototype:AddGossipOption(default, gossipType, optionVersion, func)
	local oVersion = ""
	if optionVersion then
		oVersion = tostring(optionVersion)
	end
	self.DefaultOptions["AutoGossip" .. gossipType .. oVersion] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["AutoGossip" .. gossipType .. oVersion] = (default == nil) or default
	if gossipType == "Action" then
		self.localization.options["AutoGossip" .. gossipType .. oVersion] = L.AUTO_GOSSIP_PERFORM_ACTION
	elseif gossipType == "Encounter" then
		self.localization.options["AutoGossip" .. gossipType .. oVersion] = L.AUTO_GOSSIP_START_ENCOUNTER
	elseif gossipType == "Quest" then
		self.localization.options["AutoGossip" .. gossipType .. oVersion] = L.AUTO_GOSSIP_QUESTS
	else--Buff
		self.localization.options["AutoGossip" .. gossipType .. oVersion] = L.AUTO_GOSSIP_BUFFS
	end
	self:SetOptionCategory("AutoGossip" .. gossipType .. oVersion, "misc")
	if func then
		self.optionFuncs = self.optionFuncs or {}
		self.optionFuncs["AutoGossip" .. gossipType .. oVersion] = func
	end
end

---@param default SpecFlags|boolean?
---@param maxLevel number? set max level if you want to disable this readycheck from firing at a certain point
function bossModPrototype:AddReadyCheckOption(questId, default, maxLevel)
	self.readyCheckQuestId = questId
	self.readyCheckMaxLevel = maxLevel or 999
	self.DefaultOptions["ReadyCheck"] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["ReadyCheck"] = (default == nil) or default
	self.localization.options["ReadyCheck"] = L.AUTO_READY_CHECK_OPTION_TEXT
	self:SetOptionCategory("ReadyCheck", "misc")
end

---@param name string Option Name
---@param default SpecFlags|boolean?
function bossModPrototype:AddSpeedClearOption(name, default)
	self.DefaultOptions["SpeedClearTimer"] = (default == nil) or default
	if type(default) == "string" then
		default = self:GetRoleFlagValue(default)
	end
	self.Options["SpeedClearTimer"] = (default == nil) or default
	if self.noHardcodedOptions then return end
	self:SetOptionCategory("SpeedClearTimer", "timer")
	self.localization.options["SpeedClearTimer"] = L.AUTO_SPEEDCLEAR_OPTION_TEXT
end

-- FIXME: this function does not reset any settings to default if you remove an option in a later revision and a user has selected this option in an earlier revision were it still was available
-- this will be fixed as soon as it is necessary due to removed options ;-)
---@param name string Option Name
---@param options table Options table
---@param default any Which table entry is default
---@param cat string? Option Category. If left blank, defaults to "misc"
---@param func any?
---@param spellId number? spellId used for option category grouping
function bossModPrototype:AddDropdownOption(name, options, default, cat, func, spellId)
	cat = cat or "misc"
	self.DefaultOptions[name] = {type = "dropdown", value = default}
	self.Options[name] = default
	if self.noHardcodedOptions then return end
	if spellId then
		self:GroupSpells(spellId, name)
	end
	self:SetOptionCategory(name, cat)
	self.dropdowns = self.dropdowns or {}
	self.dropdowns[name] = options
	if func then
		self.optionFuncs = self.optionFuncs or {}
		self.optionFuncs[name] = func
	end
end

function bossModPrototype:AddOptionSpacer(cat)
	if self.noHardcodedOptions then return end
	cat = cat or "misc"
	if self.optionCategories[cat] then
		tinsert(self.optionCategories[cat], DBM_OPTION_SPACER)
	end
end

do
	local lineCount = 1

	function bossModPrototype:AddOptionLine(text, cat, forceIgnore)
		if self.noHardcodedOptions then return end
		if self.addon and not forceIgnore then
			self.groupOptions["line" .. lineCount] = text
			lineCount = lineCount + 1
		else
			cat = cat or "misc"
			if not self.optionCategories[cat] then
				self.optionCategories[cat] = {}
			end
			if self.optionCategories[cat] then
				tinsert(self.optionCategories[cat], {line = true, text = text})
			end
		end
	end
end

function bossModPrototype:AddAnnounceSpacer()
	return self:AddOptionSpacer("announce")
end

function bossModPrototype:AddTimerSpacer()
	return self:AddOptionSpacer("timer")
end

function bossModPrototype:AddAnnounceLine(text)
	return self:AddOptionLine(text, "announce")
end

function bossModPrototype:AddTimerLine(text)
	return self:AddOptionLine(text, "timer")
end

function bossModPrototype:AddNamePlateLine(text)
	return self:AddOptionLine(text, "nameplate")
end

function bossModPrototype:AddIconLine(text)
	return self:AddOptionLine(text, "icon")
end

function bossModPrototype:AddMiscLine(text)
	return self:AddOptionLine(text, "misc", true)
end

function bossModPrototype:RemoveOption(name)
	self.Options[name] = nil
	for k, options in pairs(self.optionCategories) do
		removeEntry(options, name)
		if #options == 0 then
			self.optionCategories[k] = nil
		end
	end
	if self.optionFuncs then
		self.optionFuncs[name] = nil
	end
end

---This function, which will be called after all iterations of GroupWASpells/GroupSpells will just straight up say "ok now ignore keys these made and just use custom ones" for extremely niche cases
function bossModPrototype:JustSetCustomKeys(catSpell, customKeys)
	catSpell = tostring(catSpell)
	if not self.groupSpells[catSpell] then
		self.groupSpells[catSpell] = {}
	end
	if not self.groupOptions[catSpell] then
		self.groupOptions[catSpell] = {}
	end
	self.groupOptions[catSpell].customKeys = customKeys
end

---Custom function for handling group spells where we want to group by ID, but not use that IDs name (basically a fake Id for purpose of a unified WA key)
---This lets us group options up that aren't using valid IDs, and show the ID it is using for WA in the gui next to custom name
---@param customName string? Used to inject custom weak aura spellId key text
function bossModPrototype:GroupWASpells(customName, ...)
	local spells = {...}
	local catSpell = tostring(tremove(spells, 1))
	if not self.groupSpells[catSpell] then
		self.groupSpells[catSpell] = {}
	end
	for _, spell in ipairs(spells) do
		local sSpell = tostring(spell)
		self.groupSpells[sSpell] = catSpell
		if sSpell ~= catSpell and self.groupOptions[sSpell] then
			if not self.groupOptions[catSpell] then
				self.groupOptions[catSpell] = {}
				self.groupOptions[catSpell].title = customName
			end
			for _, spell2 in ipairs(self.groupOptions[sSpell]) do
				tinsert(self.groupOptions[catSpell], spell2)
			end
			self.groupOptions[sSpell] = nil
		end
	end
end

---Duplicate function just for auras to do literally same thing as GroupSpells without ability to pass extra arg
function bossModPrototype:GroupSpellsPA(...)
	local spells = {...}
	local catSpell = tostring(tremove(spells, 1))
	if not self.groupSpells[catSpell] then
		self.groupSpells[catSpell] = {}
	end
	for _, spell in ipairs(spells) do
		local sSpell = tostring(spell)
		self.groupSpells[sSpell] = catSpell
		if sSpell ~= catSpell and self.groupOptions[sSpell] then
			if not self.groupOptions[catSpell] then
				self.groupOptions[catSpell] = {}
				self.groupOptions[catSpell].hasPrivate = true--This single line is basically why GroupSpellsPA had to duplicate GroupSpells
			end
			for _, spell2 in ipairs(self.groupOptions[sSpell]) do
				tinsert(self.groupOptions[catSpell], spell2)
			end
			self.groupOptions[sSpell] = nil
		end
	end
end

function bossModPrototype:GroupSpells(...)
	local spells = {...}
	local catSpell = tostring(tremove(spells, 1))
	if not self.groupSpells[catSpell] then
		self.groupSpells[catSpell] = {}
	end
	for _, spell in ipairs(spells) do
		local sSpell = tostring(spell)
		self.groupSpells[sSpell] = catSpell
		if sSpell ~= catSpell and self.groupOptions[sSpell] then
			if not self.groupOptions[catSpell] then
				self.groupOptions[catSpell] = {}
			end
			for _, spell2 in ipairs(self.groupOptions[sSpell]) do
				tinsert(self.groupOptions[catSpell], spell2)
			end
			self.groupOptions[sSpell] = nil
		end
	end
end

---@param name any
---@param cat string category type: ie "timer", "announce", "misc", "sound", etc
---@param optionSubType string? ie "gtfo", "adds", "achievement", "stage", etc
---@param waCustomName string? used to inject custom weak aura spellId key text
---@param hasPrivate boolean? used to mark option as aura option so it displays PA icon in GUI
function bossModPrototype:SetOptionCategory(name, cat, optionSubType, waCustomName, hasPrivate)
	optionSubType = optionSubType or ""
	for _, options in pairs(self.optionCategories) do
		removeEntry(options, name)
	end
	if self.addon and self.groupSpells[name] and not (optionSubType == "adds" or optionSubType == "addscount" or optionSubType == "addscustom" or optionSubType:find("stage") or cat == "icon" and DBM.Options.GroupOptionsExcludeIcon) then--or cat == "paura" and DBM.Options.GroupOptionsExcludePA
		local sSpell = self.groupSpells[name]
		if not self.groupOptions[sSpell] then
			self.groupOptions[sSpell] = {}
		end
		if waCustomName and not self.groupOptions[sSpell].title then
			self.groupOptions[sSpell].title = waCustomName
		end
		if hasPrivate and not self.groupOptions[sSpell].hasPrivate then
			self.groupOptions[sSpell].hasPrivate = true
		end
		tinsert(self.groupOptions[sSpell], name)
	else
		if not self.optionCategories[cat] then
			self.optionCategories[cat] = {}
		end
		tinsert(self.optionCategories[cat], name)
		tinsert(self.categorySort, cat)
	end
end
---Wipes the checkDuplicateObjects table used to track duplicate option registrations
---Called by DBM-Core after options have finished loading
function bossModPrototype:WipeDuplicateOptions()
	wipe(checkDuplicateObjects)
end
