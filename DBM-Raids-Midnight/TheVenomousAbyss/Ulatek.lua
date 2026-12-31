local mod	= DBM:NewMod(2895, "DBM-Raids-Midnight", 1, 1320)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(257758)
mod:SetEncounterID(3492)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(3004)
mod:SetAutoReleaseDefault()

mod:RegisterCombat("combat")

--TODO, threat based moher's wrath in hardcode, maybe disable hobbled sound if redundant/similtanious
--TODO, cull unused timers and warnings, like Fury Unleashed?
--TODO, which Gore Rattle id does TL use, does it use both? https://www.wowhead.com/spell=1304527/gore-rattle
--TODO, same with https://www.wowhead.com/spell=1311037/mothers-wrath and https://www.wowhead.com/spell=1287265/spectral-coils as gore rattle
DBM:RegisterAltSpellName(1298367, DBM_COMMON_L.TANKBUSTER)--Mother's Wrath --> Tank Buster
DBM:RegisterAltSpellName(1300530, DBM_COMMON_L.GROUPSOAKS)--Spectral Coils --> Group Soaks
DBM:RegisterAltSpellName(1298559, 106239)--Gore Rattle --> Summon Tail
DBM:RegisterAltSpellName(1300751, 179450)--Call of the Serpent --> Hatch Eggs
DBM:RegisterAltSpellName(1301510, DBM_COMMON_L.PLATFORM_BREAK)--Circling Prey --> Platform Break
DBM:RegisterAltSpellName(1296301, DBM_COMMON_L.BIG_CIRCLE)--Mephitic Thrash --> Big Circle
DBM:RegisterAltSpellName(1295905, DBM_COMMON_L.GROUPSOAKS)--Serpent's Bite --> Group Soaks
local warnSerpentsBite					= mod:Warning({type = "count", spellId = 1295905, color = 1, legacyOption = "announce1295905count"})--Hardcode only
local warnSubmerge						= mod:Warning({type = "count", spellId = 1292999, color = 1, legacyOption = "announce1292999count"})

local specWarnMothersWrath				= mod:Warning({type = "defensive", spellId = 1298367, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1298367defensive"})
local specWarnRageoftheShackled			= mod:Warning({type = "count", spellId = 1286860, color = 2, special = true, voiceVersion = 16, voice = "dpshard", legacyOption = "SpecWarn1286860count"})
local specWarnCausticWaves				= mod:Warning({type = "count", spellId = 1292188, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn1292188count"})
local specWarnFuryUnleashed				= mod:Warning({type = "count", spellId = 1286905, color = 3, special = true, voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn1286905count"})--Stage 3 berserk?
local specWarnGoreRattle				= mod:Warning({type = "switchcount", spellId = 1298559, color = 1, special = true, voiceVersion = 2, voice = "bigmob", legacyOption = "SpecWarn1298559switchcount"})
local specWarnToxicIncubation			= mod:Warning({type = "count", spellId = 1299757, color = 2, special = true, voiceVersion = 2, difficulty = 4, voice = "helpsoak", legacyOption = "SpecWarn1299757count"})--Is it a soak though?
local specWarnSpectralCoils				= mod:Warning({type = "count", spellId = 1300530, color = 2, special = true, voiceVersion = 2, voice = "helpsoak", legacyOption = "SpecWarn1300530count"})--Used by Gore Rattle
local specWarnCalloftheSerpent			= mod:Warning({type = "count", spellId = 1300751, color = 1, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn1300751count"})
local specWarnCirclingPrey				= mod:Warning({type = "runcount", spellId = 1301510, color = 2, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn1301510runcount"})
local specWarnVirulentSpit				= mod:Warning({type = "dodgecount", spellId = 1302982, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1302982dodgecount"})
local specWarnMephiticThrash			= mod:Warning({type = "dodgecount", spellId = 1296301, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1296301dodgecount"})--Used by Gore Rattle

local timerMothersWrathCD				= mod:NewCDCountTimer(20.5, 1298367, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRageoftheShackledCD			= mod:NewCDCountTimer(20.5, 1286860, nil, nil, nil, 2)
local timerCausticWavesCD				= mod:NewCDCountTimer(20.5, 1292188, nil, nil, nil, 3)
local timerFuryUnleashedCD				= mod:NewCDCountTimer(20.5, 1286905, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerGoreRattleCD					= mod:NewCDCountTimer("d20.5", 1298559, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--1298559 is used for recast, 1304527 for initial
local timerSerpentsBiteCD				= mod:NewCDCountTimer(20.5, 1295905, nil, nil, nil, 3)
local timerToxicIncubationCD			= mod:NewCDCountTimer(20.5, 1299757, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerSpectralCoilsCD				= mod:NewCDCountTimer(20.5, 1300530, nil, nil, nil, 5)
local timerCalloftheSerpentCD			= mod:NewCDCountTimer(20.5, 1300751, nil, nil, nil, 1)
local timerCirclingPreyCD				= mod:NewCDCountTimer(20.5, 1301510, nil, nil, nil, 2)
local timerVirulentSpitCD				= mod:NewCDCountTimer(20.5, 1302982, nil, nil, nil, 3)
local timerMephiticThrashCD				= mod:NewCDCountTimer(20.5, 1296301, nil, nil, nil, 2)
local timerSubmergeCD					= mod:NewCDCountTimer(20.5, 1292999, nil, nil, nil, 6)
local timerMaliceCD						= mod:NewCDTimer(14.5, 1290779, nil, nil, nil, 4)
local timerGraspingFangsCD				= mod:NewCDTimer(26.5, 1301117, nil, nil, nil, 3)
local shadowMoltDelay = 51.5
local timerShadowMoltCD					= mod:NewCDTimer(shadowMoltDelay, 1301213, nil, nil, nil, 3)

--local timerBerserkCD					= mod:NewBerserkTimer(600)

mod:AddAuraSoundOption(1300938, true, 1298367, 1, 3, "slowyou", 20, 0)--Hobbled
mod:AddAuraSoundOption(1292403, true, 1292188, 1, 3, "dotyou", 19, 0)--Caustic Wave Dot
mod:AddAuraSoundOption(1300685, true, 1300530, 1, 3, "debuffyou", 17, 0)--Soul Constrictor (can't soak Spectral Coils)
mod:AddAuraSoundOption(1293046, true, 1295905, 1, 1, "gathershare", 2, 0)--Serpent's Bite (targeted)
--mod:AddAuraSoundOption(1288879, true, 1295905, 1, 1, "gathershare", 2, 0)--Serpent's Bite (dot) (use if pre target spell aura doesn't work)
mod:AddAuraSoundOption(1306119, true, 1295905, 1, 3, "stunyou", 19, 0)--Calcified Corpse. Failed to clear Serpent's Bite
mod:AddAuraSoundOption(1312967, true, 1295905, 1, 1, "scatter", 2, 0)--Volatile Purge (serpent's bite share debuff)
mod:AddAuraSoundOption(1302842, false, 1299757, 1, 3, "stackhigh", 6, 1)--Toxic Burn (may be spammy if rapid soaked, warns at 2+ stacks)
mod:AddAuraSoundOption(1301800, "RemovePoison", 1300751, 1, 3, "poisonyou", 20, 0)--Acidic Burst (Blightscale Viper adds debuffs)
mod:AddAuraSoundOption(1305163, true, 1300751, 1, 1, "runout", 2, 0)--Petrifying Sting (Target). Used by Blightscale Viper
mod:AddAuraSoundOption(1303414, true, 1300751, 1, 3, "stunyou", 2, 0)--Petrifying Sting (Got hit by it)
mod:AddAuraSoundOption(1295360, true, -35864, 1, 3, "eggyou", 20, 0)--Malignant Shell (non mythic)
mod:AddAuraSoundOption(1307612, true, -35864, 1, 3, "eggyou", 20, 0)--Noxious Shell (mythic)
mod:AddAuraSoundOption(1312150, true, -35864, 1, 3, "debuffyou", 17, 0)--Rancid Yolk
mod:AddAuraSoundOption(1301268, "Dps", -35864, 1, 3, "targetchange", 2, 0)--Putrid Membrane means a Blightscale Viper has spawned
mod:AddAuraSoundOption(1300312, true, -37007, 1, 3, "eggyou", 20, 0)--Doomscale Shell
mod:AddAuraSoundOption(1305775, true, -37007, 1, 3, "stunyou", 19, 0)--Dread Roar
mod:AddAuraSoundOption(1305650, true, -37007, 1, 3, "stunyou", 19, 0)--Agnuished Cry
mod:AddAuraSoundOption(1301118, true, -36292, 1, 1, "targetyou", 2, 0)--Grasping Fangs (targeted)
mod:AddAuraSoundOption(1311611, true, -36292, 1, 3, "slowyou", 20, 0)--Grasping Fangs (got hit by it) (maybe change to "break chain" or something?
mod:AddAuraSoundOption(1311602, true, -36292, 1, 3, "dotyou", 19, 0)--Blight Vein (broke Grasping Fangs)

local badStateDetected = false--Used to track if hardcode features have failed and we need to fall back to blizz API
local stage1SixtyTwoCount = 0--Normal: Call of the Serpent then Mother's Wrath share the exact 62s opening slot
local storyStage1SeventyCount = 0--Story: Call of the Serpent, Spectral Coils, then Caustic Waves share the exact 70s slot
local storyStage3FortyCount = 0--Story stage 3: Circling Prey, Submerge, then Circling Prey share the exact 40s slot
local storyStage3FortySixCount = 0--Story stage 3: Call of the Serpent then Caustic Waves share the exact 46s slot
local storyStage3FiftyCount = 0--Story stage 3: Circling Prey then Submerge share the exact 50s slot
local lfrStage1SixtyCount = 0--LFR: Call of the Serpent then Mother's Wrath share the exact 60s slot
local lfrStage3SixtyFiveCount = 0--LFR stage 3: Call of the Serpent then Mother's Wrath share the exact 65s slot
local lfrStage3FiftySixCount = 0--LFR stage 3: Circling Prey then Submerge share the exact 56s slot
local heroicStage1FiftyTwoCount = 0--Heroic: Mephitic Thrash then Caustic Waves share the exact 52s opening slot
local heroicStage3SixtyCount = 0--Heroic stage 3: Call of the Serpent then Submerge share the exact 60s slot
local mythicStage1OneCount = 0
local mythicStage1FiftySevenCount = 0
local mythicStage1SeventyCount = 0
local mythicWardenTimersStarted = false
local wardenFrame, wardenNameplate
local stage2Pending = false--Opening Rage completion arms the boss1 targetability-loss transition into stage 2
local mephiticThrashScheduledEvents = {}
local spectralCoilsScheduledEvents = {}
local stage3ScheduledEvents = {}
local storyStage3Batch = {}
local storyStage3BatchScheduled = false
local lfrStage3Batch = {}
local lfrStage3BatchScheduled = false
local heroicStage3Batch = {}
local heroicStage3BatchScheduled = false
local resetStoryStage3Batch
local resetLFRStage3Batch
local resetHeroicStage3Batch
local resetStage3ScheduledEvents
local resetMephiticThrashScheduledEvents
local resetSpectralCoilsScheduledEvents
local resetMythicScheduledEvents

local function stopWardenTracking()
	if wardenFrame then
		wardenFrame:UnregisterAllEvents()
		mod:Unschedule(stopWardenTracking)
	end
	wardenNameplate = nil
end

local function startWardenTracking()
	if not wardenFrame then
		wardenFrame = CreateFrame("Frame")
		wardenFrame:SetScript("OnEvent", function(frame, event, unit)
			if event == "NAME_PLATE_UNIT_ADDED" then
				-- The first hostile level-92 nameplate after Spit was the local Warden in the recorded pulls.
				if UnitLevel(unit) == 92 and UnitCanAttack("player", unit) then
					wardenNameplate = unit
					frame:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
					frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
				end
			elseif unit == wardenNameplate then
				timerShadowMoltCD:Stop()
				stopWardenTracking()
			end
		end)
	end
	wardenFrame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
	mod:Schedule(shadowMoltDelay, stopWardenTracking)
end

local storyStage3BatchTimers = {
	[5] = true,
	[20] = true,
	[30] = true,
	[38] = true,
	[40] = true,
	[46] = true,
	[50] = true,
	[141] = true,
	[180] = true,
}
local lfrStage3BatchTimers = {
	[5] = true,
	[10] = true,
	[25] = true,
	[40] = true,
	[50] = true,
	[56] = true,
	[57] = true,
	[60] = true,
	[61] = true,
	[63] = true,
	[65] = true,
	[200] = true,
	[230] = true,
}
local heroicStage3BatchTimers = {
	[5] = true,
	[10] = true,
	[25] = true,
	[30] = true,
	[37] = true,
	[44] = true,
	[45] = true,
	[50] = true,
	[51] = true,
	[52] = true,
	[53] = true,
	[55] = true,
	[60] = true,
	[61] = true,
	[67] = true,
	[71] = true,
	[75] = true,
	[76] = true,
	[205] = true,
	[235] = true,
}

mod.vb.mothersWrathCount = 1
mod.vb.rageCount = 1
mod.vb.causticWavesCount = 1
mod.vb.goreRattleCount = 1
mod.vb.spectralCoilsCount = 1
mod.vb.callCount = 1
mod.vb.toxicIncubationCount = 1
mod.vb.mephiticThrashCount = 1
mod.vb.virulentSpitCount = 1
mod.vb.serpentsBiteCount = 1
mod.vb.furyUnleashedCount = 1
mod.vb.circlingPreyCount = 1
mod.vb.submergeCount = 1

---@param self DBMMod
---@param dontSetAlerts boolean? Called when user has disabled DBM bars and is only using timeline, therefore we must still enable SetTimeline calls even in hardcodes
---@param forceTimers boolean?
local function setFallback(self, dontSetAlerts, forceTimers)
	--Blizz API fallbacks
	if not dontSetAlerts then
		if self:IsTank() then
			specWarnMothersWrath:SetAlert({699,952}, "defensive", 2, 2)
		end
		specWarnRageoftheShackled:SetAlert(700, "dpshard", 16, 2)
		specWarnCausticWaves:SetAlert(719, "watchwave", 2, 2)
		specWarnFuryUnleashed:SetAlert({746,810}, "stilldanger", 3, 2, 0)
		specWarnGoreRattle:SetAlert({799,847}, "bigmob", 2, 2)
		specWarnToxicIncubation:SetAlert({806,950}, "helpsoak", 2, 2)
		specWarnSpectralCoils:SetAlert({807,975}, "helpsoak", 2, 2)
		specWarnCalloftheSerpent:SetAlert(825, "mobsoon", 2, 2)
		specWarnCirclingPrey:SetAlert(826, "justrun", 2, 2)
		specWarnVirulentSpit:SetAlert(830, "watchstep", 2, 2)
		specWarnMephiticThrash:SetAlert(912, "aesoon", 2, 2)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected and not forceTimers
	timerMothersWrathCD:SetTimeline({699,952}, onlyColor)
	timerRageoftheShackledCD:SetTimeline(700, onlyColor)
	timerCausticWavesCD:SetTimeline(719, onlyColor)
	timerFuryUnleashedCD:SetTimeline({746,810}, onlyColor)
	timerGoreRattleCD:SetTimeline({799,847}, onlyColor)
	timerSerpentsBiteCD:SetTimeline(800, onlyColor)
	timerToxicIncubationCD:SetTimeline({806,950}, onlyColor)
	timerSpectralCoilsCD:SetTimeline({807,975}, onlyColor)
	timerCalloftheSerpentCD:SetTimeline(825, onlyColor)
	timerCirclingPreyCD:SetTimeline(826, onlyColor)
	timerVirulentSpitCD:SetTimeline(830, onlyColor)
	timerMephiticThrashCD:SetTimeline(912, onlyColor)
	timerSubmergeCD:SetTimeline(949, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self:TLBatchReset()
	self:TLActiveEventReset()
	self:SetStage(1)
	stage1SixtyTwoCount = 0
	storyStage1SeventyCount = 0
	storyStage3FortyCount = 0
	storyStage3FortySixCount = 0
	storyStage3FiftyCount = 0
	lfrStage1SixtyCount = 0
	lfrStage3SixtyFiveCount = 0
	lfrStage3FiftySixCount = 0
	heroicStage1FiftyTwoCount = 0
	heroicStage3SixtyCount = 0
	mythicStage1OneCount = 0
	mythicStage1FiftySevenCount = 0
	mythicStage1SeventyCount = 0
	mythicWardenTimersStarted = false
	stopWardenTracking()
	stage2Pending = false
	resetMythicScheduledEvents(self)
	resetMephiticThrashScheduledEvents(self)
	resetSpectralCoilsScheduledEvents(self)
	resetStage3ScheduledEvents(self)
	resetStoryStage3Batch(self)
	resetLFRStage3Batch(self)
	resetHeroicStage3Batch(self)
	self.vb.mothersWrathCount = 1
	self.vb.rageCount = 1
	self.vb.causticWavesCount = 1
	--Heroic and Mythic register the recast before the initial event.
	self.vb.goreRattleCount = (self:IsHeroic() or self:IsMythic()) and 2 or 1
	self.vb.spectralCoilsCount = 1
	self.vb.callCount = 1
	self.vb.toxicIncubationCount = 1
	self.vb.mephiticThrashCount = 1
	self.vb.virulentSpitCount = 1
	self.vb.serpentsBiteCount = 1
	self.vb.furyUnleashedCount = 1
	self.vb.circlingPreyCount = 1
	self.vb.submergeCount = 1
	--Hardcode features first
	if DBM.Options.HardcodedTimer and (self:IsStory() or self:IsLFR() or self:IsNormal() or self:IsHeroic() or self:IsMythic()) and not badStateDetected then
		self:IgnoreBlizzardAPI()
		self:RegisterShortTermEvents(
			"ENCOUNTER_TIMELINE_EVENT_ADDED",
			"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED",
			"UNIT_TARGETABLE_CHANGED"
		)
		if self:IsMythic() then
			self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START boss1")
		end
		setFallback(self, true)
	else
		setFallback(self)
	end
end


function mod:OnCombatEnd()
	self:TLCountReset()
	self:TLBatchReset()
	self:TLActiveEventReset()
	stage1SixtyTwoCount = 0
	storyStage1SeventyCount = 0
	storyStage3FortyCount = 0
	storyStage3FortySixCount = 0
	storyStage3FiftyCount = 0
	lfrStage1SixtyCount = 0
	lfrStage3SixtyFiveCount = 0
	lfrStage3FiftySixCount = 0
	heroicStage1FiftyTwoCount = 0
	heroicStage3SixtyCount = 0
	mythicStage1OneCount = 0
	mythicStage1FiftySevenCount = 0
	mythicStage1SeventyCount = 0
	stopWardenTracking()
	stage2Pending = false
	resetMythicScheduledEvents(self)
	resetMephiticThrashScheduledEvents(self)
	resetSpectralCoilsScheduledEvents(self)
	resetStage3ScheduledEvents(self)
	resetStoryStage3Batch(self)
	resetLFRStage3Batch(self)
	resetHeroicStage3Batch(self)
	self:UnregisterShortTermEvents()
end

do
	---@type table<number, {timerObj: Timer, count: number?}>
	local mythicScheduledEvents = {}

	---comment
	---@param self DBMMod
	local function finishTimelineEvent(self, eventID)
		local eventType, eventCount = self:TLCountFinish(eventID)
		if not eventType then return end
		if eventType == "goreRattleInitial" then
			specWarnGoreRattle:Show(1)
			specWarnGoreRattle:Play("bigmob")
			return
		end
		if not eventCount then return end
		if eventType == "mothersWrath" then
			if self:IsTanking("player", "boss1", nil, true) then
				specWarnMothersWrath:Show()
				specWarnMothersWrath:Play("defensive")
			end
		elseif eventType == "rage" then
			if self:GetStage() == 1 then
				stage2Pending = true
			end
			specWarnRageoftheShackled:Show(eventCount)
			specWarnRageoftheShackled:Play("dpshard")
		elseif eventType == "causticWaves" then
			specWarnCausticWaves:Show(eventCount)
			specWarnCausticWaves:Play("watchwave")
		elseif eventType == "goreRattle" then
			specWarnGoreRattle:Show(eventCount)
			specWarnGoreRattle:Play("bigmob")
		elseif eventType == "spectralCoils" then
			specWarnSpectralCoils:Show(eventCount)
			specWarnSpectralCoils:Play("helpsoak")
		elseif eventType == "call" then
			specWarnCalloftheSerpent:Show(eventCount)
			specWarnCalloftheSerpent:Play("mobsoon")
		elseif eventType == "toxicIncubation" then
			specWarnToxicIncubation:Show(eventCount)
			specWarnToxicIncubation:Play("helpsoak")
		elseif eventType == "mephiticThrash" then
			specWarnMephiticThrash:Show(eventCount)
			specWarnMephiticThrash:Play("aesoon")
		elseif eventType == "virulentSpit" then
			specWarnVirulentSpit:Show(eventCount)
			specWarnVirulentSpit:Play("watchstep")
		elseif eventType == "furyUnleashed" then
			specWarnFuryUnleashed:Show(eventCount)
			specWarnFuryUnleashed:Play("stilldanger")
		elseif eventType == "circlingPrey" then
			specWarnCirclingPrey:Show(eventCount)
			specWarnCirclingPrey:Play("justrun")
		elseif eventType == "submerge" then
			warnSubmerge:Show(eventCount)
		elseif eventType == "serpentsBite" then
			warnSerpentsBite:Show(eventCount)
		end
	end

	local function finishScheduledStage3Event(self, eventID)
		stage3ScheduledEvents[eventID] = nil
		finishTimelineEvent(self, eventID)
	end

	local function finishScheduledMephiticThrash(self, eventID)
		mephiticThrashScheduledEvents[eventID] = nil
		finishTimelineEvent(self, eventID)
	end

	local function finishScheduledSpectralCoils(self, eventID)
		spectralCoilsScheduledEvents[eventID] = nil
		finishTimelineEvent(self, eventID)
	end

	local function finishMythicScheduledEvent(self, eventID)
		local entry = mythicScheduledEvents[eventID]
		if not entry then return end
		if entry.timerObj == timerVirulentSpitCD and entry.count == 1 and not wardenNameplate then
			stopWardenTracking()
		end
		mythicScheduledEvents[eventID] = nil
		entry.timerObj:Stop(entry.count)
		entry.timerObj:UnsetBuggedEventID(eventID)
		if C_EncounterTimeline.GetEventState(eventID) == 2 or C_EncounterTimeline.GetEventState(eventID) == 3 then
			DBM:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		end
		finishTimelineEvent(self, eventID)
	end

	resetMythicScheduledEvents = function(self)
		for eventID, entry in pairs(mythicScheduledEvents) do
			self:Unschedule(finishMythicScheduledEvent, self, eventID)
			entry.timerObj:Stop(entry.count)
			entry.timerObj:UnsetBuggedEventID(eventID)
			if C_EncounterTimeline.GetEventState(eventID) == 2 or C_EncounterTimeline.GetEventState(eventID) == 3 then
				DBM:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
			end
			mythicScheduledEvents[eventID] = nil
		end
		timerToxicIncubationCD.allowdouble = nil
		timerCalloftheSerpentCD.allowdouble = nil
		timerVirulentSpitCD.allowdouble = nil
	end

	---@param timerObj Timer
	local function startMythicScheduledEvent(self, timerObj, duration, eventID, eventType, countKey)
		local count = self:TLCountStart(eventID, eventType, countKey)
		timerObj:SetBuggedEventID(eventID)
		timerObj.allowdouble = true--The next Mythic event arrives before its opener expires.
		timerObj:TLStart(duration, eventID, count)
		mythicScheduledEvents[eventID] = {timerObj = timerObj, count = count}
		self:Schedule(duration, finishMythicScheduledEvent, self, eventID)
	end

	resetStage3ScheduledEvents = function(self)
		self:Unschedule(finishScheduledStage3Event)
		stage3ScheduledEvents = {}
	end

	resetMephiticThrashScheduledEvents = function(self)
		self:Unschedule(finishScheduledMephiticThrash)
		mephiticThrashScheduledEvents = {}
	end

	resetSpectralCoilsScheduledEvents = function(self)
		self:Unschedule(finishScheduledSpectralCoils)
		spectralCoilsScheduledEvents = {}
	end

	local function startMephiticThrashTimer(self, timerExact, eventID)
		-- Mephitic Thrash completes with state 3, so schedule its warning at the raw timeline finish.
		timerMephiticThrashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mephiticThrash", "mephiticThrashCount"))
		mephiticThrashScheduledEvents[eventID] = true
		self:Schedule(timerExact, finishScheduledMephiticThrash, self, eventID)
	end

	local function startSpectralCoilsTimer(self, timerExact, eventID)
		-- Spectral Coils completes with state 3, so schedule its warning at the raw timeline finish.
		timerSpectralCoilsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "spectralCoils", "spectralCoilsCount"))
		spectralCoilsScheduledEvents[eventID] = true
		self:Schedule(timerExact, finishScheduledSpectralCoils, self, eventID)
	end

	local function hardcodeFailed(self)
		badStateDetected = true
		stopWardenTracking()
		resetMythicScheduledEvents(self)
		self:Stop()
		self:TLCountReset()
		self:TLBatchReset()
		self:TLActiveEventReset()
		resetMephiticThrashScheduledEvents(self)
		resetSpectralCoilsScheduledEvents(self)
		resetStage3ScheduledEvents(self)
		resetStoryStage3Batch(self)
		resetLFRStage3Batch(self)
		resetHeroicStage3Batch(self)
		self:ResumeBlizzardAPI()
		self:UnregisterShortTermEvents()
		setFallback(self)
		DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
	end

	local function startMythicStage2(self)
		stage2Pending = false
		resetMythicScheduledEvents(self)
		self:Stop()
		self:TLCountReset()
		self:TLBatchReset()
		self:TLActiveEventReset()
		resetMephiticThrashScheduledEvents(self)
		resetSpectralCoilsScheduledEvents(self)
		self:SetStage(2)
	end

	local function mythicUnsupportedFallback(self)
		stage2Pending = false
		stopWardenTracking()
		resetMythicScheduledEvents(self)
		self:Stop()
		self:TLCountReset()
		self:TLBatchReset()
		self:TLActiveEventReset()
		resetMephiticThrashScheduledEvents(self)
		resetSpectralCoilsScheduledEvents(self)
		self:UnregisterShortTermEvents()
		setFallback(self, false, true)
		self:ResumeBlizzardAPI()
	end

	local function resolveStoryStage3Collision(timer)
		if timer == 40 then
			storyStage3FortyCount = storyStage3FortyCount + 1
			if storyStage3FortyCount == 1 or storyStage3FortyCount == 3 then
				return timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif storyStage3FortyCount == 2 then
				return timerSubmergeCD, "submerge", "submergeCount"
			end
		elseif timer == 46 then
			storyStage3FortySixCount = storyStage3FortySixCount + 1
			if storyStage3FortySixCount == 1 then
				return timerCalloftheSerpentCD, "call", "callCount"
			elseif storyStage3FortySixCount == 2 then
				return timerCausticWavesCD, "causticWaves", "causticWavesCount"
			end
		elseif timer == 50 then
			storyStage3FiftyCount = storyStage3FiftyCount + 1
			if storyStage3FiftyCount == 1 then
				return timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif storyStage3FiftyCount == 2 then
				return timerSubmergeCD, "submerge", "submergeCount"
			end
		end
	end

	local function startStoryStage3Timer(self, timer, timerExact, eventID, isOpeningBatch)
		if not isOpeningBatch and (timer == 40 or timer == 46 or timer == 50) then
			self:TLBatchStart(timer, function()
				local timerObj, eventType, countKey = resolveStoryStage3Collision(timer)
				if not timerObj then
					hardcodeFailed(self)
				end
				return timerObj, eventType, countKey
			end, timerExact, eventID, nil, nil, storyStage3BatchTimers)
			stage3ScheduledEvents[eventID] = true
			self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
			return true
		end

		local timerObj, eventType, countKey
		if isOpeningBatch then
			if timer == 5 then
				timerObj, eventType, countKey = timerCalloftheSerpentCD, "call", "callCount"
			elseif timer == 20 then
				timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
			elseif timer == 30 then
				timerObj, eventType, countKey = timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif timer == 38 then
				timerObj, eventType, countKey = timerSubmergeCD, "submerge", "submergeCount"
			elseif timer == 141 then
				timerObj, eventType, countKey = timerRageoftheShackledCD, "rage", "rageCount"
			elseif timer == 180 then
				timerObj, eventType, countKey = timerFuryUnleashedCD, "furyUnleashed", "furyUnleashedCount"
			end
		elseif timer == 5 or timer == 20 or timer == 30 then
			timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
		end
		if not timerObj then return false end
		if isOpeningBatch then
			self:TLBatchStart(timer, timerObj, timerExact, eventID, eventType, countKey, storyStage3BatchTimers)
		else
			self:TLBatchStart(timer, timerObj, timerExact, eventID, eventType, countKey, storyStage3BatchTimers)
		end
		stage3ScheduledEvents[eventID] = true
		self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
		return true
	end

	local function startStoryStage3Batch(self)
		storyStage3BatchScheduled = false
		local batch = storyStage3Batch
		storyStage3Batch = {}
		local hasFuryUnleashed = false
		for _, event in ipairs(batch) do
			if event.timer == 180 then--Story Fury Unleashed duration; event order within the batch is not stable
				hasFuryUnleashed = true
				break
			end
		end
		if not hasFuryUnleashed then
			hardcodeFailed(self)
			return
		end
		self:SetStage(3)
		for _, event in ipairs(batch) do
			if not startStoryStage3Timer(self, event.timer, event.timerExact, event.eventID, true) then
				hardcodeFailed(self)
				return
			end
		end
	end

	resetStoryStage3Batch = function(self)
		self:Unschedule(startStoryStage3Batch)
		storyStage3Batch = {}
		storyStage3BatchScheduled = false
	end

	local function resolveLFRStage3Collision(timer)
		if timer == 65 then
			lfrStage3SixtyFiveCount = lfrStage3SixtyFiveCount + 1
			if lfrStage3SixtyFiveCount == 1 then
				return timerCalloftheSerpentCD, "call", "callCount"
			elseif lfrStage3SixtyFiveCount == 2 then
				return timerMothersWrathCD, "mothersWrath", "mothersWrathCount"
			end
		elseif timer == 56 then
			lfrStage3FiftySixCount = lfrStage3FiftySixCount + 1
			if lfrStage3FiftySixCount == 1 then
				return timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif lfrStage3FiftySixCount == 2 then
				return timerSubmergeCD, "submerge", "submergeCount"
			end
		end
	end

	---@param self DBMMod
	local function startLFRStage3Timer(self, timer, timerExact, eventID, isOpeningBatch)
		if self:IsNormal() and not isOpeningBatch and timer ~= 65 and timer ~= 61 and timer ~= 60 then
			return false
		end
		if not isOpeningBatch and (timer == 65 or timer == 56) then
			self:TLBatchStart(timer, function()
				local timerObj, eventType, countKey = resolveLFRStage3Collision(timer)
				if not timerObj then
					hardcodeFailed(self)
				end
				return timerObj, eventType, countKey
			end, timerExact, eventID, nil, nil, lfrStage3BatchTimers)
			stage3ScheduledEvents[eventID] = true
			self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
			return true
		end

		local timerObj, eventType, countKey
		if isOpeningBatch then
			if timer == 5 then
				timerObj, eventType, countKey = timerCalloftheSerpentCD, "call", "callCount"
			elseif timer == 10 then
				timerObj, eventType, countKey = timerMothersWrathCD, "mothersWrath", "mothersWrathCount"
			elseif timer == 25 then
				timerObj, eventType, countKey = timerSerpentsBiteCD, "serpentsBite", "serpentsBiteCount"
			elseif timer == 40 then
				timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
			elseif timer == 50 then
				timerObj, eventType, countKey = timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif timer == 57 then
				timerObj, eventType, countKey = timerSubmergeCD, "submerge", "submergeCount"
			elseif timer == 200 then
				timerObj, eventType, countKey = timerRageoftheShackledCD, "rage", "rageCount"
			elseif timer == 230 then
				timerObj, eventType, countKey = timerFuryUnleashedCD, "furyUnleashed", "furyUnleashedCount"
			end
		elseif timer == 63 then
			timerObj, eventType, countKey = timerCalloftheSerpentCD, "call", "callCount"
		elseif timer == 61 then
			timerObj, eventType, countKey = timerSerpentsBiteCD, "serpentsBite", "serpentsBiteCount"
		elseif timer == 60 then
			timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
		end
		if not timerObj then return false end
		self:TLBatchStart(timer, timerObj, timerExact, eventID, eventType, countKey, lfrStage3BatchTimers)
		stage3ScheduledEvents[eventID] = true
		self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
		return true
	end

	---@param self DBMMod
	local function startLFRStage3Batch(self)
		lfrStage3BatchScheduled = false
		local batch = lfrStage3Batch
		lfrStage3Batch = {}
		local hasFuryUnleashed = false
		for _, event in ipairs(batch) do
			if event.timer == 230 then--Week 9 LFR Fury Unleashed; opening event order is not stable
				hasFuryUnleashed = true
				break
			end
		end
		if not hasFuryUnleashed then
			hardcodeFailed(self)
			return
		end
		self:SetStage(3)
		for _, event in ipairs(batch) do
			if not startLFRStage3Timer(self, event.timer, event.timerExact, event.eventID, true) then
				hardcodeFailed(self)
				return
			end
		end
	end

	resetLFRStage3Batch = function(self)
		self:Unschedule(startLFRStage3Batch)
		self:Unschedule(finishTimelineEvent)--LFR stage-1 Call and stage-2 Virulent Spit use raw-duration completion too
		lfrStage3Batch = {}
		lfrStage3BatchScheduled = false
	end

	local function resolveHeroicStage3Collision()
		heroicStage3SixtyCount = heroicStage3SixtyCount + 1
		if heroicStage3SixtyCount == 1 then
			return timerCalloftheSerpentCD, "call", "callCount"
		elseif heroicStage3SixtyCount == 2 then
			return timerSubmergeCD, "submerge", "submergeCount"
		elseif heroicStage3SixtyCount == 3 then
			return timerSerpentsBiteCD, "serpentsBite", "serpentsBiteCount"
		end
	end

	local function startHeroicStage3Timer(self, timer, timerExact, eventID, isOpeningBatch)
		if not isOpeningBatch and timer == 60 then
			self:TLBatchStart(timer, function()
				local timerObj, eventType, countKey = resolveHeroicStage3Collision()
				if not timerObj then
					hardcodeFailed(self)
				end
				return timerObj, eventType, countKey
			end, timerExact, eventID, nil, nil, heroicStage3BatchTimers)
			stage3ScheduledEvents[eventID] = true
			self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
			return true
		end

		local timerObj, eventType, countKey
		if isOpeningBatch then
			if timer == 5 then
				timerObj, eventType, countKey = timerCalloftheSerpentCD, "call", "callCount"
			elseif timer == 10 then
				timerObj, eventType, countKey = timerMothersWrathCD, "mothersWrath", "mothersWrathCount"
			elseif timer == 25 then
				timerObj, eventType, countKey = timerSerpentsBiteCD, "serpentsBite", "serpentsBiteCount"
			elseif timer == 50 then
				timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
			elseif timer == 60 then
				timerObj, eventType, countKey = timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
			elseif timer == 67 then
				timerObj, eventType, countKey = timerSubmergeCD, "submerge", "submergeCount"
			elseif timer == 205 then
				timerObj, eventType, countKey = timerRageoftheShackledCD, "rage", "rageCount"
			elseif timer == 235 then
				timerObj, eventType, countKey = timerFuryUnleashedCD, "furyUnleashed", "furyUnleashedCount"
			end
		elseif timer == 30 or timer == 45 then
			timerObj, eventType, countKey = timerCalloftheSerpentCD, "call", "callCount"
		elseif timer == 37 or timer == 71 then
			timerObj, eventType, countKey = timerSerpentsBiteCD, "serpentsBite", "serpentsBiteCount"
		elseif timer == 44 or timer == 50 or timer == 55 then
			timerObj, eventType, countKey = timerCausticWavesCD, "causticWaves", "causticWavesCount"
		elseif timer == 51 or timer == 52 or timer == 61 then
			timerObj, eventType, countKey = timerCirclingPreyCD, "circlingPrey", "circlingPreyCount"
		elseif timer == 53 then
			timerObj, eventType, countKey = timerSubmergeCD, "submerge", "submergeCount"
		elseif timer == 75 or timer == 76 then
			timerObj, eventType, countKey = timerMothersWrathCD, "mothersWrath", "mothersWrathCount"
		end
		if not timerObj then return false end
		self:TLBatchStart(timer, timerObj, timerExact, eventID, eventType, countKey, heroicStage3BatchTimers)
		stage3ScheduledEvents[eventID] = true
		self:Schedule(timerExact, finishScheduledStage3Event, self, eventID)
		return true
	end

	local function startHeroicStage3Batch(self)
		heroicStage3BatchScheduled = false
		local batch = heroicStage3Batch
		heroicStage3Batch = {}
		local hasFuryUnleashed = false
		for _, event in ipairs(batch) do
			if event.timer == 235 then--Heroic Fury Unleashed duration; event order within the batch is not stable
				hasFuryUnleashed = true
				break
			end
		end
		if not hasFuryUnleashed then
			hardcodeFailed(self)
			return
		end
		self:SetStage(3)
		for _, event in ipairs(batch) do
			if not startHeroicStage3Timer(self, event.timer, event.timerExact, event.eventID, true) then
				hardcodeFailed(self)
				return
			end
		end
	end

	resetHeroicStage3Batch = function(self)
		self:Unschedule(startHeroicStage3Batch)
		heroicStage3Batch = {}
		heroicStage3BatchScheduled = false
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	--Story uses independent timer patterns and must not be reused for LFR or higher difficulties.
	local function timersStory(self, timer, timerExact, eventID)
		local handled = false
		local stage = self:GetStage()
		if stage == 1 and stage2Pending and timer == 10 then--The intermission event can arrive just before boss1 becomes untargetable
			stage2Pending = false
			self:SetStage(2.5)
			startSpectralCoilsTimer(self, timerExact, eventID)
			handled = true
		elseif stage == 1 then
			if timer == 55 then
				timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
			elseif timer == 3 then--1304527 initial Gore Rattle
				self:TLCountStart(eventID, "goreRattleInitial")
				timerGoreRattleCD:TLStart(timerExact, eventID, 1)
			elseif timer == 40 then
				startSpectralCoilsTimer(self, timerExact, eventID)
			elseif timer == 7 or timer == 68 then
				timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
			elseif timer == 20 then
				timerCalloftheSerpentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "call", "callCount"))
			elseif timer == 145 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			elseif timer == 70 then
				storyStage1SeventyCount = storyStage1SeventyCount + 1
				if storyStage1SeventyCount == 1 then
					timerCalloftheSerpentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "call", "callCount"))
				elseif storyStage1SeventyCount == 2 then
					startSpectralCoilsTimer(self, timerExact, eventID)
				elseif storyStage1SeventyCount == 3 then
					timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
				else
					hardcodeFailed(self)
					return
				end
			else
				hardcodeFailed(self)
				return
			end
			handled = true
		elseif stage == 2 and timer == 10 then--Story intermission begins with Spectral Coils
			self:SetStage(2.5)
			startSpectralCoilsTimer(self, timerExact, eventID)
			handled = true
		elseif stage == 2.5 then
			table.insert(storyStage3Batch, {timer = timer, timerExact = timerExact, eventID = eventID})
			if not storyStage3BatchScheduled then
				storyStage3BatchScheduled = true
				self:Schedule(0, startStoryStage3Batch, self)
			end
			handled = true
		elseif stage == 3 then
			handled = startStoryStage3Timer(self, timer, timerExact, eventID, false)
		end

		if not handled then--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			hardcodeFailed(self)
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersLFR(self, timer, timerExact, eventID)
		local handled = false
		local stage = self:GetStage()
		if stage == 1 and stage2Pending and timer == 118 then--Backup if boss1 targetability did not update
			stage2Pending = false
			self:SetStage(2)
			timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			handled = true
		elseif stage == 1 then
			if timer == 40 or timer == 45 then
				timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
				handled = true
			elseif timer == 10 then
				timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
				handled = true
			elseif timer == 20 or timer == 85 then
				startSpectralCoilsTimer(self, timerExact, eventID)
				handled = true
			elseif timer == 5 then--1304527 initial Gore Rattle
				self:TLCountStart(eventID, "goreRattleInitial")
				timerGoreRattleCD:TLStart(timerExact, eventID, 1)
				handled = true
			elseif timer == 130 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
				handled = true
			elseif timer == 60 then
				lfrStage1SixtyCount = lfrStage1SixtyCount + 1
				if lfrStage1SixtyCount == 1 then
					timerCalloftheSerpentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "call", "callCount"))
					self:Schedule(timerExact, finishTimelineEvent, self, eventID)--State 3 arrives five seconds late
					handled = true
				elseif lfrStage1SixtyCount == 2 then
					timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
					handled = true
				end
			end
		elseif stage == 2 then
			if timer == 10 then
				self:SetStage(2.5)
				startSpectralCoilsTimer(self, timerExact, eventID)
				handled = true
			elseif timer == 118 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
				handled = true
			elseif timer == 30 or timer == 40 then
				timerVirulentSpitCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "virulentSpit", "virulentSpitCount"))
				self:Schedule(timerExact, finishTimelineEvent, self, eventID)--Both observed state-3 completions are five seconds late
				handled = true
			end
		elseif stage == 2.5 then
			table.insert(lfrStage3Batch, {timer = timer, timerExact = timerExact, eventID = eventID})
			if not lfrStage3BatchScheduled then
				lfrStage3BatchScheduled = true
				self:Schedule(0, startLFRStage3Batch, self)
			end
			handled = true
		elseif stage == 3 then
			handled = startLFRStage3Timer(self, timer, timerExact, eventID, false)
		end
		if not handled then
			hardcodeFailed(self)
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersHeroic(self, timer, timerExact, eventID)
		local handled = false
		local stage = self:GetStage()
		if stage == 1 and stage2Pending and timer == 118 then--Fallback if boss1 targetability did not update before the second Rage of the Shackled
			stage2Pending = false
			self:SetStage(2)
			timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			handled = true
		elseif stage == 1 then
			if timer == 5 then--1304527 initial Gore Rattle
				self:TLCountStart(eventID, "goreRattleInitial")
				timerGoreRattleCD:TLStart(timerExact, eventID, 1)
			elseif timer == 70 then
				timerGoreRattleCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "goreRattle", "goreRattleCount"))
			elseif timer == 10 or timer == 37 or timer == 67 then
				timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
			elseif timer == 20 or timer == 95 then
				startSpectralCoilsTimer(self, timerExact, eventID)
			elseif timer == 35 then
				startMephiticThrashTimer(self, timerExact, eventID)
			elseif timer == 42 then
				timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
			elseif timer == 52 then
				heroicStage1FiftyTwoCount = heroicStage1FiftyTwoCount + 1
				if heroicStage1FiftyTwoCount == 1 then
					startMephiticThrashTimer(self, timerExact, eventID)
				elseif heroicStage1FiftyTwoCount == 2 then
					timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
				else
					hardcodeFailed(self)
					return
				end
			elseif timer == 62 then
				timerSubmergeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "submerge", "submergeCount"))
			elseif timer == 72 then
				timerCalloftheSerpentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "call", "callCount"))
			elseif timer == 129 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			else
				hardcodeFailed(self)
				return
			end
			handled = true
		elseif stage == 2 then
			if timer == 10 then--Heroic intermission begins with Spectral Coils
				self:SetStage(2.5)
				startSpectralCoilsTimer(self, timerExact, eventID)
			elseif timer == 118 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			elseif timer == 30 or timer == 40 then
				timerVirulentSpitCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "virulentSpit", "virulentSpitCount"))
			else
				hardcodeFailed(self)
				return
			end
			handled = true
		elseif stage == 2.5 then
			table.insert(heroicStage3Batch, {timer = timer, timerExact = timerExact, eventID = eventID})
			if not heroicStage3BatchScheduled then
				heroicStage3BatchScheduled = true
				self:Schedule(0, startHeroicStage3Batch, self)
			end
			handled = true
		elseif stage == 3 then
			handled = startHeroicStage3Timer(self, timer, timerExact, eventID, false)
		end

		if not handled then--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			hardcodeFailed(self)
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	--Normal stage 3 shares the observed LFR opening and early recurrences; later Normal routes remain unverified.
	local function timersNormal(self, timer, timerExact, eventID)
		local handled = false
		local stage = self:GetStage()
		if stage == 1 and stage2Pending and timer == 118 then--Fallback if boss1 targetability did not update before the second Rage of the Shackled
			stage2Pending = false
			self:SetStage(2)
			timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			handled = true
		elseif stage == 1 then
			if timer == 42 then
				timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
				handled = true
			elseif timer == 10 then
				timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
				handled = true
			elseif timer == 20 or timer == 84 then
				startSpectralCoilsTimer(self, timerExact, eventID)
				handled = true
			elseif timer == 130 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
				handled = true
			elseif timer == 5 then--1304527 initial Gore Rattle
				self:TLCountStart(eventID, "goreRattleInitial")
				timerGoreRattleCD:TLStart(timerExact, eventID, 1)
				handled = true
			elseif timer == 35 or timer == 41 then
				startMephiticThrashTimer(self, timerExact, eventID)
				handled = true
			elseif timer == 62 then
				stage1SixtyTwoCount = stage1SixtyTwoCount + 1
				if stage1SixtyTwoCount == 1 then--Complete Normal corpus: opener Call, then Mother's Wrath
					timerCalloftheSerpentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "call", "callCount"))
					self:Schedule(timerExact, finishTimelineEvent, self, eventID)--State 3 arrives six seconds late
					handled = true
				elseif stage1SixtyTwoCount == 2 then
					timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
					handled = true
				end
			end
		elseif stage == 2 then
			if timer == 10 then
				self:SetStage(2.5)
				startSpectralCoilsTimer(self, timerExact, eventID)
			elseif timer == 118 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			elseif timer == 30 or timer == 40 then
				timerVirulentSpitCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "virulentSpit", "virulentSpitCount"))
				self:Schedule(timerExact, finishTimelineEvent, self, eventID)--State 3 arrives six seconds late
			end
			handled = timer == 10 or timer == 118 or timer == 30 or timer == 40
		elseif stage == 2.5 then
			table.insert(lfrStage3Batch, {timer = timer, timerExact = timerExact, eventID = eventID})
			if not lfrStage3BatchScheduled then
				lfrStage3BatchScheduled = true
				self:Schedule(0, startLFRStage3Batch, self)
			end
			handled = true
		elseif stage == 3 then
			handled = startLFRStage3Timer(self, timer, timerExact, eventID, false)
		end

		if not handled then--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
			hardcodeFailed(self)
		end
	end

	local function timersMythic(self, timer, timerExact, eventID)
		local stage = self:GetStage()
		if stage == 1 and stage2Pending then
			if timer == 118 then
				startMythicStage2(self)
				self:TLTrackActiveEvent(eventID)
				stage = 2
			else
				DBM:Debug("Ula'tek Mythic: post-Rage timeline event before stage transition, falling back to Blizzard API", nil, true, nil, true)
				mythicUnsupportedFallback(self)
				return
			end
		end
		if stage == 2 then
			if timer == 118 then
				timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
			elseif timer == 30 or timer == 40 then
				startMythicScheduledEvent(self, timerVirulentSpitCD, timerExact, eventID, "virulentSpit", "virulentSpitCount")
				if timer == 30 and not mythicWardenTimersStarted then
					mythicWardenTimersStarted = true
					timerMaliceCD:Start()
					timerGraspingFangsCD:Start()
					timerShadowMoltCD:Start()
					if (not timerShadowMoltCD.option or self.Options[timerShadowMoltCD.option]) and not DBM.Options.DontShowBossTimers and (not DBM.Options.HideDBMBars or DBM.Options.TextTimersEnabled) then
						startWardenTracking()
					end
				end
			elseif timer == 10 then
				--The intermission is not covered by the Mythic captures yet.
				DBM:Debug("Ula'tek Mythic: unsupported intermission timeline, falling back to Blizzard API", nil, true, nil, true)
				mythicUnsupportedFallback(self)
			else
				hardcodeFailed(self)
			end
			return
		end
		if timer == 20 then
			self:TLCountStart(eventID, "goreRattleInitial")
			timerGoreRattleCD:TLStart(timerExact, eventID, 1)
		elseif timer == 90 then
			timerGoreRattleCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "goreRattle", "goreRattleCount"))
		elseif timer == 22 then
			timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
		elseif timer == 33 or timer == 94 then
			startSpectralCoilsTimer(self, timerExact, eventID)
		elseif timer == 45 then
			startMephiticThrashTimer(self, timerExact, eventID)
		elseif timer == 50 then
			timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
		elseif timer == 77 then
			timerSubmergeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "submerge", "submergeCount"))
		elseif timer == 139 then
			timerRageoftheShackledCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rage", "rageCount"))
		elseif timer == 1 then
			mythicStage1OneCount = mythicStage1OneCount + 1
			--The two opening IDs are indistinguishable; reproduce the pair of provisional bars.
			if mythicStage1OneCount == 1 then
				startMythicScheduledEvent(self, timerToxicIncubationCD, timerExact + 14, eventID, "toxicIncubation", "toxicIncubationCount")
			elseif mythicStage1OneCount == 2 then
				startMythicScheduledEvent(self, timerCalloftheSerpentCD, timerExact + 3, eventID, "call", "callCount")
			else
				hardcodeFailed(self)
			end
		elseif timer == 69 then
			startMythicScheduledEvent(self, timerToxicIncubationCD, timerExact + 14, eventID, "toxicIncubation", "toxicIncubationCount")
		elseif timer == 57 then
			mythicStage1FiftySevenCount = mythicStage1FiftySevenCount + 1
			if mythicStage1FiftySevenCount == 1 then
				startMephiticThrashTimer(self, timerExact, eventID)
			elseif mythicStage1FiftySevenCount == 2 then
				timerCausticWavesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "causticWaves", "causticWavesCount"))
			else
				hardcodeFailed(self)
			end
		elseif timer == 70 then
			mythicStage1SeventyCount = mythicStage1SeventyCount + 1
			if mythicStage1SeventyCount == 1 then
				startMythicScheduledEvent(self, timerCalloftheSerpentCD, timerExact, eventID, "call", "callCount")
			elseif mythicStage1SeventyCount == 2 then
				timerMothersWrathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mothersWrath", "mothersWrathCount"))
			else
				hardcodeFailed(self)
			end
		else
			hardcodeFailed(self)
		end
	end

	--Note, bar state changing and canceling is handled by core
	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if not badStateDetected then
			if mythicScheduledEvents[eventID] or C_EncounterTimeline.GetEventState(eventID) ~= 0 or not self:TLTrackActiveEvent(eventID) then return end
			if self:IsStory() then
				timersStory(self, timer, timerExact, eventID)
			elseif self:IsLFR() then
				timersLFR(self, timer, timerExact, eventID)
			elseif self:IsHeroic() then
				timersHeroic(self, timer, timerExact, eventID)
			elseif self:IsMythic() then
				timersMythic(self, timer, timerExact, eventID)
			else
				timersNormal(self, timer, timerExact, eventID)
			end
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 or eventState == 3 then
			self:TLReleaseActiveEvent(eventID)
		end
		local batchTimer = self:TLBatchUntrack(eventID)
		if mythicScheduledEvents[eventID] then
			local entry = mythicScheduledEvents[eventID]
			if entry.timerObj == timerVirulentSpitCD and (eventState == 2 or eventState == 3) then
				if entry.count == 1 and not wardenNameplate then
					stopWardenTracking()
				end
				mythicScheduledEvents[eventID] = nil
				self:Unschedule(finishMythicScheduledEvent, self, eventID)
				entry.timerObj:Stop(entry.count)
				entry.timerObj:UnsetBuggedEventID(eventID)
				DBM:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
				if eventState == 2 then
					finishTimelineEvent(self, eventID)
				else
					self:TLCountCancel(eventID)
				end
			end
			return
		elseif stage3ScheduledEvents[eventID] then
			if eventState == 3 and batchTimer then--Superseded duplicate stage-3 event
				stage3ScheduledEvents[eventID] = nil
				self:Unschedule(finishScheduledStage3Event, self, eventID)
				self:TLCountCancel(eventID)
			end
			return--Stage 3 cancel states are delayed or inaccurate; finish from the raw timeline duration instead
		elseif mephiticThrashScheduledEvents[eventID] then
			if eventState == 2 then--Unexpected, but avoid a duplicate scheduled warning if Blizzard fixes the state.
				mephiticThrashScheduledEvents[eventID] = nil
				self:Unschedule(finishScheduledMephiticThrash, self, eventID)
				finishTimelineEvent(self, eventID)
			end
			return--Mephitic Thrash state 3 is its cast completion; its warning is scheduled above.
		elseif spectralCoilsScheduledEvents[eventID] then
			if eventState == 2 then--Unexpected, but avoid a duplicate scheduled warning if Blizzard fixes the state.
				spectralCoilsScheduledEvents[eventID] = nil
				self:Unschedule(finishScheduledSpectralCoils, self, eventID)
				finishTimelineEvent(self, eventID)
			end
			return--Spectral Coils state 3 is its cast completion; its warning is scheduled above.
		elseif eventState == 2 or (self:GetStage() == 3 and eventState == 3) then
			finishTimelineEvent(self, eventID)
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end

	function mod:UNIT_TARGETABLE_CHANGED(unit)
		if not self:IsMythic() and stage2Pending and self:GetStage() == 1 and unit == "boss1" and not UnitCanAttack("player", unit) then
			stage2Pending = false
			self:SetStage(2)
		end
	end

	function mod:UNIT_SPELLCAST_CHANNEL_START()
		if stage2Pending and self:GetStage() == 1 then
			startMythicStage2(self)
		end
	end
end
