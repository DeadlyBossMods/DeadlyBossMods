local mod = DBM:NewMod(2907, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3545)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnGalacticBlast		= mod:NewSpecialWarningCount(1315806, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnProliferate			= mod:NewSpecialWarningCount(1318509, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnGravityPulse		= mod:NewSpecialWarningCount(1318160, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCosmicRip			= mod:NewSpecialWarningCount(1318359, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnAstralCinders		= mod:NewSpecialWarningCount(1315895, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnPsychicSear			= mod:NewSpecialWarningCount(1315863, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnTheVastInfinityofStars	= mod:NewSpecialWarningCount(1319756, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnMercurialGemellus		= mod:NewSpecialWarningCount(1325708, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnInsatiableCosmos		= mod:NewSpecialWarningCount(1327911, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerGalacticBlastCD		= mod:NewCDCountTimer(20.5, 1315806, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerProliferateCD			= mod:NewCDCountTimer(20.5, 1318509, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerGravityPulseCD			= mod:NewCDCountTimer(20.5, 1318160, nil, nil, nil, 3)
--local timerCosmicRipCD			= mod:NewCDCountTimer(20.5, 1318359, nil, nil, nil, 3)
--local timerAstralCindersCD			= mod:NewCDCountTimer(20.5, 1315895, nil, nil, nil, 3)
--local timerPsychicSearCD			= mod:NewCDCountTimer(20.5, 1315863, nil, nil, nil, 3)
--local timerTheVastInfinityofStarsCD	= mod:NewCDCountTimer(20.5, 1319756, nil, nil, nil, 3)
--local timerMercurialGemellusCD		= mod:NewCDCountTimer(20.5, 1325708, nil, nil, nil, 3)
--local timerInsatiableCosmosCD		= mod:NewCDCountTimer(20.5, 1327911, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1315695, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Two From One (Proliferate)
--mod:AddAuraSoundOption(1315697, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Leader of the Swarm (Proliferate)
--mod:AddAuraSoundOption(1315698, true, 1318509, 1, 1, "placeholder", 2)--Constellation: Cosmic Invaders (Proliferate)
--mod:AddAuraSoundOption(1318429, true, 1318429, 1, 1, "placeholder", 2)--Null Zone (Triggered by: Proliferate, Cosmic Rip)
--mod:AddAuraSoundOption(1319409, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Two From One (Proliferate)
--mod:AddAuraSoundOption(1319414, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Leader of the Swarm (Proliferate)
--mod:AddAuraSoundOption(1319416, true, 1318509, 1, 1, "placeholder", 2)--Shatter: Cosmic Invaders (Proliferate)
--mod:AddAuraSoundOption(1319548, true, 1318509, 1, 1, "placeholder", 2)--Shield of Many (Proliferate)
--mod:AddAuraSoundOption(1322960, true, 1318509, 1, 1, "placeholder", 2)--Wrack (Proliferate)
--mod:AddAuraSoundOption(1325658, true, 1325658, 1, 1, "placeholder", 2)--Silent Oblivion
--mod:AddAuraSoundOption(1325963, true, 1325963, 1, 1, "placeholder", 2)--Candescent Stardust
--mod:AddAuraSoundOption(1327136, true, 1327136, 1, 1, "placeholder", 2)--Hunger: Mote
--mod:AddAuraSoundOption(1327119, true, 1327119, 1, 1, "placeholder", 2)--Hunger: Star
--mod:AddAuraSoundOption(1327159, true, 1327159, 1, 1, "placeholder", 2)--Hunger: Entropy

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnGalacticBlast:SetAlert(1017, "placeholder", 2, 2)
		--specWarnProliferate:SetAlert(1018, "placeholder", 2, 2)
		--specWarnGravityPulse:SetAlert(1019, "placeholder", 2, 2)
		--specWarnCosmicRip:SetAlert(1020, "placeholder", 2, 2)
		--specWarnAstralCinders:SetAlert({1021, 1100}, "placeholder", 2, 2)
		--specWarnPsychicSear:SetAlert(1022, "placeholder", 2, 2)
		--specWarnTheVastInfinityofStars:SetAlert(1040, "placeholder", 2, 2)
		--specWarnMercurialGemellus:SetAlert(1153, "placeholder", 2, 2)
		--specWarnInsatiableCosmos:SetAlert(1188, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerGalacticBlastCD:SetTimeline(1017, onlyColor)
	--timerProliferateCD:SetTimeline(1018, onlyColor)

	--Uncertain timer candidates
	--timerGravityPulseCD:SetTimeline(1019, onlyColor)
	--timerCosmicRipCD:SetTimeline(1020, onlyColor)
	--timerAstralCindersCD:SetTimeline({1021, 1100}, onlyColor)
	--timerPsychicSearCD:SetTimeline(1022, onlyColor)
	--timerTheVastInfinityofStarsCD:SetTimeline(1040, onlyColor)
	--timerMercurialGemellusCD:SetTimeline(1153, onlyColor)
	--timerInsatiableCosmosCD:SetTimeline(1188, onlyColor)
end
--]]

function mod:OnLimitedCombatStart()
	--self:TLCountReset()
	--[[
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
	--]]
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
