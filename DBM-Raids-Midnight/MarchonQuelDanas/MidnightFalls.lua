local mod	= DBM:NewMod(2740, "DBM-Raids-Midnight", 2, 1308)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(214650)
mod:SetEncounterID(3183)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2913)

mod:RegisterCombat("combat")

--TODO, each rune might be a specific private aura. Although I suspect if we solve that, blizzard will disable PAs for it near immediately
--TODO, midnight has an eventID but it seems a bit more passive (https://www.wowhead.com/spell=1266622/midnight 260)
--TODO, https://www.wowhead.com/spell=1284525/galvanize has event of 632 but I'm pretty sure it's just to flag personal announce (which alreaedy has PA)
--TODO, switch to https://www.wowhead.com/spell=1249609/dark-rune event if PAs get disabled (and they probably will be once players figure out which is which) ID 650
--TODO, add PAs for https://www.wowhead.com/beta/spell=1286294/grim-symphony and https://www.wowhead.com/beta/spell=1284984/grim-symphony ? they seem to overlap with dark runes though
--TODO, figure out which torchbearer is which. One is for player holding it and one is for standing near them i'm pretty sure
DBM:RegisterAltSpellName(1253915, 289465)--Heaven's Glaives -> Glaives
DBM:RegisterAltSpellName(1249620, L.MemoryGame)--Death's Dirge -> Memory Game
DBM:RegisterAltSpellName(1251386, DBM_COMMON_L.INTERRUPTS)--Safeguarded Prism -> Interrupts
DBM:RegisterAltSpellName(1267049, 361324)--Heaven's Lance -> Lance
DBM:RegisterAltSpellName(1261871, DBM_COMMON_L.INTERMISSION)--Total Eclipse -> Intermission
DBM:RegisterAltSpellName(1273158, L.MemoryGame)--Death's Requiem -> Memory Game
DBM:RegisterAltSpellName(1279420, 207544)--Dark Quasar -> Beams
DBM:RegisterAltSpellName(1284931, DBM_COMMON_L.INTERRUPTS)--Termination Prism -> Interrupts
DBM:RegisterAltSpellName(1284980, L.MemoryGame)--Grim Symphony -> Memory Game
DBM:RegisterAltSpellName(1281194, 1273378)--Dark Meltdown -> Stage Three
DBM:RegisterAltSpellName(1266897, DBM_COMMON_L.GROUPSOAKS)--Light Siphon -> Group Soaks
local warnTotalEclipse				= mod:Warning({type = "spell", spellId = 1261871, color = 1, legacyOption = "announce1261871spell"})--Intermission 1.5 Start

local specWarnHeavensLance			= mod:Warning({type = "count", spellId = 1267049, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1267049count"})--Stage 1 tank ability
local specWarnDeathsDirge			= mod:Warning({type = "count", spellId = 1249620, color = 2, special = true, voiceVersion = 2, voice = "runesincoming", legacyOption = "SpecWarn1249620count"})
local specWarnHeavensGlaives		= mod:Warning({type = "count", spellId = 1253915, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1253915count"})
local specWarnSafeguaredPrism		= mod:Warning({type = "switchcount", spellId = 1251386, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn1251386switchcount"})
local specWarnShatteredSky			= mod:Warning({type = "count", spellId = 1249796, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1249796count"})
local specWarnLightSiphon			= mod:Warning({type = "count", spellId = 1266897, color = 2, special = true, voiceVersion = 2, voice = "lightrifts", legacyOption = "SpecWarn1266897count"})--Stage 3 ability
local specWarnDarkConstellation		= mod:Warning({type = "count", spellId = 1266388, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1266388count"})--Stage 3 ability
local specWarnDarkArchangel			= mod:Warning({type = "count", spellId = 1250898, color = 3, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn1250898count"})--Stage 3 ability
local specWarnDeathsRequiem			= mod:Warning({type = "count", spellId = 1273158, color = 2, special = true, voiceVersion = 2, voice = "runesincoming", legacyOption = "SpecWarn1273158count"})--Stage 3 ability
local specWarnSeverance				= mod:Warning({type = "spell", spellId = 1276202, color = 2, special = true, voiceVersion = 2, difficulty = 4, voice = "raidsplit", legacyOption = "SpecWarn1276202spell"})--Stage 3 mythic ability
local specWarnIntoDarkwell			= mod:Warning({type = "spell", spellId = 1282047, color = 2, special = true, voiceVersion = 2, voice = "pullin", legacyOption = "SpecWarn1282047spell"})--Stage 2 Start
local specWarnCosmicFission			= mod:Warning({type = "count", spellId = 1282249, color = 2, special = true, voiceVersion = 2, voice = "pullin", legacyOption = "SpecWarn1282249count"})--Stage 2 triggered ability (not timer one)
local specWarnCoreHarvest			= mod:Warning({type = "count", spellId = 1282412, color = 2, special = true, voiceVersion = 2, voice = "farfromline", legacyOption = "SpecWarn1282412count"})--Stage 2 ability
local specWarnDarkMeltdown			= mod:Warning({type = "spell", spellId = 1281194, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn1281194spell"})--Stage 2 End
local specWarnTerminationPrism		= mod:Warning({type = "switchcount", spellId = 1284931, color = 2, special = true, voiceVersion = 2, difficulty = 4, voice = "targetchange", legacyOption = "SpecWarn1284931switchcount"})--Stage 1 Mythic version of Safeguarded Prism
local specWarnGrimSymphony			= mod:Warning({type = "count", spellId = 1284980, color = 2, special = true, voiceVersion = 2, difficulty = 4, voice = "runesincoming", legacyOption = "SpecWarn1284980count"})--Stage 1 Mythic version of DeathsDirge
local specWarnDarkQuasar			= mod:Warning({type = "count", spellId = 1279420, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1279420count"})--Stage 1 ability

local timerDeathsDirgeCD			= mod:NewCDCountTimer(20.5, 1249620, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerHeavensGlaivesCD			= mod:NewCDCountTimer(20.5, 1253915, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)--Shortname "Glaives"
local timerSafeguaredPrismCD		= mod:NewCDCountTimer(20.5, 1251386, nil, nil, 2, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerShatteredSkyCD			= mod:NewCDCountTimer(20.5, 1249796, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerTotalEclipseCD			= mod:NewCDTimer(60, 1261871, nil, nil, nil, 6, nil, DBM_COMMON_L.IMPORTANT_ICON)--Stage 1.5 intermission start
local timerLightSiphonCD			= mod:NewCDCountTimer(20.5, 1266897, nil, nil, nil, 5)--Stage 3
local timerDarkConstellationCD		= mod:NewCDCountTimer(20.5, 1266388, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)--Stage 3
local timerDarkArchangelCD			= mod:NewCDCountTimer(20.5, 1250898, nil, nil, 2, 3, nil, DBM_COMMON_L.DEADLY_ICON)--Stage 3
local timerDeathsRequiemCD			= mod:NewCDCountTimer(20.5, 1273158, nil, nil, nil, 3)--Stage 3
local timerSeveranceCD				= mod:NewCDTimer(20.5, 1276202, nil, nil, nil, 2, nil, DBM_COMMON_L.MYTHIC_ICON)--Stage 3 mythic
local timerHeavensLanceCD			= mod:NewCDCountTimer(20.5, 1267049, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Shortname Lance
local timerIntoDarkwellCD			= mod:NewCDTimer(60, 1282047, nil, nil, nil, 6, nil, DBM_COMMON_L.IMPORTANT_ICON)--Stage 2 Start
local timerCoreHarvestCD			= mod:NewCDCountTimer(20.5, 1282412, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)--Stage 2
local timerDarkMeltdownCD			= mod:NewCDTimer(20.5, 1281194, nil, nil, nil, 2)--Stage 2 (timer for stage 3 begin). Shorttext "Stage Three"
local timerStarSplinterCD			= mod:NewCDCountTimer(20.5, 1282441, nil, nil, nil, 3)--Stage 1.5 intermission
local timerGalvanizeCD				= mod:NewCDCountTimer(20.5, 1284525, nil, nil, nil, 2)--Stage 2 Core ability (so maybe no timer?)
local timerTerminationPrismCD		= mod:NewCDCountTimer(20.5, 1284931, nil, nil, nil, 1, nil, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.INTERRUPT_ICON)--Stage 1 mythic
local timerGrimSymphonyCD			= mod:NewCDCountTimer(20.5, 1284980, nil, nil, nil, 5, nil, DBM_COMMON_L.MYTHIC_ICON)--Stage 1 mythic version of DeathsDirge
local timerDarkQuasarCD				= mod:NewCDCountTimer(20.5, 1279420, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)--Stage 1 (shortname "Beams")
local timerBerserkCD				= mod:NewBerserkTimer(600)

mod:AddAuraSoundOption({1249609,1249565,1249566,1273133,1249550,1249558,1249562}, true, 1249620, 1, 2, "runeyou", 19)--Dark Rune (sub spell of Death's Dirge & Death's Requiem)
mod:AddAuraSoundOption(1263514, false, 1253915, 1, 2, "watchfeet", 8)--Midnight (could be spammy if group is poor and not using lightbearers well)
mod:AddAuraSoundOption(1284527, true, 1284525, 1, 1, "beamyou", 19)--Galvanize
mod:AddAuraSoundOption(1281184, true, 1284525, 1, 1, "scatter", 2)--Criticality (mythic Galvonize tertiary affect)
mod:AddAuraSoundOption({1279512,1285510}, true, 1282441, 1, 1, "runout", 2)--Starsplinter
mod:AddAuraSoundOption(1282470, true, 1279420, 1, 2, "watchfeet", 8)--Dark Quasar
mod:AddAuraSoundOption(1253031, true, 1253031, 1, 1, "dawncrystal", 19)--Glimmering (Holding Dawn Crystal)
mod:AddAuraSoundOption(1253770, false, 1250898, 1, 3, "safenow", 2)--Dawnlight barrier (needed to survive Archangel))
mod:AddAuraSoundOption(1262055, false, 1261871, 1, 3, "absorbyou", 19)--Eclipsed (Total Eclipse debuff)
--mod:AddAuraSoundOption(1275429, true, 1276202, 1, 1, "moveright", 2)--Severance (right) (no longer private aura)
--mod:AddAuraSoundOption(1266946, true, 1276202, 1, 1, "moveleft", 2)--Severance (left?) (no longer private aura)
--mod:AddAuraSoundOption({1266113,1266627{, true, 1266113, 1, 1, "torchyou", 2)--Torchbearer (Reundant with glimmering? or maybe buff players who get near person holding it get?)
--mod:AddAuraSoundOption(1276527, true, 1276527, 1, 1, "debuffyou", 17)--Heaven and Hell (secret Mythic phase 4 mechanic) (no longer private aura)

mod.vb.deathCount = 0--Used for both Dirge and requiem
mod.vb.glaivesCount = 0
mod.vb.prismCount = 0
mod.vb.shatteredSkyCount = 0
mod.vb.lightSiphonCount = 0
mod.vb.darkConstellationCount = 0
mod.vb.darkArchangelCount = 0
mod.vb.severanceCount = 0
mod.vb.heavensLanceCount = 0
mod.vb.harvestCount = 0
mod.vb.starSplinterCount = 0
mod.vb.galvanizeCount = 0
mod.vb.terminationPrismCount = 0
mod.vb.grimSymphonyCount = 0--Mythic version of Deaths Dirge, combine count if this is confirmed
mod.vb.darkQuasarCount = 0
local badStateDetected = false
local stage1SeventySlot = 0
local stage1MythicSixtyTwoSlot = 0
local stage2ThirtySlot = 0
local stage3EighteenSlot = 0
local stage3TwentySlot = 0
local stage3ThirtyFiveSlot = 0
local stage4WatchArmed = false
local totalEclipseStartTimes = {}
local totalEclipseExpected = 180

---@param self DBMMod
	---@param dontSetAlerts boolean? Called when user has disabled DBM bars and is only using timeline, therefore we must still enable SetTimeline calls even in hardcodes
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnDeathsDirge:SetAlert(255, "runesincoming", 19, 4)
		specWarnHeavensGlaives:SetAlert(256, "watchstep", 2, 3)
		specWarnSafeguaredPrism:SetAlert(257, "targetchange", 2, 3)
		specWarnShatteredSky:SetAlert(258, "aesoon", 2, 2)
		warnTotalEclipse:SetAlert(259, "phasechange", 2, 1)
		specWarnLightSiphon:SetAlert(261, "lightrifts", 19, 3)
		specWarnDarkConstellation:SetAlert(262, "watchstep", 2, 3)
		specWarnDarkArchangel:SetAlert(263, "findshield", 2, 2)
		specWarnDeathsRequiem:SetAlert(362, "runesincoming", 19, 4)
		specWarnSeverance:SetAlert(363, "raidsplit", 19, 4)
		if self:IsTank() then
			specWarnHeavensLance:SetAlert(364, "defensive", 2, 2)
		end
		specWarnIntoDarkwell:SetAlert(433, "pullin", 12, 2)
		specWarnCosmicFission:SetAlert(434, "pullin", 12, 2, 0)--Guessed. it's not on a timer it's triggered by players hitting cores
		specWarnCoreHarvest:SetAlert(435, "farfromline", 2, 2)
		specWarnDarkMeltdown:SetAlert(436, "carefly", 2, 2)
		specWarnTerminationPrism:SetAlert(636, "targetchange", 2, 3)
		specWarnGrimSymphony:SetAlert(644, "runesincoming", 19, 4)
		specWarnDarkQuasar:SetAlert(649, "watchstep", 2, 3)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerDeathsDirgeCD:SetTimeline(255, onlyColor)
	timerHeavensGlaivesCD:SetTimeline(256, onlyColor)
	timerSafeguaredPrismCD:SetTimeline(257, onlyColor)
	timerShatteredSkyCD:SetTimeline(258, onlyColor)
	timerTotalEclipseCD:SetTimeline(259, onlyColor)
	timerLightSiphonCD:SetTimeline(261, onlyColor)
	timerDarkConstellationCD:SetTimeline(262, onlyColor)
	timerDarkArchangelCD:SetTimeline(263, onlyColor)
	timerDeathsRequiemCD:SetTimeline(362, onlyColor)
	timerSeveranceCD:SetTimeline(363, onlyColor)
	timerHeavensLanceCD:SetTimeline(364, onlyColor)
	timerIntoDarkwellCD:SetTimeline(433, onlyColor)
	timerCoreHarvestCD:SetTimeline(435, onlyColor)
	timerDarkMeltdownCD:SetTimeline(436, onlyColor)
	timerStarSplinterCD:SetTimeline(437, onlyColor)
	timerGalvanizeCD:SetTimeline(632, onlyColor)
	timerTerminationPrismCD:SetTimeline(636, onlyColor)
	timerGrimSymphonyCD:SetTimeline(644, onlyColor)
	timerDarkQuasarCD:SetTimeline(649, onlyColor)
end

function mod:OnLimitedCombatStart(delay)
	self:TLCountReset()
	self:TLBatchReset()
	self:SetStage(1)
	self.vb.deathCount = 1
	self.vb.glaivesCount = 1
	self.vb.prismCount = 1
	self.vb.shatteredSkyCount = 1
	self.vb.lightSiphonCount = 1
	self.vb.darkConstellationCount = 1
	self.vb.darkArchangelCount = 1
	self.vb.severanceCount = 1
	self.vb.heavensLanceCount = 1
	self.vb.harvestCount = 1
	self.vb.starSplinterCount = 1
	self.vb.galvanizeCount = 1
	self.vb.terminationPrismCount = 1
	self.vb.grimSymphonyCount = 1
	self.vb.darkQuasarCount = 1
	stage1SeventySlot = 0
	stage1MythicSixtyTwoSlot = 0
	stage2ThirtySlot = 0
	stage3EighteenSlot = 0
	stage3TwentySlot = 0
	stage3ThirtyFiveSlot = 0
	stage4WatchArmed = false
	totalEclipseStartTimes = {}
	if DBM.Options.HardcodedTimer and self:IsDifficulty("lfr", "normal", "heroic", "mythic") and not badStateDetected then
		self:IgnoreBlizzardAPI()
		if self:IsMythic() then
			self:RegisterShortTermEvents(
				"ENCOUNTER_TIMELINE_EVENT_ADDED",
				"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED",
				"INSTANCE_ENCOUNTER_ENGAGE_UNIT"
			)
		else
			self:RegisterShortTermEvents(
				"ENCOUNTER_TIMELINE_EVENT_ADDED",
				"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
			)
		end
		setFallback(self, true)
	else
		setFallback(self)
	end
end

function mod:OnCombatEnd()
	self:TLCountReset()
	self:TLBatchReset()
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	local function setStage15IfNeeded(self)
		if self:GetStage(1.5, 1) then
			self:SetStage(1.5)
		end
	end

	---@param self DBMMod
	local function armStage4Watch(self)
		stage4WatchArmed = true
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersMythic(self, timer, timerExact, eventID)
		if self:TLBatchIgnoreInitialUntil("opener", timer, 180) then
			return
		end

		local handled = false
		local stage = self:GetStage()
		if stage == 1 then
			if timer == 3 then
				timerTerminationPrismCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "terminationPrism", "terminationPrismCount"))
				handled = true
			elseif timer == 20 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 26 then
				timerHeavensGlaivesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensGlaives", "glaivesCount"))
				handled = true
			elseif timer == 31 then
				timerGrimSymphonyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "grimSymphony", "grimSymphonyCount"))
				handled = true
			elseif timer == 57 then
				timerDarkQuasarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkQuasar", "darkQuasarCount"))
				handled = true
			elseif timer == 62 then
				stage1MythicSixtyTwoSlot = stage1MythicSixtyTwoSlot + 1
				local slot = ((stage1MythicSixtyTwoSlot - 1) % 4) + 1
				if slot == 1 then
					timerTerminationPrismCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "terminationPrism", "terminationPrismCount"))
				elseif slot == 2 then
					timerHeavensGlaivesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensGlaives", "glaivesCount"))
				elseif slot == 3 then
					timerGrimSymphonyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "grimSymphony", "grimSymphonyCount"))
				else
					timerDarkQuasarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkQuasar", "darkQuasarCount"))
				end
				handled = true
			elseif timer == 180 then
				timerTotalEclipseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "totalEclipse"))
				totalEclipseStartTimes[eventID] = GetTime()
				handled = true
			elseif timer == 45 then
				timerIntoDarkwellCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "intoDarkwell"))
				setStage15IfNeeded(self)
				handled = true
			end
		elseif stage == 1.5 then
			if timer == 97 then
				timerDarkMeltdownCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkMeltdown"))
				if self:GetStage(2, 1) then
					self:SetStage(2)
				end
				handled = true
			end
		elseif stage == 2 then
			if timer == 13 then
				timerGalvanizeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "galvanize", "galvanizeCount"))
				handled = true
			elseif timer == 20 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 30 then
				stage2ThirtySlot = stage2ThirtySlot + 1
				if stage2ThirtySlot % 2 == 1 then
					timerGalvanizeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "galvanize", "galvanizeCount"))
				else
					timerCoreHarvestCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "coreHarvest", "harvestCount"))
				end
				handled = true
			elseif timer == 33 then
				timerCoreHarvestCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "coreHarvest", "harvestCount"))
				handled = true
			end
		elseif stage == 3 then
			if timer == 18 then
				stage3EighteenSlot = stage3EighteenSlot + 1
				if stage3EighteenSlot == 1 then
					timerLightSiphonCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightSiphon", "lightSiphonCount"))
				elseif stage3EighteenSlot == 2 then
					timerDeathsRequiemCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathsRequiem", "deathCount"))
				else
					--Later 18s events are non-routeable noise in Week6 Mythic; avoid hardcode fallback
				end
				handled = true
			elseif timer == 20 then
				stage3TwentySlot = stage3TwentySlot + 1
				if stage3TwentySlot == 1 then
					timerDarkConstellationCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkConstellation", "darkConstellationCount"))
				elseif stage3TwentySlot % 2 == 0 then
					timerLightSiphonCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightSiphon", "lightSiphonCount"))
				else
					timerDeathsRequiemCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathsRequiem", "deathCount"))
				end
				handled = true
			elseif timer == 30 or timer == 40 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 35 then
				stage3ThirtyFiveSlot = stage3ThirtyFiveSlot + 1
				if stage3ThirtyFiveSlot % 2 == 1 then
					timerDeathsRequiemCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathsRequiem", "deathCount"))
				else
					timerLightSiphonCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightSiphon", "lightSiphonCount"))
				end
				handled = true
			elseif timer == 4 or timer == 6 or timer == 7 or timer == 23 then
				timerDarkConstellationCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkConstellation", "darkConstellationCount"))
				handled = true
			elseif timer == 55 or timer == 57 then
				timerDarkArchangelCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkArchangel", "darkArchangelCount"))
				handled = true
			elseif timer == 180 then
				timerSeveranceCD:Start(12)
				specWarnSeverance:Schedule(12)
				specWarnSeverance:ScheduleVoice(12, "raidsplit")
				timerBerserkCD:Start(timerExact)
				self:Schedule(12, armStage4Watch, self)
				handled = true
			end
		end

		if not handled then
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
	local function timersOther(self, timer, timerExact, eventID)
		if self:TLBatchIgnoreInitialUntil("opener", timer, 180) then
			return
		end

		local handled = false
		local stage = self:GetStage()
		if stage == 1 then
			if timer == 10 then
				timerDeathsDirgeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathsDirge", "deathCount"))
				handled = true
			elseif timer == 20 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 35 then
				timerHeavensGlaivesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensGlaives", "glaivesCount"))
				handled = true
			elseif timer == 40 then
				timerDarkQuasarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkQuasar", "darkQuasarCount"))
				handled = true
			elseif timer == 45 then
				timerIntoDarkwellCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "intoDarkwell"))
				setStage15IfNeeded(self)--Into the Darkwell is stage 1.5 intermission timer start
				handled = true
			elseif timer == 55 then
				timerSafeguaredPrismCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "safeguardPrism", "prismCount"))
				handled = true
			elseif timer == 70 then
				stage1SeventySlot = stage1SeventySlot + 1
				local slot = ((stage1SeventySlot - 1) % 4) + 1
				if slot == 1 then
					timerDeathsDirgeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathsDirge", "deathCount"))
				elseif slot == 2 then
					timerHeavensGlaivesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensGlaives", "glaivesCount"))
				elseif slot == 3 then
					timerDarkQuasarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkQuasar", "darkQuasarCount"))
				else
					timerSafeguaredPrismCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "safeguardPrism", "prismCount"))
				end
				handled = true
			elseif timer == 180 then
				timerTotalEclipseCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "totalEclipse"))
				totalEclipseStartTimes[eventID] = GetTime()
				handled = true
			end
		elseif stage == 1.5 then
			if timer == 97 then
				timerDarkMeltdownCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkMeltdown"))
				if self:GetStage(2, 1) then--Dark Meltdown start marks stage 2 start
					self:SetStage(2)
				end
				handled = true
			end
		elseif stage == 2 then
			if timer == 13 then
				timerGalvanizeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "galvanize", "galvanizeCount"))
				handled = true
			elseif timer == 20 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 30 then
				stage2ThirtySlot = stage2ThirtySlot + 1
				if stage2ThirtySlot % 2 == 1 then
					timerGalvanizeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "galvanize", "galvanizeCount"))
				else
					timerCoreHarvestCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "coreHarvest", "harvestCount"))
				end
				handled = true
			elseif timer == 33 then
				timerCoreHarvestCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "coreHarvest", "harvestCount"))
				handled = true
			end
		elseif stage == 3 then
			if timer == 14 or timer == 38 then
				timerDarkArchangelCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkArchangel", "darkArchangelCount"))
				handled = true
			elseif timer == 23 then
				timerHeavensLanceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "heavensLance", "heavensLanceCount"))
				handled = true
			elseif timer == 31 then
				timerLightSiphonCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightSiphon", "lightSiphonCount"))
				handled = true
			elseif timer == 33 then
				timerDarkConstellationCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "darkConstellation", "darkConstellationCount"))
				handled = true
			elseif timer == 180 then
				timerShatteredSkyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shatteredSky", "shatteredSkyCount"))
				handled = true
			end
		end

		if not handled then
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
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if not badStateDetected then
			if self:IsMythic() then
				timersMythic(self, timer, timerExact, eventID)
			else
				timersOther(self, timer, timerExact, eventID)
			end
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if not eventType then return end
			if eventType == "totalEclipse" then
				totalEclipseStartTimes[eventID] = nil
				setStage15IfNeeded(self)
				warnTotalEclipse:Show()
				return
			elseif eventType == "intoDarkwell" then
				setStage15IfNeeded(self)
				specWarnIntoDarkwell:Show()
				specWarnIntoDarkwell:Play("pullin")
				return
			elseif eventType == "darkMeltdown" then
				if self:GetStage(3, 1) then
					self:SetStage(3)
				end
				specWarnDarkMeltdown:Show()
				specWarnDarkMeltdown:Play("carefly")
			end
			if not eventCount then return end
			if eventType == "deathsDirge" then
				specWarnDeathsDirge:Show(eventCount)
				specWarnDeathsDirge:Play("runesincoming")
			elseif eventType == "heavensGlaives" then
				specWarnHeavensGlaives:Show(eventCount)
				specWarnHeavensGlaives:Play("watchstep")
			elseif eventType == "safeguardPrism" then
				specWarnSafeguaredPrism:Show(eventCount)
				specWarnSafeguaredPrism:Play("targetchange")
			elseif eventType == "shatteredSky" then
				specWarnShatteredSky:Show(eventCount)
				specWarnShatteredSky:Play("aesoon")
			elseif eventType == "lightSiphon" then
				specWarnLightSiphon:Show(eventCount)
				specWarnLightSiphon:Play("lightrifts")
			elseif eventType == "darkConstellation" then
				specWarnDarkConstellation:Show(eventCount)
				specWarnDarkConstellation:Play("watchstep")
			elseif eventType == "darkArchangel" then
				specWarnDarkArchangel:Show(eventCount)
				specWarnDarkArchangel:Play("findshield")
			elseif eventType == "deathsRequiem" then
				specWarnDeathsRequiem:Show(eventCount)
				specWarnDeathsRequiem:Play("runesincoming")
			elseif eventType == "heavensLance" then
				if self:IsTanking("player", "boss1", nil, true) then
					specWarnHeavensLance:Show(eventCount)
					specWarnHeavensLance:Play("defensive")
				elseif self:IsTank() then
					specWarnHeavensLance:Schedule(5, eventCount)
					specWarnHeavensLance:ScheduleVoice(5, "tauntboss")
				end
			elseif eventType == "coreHarvest" then
				specWarnCoreHarvest:Show(eventCount)
				specWarnCoreHarvest:Play("farfromline")
			elseif eventType == "galvanize" then
				--No direct special warning currently used for Galvanize in this mod
			elseif eventType == "darkQuasar" then
				specWarnDarkQuasar:Show(eventCount)
				specWarnDarkQuasar:Play("watchstep")
			elseif eventType == "terminationPrism" then
				specWarnTerminationPrism:Show(eventCount)
				specWarnTerminationPrism:Play("targetchange")
			elseif eventType == "grimSymphony" then
				specWarnGrimSymphony:Show(eventCount)
				specWarnGrimSymphony:Play("runesincoming")
			end
		elseif eventState == 3 then
			local eclipseStart = totalEclipseStartTimes[eventID]
			if eclipseStart then
				local elapsed = GetTime() - eclipseStart
				if math.abs(elapsed - totalEclipseExpected) <= 1 then
					local eventType = self:TLCountFinish(eventID)
					if eventType == "totalEclipse" then
						totalEclipseStartTimes[eventID] = nil
						setStage15IfNeeded(self)
						warnTotalEclipse:Show()
						return
					end
				end
			end
			local eventType = self:TLCountCancel(eventID)
			if not eventType then return end
			if eventType == "totalEclipse" then
				totalEclipseStartTimes[eventID] = nil
			end
		end
	end

	function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
		if not stage4WatchArmed or not self:GetStage(3) then return end
		if UnitExists("boss1") and not UnitExists("boss2") then
			stage4WatchArmed = false
			if self:GetStage(4, 1) then
				self:SetStage(4)
				timerBerserkCD:Cancel()
			end
		end
	end
end
