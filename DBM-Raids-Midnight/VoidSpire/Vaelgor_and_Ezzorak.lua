local mod	= DBM:NewMod(2735, "DBM-Raids-Midnight", 4, 1307)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(250892)--Vaelgor main boss, 254109 for Ezzorak
mod:SetEncounterID(3178)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2912)

mod:RegisterCombat("combat")

--NOTE: hardcode can probably combine cosmisis abilities into a single https://www.wowhead.com/ptr/spell=1263623/cosmosis timer
DBM:RegisterAltSpellName(1244221, 17088)--Dread Breath -> Breath
DBM:RegisterAltSpellName(1244917, DBM_COMMON_L.ORBS)--Void Howl -> Orbs
DBM:RegisterAltSpellName(1249748, DBM_COMMON_L.AOEDAMAGE)--Midnight Flames -> AoE
local warnGrabblingMaw				= mod:Warning({type = "count", spellId = 1280458, color = 1, optionDefault = "Tank", legacyOption = "announce1280458count"})

local specWarnNullBeam				= mod:Warning({type = "count", spellId = 1262623, color = 2, special = true, voiceVersion = 2, voice = "beamincoming", legacyOption = "SpecWarn1262623count"})
local specWarnVoidHowl				= mod:Warning({type = "count", spellId = 1244917, color = 2, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn1244917count"})
local specWarnGloom					= mod:Warning({type = "blizztarget", spellId = 1245391, color = 2, special = true, voiceVersion = 2, voice = "gloomincoming", legacyOption = "SpecWarn1245391blizztarget"})
local specWarnDreadBreath			= mod:Warning({type = "blizztarget", spellId = 1244221, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn1244221blizztarget"})
local specWarnMidnightFlames		= mod:Warning({type = "count", spellId = 1249748, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1249748count"})
local specWarnRakfang				= mod:Warning({type = "defensive", spellId = 1245645, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1245645defensive"})
local specWarnVaelwing				= mod:Warning({type = "defensive", spellId = 1265131, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1265131defensive"})
local specWarnCosmosisGloom			= mod:Warning({type = "count", spellId = 1277470, color = 2, special = true, voiceVersion = 2, voice = "gloomincoming", legacyOption = "SpecWarn1277470count"})
local specWarnCosmosisNullbeam		= mod:Warning({type = "count", spellId = 1277471, color = 2, special = true, voiceVersion = 2, voice = "beamincoming", legacyOption = "SpecWarn1277471count"})
local specWarnCosmosisDreadBreath	= mod:Warning({type = "blizztarget", spellId = 1277472, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn1277472blizztarget"})
local specWarnCosmosisVoidHowl		= mod:Warning({type = "count", spellId = 1277473, color = 2, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn1277473count"})
local specWarnRadiantBarrier		= mod:Warning({type = "count", spellId = 1248847, color = 2, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn1248847count"})

local timerNullBeamCD				= mod:NewCDCountTimer(20.5, 1262623, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerVoidHowlCD				= mod:NewCDCountTimer("d20.5", 1244917, nil, nil, nil, 2)
local timerGloomCD					= mod:NewCDCountTimer(20.5, 1245391, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerDreadBreathCD			= mod:NewCDCountTimer(20.5, 1244221, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
local timerMidnightFlamesCD			= mod:NewCDCountTimer(20.5, 1249748, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerGrabblingMawCD			= mod:NewCDCountTimer(20.5, 1280458, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRakfangCD				= mod:NewCDCountTimer(20.5, 1245645, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerVaelwingCD				= mod:NewCDCountTimer("d20.5", 1265131, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerCosmosisGloomCD			= mod:NewCDCountTimer(20.5, 1277470, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerCosmosisNullbeamCD		= mod:NewCDCountTimer(20.5, 1277471, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerCosmosisDreadBreathCD	= mod:NewCDCountTimer("d20.5", 1277472, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerCosmosisVoidHowlCD		= mod:NewCDCountTimer(20.5, 1277473, nil, nil, nil, 2, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerRadiantBarrierCD			= mod:NewCDCountTimer(20.5, 1248847, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)

mod:AddAuraSoundOption({1262676,1262656}, false, 1262623, 1, 3, "beamyou", 19)--Null Beam (soaked it)
mod:AddAuraSoundOption(1244672, true, 1262623, 1, 2, "lineapart", 2)--Null Zone Grippy hand
mod:AddAuraSoundOption(1252157, false, 1262623, 1, 1, "debuffyou", 17)--Null Implosion
mod:AddAuraSoundOption(1245554, true, 1245391, 1, 3, "gloomyou", 19)--Gloomtouched (soaked Gloom)
mod:AddAuraSoundOption(1270852, false, 1245391, 1, 3, "debuffyou", 17)--Diminish (Gloomtouched ended, don't soak again)
mod:AddAuraSoundOption(1245421, true, 1245391, 1, 2, "watchfeet", 8)--Gloomfield (GTFO left by gloom)
mod:AddAuraSoundOption(1255612, true, 1244221, 1, 1, "runout", 2)--Dread Breath Target
--mod:AddAuraSoundOption(1255979, true, 1244221, 1, 3)--Dread Breath debuff
mod:AddAuraSoundOption(1265152, true, 1245645, 1, 3, "stunyou", 19)--Impale (secondary attack of Rakfang)
--mod:AddAuraSoundOption(1248865, true, 1248865, 1, 1, "barrieryou", 19)--Radiant Barrier (Ultra Spammy)
mod:AddAuraSoundOption(1270497, true, 1270497, 1, 1, "shadowyou", 15)--Shadowmark

mod.vb.beamCount = 0
mod.vb.howlCount = 0
mod.vb.gloomCount = 0
mod.vb.dreadCount = 0
mod.vb.flamesCount = 0
mod.vb.mawCount = 0
mod.vb.rakfangCount = 0
mod.vb.vaelwingCount = 0
mod.vb.cosmosisGloomCount = 0
mod.vb.cosmosisNullbeamCount = 0
mod.vb.cosmosisDreadBreathCount = 0
mod.vb.cosmosisVoidHowlCount = 0
mod.vb.radiantBarrierCount = 0
local badStateDetected = false
local next53IsGloom = false
local next26SType = "vaelwing"
local next53S2IsGloom = true
local next31S3IsVaelwing = true
local next63S3IsNullbeam = true
local next25S3Type = "voidhowl"
local lastS3Type = nil
--Heroic state variables
local next25HType = "vaelwing"
local next50H1IsGloom = true
local next31H3IsVaelwing = true
local next62H3IsNullbeam = true
local nullbeamH3InitialDone = false
local next19H3Type = "nullbeam"
--Mythic stage 1 state variables
local next50MType = "gloom"
local next25MType = "vaelwing"
local mythicRadiantBarrierSeen = 0
local mythicStage15FlamesSeen = false
local mythicStage2OpenerDreadSeen = false
local mythicStage2OpenerRakfangSeen = false
local mythicStage2LastType = nil
local mythicStage25FlamesSeen = false
--Mythic stage 3/3.5 state variables
local next20M3Type = "vaelwing"
local mythicStage35FlamesSeen = false

--Some breath timers fail to fire correct state changes when timer finishes or expires, or they fire at incorrect time
--So we have to manually schedule the exact moment for us to catch the next ENCOUNTER_WARNING event
local function BuggedBreathDelay(self, eventID)
	local _, eventCount = self:TLCountFinish(eventID)
	if self:GetStage(1.5) or self:GetStage(2.5) then--Bugged intermission breath
		specWarnCosmosisDreadBreath:Show(eventCount, "breathsoon", 2.5)
		DBM:Debug("Scheduled breath warning executed for intermission stage", nil, nil, nil, true)
	else--Bugged regular stage breath
		specWarnDreadBreath:Show(eventCount, "breathsoon", 2.5)
		DBM:Debug("Scheduled breath warning executed for regular stage", nil, nil, nil, true)
	end
end

---@param self DBMMod
---@param dontSetAlerts boolean? Called when user has disabled DBM bars and is only using timeline, therefore we must still enable SetTimeline calls even in hardcodes
local function setFallback(self, dontSetAlerts)
	--Blizz API fallbacks
	if not dontSetAlerts then
		self:Unschedule(BuggedBreathDelay)
		specWarnNullBeam:SetAlert(101, "beamincoming", 19, 3)
		specWarnVoidHowl:SetAlert(102, "range5", 2, 2)
		specWarnGloom:SetAlert(103, "gloomincoming", 19, 3)
		specWarnDreadBreath:SetAlert(104, "breathsoon", 2, 3, 0)
		specWarnMidnightFlames:SetAlert(105, "aesoon", 2, 2, 0)
		if self:IsTank() then
			warnGrabblingMaw:SetAlert(219, "pullin", 2, 3)
			specWarnRakfang:SetAlert(220, "defensive", 2, 3, 0)--Assumed 0 will scope it to player only, needs vetting
			specWarnVaelwing:SetAlert(221, "defensive", 2, 3, 0)--Assumed 0 will scope it to player only, needs vetting
		end
		specWarnCosmosisGloom:SetAlert(377, "gloomincoming", 19, 3)
		specWarnCosmosisNullbeam:SetAlert(378, "beamincoming", 19, 3)
		specWarnCosmosisDreadBreath:SetAlert(379, "breathsoon", 19, 3)
		specWarnCosmosisVoidHowl:SetAlert(380, "range5", 2, 2)
		specWarnRadiantBarrier:SetAlert(381, "findshield", 2, 3, 0)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerNullBeamCD:SetTimeline(101, onlyColor)
	timerVoidHowlCD:SetTimeline(102, onlyColor)
	timerGloomCD:SetTimeline(103, onlyColor)
	timerDreadBreathCD:SetTimeline(104, onlyColor)
	timerMidnightFlamesCD:SetTimeline(105, onlyColor)
	timerGrabblingMawCD:SetTimeline(219, onlyColor)
	timerRakfangCD:SetTimeline(220, onlyColor)
	timerVaelwingCD:SetTimeline(221, onlyColor)
	timerCosmosisGloomCD:SetTimeline(377, onlyColor)
	timerCosmosisNullbeamCD:SetTimeline(378, onlyColor)
	timerCosmosisDreadBreathCD:SetTimeline(379, onlyColor)
	timerCosmosisVoidHowlCD:SetTimeline(380, onlyColor)
	timerRadiantBarrierCD:SetTimeline(381, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self.vb.beamCount = 1
	self.vb.howlCount = 1
	self.vb.gloomCount = 1
	self.vb.dreadCount = 1
	self.vb.flamesCount = 1
	self.vb.mawCount = 1
	self.vb.rakfangCount = 1
	self.vb.vaelwingCount = 1
	self.vb.cosmosisGloomCount = 1
	self.vb.cosmosisNullbeamCount = 1
	self.vb.cosmosisDreadBreathCount = 1
	self.vb.cosmosisVoidHowlCount = 1
	self.vb.radiantBarrierCount = 1
	next53IsGloom = true
	next26SType = "vaelwing"
	next53S2IsGloom = true
	next31S3IsVaelwing = true
	next63S3IsNullbeam = true
	next25S3Type = "voidhowl"
	lastS3Type = nil
	next25HType = "vaelwing"
	next50H1IsGloom = true
	next31H3IsVaelwing = true
	next62H3IsNullbeam = true
	nullbeamH3InitialDone = false
	next19H3Type = "nullbeam"
	next50MType = "gloom"
	next25MType = "vaelwing"
	mythicRadiantBarrierSeen = 0
	mythicStage15FlamesSeen = false
	mythicStage2OpenerDreadSeen = false
	mythicStage2OpenerRakfangSeen = false
	mythicStage2LastType = nil
	mythicStage25FlamesSeen = false
	next20M3Type = "vaelwing"
	mythicStage35FlamesSeen = false
	--Hardcode features first
	if DBM.Options.HardcodedTimer and not badStateDetected then
		self:SetStage(1)
		self:IgnoreBlizzardAPI()
		self:RegisterShortTermEvents(
			"ENCOUNTER_TIMELINE_EVENT_ADDED",
			"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
		)
		setFallback(self, true)
	else
		setFallback(self)
	end
	--self:EnablePrivateAuraSound(1255979, "fearyou", 19)
end

function mod:OnCombatEnd()
	self:TLCountReset()
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	local function fallbackMythicStage4(self)
		if DBM.Options.IgnoreBlizzAPI then
			DBM.Options.IgnoreBlizzAPI = false
			DBM:FireEvent("DBM_ResumeBlizzAPI")
		end
		self:UnregisterShortTermEvents()
		setFallback(self)
		DBM:Debug("|cffffff00Mythic stage 4+ hardcode is not implemented yet, falling back to Blizzard API|r", nil, nil, nil, true)
	end

	---@param self DBMMod
	---@param timer number
	---@param eventID number
	local function timersEasy(self, timer, timerExact, eventID)
		--Logic confirmed against normal only. LFR not available yet
		local stage = self:GetStage()
		if stage == 1 then--Stage 1
			if self:IsRoundedTimer(timer, 1) or self:IsRoundedTimer(timer, 11) then--Nullbeam opener (legacy at 1s, current at 11s)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 6) then--Vaelwing (initial tank ability at pull)
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 13) then--Rakfang opener (now present in stage 1)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 19) then--Grappling Maw (initial CD)
				timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
			elseif self:IsRoundedTimer(timer, 21) then--Dread Breath (recurring CD)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 28) then--Dread Breath (initial CD)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 17) then--Dread Breath (new short interval seen in stage 1)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 32) then--Void Howl (initial CD)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 47) then--Void Howl (recurring CD)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 53) then--Gloom (first) or Nullbeam (recurring), disambiguate by sequence flag
				if next53IsGloom then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next53IsGloom = false
				else
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
				end
			elseif self:IsRoundedTimer(timer, 95) then--Gloom (recurring)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 26) then--Vaelwing, Rakfang, Grappling Maw cycle
				if next26SType == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next26SType = "rakfang"
				elseif next26SType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next26SType = "maw"
				else
					timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
					next26SType = "vaelwing"
				end
			elseif self:IsRoundedTimer(timer, 111) then--Radiant Barrier (CD across all stages)
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 8) then--Midnight Flames (phase marker, stage 1 → 2 → 3)
				next26SType = "rakfang"
				next53S2IsGloom = true
				self:SetStage(0)--Calling 0 tells it to incremeate stage count by + 1
				self:Unschedule(BuggedBreathDelay)
				return
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		elseif stage == 2 then--Stage 2 (t=118 to t=256)
			if self:IsRoundedTimer(timer, 6) then--Rakfang (initial opener)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 11) then--Gloom (initial CD)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 13) then--Vaelwing (initial CD)
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 16) then--Void Howl (initial CD)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 19) then--Grappling Maw (initial CD)
				timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
			elseif self:IsRoundedTimer(timer, 28) then--Dread Breath (initial CD)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 47) then--Nullbeam (initial CD)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 90) or self:IsRoundedTimer(timer, 95) then--Nullbeam (recurring CD, seen around 90 in this log)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 111) then--Radiant Barrier
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 25) then--Rakfang, Vaelwing, Void Howl, Grappling Maw repeating lane
				if next26SType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next26SType = "vaelwing"
				elseif next26SType == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next26SType = "voidhowl"
				elseif next26SType == "voidhowl" then
					timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
					next26SType = "maw"
				else--maw
					timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
					next26SType = "rakfang"
				end
			elseif self:IsRoundedTimer(timer, 51) then--Dread Breath recurring (raw ~51.3-51.6, rounds to 51 or 52); checked before ~53 to win the overlap at 52
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
				next53S2IsGloom = true
			elseif self:IsRoundedTimer(timer, 53) then--Gloom or Dread Breath (alternating: gloom first)
				if next53S2IsGloom then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next53S2IsGloom = false
				else
					timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
					--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
					--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
					next53S2IsGloom = true
				end
			elseif self:IsRoundedTimer(timer, 8) then--Midnight Flames (phase marker, stage 2 → 3)
				next31S3IsVaelwing = true
				next63S3IsNullbeam = true
				next25S3Type = "voidhowl"
				lastS3Type = nil
				self:SetStage(0)
				self:Unschedule(BuggedBreathDelay)
				return
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		elseif stage == 3 then--Stage 3 (t=256 to t=454)
			if self:IsRoundedTimer(timer, 225) then--Radiant Barrier
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
				lastS3Type = "radiantbarrier"
			elseif self:IsRoundedTimer(timer, 81) or self:IsRoundedTimer(timer, 65) then--Dread Breath
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
				lastS3Type = "dread"
			elseif self:IsRoundedTimer(timer, 50, 0) then--Gloom opener (exact match to avoid overlap with ~51 Void Howl)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
				lastS3Type = "gloom"
			elseif self:IsRoundedTimer(timer, 51) then--Void Howl
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
				lastS3Type = "voidhowl"
			elseif self:IsRoundedTimer(timer, 15) then--Rakfang opener
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
				lastS3Type = "rakfang"
				next31S3IsVaelwing = true
			elseif self:IsRoundedTimer(timer, 13) then--Collision bucket: Nullbeam opener or drifted Rakfang/Gloom
				if not lastS3Type or lastS3Type == "dread" or lastS3Type == "radiantbarrier" then--Nullbeam opener context (early stage 3)
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					lastS3Type = "nullbeam"
				elseif lastS3Type == "voidhowl" then--14 Gloom drifted down to 13
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					lastS3Type = "gloom"
				elseif lastS3Type == "gloom" then--12 Rakfang drifted up to 13
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					lastS3Type = "rakfang"
					next25S3Type = "rakfang"
					next31S3IsVaelwing = true
				else--Conservative fallback in compressed cadence: prefer Rakfang over opener Nullbeam
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					lastS3Type = "rakfang"
					next25S3Type = "rakfang"
					next31S3IsVaelwing = true
				end
			elseif self:IsRoundedTimer(timer, 9) then--Vaelwing finisher
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
				lastS3Type = "vaelwing"
			elseif self:IsRoundedTimer(timer, 31) then--Vaelwing or Rakfang alternating (starts Vaelwing)
				if next31S3IsVaelwing then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next31S3IsVaelwing = false
					lastS3Type = "vaelwing"
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next31S3IsVaelwing = true
					lastS3Type = "rakfang"
				end
			elseif self:IsRoundedTimer(timer, 63, 2) then--Nullbeam or Gloom alternating (starts Nullbeam); variance 2 covers raw 61-63
				if next63S3IsNullbeam then
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next63S3IsNullbeam = false
					lastS3Type = "nullbeam"
				else
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next63S3IsNullbeam = true
					lastS3Type = "gloom"
				end
			elseif self:IsRoundedTimer(timer, 11) then--Void Howl (late-stage compressed cadence seen in new log)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
				lastS3Type = "voidhowl"
			elseif self:IsRoundedTimer(timer, 14) then--Gloom (late-stage compressed cadence)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
				lastS3Type = "gloom"
			elseif self:IsRoundedTimer(timer, 12) or self:IsRoundedTimer(timer, 3) then--Rakfang (late-stage compressed cadence)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
				next25S3Type = "rakfang"
				next31S3IsVaelwing = true
				lastS3Type = "rakfang"
			elseif self:IsRoundedTimer(timer, 25) then--Void Howl (opener), then Rakfang for all subsequent
				if next25S3Type == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next31S3IsVaelwing = true
					lastS3Type = "rakfang"
				else
					timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
					lastS3Type = "voidhowl"
					next25S3Type = "rakfang"--First ~25 is always VoidHowl opener; all subsequent are Rakfang
				end
			elseif self:IsRoundedTimer(timer, 21) then--Dread Breath at end of fight
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
				lastS3Type = "dread"
			elseif self:IsRoundedTimer(timer, 8) then--Vaelwing opener in stage 3
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
				lastS3Type = "vaelwing"
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		else--Unknown stage
			--TODO, get long pull that actually goes into stage 4. which should also be triggered by barrier/midnight flames combo
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			return
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersMythic(self, timer, timerExact, eventID)
		local stage = self:GetStage()
		if stage >= 4 then
			fallbackMythicStage4(self)
			return
		end
		if stage == 1 then--Stage 1 routing bucket
			if self:IsRoundedTimer(timer, 120) then--Radiant Barrier cadence drives mythic stage transitions
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
				if mythicRadiantBarrierSeen == 2 then--Barrier 2 starts intermission stage 1.5
					if not self:GetStage(1.5) then
						self:SetStage(1.5)
						self:Unschedule(BuggedBreathDelay)
					end
				end
			elseif self:IsRoundedTimer(timer, 6, 0.3) or self:IsRoundedTimer(timer, 17) or self:IsRoundedTimer(timer, 19) then--Vaelwing cadence confirmed in mythic stage 1
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 7, 0.3) or self:IsRoundedTimer(timer, 65) then--Dread Breath opener and repeats
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 8, 0.1) then--Midnight Flames marker (mythic stage transition is driven by Radiant Barrier count)
				timerMidnightFlamesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "flames", "flamesCount"))
			elseif self:IsRoundedTimer(timer, 10, 0.3) then--Gloom opener
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 12, 0.3) then--Rakfang opener
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 21) then--Rakfang recurring cadence
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 25) then--Late stage-1 drift bucket: Vaelwing, then Rakfang, then Vaelwing
				if next25MType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next25MType = "vaelwing"
				else
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next25MType = "rakfang"
				end
			elseif self:IsRoundedTimer(timer, 30) then--Nullbeam opener
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 35) or self:IsRoundedTimer(timer, 40) then--Void Howl opener and repeats
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 50) then--Alternates Gloom then Nullbeam through mythic stage 1
				if next50MType == "gloom" then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next50MType = "nullbeam"
				else
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next50MType = "gloom"
				end
			else--Reached end of mythic stage-1 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 1 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		elseif stage == 1.5 then--Stage 1.5 (intermission) routing bucket
			if mythicStage15FlamesSeen then--Midnight Flames is treated as the final stage 1.5 timer; next added timer marks stage 2 boundary
				if not self:GetStage(2) then
					self:SetStage(2)
				end
				mythicStage15FlamesSeen = false
				next25MType = "dread"
				next50MType = "nullbeam"
				mythicStage2OpenerDreadSeen = false
				mythicStage2OpenerRakfangSeen = false
				mythicStage2LastType = nil
				mythicStage25FlamesSeen = false
				--Route the current event as stage 2 immediately; otherwise this call still evaluates the stale stage-1.5 bucket.
				timersMythic(self, timer, timerExact, eventID)
				return
			end
			if self:IsRoundedTimer(timer, 128) then--Radiant Barrier #3 starts stage 2 fallback (Week3 rounds to 128)
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 8) then--Midnight Flames during intermission bundle
				timerMidnightFlamesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "flames", "flamesCount"))
				mythicStage15FlamesSeen = true
			elseif self:IsRoundedTimer(timer, 13) then--Intermission Cosmosis: Dread Breath (short)
				--Blizzards timer is actually wrong and we have to adjust it
				timerCosmosisDreadBreathCD:TLStart(16, eventID, self:TLCountStart(eventID, "cosmosisdreadbreath", "cosmosisDreadBreathCount"))
				self:Schedule(14, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 18) then--Intermission Cosmosis: Nullbeam
				timerCosmosisNullbeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "cosmosisnullbeam", "cosmosisNullbeamCount"))
			elseif self:IsRoundedTimer(timer, 23) then--Intermission Cosmosis: Dread Breath (long)
				--Blizzards timer is actually wrong and we have to adjust it
				timerCosmosisDreadBreathCD:TLStart(27.7, eventID, self:TLCountStart(eventID, "cosmosisdreadbreath", "cosmosisDreadBreathCount"))
				self:Schedule(25.7, BuggedBreathDelay, self, eventID)
			else--Reached end of mythic stage-1.5 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 1.5 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		elseif stage == 2 then--Stage 2 (post intermission 1.5)
			if self:IsRoundedTimer(timer, 117) then--Radiant Barrier #4 starts intermission 2.5 bundle
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
				if not self:GetStage(2.5) then
					self:SetStage(2.5)
					self:Unschedule(BuggedBreathDelay)
				end
				mythicStage25FlamesSeen = false
			elseif self:IsRoundedTimer(timer, 128) then--Radiant Barrier #3 can also be first stage-2 event depending on bundle order
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
				mythicStage2LastType = "radiantbarrier"
			elseif self:IsRoundedTimer(timer, 18, 0.3) then--Nullbeam opener
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
				mythicStage2LastType = "nullbeam"
			elseif self:IsRoundedTimer(timer, 19, 0.3) or self:IsRoundedTimer(timer, 17, 0.3) then--Vaelwing opener and repeats
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
				mythicStage2LastType = "vaelwing"
			elseif self:IsRoundedTimer(timer, 43) or self:IsRoundedTimer(timer, 40) or self:IsRoundedTimer(timer, 8) then--Void Howl opener, repeats, and short bundle cast
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
				mythicStage2LastType = "voidhowl"
			elseif self:IsRoundedTimer(timer, 57) or self:IsRoundedTimer(timer, 65) then--Dread Breath repeats
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
				mythicStage2LastType = "dread"
			elseif self:IsRoundedTimer(timer, 48, 0.3) or self:IsRoundedTimer(timer, 49, 0.3) then--Gloom opener and drift variants
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
				next50MType = "nullbeam"
				mythicStage2LastType = "gloom"
			elseif self:IsRoundedTimer(timer, 50, 0.3) then--Collision bucket: Nullbeam/Gloom, deterministic alternator after opener
				if next50MType == "gloom" then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next50MType = "nullbeam"
					mythicStage2LastType = "gloom"
				else--nullbeam
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next50MType = "gloom"
					mythicStage2LastType = "nullbeam"
				end
			elseif self:IsRoundedTimer(timer, 20, 0.3) or self:IsRoundedTimer(timer, 21, 0.3) then--Rakfang short cadence
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
				mythicStage2LastType = "rakfang"
			elseif self:IsRoundedTimer(timer, 25) then--Collision bucket: opener pair can be Dread/Rakfang in either order, then Rakfang/Vaelwing alternation
				if not mythicStage2OpenerDreadSeen or not mythicStage2OpenerRakfangSeen then
					if not mythicStage2OpenerDreadSeen and not mythicStage2OpenerRakfangSeen then
						if mythicStage2LastType == "radiantbarrier" then--Observed in Wipe1/2: 128 barrier routed first, then 25 = Dread
							timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
							mythicStage2OpenerDreadSeen = true
							mythicStage2LastType = "dread"
						else--Observed in Wipe3: first 25 before 128 bundle = Rakfang
							timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
							mythicStage2OpenerRakfangSeen = true
							mythicStage2LastType = "rakfang"
						end
					elseif not mythicStage2OpenerDreadSeen then
						timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
						mythicStage2OpenerDreadSeen = true
						mythicStage2LastType = "dread"
					else--not mythicStage2OpenerRakfangSeen
						timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
						mythicStage2OpenerRakfangSeen = true
						mythicStage2LastType = "rakfang"
					end
					if mythicStage2OpenerDreadSeen and mythicStage2OpenerRakfangSeen then
						next25MType = "rakfang"
					end
				elseif next25MType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next25MType = "vaelwing"
					mythicStage2LastType = "rakfang"
				else--vaelwing
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next25MType = "rakfang"
					mythicStage2LastType = "vaelwing"
				end
			else--Reached end of mythic stage-2 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 2 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		elseif stage == 2.5 then--Stage 2.5 (intermission) routing bucket
			if mythicStage25FlamesSeen then--Midnight Flames is treated as the final stage 2.5 timer; next added timer marks stage 3 boundary
				if not self:GetStage(3) then
					self:SetStage(3)
					self:Unschedule(BuggedBreathDelay)
				end
				mythicStage25FlamesSeen = false
				next25MType = "gloom"
				next20M3Type = "vaelwing"
				next50MType = "gloom"
				mythicStage35FlamesSeen = false
				--Route the current event as stage 3 immediately; otherwise this call still evaluates the stale stage-2.5 bucket.
				timersMythic(self, timer, timerExact, eventID)
				return
			end
			if self:IsRoundedTimer(timer, 8) then--Midnight Flames during intermission bundle
				timerMidnightFlamesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "flames", "flamesCount"))
				mythicStage25FlamesSeen = true
			elseif self:IsRoundedTimer(timer, 13) then--Intermission Cosmosis: Void Howl
				timerCosmosisVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "cosmosisvoidhowl", "cosmosisVoidHowlCount"))
				--We schedule warning here because blizzard fails to send a state 2 when bar finishes and instead fires state 3 in next bar cancel batch (too late)
				specWarnCosmosisVoidHowl:Schedule(13)
				specWarnCosmosisVoidHowl:ScheduleVoice(13, "range5")
			elseif self:IsRoundedTimer(timer, 18) then--Intermission Cosmosis: Gloom
				timerCosmosisGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "cosmosisgloom", "cosmosisGloomCount"))
			elseif self:IsRoundedTimer(timer, 23) then--Intermission Cosmosis: Dread Breath
				--Blizzards timer is actually wrong and we have to adjust it
				timerCosmosisDreadBreathCD:TLStart(27.7, eventID, self:TLCountStart(eventID, "cosmosisdreadbreath", "cosmosisDreadBreathCount"))
				self:Schedule(25.7, BuggedBreathDelay, self, eventID)
			else--Reached end of mythic stage-2.5 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 2.5 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		elseif stage == 3 then--Stage 3 (Week13 Wipe3 validated: t=330 to t=455)
			if self:IsRoundedTimer(timer, 120) then--Radiant Barrier #6 starts stage 3.5 bundle
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
				if not self:GetStage(3.5) then
					self:SetStage(3.5)
					self:Unschedule(BuggedBreathDelay)
				end
				mythicStage35FlamesSeen = false
			elseif self:IsRoundedTimer(timer, 125) then--Radiant Barrier #5 opener in stage 3
				mythicRadiantBarrierSeen = mythicRadiantBarrierSeen + 1
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 32) or self:IsRoundedTimer(timer, 56) or self:IsRoundedTimer(timer, 65) then--Dread Breath opener and recurring variants
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
			elseif self:IsRoundedTimer(timer, 44, 2) then--Nullbeam opener and late compressed drift (~43-45)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 35) or self:IsRoundedTimer(timer, 40) then--Void Howl recurring cadence (includes short 35 variant)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 50, 0.3) then--Gloom/Nullbeam alternator lane
				if next50MType == "gloom" then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next50MType = "nullbeam"
				else
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next50MType = "gloom"
				end
			elseif self:IsRoundedTimer(timer, 25) then--Gloom opener, then Vaelwing/Rakfang alternating lane
				if next25MType == "gloom" then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next25MType = "vaelwing"
				elseif next25MType == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next25MType = "rakfang"
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next25MType = "vaelwing"
				end
			elseif self:IsRoundedTimer(timer, 27) then--Rakfang opener
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 21, 0.3) or self:IsRoundedTimer(timer, 17, 0.3) or self:IsRoundedTimer(timer, 10, 0.5) then--Vaelwing/Rakfang short alternator lane
				if next20M3Type == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next20M3Type = "rakfang"
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next20M3Type = "vaelwing"
				end
			else--Reached end of mythic stage-3 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 3 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		elseif stage == 3.5 then--Stage 3.5 (intermission): route bundle, then arm stage 4 on first post-flames timer
			if mythicStage35FlamesSeen then--Midnight Flames is final stage 3.5 timer; next added timer marks stage 4 boundary
				if not self:GetStage(4) then
					self:SetStage(4)
					self:Unschedule(BuggedBreathDelay)
				end
				mythicStage35FlamesSeen = false
				--Route current event as stage 4 immediately (handled by fallbackMythicStage4 for now)
				timersMythic(self, timer, timerExact, eventID)
				return
			end
			if self:IsRoundedTimer(timer, 8) then--Midnight Flames during intermission bundle
				timerMidnightFlamesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "flames", "flamesCount"))
				mythicStage35FlamesSeen = true
			elseif self:IsRoundedTimer(timer, 13) then--Intermission Cosmosis: Nullbeam
				timerCosmosisNullbeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "cosmosisnullbeam", "cosmosisNullbeamCount"))
			elseif self:IsRoundedTimer(timer, 18) then--Intermission Cosmosis: Gloom
				timerCosmosisGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "cosmosisgloom", "cosmosisGloomCount"))
			elseif self:IsRoundedTimer(timer, 23) then--Intermission Cosmosis: Dread Breath
				--Blizzards timer is actually wrong and we have to adjust it
				timerCosmosisDreadBreathCD:TLStart(27.7, eventID, self:TLCountStart(eventID, "cosmosisdreadbreath", "cosmosisDreadBreathCount"))
				self:Schedule(25.7, BuggedBreathDelay, self, eventID)
			else--Reached end of mythic stage-3.5 evidence without a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				if DBM.Options.IgnoreBlizzAPI then
					DBM.Options.IgnoreBlizzAPI = false
					DBM:FireEvent("DBM_ResumeBlizzAPI")
				end
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected mythic stage 3.5 timers, falling back to Blizzard API|r", nil, nil, nil, true)
			end
		end
	end

	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersHeroic(self, timer, timerExact, eventID)
		--Logic confirmed against heroic week 2+3 pulls. All 3 stages hardcoded.
		local stage = self:GetStage()
		if stage == 1 then--Stage 1
			if self:IsRoundedTimer(timer, 6) then--Vaelwing (initial)
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 10) then--Nullbeam (initial)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 12) then--Rakfang (initial)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 18) then--Grappling Maw (initial)
				timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
			elseif self:IsRoundedTimer(timer, 27) then--Dread Breath (initial)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 30) then--Void Howl (initial)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 105) then--Radiant Barrier
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 50) then--Gloom (first) then Nullbeam (recurring)
				if next50H1IsGloom then
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next50H1IsGloom = false
				else
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
				end
			elseif self:IsRoundedTimer(timer, 20) then--Dread Breath (recurring)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 16) then--Dread Breath (short variant)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 45) then--Void Howl (recurring)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 90) then--Gloom (recurring)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 25) then--Vaelwing, Rakfang, Grappling Maw cycle
				if next25HType == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next25HType = "rakfang"
				elseif next25HType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next25HType = "maw"
				else
					timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
					next25HType = "vaelwing"
				end
			elseif self:IsRoundedTimer(timer, 8) then--Midnight Flames (stage 1 → 2)
				next25HType = "rakfang"
				self:SetStage(0)
				self:Unschedule(BuggedBreathDelay)
				return
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		elseif stage == 2 then--Stage 2
			if self:IsRoundedTimer(timer, 6) then--Rakfang (initial)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 10) then--Gloom (initial)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 12) then--Vaelwing (initial)
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 15) then--Void Howl (initial)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 18) then--Grappling Maw (initial)
				timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
			elseif self:IsRoundedTimer(timer, 27) then--Dread Breath (initial); must be before ~25 catch-all
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
			elseif self:IsRoundedTimer(timer, 45) then--Nullbeam (initial)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 85) then--Nullbeam (recurring)
				timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
			elseif self:IsRoundedTimer(timer, 105) then--Radiant Barrier
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 49) then--Dread Breath (raw ~48.7-49.0) or Gloom (raw ~49.96-49.97); disambiguate by rounded value
				--Keep an eye on this rule as more data comes in to make sure this doesn't become a point of failure
				if timerExact >= 50 then--Gloom recurring (rounds to 50)
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
				else--Dread Breath recurring (rounds to 49)
					timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
					--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
					--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
				end
			elseif self:IsRoundedTimer(timer, 25, 2) then--4-way cycle: Rakfang → Vaelwing → VoidHowl → Maw (raw 23.5-25.0)
				if next25HType == "rakfang" then
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next25HType = "vaelwing"
				elseif next25HType == "vaelwing" then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next25HType = "voidhowl"
				elseif next25HType == "voidhowl" then
					timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
					next25HType = "maw"
				else--maw
					timerGrabblingMawCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "maw", "mawCount"))
					next25HType = "rakfang"
				end
			elseif self:IsRoundedTimer(timer, 8) then--Midnight Flames (stage 2 → 3)
				next31H3IsVaelwing = true
				next62H3IsNullbeam = true
				next25HType = "voidhowl"
				nullbeamH3InitialDone = false
				next19H3Type = "nullbeam"
				self:SetStage(0)
				self:Unschedule(BuggedBreathDelay)
				return
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		elseif stage == 3 then--Stage 3
			if self:IsRoundedTimer(timer, 225) then--Radiant Barrier
				timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
			elseif self:IsRoundedTimer(timer, 65) then--Dread Breath (initial); must be before ~62 variance 2
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 81) then--Dread Breath (recurring)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 76) then--Dread Breath (recurring variant)
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 50) then--Gloom (initial); must be before ~51 to prevent overlap
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 51) then--Void Howl (recurring)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 46) then--Void Howl (late-stage variant)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 13) then--Nullbeam (initial) or Rakfang (late-stage compressed cadence)
				if not nullbeamH3InitialDone then
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					nullbeamH3InitialDone = true
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next31H3IsVaelwing = true
				end
			elseif self:IsRoundedTimer(timer, 8) then--Vaelwing (initial)
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
			elseif self:IsRoundedTimer(timer, 15) then--Rakfang (initial)
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
			elseif self:IsRoundedTimer(timer, 31) then--Vaelwing / Rakfang alternating (starts Vaelwing)
				if next31H3IsVaelwing then
					timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
					next31H3IsVaelwing = false
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next31H3IsVaelwing = true
				end
			elseif self:IsRoundedTimer(timer, 62, 2) then--Nullbeam / Gloom alternating (starts Nullbeam); raw 61.2-62.5
				if next62H3IsNullbeam then
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next62H3IsNullbeam = false
				else
					timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
					next62H3IsNullbeam = true
				end
			elseif self:IsRoundedTimer(timer, 25) then--Void Howl (first) then drifted Rakfang (subsequent)
				if next25HType == "voidhowl" then
					timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
					next25HType = "rakfang"
				else
					timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
					next31H3IsVaelwing = true--Drifted Rakfang consumed outside ~31 alternator, reset to Vaelwing
				end
			elseif self:IsRoundedTimer(timer, 29) then--Week4 late-stage Dread Breath variant after the final cadence shift
				timerDreadBreathCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "dread", "dreadCount"))
				--Dread breath can have very buggy state finished that will fire 2, 3 or even not at all so we don't trust any of them
				--self:Schedule(timerExact-1, BuggedBreathDelay, self, eventID)
			elseif self:IsRoundedTimer(timer, 19) then--Week4 finale bundle: Nullbeam first, then Radiant Barrier
				if next19H3Type == "nullbeam" then
					timerNullBeamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullbeam", "beamCount"))
					next19H3Type = "radiantbarrier"
				else
					timerRadiantBarrierCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "radiantbarrier", "radiantBarrierCount"))
					next19H3Type = "nullbeam"
				end
			elseif self:IsRoundedTimer(timer, 12) then--Week3 late-tail Rakfang before the 21/26 compressed pair
				timerRakfangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "rakfang", "rakfangCount"))
				next31H3IsVaelwing = true
			elseif self:IsRoundedTimer(timer, 21) then--Void Howl (late-stage compressed cadence)
				timerVoidHowlCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidhowl", "howlCount"))
			elseif self:IsRoundedTimer(timer, 26) then--Gloom (late-stage compressed cadence)
				timerGloomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gloom", "gloomCount"))
			elseif self:IsRoundedTimer(timer, 5) then--Week4 late-stage Vaelwing finisher before the final barrier combo
				timerVaelwingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vaelwing", "vaelwingCount"))
				next19H3Type = "nullbeam"
			else--Reached end of chain without finding a valid timer, hardcode has failed, fall back to Blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		else--Unknown stage
			return
		end
	end

	--Note, bar state changing and canceling is handled by core
	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
		local timer = eventInfo.duration
		local timerExact = math.floor(timer + 0.5)
		if not badStateDetected then
			if self:IsMythic() then
				timersMythic(self, timer, timerExact, eventID)
			elseif self:IsEasy() then
				timersEasy(self, timer, timerExact, eventID)
			else
				timersHeroic(self, timer, timerExact, eventID)
			end
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then--Finished (bar ending, cast happening soon)
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "nullbeam" then
					specWarnNullBeam:Show(eventCount)
					specWarnNullBeam:Play("beamincoming")
				elseif eventType == "voidhowl" then
					specWarnVoidHowl:Show(eventCount)
					specWarnVoidHowl:Play("range5")
				elseif eventType == "gloom" then
					specWarnGloom:Show(eventCount, "gloomincoming")
				elseif eventType == "dread" then
					specWarnDreadBreath:Show(eventCount, "breathsoon")
				elseif eventType == "flames" then
					specWarnMidnightFlames:Show(eventCount)
					specWarnMidnightFlames:Play("aesoon")
				elseif eventType == "maw" then
					warnGrabblingMaw:Show(eventCount)
				elseif eventType == "vaelwing" then
					if self:IsTanking("player", "boss1", nil, true) then--Vaelgor
						specWarnVaelwing:Show()
						specWarnVaelwing:Play("defensive")
					end
				elseif eventType == "rakfang" then
					if UnitExists("boss2") then
						if self:IsTanking("player", "boss2", nil, true) then--Ezzorak
							specWarnRakfang:Show()
							specWarnRakfang:Play("defensive")
						end
					else--Vaelgor dead, Ezzorak moved to boss1
						if self:IsTanking("player", "boss1", nil, true) then
							specWarnRakfang:Show()
							specWarnRakfang:Play("defensive")
						end
					end
				elseif eventType == "cosmosisgloom" then
					specWarnCosmosisGloom:Show(eventCount)
					specWarnCosmosisGloom:Play("gloomincoming")
				elseif eventType == "cosmosisnullbeam" then
					specWarnCosmosisNullbeam:Show(eventCount)
					specWarnCosmosisNullbeam:Play("beamincoming")
--				elseif eventType == "cosmosisdreadbreath" then
--					specWarnCosmosisDreadBreath:Show(eventCount)
--					specWarnCosmosisDreadBreath:Play("breathsoon")
				elseif eventType == "cosmosisvoidhowl" then
					specWarnCosmosisVoidHowl:Show(eventCount)
					specWarnCosmosisVoidHowl:Play("range5")
				elseif eventType == "radiantbarrier" then
					specWarnRadiantBarrier:Show(eventCount)
					specWarnRadiantBarrier:Play("findshield")
				end
			end
		elseif eventState == 3 then--Canceled/removed
			if self:IsMythic() and (self:GetStage(1.5) or self:GetStage(2.5)) then
				--During mythic intermissions, none of the Cosmosis abilities correctly fire state 2. We need to treat state 3 as a finished bar.
				--Regular ability bars canceled at the intermission start never cast, so discard their reservations rather than advancing their counts.
				--Breaths however are even more broken and not handled here. They are handled with scheduling BuggedBreathDelay
				local eventType, eventCount = self:TLCountFinish(eventID, "cosmosisgloom")
				if not eventType then
					eventType, eventCount = self:TLCountFinish(eventID, "cosmosisnullbeam")
				end
				if not eventType then
					eventType, eventCount = self:TLCountFinish(eventID, "cosmosisdreadbreath")
				end
				if not eventType then
					eventType, eventCount = self:TLCountFinish(eventID, "cosmosisvoidhowl")
				end
				if not eventType then
					self:TLCountCancel(eventID)
				end
				if eventType and eventCount then
					if eventType == "cosmosisgloom" then
						specWarnCosmosisGloom:Show(eventCount)
						specWarnCosmosisGloom:Play("gloomincoming")
					elseif eventType == "cosmosisnullbeam" then
						specWarnCosmosisNullbeam:Show(eventCount)
						specWarnCosmosisNullbeam:Play("beamincoming")
--					elseif eventType == "cosmosisdreadbreath" then
--						specWarnCosmosisDreadBreath:Show(eventCount)
--						specWarnCosmosisDreadBreath:Play("breathsoon")
--					elseif eventType == "cosmosisvoidhowl" then
						--We don't trigger here, because it'd be 3-4 seconds too late.
						--However, we still trigger eventCount finish
--						specWarnCosmosisVoidHowl:Show(eventCount)
--						specWarnCosmosisVoidHowl:Play("range5")
					end
				end
			else
				local eventType, eventCount = self:TLCountFinish(eventID, "dread")
				if eventType and eventCount then
					--Bugged events are still success if it's not intermission, but needs a 3.5 second scan time
					--This should automatically exclude the intermission ones as well as legit state 3 cancels on phase change as well
					specWarnDreadBreath:Show(eventCount, "breathsoon", 3.5)
				else
					self:TLCountCancel(eventID)
				end
			end
		end
	end
end
