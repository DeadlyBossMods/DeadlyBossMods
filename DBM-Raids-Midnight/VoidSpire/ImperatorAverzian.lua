local mod	= DBM:NewMod(2733, "DBM-Raids-Midnight", 4, 1307)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(240435)
mod:SetEncounterID(3176)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2912)

mod:RegisterCombat("combat")

--NOTE, https://www.wowhead.com/spell=1270949/desolation has event ID of 361 on this fight but doesn't exist?
--TODO, add remaining private auras? most of em are just basic stacks and stuff anchor kinda handles better since we can't warn for stacks
--TODO, do adds have timeline timers? i very much doubt it, possibly see if timers are fixed after spawn and start on spawn
DBM:RegisterAltSpellName(1258880, 28405)--Void Fall -> Knockback
DBM:RegisterAltSpellName(1262776, DBM_COMMON_L.ADDS)--Shadow's Advance -> Adds
DBM:RegisterAltSpellName(1249251, DBM_COMMON_L.AOEDAMAGE)--Dark Upheaval -> AoE
DBM:RegisterAltSpellName(1249265, DBM_COMMON_L.GROUPSOAK)--Umbral Collapse -> Group Soak
DBM:RegisterAltSpellName(1260712, DBM_COMMON_L.ORBS)--Oblivion's Wrath -> Orbs
DBM:RegisterAltSpellName(1280023, DBM_COMMON_L.DEBUFFS)--Void Mark -> Debuffs
local specWarnShadowsAdvance			= mod:Warning({type = "count", spellId = 1262776, color = 2, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn1262776count"})
local specWarnDarkUpheaval				= mod:Warning({type = "count", spellId = 1249251, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1249251count"})
local specWarnUmbralCollapse			= mod:Warning({type = "count", spellId = 1249265, color = 2, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn1249265count"})
local specWarnOblivionWrath				= mod:Warning({type = "dodgecount", spellId = 1260712, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn1260712dodgecount"})
local specWarnVoidFall					= mod:Warning({type = "count", spellId = 1258880, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn1258880count"})
local specWarnMarchofEndless			= mod:Warning({type = "spell", spellId = 1260203, color = 3, special = true, voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn1260203spell"})
local specWarnPitchBulwark				= mod:Warning({type = "interrupt", spellId = 1255702, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1255702interrupt"})--Probably spammy

local timerShadowsAdvanceCD				= mod:NewCDCountTimer("d20.5", 1262776, nil, nil, 2, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerDarkUpheavalCD				= mod:NewCDCountTimer(20.5, 1249251, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerUmbralCollapseCD				= mod:NewCDCountTimer("d20.5", 1249265, nil, nil, nil, 3)
local timerOblivionWrathCD				= mod:NewCDCountTimer(20.5, 1260712, nil, nil, nil, 3)
local timerVoidFallCD					= mod:NewCDCountTimer(20.5, 1258880, nil, nil, nil, 2)
local timerVoidMarkCD					= mod:NewCDCountTimer(20.5, 1280023, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.MAGIC_ICON)

mod:AddAuraSoundOption({1249265,1260203}, true, 1249265, 1, 2, "helpsoak", 2)--Umbral Collapse
mod:AddAuraSoundOption(1280023, true, 1280023, 1, 1, "darknessyou", 19)--Void Marked
mod:AddAuraSoundOption(1283069, true, 1283069, 1, 3, "fixateyou", 19)--Weakened

mod.vb.shadowCount = 0
mod.vb.upheavalCount = 0
mod.vb.CollapseCount = 0
mod.vb.oblivionCount = 0
mod.vb.voidFallCount = 0
mod.vb.voidMarkCount = 0
local badStateDetected = false
local next72IsShadow = false
local next80IsShadow = false
local next80IsVoidMark = false

---@param self DBMMod
	---@param dontSetAlerts boolean? Called when user has disabled DBM bars and is only using timeline, therefore we must still enable SetTimeline calls even in hardcodes
local function setFallback(self, dontSetAlerts)
	--Blizz API fallbacks
	if not dontSetAlerts then
		specWarnShadowsAdvance:SetAlert({194, 195}, "mobsoon", 2, 2)
		specWarnDarkUpheaval:SetAlert(196, "aesoon", 2, 2)
		specWarnUmbralCollapse:SetAlert(197, "gathershare", 2, 2)
		specWarnOblivionWrath:SetAlert(198, "watchorb", 2, 2)
		specWarnVoidFall:SetAlert({199, 209}, "carefly", 2, 2)
		specWarnMarchofEndless:SetAlert(200, "stilldanger", 2, 4)
		specWarnPitchBulwark:SetAlert(201, "kickcast", 2, 2, 0)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerShadowsAdvanceCD:SetTimeline({194, 195}, onlyColor)
	timerDarkUpheavalCD:SetTimeline(196, onlyColor)
	timerUmbralCollapseCD:SetTimeline(197, onlyColor)
	timerOblivionWrathCD:SetTimeline(198, onlyColor)
	timerVoidFallCD:SetTimeline({199, 209}, onlyColor)
	timerVoidMarkCD:SetTimeline(419, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self.vb.shadowCount = 1
	self.vb.upheavalCount = 1
	self.vb.CollapseCount = 1
	self.vb.oblivionCount = 1
	self.vb.voidFallCount = 1
	self.vb.voidMarkCount = 1
	next72IsShadow = false
	next80IsShadow = false
	next80IsVoidMark = false
	if DBM.Options.HardcodedTimer and not badStateDetected then
		self:IgnoreBlizzardAPI()
		self:RegisterShortTermEvents(
			"ENCOUNTER_TIMELINE_EVENT_ADDED",
			"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
		)
		setFallback(self, true)
	else
		setFallback(self)
	end
end

function mod:OnCombatEnd()
	self:TLCountReset()
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersEasy(self, timer, timerExact, eventID, timeInCombat)
		--Logic confirmed against normal, heroic, and LFR
		if timer == 4 or timer == 36 then--Dark Upheaval
			timerDarkUpheavalCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "upheaval", "upheavalCount"))
		elseif timer == 48 or timer == 18 then--Oblivion's Wrath
			timerOblivionWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "oblivion", "oblivionCount"))
		elseif timer == 125 then--Void Fall
			timerVoidFallCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidfall", "voidFallCount"))
			if timeInCombat >= 2 then
				next72IsShadow = true
			end
		elseif timer == 84 or timer == 12 then--Shadow's Advance
			--Blizzard starts two shadows advance on pull, it's only time 84 exists
			--We need to deal with special count handling to work around this quirk
			--Timers passed as string with "d" in front of them to flag allowdouble as true
			if timer == 84 then--First 84 is actually an 72 started 12 seconds early (at same time as the 12). Has same bug as normal 72s
				--Increment count by 1 since it'll start in parallel to the initial 12 second bar
				timerShadowsAdvanceCD:TLStart(84, eventID, self:TLCountStart(eventID, "shadow", "shadowCount") + 1)
				if not timerUmbralCollapseCD:IsBuggedEventID(eventID) then
					--Currently, blizzard has a bug where the 2nd umbral timer that starts for the fight (first 72 second timer)
					--immediately cancels itself with a state of 2, despite fact the timer is actually accurate.
					timerUmbralCollapseCD:SetBuggedEventID(eventID)
					--Hard schedule alert here since blizzard is going to finish their own timer due to a bug on their end
					specWarnUmbralCollapse:Schedule(84, 2)
					specWarnUmbralCollapse:ScheduleVoice(84, "gathershare")
					timerUmbralCollapseCD:Stop()
					timerUmbralCollapseCD:Start(84, self.vb.CollapseCount+1)
				end
			else
				timerShadowsAdvanceCD:TLStart(12, eventID, self:TLCountStart(eventID, "shadow", "shadowCount"))
			end
		elseif timer == 20 then--Umbral Collapse
			timerUmbralCollapseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "collapse", "CollapseCount"))
		elseif timer == 72 then--Can be Shadow's Advance or Umbral Collapse in this pull
			if next72IsShadow then
				timerShadowsAdvanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shadow", "shadowCount"))
				next72IsShadow = false
			else
				timerUmbralCollapseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "collapse", "CollapseCount"))
				if not timerUmbralCollapseCD:IsBuggedEventID(eventID) then--We haven't seen the bugged 72 yet
					--Currently, blizzard has a bug where the 2nd umbral timer that starts for the fight (first 72 second timer)
					--immediately cancels itself with a state of 2, despite fact the timer is actually accurate.
					timerUmbralCollapseCD:SetBuggedEventID(eventID)
					--Hard schedule alert here since blizzard is going to finish their own timer due to a bug on their end
					specWarnUmbralCollapse:Schedule(72, 2)
					specWarnUmbralCollapse:ScheduleVoice(72, "gathershare")
					timerUmbralCollapseCD:Stop()
					timerUmbralCollapseCD:Start(72, self.vb.CollapseCount+1)
				end
			end
		else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersMythic(self, timer, timerExact, eventID, timeInCombat)
		--Logic confirmed against Mythic Week4 logs
		if timer == 4 or timer == 36 or timer == 48 then--Dark Upheaval
			timerDarkUpheavalCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "upheaval", "upheavalCount"))
		elseif timer == 60 or timer == 18 then--Oblivion's Wrath
			timerOblivionWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "oblivion", "oblivionCount"))
		elseif timer == 160 then--Void Fall
			timerVoidFallCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidfall", "voidFallCount"))
			if timeInCombat >= 2 then
				next80IsShadow = true
			end
		elseif timer == 94 or timer == 14 then--Shadow's Advance
			timerShadowsAdvanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shadow", "shadowCount"))
		elseif timer == 32 then--Umbral Collapse
			timerUmbralCollapseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "collapse", "CollapseCount"))
		elseif timer == 20 then--Void Marked
			timerVoidMarkCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidmark", "voidMarkCount"))
			next80IsVoidMark = true
		elseif timer == 80 then--Can be Shadow's Advance, Void Marked, or Umbral Collapse
			if next80IsShadow then
				timerShadowsAdvanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shadow", "shadowCount"))
				next80IsShadow = false
			elseif next80IsVoidMark then
				timerVoidMarkCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidmark", "voidMarkCount"))
				next80IsVoidMark = false
			else
				timerUmbralCollapseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "collapse", "CollapseCount"))
				if not timerUmbralCollapseCD:IsBuggedEventID(eventID) then--We haven't seen the bugged 80 yet
					--Currently, blizzard has a bug where the 2nd umbral timer that starts for the fight (first 80 second timer)
					--immediately cancels itself with a state of 2, despite fact the timer is actually accurate.
					timerUmbralCollapseCD:SetBuggedEventID(eventID)
					--Hard schedule alert here since blizzard is going to finish their own timer due to a bug on their end
					specWarnUmbralCollapse:Schedule(80, 2)
					specWarnUmbralCollapse:ScheduleVoice(80, "gathershare")
					timerUmbralCollapseCD:Stop()
					timerUmbralCollapseCD:Start(80, self.vb.CollapseCount+1)
				end
			end
		else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end
	--Note, bar state changing and canceling is handled by core
	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
--		local eventState = C_EncounterTimeline.GetEventState(eventID)
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		local timeInCombat = GetTime() - self.combatInfo.pull
		if not badStateDetected then
			if self:IsDifficulty("lfr", "normal", "heroic") then
				timersEasy(self, timer, timerExact, eventID, timeInCombat)
			else--Mythic
				timersMythic(self, timer, timerExact, eventID, timeInCombat)
			end
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then--Finished (A bar that's ending, meaning now the cast should be happening soon)
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "upheaval" then
					specWarnDarkUpheaval:Show(eventCount)
					specWarnDarkUpheaval:Play("aesoon")
				elseif eventType == "oblivion" then
					specWarnOblivionWrath:Show(eventCount)
					specWarnOblivionWrath:Play("watchorb")
				elseif eventType == "voidfall" then
					specWarnVoidFall:Show(eventCount)
					specWarnVoidFall:Play("carefly")
				elseif eventType == "shadow" then
					specWarnShadowsAdvance:Show(eventCount)
					specWarnShadowsAdvance:Play("mobsoon")
				elseif eventType == "collapse" then
					if timerUmbralCollapseCD:IsBuggedEventID(eventID) then--This is the bugged umbral timer, we need to ignore it
						timerUmbralCollapseCD:UnsetBuggedEventID(eventID)
						return
					end
					specWarnUmbralCollapse:Show(eventCount)
					specWarnUmbralCollapse:Play("gathershare")
				end
			end
		elseif eventState == 3 then--Canceled/removed
			self:TLCountCancel(eventID)
		end
	end
end
