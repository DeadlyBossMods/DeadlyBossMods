if DBM:GetTOC() < 120200 then return end

local mod = DBM:NewMod(2909, "DBM-Raids-Midnight", 5, 1327)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3547)
mod:SetZone(3051)

mod:RegisterCombat("combat")

--local specWarnAscension			= mod:Warning({type = "count", spellId = 1324274, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnGalaxysCloak		= mod:Warning({type = "count", spellId = 1320426, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnHeavenfall			= mod:Warning({type = "count", spellId = 1315638, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnFracturetheCosmos		= mod:Warning({type = "count", spellId = 1315637, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnDevourtheWorldsoul		= mod:Warning({type = "count", spellId = 1315920, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMarchoftheEclipse		= mod:Warning({type = "count", spellId = 1315645, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMawofInfinity		= mod:Warning({type = "count", spellId = 1315632, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnPlummet			= mod:Warning({type = "count", spellId = 1332580, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnEyesofMidnight		= mod:Warning({type = "count", spellId = 1315516, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnBarrage			= mod:Warning({type = "count", spellId = 1332490, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnPsychicTorment		= mod:Warning({type = "count", spellId = 1315496, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnFalsePromises		= mod:Warning({type = "count", spellId = 1321427, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnBladeoftheBlackEmpire	= mod:Warning({type = "count", spellId = 1315514, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnWhispersofDissension	= mod:Warning({type = "count", spellId = 1321801, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnSwarm			= mod:Warning({type = "count", spellId = 1321384, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnBetrayal			= mod:Warning({type = "count", spellId = 1321811, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheBeguiled		= mod:Warning({type = "count", spellId = 1319686, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheAbandoned	= mod:Warning({type = "count", spellId = 1322680, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheSubjugated	= mod:Warning({type = "count", spellId = 1319688, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheDevoured		= mod:Warning({type = "count", spellId = 1319689, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheUnbridled	= mod:Warning({type = "count", spellId = 1319690, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheProfaned		= mod:Warning({type = "count", spellId = 1319691, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnMemoryoftheContracted	= mod:Warning({type = "count", spellId = 1322682, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnDarkEternities		= mod:Warning({type = "count", spellId = 1315570, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnAbyssalInfusion		= mod:Warning({type = "count", spellId = 1334424, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnDarkRune			= mod:Warning({type = "count", spellId = 1334520, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnDissonance			= mod:Warning({type = "count", spellId = 1334531, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local specWarnSappersSatchel		= mod:Warning({type = "count", spellId = 1334639, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

--Likely primary timers
--local timerAscensionCD			= mod:NewCDCountTimer(20.5, 1324274, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerGalaxysCloakCD			= mod:NewCDCountTimer(20.5, 1320426, nil, nil, nil, 3)
--local timerHeavenfallCD			= mod:NewCDCountTimer(20.5, 1315638, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerFracturetheCosmosCD		= mod:NewCDCountTimer(20.5, 1315637, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerDevourtheWorldsoulCD		= mod:NewCDCountTimer(20.5, 1315920, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerMawofInfinityCD			= mod:NewCDCountTimer(20.5, 1315632, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerEyesofMidnightCD		= mod:NewCDCountTimer(20.5, 1315516, nil, nil, nil, 3)
--local timerPsychicTormentCD		= mod:NewCDCountTimer(20.5, 1315496, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerFalsePromisesCD		= mod:NewCDCountTimer(20.5, 1321427, nil, nil, nil, 3)
--local timerBladeoftheBlackEmpireCD	= mod:NewCDCountTimer(20.5, 1315514, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerWhispersofDissensionCD	= mod:NewCDCountTimer(20.5, 1321801, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)

--Likely secondary timers
--local timerMarchoftheEclipseCD		= mod:NewCDCountTimer(20.5, 1315645, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerPlummetCD			= mod:NewCDCountTimer(20.5, 1332580, nil, nil, nil, 3)
--local timerBarrageCD			= mod:NewCDCountTimer(20.5, 1332490, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerSwarmCD			= mod:NewCDCountTimer(20.5, 1321384, nil, nil, nil, 3)
--local timerBetrayalCD			= mod:NewCDCountTimer(20.5, 1321811, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerMemoryoftheBeguiledCD		= mod:NewCDCountTimer(20.5, 1319686, nil, nil, nil, 3)
--local timerMemoryoftheAbandonedCD		= mod:NewCDCountTimer(20.5, 1322680, nil, nil, nil, 3)
--local timerMemoryoftheSubjugatedCD	= mod:NewCDCountTimer(20.5, 1319688, nil, nil, nil, 3)
--local timerMemoryoftheDevouredCD		= mod:NewCDCountTimer(20.5, 1319689, nil, nil, nil, 3)
--local timerMemoryoftheUnbridledCD		= mod:NewCDCountTimer(20.5, 1319690, nil, nil, nil, 3)
--local timerMemoryoftheProfanedCD		= mod:NewCDCountTimer(20.5, 1319691, nil, nil, nil, 3)
--local timerDarkEternitiesCD		= mod:NewCDCountTimer(20.5, 1315570, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerMemoryoftheContractedCD	= mod:NewCDCountTimer(20.5, 1322682, nil, nil, nil, 3)
--local timerAbyssalInfusionCD		= mod:NewCDCountTimer(20.5, 1334424, nil, nil, nil, 3)
--local timerDarkRuneCD			= mod:NewCDCountTimer(20.5, 1334520, nil, nil, nil, 3)
--local timerDissonanceCD			= mod:NewCDCountTimer(20.5, 1334531, nil, nil, nil, 3)
--local timerSappersSatchelCD		= mod:NewCDCountTimer(20.5, 1334639, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1315502, true, 1315496, 1, 1, "placeholder", 2)--Tormented (Psychic Torment)
--mod:AddAuraSoundOption(1322306, true, 1315496, 1, 1, "placeholder", 2)--Nightmares (Psychic Torment)
--mod:AddAuraSoundOption(1319847, true, 1319847, 1, 1, "placeholder", 2)--Hungering Strikes
--mod:AddAuraSoundOption(1315588, true, 1315588, 1, 1, "placeholder", 2)--One With the Worldsoul
--mod:AddAuraSoundOption(1315583, true, 1315583, 1, 1, "placeholder", 2)--Horizon's Gates
--mod:AddAuraSoundOption(1315586, true, 1315583, 1, 1, "placeholder", 2)--Spacetime Dilation (Horizon's Gates)
--mod:AddAuraSoundOption(1315619, true, 1315619, 1, 1, "placeholder", 2)--Break Free
--mod:AddAuraSoundOption(1315612, true, 1315612, 1, 1, "placeholder", 2)--Void Empowerment
--mod:AddAuraSoundOption(1315615, true, 1315615, 1, 1, "placeholder", 2)--Light Empowerment
--mod:AddAuraSoundOption(1315618, true, 1315618, 1, 1, "placeholder", 2)--Twilight Execution
--mod:AddAuraSoundOption(1315644, true, 1315920, 1, 1, "placeholder", 2)--Midnight Eclipse (Devour the Worldsoul)
--mod:AddAuraSoundOption(1315646, true, 1315920, 1, 1, "placeholder", 2)--Crescent of Light (Devour the Worldsoul)
--mod:AddAuraSoundOption(1315647, true, 1315920, 1, 1, "placeholder", 2)--Emboldened (Devour the Worldsoul)
--mod:AddAuraSoundOption(1315648, true, 1315920, 1, 1, "placeholder", 2)--Deliverance (Devour the Worldsoul)
--mod:AddAuraSoundOption(1329974, true, 1320426, 1, 1, "placeholder", 2)--Forgotten Suns (Galaxy's Cloak)
--mod:AddAuraSoundOption(1329962, true, 1320426, 1, 1, "placeholder", 2)--Fusion Nova (Galaxy's Cloak)
--mod:AddAuraSoundOption(1315639, true, 1315639, 1, 1, "placeholder", 2)--Armageddon
--mod:AddAuraSoundOption(1315642, true, 1315642, 1, 1, "placeholder", 2)--Azeroth Weeps
--mod:AddAuraSoundOption(1322683, true, 1315583, 1, 1, "placeholder", 2)--Collective Memories (Horizon's Gates)
--mod:AddAuraSoundOption(1323912, true, 1315638, 1, 1, "placeholder", 2)--Heavenstruck (Heavenfall)
--mod:AddAuraSoundOption(1328956, true, 1315632, 1, 1, "placeholder", 2)--Shreds of Infinity (Maw of Infinity)
--mod:AddAuraSoundOption(1329253, true, 1315619, 1, 1, "placeholder", 2)--Xal'atath Unleashed (Break Free)
--mod:AddAuraSoundOption(1315629, true, 1320426, 1, 1, "placeholder", 2)--Forgotten Stars (Galaxy's Cloak)
--mod:AddAuraSoundOption({1320523, 1329976}, true, 1320426, 1, 1, "placeholder", 2)--Supernova (Galaxy's Cloak)
--mod:AddAuraSoundOption(1329981, true, 1315920, 1, 1, "placeholder", 2)--Might of the Worldsoul (Devour the Worldsoul)
--mod:AddAuraSoundOption(1315524, true, 1315524, 1, 1, "placeholder", 2)--Supremacy
--mod:AddAuraSoundOption(1332588, true, 1315516, 1, 1, "placeholder", 2)--Pulverized (Eyes of Midnight)
--mod:AddAuraSoundOption(1321531, true, 1321427, 1, 1, "placeholder", 2)--Entrap (False Promises)
--mod:AddAuraSoundOption(1333768, true, 1315516, 1, 1, "placeholder", 2)--Scar (Eyes of Midnight)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnAscension:SetAlert(1208, "placeholder", 2, 2)
		--specWarnGalaxysCloak:SetAlert(1209, "placeholder", 2, 2)
		--specWarnHeavenfall:SetAlert(1210, "placeholder", 2, 2)
		--specWarnFracturetheCosmos:SetAlert(1211, "placeholder", 2, 2)
		--specWarnDevourtheWorldsoul:SetAlert(1212, "placeholder", 2, 2)
		--specWarnMarchoftheEclipse:SetAlert(1213, "placeholder", 2, 2)
		--specWarnMawofInfinity:SetAlert(1225, "placeholder", 2, 2)
		--specWarnPlummet:SetAlert(1256, "placeholder", 2, 2)
		--specWarnEyesofMidnight:SetAlert(1257, "placeholder", 2, 2)
		--specWarnBarrage:SetAlert(1258, "placeholder", 2, 2)
		--specWarnPsychicTorment:SetAlert(1259, "placeholder", 2, 2)
		--specWarnFalsePromises:SetAlert(1260, "placeholder", 2, 2)
		--specWarnBladeoftheBlackEmpire:SetAlert(1261, "placeholder", 2, 2)
		--specWarnWhispersofDissension:SetAlert(1262, "placeholder", 2, 2)
		--specWarnSwarm:SetAlert(1263, "placeholder", 2, 2)
		--specWarnBetrayal:SetAlert(1268, "placeholder", 2, 2)
		--specWarnMemoryoftheBeguiled:SetAlert(1269, "placeholder", 2, 2)
		--specWarnMemoryoftheAbandoned:SetAlert(1270, "placeholder", 2, 2)
		--specWarnMemoryoftheSubjugated:SetAlert(1271, "placeholder", 2, 2)
		--specWarnMemoryoftheDevoured:SetAlert(1272, "placeholder", 2, 2)
		--specWarnMemoryoftheUnbridled:SetAlert(1273, "placeholder", 2, 2)
		--specWarnMemoryoftheProfaned:SetAlert(1274, "placeholder", 2, 2)
		--specWarnMemoryoftheContracted:SetAlert(1275, "placeholder", 2, 2)
		--specWarnDarkEternities:SetAlert(1276, "placeholder", 2, 2)
		--specWarnAbyssalInfusion:SetAlert(1277, "placeholder", 2, 2)
		--specWarnDarkRune:SetAlert(1278, "placeholder", 2, 2)
		--specWarnDissonance:SetAlert(1279, "placeholder", 2, 2)
		--specWarnSappersSatchel:SetAlert(1282, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerAscensionCD:SetTimeline(1208, onlyColor)
	--timerGalaxysCloakCD:SetTimeline(1209, onlyColor)
	--timerHeavenfallCD:SetTimeline(1210, onlyColor)
	--timerFracturetheCosmosCD:SetTimeline(1211, onlyColor)
	--timerDevourtheWorldsoulCD:SetTimeline(1212, onlyColor)
	--timerMawofInfinityCD:SetTimeline(1225, onlyColor)
	--timerEyesofMidnightCD:SetTimeline(1257, onlyColor)
	--timerPsychicTormentCD:SetTimeline(1259, onlyColor)
	--timerFalsePromisesCD:SetTimeline(1260, onlyColor)
	--timerBladeoftheBlackEmpireCD:SetTimeline(1261, onlyColor)
	--timerWhispersofDissensionCD:SetTimeline(1262, onlyColor)

	--Likely secondary timers
	--timerMarchoftheEclipseCD:SetTimeline(1213, onlyColor)
	--timerPlummetCD:SetTimeline(1256, onlyColor)
	--timerBarrageCD:SetTimeline(1258, onlyColor)
	--timerSwarmCD:SetTimeline(1263, onlyColor)
	--timerBetrayalCD:SetTimeline(1268, onlyColor)
	--timerMemoryoftheBeguiledCD:SetTimeline(1269, onlyColor)
	--timerMemoryoftheAbandonedCD:SetTimeline(1270, onlyColor)
	--timerMemoryoftheSubjugatedCD:SetTimeline(1271, onlyColor)
	--timerMemoryoftheDevouredCD:SetTimeline(1272, onlyColor)
	--timerMemoryoftheUnbridledCD:SetTimeline(1273, onlyColor)
	--timerMemoryoftheProfanedCD:SetTimeline(1274, onlyColor)
	--timerDarkEternitiesCD:SetTimeline(1276, onlyColor)

	--Uncertain timer candidates
	--timerMemoryoftheContractedCD:SetTimeline(1275, onlyColor)
	--timerAbyssalInfusionCD:SetTimeline(1277, onlyColor)
	--timerDarkRuneCD:SetTimeline(1278, onlyColor)
	--timerDissonanceCD:SetTimeline(1279, onlyColor)
	--timerSappersSatchelCD:SetTimeline(1282, onlyColor)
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
