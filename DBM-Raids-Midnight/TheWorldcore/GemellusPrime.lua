if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2907, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3545)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--TODO, cosmic Rip targets? couldn't find debuff
--NOTE: Proliferate has 3 types but only one event ID so we can't disambiguate in fallback mode. it's also random order
local specWarnGalacticBlast				= mod:Warning({type = "defensive", spellId = 1315806, color = 1, special = true, voiceVersion = 2, voice = "defensive"})
local specWarnProliferate				= mod:Warning({type = "count", spellId = 1318509, color = 2, special = true, voiceVersion = 2, voice = "phasechange"})
local specWarnGravityPulse				= mod:Warning({type = "count", spellId = 1318160, color = 2, special = true, voiceVersion = 13, voice = "pushbackincoming"})
--local specWarnCosmicRip				= mod:Warning({type = "count", spellId = 1318359, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnAstralCinders			= mod:Warning({type = "count", spellId = 1315895, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnPsychicSear				= mod:Warning({type = "count", spellId = 1315863, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnTheVastInfinityofStars	= mod:Warning({type = "count", spellId = 1319756, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
local specWarnMercurialGemellus			= mod:Warning({type = "switchcount", spellId = 1325708, color = 1, special = true, voiceVersion = 2, voice = "targetchange"})
--local specWarnInsatiableCosmos		= mod:Warning({type = "count", spellId = 1327911, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

local timerProliferateCD				= mod:NewCDCountTimer(20.5, 1318509, nil, nil, nil, 6)
local timerGalacticBlastCD				= mod:NewCDCountTimer(20.5, 1315806, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerGravityPulseCD				= mod:NewCDCountTimer(20.5, 1318160, nil, nil, nil, 2)
local timerCosmicRipCD					= mod:NewCDCountTimer(20.5, 1318359, nil, nil, nil, 3)
local timerAstralCindersCD				= mod:NewCDCountTimer(20.5, 1315895, nil, nil, nil, 3)
local timerPsychicSearCD				= mod:NewCDCountTimer(20.5, 1315863, nil, nil, nil, 3)
local timerMercurialGemellusCD			= mod:NewCDCountTimer(20.5, 1325708, nil, nil, nil, 1, nil, DBM_COMMON_L.INTERRUPT_ICON)

--Uncertain timer candidates
--local timerTheVastInfinityofStarsCD	= mod:NewCDCountTimer(20.5, 1319756, nil, nil, nil, 3)
--local timerInsatiableCosmosCD			= mod:NewCDCountTimer(20.5, 1327911, nil, nil, nil, 3)

mod:AddAuraSoundOption({1315863, 1319768, 1319555}, true, 1315863, 1, 1, "scatter", 2)--Psychic Sear
mod:AddAuraSoundOption(1315808, false, 1315806, 1, 3, "debuffyou", 2)--Galactic Blast
mod:AddAuraSoundOption(1319554, false, 1315895, 1, 1, "dotyou", 19)--Astral Cinders
mod:AddAuraSoundOption(1322960, true, 1315895, 1, 3, "absorbyou", 19)--Wrack (Astral Cinders)
mod:AddAuraSoundOption(1318431, true, 1318429, 1, 2, "watchfeet", 8)--Null Zone (Triggered by: Proliferate, Cosmic Rip)
mod:AddAuraSoundOption(1325658, true, 1325658, 1, 3, "silenceyou", 19)--Silent Oblivion
--mod:AddAuraSoundOption(1315695, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Two From One (Proliferate)
--mod:AddAuraSoundOption(1315697, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Leader of the Swarm (Proliferate)
--mod:AddAuraSoundOption(1315698, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Cosmic Invaders (Proliferate)
--mod:AddAuraSoundOption(1319409, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Two From One (Proliferate)
--mod:AddAuraSoundOption(1319414, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Leader of the Swarm (Proliferate)
--mod:AddAuraSoundOption(1319416, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Cosmic Invaders (Proliferate)
--mod:AddAuraSoundOption(1319548, true, 1318509, 1, 1, "placeholder", 2)--Shield of Many (Proliferate)
--mod:AddAuraSoundOption(1325963, true, 1325963, 1, 1, "placeholder", 2)--Candescent Stardust
--mod:AddAuraSoundOption(1327136, true, 1327136, 1, 1, "placeholder", 2)--Hunger: Mote
--mod:AddAuraSoundOption(1327119, true, 1327119, 1, 1, "placeholder", 2)--Hunger: Star
--mod:AddAuraSoundOption(1327159, true, 1327159, 1, 1, "placeholder", 2)--Hunger: Entropy

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then
			specWarnGalacticBlast:SetAlert(1017, "defensive", 2, 2)
		end
		specWarnProliferate:SetAlert(1018, "phasechange", 2, 2, 0)--No timer
		specWarnGravityPulse:SetAlert(1019, "pushbackincoming", 13, 2)
		--specWarnCosmicRip:SetAlert(1020, "placeholder", 2, 2)
		--specWarnAstralCinders:SetAlert({1021, 1100}, "placeholder", 2, 2)
		--specWarnPsychicSear:SetAlert(1022, "placeholder", 2, 2)
		--specWarnTheVastInfinityofStars:SetAlert(1040, "placeholder", 2, 2)
		specWarnMercurialGemellus:SetAlert(1153, "targetchange", 2, 2)
		--specWarnInsatiableCosmos:SetAlert(1188, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerProliferateCD:SetTimeline(1018, onlyColor)
	timerGalacticBlastCD:SetTimeline(1017, onlyColor)
	timerGravityPulseCD:SetTimeline(1019, onlyColor)
	timerCosmicRipCD:SetTimeline(1020, onlyColor)
	timerAstralCindersCD:SetTimeline({1021, 1100}, onlyColor)
	timerPsychicSearCD:SetTimeline(1022, onlyColor)
	timerMercurialGemellusCD:SetTimeline(1153, onlyColor)

	--Uncertain timer candidates
	--timerTheVastInfinityofStarsCD:SetTimeline(1040, onlyColor)
	--timerInsatiableCosmosCD:SetTimeline(1188, onlyColor)
end

function mod:OnLimitedCombatStart()
	--self:TLCountReset()
	--if DBM.Options.HardcodedTimer and not badStateDetected then
	--	self:IgnoreBlizzardAPI()
	--	self:RegisterShortTermEvents(
	--		"ENCOUNTER_TIMELINE_EVENT_ADDED",
	--		"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
	--	)
	--	setFallback(self, true)
	--else
		setFallback(self)
	--end
end

function mod:OnCombatEnd()
	--self:TLCountReset()
	--self:UnregisterShortTermEvents()
end

--[[
do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
	end
end
--]]
