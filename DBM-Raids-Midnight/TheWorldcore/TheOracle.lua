local mod = DBM:NewMod(2906, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3544)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnDarkDischarge		= mod:NewSpecialWarningCount(1325608, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnPhantasmalInvocation	= mod:NewSpecialWarningCount(1317638, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnFixate			= mod:NewSpecialWarningCount(1324021, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnCosmicThreads		= mod:NewSpecialWarningCount(1316609, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnShadeInvocation		= mod:NewSpecialWarningCount(1324007, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnRiftshred			= mod:NewSpecialWarningCount(1318075, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnRallytheLight		= mod:NewSpecialWarningCount(1322753, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnLightsHammer		= mod:NewSpecialWarningCount(1317592, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Heroic+Mythic only
--local specWarnAtonementStrike		= mod:NewSpecialWarningCount(1319530, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnHymnoftheForgotten		= mod:NewSpecialWarningCount(1321215, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnLonelinessManifest		= mod:NewSpecialWarningCount(1319544, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnResentmentManifest		= mod:NewSpecialWarningCount(1323448, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnMindCrush			= mod:NewSpecialWarningCount(1326343, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnFutureMaterialized		= mod:NewSpecialWarningCount(1322765, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDesolationBeam		= mod:NewSpecialWarningCount(1319578, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerDarkDischargeCD		= mod:NewCDCountTimer(20.5, 1325608, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerFixateCD			= mod:NewCDCountTimer(20.5, 1324021, nil, nil, nil, 3)
--local timerCosmicThreadsCD		= mod:NewCDCountTimer(20.5, 1316609, nil, nil, nil, 3)
--local timerRiftshredCD			= mod:NewCDCountTimer(20.5, 1318075, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerRallytheLightCD		= mod:NewCDCountTimer(20.5, 1322753, nil, nil, nil, 3)
--local timerLightsHammerCD			= mod:NewCDCountTimer(20.5, 1317592, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)--Heroic+Mythic only
--local timerAtonementStrikeCD		= mod:NewCDCountTimer(20.5, 1319530, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerHymnoftheForgottenCD		= mod:NewCDCountTimer(20.5, 1321215, nil, nil, nil, 3)
--local timerFutureMaterializedCD		= mod:NewCDCountTimer(20.5, 1322765, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerDesolationBeamCD		= mod:NewCDCountTimer(20.5, 1319578, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)

--Uncertain timer candidates
--local timerPhantasmalInvocationCD	= mod:NewCDCountTimer(20.5, 1317638, nil, nil, nil, 3)
--local timerShadeInvocationCD		= mod:NewCDCountTimer(20.5, 1324007, nil, nil, nil, 3)
--local timerLonelinessManifestCD		= mod:NewCDCountTimer(20.5, 1319544, nil, nil, nil, 3)
--local timerResentmentManifestCD		= mod:NewCDCountTimer(20.5, 1323448, nil, nil, nil, 3)
--local timerMindCrushCD			= mod:NewCDCountTimer(20.5, 1326343, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1318264, true, 1318264, 1, 1, "placeholder", 2)--Whispers of Fate
--mod:AddAuraSoundOption(1322333, true, 1322333, 1, 1, "placeholder", 2)--Calamity Foretold
--mod:AddAuraSoundOption(1317550, true, 1317550, 1, 1, "placeholder", 2)--Blinding Light
--mod:AddAuraSoundOption(1317567, true, 1317567, 1, 1, "placeholder", 2)--Commander's Inspiration
--mod:AddAuraSoundOption(1317555, true, 1317555, 1, 1, "placeholder", 2)--Ardent Leap
--mod:AddAuraSoundOption(1320608, true, 1320608, 1, 1, "placeholder", 2)--Waves of Agony
--mod:AddAuraSoundOption(1321080, true, 1321080, 1, 1, "placeholder", 2)--Touch of Emptiness
--mod:AddAuraSoundOption(1321085, true, 1321085, 1, 1, "placeholder", 2)--Spirit Convergence
--mod:AddAuraSoundOption(1319370, true, 1319370, 1, 1, "placeholder", 2)--Mindshatter Assault
--mod:AddAuraSoundOption(1319387, true, 1319370, 1, 1, "placeholder", 2)--Shattered Mind (Mindshatter Assault)
--mod:AddAuraSoundOption(1319410, true, 1319370, 1, 1, "placeholder", 2)--Void Mist (Mindshatter Assault)
--mod:AddAuraSoundOption(1322183, true, 1325608, 1, 1, "placeholder", 2)--Dark Remnants (Dark Discharge)
--mod:AddAuraSoundOption(1322725, true, 1322725, 1, 1, "placeholder", 2)--Zealous Blows
--mod:AddAuraSoundOption(1319534, true, 1319530, 1, 1, "placeholder", 2)--Echoes of Atonement (Atonement Strike)
--mod:AddAuraSoundOption(1319533, true, 1319530, 1, 1, "placeholder", 2)--Light's Scars (Atonement Strike)
--mod:AddAuraSoundOption(1330744, true, 1330744, 1, 1, "placeholder", 2)--Annihilation Pulse
--mod:AddAuraSoundOption(1332539, true, 1332539, 1, 1, "placeholder", 2)--Lightforce Barrage
--mod:AddAuraSoundOption(1318111, true, 1318075, 1, 1, "placeholder", 2)--Black Hole (Riftshred)
--mod:AddAuraSoundOption(1317648, true, 1317648, 1, 1, "placeholder", 2)--Devour Soul
--mod:AddAuraSoundOption(1318040, true, 1318040, 1, 1, "placeholder", 2)--Phantasmal Burst
--mod:AddAuraSoundOption(1326666, true, 1326666, 1, 1, "placeholder", 2)--Consume
--mod:AddAuraSoundOption(1334881, true, 1334881, 1, 1, "placeholder", 2)--Rift-Charged
--mod:AddAuraSoundOption(1334198, true, 1320608, 1, 1, "placeholder", 2)--Fire of Resentment (Waves of Agony)
--mod:AddAuraSoundOption(1334231, true, 1320608, 1, 1, "placeholder", 2)--Unchecked Resentment (Waves of Agony)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnDarkDischarge:SetAlert(1145, "placeholder", 2, 2)
		--specWarnPhantasmalInvocation:SetAlert(1146, "placeholder", 2, 2)
		--specWarnFixate:SetAlert(1147, "placeholder", 2, 2)
		--specWarnCosmicThreads:SetAlert(1150, "placeholder", 2, 2)
		--specWarnShadeInvocation:SetAlert(1151, "placeholder", 2, 2)
		--specWarnRiftshred:SetAlert(1152, "placeholder", 2, 2)
		--specWarnRallytheLight:SetAlert(1157, "placeholder", 2, 2)
		--specWarnLightsHammer:SetAlert(1158, "placeholder", 2, 2)
		--specWarnAtonementStrike:SetAlert(1159, "placeholder", 2, 2)
		--specWarnHymnoftheForgotten:SetAlert(1160, "placeholder", 2, 2)
		--specWarnLonelinessManifest:SetAlert(1161, "placeholder", 2, 2)
		--specWarnResentmentManifest:SetAlert(1162, "placeholder", 2, 2)
		--specWarnMindCrush:SetAlert(1163, "placeholder", 2, 2)
		--specWarnFutureMaterialized:SetAlert(1167, "placeholder", 2, 2)
		--specWarnDesolationBeam:SetAlert(1254, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerDarkDischargeCD:SetTimeline(1145, onlyColor)
	--timerFixateCD:SetTimeline(1147, onlyColor)
	--timerCosmicThreadsCD:SetTimeline(1150, onlyColor)
	--timerRiftshredCD:SetTimeline(1152, onlyColor)
	--timerRallytheLightCD:SetTimeline(1157, onlyColor)
	--timerLightsHammerCD:SetTimeline(1158, onlyColor)
	--timerAtonementStrikeCD:SetTimeline(1159, onlyColor)
	--timerHymnoftheForgottenCD:SetTimeline(1160, onlyColor)
	--timerFutureMaterializedCD:SetTimeline(1167, onlyColor)
	--timerDesolationBeamCD:SetTimeline(1254, onlyColor)

	--Uncertain timer candidates
	--timerPhantasmalInvocationCD:SetTimeline(1146, onlyColor)
	--timerShadeInvocationCD:SetTimeline(1151, onlyColor)
	--timerLonelinessManifestCD:SetTimeline(1161, onlyColor)
	--timerResentmentManifestCD:SetTimeline(1162, onlyColor)
	--timerMindCrushCD:SetTimeline(1163, onlyColor)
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
