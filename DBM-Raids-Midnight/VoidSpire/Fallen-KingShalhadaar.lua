local mod	= DBM:NewMod(2736, "DBM-Raids-Midnight", 4, 1307)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(240432)
mod:SetEncounterID(3179)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2912)

mod:RegisterCombat("combat")

--Encounter Event 802 was added in patch 12.0.7 for Fallen Oath
--local warnDespoticCommand					= mod:Warning({type = "count", spellId = 1248697, color = 1, legacyOption = "announce1248697count"})--Hardcode only
DBM:RegisterAltSpellName(1253024, 1248137)--Shattering Twilight -> Dark Star
DBM:RegisterAltSpellName(1243453, DBM_COMMON_L.ORBS)--Void Convergence -> Orbs
DBM:RegisterAltSpellName(1250686, DBM_COMMON_L.AOEDAMAGE)--Twilight Obscurity -> AoE
DBM:RegisterAltSpellName(1248697, DBM_COMMON_L.POOLS)--Despotic Command -> Pools
DBM:RegisterAltSpellName(1254081, DBM_COMMON_L.INTERRUPTS)--Fractured Projection -> Interrupts
DBM:RegisterAltSpellName(1246175, 207544)--Entropic Unraveling -> Beams

local specWarnVoidConvergence				= mod:Warning({type = "count", spellId = 1243453, color = 2, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn1243453count"})
local specWarnFracturedProjection			= mod:Warning({type = "count", spellId = 1254081, color = 2, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "crowdcontrol", legacyOption = "SpecWarn1254081count"})
local specWarnShatteringTwilight			= mod:Warning({type = "count", spellId = 1253024, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1253024count"})
local specWarnTwilightObscurity				= mod:Warning({type = "count", spellId = 1250686, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1250686count"})
local specWarnEntropicUnraveling			= mod:Warning({type = "count", spellId = 1246175, color = 2, special = true, voiceVersion = 2, voice = "dpshard", legacyOption = "SpecWarn1246175count"})

local timerVoidConvergenceCD				= mod:NewCDCountTimer(20.5, 1243453, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerDespoticCommandCD				= mod:NewCDCountTimer(20.5, 1248697, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
local timerFracturedProjectionCD			= mod:NewCDCountTimer(20.5, 1254081, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerShatteringTwilightCD				= mod:NewCDCountTimer(20.5, 1253024, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--shortname "Dark Star"
local timerTwilightObscurityCD				= mod:NewCDCountTimer(20.5, 1250686, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerEntropicUnravelingCD				= mod:NewCDCountTimer(20.5, 1246175, nil, nil, nil, 6, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerBerserkCD						= mod:NewBerserkTimer(600)

mod:AddAuraSoundOption(1250828, true, 1243453, 1, 3, "watchfeet", 8)--Void Exposure (People who soak void convergence)
mod:AddAuraSoundOption(1248697, true, 1248697, 1, 1, "poolyou", 18)--Despotic Command
mod:AddAuraSoundOption(1245592, true, 1245592, 1, 2, "watchfeet", 8)--Torturous Extract (dropped by 3 diff mechanics so not bundled)
mod:AddAuraSoundOption({1253024, 1268992}, true, 1253024, 1, 1, "runout", 2)--Shattering Twilight
mod:AddAuraSoundOption(1251213, true, 1253024, 1, 2, "watchfeet", 8)--Twilight Spikes (pool from Shattering Twilight)
mod:AddAuraSoundOption(1250991, false, 1243453, 1, 3, "debuffyou", 17)--Dark Radiation (dot from void convergence)

mod.vb.convergenceCount = 0
mod.vb.despoticCommandCount = 0
mod.vb.fracturedProjectionCount = 0
mod.vb.shatteringTwilightCount = 0
mod.vb.twilightObscurityCount = 0
mod.vb.entropicUnravelingCount = 0
local badStateDetected = false
local next45Type = nil
local firstBeam = false

---@param self DBMMod
local function resetCounts(self)
	self.vb.convergenceCount = 1
	self.vb.despoticCommandCount = 1
	self.vb.fracturedProjectionCount = 1
	self.vb.shatteringTwilightCount = 1
	self.vb.twilightObscurityCount = 1
end

---@param self DBMMod
	---@param dontSetAlerts boolean? Called when user has disabled DBM bars and is only using timeline, therefore we must still enable SetTimeline calls even in hardcodes
local function setFallback(self, dontSetAlerts)
	--Blizz API fallbacks
	if not dontSetAlerts then
		specWarnVoidConvergence:SetAlert(139, "targetchange", 2, 3)
		specWarnFracturedProjection:SetAlert(141, "crowdcontrol", 2, 3)
		specWarnShatteringTwilight:SetAlert(142, "watchstep", 2, 3)--Alert for rest of raid
		specWarnTwilightObscurity:SetAlert(143, "aesoon", 2, 2)
		specWarnEntropicUnraveling:SetAlert(148, "dpshard", 2, 2, 0)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerVoidConvergenceCD:SetTimeline(139, onlyColor)
	timerDespoticCommandCD:SetTimeline(140, onlyColor)
	timerFracturedProjectionCD:SetTimeline(141, onlyColor)
	timerShatteringTwilightCD:SetTimeline(142, onlyColor)
	timerTwilightObscurityCD:SetTimeline(143, onlyColor)
	timerEntropicUnravelingCD:SetTimeline(148, onlyColor)
	timerBerserkCD:SetTimeline(633, onlyColor)
end

function mod:OnLimitedCombatStart()
	firstBeam = false
	self:TLCountReset()
	resetCounts(self)
	self.vb.entropicUnravelingCount = 1
	next45Type = nil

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

--Note, bar state changing and canceling is handled by core
function mod:OnCombatEnd()
	self:TLCountReset()
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersNonMythic(self, timer, timerExact, eventID)
		if timer > 101 and timer ~= 490 then return end--Ignore blizzard resending berserk timer for no reason
		--Logic confirmed against normal and LFR and heroic
		if timer == 490 then--Berserk
			timerBerserkCD:Start(490)
		elseif timer == 100 then--Entropic Unraveling, phase change marker
			if not self:AntiSpam(2, 1) then
				DBM:Debug("Skipping second bugged Entropic Unraveling bar", nil, nil, nil, true)
				return--Bugged duplicate add at the same moment, ignore second event
			end
	--		resetCounts(self)--Phase reset point
			next45Type = "twisted"--Shared 45s open as Twisted/Fractured after phase transition
			timerEntropicUnravelingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "entropic", "entropicUnravelingCount"))
			if not timerEntropicUnravelingCD:IsBuggedEventID(eventID) then--We haven't seen the bugged 80 yet
				--Currently, blizzard has a bug where they always cancel both Entropic Unraveling bars after they start 2 of them on 2nd and later cast.
				--We ignore the first bugged 100 sec one at line 175-177. then we allow 2nd one to start and prevent it from being canceled by blizzard.
				--We also hardcode the alert to show since there won't be a valid state changed event later to trigger off of
				if not firstBeam then
					firstBeam = true
					DBM:Debug("First beam detected, not scheduling extra alert for "..eventID, nil, nil, nil, true)
				else
					timerEntropicUnravelingCD:SetBuggedEventID(eventID)
					specWarnEntropicUnraveling:Schedule(100, self.vb.entropicUnravelingCount+1)
					specWarnEntropicUnraveling:ScheduleVoice(100, "dpshard")
					DBM:Debug("Protecting first bugged Entropic Unraveling bar and scheduling alert for "..eventID, nil, nil, nil, true)
				end
			end
		elseif timer == 27 or timer == 46 then--Despotic Command
			timerDespoticCommandCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "despotic", "despoticCommandCount"))
			if timer == 46 then
				next45Type = "shattering"
			end
		elseif timer == 18 then--Fractured Projection
			timerFracturedProjectionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fractured", "fracturedProjectionCount"))
		elseif timer == 42 then--Shattering Twilight
			timerShatteringTwilightCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shattering", "shatteringTwilightCount"))
		elseif timer == 11 or timer == 47 then--Void Convergence
			timerVoidConvergenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "convergence", "convergenceCount"))
			next45Type = "twisted"
		elseif timer == 15 then--Twisting Obscurity opener
			timerTwilightObscurityCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "twisted", "twilightObscurityCount"))
			--If a prior event already seeded the shared 45s chain (e.g. 11/47/100), keep that seed.
			--Only force fractured when no seed exists yet.
			if not next45Type then
				next45Type = "fractured"
			end
		elseif timer == 45 then--Shared duration among Twisted/Fractured/Shattering
			if next45Type == "twisted" then
				timerTwilightObscurityCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "twisted", "twilightObscurityCount"))
				next45Type = "fractured"
			elseif next45Type == "fractured" then
				timerFracturedProjectionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fractured", "fracturedProjectionCount"))
				next45Type = "shattering"
			elseif next45Type == "shattering" then
				timerShatteringTwilightCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shattering", "shatteringTwilightCount"))
				next45Type = nil
			else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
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
	local function timersMythic(self, timer, timerExact, eventID)
		--Logic confirmed against Mythic Week3 logs
		if timer > 101 and timer ~= 370 then return end--Ignore blizzard resending berserk timer for no reason
		if timer == 370 then--Berserk
			timerBerserkCD:Start(370)
		elseif timer == 100 then--Entropic Unraveling, phase change marker
			if not self:AntiSpam(2, 1) then
				DBM:Debug("Skipping first bugged Entropic Unraveling bar", nil, nil, nil, true)
				return--Bugged duplicate add at the same moment, ignore second event
			end
			next45Type = "twisted"--Shared 45s open as Twisted/Fractured after phase transition
			timerEntropicUnravelingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "entropic", "entropicUnravelingCount"))
			if not timerEntropicUnravelingCD:IsBuggedEventID(eventID) then--We haven't seen the bugged 80 yet
				--Currently, blizzard has a bug where they always cancel both Entropic Unraveling bars after they start 2 of them on 2nd and later cast.
				--We ignore the first bugged 100 sec one at line 175-177. then we allow 2nd one to start and prevent it from being canceled by blizzard.
				--We also hardcode the alert to show since there won't be a valid state changed event later to trigger off of
				timerEntropicUnravelingCD:SetBuggedEventID(eventID)
				specWarnEntropicUnraveling:Schedule(100, self.vb.entropicUnravelingCount+1)
				specWarnEntropicUnraveling:ScheduleVoice(100, "dpshard")
--				timerEntropicUnravelingCD:Stop()
--				timerEntropicUnravelingCD:Start(100, self.vb.entropicUnravelingCount+1)
				DBM:Debug("Protecting second bugged Entropic Unraveling bar", nil, nil, nil, true)
			end
		elseif timer == 22 or timer == 46 then--Despotic Command
			timerDespoticCommandCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "despotic", "despoticCommandCount"))
			if timer == 46 then
				next45Type = "fractured"
			end
		elseif timer == 27 then--Fractured Projection
			timerFracturedProjectionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fractured", "fracturedProjectionCount"))
		elseif timer == 44 then--Shattering Twilight
			timerShatteringTwilightCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shattering", "shatteringTwilightCount"))
		elseif timer == 11 or timer == 47 then--Void Convergence
			timerVoidConvergenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "convergence", "convergenceCount"))
			next45Type = "twisted"
		elseif timer == 15 then--Twisting Obscurity opener
			timerTwilightObscurityCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "twisted", "twilightObscurityCount"))
			--If a prior event already seeded the shared 45s chain (e.g. 11/47/100), keep that seed.
			--Only force fractured when no seed exists yet.
			if not next45Type then
				next45Type = "fractured"
			end
		elseif timer == 45 then--Shared duration among Twisted/Fractured/Shattering
			if next45Type == "twisted" then
				timerTwilightObscurityCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "twisted", "twilightObscurityCount"))
				next45Type = "fractured"
			elseif next45Type == "fractured" then
				timerFracturedProjectionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fractured", "fracturedProjectionCount"))
				next45Type = "shattering"
			elseif next45Type == "shattering" then
				timerShatteringTwilightCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shattering", "shatteringTwilightCount"))
				next45Type = nil
			else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if eventState ~= 0 then return end--Ignore bugged timer that start paused or canceled (yes blizzards code is that bad)
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if not badStateDetected then
			if self:IsMythic() then
				timersMythic(self, timer, timerExact, eventID)
			else
				timersNonMythic(self, timer, timerExact, eventID)
			end
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then--Finished (A bar that's ending, meaning now the cast should be happening soon)
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "convergence" then
					specWarnVoidConvergence:Show(eventCount)
					specWarnVoidConvergence:Play("targetchange")
				elseif eventType == "fractured" then
					specWarnFracturedProjection:Show(eventCount)
					specWarnFracturedProjection:Play("crowdcontrol")
				elseif eventType == "twisted" then
					specWarnTwilightObscurity:Show(eventCount)
					specWarnTwilightObscurity:Play("aesoon")
				elseif eventType == "entropic" then
					--NOTE: This phase change actually overwrites all existing bars with new ones
					--As a result, it'll trigger some false "refreshed before expired" debug because
					--ADDED events fire before the CHANGED events cancel previous bars
					specWarnEntropicUnraveling:Show(eventCount)
					specWarnEntropicUnraveling:Play("dpshard")
--				elseif eventType == "despotic" then
				elseif eventType == "shattering" then
					--Schedule 5 seconds after event, which is when spikes should come out
					specWarnShatteringTwilight:Schedule(3.5, eventCount)
					specWarnShatteringTwilight:ScheduleVoice(3.5, "watchstep")
				end
			end
		elseif eventState == 3 then--Canceled/removed
			if timerEntropicUnravelingCD:IsBuggedEventID(eventID) then
				--Prevent mod from subtracking count because it thinks it was canceled
				timerEntropicUnravelingCD:UnsetBuggedEventID(eventID)
			else
				self:TLCountCancel(eventID)
			end
		end
	end
end
